extends Node2D
## 2단계 프로토타입 진입점: 맵·단테·적·카메라·HUD를 만들고 웨이브(층)를 관리한다.

const ENEMY_MIN_DIST := 140.0

var map: BackstreetMap
var world: Node2D
var player: Dante
var camera: GameCamera
var hud: Hud
var floor_no := 1
var rng := RandomNumberGenerator.new()
var _next_wave_t := -1.0


func _ready() -> void:
	InputSetup.ensure()
	if not ItemDB.is_loaded():
		ItemDB.load_db()
	rng.randomize()

	map = BackstreetMap.new()
	add_child(map)
	map.build(rng.randi())

	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	add_child(world)

	# 전선(캐릭터 위), 건물·소품·전봇대(y 정렬), 안개 낀 회청색 톤, 비·안개
	var wires := WireOverlay.new()
	add_child(wires)
	map.populate(world, wires)
	var tint := CanvasModulate.new()
	tint.color = Color(0.76, 0.82, 0.88)
	add_child(tint)
	add_child(BackstreetAtmosphere.new())

	player = Dante.new()
	player.position = map.spawn_position()
	world.add_child(player)

	camera = GameCamera.new()
	player.add_child(camera)
	camera.set_bounds(map.pixel_size())
	camera.make_current()
	player.shake_requested.connect(camera.shake)

	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.bind(player)
	hud.restart_requested.connect(_restart)

	_spawn_wave()


func _enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemies").size()


func _spawn_wave() -> void:
	var n := 5 + floor_no * 2
	for i in n:
		var e := BackstreetThug.new()
		e.rng.seed = rng.randi()
		e.max_hp = 34 + floor_no * 6
		e.hp = e.max_hp
		e.position = map.random_floor_position(rng, player.position, ENEMY_MIN_DIST)
		e.died.connect(_on_enemy_died)
		world.add_child(e)
	hud.floor_no = floor_no
	hud.enemies_left = _enemy_count()
	hud.show_toast("뒷골목 외곽 %d층 — 적 %d명" % [floor_no, n])


func _on_enemy_died(_e: BackstreetThug) -> void:
	player.on_enemy_killed()
	hud.enemies_left = _enemy_count()
	if hud.enemies_left == 0 and player.alive:
		hud.show_toast("구역 정리 완료. 잠시 후 다음 층")
		_next_wave_t = 2.5


func _process(delta: float) -> void:
	if _next_wave_t > 0.0:
		_next_wave_t -= delta
		if _next_wave_t <= 0.0:
			floor_no += 1
			_spawn_wave()


func _restart() -> void:
	get_tree().reload_current_scene()
