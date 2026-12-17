extends SceneTree
## 리카르도 강력한 공격(광역기) 예고 영상 녹화 (Movie Maker 와 함께 실행). 스테이지에는 넣지 않는다.
## 실행: xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --write-movie out.avi
##       --script res://tests/ricardo_pv.gd
## 흐름 (사용자 제공 스킬 영상의 모션을 따름): 몸 낮춰 돌진 → 멈춤 → 웅크려 주먹을 끌어올리며 기운을 모음 (얼굴로 다가감)
##   → 화면이 빠지며 상대 쪽 땅을 내리쳐 대폭발 → 보라 결정·불꽃·번개 → 일어섬 → 암전 + 이름 자막.

var _ts := 1.0
var _fade: ColorRect
var _title: Label
var _sub: Label


func _initialize() -> void:
	_run()


func _wait(sec: float) -> void:
	var n := int(sec * Engine.physics_ticks_per_second)
	for i in n:
		_tick()
		await physics_frame


func _tween_wait(sec: float, step: Callable) -> void:
	var n := maxi(1, int(sec * Engine.physics_ticks_per_second))
	for i in n:
		_tick()
		step.call(float(i + 1) / n)
		await physics_frame


var _world: Node


## 매 틱: 시간 배율 유지 + 예고편이라 피해 숫자·상태 글자는 지운다
func _tick() -> void:
	Engine.time_scale = _ts
	if _world:
		for c: Node in _world.get_children():
			if c is DamageNumber:
				c.queue_free()


func _run() -> void:
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await physics_frame
	var player: Dante = main.player
	for en: Node in get_nodes_in_group("enemies"):
		en.queue_free()
	main._rebuild_map("kcorp_lab_ruined")
	player.position = main.map.nearest_floor_position(main.map.pixel_size() * Vector2(0.5, 0.5))
	main.hud.visible = false
	for n: Node in get_nodes_in_group("npcs"):
		(n as CanvasItem).visible = false
	GameAudio.stop_music(0.0)
	_world = main.world
	player.max_hp = 99999
	player.hp = 99999
	player.facing = Vector2.LEFT
	var stop_at := player.position + Vector2(-40, 0)
	var start_at := player.position + Vector2(-150, 0)
	var boss := Enemy.create("ricardo", 7)
	boss.position = start_at
	main._register(boss)
	main.world.add_child(boss)
	boss.set_physics_process(false)
	boss.max_hp = 99999
	boss.hp = 99999
	var spr: AnimatedSprite2D = boss.get("_sprite")
	spr.flip_h = false
	_overlay()
	var cam: Camera2D = main.camera
	cam.limit_left = -100000
	cam.limit_top = -100000
	cam.limit_right = 100000
	cam.limit_bottom = 100000
	cam.position_smoothing_enabled = false
	var wide := (stop_at + player.position) * 0.5 + Vector2(0, -20) - player.position
	cam.position = wide + Vector2(-30, 0)
	cam.zoom = Vector2(3.0, 3.0)
	cam.reset_smoothing()
	_fade.color.a = 1.0
	spr.play("dash")
	await _tween_wait(0.4, func(q: float) -> void: _fade.color.a = 1.0 - q)
	# 1) 몸을 낮춰 돌진 (모피가 뒤로 끌림)
	spr.play("dash")
	await _tween_wait(0.7, func(q: float) -> void:
		boss.position = start_at.lerp(stop_at, 1.0 - pow(1.0 - q, 2.0))
		cam.position = (wide + Vector2(-30, 0)).lerp(wide, q))
	# 2) 멈춰 선다
	spr.play("idle")
	await _wait(0.45)
	# 3) 넓게 웅크려 주먹을 끌어올림 → 카메라가 얼굴로 다가가며 보라 기운이 모인다 (느린 화면)
	var face := boss.global_position + Vector2(0, -22) - player.global_position
	_ts = 0.5
	boss.ricardo_strong()
	spr.play("charge")
	await _tween_wait(0.42, func(q: float) -> void:
		var e := 1.0 - pow(1.0 - q, 3.0)
		cam.position = wide.lerp(face, e)
		cam.zoom = Vector2.ONE * lerpf(3.0, 5.2, e))
	while str(boss.get("_pose_anim")) != "slam":  # 실제로 터지는 순간까지 웅크린 채
		_tick()
		await physics_frame
	# 4) 내리친다: 화면이 확 빠지며 단테 쪽 땅에서 대폭발
	spr.play("slam")
	cam.position = wide + Vector2(10, -4)
	cam.zoom = Vector2(2.7, 2.7)
	await _wait(0.6)
	_ts = 0.8
	await _wait(1.0)
	_ts = 1.0
	await _wait(0.5)
	# 5) 일어선다
	spr.play("idle")
	await _wait(0.7)
	# 암전 + 이름 자막
	await _tween_wait(0.5, func(q: float) -> void: _fade.color.a = q)
	await _tween_wait(0.6, func(q: float) -> void:
		_title.modulate.a = q
		_sub.modulate.a = q)
	await _wait(1.6)
	Engine.time_scale = 1.0
	quit()


func _overlay() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	root.add_child(layer)
	var vs := Vector2(640, 360)
	for y in [0.0, vs.y - 40.0]:  # 위아래 검은 띠
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.position = Vector2(0, y)
		bar.size = Vector2(vs.x, 40)
		layer.add_child(bar)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.size = vs
	layer.add_child(_fade)
	_title = _label("리카르도", 44, Color("#d86aff"), 150)
	_sub = _label("강력한 공격", 22, Color("#f0c040"), 205)
	layer.add_child(_title)
	layer.add_child(_sub)


func _label(text: String, size: int, col: Color, y: float) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UiTheme.font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, y - size * 0.5)
	l.size = Vector2(640, size + 8)
	l.modulate.a = 0.0
	return l
