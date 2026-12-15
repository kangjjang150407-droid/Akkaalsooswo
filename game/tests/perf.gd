extends SceneTree
## 7단계 성능 측정: 가장 붐비는 스테이지에서 공격·카드·E.G.O 를 계속 쓰며 프레임 시간을 잰다.
## 그래픽 높음/낮음을 각각 잰다. 실행: xvfb-run -a godot --rendering-driver opengl3 --script res://tests/perf.gd
## 주의: 이 환경은 GPU 없이 소프트웨어 렌더링(llvmpipe)이라 실기기 수치가 아니다. 높음/낮음 비교·추세 확인용.

const SECONDS := 6.0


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
	# 적이 가장 많은 스테이지
	var best := 0
	var most := 0
	for i in main.STAGES.size():
		var n := 0
		for row: Array in main.STAGES[i]["enemies"]:
			n += int(row[1])
		if n > most:
			most = n
			best = i
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:  # 스테이지 번호(0부터)를 주면 그 스테이지를 잰다
		best = int(args[0])
		most = 0
		for row: Array in main.STAGES[best]["enemies"]:
			most += int(row[1])
	var keep := Gfx.high
	for high: bool in [true, false]:
		Gfx.set_high(high, self)
		main.start_stage(best)
		for i in 5:
			await physics_frame
		var times: Array[float] = []
		var max_draw := 0
		var max_nodes := 0
		var t0 := Time.get_ticks_usec()
		var last := t0
		var k := 0
		while (Time.get_ticks_usec() - t0) / 1e6 < SECONDS:
			await process_frame
			var now := Time.get_ticks_usec()
			times.append((now - last) / 1000.0)
			last = now
			k += 1
			player.hp = player.max_hp
			player.alive = true
			player.try_attack()
			if k % 20 == 0:
				player.cards.light = Cards.LIGHT_MAX
				player.try_card(k / 20 % Cards.HAND)
			if k % 90 == 0:
				player.ego_cd.clear()
				player.try_ego_id(Ego.SLOTS[0])
			max_draw = maxi(max_draw, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			max_nodes = maxi(max_nodes, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		times.sort()
		var sum := 0.0
		for t in times:
			sum += t
		var avg := sum / times.size()
		print("[%s] 스테이지 %s (적 %d): 평균 %.1fms (%.0f FPS), 95%% %.1fms, 최악 %.1fms, 드로우콜 최대 %d, 노드 최대 %d, 메모리 %.0fMB, 조명 %d개" % [
			"그래픽 높음" if high else "그래픽 낮음", main.STAGES[best]["id"], most, avg, 1000.0 / avg,
			times[int(times.size() * 0.95)], times[-1], max_draw, max_nodes,
			Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, get_nodes_in_group("gfx_light").size()])
	Gfx.set_high(keep, self)
	main.queue_free()
	await create_timer(0.3, true, false, true).timeout
	quit()
