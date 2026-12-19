extends SceneTree
func _initialize() -> void:
	_run()
func _run() -> void:
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10:
		await physics_frame
	var player: Dante = main.player
	main.start_stage(5)
	for i in 5:
		await physics_frame
	main.hud.close_menu()
	player.max_hp = 99999
	player.hp = 99999
	var hp0 := player.hp
	var t0 := Time.get_ticks_usec()
	var counts := {}
	var reached := 0
	for en: Node in get_nodes_in_group("enemies"):
		(en as Enemy).always_aggro = true
	for f in 900:
		await physics_frame
		player.velocity = Vector2.ZERO
		if f % 30 == 0:
			for en: Node in get_nodes_in_group("enemies"):
				var a := str((en as Enemy).last_ai)
				counts[a] = int(counts.get(a, 0)) + 1
	var ds: Array = []
	for en: Node in get_nodes_in_group("enemies"):
		var d := int(((en as Enemy).global_position - player.global_position).length())
		ds.append(d)
		if d < 60:
			reached += 1
	ds.sort()
	print("15초: 피해 ", hp0 - player.hp, " / 붙은 적 ", reached, "/", ds.size(), " 거리 ", ds, " / 행동 ", counts, " / 흐름장 ", main.map.flow_builds, " / ", (Time.get_ticks_usec() - t0) / 1000, "ms")
	quit()
