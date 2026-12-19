extends SceneTree
## 게임 PV 장면 녹화 (Movie Maker 와 함께 실행). trailer.gd 와 같지만 카드·E.G.O 를 쓰고, 버스 거울 장면이 있다.
## 실행 예: xvfb-run godot --rendering-driver opengl3 --resolution 1280x720 --fixed-fps 30 --write-movie out.avi
##          --script res://tests/pv.gd -- theme=backstreet sec=4 enemies=backstreet_rat:6 cards=ys_stab,fa_cleave ego=sunshower hud far
##          --script res://tests/pv.gd -- bus_mirror sec=6
## 단테는 죽지 않게 하고(체력·위험 수치를 매 프레임 되돌림) 가장 가까운 적을 향해 다니며 카드를 쓴다. 배경 음악은 편집 때 따로 깐다.

var opt := {}
var low_mode := false


func _initialize() -> void:
	_run()


func _run() -> void:
	for a: String in OS.get_cmdline_user_args():
		var kv := a.split("=")
		opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5:
		await physics_frame
	var player: Dante = main.player
	GameAudio.stop_music(0.0)
	var seconds := float(opt.get("sec", "4"))
	if opt.has("bus_mirror"):
		await _bus_mirror(main, player, seconds)
		quit()
		return
	if opt.has("workbench"):
		await _workbench(main, player, seconds)
		quit()
		return
	if opt.has("dungeon"):
		await _dungeon(main, player, seconds)
		quit()
		return
	if opt.has("diffdungeon"):
		await _diff_dungeon(main, player, seconds)
		quit()
		return
	for en: Node in get_nodes_in_group("enemies"):
		en.queue_free()
	main._rebuild_map(str(opt["theme"]))
	player.position = main.map.nearest_floor_position(main.map.pixel_size() * Vector2(0.5, 0.5))
	main.camera.reset_smoothing()
	main.hud.visible = opt.has("hud")
	for n: Node in get_nodes_in_group("npcs"):
		(n as CanvasItem).visible = false
	var rng := RandomNumberGenerator.new()
	rng.seed = str(opt["theme"]).hash()
	var list: Array = []
	for part: String in str(opt.get("enemies", "")).split(",", false):
		var kv := part.split(":")
		for i in int(kv[1]) if kv.size() > 1 else 1:
			list.append(kv[0])
	var far := opt.has("far")
	for i in list.size():
		var e := Enemy.create(list[i], rng.randi())
		var ang := TAU * i / list.size() + rng.randf_range(-0.2, 0.2)
		var dist := (100.0 if far else 70.0) + rng.randf_range(0.0, 50.0)
		e.position = main.map.nearest_floor_position(player.position + Vector2(cos(ang) * dist * 1.4, sin(ang) * dist * 0.8))
		e.always_aggro = true
		if opt.has("esp"):  # 적 정신력 시작값 (비릿한 웃음 같은 정신력 패시브 장면용)
			e.sp = int(opt["esp"])
		main._register(e)
		main.world.add_child(e)
	# 제작대 아이템 장면: bag=id:개수,... / equip=id+괴문자,... / acts=동작@비율,...
	for part: String in str(opt.get("bag", "")).split(",", false):
		var kv := part.split(":")
		player.inventory.add(kv[0], int(kv[1]) if kv.size() > 1 else 1)
	for part: String in str(opt.get("equip", "")).split(",", false):
		var kv := part.split("+")
		player.inventory.add_instance(kv[0], kv[1] if kv.size() > 1 else "")
		for si in player.inventory.size:
			var sl: Variant = player.inventory.slots[si]
			if sl != null and sl["id"] == kv[0]:
				player.inventory.equip_from(si)
				break
	var acts: Array = []
	for part: String in str(opt.get("acts", "")).split(",", false):
		var kv := part.split("@")
		acts.append([kv[0], int(float(kv[1]) * seconds * Engine.physics_ticks_per_second)])
	for g: String in str(opt.get("gifts", "")).split(",", false):  # E.G.O 기프트 장면
		player.gifts.append(g)
	var cards: Array = str(opt.get("cards", "")).split(",", false)
	var ego := str(opt.get("ego", ""))
	if ego != "":
		player.inventory.grant_ego(ego)
	var frames := int(seconds * Engine.physics_ticks_per_second)
	var orbit := rng.randf() * TAU
	var ci := 0
	for f in frames:
		if player.alive:
			player.hp = player.max_hp
		for act: Array in acts:
			if int(act[1]) == f:
				match str(act[0]):
					"veil": player.try_veil()
					"pill": player.use_item("h_pill")
					"can": player.use_item("n_can")
					"lethal":
						player._invuln_t = 0.0
						player.take_damage(99999)
					"bleed":  # 단테 출혈 (단수어 혈사포 장면)
						player.apply_status("bleed", 45, 3)
					"trem":  # 모든 적에게 진동 (생체 맹독 바이알 장면)
						for en: Node in get_nodes_in_group("enemies"):
							(en as Enemy).apply_status("tremor", 12, 8)
					"kill":  # 가장 가까운 적 하나를 쓰러뜨린다
						var kt: Enemy = null
						for en: Node in get_nodes_in_group("enemies"):
							if (en as Enemy).is_alive() and (kt == null or (en as Node2D).global_position.distance_to(player.global_position) < kt.global_position.distance_to(player.global_position)):
								kt = en
						if kt != null:
							kt.hp = 1
							kt.take_hit(50, (kt.global_position - player.global_position).normalized())
					"low":  # 보스 체력을 30% 아래로 (전부를 보는 시선 장면). 이후엔 10% 아래로만 안 떨어지게
						low_mode = true
						for en: Node in get_nodes_in_group("enemies"):
							var le := en as Enemy
							le.hp = int(le.max_hp * 0.31)
							le.take_hit(int(le.max_hp * 0.03), Vector2.RIGHT)
		player.bloom = 0
		player.marks.erase("seed")
		player.ampoule = 0
		player.interlock = 0
		if player.sp < -20:
			player.set_sp(0)
		for en: Node in get_nodes_in_group("enemies"):  # 장면 도중에 적이 다 죽지 않게
			var enemy := en as Enemy
			if low_mode:
				if enemy.hp < enemy.max_hp * 0.12:
					enemy.hp = int(enemy.max_hp * 0.25)
			elif opt.has("nokeep"):
				pass
			elif enemy.hp < enemy.max_hp * (0.7 if opt.has("tank") else 0.25):
				enemy.hp = int(enemy.max_hp * (0.95 if opt.has("tank") else 0.6))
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
			var mv := to.normalized() if best > 46.0 else to.normalized().rotated(PI * 0.5 * sign(sin(orbit)))
			player.external_move = mv * (1.0 if best > 46.0 else 0.6)
			player.facing = to.normalized()
			if ego != "" and f == int(frames * 0.45):
				player.ego_cd.clear()
				player.try_ego_id(ego)
			elif not cards.is_empty() and f % int(opt.get("every", "34")) == 10:
				player.cards.light = 10.0
				if opt.has("charge"):  # 충전 소모 카드용: 쓰기 직전 충전 횟수
					player.charge_c = int(opt["charge"])
				player.cards.hand[0] = str(cards[ci % cards.size()])
				ci += 1
				player.try_card(0)
		else:
			player.external_move = Vector2.ZERO
		await physics_frame
	quit()


