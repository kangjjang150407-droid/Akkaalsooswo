extends Node2D
## 진입점: 맵·단테·적·카메라·HUD를 만들고 스테이지 진행을 관리한다.
## 스테이지 구성은 사용자 지정(스테이지 1: 1-1 ~ 1-5).

const ENEMY_MIN_DIST := 140.0
const BOSS_MIN_DIST := 170.0
const STAGES := [
	{"id": "1-1", "area": "뒷골목", "short": "뒷골목", "enemies": [["backstreet_rat", 9]]},
	{"id": "1-2", "area": "뒷골목", "short": "뒷골목", "enemies": [["backstreet_rat", 5], ["head_rat", 3]]},
	{"id": "1-3", "area": "로보토미 코퍼레이션 D-02 지부", "short": "D-02 지부", "enemies": [["g_remnant", 4], ["g_remnant_keen", 2], ["g_manager_old", 1]]},
	{"id": "1-4", "area": "흑단여왕의 사과 · 종말 달력", "short": "흑단·종말", "enemies": [["ebony_apple", 1], ["doom_calendar", 1]]},
	{"id": "1-5", "area": "황금빛의 사과", "short": "황금빛의 사과", "enemies": [["golden_apple", 1]]},
]

var map: BackstreetMap
var world: Node2D
var player: Dante
var camera: GameCamera
var hud: Hud
var stage_index := 0
var hazards: Node2D
var stage_cleared := false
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

	# 적 범위 공격 예고 표시: 바닥 위, 캐릭터 아래
	hazards = Node2D.new()
	hazards.name = "Hazards"
	hazards.add_to_group("hazard_layer")
	add_child(hazards)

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

	start_stage(0)


func _enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemies").size()


func stage_id() -> String:
	return STAGES[stage_index]["id"]


## 스테이지 시작: 남은 적·예고 표시를 치우고 구성대로 적을 배치한다.
func start_stage(index: int) -> void:
	stage_index = clampi(index, 0, STAGES.size() - 1)
	stage_cleared = false
	_next_wave_t = -1.0
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
		e.remove_from_group("bosses")
		e.queue_free()
	for h: Node in hazards.get_children():
		h.queue_free()
	var st: Dictionary = STAGES[stage_index]
	var total := 0
	for row: Array in st["enemies"]:
		for i in int(row[1]):
			var e := Enemy.create(row[0], rng.randi())
			var min_dist := BOSS_MIN_DIST if e.is_boss() else ENEMY_MIN_DIST
			e.position = map.random_floor_position(rng, player.position, min_dist)
			_register(e)
			world.add_child(e)
			total += 1
	hud.area_name = st["short"]
	hud.stage_label = st["id"]
	hud.enemies_left = _enemy_count()
	hud.show_toast("스테이지 %s — %s" % [st["id"], st["area"]])


func _register(e: Enemy) -> void:
	e.died.connect(_on_enemy_died)
	e.summoned.connect(_on_enemy_summoned)


func _on_enemy_summoned(m: Enemy) -> void:
	_register(m)
	hud.enemies_left = _enemy_count()


func _on_enemy_died(_e: Enemy) -> void:
	player.on_enemy_killed()
	hud.enemies_left = _enemy_count()
	if hud.enemies_left == 0 and player.alive and not stage_cleared:
		stage_cleared = true
		if stage_index + 1 < STAGES.size():
			hud.show_toast("스테이지 %s 클리어. 잠시 후 다음 스테이지" % stage_id())
			_next_wave_t = 2.5
		else:
			hud.show_stage_clear("스테이지 1 클리어", "1-1 ~ 1-5 돌파")


func _process(delta: float) -> void:
	if _next_wave_t > 0.0:
		_next_wave_t -= delta
		if _next_wave_t <= 0.0:
			start_stage(stage_index + 1)


func _restart() -> void:
	get_tree().reload_current_scene()
