extends SceneTree
## 특수 사망 연출 PV 장면 녹화 (Movie Maker 와 함께 실행).
## 실행 예: xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --write-movie out.avi
##          --script res://tests/death_pv.gd -- bloom|seed
## bloom:  알싸한 꽃향기에서 개화 E.G.O::동백의 공격으로 개화 5 → 만개 (동백꽃이 덮는다).
## seed:   노을 자아심도에서 개화 E.G.O::마름의 공격으로 씨앗 5 → 몸에서 나무가 자란다.
## 적의 공격은 연출용으로 대본대로 일으킨다 (AI 를 끄고 공격 연출 + 수치 부여). 배경 음악은 끄고 편집 때 깐다.

const LEAD := 1.2  ## 장면 시작 후 첫 공격까지
const GAP := 0.75  ## 공격 사이
const HOLD := 5.2  ## 사망 연출 뒤 기다림 (느린 화면이라 영상 초 기준)


func _initialize() -> void:
	_run()


var _ts := 1.0  ## 영상의 시간 배율 (히트스톱이 남아 화면이 멈추지 않게 매 틱 되돌린다)


func _wait(main: Node, sec: float) -> void:
	var n := int(sec * Engine.physics_ticks_per_second)
	for i in n:
		Engine.time_scale = _ts
		await physics_frame


func _run() -> void:
	var mode: String = OS.get_cmdline_user_args()[0]
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await physics_frame
	var player: Dante = main.player
	for en: Node in get_nodes_in_group("enemies"):
		en.queue_free()
	var theme: String = {"bloom": "spicy_flowers", "seed": "ego_depth_sunset"}[mode]
	main._rebuild_map(theme)
	player.position = main.map.nearest_floor_position(main.map.pixel_size() * Vector2(0.5, 0.5))
	main.camera.zoom = Vector2(2.4, 2.4)
	main.camera.position = Vector2(0, -14)  # 큰 보스 머리까지 보이게 조금 위로
	main.camera.reset_smoothing()
	main.hud.visible = false
	for n: Node in get_nodes_in_group("npcs"):
		(n as CanvasItem).visible = false
	GameAudio.stop_music(0.0)
	player.facing = Vector2.RIGHT
	await _boss(main, player, mode)
	quit()


func _spawn(main: Node, key: String, at: Vector2) -> Enemy:
	var e := Enemy.create(key, 7)
	e.position = main.map.nearest_floor_position(at)
	main._register(e)
	main.world.add_child(e)
	e.set_physics_process(false)
	return e


## 개화·씨앗: 보스가 다섯 번 때려 수치를 쌓고, 다섯 번째에 특수 사망.
func _boss(main: Node, player: Dante, mode: String) -> void:
	var key := "bloom_camellia" if mode == "bloom" else "withering_dongrang"
	var boss := _spawn(main, key, player.global_position + Vector2(44, -2))
	boss.max_hp = 99999
	boss.hp = 99999
	var fx: Node = player.get_parent()
	var col: Color = BloomDeathVfx.PETAL if mode == "bloom" else Color("#6a9a3a")
	await _wait(main, LEAD)
	for i in 5:
		player.hp = player.max_hp
		var src := boss.global_position
		var to := (player.global_position - src).normalized()
		if i == 4:
			_ts = 0.55  # 마지막 일격부터 느리게
		EnemyAttackVfx.charge(fx, key, src, 0.25, true)
		await _wait(main, 0.25)
		EnemyAttackVfx.swing(fx, key, src, to, 34.0, true)
		await _wait(main, 0.08)
		EnemyAttackVfx.hit_player(fx, key, player.global_position + Vector2(0, -10), to, true, col)
		main.camera.shake(3.0 if i < 4 else 6.0)
		if mode == "bloom":
			player.add_bloom(1)
		else:
			player.add_mark("seed", 1)
		if i < 4:
			# 단테가 맞받아친다
			player.facing = -to
			player._attack_cd = 0.0
			player.try_attack()
			await _wait(main, GAP)
	await _wait(main, HOLD)
	_ts = 1.0
	Engine.time_scale = 1.0