## 버스 안: 단테가 거울 앞으로 걸어가 거울에 비치고, 거울 상점 창이 열린다.
func _bus_mirror(main: Node, player: Dante, seconds: float) -> void:
	main.enter_bus(5)
	player.inventory.add("ahn", 4280)
	await physics_frame
	var mirror: Node2D = null
	for n: Node in get_nodes_in_group("npcs"):
		if (n as Npc).npc_id == "mirror_shop":
			mirror = n
	player.global_position = mirror.global_position + Vector2(-110, 4)
	main.camera.reset_smoothing()
	var frames := int(seconds * Engine.physics_ticks_per_second)
	for f in frames:
		var to := mirror.global_position + Vector2(-24, 14) - player.global_position
		if f < frames * 0.6:
			player.external_move = to.normalized() * (0.7 if to.length() > 6.0 else 0.0)
			if to.length() <= 6.0:
				player.external_move = Vector2.ZERO
				player.facing = Vector2.RIGHT  # 거울 쪽을 본다
		else:
			player.external_move = Vector2.ZERO
			if not main.hud.mirror_panel.visible:
				main.hud.open_mirror_shop()
		await physics_frame


## 버스 제작대: 아이템 구매 목록을 열고 차례로 산 뒤 괴문자를 새긴다.
func _workbench(main: Node, player: Dante, seconds: float) -> void:
	main.enter_bus(5)
	player.inventory.add("ahn", 300000)
	main.hud.visible = true
	await physics_frame
	main.camera.reset_smoothing()
	var frames := int(seconds * Engine.physics_ticks_per_second)
	var steps := {
		int(frames * 0.08): func() -> void: main.open_workbench(),
		int(frames * 0.22): func() -> void: main.hud.choose_menu_text("아이템 구매"),
		int(frames * 0.38): func() -> void: main.hud.choose_menu_text("X사 합금 몽둥이"),
		int(frames * 0.5): func() -> void: main.hud.choose_menu_text("Q사 공격 강화 괴문자"),
		int(frames * 0.62): func() -> void: main.hud.choose_menu_text("K사 앰플"),
		int(frames * 0.72): func() -> void:
			main.hud.close_menu()
			for si in player.inventory.size:
				var sl: Variant = player.inventory.slots[si]
				if sl != null and sl["id"] == "x_club":
					player.inventory.equip_from(si)
			main.open_workbench()
			main.hud.choose_menu_text("괴문자 새기기"),
		int(frames * 0.84): func() -> void: main.hud.choose_menu_text("Q사 공격 강화 괴문자"),
	}
	for f in frames:
		if steps.has(f):
			(steps[f] as Callable).call()
		await physics_frame


