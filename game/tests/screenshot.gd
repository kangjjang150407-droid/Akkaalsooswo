extends SceneTree
## 화면 확인용 스크린샷. 실제 렌더러가 필요하다 (가상 디스플레이 xvfb 사용).
## 실행 예: xvfb-run godot --path game --resolution 1200x540 --script res://tests/screenshot.gd -- out.png [inventory]


func _initialize() -> void:
	_run()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if args.size() > 0 else "user://shot.png"
	var mode := args[1] if args.size() > 1 else "field"
	var clean := mode.ends_with("_clean")  # 홍보 이미지용: HUD·피해 숫자 없이 장면만
	mode = mode.trim_suffix("_clean")
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 10:
		await physics_frame
	var player: Dante = main.player
	player.inventory.add("h_pill", 3)
	player.inventory.add("n_can", 7)
	if mode == "busfield":  # 1-1 을 정리하면 필드에 버스가 도착
		main.start_stage(0)
		for i in 2:
			await physics_frame
		for en: Node in get_nodes_in_group("enemies"):
			(en as Enemy).take_hit(99999, Vector2.RIGHT)
		for i in 40:
			await physics_frame
	if mode == "busview":  # 버스 안: 단테를 베르길리우스 옆에 세운다
		player.position = main.map.cell_to_world(BackstreetMap.BUS_VERGILIUS) + Vector2(-26, 0)
	# "theme:이름" — 스테이지에 연결하지 않은 배경 테마 미리보기 (적·HUD 없이, 맵 가운데)
	if mode.begins_with("theme:"):
		for en: Node in get_nodes_in_group("enemies"):
			en.queue_free()
		main._rebuild_map(mode.substr(6))
		var fx := float(args[2]) if args.size() > 2 else 0.5
		player.position = main.map.nearest_floor_position(main.map.pixel_size() * Vector2(fx, 0.42))
		main.camera.reset_smoothing()
		main.hud.visible = false
		for n: Node in get_nodes_in_group("npcs"):
			(n as CanvasItem).visible = false
		for i in 20:
			await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out)
		print("saved ", out)
		quit()
		return
	# "vfx:이름" — HUD 없이 그 연출을 단테 앞에 띄우고 여러 순간을 out_0.png, out_1.png ... 로 저장 (VFX 확인용)
	if mode.begins_with("vfx:"):
		await _vfx_frames(main, player, mode.substr(4), out)
		quit()
		return
	# "stage3" 처럼 주면 그 스테이지(0부터)로 바꾸고 적을 주위에 모아 찍는다
	if mode.begins_with("stage"):
		main.start_stage(int(mode.substr(5)))
		for i in 2:
			await physics_frame
		var k := 0
		for en: Node in get_nodes_in_group("enemies"):
			var ang := -0.9 + k * 0.55
			(en as Node2D).global_position = player.global_position + Vector2(cos(ang) * (50 + (k % 3) * 22), sin(ang) * 40)
			k += 1
	# 적 하나를 앞에 세우고 공격 장면을 찍는다
	var enemies := get_nodes_in_group("enemies")
	if enemies.size() > 1 and not mode.begins_with("stage") and not mode.begins_with("bus"):
		var e: Enemy = enemies[0]
		e.global_position = player.global_position + Vector2(18, 2)
		var e2: Enemy = enemies[1]
		e2.global_position = player.global_position + Vector2(60, -30)
	# 조이스틱을 누른 상태를 보여준다
	var hud: Hud = main.hud
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.pressed = true
	t.position = hud._joy_zone.position + Vector2(64, hud._joy_zone.size.y - 64)
	root.push_input(t, true)
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = t.position + Vector2(22, -8)
	root.push_input(d, true)
	for i in 30:
		await physics_frame
	player.external_move = Vector2.ZERO
	player.facing = Vector2.RIGHT
	player._attack_cd = 0.0
	if mode in Dante.SUMMONS:  # 예: heathcliff → 그 수감자 차례로 공격
		player._summon_index = Dante.SUMMONS.find(mode)
	if mode != "busfield":
		player.try_attack()
	if mode == "status":  # 상단에 상태 효과 세 가지를 표시
		player.apply_status("burn", 2, 3)
		player.apply_status("bleed", 3, 3)
		player.apply_status("rupture", 3, 2)
	if mode == "pause_admin":
		Codes.admin = true
		Codes._loaded = true
		hud._toggle_pause()
	if mode == "stage_select":
		Codes.admin = true
		Codes._loaded = true
		hud._toggle_pause()
		hud.open_stage_select()
	if mode == "code":
		hud._toggle_pause()
		hud.open_code_panel()
		hud._code_edit.text = "I♡ICB"
		hud._code_result.text = "안 100개를 받았습니다."
	if mode == "inventory":
		hud._toggle_inventory()
		hud.inventory_panel._select(0)
	if mode == "workbench":  # 버스 제작대: 아이템 구매 목록
		player.inventory.add("ahn", 45000)
		main.bus_next = 5
		main.open_workbench()
		hud.choose_menu_text("아이템 구매")
	if mode == "dungeon_map":  # 거울 던전 갈림길
		main.start_dungeon(11)
		player.gifts.append("sharp_spring")
		main.dungeon.path = ["combat", "shop"]
		main.dungeon.step = 2
		main.show_dungeon_map()
	if mode == "dungeon_diff":  # 거울 던전 난이도 고르기
		main.open_dungeon_difficulty()
	if mode == "dungeon_constraint":  # 익스트림 11층 제약 고르기
		main.start_dungeon(11, "extreme")
		main.dungeon.floor_no = 11
		main.take_constraint("hp_down")
		main.take_constraint("enemy_hp")
		main.take_constraint("enemy_hp")
		main.show_constraint_pick("제약 '적 체력 +30%' 을(를) 받았다.")
	if mode == "dungeon_xmap":  # 익스트림 지도 (층 15칸)
		main.start_dungeon(11, "extreme")
		main.dungeon.floor_no = 12
		main.dungeon.constraints = ["hp_down", "status_x2", "status_x2", "enemy_hp", "enemy_shield", "sp_dmg_x2", "no_first_stagger", "shop_x2", "enemy_sp", "sp_max_down"]
		player.gifts.append("sharp_spring")
		player.gifts.append("ash_coat")
		main.show_dungeon_map()
	if mode == "dungeon_shop":
		main.start_dungeon(11)
		player.inventory.add("ahn", 500)
		main.dungeon.choices = ["shop"]
		main._enter_room("shop")
	if mode == "dungeon_gift":
		main.start_dungeon(11)
		player.gifts.append("sharp_spring")
		main._offer_gifts("정예를 쓰러뜨렸다.")
	if mode == "dungeon_clear":  # 일반 전투 방 정리 (고난이 붙은 보상)
		main.start_dungeon(11)
		main.dungeon.hardships = ["might", "toughness"]
		main.dungeon.rng.seed = 4
		main.dungeon.current = "combat"
		main._dungeon_room_cleared()
	if mode == "dungeon_card":
		main.start_dungeon(int(args[2]) if args.size() > 2 else 11, "extreme")
		if args.size() > 3:  # 제약 칸과 겹치지 않는지
			main.dungeon.constraints = ["hp_down", "status_x2", "status_x2", "enemy_hp", "enemy_shield", "sp_dmg_x2", "no_first_stagger", "shop_x2", "enemy_sp", "sp_max_down"]
		main._offer_card("층 보스를 쓰러뜨렸다.")
	if mode == "dungeon_event":
		main.start_dungeon(11)
		main.dungeon.choices = ["event"]
		main._enter_room("event")
	if mode == "stagger":  # 정예 방에서 보스가 흐트러진 장면
		main.start_dungeon(11)
		main.dungeon.choices = ["elite"]
		main.show_dungeon_map()
		player.gifts.append_array(["wishing_power", "sharp_spring", "bloodthirst"])
		hud.choose_menu_text("정예")
		for i in 2:
			await physics_frame
		var b := get_nodes_in_group("bosses")[0] as Enemy
		b.global_position = player.global_position + Vector2(40, 0)
		while not b.is_staggered():
			b.take_hit(40, Vector2.RIGHT)
	if mode == "tutorial":  # 파우스트 튜토리얼 창 (글자 연출 끝난 상태)
		main.hud.open_tutorial(Tutorial.PAGES)
		main.hud.tutorial_panel.next_page()
	if mode == "identity_deck":  # 인격 카드를 얻은 뒤 도상구축 창 (인격 카드 줄이 보이게 아래로)
		main.grant_identities("1")
		main.grant_identities("2")
		hud.close_dialog()
		main.enter_bus(5)
		await physics_frame
		hud.open_deck()
		await process_frame
		var sc := hud.deck_panel._rows.get_parent() as ScrollContainer
		sc.scroll_vertical = 10000
	if mode == "identity_fight":  # 전투: 인격 카드 손패 + 피냐타 파티 소환 + 적 머리 위 출혈·파열
		main.grant_identities("1")
		main.grant_identities("2")
		hud.close_dialog()
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(30 + k * 16, (k % 2) * 10 - 5)
			(e as Enemy).max_hp = 999
			(e as Enemy).hp = 999
			k += 1
		player.facing = Vector2.RIGHT
		player.cards.light = 5.0
		player.cards.hand = ["id_fa_lobotomy", "id_hl_kkk", "id_si_mariachi"]
		player.try_card(0)
		player.cards.light = 5.0
		player.cards.hand[0] = "id_gr_gcorp"
		player.try_card(1)
		player.cards.light = 5.0
		player.cards.hand[1] = "id_ou_gcorp"
		player.stagger = player.stagger_max() * 0.45
		player.try_card(2)
		player.cards.hand[2] = "id_si_mariachi"
		player.cards.light = 4.0
		for i in 3:
			await process_frame
	if mode == "deck":  # 도상구축 창
		main.enter_bus(5)
		await physics_frame
		hud.open_deck()
	if mode == "mirror_shop":  # 거울 상점 창 (미연결 — 확인용으로만 띄움)
		main.enter_bus(5)
		await physics_frame
		player.inventory.add("ahn", 3000)
		var shop := MirrorShopPanel.new()
		hud.add_child(shop)
		shop.bind(player)
		shop.open()
		shop.buy("id_ou_gcorp")
	if mode == "cards":  # 전투 중 손패
		main.start_stage(0)
		for i in 3:
			await physics_frame
		player.cards.light = 3.4
	if mode == "fx":  # 방패 고리 + 처치 셰이더(흩어짐) + 카드 연출
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(36 + k * 14, (k % 2) * 10 - 5)
			k += 1
		player.facing = Vector2.RIGHT
		player.cards.light = 5.0
		player.cards.hand[0] = "is_guard"
		player.cards.hand[1] = "ry_slash"
		player.try_card(0)
		player.try_card(1)
		for e: Node in get_nodes_in_group("enemies"):
			(e as Enemy).take_hit(9999, Vector2.RIGHT)
			break
		for i in 36:
			await physics_frame
	if mode == "emitter":  # E.G.O 표상 방출기 사용 직후
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(70, 0).rotated(k * 0.9)
			k += 1
		player.try_ego_id(Ego.SLOTS[1])
		for i in 12:
			await physics_frame
	if mode == "samra":  # E.G.O 삼라염상 사용 직후 (불꽃 베기 + 화상)
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(60 + k * 30, -20 + (k % 3) * 20)
			(e as Enemy).max_hp = 999
			(e as Enemy).hp = 999
			k += 1
		player.try_ego_id(Ego.SLOTS[3])
		for i in 9:
			await physics_frame
	if mode == "heohwan":  # E.G.O 허환경 사용 직후 (칼날 회전 + 금화 + 침잠)
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(55, 0).rotated(k * 0.9)
			(e as Enemy).max_hp = 999
			(e as Enemy).hp = 999
			k += 1
		player.inventory.toggle_ego("la_sangre_de_sancho")
		player.inventory.toggle_ego("heohwangyeong")
		player.try_ego(2)
		for i in 7:
			await physics_frame
	if mode == "ego_bag":  # 가방: E.G.O 장착 목록
		main.start_stage(0)
		for i in 3:
			await physics_frame
		for eid: String in Ego.SLOTS:  # 보상 E.G.O 까지 전부 가진 상태 (관리자처럼)
			player.inventory.grant_ego(eid)
		player.inventory.toggle_ego("representation_emitter")
		player.inventory.toggle_ego("chains_of_others")
		main.hud._toggle_inventory()
		await process_frame
		main.hud.inventory_panel._select_ego("heohwangyeong")
		for i in 3:
			await process_frame
	if mode == "chains":  # E.G.O 타인의 사슬 사용 직후
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(50 + k * 18, -40 + (k % 4) * 25)
			(e as Enemy).max_hp = 999
			(e as Enemy).hp = 999
			k += 1
		player.try_ego_id(Ego.SLOTS[4])
		for i in 8:
			await physics_frame
	if mode == "sancho":  # E.G.O 라 샹그레 데 산초 사용 직후
		main.start_stage(0)
		for i in 3:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(80 + k * 30, -20 + (k % 3) * 20)
			k += 1
		player.hp = 50
		player.try_ego_id(Ego.SLOTS[2])
		for i in 15:
			await physics_frame
	if mode.begins_with("rewind"):  # 시계 되감기: rewind8 처럼 주면 8프레임 뒤 장면
		main.start_stage(0)
		for i in 3:
			await physics_frame
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(500, 300)
		player._snaps = [{"hp": 100, "sp": 0, "status": {}, "damage_down": 0.0, "freeze_hits": 0}]
		player.hp = 35
		player.try_rewind()
		for i in int(mode.substr(6)):
			await process_frame
	if mode == "ego":  # E.G.O 오감도 사용 직후
		main.start_dungeon(11)
		main.dungeon.choices = ["combat"]
		main.show_dungeon_map()
		hud.choose_menu_text("전투")
		for i in 2:
			await physics_frame
		var k := 0
		for e: Node in get_nodes_in_group("enemies"):
			(e as Node2D).global_position = player.global_position + Vector2(60, 0).rotated(k * 1.3)
			k += 1
		player.try_ego_id(Ego.SLOTS[0])
		for i in 14:
			await physics_frame
	if clean:
		main.hud.visible = false
		var stack: Array[Node] = [root]
		while not stack.is_empty():
			var nd: Node = stack.pop_back()
			if nd is DamageNumber:
				nd.queue_free()
			else:
				stack.append_array(nd.get_children())
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png(out)
	print("saved ", out, " ", img.get_size(), " viewport=", root.get_visible_rect().size)
	quit()


