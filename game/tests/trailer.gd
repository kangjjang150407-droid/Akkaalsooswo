extends SceneTree
## 트레일러 장면 녹화 (Movie Maker 와 함께 실행). 스테이지 4 는 아직 만들지 않았고, 배경 테마와 적을 직접 깔아 찍는다.
## 실행 예: xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --write-movie out.avi
##          --script res://tests/trailer.gd -- kcorp_lab 4.0 k_drone:3,k_regen_drone:2
## 단테는 죽지 않게 하고(체력·위험 수치를 매 프레임 되돌림) 가장 가까운 적을 향해 다니며 자동으로 공격한다.
## 배경 음악은 끄고(효과음만 녹음) 편집 때 따로 깐다.


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var theme: String = args[0]
	var seconds := float(args[1])
	var spec: String = args[2]
	var far := args.size() > 3 and args[3] == "far"  # 큰 적 하나: 조금 떨어져서 시작
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await physics_frame
	var player: Dante = main.player
	for en: Node in get_nodes_in_group("enemies"):
		en.queue_free()
	main._rebuild_map(theme)
	player.position = main.map.nearest_floor_position(main.map.pixel_size() * Vector2(0.5, 0.5))
	main.camera.reset_smoothing()
	main.hud.visible = false
	for n: Node in get_nodes_in_group("npcs"):
		(n as CanvasItem).visible = false
	GameAudio.stop_music(0.0)
	# 적을 단테 둘레에 고르게 깐다
	var rng := RandomNumberGenerator.new()
	rng.seed = theme.hash()
	var list: Array = []
	for part: String in spec.split(","):
		var kv := part.split(":")
		for i in int(kv[1]) if kv.size() > 1 else 1:
			list.append(kv[0])
	for i in list.size():
		var e := Enemy.create(list[i], rng.randi())
		var ang := TAU * i / list.size() + rng.randf_range(-0.2, 0.2)
		var dist := (95.0 if far else 70.0) + rng.randf_range(0.0, 50.0)
		e.position = main.map.nearest_floor_position(player.position + Vector2(cos(ang) * dist * 1.4, sin(ang) * dist * 0.8))
		e.always_aggro = true
		main._register(e)
		main.world.add_child(e)
	var frames := int(seconds * Engine.physics_ticks_per_second)
	var orbit := rng.randf() * TAU
	for f in frames:
		# 죽지 않게: 체력·즉사 수치를 되돌린다 (영상용)
		player.hp = player.max_hp
		player.bloom = 0
		player.marks.erase("seed")
		player.ampoule = 0
		player.interlock = 0
		if player.sp < -20:
			player.set_sp(0)
		var target: Node2D = null
		var best := 1e9
		for en: Node in get_nodes_in_group("enemies"):
			var d := (en as Node2D).global_position.distance_to(player.global_position)
			if d < best:
				best = d
				target = en
		if target != null:
			var to := target.global_position - player.global_position
			orbit += 0.02
			# 너무 붙으면 옆으로 돌고, 멀면 다가간다
			var mv := to.normalized() if best > 46.0 else to.normalized().rotated(PI * 0.5 * sign(sin(orbit)))
			player.external_move = mv * (1.0 if best > 46.0 else 0.6)
			player.facing = to.normalized()
			if f % 28 == 0:
				player._attack_cd = 0.0
				player.try_attack()
		else:
			player.external_move = Vector2.ZERO
		await physics_frame
	quit()