## 거울 던전 화면: 갈림길 → 이상한 기척 → 기프트 선택
func _dungeon(main: Node, player: Dante, seconds: float) -> void:
	main.start_dungeon(11)
	player.inventory.add("ahn", 1800)
	player.gifts.append_array(["sharp_spring", "bloodthirst"])
	main.dungeon.path = ["combat", "elite", "shop"]
	main.dungeon.step = 3
	main.dungeon.choices = ["combat", "event", "rest"]
	main.show_dungeon_map()
	main.camera.reset_smoothing()
	var frames := int(seconds * Engine.physics_ticks_per_second)
	var steps := {
		int(frames * 0.34): func() -> void: main.hud.choose_menu_text("이상한 기척"),
		int(frames * 0.64): func() -> void: main._offer_gifts("기척이 사라진 자리에 무언가 남았다.", 3),
	}
	for f in frames:
		if steps.has(f):
			(steps[f] as Callable).call()
		await physics_frame


## 거울 던전 난이도: 난이도 창 → 익스트림 → 11층 제약 고르기 → 제약이 보이는 갈림길
func _diff_dungeon(main: Node, player: Dante, seconds: float) -> void:
	main.camera.reset_smoothing()
	main.open_dungeon_difficulty()
	var frames := int(seconds * Engine.physics_ticks_per_second)
	var steps := {
		int(frames * 0.18): func() -> void:
			main.hud.choose_menu(2)
			main.dungeon.floor_no = 11
			main.show_constraint_pick(),
		int(frames * 0.36): func() -> void: main.hud.choose_menu(7),
		int(frames * 0.46): func() -> void: main.hud.choose_menu(6),
		int(frames * 0.56): func() -> void: main.hud.choose_menu(8),
		int(frames * 0.66): func() -> void: main.hud.choose_menu(8),
		int(frames * 0.78): func() -> void:
			player.gifts.append_array(["eternal_bonfire", "ash_coat"])
			main.hud.choose_menu(9),
	}
	for f in frames:
		if steps.has(f):
			(steps[f] as Callable).call()
		await physics_frame