func _vfx_frames(main: Node, player: Dante, name: String, out: String) -> void:
	main.start_stage(int(OS.get_environment("VFX_STAGE")) if OS.has_environment("VFX_STAGE") else 0)  # 홍보 이미지용 배경 선택
	for i in 3:
		await physics_frame
	main.hud.visible = false
	var k := 0
	for e: Node in get_nodes_in_group("enemies"):
		(e as Enemy).max_hp = 99999
		(e as Enemy).hp = 99999
		(e as Node2D).global_position = player.global_position + (Vector2(34, 2) if k == 0 else Vector2(55, 0).rotated(k * 1.1) if k < 5 else Vector2(900, 900))
		(e as Enemy).set_physics_process(false)
		k += 1
	player.facing = Vector2.RIGHT
	var fx: Node = player.get_parent()
	var at := player.global_position + Vector2(24, -10)
	if name.begins_with("sk_"):  # 기본 수감자 카드 스킬 연출 + 스킬 동작
		var sk := name.substr(3)
		var cid := ""
		for c: String in Cards.DEFS.keys():
			if str(Cards.DEFS[c]["sinner"]) == sk and not Cards.is_identity(c):
				cid = c
		player._show_strike(sk, "", true)
		SinnerSkillVfx.spawn(fx, sk, player.global_position, Vector2.RIGHT, float(Cards.DEFS[cid].get("range", 24.0)))
	if name.begins_with("en_"):  # 적 공격 연출: en_적키 — 오른쪽 적이 단테를 향해 휘두르고 맞힌다
		var ek := name.substr(3)
		var src := player.global_position + Vector2(34, 2)
		EnemyAttackVfx.charge(fx, ek, src + Vector2(-8, 0), 0.12, false)
		EnemyAttackVfx.swing(fx, ek, src, Vector2.LEFT, 28.0, ek.contains("mid") or ek.contains("boss"))
		EnemyAttackVfx.hit_player(fx, ek, player.global_position + Vector2(0, -10), Vector2.LEFT, false, Enemy.STATUS_COLORS["bleed"])
	if name == "kr_nail":  # 크로머 못 박기
		EnemyAttackVfx.swing(fx, "kromer", player.global_position + Vector2(34, 2), Vector2.LEFT, 30.0, true, "nail")
	if name.begins_with("hz_"):  # 범위 공격 발동: hz_ring / hz_erupt / hz_smash / hz_line
		EnemyAttackVfx.hazard(fx, name.substr(3), player.global_position + Vector2(40, 0), {"hz_ring": Color("#d8d0ff"), "hz_nail": Color("#f0d060"), "hz_devour": Color("#ff3a3a")}.get(name, Color("#e0a060")), 30.0, Vector2.RIGHT, 90.0)
	match name:
		"slash": SlashVfx.spawn(fx, at, Vector2.RIGHT, Color(1, 0.85, 0.7), 26.0)
		"thrust": SlashVfx.spawn_thrust(fx, player.global_position + Vector2(6, -10), Vector2.RIGHT, Color(0.7, 0.85, 1.0), 40.0)
		"impact": SlashVfx.spawn_impact(fx, at, Vector2.RIGHT, Color(1, 0.8, 0.5), 18.0)
		"hit": HitSpark.spawn(fx, at, Color(1, 0.85, 0.5))
		"frenzy": FrenzyVfx.spawn(fx, at, Vector2.RIGHT)
		"mariachi": MariachiVfx.spawn(fx, at, Vector2.RIGHT)
		"outis": OutisRoarVfx.spawn(fx, player.global_position + Vector2(0, -6), 46.0, Vector2.RIGHT)
		"gregor": GregorRipVfx.spawn(fx, at, Vector2.RIGHT)
		"faust": FaustChanceVfx.spawn(fx, at, Vector2.RIGHT)
		"execute":  # 처단 (쥐는 자 파우스트)
			player._show_strike("faust", "id_fa_grip", true)
			FaustExecuteVfx.spawn(fx, at, Vector2.RIGHT)
		"purge":  # 자멸적 정화 (쥐어들 자 싱클레어)
			player._show_strike("sinclair", "id_si_grip", true)
			SinclairPurgeVfx.spawn(fx, at, Vector2.RIGHT)
		"judge":  # 광적인 심판 (N사 중간망치 돈키호테)
			player._show_strike("don_quixote", "id_dq_mittel", true)
			DqJudgeVfx.spawn(fx, at, Vector2.RIGHT)
		"purge_me":  # 이단 말살 (N사 큰 망치 뫼르소)
			player._show_strike("meursault", "id_me_gross", true)
			MeursaultPurgeVfx.spawn(fx, at, Vector2.RIGHT)
		"condemn":  # 미약한 단죄 (N사 작은 망치 히스클리프)
			player._show_strike("heathcliff", "id_hc_klein", true)
			HeathcliffCondemnVfx.spawn(fx, at, Vector2.RIGHT)
		"iron":  # 철의 단죄 (N사 중간 망치 로쟈)
			player._show_strike("rodya", "id_ro_mittel", true)
			RodyaJudgeVfx.spawn(fx, at, Vector2.RIGHT)
		"sunshower":  # 퍼져라! (로보토미 E.G.O::여우비 히스클리프)
			player._show_strike("heathcliff", "id_hc_sunshower", true)
			HeathcliffSunshowerVfx.spawn(fx, at, Vector2.RIGHT)
		"chef":  # 무엇이든 요리할 수 있지 (료.고.파. 주방장 료슈, 미리보기)
			player._show_strike("ryoshu", "id_ry_chef", true)
			RyoshuChefVfx.spawn(fx, at, Vector2.RIGHT)
		"butcher":  # 재료 해체 (료.고.파. 조수 그레고르, 미리보기)
			player._show_strike("gregor", "id_gr_souschef", true)
			GregorButcherVfx.spawn(fx, at, Vector2.RIGHT)
		"contempt": player.try_ego_id("contempt_awe")
		"scan", "syringe":  # K사 드론 / 해킹당한 K사 재생 드론 공격
			var dk := "k_drone" if name == "scan" else "k_regen_drone"
			var dr := Enemy.create(dk, 7)
			player.get_parent().add_child(dr)
			dr.global_position = player.global_position + Vector2(80, -10)
			dr.set_physics_process(false)
			player._invuln_t = 9999.0
			dr._begin_windup(player, player.global_position - dr.global_position)
			var h0: EnemyHazard = null
			for n: Node in dr._hazard_parent().get_children():
				if n is EnemyHazard:
					h0 = n
			if h0:
				h0.telegraph = 0.2
				h0._t = 0.0
		"gmgr":  # 노쇠한 G사 부장 충격파 (실제 예고 → 발동 경로)
			var gm := Enemy.create("g_manager_old", 7)
			player.get_parent().add_child(gm)
			gm.global_position = player.global_position + Vector2(40, -4)
			gm.set_physics_process(false)
			player._invuln_t = 9999.0
			gm._begin_windup(player, player.global_position - gm.global_position)
			for n: Node in gm._hazard_parent().get_children():
				if n is EnemyHazard:
					(n as EnemyHazard).telegraph = 0.35
					(n as EnemyHazard)._t = 0.0
		"ricardo_punch":  # 리카르도 일반 공격 (미배치, 미리보기)
			var rc := Enemy.create("ricardo", 7)
			player.get_parent().add_child(rc)
			rc.global_position = player.global_position + Vector2(-36, 0)
			rc.set_physics_process(false)
			player._invuln_t = 9999.0
			var rs: AnimatedSprite2D = rc.get("_sprite")
			rs.flip_h = false
			rs.play("attack")
			RicardoPunchVfx.spawn(fx, rc.global_position, Vector2.RIGHT, 34.0)
		"pearl":  # 걷는 진주 공격 (그림 + 점액 연출)
			var wp := Enemy.create("walking_pearl", 7)
			player.get_parent().add_child(wp)
			wp.global_position = player.global_position + Vector2(-44, 0)
			wp.set_physics_process(false)
			player._invuln_t = 9999.0
			var ws: AnimatedSprite2D = wp.get("_sprite")
			ws.flip_h = false
			ws.play("attack")
			PearlVfx.spawn(fx, "attack", wp.global_position, Vector2.RIGHT, 46.0)
		"legs":  # 키다리 요정: 초록 구슬 예비 동작 → 긴 다리 찌르기(초록 궤적·피 터짐·흙먼지·돌 파편) → 다리를 치켜듦 + 회복
			var lf := Enemy.create("long_legs_fairy", 7)
			player.get_parent().add_child(lf)
			lf.global_position = player.global_position + Vector2(-62, 0)
			lf.set_physics_process(false)
			player._invuln_t = 9999.0
			var lfs: AnimatedSprite2D = lf.get("_sprite")
			lfs.flip_h = false
			lfs.play("windup")
			var lcv := LongLegsVfx.spawn(lf, "charge", lf.global_position, Vector2.RIGHT, 0.0, 0.6)
			lcv.position = Vector2(-20, -62)
			var tr := get_root().get_tree()
			tr.create_timer(0.6).timeout.connect(func() -> void:
				lfs.play("attack")
				EnemyAttackVfx.swing(fx, "long_legs_fairy", lf.global_position, Vector2.RIGHT, 66.0, false))
			tr.create_timer(0.75).timeout.connect(func() -> void:
				LongLegsVfx.spawn(fx, "drain", player.global_position + Vector2(0, -12), Vector2.LEFT))
		"fox":  # 떠돌이 여우: 청록 돌진 → 털 바퀴 회전
			var sf := Enemy.create("stray_fox", 7)
			player.get_parent().add_child(sf)
			sf.global_position = player.global_position + Vector2(-80, 0)
			sf.set_physics_process(false)
			player._invuln_t = 9999.0
			var sfs: AnimatedSprite2D = sf.get("_sprite")
			sfs.flip_h = false
			sfs.play("attack")
			var dv := FoxVfx.spawn(sf, "dash", sf.global_position, Vector2.RIGHT)
			dv.position = Vector2(0, -8)
			sf.create_tween().tween_property(sf, "global_position", player.global_position + Vector2(-24, 0), 0.3)
			get_root().get_tree().create_timer(0.3).timeout.connect(func() -> void: FoxVfx.spawn(fx, "spin", player.global_position + Vector2(-8, -10), Vector2.RIGHT))
		"fish", "fish_cannon":  # 단수어: 피 광선 (일반 공격) / 혈사포 예고 → 발사 (강력한 공격)
			var df := Enemy.create("dansu_fish", 7)
			player.get_parent().add_child(df)
			df.global_position = player.global_position + Vector2(-90, 0)
			df.set_physics_process(false)
			player._invuln_t = 9999.0
			var dfs: AnimatedSprite2D = df.get("_sprite")
			dfs.flip_h = false
			var mouth := df.global_position + Vector2(28, -24)
			var aim := player.global_position + Vector2(0, -10)
			if name == "fish":
				dfs.play("attack")
				DansuVfx.spawn(fx, "beam", mouth, aim - mouth, (aim - mouth).length())
			else:
				dfs.play("windup")
				var cv := DansuVfx.spawn(df, "charge", df.global_position, Vector2.RIGHT, 0.0, 0.5)
				cv.position = Vector2(26, -26)
				get_root().get_tree().create_timer(0.5).timeout.connect(func() -> void:
					dfs.play("attack")
					DansuVfx.spawn(fx, "cannon", mouth, aim - mouth, (aim - mouth).length()))
		"spiral":  # 경멸의 나선 공격 (그림 + 광선 연출)
			var cs := Enemy.create("contempt_spiral", 7)
			player.get_parent().add_child(cs)
			cs.global_position = player.global_position + Vector2(-90, 0)
			cs.set_physics_process(false)
			player._invuln_t = 9999.0
			var css: AnimatedSprite2D = cs.get("_sprite")
			css.flip_h = false
			css.play("attack")
			SpiralVfx.spawn(fx, "attack", cs.global_position, Vector2.RIGHT, 96.0)
		"spiral_gaze":
			SpiralVfx.spawn(fx, "gaze", player.global_position + Vector2(-30, -34))
			SpiralVfx.spawn(fx, "gaze_burst", player.global_position + Vector2(30, -12))
		"buddha":  # 나는 비워내느니: 조준 원 → 적중
			var rb := Enemy.create("red_buddha", 7)
			player.get_parent().add_child(rb)
			rb.global_position = player.global_position + Vector2(-110, -10)
			rb.set_physics_process(false)
			player._invuln_t = 9999.0
			RedBuddhaVfx.spawn(fx, "scope", rb.global_position + Vector2(0, -30), player, 0.6)
			get_root().get_tree().create_timer(0.6).timeout.connect(func() -> void: RedBuddhaVfx.spawn(fx, "strike", player.global_position + Vector2(0, -10)))
		"buddha_death":
			RedBuddhaVfx.spawn(fx, "karma_death", player.global_position + Vector2(0, -12))
		"spiral_all":
			SpiralVfx.spawn(fx, "all_seeing", player.global_position + Vector2(0, -12))
		"spiral_awaken":
			SpiralVfx.spawn(fx, "awaken", player.global_position + Vector2(0, -24))
		"pearl_larva":
			PearlVfx.spawn(fx, "larva", player.global_position + Vector2(0, -12))
		"butterfly":  # 지옥나비의 꿈 (화상 기프트)
			ButterflyFx.spawn(fx, player.global_position + Vector2(-40, -16), player.global_position + Vector2(40, -10))
		"pearl_venom":
			PearlVfx.spawn(fx, "venom", player.global_position + Vector2(-40, -8), Vector2.RIGHT, 0.0, player.global_position + Vector2(40, -8))
		"libdeath":  # 도서관 사망 (노란 빛 조각)
			for e: Node in get_nodes_in_group("enemies"):
				(e as Enemy).library_death = true
				(e as Enemy).take_hit(999999, Vector2.RIGHT)
			LibraryDeathVfx.spawn(fx, player.global_position, player._sprite.sprite_frames.get_frame_texture(player._sprite.animation, player._sprite.frame), player._sprite.position + player._sprite.offset, player._sprite.flip_h)
			player._sprite.visible = false
		"bloom":  # 개화 5 → 동백꽃으로 뒤덮여 사망
			player.add_bloom(5)
		"seed":  # 씨앗 5 → 나무들이 몸에 자라나 사망
			player.add_mark("seed", 5)
		"crow": player.try_ego_id("crow_eye_view")
		"emitter": player.try_ego_id("representation_emitter")
		"sancho": player.try_ego_id("la_sangre_de_sancho")
		"samra": player.try_ego_id("samra_yeomsang")
		"chains": player.try_ego_id("chains_of_others")
		"heohwan": player.try_ego_id("heohwangyeong")
		"bodysack": player.try_ego_id("bodysack")
		"harpoon": player.try_ego_id("snagharpoon")
		"cast": player.try_ego_id("what_is_cast")
		"branch":
			for e: Node in get_nodes_in_group("enemies"):
				(e as Enemy).sp = -10  # 정신력 0 미만: 추가 피해 연출
			player.try_ego_id("branch_of_knowledge")
		"pathos": player.try_ego_id("to_pathos_mathos")
		"sudden": player.try_ego_id("suddenly_one_day")
		"match": player.try_ego_id("fourth_match_flame")
		"match2": player.try_ego_id("fourth_match_flame_ryoshu")
		"screw": player.try_ego_id("screwloose_wallop")
		"rime": player.try_ego_id("rime_shank")
		"ebony": player.try_ego_id("ebony_stem")
		"leger": player.try_ego_id("legerdemain")
		"sun_ego": player.try_ego_id("sunshower")
		"sun_outis": player.try_ego_id("sunshower_outis")
		"match_rodya": player.try_ego_id("fourth_match_flame_rodya")
		"fluid_sac": player.try_ego_id("fluid_sac")
		"pink_desire": player.try_ego_id("pink_desire")
		"ripper": player.try_ego_id("dimension_ripper")
		"smirk":
			SmirkVfx.spawn(player, Vector2(0, -14), 3.0)
		"it_golden", "it_ampoule", "it_veil", "it_pill", "it_plant", "it_can_good", "it_can_bad":
			ItemFxVfx.spawn(player.get_parent(), player.global_position + Vector2(0, -6 if name == "it_plant" else -12), name.substr(3))
		"dg_wither":
			DongrangVfx.spawn(player.get_parent(), "wither", player.global_position + Vector2(10, 4), Vector2.LEFT, 28.0)
		"dg_dash":
			DongrangVfx.spawn(player.get_parent(), "dash", player.global_position + Vector2(-20, -4), Vector2.RIGHT, 30.0)
		"self_destruct":
			SelfDestructVfx.spawn(player.get_parent(), player.global_position + Vector2(-45, -12), false)
			SelfDestructVfx.spawn(player.get_parent(), player.global_position + Vector2(45, -12), true)
		"thorn":
			ThornVfx.spawn(player.get_parent(), player.global_position + Vector2(60, -10), player.global_position + Vector2(0, -10))
		"soda":
			player.soda_test_roll = 0.0
			player.add_poise(10, 3)
			player.try_ego_id("soda")
		"rose":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_ro_rose"
			player.try_card(0)
		"dq_w":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_dq_w"
			player.try_card(0)
		"dq_south":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_dq_south"
			player.try_card(0)
		"fa_zwei":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_fa_zwei"
			player.try_card(0)
		"fa_w":
			player.cards.light = 5.0
			player.charge_c = 12
			player.charge_p = 8
			player.cards.hand[0] = "id_fa_w"
			player.try_card(0)
		"hl_dieci":
			player.cards.light = 5.0
			player.set_sp(40)
			player.cards.hand[0] = "id_hl_dieci"
			player.try_card(0)
		"hl_w":
			player.cards.light = 5.0
			player.charge_c = 12
			player.cards.hand[0] = "id_hl_w"
			player.try_card(0)
		"hl_liu":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_hl_liu"
			player.try_card(0)
		"hl_kurokumo":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_hl_kurokumo"
			player.try_card(0)
		"hl_kcorp", "k_amp_od":
			player.cards.light = 5.0
			if name == "k_amp_od":
				player.k_amp = 2
			player.cards.hand[0] = "id_hl_kcorp"
			player.try_card(0)
		"fa_seven":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_fa_seven"
			player.try_card(0)
		"ys_w":
			player.cards.light = 5.0
			player.charge_c = 15
			player.cards.hand[0] = "id_ys_w"
			player.try_card(0)
		"w_field":
			player.add_field(5)
		"ys_seven":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_ys_seven"
			player.try_card(0)
		"is_rio":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_is_rio"
			player.try_card(0)
		"is_south":
			player.cards.light = 5.0
			player.poise_p = 40
			player.poise_c = 3
			player.hp = int(player.max_hp * 0.2)
			player.cards.hand[0] = "id_is_south"
			player.try_card(0)
		"is_slosh":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_is_slosh"
			player.try_card(0)
		"reindeer", "reindeer_self":
			player.cards.light = 5.0
			player.charge_c = 0 if name == "reindeer_self" else 12
			player.cards.hand[0] = "id_is_reindeer"
			player.try_card(0)
		"ro_lccb":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_ro_lccb"
			player.try_card(0)
		"is_lccb":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_is_lccb"
			player.try_card(0)
		"me_rose":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_me_rose"
			player.try_card(0)
		"camellia":
			player.cards.light = 5.0
			player.cards.hand[0] = "id_ys_camellia"
			player.try_card(0)
		"rewind":
			player.reset_rewind(1)
			player.try_rewind()
	# 느린 화면(시간 0.12배)으로 정해진 게임 시각마다 찍는다 (렌더가 느려도 순간이 고르게 잡히게)
	var marks := [0.03, 0.09, 0.16, 0.26, 0.4, 0.55, 0.75, 0.95]
	if name in ["contempt", "match2", "libdeath", "bloom", "seed"]:
		marks = [0.05, 0.2, 0.45, 0.8, 0.99, 1.15, 1.25, 1.5]
	if name == "purge_me":
		marks = [0.1, 0.2, 0.45, 0.6, 0.66, 0.82, 0.9, 1.05]
	if name == "condemn":
		marks = [0.08, 0.18, 0.3, 0.47, 0.52, 0.7, 0.92, 1.0]
	if name == "iron":
		marks = [0.14, 0.22, 0.4, 0.5, 0.6, 0.76, 1.0, 1.1]
	if name in ["sun_ego", "sun_outis"]:
		marks = [0.08, 0.2, 0.32, 0.45, 0.6, 0.8, 1.05, 1.3]
	if name == "sun_ego":
		marks = [0.1, 0.25, 0.45, 0.65, 0.9, 1.15, 1.4, 1.8]
	if name == "rose":
		marks = [0.02, 0.12, 0.3, 0.4, 0.55, 0.7, 0.95, 1.15]
	if name == "camellia":
		marks = [0.08, 0.25, 0.42, 0.55, 0.7, 0.9, 1.1, 1.4]
	if name == "dq_w":
		marks = [0.1, 0.3, 0.5, 0.86, 1.05, 1.22, 1.45, 1.75]
	if name == "dq_south":
		marks = [0.05, 0.15, 0.24, 0.3, 0.4, 0.55, 0.75, 1.0]
	if name == "pink_desire":
		marks = [0.12, 0.32, 0.45, 0.62, 0.8, 1.1, 1.35, 1.55]
	if name == "ripper":
		marks = [0.1, 0.25, 0.48, 0.7, 1.05, 1.22, 1.4, 1.65]
	if name == "en_ego_fox_rain":
		marks = [0.06, 0.14, 0.24, 0.34, 0.45, 0.65, 0.95, 1.3]
	if name == "en_bloom_camellia":
		marks = [0.06, 0.15, 0.25, 0.35, 0.47, 0.56, 0.72, 0.95]
	if name == "en_dongrang_twist":
		marks = [0.03, 0.08, 0.14, 0.22, 0.32, 0.45, 0.6, 0.8]
	if name == "smirk":
		marks = [0.04, 0.1, 0.18, 0.28, 0.45, 0.9, 2.0, 2.8]
	if name.begins_with("it_"):
		marks = [0.05, 0.12, 0.2, 0.3, 0.45, 0.6, 0.8, 1.0] if name != "it_plant" else [0.1, 0.3, 0.5, 0.7, 0.9, 1.2, 1.6, 2.1]
	if name == "dg_wither":
		marks = [0.06, 0.14, 0.22, 0.28, 0.36, 0.5, 0.7, 0.95]
	if name == "dg_dash":
		marks = [0.04, 0.1, 0.16, 0.24, 0.32, 0.4, 0.5, 0.58]
	if name == "self_destruct":
		marks = [0.03, 0.08, 0.14, 0.22, 0.32, 0.45, 0.6, 0.8]
	if name == "thorn":
		marks = [0.03, 0.07, 0.1, 0.14, 0.2, 0.28, 0.35, 0.42]
	if name == "soda":
		marks = [0.1, 0.3, 0.6, 0.82, 0.92, 1.04, 1.2, 1.45]
	if name == "fluid_sac":
		marks = [0.1, 0.3, 0.5, 0.7, 0.8, 0.95, 1.2, 1.5]
	if name == "fa_zwei":
		marks = [0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1.05, 1.3]
	if name == "fa_w":
		marks = [0.15, 0.35, 0.5, 0.75, 0.95, 1.15, 1.4, 2.5]
	if name == "hl_dieci":
		marks = [0.08, 0.2, 0.5, 0.74, 1.04, 1.14, 1.3, 1.55]
	if name == "hl_w":
		marks = [0.08, 0.22, 0.5, 0.62, 0.8, 1.08, 1.25, 1.5]
	if name == "hl_liu":
		marks = [0.08, 0.2, 0.42, 0.72, 0.85, 1.05, 1.28, 1.42]
	if name == "hl_kurokumo":
		marks = [0.1, 0.25, 0.45, 0.62, 0.84, 0.95, 1.12, 1.25]
	if name == "hl_kcorp":
		marks = [0.08, 0.22, 0.45, 0.6, 0.8, 0.9, 1.05, 1.25]
	if name == "k_amp_od":
		marks = [0.05, 0.2, 0.35, 0.5, 0.7, 0.9, 1.1, 1.3]
	if name == "fa_seven":
		marks = [0.15, 0.35, 0.6, 0.8, 0.95, 1.1, 1.3, 1.5]
	if name == "ys_w":
		marks = [0.1, 0.3, 0.45, 0.6, 0.78, 1.05, 1.3, 1.6]
	if name == "w_field":
		marks = [0.1, 0.25, 0.5, 0.8, 1.2, 1.6, 1.9, 2.2]
	if name == "ys_seven":
		marks = [0.1, 0.25, 0.4, 0.55, 0.8, 1.0, 1.2, 1.45]
	if name == "is_rio":
		marks = [0.15, 0.3, 0.5, 0.78, 1.0, 1.28, 1.5, 1.75]
	if name == "is_south":
		marks = [0.1, 0.24, 0.32, 0.5, 0.87, 0.95, 1.1, 1.4]
	if name == "is_slosh":
		marks = [0.1, 0.27, 0.33, 0.42, 0.55, 0.7, 0.95, 1.3]
	if name in ["reindeer", "reindeer_self"]:
		marks = [0.12, 0.25, 0.32, 0.45, 0.64, 0.8, 0.98, 1.3]
	if name == "ro_lccb":
		marks = [0.05, 0.2, 0.3, 0.5, 0.72, 0.8, 0.95, 1.2]
	if name == "is_lccb":
		marks = [0.05, 0.16, 0.3, 0.58, 0.68, 0.85, 1.12, 1.3]
	if name == "me_rose":
		marks = [0.05, 0.18, 0.36, 0.58, 0.68, 0.82, 1.03, 1.2]
	if name == "match_rodya":
		marks = [0.0, 0.03, 0.07, 0.12, 0.25, 0.45, 0.75, 1.2]
	if name == "sunshower":
		marks = [0.1, 0.2, 0.3, 0.6, 0.68, 0.75, 1.02, 1.3]
	if name == "judge":
		marks = [0.08, 0.2, 0.3, 0.6, 0.7, 0.84, 0.95, 1.12]
	if name == "spiral":
		marks = [0.05, 0.15, 0.22, 0.3, 0.45, 0.6, 0.8, 1.1]
	if name == "buddha":
		marks = [0.1, 0.3, 0.5, 0.62, 0.7, 0.85, 1.1, 1.5]
	if name == "legs":
		marks = [0.15, 0.45, 0.6, 0.64, 0.7, 0.8, 0.95, 1.3]
	if name == "fox":
		marks = [0.05, 0.15, 0.25, 0.35, 0.45, 0.6, 0.8, 1.2]
	if name == "fish":
		marks = [0.03, 0.1, 0.18, 0.3, 0.45, 0.6, 0.8, 1.05]
	if name == "fish_cannon":
		marks = [0.1, 0.3, 0.5, 0.6, 0.75, 0.9, 1.2, 1.6]
	if name == "pearl":
		marks = [0.05, 0.15, 0.25, 0.35, 0.5, 0.75, 1.1, 1.6]
	if name == "ricardo_punch":
		marks = [0.03, 0.12, 0.22, 0.4, 0.55, 0.7, 0.85, 1.1]
	if name == "gmgr":
		marks = [0.1, 0.3, 0.42, 0.55, 0.75, 1.0, 1.3, 1.6]
	if name in ["scan", "syringe"]:
		marks = [0.03, 0.08, 0.13, 0.18, 0.22, 0.3, 0.45, 0.65]
	Engine.time_scale = 0.12
	var t0 := Time.get_ticks_usec()
	for i in marks.size():
		while (Time.get_ticks_usec() - t0) / 1000000.0 * Engine.time_scale < float(marks[i]):
			await process_frame
		for n: Node in _all(root):
			if n is DamageNumber:
				(n as CanvasItem).visible = false
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out.get_basename() + "_%d.png" % i)
	Engine.time_scale = 1.0


func _all(n: Node) -> Array:
	var out: Array = [n]
	for c in n.get_children():
		out.append_array(_all(c))
	return out
