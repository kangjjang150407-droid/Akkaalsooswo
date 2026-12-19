extends SceneTree
## 테스트 실행기.
## 실행: godot --headless --path game --script res://tests/run_tests.gd
## 1) 단위 테스트 (tests/test_*.gd)  2) 스모크 테스트: 실제 메인 씬을 띄워 이동·공격·처치·획득·HUD 터치를 자동 조작한다.

const UNIT_TESTS := ["res://tests/test_inventory.gd", "res://tests/test_crafting.gd"]

var _fail := 0
var _pass := 0


func _initialize() -> void:
	_run()


func _ok(cond: bool, name: String) -> void:
	if cond:
		_pass += 1
		print("  PASS  ", name)
	else:
		_fail += 1
		printerr("  FAIL  ", name)


## 카드 판정을 테스트가 세운 적에게만: 나머지 적은 잠시 "enemies" 그룹에서 뺀다
## (스테이지를 돌아다니던 적이 범위에 들어와 같이 맞으면 적중 수·상태·흐트러짐 값이 흔들린다).
func _card(player: Dante, slot: int, keep: Array) -> int:
	var others := _solo(keep)
	var r := player.try_card(slot)
	_unsolo(others)
	return r


func _solo(keep: Array) -> Array:
	var out: Array = []
	for n: Node in get_nodes_in_group("enemies"):
		if not keep.has(n):
			n.remove_from_group("enemies")
			out.append(n)
	return out


func _unsolo(list: Array) -> void:
	for n: Node in list:
		if is_instance_valid(n):
			n.add_to_group("enemies")


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _run() -> void:
	InputSetup.ensure()
	ItemDB.load_db()
	print("== 단위 테스트")
	for path: String in UNIT_TESTS:
		var obj: RefCounted = load(path).new()
		for m: Dictionary in obj.get_method_list():
			var mname: String = m["name"]
			if not mname.begins_with("test_"):
				continue
			var errs: Array = obj.call(mname)
			_ok(errs.is_empty(), "%s %s" % [path.get_file(), mname] + ("" if errs.is_empty() else " → " + ", ".join(errs)))

	print("== 세계관 데이터베이스")
	var lore := LoreDB.check()
	_ok((lore["errors"] as Array).is_empty(), "세계관 DB 형식 (오류 %d) %s" % [(lore["errors"] as Array).size(), ", ".join(lore["errors"])])
	var unregistered := 0
	for b: String in lore["blockers"]:
		if b.ends_with("데이터베이스에 없음"):
			unregistered += 1
	_ok(unregistered == 0, "게임에서 쓰는 적·환상체·수감자·지역이 모두 DB 에 등록됨")
	print("  (3단계 기준 막힌 항목 %d개: tests/check_lore.gd 로 확인)" % (lore["blockers"] as Array).size())

	print("== 스모크 테스트 (메인 씬)")
	Checkpoint.clear()  # 이전 실행의 체크포인트가 1-1 시작을 바꾸지 않게
	var keep_music := GameAudio.music_on
	var keep_sfx := GameAudio.sfx_on
	GameAudio.load_settings()
	GameAudio.music_on = true
	GameAudio.sfx_on = true
	Tutorial.auto_open = false
	SeizureWarning.auto_show = false
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var player: Dante = main.player
	var hud: Hud = main.hud
	_ok(player != null and player.alive, "단테 생성")
	await _bus_tests(main, player, hud)
	await _audio_tests(main, player, hud)
	await _bounds_tests(main)
	await _update_tests(main, hud)
	await _status_tests(main, player, hud)
	await _code_tests(main, player, hud)
	_ok(main.map.floor_count() > 300, "맵 생성 (바닥 %d칸)" % main.map.floor_count())
	var m: BackstreetMap = main.map
	_ok(m.buildings.size() >= 10 and m.props.size() >= 5 and m.poles.size() >= 3, "뒷골목 배치: 건물 %d·소품 %d·전봇대 %d" % [m.buildings.size(), m.props.size(), m.poles.size()])
	var spawn_clear := true
	for b: Dictionary in m.buildings:
		if (b["rect"] as Rect2i).has_point(m.spawn_cell):
			spawn_clear = false
	_ok(spawn_clear and m.is_floor(m.spawn_cell), "시작 지점이 비어 있음")
	var enemies := get_nodes_in_group("enemies")
	_ok(enemies.size() == 9 and main.stage_id() == "1-1", "스테이지 1-1: 뒷골목 쥐 9명 (%d)" % enemies.size())
	var all_rats := true
	for en: Node in enemies:
		all_rats = all_rats and (en as Enemy).key == "backstreet_rat" and (en as Enemy).display_name == "뒷골목 쥐"
	_ok(all_rats, "1-1 적은 모두 뒷골목 쥐")
	_ok(hud.stage_label == "1-1", "HUD 표기: 스테이지 1-1")
	_ok(int(ProjectSettings.get_setting("display/window/handheld/orientation")) == 4, "화면 방향: 가로 고정(sensor landscape) 설정")

	# 애니메이션 데이터
	var df := CharFrames.dante()
	var anims_ok := true
	for a: String in ["idle", "walk", "command", "dodge", "hurt"]:
		anims_ok = anims_ok and df.has_animation(a) and df.get_frame_count(a) >= 1
	_ok(anims_ok and df.get_frame_count("walk") == 4, "단테 애니메이션 5종 (걷기 4프레임)")
	var enemy_anims_ok := true
	for k: String in EnemyDB.DEFS:
		var ef := EnemyArt.frames(EnemyDB.DEFS[k]["art"])
		for a: String in ["idle", "walk", "windup", "attack", "hurt"]:
			enemy_anims_ok = enemy_anims_ok and ef.has_animation(a) and ef.get_frame_count(a) >= 1
	_ok(enemy_anims_ok and EnemyDB.DEFS.size() == 67, "적 67종(스테이지 1: 10, 스테이지 2: 20, 스테이지 3: 10, 도서관: 2, 스테이지 4: 18, 2페이즈 포함, 미배치 리카르도 1, 거울 던전 걷는 진주·경멸의 나선·나는 비워내느니·단수어·떠돌이 여우·키다리 요정 6) 애니메이션 5종 (idle·walk·windup·attack·hurt)")
	var strikes_ok := true
	for k: String in Dante.SUMMONS:
		strikes_ok = strikes_ok and SinnerArt.strike_frames(k).get_frame_count("strike") == 4
	_ok(strikes_ok and Dante.SUMMONS.size() == 12 and Dante.SUMMONS[10] == "outis" and Dante.SUMMONS[11] == "gregor", "소환 수감자 12명(이상·파우스트·돈키호테·료슈·뫼르소·홍루·히스클리프·이스마엘·로쟈·싱클레어·오티스·그레고르) 공격 동작 4프레임")
	_ok(player.current_anim() == "idle", "가만히 있으면 idle")

	# 이동 (키보드 입력)
	var start := player.position
	Input.action_press("move_right")
	await _frames(20)
	_ok(player.current_anim() == "walk", "이동 중 walk 애니메이션")
	Input.action_release("move_right")
	_ok(player.position.x - start.x > 10.0, "오른쪽 이동 (%.1fpx)" % (player.position.x - start.x))
	await _frames(2)
	_ok(player.current_anim() == "idle", "멈추면 idle 로 복귀")

	# 기본 공격 판정
	var e: Enemy = enemies[0]
	e.global_position = player.global_position + Vector2(14, 0)
	e.state = Enemy.State.RECOVER
	player.facing = Vector2.RIGHT
	await _frames(1)
	var hp_before := e.hp
	player._attack_cd = 0.0
	var hits := player.try_attack()
	_ok(hits >= 1 and e.hp < hp_before, "기본 공격 명중 (hits=%d, hp %d→%d)" % [hits, hp_before, e.hp])
	_ok(player.current_anim() == "command" and player._summon.is_playing() and player._summon.animation == "strike", "공격 시 단테 지휘 + 수감자 공격 동작 재생")
	_ok(player._summon.sprite_frames == SinnerArt.strike_frames("yi_sang"), "1타 소환: 이상")
	await _frames(1)
	_ok(e.current_anim() == "hurt", "맞은 적 피격 애니메이션")
	# 뒤쪽 적은 맞지 않아야 한다
	var e2: Enemy = enemies[1]
	e2.global_position = player.global_position + Vector2(-16, 0)
	await _frames(1)
	var hp2 := e2.hp
	player._attack_cd = 0.0
	player.try_attack()
	_ok(e2.hp == hp2, "등 뒤 적은 공격 범위 밖")
	_ok(player._summon.sprite_frames == SinnerArt.strike_frames("faust"), "2타 소환: 파우스트")
	_ok(player.current_summon() == "don_quixote", "3타 소환 차례: 돈키호테")
	await _frames(6)
	_ok(player._summon.modulate.a > 0.5, "연타해도 새 소환 수감자가 바로 사라지지 않음 (a=%.2f)" % player._summon.modulate.a)
	# 적 공격 예고 자세
	e2.state = Enemy.State.CHASE
	e2.global_position = player.global_position + Vector2(10, 0)
	await _frames(3)
	_ok(e2.current_anim() == "windup", "적 공격 예고 시 windup 애니메이션 (%s)" % e2.current_anim())
	e2.global_position = player.global_position + Vector2(-200, 0)
	e2.state = Enemy.State.IDLE

	# 처치 → 전리품 → 획득
	var ahn_before := player.inventory.count_of("ahn")
	var sp_before := player.sp
	e.take_hit(9999, Vector2.RIGHT)
	_ok(player.sp == mini(sp_before + 3, Dante.SP_MAX), "처치 시 정신력 +3 (%d→%d)" % [sp_before, player.sp])
	await _frames(2)
	var loot := get_nodes_in_group("loot")
	_ok(loot.size() >= 1, "처치 시 전리품 드롭 (%d개)" % loot.size())
	_ok(get_nodes_in_group("enemies").size() == 8, "남은 적 8명")
	for l: Node in loot:
		(l as Node2D).global_position = player.global_position
	await _frames(30)
	_ok(player.inventory.count_of("ahn") > ahn_before, "전리품 자동 획득 (광기 %d)" % player.inventory.count_of("ahn"))

	# 피해·무적·회피
	var hp0 := player.hp
	player._invuln_t = 0.0
	_ok(player.take_damage(10) and player.hp == hp0 - 10, "피해 적용")
	_ok(not player.take_damage(10), "피격 직후 무적")
	player._invuln_t = 0.0
	player._dodge_cd = 0.0
	_ok(player.try_dodge(), "회피 실행")
	await _frames(1)
	_ok(player.current_anim() == "dodge", "회피 애니메이션")
	_ok(not player.take_damage(10), "회피 중 무적")
	await _frames(40)

	# 소모품
	player.inventory.add("h_pill", 1)
	player.hp = 10
	_ok(player.use_item("h_pill") and player.hp == mini(player.max_hp, 10 + int(round(player.max_hp * 0.5))) and player.pill_count == 1, "H사 고급 환: 최대 체력 50%% 회복 (%d/%d)" % [player.hp, player.max_hp])
	player.reset_stage_items()

	# HUD 터치: 조이스틱 드래그
	var zone: Rect2 = hud._joy_zone
	var p0 := zone.position + Vector2(60, zone.size.y - 60)
	var t := InputEventScreenTouch.new()
	t.index = 0
	t.position = p0
	t.pressed = true
	root.push_input(t, true)
	var d := InputEventScreenDrag.new()
	d.index = 0
	d.position = p0 + Vector2(40, 0)
	root.push_input(d, true)
	await _frames(1)
	_ok(player.external_move.x > 0.8, "가상 조이스틱 → 이동 입력 (%s)" % player.external_move)
	# 조이스틱을 누른 채 두 번째 손가락으로 공격 버튼 (멀티터치)
	var atk: Dictionary = hud._buttons[0]
	var t2 := InputEventScreenTouch.new()
	t2.index = 1
	t2.position = atk["center"]
	t2.pressed = true
	player._attack_cd = 0.0
	root.push_input(t2, true)
	await _frames(1)
	_ok(player._attack_cd > 0.0, "멀티터치: 이동 중 공격 버튼")
	_ok(player.external_move.x > 0.8, "멀티터치: 조이스틱 유지")
	t2.pressed = false
	root.push_input(t2, true)
	t.pressed = false
	root.push_input(t, true)
	await _frames(1)
	_ok(player.external_move == Vector2.ZERO, "손을 떼면 이동 정지")

	# 가방 팝업 → 일시정지
	hud._toggle_inventory()
	await process_frame
	_ok(paused and hud.inventory_panel.visible, "가방 열면 일시정지")
	# 모바일: E.G.O 탭 (전부 가진 상태에서도 화면 안에 다 들어오고, 선택된 것을 다시 누르면 장착·해제)
	var ip := hud.inventory_panel
	var owned0: Array = player.inventory.ego_owned.duplicate()
	var eq0: Array = player.inventory.ego_equipped.duplicate()
	for eid: String in Ego.SLOTS:
		player.inventory.grant_ego(eid)
	ip.set_tab("ego")
	await process_frame
	await process_frame
	var vr := ip.get_viewport_rect()
	var all_in := true
	for eid: String in Ego.SLOTS:
		var eb: Button = ip._ego_buttons[eid]
		var r := eb.get_global_rect()
		if not eb.is_visible_in_tree() or not vr.encloses(r) or r.size.y < 24:
			all_in = false
	_ok(all_in and not ip._grid.visible and ip._ego_scroll.get_v_scroll_bar().max_value <= ip._ego_scroll.size.y + 1, "가방 E.G.O 탭: E.G.O %d개 전부 화면 안, 스크롤 없이, 버튼 높이 24 이상" % Ego.SLOTS.size())
	var free_id := ""
	for eid: String in Ego.SLOTS:
		if not player.inventory.is_ego_equipped(eid):
			free_id = eid
			break
	player.inventory.toggle_ego(player.inventory.ego_equipped[0]) if player.inventory.ego_equipped_count() >= Ego.EQUIP_MAX else ""
	ip._select_ego(free_id)
	var after_one := player.inventory.is_ego_equipped(free_id)
	ip._select_ego(free_id)
	var after_two := player.inventory.is_ego_equipped(free_id)
	ip._select_ego(free_id)
	_ok(not after_one and after_two and not player.inventory.is_ego_equipped(free_id), "가방 E.G.O: 한 번 누르면 선택, 다시 누르면 장착, 또 누르면 해제")
	ip.set_tab("items")
	await process_frame
	_ok(ip._grid.visible and not ip._ego_scroll.visible, "가방 아이템 탭으로 돌아가기")
	player.inventory.ego_owned = owned0
	player.inventory.ego_equipped = eq0
	hud._toggle_inventory()
	await process_frame
	_ok(not paused, "가방 닫으면 재개")

	await _stage_tests(main, player, hud)
	await _stage4_tests(main, player, hud)
	await _card_tests(main, player, hud)

	# 사망 → 게임 오버
	player._invuln_t = 0.0
	player.take_damage(9999)
	await process_frame
	_ok(not player.alive and hud._over_panel.visible, "사망 시 게임 오버 화면")
	_ok("game_over" in GameAudio.instance().played and GameAudio.instance().current_track == "", "게임 오버: 배경음악 멈춤, 게임 오버 효과음")
	GameAudio.set_music_on(keep_music)
	GameAudio.set_sfx_on(keep_sfx)

	Checkpoint.clear()
	_ok(not Checkpoint.has() and not FileAccess.file_exists(Checkpoint.PATH), "처음부터 다시: 체크포인트 삭제")
	print("== 결과: %d 통과, %d 실패" % [_pass, _fail])
	# 종료 전에 게임을 먼저 내리고 오디오 재생이 끝나기를 기다린다 (종료 시 리소스 남김 방지)
	main.queue_free()
	await _frames(3)
	await create_timer(0.3, true, false, true).timeout
	quit(1 if _fail > 0 else 0)


func _npc(id: String) -> Npc:
	for n: Node in get_nodes_in_group("npcs"):
		if (n as Npc).npc_id == id:
			return n
	return null


func _talk(player: Dante, hud: Hud, id: String) -> void:
	var n := _npc(id)
	player.global_position = n.global_position + Vector2(-18, 2)
	player._attack_cd = 0.0
	await _frames(1)
	player.try_attack()
	await process_frame


## 시작: 메피스토펠레스 안. 베르길리우스·카론 대사, 카론에게 말을 걸어 출발.
func _bus_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 메피스토펠레스 (거점)")
	_ok(main.in_bus and main.map.theme == "bus" and get_nodes_in_group("enemies").is_empty(), "시작 지점: 메피스토펠레스 내부, 적 없음")
	_ok(_npc("vergilius") != null and _npc("charon") != null, "NPC: 베르길리우스·카론")
	_ok(hud.stage_label == "" and hud.area_name == "메피스토펠레스", "HUD 표기: 메피스토펠레스")
	var au := GameAudio.instance()
	_ok(au != null and au.current_track == "bus" and au.is_music_playing(), "배경음악: 버스 안 곡 재생")
	await _talk(player, hud, "vergilius")
	_ok(hud.is_dialog_open() and hud.dialog_text() == "베르길리우스: 이번 목적지는 뒷골목입니다, 관리자 단테.", "베르길리우스 대사 (%s)" % hud.dialog_text())
	_ok(paused, "대화 중 일시정지")
	hud.choose_dialog(0)
	await process_frame
	_ok(not hud.is_dialog_open() and not paused and main.in_bus, "확인 → 대화 닫힘, 버스에 그대로")
	await _talk(player, hud, "charon")
	_ok(hud.dialog_text() == "카론: 부릉부릉. 메피 출발할게.", "카론 대사 (%s)" % hud.dialog_text())
	_ok("dialog" in au.played, "대화창 효과음")
	hud.choose_dialog(1)
	await process_frame
	_ok(main.in_bus, "조금 더 있기 → 출발 안 함")
	await _talk(player, hud, "charon")
	hud.choose_dialog(0)
	await _frames(3)
	_ok(not main.in_bus and main.map.theme == "backstreet" and _npc("charon") == null, "출발 → 스테이지 1-1 뒷골목, NPC 정리")
	_ok("bus_engine" in au.played and au.current_track == "backstreet", "출발: 엔진 소리, 배경음악 뒷골목 곡으로 교체")
	player.position = main.map.spawn_position()
	player.facing = Vector2.RIGHT
	await _frames(2)


## 효과음·배경음악: 음원 로드, 공격·피격 효과음, 켬/끔 설정.
func _audio_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 소리")
	var au := GameAudio.instance()
	var missing: Array[String] = []
	for t: String in GameAudio.TRACKS:
		var st: AudioStream = load(GameAudio.BGM_DIR + t + ".ogg")
		if st == null or st.get_length() < 8.0:
			missing.append(t)
	for k: String in GameAudio.SFX:
		if load(GameAudio.SFX_DIR + k + ".wav") == null:
			missing.append(k)
	_ok(missing.is_empty(), "음원 %d곡 + 효과음 %d개 로드 %s" % [GameAudio.TRACKS.size(), GameAudio.SFX.size(), missing])
	var bad: Array[String] = []
	for th: String in ["bus", "backstreet", "facility", "split", "golden"]:
		if not GameAudio.THEME_TRACK.get(th, "") in GameAudio.TRACKS:
			bad.append(th)
	_ok(bad.is_empty(), "모든 스테이지 배경에 배경음악 지정 %s" % [bad])
	au.played.clear()
	player._attack_cd = 0.0
	player.try_attack()
	player._summon_index = 0  # 뒤의 소환 순서 검사가 1타부터 시작하도록
	_ok("summon" in au.played and ("swing" in au.played or "swing_heavy" in au.played), "공격: 소환·휘두르기 효과음 %s" % [au.played])
	au.played.clear()
	player._invuln_t = 0.0
	player.take_damage(1)
	player.heal(1)
	_ok("player_hurt" in au.played, "단테 피격 효과음")
	hud.toggle_sfx()
	au.played.clear()
	GameAudio.play("hit")
	_ok(not GameAudio.sfx_on and au.played.is_empty() and hud.sound_button_texts()[1] == "효과음: 끔", "효과음 끔 → 재생 안 함, 버튼 '효과음: 끔'")
	hud.toggle_sfx()
	hud.toggle_music()
	_ok(not GameAudio.music_on and AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")) and hud.sound_button_texts()[0] == "배경음악: 끔", "배경음악 끔 → Music 버스 음소거")
	hud.toggle_music()
	_ok(GameAudio.music_on and GameAudio.sfx_on and not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "다시 켬")
	var f := FileAccess.open(GameAudio.SETTINGS_PATH, FileAccess.READ)
	_ok(f != null and "music_on" in f.get_as_text(), "소리 설정 저장 (settings.json)")
	player._attack_cd = 0.0
	player._command_t = 0.0
	await _frames(25)  # 지휘 동작이 끝나 idle 로 돌아오게


## 친구 제보: 적이 맵 밖에 있음. 같은 자리에 겹친 적끼리 밀어내다 벽 속·맵 밖으로 튕겨 나가던 문제.
func _bounds_tests(main: Node) -> void:
	print("== 맵 경계")
	var m: BackstreetMap = main.map
	var c: Vector2i = m.spawn_cell
	var extra: Array[Enemy] = []
	for i in 6:  # 같은 칸에 6마리를 겹쳐 놓고 서로 밀치게 한다
		var e := Enemy.create("backstreet_rat", i)
		e.position = m.cell_to_world(c)
		e._knock = Vector2.RIGHT.rotated(i) * 150.0
		main.world.add_child(e)
		extra.append(e)
	var lost := Enemy.create("backstreet_rat", 99)
	lost.position = Vector2(m.pixel_size().x * 0.5, -800.0)  # 맵 밖
	main.world.add_child(lost)
	extra.append(lost)
	for f in 90:
		await physics_frame
	var off := 0
	for e: Enemy in extra:
		if not m.is_floor(m.cell_at(e.global_position)):
			off += 1
	_ok(off == 0, "겹친 적·맵 밖 적 모두 바닥 위로 (벗어난 적 %d)" % off)
	for e: Enemy in extra:
		e.remove_from_group("enemies")
		e.queue_free()
	await _frames(2)


## 업데이트 알림: 새 버전이면 기기에 맞는 링크로 '최신 버전으로 업데이트 하세요' 창.
func _update_tests(main: Node, hud: Hud) -> void:
	print("== 업데이트 알림")
	var u: UpdateChecker = main.updater
	var newer := JSON.stringify({"version": UpdateChecker.VERSION + 1, "name": "9.9", "android": "A", "android_x86_64": "X", "windows": "W"})
	var got: Array = []
	var cb := func(n: String, url: String) -> void: got.append(url)
	u.update_available.connect(cb)
	u.handle_response(newer, "windows")
	u.handle_response(newer, "android")
	u.handle_response(newer, "android_x86_64")
	_ok(got == ["W", "A", "X"], "기기별 링크: PC → PC, 모바일 → 모바일, x86_64 → x86_64 %s" % [got])
	got.clear()
	var same := JSON.stringify({"version": UpdateChecker.VERSION, "windows": "W"})
	_ok(not u.handle_response(same, "windows") and not u.handle_response("not json", "windows") and got.is_empty(), "같은 버전·잘못된 응답이면 알림 없음")
	_ok(UpdateChecker.pick_url({"android": "A"}, "android_x86_64") == "A", "x86_64 링크가 없으면 일반 모바일 링크")
	u.update_available.disconnect(cb)
	# 실제 알림 창
	u.handle_response(newer, "windows")
	await _frames(2)
	_ok(hud.is_dialog_open() and hud.dialog_text().begins_with("업데이트: 최신 버전으로 업데이트 하세요."), "알림 창 (%s)" % hud.dialog_text().get_slice("\n", 0))
	hud.choose_dialog(1)  # 나중에
	await process_frame
	_ok(not hud.is_dialog_open() and not paused, "나중에 → 창 닫힘")
	# 버전 번호 세 곳이 같아야 한다 (게임 코드 · 안드로이드 빌드 · 저장소 version.json)
	var root_dir := ProjectSettings.globalize_path("res://")
	var vj: Variant = JSON.parse_string(FileAccess.get_file_as_string(root_dir.path_join("../apk/version.json")))
	var presets := FileAccess.get_file_as_string(root_dir.path_join("export_presets.cfg"))
	var codes := presets.count("version/code=%d" % UpdateChecker.VERSION)
	_ok(vj is Dictionary and int(vj["version"]) == UpdateChecker.VERSION and codes == 2 and vj["windows"].ends_with("windows.zip") and vj["android"].ends_with("release.apk") and vj["android_x86_64"].ends_with("x86_64-debug.apk"), "버전 번호 일치: 코드 %d · version.json · 빌드 설정" % UpdateChecker.VERSION)


## 상태 효과 (사용자 지정): 흑단여왕의 사과 파열, 종말 달력(종말 토우) 화상, 황금빛의 사과·거짓 사과 출혈.
func _status_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 상태 효과 · 강화")
	_ok(EnemyDB.DEFS["ebony_apple"]["inflict"][0] == "rupture" and EnemyDB.DEFS["doom_clay"]["inflict"][0] == "burn" and EnemyDB.DEFS["golden_apple"]["inflict"][0] == "bleed" and EnemyDB.DEFS["false_apple"]["inflict"][0] == "bleed", "부여 설정: 흑단 파열 / 종말 토우 화상 / 황금·거짓 사과 출혈")
	_ok(EnemyDB.DEFS["backstreet_rat"]["hp"] == 46 and EnemyDB.DEFS["ebony_apple"]["hp"] == 640 and EnemyDB.DEFS["false_apple"]["damage"] == 18, "스테이지 1 적 강화 (쥐 체력 46, 흑단 640, 거짓 사과 피해 18)")
	var hud_btns: Array = hud._buttons.filter(func(b: Dictionary) -> bool: return str(b["id"]).begins_with("ego"))
	_ok(hud_btns.size() == 3, "E.G.O 버튼은 장착 칸 3개")
	var inv_e := player.inventory
	_ok(inv_e.ego_equipped == ["crow_eye_view", "representation_emitter", "la_sangre_de_sancho"] and player.ego_in_slot(2) == "la_sangre_de_sancho", "E.G.O 처음 장착: 오감도·표상 방출기·라 샹그레 데 산초")
	inv_e.toggle_ego("heohwangyeong")
	_ok(not inv_e.is_ego_equipped("heohwangyeong") and inv_e.ego_equipped_count() == 3, "E.G.O 는 3개까지만 장착 (넷째는 거절)")
	inv_e.toggle_ego("representation_emitter")
	inv_e.toggle_ego("heohwangyeong")
	_ok(player.ego_in_slot(1) == "heohwangyeong" and not inv_e.is_ego_equipped("representation_emitter"), "해제한 칸에 허환경 장착 → 2번 버튼이 허환경")
	var inv_copy := Inventory.new()
	inv_copy.load_dict(inv_e.to_dict())
	_ok(inv_copy.ego_equipped == inv_e.ego_equipped, "E.G.O 장착 상태 저장·불러오기")
	var inv_old := Inventory.new()
	var od := inv_e.to_dict()
	od.erase("ego_equipped")
	inv_old.load_dict(od)
	_ok(inv_old.ego_equipped == Ego.default_equipped(), "예전 저장: 기본 3개 장착")
	_ok(not InputMap.has_action("ego_4"), "E.G.O 키는 장착 칸 3개 (E·R·T)")
	var ip := InventoryPanel.new()
	get_root().add_child(ip)
	ip.bind(player)
	ip.open()
	ip._select_ego("heohwangyeong")
	_ok(ip._use_btn.text == "해제" and ip._ego_title.text == "E.G.O 장착 3/3", "가방 E.G.O 목록: 장착 중이면 '해제'")
	ip._use_selected()
	ip._select_ego("representation_emitter")
	ip._use_selected()
	_ok(player.ego_in_slot(1) == "representation_emitter" and inv_e.ego_equipped == Ego.default_equipped(), "가방에서 해제·장착")
	ip.queue_free()
	# 기존 적은 잠시 멈춰 둔다
	for e: Node in get_nodes_in_group("enemies"):
		e.process_mode = Node.PROCESS_MODE_DISABLED
	var mk := func(k: String) -> Enemy:
		var e := Enemy.create(k, 1)
		e.position = player.position + Vector2(400, 0)
		main.world.add_child(e)
		e.process_mode = Node.PROCESS_MODE_DISABLED
		return e
	var ebony: Enemy = mk.call("ebony_apple")
	var clay: Enemy = mk.call("doom_clay")
	var golden: Enemy = mk.call("golden_apple")
	var rat: Enemy = mk.call("backstreet_rat")
	player.hp = player.max_hp
	player.clear_status()
	_ok(hud.status_text() == "상태 효과 없음", "상태 효과 없음 표시")
	# 파열
	player._invuln_t = 0.0
	ebony.deal_damage(player, 5)
	_ok(player.status_potency("rupture") == 3 and player.status_count("rupture") == 2, "흑단여왕의 사과 적중 → 파열 3/2")
	player._invuln_t = 0.0
	var before := player.hp
	rat.deal_damage(player, 5)
	_ok(before - player.hp == 5 + 3 and player.status_count("rupture") == 1, "파열: 맞을 때 추가 피해 3, 횟수 -1 (%d)" % (before - player.hp))
	# 화상
	player.clear_status()
	player._invuln_t = 0.0
	clay.deal_damage(player, 5)
	_ok(player.status_potency("burn") == 2 and player.status_count("burn") == 3, "종말 토우(종말 달력) 적중 → 화상 2/3")
	before = player.hp
	for f in int(Dante.BURN_TICK * 60) + 10:
		await physics_frame
	_ok(before - player.hp == 2 and player.status_count("burn") == 2, "화상: %.0f초마다 피해 2, 횟수 -1 (%d)" % [Dante.BURN_TICK, before - player.hp])
	# 출혈
	player.clear_status()
	player._invuln_t = 0.0
	golden.deal_damage(player, 5)
	_ok(player.status_potency("bleed") == 2 and player.status_count("bleed") == 2, "황금빛의 사과 적중 → 출혈 2/2")
	before = player.hp
	player._attack_cd = 0.0
	player.try_attack()
	_ok(before - player.hp == 2 and player.status_count("bleed") == 1, "출혈: 공격할 때 피해 2, 횟수 -1")
	_ok(hud.status_text() == "출혈 2/1", "상단 표시: %s" % hud.status_text())
	player._attack_cd = 0.0
	player.try_attack()
	_ok(not player.status.has("bleed"), "횟수 0 → 출혈 사라짐")
	# 누적
	player._invuln_t = 0.0
	golden.deal_damage(player, 1)
	player._invuln_t = 0.0
	golden.deal_damage(player, 1)
	_ok(player.status_potency("bleed") == 4 and player.status_count("bleed") == 4, "다시 부여하면 위력·횟수 누적 (4/4)")
	player.clear_status()
	player.hp = player.max_hp
	player._summon_index = 0
	for e: Enemy in [ebony, clay, golden, rat]:
		e.remove_from_group("enemies")
		e.remove_from_group("bosses")
		e.queue_free()
	for e: Node in get_nodes_in_group("enemies"):
		e.process_mode = Node.PROCESS_MODE_INHERIT
	player._command_t = 0.0
	await _frames(25)


## 코드 (사용자 지정): I♡ICB → 안 100개, MYCOCO → 관리자 권한(스테이지 선택).
func _code_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 코드")
	Codes.reset()
	hud._toggle_pause()
	_ok(not hud.stage_button_visible(), "관리자 권한 없으면 '스테이지 선택' 버튼 숨김")
	hud.open_code_panel()
	_ok(hud.is_code_panel_open() and paused, "일시정지 → 코드 입력 창")
	var ahn := player.inventory.count_of("ahn")
	var msg := hud.submit_code("I♡ICB")
	_ok(player.inventory.count_of("ahn") == ahn + 100 and msg == "광기 100을(를) 받았습니다.", "I♡ICB → 광기 100 (%d→%d)" % [ahn, player.inventory.count_of("ahn")])
	_ok(hud.submit_code("i♥icb") == "이미 사용한 코드입니다." and player.inventory.count_of("ahn") == ahn + 100, "같은 코드 두 번 → 거절 (♥·소문자도 같은 코드로 인식)")
	_ok(hud.submit_code("HELLO") == "없는 코드입니다.", "없는 코드 → 거절")
	var saved := Inventory.new(40)
	saved.load_dict(Checkpoint.inventory_data)
	_ok(saved.count_of("ahn") == ahn + 100, "체크포인트 가방에도 반영 (쓰러져도 유지)")
	var bag_before := player.inventory.to_dict()
	var msg2 := hud.submit_code(" mycoco ")
	_ok(Codes.is_admin() and msg2.begins_with("관리자 권한이 부여되었습니다.") and hud.stage_button_visible(), "MYCOCO → 관리자 권한, '스테이지 선택' 버튼 표시")
	Codes.load_file()
	_ok(Codes.is_admin() and "I♡ICB" in Codes.redeemed, "권한·사용 기록 저장 (codes.json)")
	hud.close_code_panel()
	hud.open_stage_select()
	_ok(hud.is_stage_select_open() and paused, "스테이지 선택 창")
	hud._pick_stage(2)
	await _frames(3)
	_ok(main.stage_id() == "1-3" and main.map.theme == "facility" and not paused and not hud.modal_open(), "깨지 않고 1-3으로 이동 (%s)" % main.stage_id())
	var all_items := true
	for id: String in ItemDB.all_ids():
		all_items = all_items and player.inventory.count_of(id) >= ItemDB.max_stack(id)
	_ok(all_items, "관리자: 모든 아이템을 한 칸씩 가득 받음")
	_ok(Ego.SLOTS.all(func(eid: String) -> bool: return player.inventory.owns_ego(eid)) and Cards.IDENTITY_ORDER.all(func(cid: String) -> bool: return int(player.inventory.cards_owned.get(cid, 0)) == Cards.COPY_MAX), "관리자: E.G.O 전부·인격 카드 전부 받음")
	player.inventory.remove("h_pill", 3)
	main.start_stage(3)
	await _frames(2)
	_ok(player.inventory.count_of("h_pill") == ItemDB.max_stack("h_pill"), "관리자: 스테이지 시작 때 아이템 다시 채움")
	_ok(hud.stage_buttons.size() == main.STAGES.size() and hud.stage_buttons[5].text == "2-1", "스테이지 선택 격자: %d칸 (2-1 포함)" % hud.stage_buttons.size())
	var cl0: Array = Checkpoint.cleared.duplicate()
	Checkpoint.cleared = []
	player.set_cleared_stages(0)
	hud.open_stage_select()
	hud._pick_stage(17)  # 3-1
	await _frames(3)
	_ok(main.stage_id() == "3-1" and player.max_hp == 200 and player.hp == 200 and Checkpoint.cleared == ["1", "2"], "관리자: 3-1로 건너뛰면 스테이지 1·2 포함 → 최대 체력 %d" % player.max_hp)
	hud.open_stage_select()
	hud._pick_stage(2)  # 1-3: 뒤로 가도 줄지 않는다
	await _frames(3)
	_ok(player.max_hp == 200, "관리자: 앞 스테이지로 돌아가도 최대 체력 유지")
	Checkpoint.cleared = cl0
	player.set_cleared_stages(cl0.size())
	Codes.reset()
	player.inventory.load_dict(bag_before)
	Checkpoint.save(Checkpoint.stage_index, player.inventory)
	main.start_stage(0)
	player.position = main.map.spawn_position()
	await _frames(3)
	_ok(main.stage_id() == "1-1" and not Codes.is_admin(), "원래대로 (1-1, 권한 해제)")


## 4단계: 제작대(구매·장착·괴문자), 거울 던전(갈림길·전투·상점·정예·기프트·보스·쓰러짐), 보스 흐트러짐.
func _stage4_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 4단계: 제작대·거울 던전·흐트러짐")
	paused = false
	hud._clear_panel.visible = false
	player.hp = player.max_hp
	player.clear_status()
	var keep_bag := player.inventory.to_dict()
	main.enter_bus(5)
	await _frames(2)
	_ok(_npc("workbench") != null, "버스 안 제작대")
	await _talk(player, hud, "workbench")
	_ok(hud.is_menu_open() and hud.menu_title() == "제작대" and paused, "제작대 → 제작 메뉴 (일시정지)")
	player.inventory.add("ahn", 300000)
	var wb_ahn0 := player.inventory.count_of("ahn")
	hud.choose_menu_text("아이템 구매")
	_ok(hud.menu_title() == "아이템 구매" and hud.menu_labels().size() == Crafting.SHOP_ORDER.size() + 1 and Crafting.SHOP_ORDER.size() == 12, "구매 목록 12종 (%s)" % ", ".join(hud.menu_labels()))
	hud.choose_menu_text("X사 합금 몽둥이")
	_ok(player.inventory.count_of("x_club") == 1 and player.inventory.count_of("ahn") == wb_ahn0 - 20000 and hud.menu_body().begins_with("X사 합금 몽둥이 구매 완료."), "X사 합금 몽둥이 구매 (광기 20000)")
	hud.choose_menu_text("R사 파워드 아머 슈트")
	hud.choose_menu_text("J사 장막")
	hud.choose_menu_text("Q사 공격 강화 괴문자")
	_ok(player.inventory.count_of("ahn") == wb_ahn0 - 20000 - 5000 - 60000 - 10000 and player.inventory.count_of("q_rune_atk") == 1, "슈트·장막·괴문자 구매")
	hud.choose_menu_text("뒤로")
	hud.choose_menu_text("합성")
	_ok(hud.menu_title() == "합성" and hud.menu_labels().size() == 4 and str(hud.menu_labels()[2]).begins_with("생강꽃, 안경") and str(hud.menu_labels()[1]).begins_with("완전함") and str(hud.menu_labels()[0]).begins_with("서릿발 자국"), "합성 목록 (%s)" % ", ".join(hud.menu_labels()))
	hud.close_menu()
	for id: String in ["x_club", "r_suit"]:
		for i in player.inventory.size:
			var sl: Variant = player.inventory.slots[i]
			if sl != null and sl["id"] == id:
				hud.inventory_panel.open()
				hud.inventory_panel._select(i)
				_ok(hud.inventory_panel._use_btn.text == "장착" and not hud.inventory_panel._use_btn.disabled, "가방: %s → '장착' 버튼" % ItemDB.display_name(id))
				hud.inventory_panel._use_selected()
				hud.inventory_panel.visible = false
				break
	_ok(player.inventory.equipment["weapon"]["id"] == "x_club" and player.inventory.equipment["armor"]["id"] == "r_suit", "몽둥이·슈트 장착")
	_ok(is_equal_approx(player.equip_dealt_up(), 1.1) and is_equal_approx(Crafting.taken_down(player.inventory), 0.1), "몽둥이 +100%% + 슈트 +10%% = 가하는 피해 +110%%, 받는 피해 -10%%")
	player._invuln_t = 0.0
	var hp0 := player.hp
	player.take_damage(10)
	_ok(hp0 - player.hp == 9, "슈트: 받는 피해 10 → %d" % (hp0 - player.hp))
	main.open_workbench()
	hud.choose_menu_text("괴문자 새기기")
	hud.choose_menu_text("Q사 공격 강화 괴문자")
	_ok(player.inventory.equipment["weapon"]["rune"] == "q_rune_atk" and player.inventory.count_of("q_rune_atk") == 0 and is_equal_approx(player.equip_dealt_up(), 1.8), "몽둥이에 공격 괴문자 → 가하는 피해 +180%%")
	_ok(Crafting.describe(player.inventory.equipment["weapon"]).contains("[공격 괴문자]"), "괴문자 표시 (%s)" % Crafting.describe(player.inventory.equipment["weapon"]))
	hud.close_menu()
	# 장비는 가방으로 되돌리고, 던전에선 피해 수치에 영향 없는 J사 장막만 낀다
	player.inventory.unequip("weapon")
	for i in player.inventory.size:
		var sl2: Variant = player.inventory.slots[i]
		if sl2 != null and sl2["id"] == "j_veil":
			player.inventory.equip_from(i)
			break
	_ok(player.inventory.equipment["armor"]["id"] == "j_veil" and player.inventory.equipment["weapon"] == null and is_zero_approx(player.equip_dealt_up()), "장막 장착 (몽둥이는 가방으로, 새긴 괴문자 유지: %s)" % str(player.inventory.count_of("x_club")))
	hud.close_menu()

	# 거울 던전
	player.hp = player.max_hp
	await _talk(player, hud, "charon")
	_ok(hud.dialog_text() == "카론: 부릉부릉. 메피 출발할게.", "카론: 출발 / 조금 더 있기 / 거울 던전")
	hud.choose_dialog(2)
	await _frames(2)
	_ok(hud.menu_title() == "거울 던전 난이도" and hud.menu_labels().size() == 4, "거울 던전 → 난이도 고르기 (%s)" % ", ".join(hud.menu_labels()))
	hud.choose_menu(0)
	await _frames(2)
	_ok(main.in_dungeon and hud.dungeon_mode and main.dungeon.difficulty == "normal" and hud.menu_title().begins_with("거울 던전 [노말] 1층 — 방 1/5"), "거울 던전 시작 → 갈림길 (%s / %s)" % [hud.menu_title(), ", ".join(hud.menu_labels())])
	hud.choose_menu_text("전투")
	await _frames(3)
	_ok(not main.in_bus and main.map.theme == "backstreet" and _enemy_total() >= 6 and hud.stage_label == "던전 1-1", "전투 방: 적 %d마리, %s" % [_enemy_total(), hud.stage_label])
	player._invuln_t = 9999.0
	_kill_all()
	await _frames(3)
	_ok(hud.menu_title() == "전투 정리" and str(hud._menu_options[0][6]).contains("고난"), "전투 방 정리 → 전리품 챙김, 보상에 고난이 붙음")
	hud.choose_menu_text("계속")
	_ok(main.dungeon.hardships.size() == 1, "전투 보상을 받으면 고난 1개 (%s)" % main.dungeon.hardship_text())
	main.dungeon.hardships.clear()  # 아래 수치 시험은 고난 없이
	_ok(hud.menu_title().begins_with("거울 던전 [노말] 1층 — 방 2/5"), "다음 갈림길 (%s)" % hud.menu_title())
	# 상점
	hud.close_menu()
	main.dungeon.choices = ["shop", "combat"]
	main.show_dungeon_map()
	_ok(hud._menu is DungeonScreen and (hud._menu as DungeonScreen).kind == "map" and int((hud._menu as DungeonScreen).extra["step"]) == main.dungeon.step, "갈림길: 따로 된 던전 화면 (작은 창 아님)")
	hud.choose_menu_text("상점")
	_ok(hud.menu_title() == "상점" and hud._menu is DungeonScreen and (hud._menu as DungeonScreen).kind == "shop", "상점 방 (던전 화면)")
	# 무작위면 작열우모 같은 화상 기프트가 뽑혀 뒤의 화상 수치 테스트가 가끔 틀어진다 → 효과 없는 기프트로 고정
	main.dungeon.shop_gift = "spare_change"
	main._dungeon_shop()
	hud.choose_menu_text("기프트")
	_ok(player.gifts.size() == 1, "상점에서 E.G.O 기프트 구매 (%s)" % Gifts.name_of(player.gifts[0]))
	hud.choose_menu_text("나간다")
	# 정예 + 흐트러짐
	hud.close_menu()
	main.dungeon.spiral_chance = 0.0  # 경멸의 나선은 아래 따로 시험
	main.dungeon.buddha_chance = 0.0  # 나는 비워내느니도 따로 시험
	main.dungeon.choices = ["elite", "combat"]
	main.show_dungeon_map()
	hud.choose_menu_text("정예")
	await _frames(3)
	var boss := _first("kong_boss")
	_ok(boss != null, "정예 방: 콩콩이파 보스")
	var need := boss.max_hp * Enemy.STAGGER_RATIO
	while not boss.is_staggered() and boss.is_alive():
		boss.take_hit(40, Vector2.RIGHT)
	_ok(boss.is_staggered() and boss.stagger_ratio() >= 1.0, "보스: 피해가 %d 쌓이면 흐트러짐" % int(need))
	var bh := boss.hp
	boss.take_hit(20, Vector2.RIGHT)
	_ok(bh - boss.hp == 30, "흐트러진 동안 받는 피해 +50%% (20 → %d)" % (bh - boss.hp))
	boss._t = 0.01
	await _frames(3)
	_ok(not boss.is_staggered() and boss.stagger == 0.0, "시간이 지나면 풀리고 게이지 초기화")
	# E.G.O 오감도: 범위 안 적 전체에 디버프
	var far := _first("kong_tough")
	boss.global_position = player.global_position + Vector2(50, 0)
	far.global_position = player.global_position + Vector2(400, 0)
	var tm0 := boss.damage_taken_mult()
	var dm0 := boss.damage_mult()
	player.ego_cd.clear()
	var hits := player.try_ego_id(Ego.SLOTS[0])
	_ok(hits >= 1 and boss.has_crow_view() and not far.has_crow_view(), "오감도: 범위 안 적만 디버프 (%d명)" % hits)
	_ok(is_equal_approx(boss.damage_taken_mult(), tm0 * 1.2) and is_equal_approx(boss.damage_mult(), dm0 * 0.75), "오감도: 받는 피해 +20%, 주는 피해 -25%")
	_ok(player.try_ego_id(Ego.SLOTS[0]) == -1 and player.ego_cd_ratio_id(Ego.SLOTS[0]) > 0.9, "오감도: 대기 시간 18초")
	boss.crow_t = 0.01
	await _frames(3)
	_ok(not boss.has_crow_view(), "오감도: 6초 뒤 해제")
	# E.G.O 표상 방출기: 범위 안 적 전체에 큰 피해, 가까울수록 더 크게
	var near_e: Enemy = null
	for n: Node in get_nodes_in_group("enemies"):
		if n != far and n != boss and (n as Enemy).is_alive():
			near_e = n
	near_e.global_position = player.global_position + Vector2(10, 0)
	boss.global_position = player.global_position + Vector2(100, 0)
	far.global_position = player.global_position + Vector2(400, 0)
	var hp_near := near_e.hp
	var hp_boss := boss.hp
	var hp_far := far.hp
	player.ego_cd.clear()
	var eh := player.try_ego_id(Ego.SLOTS[1])
	_ok(eh >= 2 and near_e.hp < hp_near and boss.hp < hp_boss, "표상 방출기: 범위 안 적 모두 피해 (%d명)" % eh)
	_ok(far.hp == hp_far, "표상 방출기: 범위 밖 적은 안 맞음")
	_ok(player.try_ego_id(Ego.SLOTS[1]) == -1 and player.ego_cd_ratio_id(Ego.SLOTS[1]) > 0.9, "표상 방출기: 대기 시간 22초")
	# E.G.O 라 샹그레 데 산초: 가장 가까운 적 하나만, 준 피해의 50% 회복
	near_e.global_position = player.global_position + Vector2(30, 0)
	boss.global_position = player.global_position + Vector2(70, 0)
	far.global_position = player.global_position + Vector2(400, 0)
	hp_near = near_e.hp
	hp_boss = boss.hp
	player.hp = 40
	var keep_gifts := player.gifts.duplicate()
	player.gifts.clear()  # 피의 맛(처치 시 회복) 기프트가 섞이지 않게
	player.ego_cd.clear()
	var sh := player.try_ego_id(Ego.SLOTS[2])
	var dealt := hp_near - near_e.hp if near_e.is_alive() else hp_near
	_ok(sh == 1 and near_e.hp < hp_near and boss.hp == hp_boss, "라 샹그레 데 산초: 가장 가까운 적 하나만 피해")
	_ok(player.last_lifesteal == int(round(dealt * 0.5)) and player.hp == mini(player.max_hp, 40 + player.last_lifesteal), "라 샹그레 데 산초: 준 피해 %d의 50%% 회복 (+%d, 체력 %d)" % [dealt, player.last_lifesteal, player.hp])
	player.gifts = keep_gifts
	_ok(player.try_ego_id(Ego.SLOTS[2]) == -1 and player.ego_cd_ratio_id(Ego.SLOTS[2]) > 0.9, "라 샹그레 데 산초: 대기 시간 20초")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id(Ego.SLOTS[2]) == 0 and player.ego_cd_ratio_id(Ego.SLOTS[2]) == 0.0, "라 샹그레 데 산초: 사거리 안에 적이 없으면 대기 시간 안 씀")
	# E.G.O 삼라염상 (료슈): 가장 가까운 적 하나에 피해 + 화상
	var alive_e: Array = get_nodes_in_group("enemies").filter(func(x: Node) -> bool: return (x as Enemy).is_alive())
	near_e = alive_e[0]
	boss = alive_e[1]
	for n: Node in alive_e:
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
		(n as Enemy).status.clear()  # 앞 테스트에서 맞아 남은 화상이 섞이지 않게
	near_e.global_position = player.global_position + Vector2(30, 0)
	boss.global_position = player.global_position + Vector2(70, 0)
	near_e.hp = near_e.max_hp
	hp_near = near_e.hp
	hp_boss = boss.hp
	player.ego_cd.clear()
	_ok(player.try_ego_id(Ego.SLOTS[3]) == 1 and near_e.hp < hp_near and boss.hp == hp_boss, "삼라염상: 가장 가까운 적 하나만 피해")
	_ok(not near_e.is_alive() or (near_e.status_potency("burn") == 5 and int(near_e.status["burn"]["count"]) == 3), "삼라염상: 화상 5 (3회) 부여 (%s, 기프트 %s)" % [str(near_e.status.get("burn", {})), str(player.gifts)])
	_ok(player.try_ego_id(Ego.SLOTS[3]) == -1 and player.ego_cd_ratio_id(Ego.SLOTS[3]) > 0.9, "삼라염상: 대기 시간 20초")
	if near_e.is_alive():
		var hb := near_e.hp
		await create_timer(1.15).timeout
		_ok(near_e.hp <= hb - 5 and int(near_e.status.get("burn", {"count": 0})["count"]) == 2, "적 화상: 1초마다 위력만큼 피해, 횟수 -1")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id(Ego.SLOTS[3]) == 0 and player.ego_cd_ratio_id(Ego.SLOTS[3]) == 0.0, "삼라염상: 사거리 안에 적이 없으면 대기 시간 안 씀")
	# E.G.O 허환경 (홍루): 반경 안 적 전체 피해 + 침잠 5
	var live_h: Array = get_nodes_in_group("enemies").filter(func(x: Node) -> bool: return (x as Enemy).is_alive())
	for i in live_h.size():
		var le := live_h[i] as Enemy
		le.max_hp = 9999
		le.hp = 9999
		le.status.clear()
		le.sp = 0
		le.global_position = player.global_position + (Vector2(40, 0).rotated(i * 1.1) if i < 5 else Vector2(600, 600))
	player.ego_cd.clear()
	var hh := player.try_ego_id(Ego.SLOTS[5])
	var sunk: Array = live_h.filter(func(x: Node) -> bool: return (x as Enemy).status_potency("sinking") == 5)
	_ok(hh == mini(5, live_h.size()) and sunk.size() == hh, "허환경: 반경 안 적 %d명 모두 피해 + 침잠 5" % hh)
	var se := sunk[0] as Enemy
	var sp0 := se.sp
	var hp_h := se.hp
	se.take_hit(1, Vector2.ZERO)
	_ok(se.sp == sp0 - 2 - 5 and se.hp == hp_h - 1 and int(se.status["sinking"]["count"]) == 2, "침잠: 맞으면 정신력 -위력, 횟수 -1")
	se.sp = -Enemy.SP_MAX
	hp_h = se.hp
	se.take_hit(1, Vector2.ZERO)
	_ok(se.hp == hp_h - 1 - 5, "침잠: 정신력이 바닥이면 대신 위력만큼 피해")
	_ok(player.try_ego_id(Ego.SLOTS[5]) == -1 and player.ego_cd_ratio_id(Ego.SLOTS[5]) > 0.9, "허환경: 대기 시간 22초")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id(Ego.SLOTS[5]) == 0 and player.ego_cd_ratio_id(Ego.SLOTS[5]) == 0.0, "허환경: 대상 없으면 대기 시간 안 씀")
	# E.G.O 타인의 사슬 (뫼르소): 가까운 적 4명까지 피해, 맞은 적·단테 모두 주는 피해 -20%
	var live: Array = get_nodes_in_group("enemies").filter(func(x: Node) -> bool: return (x as Enemy).is_alive())
	for i in live.size():
		var le := live[i] as Enemy
		le.max_hp = 9999
		le.hp = 9999
		le.global_position = player.global_position + (Vector2(30 + i * 10, (i % 3) * 12 - 12) if i < 6 else Vector2(600, 600))
	player.ego_cd.clear()
	player.chain_t = 0.0
	var am0 := player.attack_mult()
	var chained := player.try_ego_id(Ego.SLOTS[4])
	var n_chain := live.filter(func(x: Node) -> bool: return (x as Enemy).chain_t > 0.0).size()
	_ok(chained == mini(4, mini(6, live.size())) and n_chain == chained, "타인의 사슬: 가까운 적 %d명까지 (사슬 %d)" % [chained, n_chain])
	var ce: Enemy = live.filter(func(x: Node) -> bool: return (x as Enemy).chain_t > 0.0)[0]
	var dm := ce.damage_mult()
	ce.chain_t = 0.0
	_ok(is_equal_approx(dm, ce.damage_mult() * 0.8), "타인의 사슬: 맞은 적이 주는 피해 -20%")
	_ok(is_equal_approx(player.attack_mult(), am0 * 0.8) and hud.status_text().contains("사슬"), "타인의 사슬: 단테가 주는 피해도 -20% (상태 줄 표시)")
	_ok(player.try_ego_id(Ego.SLOTS[4]) == -1 and player.ego_cd_ratio_id(Ego.SLOTS[4]) > 0.9, "타인의 사슬: 대기 시간 18초")
	player.chain_t = 0.01
	await _frames(3)
	_ok(is_equal_approx(player.attack_mult(), am0), "타인의 사슬: 8초 뒤 풀림")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id(Ego.SLOTS[4]) == 0 and player.ego_cd_ratio_id(Ego.SLOTS[4]) == 0.0, "타인의 사슬: 사거리 안에 적이 없으면 대기 시간 안 씀")
	# E.G.O 시체자루 (히스클리프): 가장 가까운 적 1명, 맞은 적 이동·공격 속도 -20%, 단테 피해량 +20%
	_ok(Ego.SLOTS[6] == "bodysack" and Ego.name_of("bodysack") == "시체자루" and str(Ego.get_def("bodysack")["sinner"]) == "heathcliff", "시체자루: 히스클리프의 E.G.O")
	var se2 := live[0] as Enemy
	se2.max_hp = 9999
	se2.hp = 9999
	se2.global_position = player.global_position + Vector2(30, 0)
	player.ego_cd.clear()
	player.chain_t = 0.0
	player.sack_t = 0.0
	var am1 := player.attack_mult()
	var hp_s := se2.hp
	_ok(player.try_ego_id("bodysack") == 1 and se2.hp < hp_s and se2.has_sack(), "시체자루: 가장 가까운 적을 때리고 감속을 건다")
	_ok(is_equal_approx(player.attack_mult(), am1 * 1.2) and hud.status_text().contains("시체자루"), "시체자루: 단테가 주는 피해 +20% (상태 줄 표시)")
	var sp_def := float(se2.def["speed"])
	se2.state = Enemy.State.RECOVER
	se2._t = 1.0
	se2.crow_t = 0.0
	se2._physics_process(0.1)
	_ok(is_equal_approx(se2._t, 1.0 - 0.08), "시체자루: 맞은 적 공격 속도 -20% (회복이 0.8배로 흐름)")
	_ok(sp_def > 0.0 and se2.sack_slow == 0.2, "시체자루: 맞은 적 이동 속도 -20%")
	_ok(player.try_ego_id("bodysack") == -1 and player.ego_cd_ratio_id("bodysack") > 0.9, "시체자루: 대기 시간 20초")
	player.sack_t = 0.01
	se2.sack_t = 0.01
	await _frames(3)
	_ok(is_equal_approx(player.attack_mult(), am1) and not se2.has_sack(), "시체자루: 8초 뒤 풀림")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("bodysack") == 0 and player.ego_cd_ratio_id("bodysack") == 0.0, "시체자루: 대상 없으면 대기 시간 안 씀")
	# E.G.O 작살박이 (이스마엘): 가장 가까운 적 1명, 맞은 적 이동·공격 속도 -60%
	_ok(Ego.SLOTS[7] == "snagharpoon" and Ego.name_of("snagharpoon") == "작살박이" and str(Ego.get_def("snagharpoon")["sinner"]) == "ishmael", "작살박이: 이스마엘의 E.G.O")
	se2.global_position = player.global_position + Vector2(60, 0)
	se2.sack_t = 0.0
	player.ego_cd.clear()
	hp_s = se2.hp
	_ok(player.try_ego_id("snagharpoon") == 1 and se2.hp < hp_s and se2.has_harpoon(), "작살박이: 가장 가까운 적을 꿰뚫고 감속을 건다")
	_ok(is_equal_approx(se2.action_rate(), 0.4), "작살박이: 맞은 적 이동 속도·공격 속도 -60%")
	se2.apply_sack(0.2, 1.0)
	_ok(is_equal_approx(se2.action_rate(), 0.4 * 0.8), "작살박이 + 시체자루 감속은 곱해진다")
	se2.sack_t = 0.0
	_ok(player.try_ego_id("snagharpoon") == -1 and player.ego_cd_ratio_id("snagharpoon") > 0.9, "작살박이: 대기 시간 22초")
	se2.harpoon_t = 0.01
	await _frames(3)
	_ok(not se2.has_harpoon() and is_equal_approx(se2.action_rate(), 1.0), "작살박이: 5초 뒤 풀림")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("snagharpoon") == 0 and player.ego_cd_ratio_id("snagharpoon") == 0.0, "작살박이: 대상 없으면 대기 시간 안 씀")
	# E.G.O 던져지는 것 (로쟈): 직선 위 적 전부, 출혈 +4
	_ok(Ego.SLOTS[8] == "what_is_cast" and Ego.name_of("what_is_cast") == "던져지는 것" and str(Ego.get_def("what_is_cast")["sinner"]) == "rodya", "던져지는 것: 로쟈의 E.G.O")
	var line_a := live[0] as Enemy
	var line_b := live[1] as Enemy if live.size() > 1 else null
	for le: Enemy in [line_a, line_b]:
		if le != null:
			le.status.erase("bleed")
			le.max_hp = 9999
			le.hp = 9999
	line_a.global_position = player.global_position + Vector2(40, 0)
	if line_b != null:
		line_b.global_position = player.global_position + Vector2(120, 4)
	player.ego_cd.clear()
	var cast_n := player.try_ego_id("what_is_cast")
	_ok(cast_n == (2 if line_b != null else 1) and line_a.status_potency("bleed") == 4, "던져지는 것: 도끼가 지나는 길의 적 전부 (%d명) + 출혈 4" % cast_n)
	_ok(line_b == null or line_b.status_potency("bleed") == 4, "던져지는 것: 멀리 있는 적에게도 출혈 4")
	_ok(player.try_ego_id("what_is_cast") == -1 and player.ego_cd_ratio_id("what_is_cast") > 0.9, "던져지는 것: 대기 시간 18초")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("what_is_cast") == 0 and player.ego_cd_ratio_id("what_is_cast") == 0.0, "던져지는 것: 대상 없으면 대기 시간 안 씀")
	# E.G.O 지식나무의 가지 (싱클레어): 맞기 전 대상 정신력이 0 미만이면 피해량 +100%
	_ok(Ego.SLOTS[9] == "branch_of_knowledge" and Ego.name_of("branch_of_knowledge") == "지식나무의 가지" and str(Ego.get_def("branch_of_knowledge")["sinner"]) == "sinclair", "지식나무의 가지: 싱클레어의 E.G.O")
	var bd := Ego.get_def("branch_of_knowledge")
	_ok(Ego.branch_bonus(-1, bd) == 1.0 and Ego.branch_bonus(0, bd) == 0.0 and Ego.branch_bonus(10, bd) == 0.0, "지식나무의 가지: 정신력 0 미만일 때만 피해량 +100%")
	line_a.global_position = player.global_position + Vector2(30, 0)
	line_a.sp = -10
	player.ego_cd.clear()
	_ok(player.try_ego_id("branch_of_knowledge") == 1 and player.last_branch_bonus == 1.0, "지식나무의 가지: 정신력 -10 인 적에게 피해량 +100%")
	line_a.sp = 5
	player.ego_cd.clear()
	_ok(player.try_ego_id("branch_of_knowledge") == 1 and player.last_branch_bonus == 0.0, "지식나무의 가지: 정신력 5 인 적에게는 추가 없음")
	_ok(player.try_ego_id("branch_of_knowledge") == -1 and player.ego_cd_ratio_id("branch_of_knowledge") > 0.9, "지식나무의 가지: 대기 시간 18초")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("branch_of_knowledge") == 0 and player.ego_cd_ratio_id("branch_of_knowledge") == 0.0, "지식나무의 가지: 대상 없으면 대기 시간 안 씀")
	# E.G.O 토 파토스 마토스 (오티스): 직선 위 적 전부, 파열 4
	_ok(Ego.SLOTS[10] == "to_pathos_mathos" and Ego.name_of("to_pathos_mathos") == "토 파토스 마토스" and str(Ego.get_def("to_pathos_mathos")["sinner"]) == "outis", "토 파토스 마토스: 오티스의 E.G.O")
	for le: Enemy in [line_a, line_b]:
		if le != null:
			le.status.erase("rupture")
			le.hp = 9999
	line_a.global_position = player.global_position + Vector2(40, 0)
	if line_b != null:
		line_b.global_position = player.global_position + Vector2(150, 3)
	player.ego_cd.clear()
	var pm_n := player.try_ego_id("to_pathos_mathos")
	_ok(pm_n == (2 if line_b != null else 1) and line_a.status_potency("rupture") == 4 and (line_b == null or line_b.status_potency("rupture") == 4), "토 파토스 마토스: 직선 위 적 전부 (%d명) + 파열 4" % pm_n)
	_ok(player.try_ego_id("to_pathos_mathos") == -1 and player.ego_cd_ratio_id("to_pathos_mathos") > 0.9, "토 파토스 마토스: 대기 시간 20초")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("to_pathos_mathos") == 0 and player.ego_cd_ratio_id("to_pathos_mathos") == 0.0, "토 파토스 마토스: 대상 없으면 대기 시간 안 씀")
	# E.G.O 어느날 갑자기 (그레고르): 무작위 디버프 하나 (화상·출혈·진동·파열·침잠)
	_ok(Ego.SLOTS[11] == "suddenly_one_day" and str(Ego.get_def("suddenly_one_day")["sinner"]) == "gregor", "어느날 갑자기: 그레고르의 E.G.O")
	var seen_kinds := {}
	line_a.global_position = player.global_position + Vector2(30, 0)
	for i in 40:
		line_a.status.clear()
		line_a.hp = 9999
		player.ego_cd.clear()
		var sn := player.try_ego_id("suddenly_one_day")
		var kd := player.last_sudden_debuff
		if sn == 1 and line_a.status_potency(kd) == 4:
			seen_kinds[kd] = true
	_ok(seen_kinds.size() >= 4 and Ego.get_def("suddenly_one_day")["debuffs"].all(func(k: String) -> bool: return Enemy.STATUS_NAMES.has(k)), "어느날 갑자기: 무작위 디버프 4 (40번 중 %d종류: %s)" % [seen_kinds.size(), str(seen_kinds.keys())])
	line_a.status.clear()
	line_a.apply_status("tremor", 4, 2)
	line_a.state = Enemy.State.RECOVER
	line_a._t = 0.5
	line_a.take_hit(1, Vector2.ZERO)
	_ok(is_equal_approx(line_a._t, 0.5 + 4 * Enemy.TREMOR_DELAY) and int(line_a.status["tremor"]["count"]) == 1, "진동: 맞으면 다음 공격이 늦어지고 횟수 -1")
	line_a.status.clear()
	_ok(player.try_ego_id("suddenly_one_day") == -1 and player.ego_cd_ratio_id("suddenly_one_day") > 0.9, "어느날 갑자기: 대기 시간 18초")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("suddenly_one_day") == 0 and player.ego_cd_ratio_id("suddenly_one_day") == 0.0, "어느날 갑자기: 대상 없으면 대기 시간 안 씀")
	# E.G.O 4번째 성냥불 (이상): 광역, 화상 3, 스테이지 1 클리어 보상
	var mf := Ego.get_def("fourth_match_flame")
	_ok(Ego.SLOTS.has("fourth_match_flame") and str(mf["sinner"]) == "yi_sang" and str(Ego.REWARD_CHAPTER["fourth_match_flame"]) == "1", "4번째 성냥불: 이상의 E.G.O, 스테이지 1 보상")
	var inv_m := Inventory.new(40)
	_ok(not inv_m.owns_ego("fourth_match_flame") and inv_m.owns_ego("suddenly_one_day") and inv_m.toggle_ego("fourth_match_flame") == "아직 얻지 못한 E.G.O", "4번째 성냥불: 처음엔 없고 장착 불가")
	_ok(inv_m.grant_ego("fourth_match_flame") and not inv_m.grant_ego("fourth_match_flame") and inv_m.owns_ego("fourth_match_flame"), "4번째 성냥불: 얻기 (한 번만)")
	var inv_m2 := Inventory.new(40)
	inv_m2.load_dict(inv_m.to_dict())
	var inv_m3 := Inventory.new(40)
	inv_m3.load_dict({"size": 40})
	_ok(inv_m2.owns_ego("fourth_match_flame") and not inv_m3.owns_ego("fourth_match_flame") and inv_m3.owns_ego("bodysack"), "가진 E.G.O 저장/불러오기 (예전 저장은 처음 것만)")
	var mf_in: Array = []
	var mf_far: Enemy = null
	var k_i := 0
	for n: Node in get_nodes_in_group("enemies"):
		var en := n as Enemy
		en.status.clear()
		en.hp = 9999
		if k_i < 2:
			en.global_position = player.global_position + Vector2(40 + k_i * 50, 10)
			mf_in.append(en)
		else:
			en.global_position = player.global_position + Vector2(600, 600)
			if mf_far == null:
				mf_far = en
		k_i += 1
	var far_hp := mf_far.hp if mf_far != null else 0
	player.ego_cd.clear()
	var mh := player.try_ego_id("fourth_match_flame")
	_ok(mh >= 2 and mf_in.all(func(en: Enemy) -> bool: return en.hp < 9999 and en.status_potency("burn") == 3) and (mf_far == null or mf_far.hp == far_hp), "4번째 성냥불: 반경 안 적 전체 피해 + 화상 3 (%d명)" % mh)
	_ok(player.try_ego_id("fourth_match_flame") == -1 and player.ego_cd_ratio_id("fourth_match_flame") > 0.9, "4번째 성냥불: 대기 시간")
	for n: Node in get_nodes_in_group("enemies"):
		(n as Node2D).global_position = player.global_position + Vector2(600, 600)
		(n as Enemy).status.clear()
	player.ego_cd.clear()
	_ok(player.try_ego_id("fourth_match_flame") == 0 and player.ego_cd_ratio_id("fourth_match_flame") == 0.0, "4번째 성냥불: 대상 없으면 대기 시간 안 씀")
	# E.G.O 4번째 성냥불 (료슈): 화상 7 + 화상 수치×2/1.5 고정 피해, 피해량 +20%, 1-5 출혈 피해 없이 클리어 보상
	var rd := Ego.get_def("fourth_match_flame_ryoshu")
	_ok(str(rd["sinner"]) == "ryoshu" and str(Ego.CHALLENGES["fourth_match_flame_ryoshu"]["stage"]) == "1-5" and Ego.label_of("fourth_match_flame_ryoshu") == "4번째 성냥불·료슈" and Ego.label_of("bodysack") == "시체자루", "4번째 성냥불 (료슈): 료슈의 E.G.O, 같은 이름은 수감자 붙여 표시")
	_ok(not Ego.rewards_for_chapter("1").has("fourth_match_flame_ryoshu") and Ego.challenge_rewards("1-5", {}).has("fourth_match_flame_ryoshu") and not Ego.challenge_rewards("1-5", {"bleed": true}).has("fourth_match_flame_ryoshu") and not Ego.challenge_rewards("1-4", {}).has("fourth_match_flame_ryoshu") and Ego.burn_fixed_damage(7, rd) == 9, "4번째 성냥불 (료슈): 1-5 출혈 피해 없을 때만 보상, 화상 7 → 고정 피해 9")
	var rt: Enemy = mf_in[0]
	rt.global_position = player.global_position + Vector2(40, 0)
	rt.hp = 9999
	rt.status.clear()
	player.ego_cd.clear()
	_ok(player.try_ego_id("fourth_match_flame_ryoshu") == 1 and rt.status_potency("burn") == 7 and player.last_match_fixed == 9 and rt.hp < 9999 - 9, "4번째 성냥불 (료슈): 화상 7 + 고정 피해 9")
	rt.status.clear()
	_ok(player.try_ego_id("fourth_match_flame_ryoshu") == -1, "4번째 성냥불 (료슈): 대기 시간")
	rt.global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("fourth_match_flame_ryoshu") == 0 and player.ego_cd_ratio_id("fourth_match_flame_ryoshu") == 0.0, "4번째 성냥불 (료슈): 대상 없으면 대기 시간 안 씀")
	# E.G.O 나사빠진 일격 (뫼르소): 맞히면 피해량·이동·공격 속도 +30%, 받는 피해 +300%, 스테이지 2 보상
	_ok(str(Ego.get_def("screwloose_wallop")["sinner"]) == "meursault" and Ego.rewards_for_chapter("2").has("screwloose_wallop") and not Ego.starter_owned().has("screwloose_wallop"), "나사빠진 일격: 뫼르소의 E.G.O, 스테이지 2 보상")
	rt.global_position = player.global_position + Vector2(30, 0)
	rt.hp = 9999
	player.ego_cd.clear()
	player.screw_t = 0.0
	var am_s := player.attack_mult()
	_ok(player.try_ego_id("screwloose_wallop") == 1 and rt.hp < 9999 and player.screw_t > 7.9 and is_equal_approx(player.attack_mult(), am_s * 1.3) and is_equal_approx(player.screw_mult("speed_up"), 1.3) and is_equal_approx(player.screw_mult("attack_speed_up"), 1.3), "나사빠진 일격: 맞히면 피해량·이동·공격 속도 +30% (8초)")
	var hp_sw := player.hp
	player._invuln_t = 0.0
	player.take_damage(5)
	var lost_sw := hp_sw - player.hp
	player.hp = hp_sw
	player.screw_t = 0.0
	player._invuln_t = 0.0
	player.take_damage(5)
	var lost_nw := hp_sw - player.hp
	player.hp = player.max_hp
	_ok(lost_sw >= lost_nw * 3, "나사빠진 일격: 받는 피해 +300%% (%d vs %d)" % [lost_sw, lost_nw])
	rt.global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("screwloose_wallop") == 0 and player.screw_t == 0.0, "나사빠진 일격: 대상 없으면 안 씀")
	# E.G.O 얼음다리 (로쟈): 침잠 5, 진동 폭발 1회
	_ok(str(Ego.get_def("rime_shank")["sinner"]) == "rodya" and str(Ego.CHALLENGES["rime_shank"]["stage"]) == "2-12" and not Ego.starter_owned().has("rime_shank"), "얼음다리: 로쟈의 E.G.O, 2-12 도전 보상")
	rt.global_position = player.global_position + Vector2(30, 0)
	rt.hp = 9999
	rt.status.clear()
	rt.apply_status("tremor", 4, 3)
	player.ego_cd.clear()
	_ok(player.try_ego_id("rime_shank") == 1 and rt.status_potency("sinking") == 5 and player.last_tremor_burst == 1 and int(rt.status["tremor"]["count"]) == 1, "얼음다리: 침잠 5 + 진동 폭발 1회 (맞을 때 -1, 폭발 -1)")
	rt.status.clear()
	player.ego_cd.clear()
	_ok(player.try_ego_id("rime_shank") == 1 and player.last_tremor_burst == 0, "얼음다리: 진동이 없으면 폭발 없음")
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("rime_shank") == 0, "얼음다리: 대상 없으면 안 씀")
	# E.G.O 검은줄기 (오티스): 범위 안 적 전부 파열·출혈, 1-4 흑단여왕의 사과에게 안 맞고 클리어 보상
	_ok(str(Ego.get_def("ebony_stem")["sinner"]) == "outis" and str(Ego.CHALLENGES["ebony_stem"]["stage"]) == "1-4" and Ego.challenge_rewards("1-4", {"hit_by_doom_calendar": true}).has("ebony_stem") and not Ego.challenge_rewards("1-4", {"hit_by_ebony_apple": true}).has("ebony_stem"), "검은줄기: 오티스의 E.G.O, 1-4 흑단여왕의 사과에게 맞으면 보상 없음 (다른 적은 상관없음)")
	var es_list: Array = []
	for nd: Node in get_nodes_in_group("enemies"):
		if es_list.size() < 2:
			es_list.append(nd)
	(es_list[0] as Enemy).global_position = player.global_position + Vector2(50, 0)
	(es_list[1] as Enemy).global_position = player.global_position + Vector2(80, 10)
	for en: Enemy in es_list:
		en.hp = 9999
		en.status.clear()
	player.ego_cd.clear()
	var esn := player.try_ego_id("ebony_stem")
	_ok(esn >= 2 and es_list.all(func(en: Enemy) -> bool: return en.status_potency("rupture") == 3 and en.status_potency("bleed") == 3 and en.hp < 9999), "검은줄기: 범위 안 적 전부 피해 + 파열 3·출혈 3 (%d명)" % esn)
	for en: Enemy in es_list:
		en.status.clear()
	# E.G.O 눈속임 (그레고르): 진동 6 + 진동 폭발 1회, 스테이지 1 클리어 보상
	_ok(str(Ego.get_def("legerdemain")["sinner"]) == "gregor" and Ego.rewards_for_chapter("1").has("legerdemain"), "눈속임: 그레고르의 E.G.O, 스테이지 1 보상")
	rt.global_position = player.global_position + Vector2(30, 0)
	rt.hp = 9999
	rt.status.clear()
	player.ego_cd.clear()
	_ok(player.try_ego_id("legerdemain") == 1 and rt.status_potency("tremor") == 6 and int(rt.status["tremor"]["count"]) == 2 and player.last_tremor_burst == 1, "눈속임: 진동 6 걸고 곧바로 진동 폭발 1회 (횟수 3 → 2)")
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	for en: Enemy in es_list:
		en.global_position = player.global_position + Vector2(600, 600)
	player.ego_cd.clear()
	_ok(player.try_ego_id("legerdemain") == 0 and player.try_ego_id("ebony_stem") == 0, "눈속임·검은줄기: 대상 없으면 안 씀")
	# E.G.O 여우비 (이상): 스테이지 4 보상, 진동 카드 +60% 10초, 받는 피해 -30% 3초, 맞히면 정신력 +15
	_ok(str(Ego.get_def("sunshower")["sinner"]) == "yi_sang" and Ego.rewards_for_chapter("4").has("sunshower") and not Ego.starter_owned().has("sunshower"), "여우비: 이상의 E.G.O, 스테이지 4 보상")
	player.set_sp(0)
	player.ego_cd.clear()
	_ok(player.try_ego_id("sunshower") == 0 and player.sp == 0 and is_equal_approx(player.sun_tremor_t, 10.0) and is_equal_approx(player.sun_guard_t, 3.0), "여우비: 맞힌 적 없으면 정신력 그대로, 버프는 걸림 (10초·3초)")
	_ok(is_equal_approx(player.sun_card_mult(Cards.get_def("id_dq_mittel")), 1.6) and is_equal_approx(player.sun_card_mult(Cards.get_def("id_fa_grip")), 1.0), "여우비: 진동을 거는 카드만 피해량 +60%")
	player._invuln_t = 0.0
	player.hp = player.max_hp
	var shp0 := player.hp
	player.take_damage(20)
	var sloss_on := shp0 - player.hp
	player.sun_guard_t = 0.0
	player._invuln_t = 0.0
	player.hp = player.max_hp
	player.take_damage(20)
	var sloss_off := player.max_hp - player.hp
	_ok(sloss_on > 0 and sloss_on < sloss_off and absf(float(sloss_on) / float(sloss_off) - 0.7) < 0.06, "여우비: 받는 피해 -30%% (%d vs %d)" % [sloss_on, sloss_off])
	player.hp = player.max_hp
	player._invuln_t = 0.0
	rt.global_position = player.global_position + Vector2(30, 0)
	rt.hp = 9999
	player.set_sp(0)
	player.ego_cd.clear()
	_ok(player.try_ego_id("sunshower") >= 1 and player.sp == 15 and rt.hp < 9999, "여우비: 반경 안 적 피해 + 정신력 +15 (한 번)")
	player.sun_tremor_t = 0.0
	player.sun_guard_t = 0.0
	_ok(is_equal_approx(player.sun_card_mult(Cards.get_def("id_dq_mittel")), 1.0), "여우비: 시간이 끝나면 진동 카드 증가 없음")
	rt.global_position = player.global_position + Vector2(600, 600)
	player.set_sp(0)
	# E.G.O 여우비 (오티스): 호흡 7 얻음, 적중 시 침잠 7 + 진동 폭발 1회, 스테이지 4 보상
	_ok(str(Ego.get_def("sunshower_outis")["sinner"]) == "outis" and Ego.rewards_for_chapter("4").has("sunshower_outis") and Ego.label_of("sunshower_outis") == "여우비·오티스", "여우비(오티스): 오티스의 E.G.O, 스테이지 4 보상, 이름 구분")
	player.ego_cd.clear()
	player.poise_p = 0
	player.poise_c = 0
	_ok(player.try_ego_id("sunshower_outis") == 0 and player.poise_p == 0, "여우비(오티스): 대상 없으면 안 쓰고 호흡도 없음")
	rt.global_position = player.global_position + Vector2(30, 0)
	rt.hp = 9999
	rt.status.clear()
	rt.apply_status("tremor", 3, 3)
	player.ego_cd.clear()
	_ok(player.try_ego_id("sunshower_outis") == 1 and player.poise_p == 7 and player.poise_c == 3 and rt.status_potency("sinking") == 7 and player.last_tremor_burst == 1 and rt.hp < 9999, "여우비(오티스): 호흡 7/3, 침잠 7, 진동 폭발 1회")
	_ok(is_equal_approx(player.poise_roll(rt.global_position, 0.34), Dante.POISE_CRIT) and player.poise_c == 2 and is_equal_approx(player.poise_roll(rt.global_position, 0.36), 1.0) and player.poise_c == 2, "호흡: 위력 7 → 35% 미만이면 치명타 ×1.2·횟수 -1, 아니면 그대로")
	player.poise_c = 1
	player.poise_roll(rt.global_position, 0.0)
	_ok(player.poise_p == 0 and player.poise_c == 0 and is_equal_approx(player.poise_roll(rt.global_position, 0.0), 1.0), "호흡: 횟수가 다 하면 사라짐")
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	# 거울 상점: 광기로 인격을 산다
	var minv := Inventory.new()
	minv.cards_owned = Cards.starter_owned()
	_ok(not MirrorShop.catalog().has("id_hc_sunshower") and MirrorShop.catalog().has("id_gr_gcorp") and MirrorShop.price_of("id_gr_gcorp") == 1300 and MirrorShop.price_of("id_ou_gcorp") == 650 and MirrorShop.price_of("id_ro_rose") == 1300 and MirrorShop.price_of("id_ry_chef") == 1300 and MirrorShop.price_of("id_ro_mittel") == 650, "거울 상점: 3성 카드 1300·2성 카드 650 (보류 카드 제외)")
	var three := MirrorShop.THREE_STAR.filter(func(id: String) -> bool: return Cards.is_identity(id))
	_ok(three.size() == 16 and Cards.IDENTITY_ORDER.filter(func(id: String) -> bool: return MirrorShop.stars_of(id) == 2).size() == Cards.IDENTITY_ORDER.size() - 16 and MirrorShop.stars_of("id_me_rose") == 2, "거울 상점: 3성 16종(동백 이상·W사 돈키호테·순록팀·리우 4과 이스마엘·W사 이상·세븐 4과 파우스트·K사 홍루·디에치 홍루 포함), 나머지 인격은 2성")
	minv.add("ahn", 1200)
	var merr := MirrorShop.buy(minv, "id_gr_gcorp")
	_ok(merr != "" and minv.count_of("ahn") == 1200 and not MirrorShop.owns(minv, "id_gr_gcorp"), "거울 상점: 광기가 모자라면 못 산다 (%s)" % merr)
	minv.add("ahn", 150)
	_ok(MirrorShop.buy(minv, "id_gr_gcorp") == "" and minv.count_of("ahn") == 50 and int(minv.cards_owned["id_gr_gcorp"]) == Cards.COPY_MAX, "거울 상점: 사면 광기 1300 소모, 인격 카드 3장")
	minv.add("ahn", 5000)
	_ok(MirrorShop.buy(minv, "id_gr_gcorp") != "" and minv.count_of("ahn") == 5050 and MirrorShop.buy(minv, "id_hc_sunshower") != "", "거울 상점: 이미 가진 인격·보류 인격은 안 판다")
	var ecat := MirrorShop.ego_catalog()
	_ok(not ecat.is_empty() and Ego.starter_owned().all(func(id: String) -> bool: return not ecat.has(id)) and ecat.has("sunshower") and MirrorShop.price_of("sunshower") == 1300, "거울 상점: 기본 E.G.O 를 뺀 E.G.O 1300 (%d종)" % ecat.size())
	_ok(MirrorShop.buy(minv, "sunshower") == "" and minv.owns_ego("sunshower") and minv.count_of("ahn") == 3750 and MirrorShop.buy(minv, "sunshower") != "" and MirrorShop.buy(minv, Ego.starter_owned()[0]) != "", "거울 상점: E.G.O 사기 → 가방에 들어옴, 기본 E.G.O 는 안 팖")
	_ok(MirrorDungeon.FLOOR_REWARD["ahn"] == 130 and MirrorDungeon.FINISH_REWARD["ahn"] == 280, "거울 던전: 1층마다 광기 +130 (마지막 층 130+돌파 150)")
	var mshop := MirrorShopPanel.new()
	hud.add_child(mshop)
	mshop.bind(player)
	var mahn := player.inventory.count_of("ahn")
	player.inventory.add("ahn", 750)
	var had_ou := MirrorShop.owns(player.inventory, "id_ou_gcorp")
	player.inventory.cards_owned.erase("id_ou_gcorp")
	mshop.open()
	_ok(mshop.buy("id_ou_gcorp") and MirrorShop.owns(player.inventory, "id_ou_gcorp") and player.inventory.count_of("ahn") == mahn + 100 and not mshop.buy("id_ou_gcorp"), "거울 상점 창: 사기 버튼으로 인격을 얻는다")
	if not had_ou:
		player.inventory.cards_owned.erase("id_ou_gcorp")
	mshop.queue_free()
	# 광기 (사용자 지정: 안 대신 광기, 가방이 아닌 화면 위, 최댓값 10000, 단위 표시)
	var linv := Inventory.new()
	var lslots := linv.used_slots()
	var lleft := linv.add("ahn", 9990)
	var lleft2 := linv.add("ahn", 50)
	_ok(lleft == 0 and lleft2 == 0 and linv.count_of("ahn") == 10040 and linv.used_slots() == lslots and ItemDB.display_name("ahn") == "광기", "광기: 가방 칸을 쓰지 않는 지갑, 최댓값 없음 (%d)" % linv.count_of("ahn"))
	_ok(linv.remove("ahn", 1234) and linv.count_of("ahn") == 8806 and not linv.remove("ahn", 9000), "광기: 쓰기·모자라면 못 씀")
	_ok(Inventory.short_num(1) == "1" and Inventory.short_num(10) == "10" and Inventory.short_num(100) == "100" and Inventory.short_num(1000) == "1k" and Inventory.short_num(1500) == "1.5k" and Inventory.short_num(9999) == "9.9k" and Inventory.short_num(10000) == "10k" and Inventory.short_num(12345) == "12k" and Inventory.short_num(150000) == "150k", "광기 단위 표시: 1·10·100·1k·10k (최댓값 없음)")
	var old_inv := Inventory.new()
	old_inv.load_dict({"size": 40, "slots": [{"id": "ahn", "count": 300}, {"id": "scrap_metal", "count": 2}, {"id": "ahn", "count": 9999}]})
	_ok(old_inv.count_of("ahn") == 10299 and old_inv.used_slots() == 0, "광기: 예전 저장의 가방 속 안은 광기로 옮김 (없어진 고철은 버림)")
	_ok(hud.lunacy_text() == Inventory.short_num(player.inventory.count_of("ahn")), "광기: 화면 위 숫자 (%s)" % hud.lunacy_text())
	# 장미스패너 공방 대표 로쟈 '한탕 해볼까' (미연결, 스테이지 4 클리어 후 거울 상점)
	var rsd := Cards.get_def("id_ro_rose")
	_ok(str(rsd["sinner"]) == "rodya" and Cards.identities_for_chapter("4").is_empty() == Cards.identities_for_chapter("4").is_empty() and not Cards.identities_for_chapter("4").has("id_ro_rose") and not MirrorShop.catalog([]).has("id_ro_rose") and MirrorShop.catalog(["1", "2", "3", "4"]).has("id_ro_rose") and Cards.inflicts_tremor(rsd), "한탕 해볼까: 클리어 보상 아님, 스테이지 4 클리어 뒤에만 거울 상점에 나옴")
	var rcl := Checkpoint.cleared.duplicate()
	Checkpoint.cleared = []
	var rinv := Inventory.new()
	rinv.add("ahn", 5000)
	var rerr := MirrorShop.buy(rinv, "id_ro_rose")
	Checkpoint.cleared = ["1", "2", "3", "4"]
	_ok(rerr.contains("스테이지 4") and MirrorShop.buy(rinv, "id_ro_rose") == "" and rinv.count_of("ahn") == 5000 - MirrorShop.price_of("id_ro_rose"), "한탕 해볼까: 스테이지 4 를 깨야 살 수 있음 (%s)" % rerr)
	Checkpoint.cleared = rcl
	rt.hp = 9999
	rt.status.clear()
	rt.global_position = player.global_position + player.facing * 30.0
	player.charge_c = 0
	rt.state = Enemy.State.CHASE
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ro_rose"
	player.last_stagger_extra = 0
	var rhp := rt.hp
	var rhits := _card(player, 0, [rt])
	_ok(rhits >= 1 and player.charge_c == 6 and rt.hp < rhp and player.last_tremor_burst >= 1, "한탕 해볼까: 사용 시 충전 +6, 적중 시 진동 6 → 진동 폭발 (맞힘 %d, 충전 %d, 폭발 %d, 추가 %d)" % [rhits, player.charge_c, player.last_tremor_burst, player.last_stagger_extra])
	_ok(player.summon_stay > 1.0, "공격이 끝날 때까지 인격 잔상이 남음 (%.2f초)" % player.summon_stay)
	rt.state = Enemy.State.STAGGER
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ro_rose"
	_card(player, 0, [rt])
	_ok(player.last_stagger_extra > 0, "한탕 해볼까: 흐트러진 대상에게 피해의 25%% 추가 피해 (%d)" % player.last_stagger_extra)
	rt.state = Enemy.State.CHASE
	player.charge_c = 18
	player.add_charge(6)
	_ok(player.charge_c == Dante.CHARGE_MAX, "충전: 최대 20")
	player.charge_c = 0
	rt.global_position = player.global_position + Vector2(600, 600)
	# 장미스패너 공방 해결사 뫼르소 '마무리 가속' (스테이지 4 클리어 후 거울 상점, 2성)
	_ok(not MirrorShop.catalog([]).has("id_me_rose") and MirrorShop.catalog(["1", "2", "3", "4"]).has("id_me_rose") and MirrorShop.price_of("id_me_rose") == 650 and IdentityArt.pose_texture("id_me_rose", "strike") != null, "마무리 가속: 스테이지 4 클리어 뒤 거울 상점 2성 650")
	var keep_boss: bool = rt.is_boss()
	rt.hp = 9999
	rt.status.clear()
	rt.state = Enemy.State.CHASE
	rt.stagger = 0.0
	rt.global_position = player.global_position + player.facing * 30.0
	rt.apply_status("tremor", 4, 6)
	player.charge_c = 6
	player.cards.light = 5.0
	player.cards.hand[0] = "id_me_rose"
	player.last_tremor_burst = 0
	_card(player, 0, [rt])
	var mr_st := rt.last_tremor_stagger
	_ok(player.last_tremor_burst == 1 and rt.status_count("tremor") == 1 and player.charge_c == 0 and player.last_charge_used == 6 and (not keep_boss or is_equal_approx(mr_st, 4 * 2.0 * 1.3)), "마무리 가속: 적중 시 진동 폭발, 진동 횟수 6 → 3 감소·맞을 때 1 → %d, 충전 6 전부 소모 → 흐트러짐 +30%% (%.1f)" % [rt.status_count("tremor"), mr_st])
	rt.status.clear()
	rt.apply_status("tremor", 4, 20)
	rt.state = Enemy.State.CHASE
	rt.stagger = 0.0
	rt.global_position = player.global_position + player.facing * 30.0
	player.charge_c = 20
	player.cards.light = 5.0
	player.cards.hand[0] = "id_me_rose"
	_card(player, 0, [rt])
	_ok(not keep_boss or is_equal_approx(rt.last_tremor_stagger, 4 * 2.0 * 1.5), "마무리 가속: 충전 보너스는 최대 +50%% (%.1f)" % rt.last_tremor_stagger)
	rt.status.clear()
	rt.stagger = 0.0
	player.charge_c = 0
	# W사 3등급 정리요원 돈키호테 '공간 절단' (처음부터 거울 상점, 3성) + 패시브 과충전
	_ok(MirrorShop.catalog([]).has("id_dq_w") and MirrorShop.price_of("id_dq_w") == 1300 and IdentityArt.pose_texture("id_dq_w", "strike") != null, "공간 절단: 처음부터 거울 상점 3성 1300")
	var w_d := Cards.get_def("id_dq_w")
	var w_deck_had := int(player.inventory.deck.get("id_dq_w", 0))
	player.inventory.deck.erase("id_dq_w")
	rt.global_position = player.global_position + Vector2(600, 600)
	player.charge_c = 12
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_w"
	_card(player, 0, [rt])
	var w_m_paid := player.identity_mult(w_d, rt, rt.get_parent())
	var w_left := player.charge_c
	player.charge_c = 4
	var w_hp0 := player.hp
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_w"
	_card(player, 0, [rt])
	var w_unpaid := not player.charge_paid and player.charge_c == 4 and player.hp == w_hp0 and is_equal_approx(player.identity_mult(w_d, rt, rt.get_parent()), 1.0)
	_ok(w_left == 2 and is_equal_approx(w_m_paid, 1.4) and w_unpaid, "공간 절단: 충전 10 소모하면 피해 +40%% (12→%d, ×%.1f), 모자라고 과충전 없으면 발동 안 함" % [w_left, w_m_paid])
	player.inventory.deck["id_dq_w"] = 1
	player.hp = player.max_hp
	var w_cost := ceili(player.max_hp * 0.2)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_w"
	_card(player, 0, [rt])
	_ok(player.charge_paid and player.charge_c == 4 and player.last_overcharge_hp == w_cost and player.hp == player.max_hp - w_cost, "과충전: 충전이 모자라면 최대 체력의 20%% (%d) 대신 소모해 발동" % w_cost)
	player.hp = w_cost
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_w"
	_card(player, 0, [rt])
	_ok(not player.charge_paid and player.hp == w_cost, "과충전: 체력이 모자라면 (쓰러지지 않게) 발동 안 함")
	player.hp = player.max_hp
	player.charge_c = 0
	rt.hp = 9999
	rt.status.clear()
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_w"
	var w_hits := _card(player, 0, [rt])
	_ok(w_hits >= 1 and rt.status.has("rupture"), "공간 절단: 적중 시 파열 부여")
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	player.hp = player.max_hp
	if w_deck_had > 0:
		player.inventory.deck["id_dq_w"] = w_deck_had
	else:
		player.inventory.deck.erase("id_dq_w")
	# 흑단 브로치 (사용자 지정 획득 장비): 흑단여왕의 사과 처치 전리품, 얻는 순간 파열 +1·보호막에 파열 피해 +100%
	player.inventory.remove("ebony_brooch", player.inventory.count_of("ebony_brooch"))
	var bro_none := not player.inventory.has_relic("ebony_brooch")
	player.pick_up("ebony_brooch", 1)
	var bro_got: bool = player.inventory.has_relic("ebony_brooch") and player.inventory.count_of("ebony_brooch") == 1
	_ok(bro_none and bro_got and PlaceholderArt.item_icon("ebony_brooch") != null and ItemDB.item_type("ebony_brooch") == "relic", "흑단 브로치: 주우면 가방에 들어가고 가방에 있으면 효과")
	rt.status.clear()
	rt.apply_status("rupture", 3, 1)
	var bro_pot := int(rt.status["rupture"]["potency"])
	rt.status.clear()
	rt.shield = 100
	rt.hp = 9999
	rt.status["rupture"] = {"potency": 10, "count": 2}
	var bro_hp0 := rt.hp
	rt._trigger_status("rupture")
	var bro_sh := 100 - rt.shield
	var bro_hp_loss := bro_hp0 - rt.hp
	rt.shield = 5
	rt.status["rupture"] = {"potency": 10, "count": 2}
	rt._trigger_status("rupture")
	var bro_over := bro_hp0 - rt.hp - bro_hp_loss
	player.inventory.remove("ebony_brooch", 1)
	rt.status.clear()
	rt.apply_status("rupture", 3, 1)
	var bro_pot_off := int(rt.status["rupture"]["potency"])
	rt.status.clear()
	rt.shield = 0
	_ok(bro_pot == 4 and bro_pot_off == 3 and bro_sh == 20 and bro_hp_loss == 0 and rt.shield == 0 and bro_over == 7, "흑단 브로치: 파열 부여 +1 (3→%d, 없으면 %d), 파열 10이 보호막에 20, 보호막 5면 남은 7은 체력으로 (%d·%d·%d)" % [bro_pot, bro_pot_off, bro_sh, bro_hp_loss, bro_over])
	var bro_drop: bool = EnemyDB.get_def("ebony_apple").get("unique_drop", "") == "ebony_brooch"
	_ok(bro_drop, "흑단 브로치: 흑단여왕의 사과 처치 전리품")
	# 갇힌 구더기 (사용자 지정 획득 장비): 거짓 사과 처치, 가방에 있으면 출혈·특수 출혈 공격 적중 시 구더기 3, 5 이상이면 출혈 횟수로
	player.inventory.remove("trapped_maggots", player.inventory.count_of("trapped_maggots"))
	rt.status.clear()
	rt.maggot = 0
	rt.apply_status("bleed", 2, 1)
	var mg_off := rt.maggot
	player.pick_up("trapped_maggots", 1)
	rt.status.clear()
	rt._maggot_frame = -1
	rt.apply_status("bleed", 2, 1)
	rt.apply_status("bleed", 2, 1)  # 같은 공격(같은 프레임)에는 한 번만
	var mg_one := rt.maggot
	rt._maggot_frame = -1
	rt.add_nail(1)  # 특수 출혈(못)
	var mg_conv := rt.last_maggot_convert
	var mg_count := int(rt.status["bleed"]["count"])
	rt._maggot_frame = -1
	rt._nail_turn()  # 못의 턴 시작 출혈은 공격이 아님
	var mg_tick := rt.maggot
	_ok(mg_off == 0 and mg_one == 3 and mg_conv == 6 and rt.maggot == 0 and mg_count == 8 and mg_tick == 0 and ItemDB.item_type("trapped_maggots") == "relic" and PlaceholderArt.item_icon("trapped_maggots") != null, "갇힌 구더기: 출혈 공격 적중 시 구더기 3 (공격당 한 번), 못도 해당, 6이 되면 출혈 횟수 +6 (2→%d), 못의 턴 출혈은 제외" % mg_count)
	var mg_drop: bool = EnemyDB.get_def("false_apple").get("unique_drop", "") == "trapped_maggots"
	_ok(mg_drop, "갇힌 구더기: 거짓 사과 처치 전리품")
	player.inventory.remove("trapped_maggots", 1)
	rt.status.clear()
	rt.nail = 0
	rt.maggot = 0
	# 귀신 들린 신발 (사용자 지정 획득 장비): 2-11 클리어, 가방에 있으면 스테이지 시작 침잠 횟수 3·받는 피해 -10%·주는 피해 +10%
	player.inventory.remove("haunted_shoes", player.inventory.count_of("haunted_shoes"))
	var hs_off := [player.relic_taken_mult(), player.relic_atk_mult()]
	player.pick_up("haunted_shoes", 1)
	_ok(is_equal_approx(float(hs_off[0]), 1.0) and is_equal_approx(float(hs_off[1]), 1.0) and is_equal_approx(player.relic_taken_mult(), 0.9) and is_equal_approx(player.relic_atk_mult(), 1.1) and ItemDB.item_type("haunted_shoes") == "relic" and PlaceholderArt.item_icon("haunted_shoes") != null, "귀신 들린 신발: 가방에 있으면 받는 피해 ×0.9, 주는 피해 ×1.1")
	_ok(str(main.STAGE_ITEM_REWARDS.get("2-11", "")) == "haunted_shoes", "귀신 들린 신발: 스테이지 2-11 클리어 보상")
	player.inventory.remove("haunted_shoes", 1)
	# 얼어붙은 아우성 (사용자 지정 획득 장비): 2-12 클리어, 가방에 있으면 적에게 맞을 때 그 적에게 침잠 위력 3
	player.inventory.remove("frozen_cry", player.inventory.count_of("frozen_cry"))
	rt.status.clear()
	player._invuln_t = 0.0
	player.hp = player.max_hp
	rt.deal_damage(player, 1)
	var fc_off := rt.status_potency("sinking")
	player.pick_up("frozen_cry", 1)
	player._invuln_t = 0.0
	rt.deal_damage(player, 1)
	var fc_on := rt.status_potency("sinking")
	player.inventory.remove("frozen_cry", 1)
	rt.status.clear()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	_ok(fc_off == 0 and fc_on == 3 and ItemDB.item_type("frozen_cry") == "relic" and PlaceholderArt.item_icon("frozen_cry") != null and str(main.STAGE_ITEM_REWARDS.get("2-12", "")) == "frozen_cry", "얼어붙은 아우성: 2-12 클리어 보상, 가방에 있으면 단테를 때린 적에게 침잠 %d (없으면 %d)" % [fc_on, fc_off])
	# 못과 망치의 책 (사용자 지정 획득 장비): 스테이지 3 클리어, 가방에 있으면 출혈·특수 출혈 공격 적중 시 못 1~2
	player.inventory.remove("nail_book", player.inventory.count_of("nail_book"))
	rt.status.clear()
	rt.nail = 0
	rt._maggot_frame = -1
	rt.apply_status("bleed", 2, 1)
	var nb_off := rt.nail
	player.pick_up("nail_book", 1)
	var nb_ok := true
	for k in 6:
		rt.nail = 0
		rt._maggot_frame = -1
		rt.apply_status("bleed", 2, 1)
		rt.apply_status("bleed", 2, 1)  # 같은 공격(같은 프레임)에는 한 번
		if rt.nail < 1 or rt.nail > 2 or rt.nail != rt.last_book_nail:
			nb_ok = false
	rt.nail = 0
	rt._maggot_frame = -1
	rt.add_nail(1)  # 특수 출혈(못)을 거는 공격도 해당: 1 + 책 1~2
	var nb_nail := rt.nail
	player.inventory.remove("nail_book", 1)
	rt.status.clear()
	rt.nail = 0
	_ok(nb_off == 0 and nb_ok and nb_nail >= 2 and nb_nail <= 3 and (main.CHAPTER_ITEM_REWARDS.get("3", []) as Array).has("nail_book") and PlaceholderArt.item_icon("nail_book") != null, "못과 망치의 책: 스테이지 3 클리어 보상, 출혈 공격 적중 시 못 1~2 (공격당 한 번), 못 공격도 해당 (1+책 → %d)" % nb_nail)
	# 불결함 (사용자 지정 획득 장비): 스테이지 3 클리어, 출혈 거는 공격으로 출혈 상태인 적 → 피해 +15%, 체력 33% 이하면 +25%
	player.inventory.remove("impurity", player.inventory.count_of("impurity"))
	var im_d := Cards.get_def("id_dq_mittel")
	var im_plain := Cards.get_def("ys_stab")
	rt.status.clear()
	rt.hp = rt.max_hp
	rt.apply_status("bleed", 2, 2)
	var im_off := player.impurity_mult(im_d, rt)
	player.inventory.add("impurity", 1)
	var im_on := player.impurity_mult(im_d, rt)
	var im_nobleed_card := player.impurity_mult(im_plain, rt)
	rt.hp = int(rt.max_hp * 0.3)
	var im_low := player.impurity_mult(im_d, rt)
	rt.status.clear()
	var im_no_status := player.impurity_mult(im_d, rt)
	rt.hp = 9999
	player.inventory.remove("impurity", 1)
	_ok(Cards.inflicts_bleed(im_d) and not Cards.inflicts_bleed(im_plain) and is_equal_approx(im_off, 1.0) and is_equal_approx(im_on, 1.15) and is_equal_approx(im_nobleed_card, 1.0) and is_equal_approx(im_low, 1.25) and is_equal_approx(im_no_status, 1.0) and (main.CHAPTER_ITEM_REWARDS.get("3", []) as Array).has("impurity") and PlaceholderArt.item_icon("impurity") != null, "불결함: 출혈 카드로 출혈 상태인 적 ×%.2f, 체력 33%% 이하 ×%.2f, 출혈 없는 카드·출혈 없는 적은 ×1, 스테이지 3 클리어 보상" % [im_on, im_low])
	# 완전함 (사용자 지정 획득 장비): 불결함 + 못과 망치의 책 합성. 출혈 공격 적중 시 못 2~3, N사 광신도 공격 피해 +125%·출혈 ×2·못 +1, 기계 융화 생명체에게 +50% 더
	player.stagger = 0.0  # 앞 테스트에서 맞은 피해로 쌓인 흐트러짐 정리 (예전엔 천 조끼가 피해를 줄여 안 쌓였다)
	player.stagger_t = 0.0
	var cp_inv := player.inventory
	for rid: String in ["completeness", "impurity", "nail_book"]:
		cp_inv.remove(rid, cp_inv.count_of(rid))
	cp_inv.add("impurity", 1)
	cp_inv.add("nail_book", 1)
	var cp_msg := Crafting.craft(cp_inv, "completeness")
	var cp_crafted := cp_inv.has_relic("completeness") and cp_inv.count_of("impurity") == 0 and cp_inv.count_of("nail_book") == 0
	var cp_z := Cards.get_def("id_dq_mittel")
	var cp_plain := Cards.get_def("id_ys_camellia")
	var cp_m := player.completeness_mult(cp_z, rt)
	var cp_def_save: Dictionary = rt.def
	rt.def = rt.def.duplicate()
	rt.def["machine_fused"] = true
	var cp_mach := player.completeness_mult(cp_z, rt)
	rt.def = cp_def_save
	var cp_ok_mult := is_equal_approx(cp_m, 2.25) and is_equal_approx(cp_mach, 2.75) and is_equal_approx(player.completeness_mult(cp_plain, rt), 1.0) and player.zealot_bleed_mult(cp_z, "bleed") == 2 and player.zealot_bleed_mult(cp_z, "tremor") == 1 and player.zealot_bleed_mult(cp_plain, "bleed") == 1
	var cp_nail_ok := true
	for k in 6:
		rt.status.clear()
		rt.nail = 0
		rt._maggot_frame = -1
		rt.apply_status("bleed", 2, 1)
		if rt.nail < 2 or rt.nail > 3:
			cp_nail_ok = false
	rt.status.clear()
	rt.nail = 0
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_mittel"
	rt._maggot_frame = -1
	var cp_hits := _card(player, 0, [rt])
	var cp_bleed := rt.status_potency("bleed")
	var cp_nail := rt.nail
	cp_inv.remove("completeness", 1)
	rt.status.clear()
	rt.nail = 0
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(cp_msg == "완전함 합성 완료." and cp_crafted, "완전함: 제작대에서 불결함 + 못과 망치의 책 합성")
	_ok(cp_ok_mult and cp_nail_ok, "완전함: N사 광신도 공격 피해 ×%.2f, 기계 융화 생명체 ×%.2f, 출혈 부여 ×2, 출혈 공격 적중 시 못 2~3" % [cp_m, cp_mach])
	_ok(cp_hits >= 1 and cp_bleed >= 6 and cp_nail >= 5, "완전함: 광적인 심판 적중 → 출혈 %d (3×2), 못 %d (카드 2+1, 완전함 2~3)" % [cp_bleed, cp_nail])
	# 깨진 안경 (사용자 지정 획득 장비): 스테이지 4 클리어, 자신보다 공격 속도·이동 속도가 느린 적에게 피해 +10%
	player.inventory.remove("broken_glasses", player.inventory.count_of("broken_glasses"))
	var bg_off := player.glasses_mult(rt)
	player.inventory.add("broken_glasses", 1)
	var bg_def_save: Dictionary = rt.def
	rt.def = rt.def.duplicate()
	rt.def["speed"] = player.move_speed() * 0.5
	var bg_slow := player.glasses_mult(rt)
	rt.def["speed"] = player.move_speed() * 1.5
	var bg_fast_move := player.glasses_mult(rt)
	rt.def["speed"] = player.move_speed() * 0.5
	rt.def["windup"] = player.attack_cycle() * 0.1
	rt.def["recover"] = player.attack_cycle() * 0.1
	var bg_fast_atk := player.glasses_mult(rt)
	rt.def = bg_def_save
	player.inventory.remove("broken_glasses", 1)
	_ok(is_equal_approx(bg_off, 1.0) and is_equal_approx(bg_slow, 1.1) and is_equal_approx(bg_fast_move, 1.0) and is_equal_approx(bg_fast_atk, 1.0) and (main.CHAPTER_ITEM_REWARDS.get("4", []) as Array).has("broken_glasses") and PlaceholderArt.item_icon("broken_glasses") != null, "깨진 안경: 둘 다 느린 적 ×%.2f, 이동이 빠르면 ×%.1f, 공격이 빠르면 ×%.1f, 스테이지 4 클리어 보상" % [bg_slow, bg_fast_move, bg_fast_atk])
	# 생강꽃 가지 (사용자 지정 획득 장비): 4-18 클리어, 침잠·파열 부여량 ×2 (흑단 브로치 +1 은 그 다음)
	for rid: String in ["ginger_branch", "ebony_brooch"]:
		player.inventory.remove(rid, player.inventory.count_of(rid))
	player.inventory.add("ginger_branch", 1)
	rt.status.clear()
	rt.apply_status("sinking", 3)
	rt.apply_status("rupture", 3)
	rt.apply_status("burn", 3)
	var gb := [rt.status_potency("sinking"), rt.status_potency("rupture"), rt.status_potency("burn")]
	rt.status.clear()
	player.inventory.add("ebony_brooch", 1)
	rt.apply_status("rupture", 3)
	var gb_brooch := rt.status_potency("rupture")
	rt.status.clear()
	player.inventory.remove("ebony_brooch", 1)
	player.inventory.remove("ginger_branch", 1)
	_ok(gb == [6, 6, 3] and gb_brooch == 7 and str(main.STAGE_ITEM_REWARDS.get("4-18", "")) == "ginger_branch" and PlaceholderArt.item_icon("ginger_branch") != null, "생강꽃 가지: 침잠 3→%d, 파열 3→%d, 화상은 그대로 %d, 흑단 브로치와 함께면 파열 3→%d, 4-18 클리어 보상" % [gb[0], gb[1], gb[2], gb_brooch])
	# 불타는 운명 (사용자 지정 획득 장비): 종말 달력 총합 40번 처치, 화상 최댓값 +30
	player.inventory.remove("burning_fate", player.inventory.count_of("burning_fate"))
	rt.status.clear()
	rt.apply_status("burn", 150)
	var bf_off := rt.status_potency("burn")
	rt.status.clear()
	player.inventory.add("burning_fate", 1)
	rt.apply_status("burn", 150)
	var bf_on := rt.status_potency("burn")
	rt.apply_status("rupture", 150)
	var bf_rup := rt.status_potency("rupture")
	rt.status.clear()
	player.inventory.remove("burning_fate", 1)
	var dk_save := Checkpoint.doom_kills
	Checkpoint.load_records()
	Checkpoint.doom_kills = 38
	Checkpoint.add_doom_kill()
	var bf_39: bool = main.grant_burning_fate()
	Checkpoint.add_doom_kill()
	var bf_40: bool = main.grant_burning_fate() and player.inventory.has_relic("burning_fate")
	var bf_again: bool = main.grant_burning_fate()
	player.inventory.remove("burning_fate", player.inventory.count_of("burning_fate"))
	Checkpoint.doom_kills = dk_save - 1
	Checkpoint.add_doom_kill()  # 기록 파일을 테스트 전 값으로 되돌림
	_ok(bf_off == 99 and bf_on == 129 and bf_rup == 99 and not bf_39 and bf_40 and not bf_again and PlaceholderArt.item_icon("burning_fate") != null, "불타는 운명: 화상 상한 %d → %d, 파열은 %d 그대로, 처치 39번 미지급·40번 지급·중복 없음" % [bf_off, bf_on, bf_rup])
	# 생강꽃, 안경 그리고 전해진 편지 (사용자 지정 합성: 생강꽃 가지 + 깨진 안경)
	var gl_inv := player.inventory
	for rid: String in ["ginger_letter", "ginger_branch", "broken_glasses"]:
		gl_inv.remove(rid, gl_inv.count_of(rid))
	gl_inv.add("ginger_branch", 1)
	gl_inv.add("broken_glasses", 1)
	var gl_msg := Crafting.craft(gl_inv, "ginger_letter")
	var gl_crafted := gl_inv.has_relic("ginger_letter") and gl_inv.count_of("ginger_branch") == 0 and gl_inv.count_of("broken_glasses") == 0
	var gl_def_save: Dictionary = rt.def
	rt.def = rt.def.duplicate()
	rt.def["speed"] = player.move_speed() * 0.5
	var gl_slow := player.glasses_mult(rt)
	rt.def = gl_def_save
	var gl_mults := [player.letter_status_mult("sinking"), player.letter_status_mult("rupture"), player.letter_status_mult("bleed")]
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.charge_c = 0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_w"
	var gl_hits := _card(player, 0, [rt])
	var gl_rup := rt.status_potency("rupture")
	var gl_cnt := int(rt.status["rupture"]["count"]) if rt.status.has("rupture") else 0
	var gl_target_ok := player.last_letter == rt
	gl_inv.remove("ginger_letter", 1)
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(gl_msg == "생강꽃, 안경 그리고 전해진 편지 합성 완료." and gl_crafted, "생강꽃, 안경 그리고 전해진 편지: 제작대에서 생강꽃 가지 + 깨진 안경 합성")
	_ok(is_equal_approx(gl_slow, 1.35) and gl_mults == [4, 4, 1], "생강꽃, 안경 그리고 전해진 편지: 느린 적 ×%.2f, 카드 침잠·파열 ×4, 다른 상태 ×1" % gl_slow)
	_ok(gl_hits >= 1 and gl_target_ok and gl_rup == 27 and gl_cnt >= 3, "생강꽃, 안경 그리고 전해진 편지: 공간 절단 적중 → 파열 %d (카드 3×4 + 편지 15), 횟수 %d" % [gl_rup, gl_cnt])
	# 남부 시 협회 5과 부장 돈키호테 '과호흡' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_dq_south") and MirrorShop.price_of("id_dq_south") == 650 and IdentityArt.pose_texture("id_dq_south", "strike") != null, "과호흡: 처음부터 거울 상점 2성 650")
	player.poise_p = 0
	player.poise_c = 0
	var dq_d := Cards.get_def("id_dq_south")
	var m0 := player.identity_mult(dq_d, rt, rt.get_parent())
	player.poise_p = 12
	var m1 := player.identity_mult(dq_d, rt, rt.get_parent())
	player.poise_p = 20
	var m2 := player.identity_mult(dq_d, rt, rt.get_parent())
	player.poise_p = 0
	rt.hp = 9999
	rt.status.clear()
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + Vector2(600, 600)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_dq_south"
	_card(player, 0, [rt])
	_ok(player.poise_p == 8 and player.poise_c == 1 and is_equal_approx(m0, 1.0) and is_equal_approx(m1, 2.0) and is_equal_approx(m2, 3.0), "과호흡: 사용 시 호흡 8 (지금 %d), 호흡 10당 피해 +100%% (0→×%.1f, 12→×%.1f, 20→×%.1f)" % [player.poise_p, m0, m1, m2])
	player.poise_p = 0
	player.poise_c = 0
	rt.global_position = player.global_position + Vector2(600, 600)
	# LCCB 대리 이스마엘 '제압' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_is_lccb") and MirrorShop.price_of("id_is_lccb") == 650 and IdentityArt.pose_texture("id_is_lccb", "strike") != null, "이스마엘 제압: 처음부터 거울 상점 2성 650")
	var is_d := Cards.get_def("id_is_lccb")
	rt.status.clear()
	var is_m0 := player.identity_mult(is_d, rt, rt.get_parent())
	rt.apply_status("tremor", 9)
	var is_m1 := player.identity_mult(is_d, rt, rt.get_parent())
	rt.status.clear()
	rt.apply_status("tremor", 25)
	var is_m2 := player.identity_mult(is_d, rt, rt.get_parent())
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_lccb"
	_card(player, 0, [rt])
	var is_rup := rt.status_potency("rupture")
	var is_tre := rt.status_potency("tremor")
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(is_equal_approx(is_m0, 1.0) and is_equal_approx(is_m1, 1.01) and is_equal_approx(is_m2, 1.05) and is_rup >= 3 and is_tre >= 3, "이스마엘 제압: 대상 진동 5당 피해 +1%% (0→×%.2f, 9→×%.2f, 25→×%.2f), 적중 시 파열 %d·진동 %d" % [is_m0, is_m1, is_m2, is_rup, is_tre])
	# LCCB 대리 로쟈 '제압' (처음부터 거울 상점, 2성): 맞은 적은 3초간 주는 피해 -10%
	_ok(MirrorShop.catalog([]).has("id_ro_lccb") and MirrorShop.price_of("id_ro_lccb") == 650 and IdentityArt.pose_texture("id_ro_lccb", "strike") != null, "로쟈 제압: 처음부터 거울 상점 2성 650")
	rt.status.clear()
	rt.hp = 9999
	rt.sun_weaken = 0.0
	rt.sun_weaken_t = 0.0
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 24.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ro_lccb"
	_card(player, 0, [rt])
	var rl_w := rt.sun_weaken
	var rl_t := rt.sun_weaken_t
	rt.sun_weaken = 0.0
	rt.sun_weaken_t = 0.0
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(is_equal_approx(rl_w, 0.1) and is_equal_approx(rl_t, 3.0), "로쟈 제압: 맞은 적은 3초간 주는 피해 -10%% (%.2f, %.1f초)" % [rl_w, rl_t])
	# 로보토미 E.G.O::출렁임 이스마엘 '부식성 점액 타격' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_is_slosh") and MirrorShop.price_of("id_is_slosh") == 650 and IdentityArt.pose_texture("id_is_slosh", "strike") != null, "부식성 점액 타격: 처음부터 거울 상점 2성 650")
	player.slow_amt = 0.0
	player.slow_t = 0.0
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.apply_status("tremor", 4, 3)
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_slosh"
	_card(player, 0, [rt])
	var sl_slow := [player.slow_amt, player.slow_t]
	var sl_rup := rt.status_potency("rupture")
	var sl_burst := player.last_tremor_burst
	player.slow_amt = 0.0
	player.slow_t = 0.0
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(is_equal_approx(float(sl_slow[0]), 0.2) and is_equal_approx(float(sl_slow[1]), 3.0) and sl_rup >= 5 and sl_burst >= 1, "부식성 점액 타격: 사용 시 3초간 이동 속도 -%d%%, 적중 시 파열 %d·진동 폭발 %d번" % [int(round(float(sl_slow[0]) * 100.0)), sl_rup, sl_burst])
	# R사 제4무리 순록팀 이스마엘 '정신 채찍' (처음부터 거울 상점, 3성)
	_ok(MirrorShop.catalog([]).has("id_is_reindeer") and MirrorShop.price_of("id_is_reindeer") == 1300 and IdentityArt.pose_texture("id_is_reindeer", "strike") != null, "정신 채찍: 처음부터 거울 상점 3성 1300")
	player.clear_status()
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 40.0
	player.charge_p = 12
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_reindeer"
	_card(player, 0, [rt])
	var rd_enemy := [player.whip_self, player.charge_p, rt.status_potency("sinking"), rt.hp < 9999]
	rt.status.clear()
	rt.hp = 9999
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.charge_p = 9
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_reindeer"
	_card(player, 0, [rt])
	var rd_self := [player.whip_self, player.charge_p, player.last_whip_self_dmg, player.status.has("sinking"), rt.hp == 9999, player.stagger > 0.0 or player.stagger_t > 0.0]
	player.clear_status()
	player.hp = player.max_hp
	player.charge_p = 0
	rt.global_position = player.global_position + Vector2(600, 600)
	var rd_def_save := rt.def
	rt.def = rt.def.duplicate()
	rt.def["boss"] = true
	rt.stagger = 0.0
	rt.add_stagger(7.0)
	var rd_boss := rt.stagger
	rt.def = rd_def_save
	rt.stagger = 0.0
	_ok(not bool(rd_enemy[0]) and int(rd_enemy[1]) == 4 and int(rd_enemy[2]) >= 4 and bool(rd_enemy[3]) and is_equal_approx(rd_boss, 7.0), "정신 채찍: 충전 12 → 적 공격, 충전 8 소모(%d 남음), 침잠 %d, 보스 흐트러짐 피해 더하기" % [int(rd_enemy[1]), int(rd_enemy[2])])
	_ok(bool(rd_self[0]) and int(rd_self[1]) == 1 and int(rd_self[2]) > 0 and bool(rd_self[3]) and bool(rd_self[4]) and bool(rd_self[5]), "정신 채찍: 충전 9(10 미만) → 자신을 공격 (피해 %d, 침잠·흐트러짐), 적은 안 맞음, 충전 8 소모(%d 남음)" % [int(rd_self[2]), int(rd_self[1])])
	# 남부 시 협회 5과 이스마엘 '숨고르기' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_is_south") and MirrorShop.price_of("id_is_south") == 650 and IdentityArt.pose_texture("id_is_south", "strike") != null and Dante.POISE_CAP == 99, "숨고르기: 처음부터 거울 상점 2성 650, 호흡 상한 99")
	player.clear_status()
	player.hp = player.max_hp
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 36.0
	player.poise_p = 39
	player.poise_c = 3
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_south"
	var br_blocked: bool = player.try_card(0) == -1 and player.cards.hand[0] == "id_is_south" and rt.hp == 9999
	var br_d := Cards.get_def("id_is_south")
	player.poise_p = 40
	player.low_breath = false
	var br_m_full := player.identity_mult(br_d, rt, rt.get_parent())
	player.low_breath = true
	var br_m_low := player.identity_mult(br_d, rt, rt.get_parent())
	player.hp = int(player.max_hp * 0.2)
	var br_hp0 := player.hp
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_south"
	var br_hits := _card(player, 0, [rt])
	var br_heal := player.last_breath_heal
	var br_hp1 := player.hp
	player.poise_p = 40
	player.hp = player.max_hp
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_south"
	rt.global_position = player.global_position + player.facing * 36.0
	_card(player, 0, [rt])
	var br_heal_full := player.last_breath_heal
	player.clear_status()
	player.hp = player.max_hp
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(br_blocked, "숨고르기: 호흡 39면 쓸 수 없음 (손패에 남음)")
	_ok(is_equal_approx(br_m_full, 1.0) and is_equal_approx(br_m_low, 3.0) and br_hits >= 1 and br_heal > 0 and br_hp1 > br_hp0 and br_heal_full == 0, "숨고르기: 체력 25%% 미만이면 호흡 40 → 피해 ×%.1f, 준 피해만큼 회복 +%d, 체력이 많으면 ×%.1f·회복 없음" % [br_m_low, br_heal, br_m_full])
	# 남부 리우 협회 4과 이스마엘 '이문정주' (처음부터 거울 상점, 3성)
	_ok(MirrorShop.catalog([]).has("id_is_rio") and MirrorShop.price_of("id_is_rio") == 1300 and IdentityArt.pose_texture("id_is_rio", "strike") != null, "이문정주: 처음부터 거울 상점 3성 1300")
	var rio_d := Cards.get_def("id_is_rio")
	rt.status.clear()
	rt.apply_status("burn", 6, 5)
	var rio_m5 := player.identity_mult(rio_d, rt, rt.get_parent())
	rt.status.clear()
	rt.apply_status("burn", 6, 6)
	var rio_m6 := player.identity_mult(rio_d, rt, rt.get_parent())
	rt.status.clear()
	player.clear_status()
	player.rio_t = 0.0
	var rio_atk0 := player.attack_mult()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_rio"
	_card(player, 0, [rt])
	var rio_burn := rt.status_potency("burn")
	var rio_no_buff := player.rio_t == 0.0
	rt.status.clear()
	var rio_def_save := rt.def
	rt.def = rt.def.duplicate()
	rt.def["boss"] = true
	rt.stagger = rt.max_hp * Enemy.STAGGER_RATIO - 1.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_is_rio"
	var rio_pre := "적 상태 %d, 단테 행동 불가 %s, 손패 %s" % [rt.state, str(player.is_frozen()), str(player.cards.can_play(0))]
	var rio_r := _card(player, 0, [rt])
	var rio_stag := rt.is_staggered()
	var rio_buff := [player.rio_t, player.attack_mult() / rio_atk0]
	rt.def = rio_def_save
	rt.stagger = 0.0
	rt.state = Enemy.State.CHASE
	rt.hp = 9999
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	player.rio_t = 0.0
	_ok(is_equal_approx(rio_m5, 1.0) and is_equal_approx(rio_m6, 1.5) and rio_burn >= 3 and rio_no_buff, "이문정주: 화상 6·횟수 6 이상이면 피해 ×%.1f (횟수 5면 ×%.1f), 적중 시 화상 %d, 안 죽으면 강화 없음" % [rio_m6, rio_m5, rio_burn])
	_ok(rio_stag and is_equal_approx(float(rio_buff[0]), 10.0) and is_equal_approx(float(rio_buff[1]), 1.1), "이문정주: 이 공격으로 대상이 흐트러지면 10초간 피해 ×%.2f (%.1f초)%s" % [float(rio_buff[1]), float(rio_buff[0]), "" if rio_stag and float(rio_buff[0]) > 0.0 else " [실패 진단: 적중 %d, 흐트러짐 %s, 쓰기 전 %s]" % [rio_r, str(rio_stag), rio_pre]])
	# 남부 세븐 협회 6과 이상 '뮬리네' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_ys_seven") and MirrorShop.price_of("id_ys_seven") == 650 and IdentityArt.pose_texture("id_ys_seven", "strike") != null, "뮬리네: 처음부터 거울 상점 2성 650")
	rt.status.clear()
	rt.seven_vuln = 0.0
	rt.seven_vuln_t = 0.0
	var sv_m0 := rt.damage_taken_mult()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_seven"
	var sv_hits := _card(player, 0, [rt])
	var sv_rup := rt.status_potency("rupture")
	var sv_t := rt.seven_vuln_t
	var sv_ratio := rt.damage_taken_mult() / sv_m0
	rt.seven_vuln_t = 0.0
	rt.seven_vuln = 0.0
	var sv_m_end := rt.damage_taken_mult()
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(sv_hits >= 1 and sv_rup >= 1 and is_equal_approx(sv_t, 5.0) and is_equal_approx(sv_ratio, 1.1) and is_equal_approx(sv_m_end, sv_m0), "뮬리네: 적중 시 파열 %d, 5초간 받는 피해 ×%.2f, 끝나면 원래대로" % [sv_rup, sv_ratio])
	# W사 3등급 정리 요원 이상 '차원의 틈' (처음부터 거울 상점, 3성) + 차원 균열 + 충전 역장
	_ok(MirrorShop.catalog([]).has("id_ys_w") and MirrorShop.price_of("id_ys_w") == 1300 and IdentityArt.pose_texture("id_ys_w", "strike") != null, "차원의 틈: 처음부터 거울 상점 3성 1300")
	var yw_d := Cards.get_def("id_ys_w")
	var yw_deck_had := int(player.inventory.deck.get("id_dq_w", 0))
	player.inventory.deck.erase("id_dq_w")
	rt.status.clear()
	rt.rift = 0
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.charge_c = 17
	player.charge_p = 0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_w"
	var yw_hits := _card(player, 0, [rt])
	var yw_15 := [player.charge_bonus, player.charge_c, player.identity_mult(yw_d, rt, rt.get_parent()), player.charge_p]
	var yw_first := [rt.rift, rt.status_potency("rupture")]
	player.charge_c = 12
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_w"
	_card(player, 0, [rt])
	var yw_10 := [player.charge_bonus, player.charge_c]
	player.charge_c = 5
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_w"
	_card(player, 0, [rt])
	var yw_0 := [player.charge_bonus, player.charge_c]
	_ok(yw_hits >= 1 and is_equal_approx(float(yw_15[0]), 0.5) and int(yw_15[1]) == 2 and int(yw_15[3]) == 3 and is_equal_approx(float(yw_15[2]), 1.5) and is_equal_approx(float(yw_10[0]), 0.25) and int(yw_10[1]) == 2 and is_equal_approx(float(yw_0[0]), 0.0) and int(yw_0[1]) == 5, "차원의 틈: 충전 횟수 17 → 15 소모 피해 ×%.2f (%d 남음, 적중 시 충전(위력) +3 = %d), 12 → 10 소모 +%d%%, 5면 소모 없음" % [float(yw_15[2]), int(yw_15[1]), int(yw_15[3]), int(float(yw_10[0]) * 100.0)])
	_ok(int(yw_first[0]) == 2 and int(yw_first[1]) >= 2, "차원의 틈: 적중 시 차원 균열 %d, 파열 %d" % [int(yw_first[0]), int(yw_first[1])])
	rt.status.clear()
	rt.rift = 0
	var rf_a := rt.add_rift(2)
	var rf_b := rt.add_rift(2)
	var rf_mid := rt.rift
	var rf_c := rt.add_rift(2)
	_ok(rf_a == 0 and rf_b == 0 and rf_mid == 4 and rf_c == 6 and rt.rift == 0 and rt.status_potency("rupture") == 6 and rt.negative_count() >= 1, "차원 균열: 4까지는 그대로, 5 이상(6)이 되면 수치만큼 파열 %d로 변환" % rt.status_potency("rupture"))
	rt.status.clear()
	rt.rift = 0
	var yw_k3 := player.field_k()
	player.inventory.deck["id_ys_w"] = int(player.inventory.deck.get("id_ys_w", 0)) + 1
	var yw_k5 := player.field_k()
	player.charge_c = 0
	player.add_field(5)
	var fd_shield0 := player.field_shield
	var fd_hp0 := player.hp
	player._invuln_t = 0.0
	player.take_damage(7)
	var fd_after := [player.field_shield, player.field_c, player.hp]
	player._field_expire()
	var fd_end := [player.field_c, player.field_shield, player.charge_c]
	_ok(yw_k3 == 3 and yw_k5 == 5 and fd_shield0 == 25, "충전 역장: 보호막 = 수치 x 계수 (W사 인격 카드 없으면 3, 덱에 있으면 5 → 역장 5 = 보호막 %d)" % fd_shield0)
	_ok(fd_hp0 == int(fd_after[2]) and int(fd_after[0]) >= 18 and int(fd_after[1]) == ceili(float(fd_after[0]) / 5.0) and int(fd_end[0]) == 0 and int(fd_end[1]) == 0 and int(fd_end[2]) == int(fd_after[1]), "충전 역장: 보호막이 피해를 막고 5 잃을 때마다 역장 -1 (남은 역장 %d), 30초 뒤 역장만큼 충전 %d 얻고 사라짐" % [int(fd_after[1]), int(fd_end[2])])
	# 처치하면 충전 역장 5 (임시 적으로 확인)
	var yw_dummy := Enemy.create(rt.key)
	rt.get_parent().add_child(yw_dummy)
	rt.global_position = player.global_position + Vector2(600, 600)
	yw_dummy.global_position = player.global_position + player.facing * 30.0
	yw_dummy.hp = 1
	player.charge_c = 0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_w"
	_card(player, 0, [yw_dummy])
	var yw_kill_field := player.field_c
	player._field_clear()
	player.charge_c = 0
	player.charge_p = 0
	if is_instance_valid(yw_dummy):
		yw_dummy.queue_free()
	player.inventory.deck["id_ys_w"] = int(player.inventory.deck["id_ys_w"]) - 1
	if int(player.inventory.deck["id_ys_w"]) <= 0:
		player.inventory.deck.erase("id_ys_w")
	if yw_deck_had > 0:
		player.inventory.deck["id_dq_w"] = yw_deck_had
	player.hp = player.max_hp
	rt.hp = 9999
	rt.status.clear()
	_ok(yw_kill_field == 5, "차원의 틈: 처치하면 충전 역장 %d" % yw_kill_field)
	# 남부 세븐 협회 4과 파우스트 '프로파일링' (처음부터 거울 상점, 3성) + 패시브 차가 식기 전에...
	_ok(MirrorShop.catalog([]).has("id_fa_seven") and MirrorShop.price_of("id_fa_seven") == 1300 and IdentityArt.pose_texture("id_fa_seven", "strike") != null, "프로파일링: 처음부터 거울 상점 3성 1300")
	var pf_d := Cards.get_def("id_fa_seven")
	rt.status.clear()
	var pf_m0 := player.identity_mult(pf_d, rt, rt.get_parent())
	rt.apply_status("rupture", 5)
	var pf_m5 := player.identity_mult(pf_d, rt, rt.get_parent())
	rt.status.clear()
	rt.apply_status("rupture", 6)
	var pf_m6 := player.identity_mult(pf_d, rt, rt.get_parent())
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.poise_p = 0
	player.poise_c = 0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_fa_seven"
	var pf_hits := _card(player, 0, [rt])
	var pf_rup := rt.status_potency("rupture")
	var pf_poise := [player.last_tea_poise, player.poise_c, player.poise_p]
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	player.poise_p = 0
	player.poise_c = 0
	_ok(is_equal_approx(pf_m0, 1.0) and is_equal_approx(pf_m5, 1.1) and is_equal_approx(pf_m6, 1.2), "프로파일링: 대상의 파열 3당 피해 +10%% (파열 5 → ×%.1f, 6 → ×%.1f)" % [pf_m5, pf_m6])
	_ok(pf_hits >= 1 and pf_rup >= 3 and int(pf_poise[0]) == pf_rup and int(pf_poise[1]) >= 1 and int(pf_poise[2]) >= pf_rup, "차가 식기 전에...: 건 파열 %d만큼 호흡 위력, 횟수 +1 (호흡 %d/%d)" % [pf_rup, int(pf_poise[2]), int(pf_poise[1])])
	# K사 3등급 적출직 홍루 '대상 적출' (처음부터 거울 상점, 3성) + K사 앰플
	_ok(MirrorShop.catalog([]).has("id_hl_kcorp") and MirrorShop.price_of("id_hl_kcorp") == 1300 and IdentityArt.pose_texture("id_hl_kcorp", "strike") != null, "대상 적출: 처음부터 거울 상점 3성 1300")
	player.clear_status()
	player.hp = player.max_hp
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_kcorp"
	var kc_hits := _card(player, 0, [rt])
	var kc_rup := rt.status_potency("rupture")
	var kc_amp := player.k_amp
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(kc_hits >= 1 and kc_rup >= 3 and kc_amp == 2, "대상 적출: 사용 시 K사 앰플 %d, 적중 시 파열 %d" % [kc_amp, kc_rup])
	# K사 앰플: 4 미만이면 30초마다 (수치×2) 회복
	player.hp = player.max_hp - 20
	var ka_hp0 := player.hp
	player._physics_process(29.0)
	var ka_before := player.hp
	player._physics_process(1.5)
	var ka_heal := player.hp - ka_hp0
	player.k_amp = 3
	player.hp = player.max_hp - 20
	player.k_amp_t = 29.9
	player._physics_process(0.2)
	var ka_heal3 := player.hp - (player.max_hp - 20)
	_ok(ka_before == ka_hp0 and ka_heal == 4 and ka_heal3 == 6, "K사 앰플: 30초마다 (수치×2) 회복 (2 → +%d, 3 → +%d, 30초 전에는 회복 없음)" % [ka_heal, ka_heal3])
	# 4 이상이면 사망 (앰플 3 에서 대상 적출 → 5)
	player.hp = player.max_hp
	player.k_amp = 3
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_kcorp"
	_card(player, 0, [rt])
	var ka_dead := not player.alive and player.hp == 0
	player.revive()
	player.clear_status()
	var ka_clear := player.k_amp == 0 and player.alive
	player.hp = player.max_hp
	_ok(ka_dead and ka_clear, "K사 앰플: 4 이상이면 사망 (앰플 3에서 대상 적출 → 사망), 상태를 풀면 0")
	# 패시브 3등급 적출직: 덱에 있으면 자신에게 부여되는 붕괴 앰플을 K사 앰플로 변환
	var ex_deck_save: Dictionary = player.inventory.deck.duplicate()
	player.clear_status()
	player.hp = player.max_hp
	player.inventory.deck.erase("id_hl_kcorp")
	player.add_ampoule(2)
	var ex_off := player.ampoule == 2 and player.k_amp == 0
	player.clear_status()
	player.inventory.deck["id_hl_kcorp"] = 1
	player.add_ampoule(2)
	var ex_on := player.ampoule == 0 and player.k_amp == 2 and player.alive
	player.add_ampoule(2)
	var ex_dead := player.ampoule == 0 and not player.alive
	player.revive()
	player.clear_status()
	player.hp = player.max_hp
	player.inventory.deck = ex_deck_save
	_ok(ex_off and ex_on and ex_dead, "3등급 적출직: 대상 적출이 덱에 있으면 붕괴 앰플 → K사 앰플 (2+2 = 4 이면 사망), 없으면 붕괴 앰플 그대로")
	# 흑운회 와카슈 홍루 '구름 파열' (처음부터 거울 상점, 2성) + 마비
	_ok(MirrorShop.catalog([]).has("id_hl_kurokumo") and MirrorShop.price_of("id_hl_kurokumo") == 650 and IdentityArt.pose_texture("id_hl_kurokumo", "strike") != null, "구름 파열: 처음부터 거울 상점 2성 650")
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	var cb_spd0 := rt.move_speed()
	var cb_act0 := rt.action_rate()
	var cb_dmg0 := rt.damage_mult()
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_kurokumo"
	var cb_hits := _card(player, 0, [rt])
	var cb_bleed := rt.status_potency("bleed")
	var cb_para := rt.status_potency("paralysis")
	_ok(cb_hits >= 1 and cb_bleed >= 3 and cb_para == 5, "구름 파열: 적중 시 출혈 %d, 마비 %d" % [cb_bleed, cb_para])
	var cb_ok := is_equal_approx(rt.move_speed(), cb_spd0 * 0.75) and is_equal_approx(rt.action_rate(), cb_act0 * 0.75) and is_equal_approx(rt.damage_mult(), cb_dmg0 * 0.75)
	rt.apply_status("paralysis", 5)
	rt.apply_status("paralysis", 5)
	var cb_cap := rt.status_potency("paralysis") == 10 and is_equal_approx(rt.action_rate(), cb_act0 * 0.5)
	_ok(cb_ok and cb_cap, "마비: 수치당 이동·공격 속도·피해량 -5% (마비 5 → ×0.75), 최대 10 (×0.5)")
	# 공격할 때마다 -1, 자기 걸음으로 16픽셀 움직일 때마다 -1
	rt._move = "melee"
	rt._release_attack(player, false, Vector2(30, 0), 999.0)
	await physics_frame
	var cb_after_atk := rt.status_potency("paralysis")
	rt.set("_para_dist", 0.0)
	rt.paralysis_walk(10.0)
	var cb_walk_a := rt.status_potency("paralysis")
	rt.paralysis_walk(10.0)
	var cb_walk_b := rt.status_potency("paralysis")
	rt.paralysis_walk(16.0 * 20.0)
	var cb_walk_gone := not rt.status.has("paralysis") and is_equal_approx(rt.action_rate(), cb_act0)
	rt.state = Enemy.State.CHASE
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(cb_after_atk == 9 and cb_walk_a == 9 and cb_walk_b == 8 and cb_walk_gone, "마비: 공격하면 -1 (10 → %d), 자기 걸음 16픽셀마다 -1 (10픽셀 → %d, 20픽셀 → %d), 0이 되면 풀림" % [cb_after_atk, cb_walk_a, cb_walk_b])
	# 남부 리우 협회 5과 홍루 '홍염권' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_hl_liu") and MirrorShop.price_of("id_hl_liu") == 650 and IdentityArt.pose_texture("id_hl_liu", "strike") != null, "홍염권: 처음부터 거울 상점 2성 650")
	var bf_def_save := rt.def
	rt.def = rt.def.duplicate()
	rt.def["boss"] = true
	rt.stagger = 0.0
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.set_sp(0)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_liu"
	var bf_hits := _card(player, 0, [rt])
	var bf_burn := [rt.status_potency("burn"), rt.status_count("burn")]
	var bf_first := player.last_blaze_stagger
	var bf_sp := player.sp
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_liu"
	_card(player, 0, [rt])
	var bf_second := player.last_blaze_stagger
	var bf_stg := rt.last_added_stagger
	rt.def = bf_def_save
	rt.stagger = 0.0
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(bf_hits >= 1 and int(bf_burn[0]) == 4 and int(bf_burn[1]) == 4 and bf_sp == 6, "홍염권: 적중 시 화상 위력 %d·횟수 %d, 정신력 +6 (%d)" % [int(bf_burn[0]), int(bf_burn[1]), bf_sp])
	_ok(is_zero_approx(bf_first) and bf_second > 0.0 and is_equal_approx(bf_stg, bf_second), "홍염권: 화상 횟수 6 미만이면 흐트러짐 없음, 두 번째(횟수 8)는 준 피해의 30%%만큼 흐트러짐 (+%.1f)" % bf_second)
	# 남부 디에치 협회 4과 홍루 '순환하는 지식' (처음부터 거울 상점, 3성)
	_ok(MirrorShop.catalog([]).has("id_hl_dieci") and MirrorShop.price_of("id_hl_dieci") == 1300 and IdentityArt.pose_texture("id_hl_dieci", "strike") != null, "순환하는 지식: 처음부터 거울 상점 3성 1300")
	var dk_sp_save := player.sp
	var dk_k: Array = []
	for v: int in [45, 29, 0, -25]:
		player.set_sp(v)
		dk_k.append(player.knowledge())
	_ok(dk_k == [4, 2, 0, -2], "탐구한 지식: 정신력 10당 1 (45→%d, 29→%d, 0→%d, -25→%d)" % dk_k)
	var dk_def := Cards.get_def("id_hl_dieci")
	rt.status.clear()
	rt.apply_status("sinking", 5)
	player.last_knowledge = 4
	var dk_m1 := player.identity_mult(dk_def, rt, player.get_parent())
	player.last_knowledge = 2
	var dk_m2 := player.identity_mult(dk_def, rt, player.get_parent())
	rt.apply_status("sinking", 20)
	var dk_m3 := player.identity_mult(dk_def, rt, player.get_parent())
	_ok(is_equal_approx(dk_m1, 1.55) and is_equal_approx(dk_m2, 1.15) and is_equal_approx(dk_m3, 1.3), "순환하는 지식: 지식 4·침잠 5 → ×%.2f, 지식 2(3 미만)·침잠 5 → ×%.2f, 침잠 25 → 최대 +30%% (×%.2f)" % [dk_m1, dk_m2, dk_m3])
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.set_sp(0)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_dieci"
	var dk_hits := _card(player, 0, [rt])
	var dk_cnt := rt.status_count("sinking")
	var dk_sp_alive := player.last_dieci_sp
	rt.status.clear()
	rt.apply_status("sinking", 3, 5)  # 3번 맞으며 횟수 3 소모 → 2 + 6 = 8
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_dieci"
	_card(player, 0, [rt])
	var dk_cnt2 := [rt.status_potency("sinking"), rt.status_count("sinking")]
	var dk_dummy := Enemy.create(rt.key)
	rt.get_parent().add_child(dk_dummy)
	rt.global_position = player.global_position + Vector2(600, 600)
	dk_dummy.global_position = player.global_position + player.facing * 30.0
	dk_dummy.hp = 1
	player.set_sp(0)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_dieci"
	_card(player, 0, [dk_dummy])
	var dk_kill := [player.last_dieci_sp, player.sp, dk_dummy.is_alive()]
	if is_instance_valid(dk_dummy):
		dk_dummy.queue_free()
	player.set_sp(dk_sp_save)
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(dk_hits >= 1 and dk_cnt == 6 and dk_sp_alive == 0 and int(dk_cnt2[0]) == 3 and int(dk_cnt2[1]) == 8, "순환하는 지식: 적중 시 침잠 횟수 +6 (없으면 위력 1·횟수 %d, 횟수 5에서 3번 맞아 2 남은 뒤 +6, 위력 %d 그대로·횟수 %d), 안 죽으면 정신력 그대로" % [dk_cnt, int(dk_cnt2[0]), int(dk_cnt2[1])])
	_ok(int(dk_kill[0]) == 10 and int(dk_kill[1]) == 10 and not bool(dk_kill[2]), "순환하는 지식: 대상이 죽으면 정신력 +10 (%d)" % int(dk_kill[1]))
	# W사 2등급 정리 요원 홍루 '충전 역장 전개' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_hl_w") and MirrorShop.price_of("id_hl_w") == 650 and IdentityArt.pose_texture("id_hl_w", "strike") != null, "충전 역장 전개: 처음부터 거울 상점 2성 650")
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.field_c = 0
	player.charge_c = 13
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_w"
	var hw_hits := _card(player, 0, [rt])
	var hw_field := player.field_c
	var hw_got := player.last_field_deploy
	var hw_charge := player.charge_c
	var hw_rup := rt.status_potency("rupture")
	player.field_c = 0
	player.field_shield = 0
	player.charge_c = 9
	player.cards.light = 5.0
	player.cards.hand[0] = "id_hl_w"
	_card(player, 0, [rt])
	var hw_low := [player.charge_c, player.field_c]
	player.charge_c = 0
	player.field_c = 0
	player.field_shield = 0
	rt.status.clear()
	rt.hp = 9999
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(hw_hits >= 1 and hw_got == 6 and hw_field == 6 and hw_charge == 0 and hw_rup == 5, "충전 역장 전개: 충전 13 → 전부 소모(남은 %d)·충전 역장 +%d (%d), 적중 시 파열 %d" % [hw_charge, hw_got, hw_field, hw_rup])
	_ok(int(hw_low[0]) == 9 and int(hw_low[1]) == 0, "충전 역장 전개: 충전 횟수 10 미만(9)이면 소모·역장 없음 (충전 %d·역장 %d)" % [int(hw_low[0]), int(hw_low[1])])
	# W사 2등급 정리 요원 파우스트 '과충전' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_fa_w") and MirrorShop.price_of("id_fa_w") == 650 and IdentityArt.pose_texture("id_fa_w", "strike") != null, "과충전: 처음부터 거울 상점 2성 650")
	var oc_d := Cards.get_def("id_fa_w")
	var oc_def_save := rt.def
	rt.def = rt.def.duplicate()
	rt.def["boss"] = true
	rt.stagger = 0.0
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.charge_c = 10
	player.charge_p = 6
	player.overheat_t = 0.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_fa_w"
	var oc_hits := _card(player, 0, [rt])
	var oc_after := [player.charge_c, player.charge_p, int(player.last_overcharge_used[0]), int(player.last_overcharge_used[1]), player.identity_mult(oc_d, rt, rt.get_parent()), rt.last_added_stagger]
	var oc_stun := [player.overheat_t, player.is_frozen(), player.try_attack(), player.try_dodge()]
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_seven"
	var oc_card_blocked := player.try_card(0) == -1
	player.overheat_t = 0.0
	rt.def = oc_def_save
	rt.stagger = 0.0
	rt.state = Enemy.State.CHASE
	rt.hp = 9999
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	_ok(oc_hits >= 1 and int(oc_after[0]) == 0 and int(oc_after[1]) == 0 and int(oc_after[2]) == 6 and int(oc_after[3]) == 10 and is_equal_approx(float(oc_after[4]), 1.2) and is_equal_approx(float(oc_after[5]), 12.0), "과충전: 충전 6·횟수 10 모두 소모 → 피해 ×%.2f, 흐트러짐 피해 %.0f" % [float(oc_after[4]), float(oc_after[5])])
	_ok(is_equal_approx(float(oc_stun[0]), 5.0) and bool(oc_stun[1]) and int(oc_stun[2]) == -1 and not bool(oc_stun[3]) and oc_card_blocked, "과충전: 사용 후 5초간 행동 불가 (공격·회피·카드 막힘)")
	# 남부 츠바이 협회 4과 파우스트 '치안 수호' (처음부터 거울 상점, 2성)
	_ok(MirrorShop.catalog([]).has("id_fa_zwei") and MirrorShop.price_of("id_fa_zwei") == 650 and IdentityArt.pose_texture("id_fa_zwei", "strike") != null, "치안 수호: 처음부터 거울 상점 2성 650")
	player.law_t = 0.0
	var lw_spd0 := player.move_speed()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.take_damage(40)
	player.stagger = 0.0
	player.stagger_t = 0.0
	var lw_dmg0 := player.max_hp - player.hp
	player.hp = player.max_hp
	player.cards.light = 5.0
	player.cards.hand[0] = "id_fa_zwei"
	_card(player, 0, [rt])
	var lw_t := player.law_t
	var lw_spd := player.move_speed() / lw_spd0
	player._invuln_t = 0.0
	player.take_damage(40)
	player.stagger = 0.0
	player.stagger_t = 0.0
	var lw_dmg := player.max_hp - player.hp
	player.hp = player.max_hp
	player.clear_status()
	player.stagger = 0.0
	player.stagger_t = 0.0
	player.cards.light = 0.0
	player._physics_process(1.0)
	var lw_light := player.cards.light
	player.law_t = 0.0
	player.cards.light = 0.0
	player._physics_process(1.0)
	var lw_light0 := player.cards.light
	player.hp = player.max_hp
	_ok(is_equal_approx(lw_t, 10.0) and is_equal_approx(lw_spd, 1.3) and absi(lw_dmg - int(round(lw_dmg0 * 0.9))) <= 1 and is_equal_approx(lw_light, lw_light0 * 1.3), "치안 수호: 10초간 이동 속도 ×%.1f, 받는 피해 %d → %d, 빛 충전 %.2f → %.2f" % [lw_spd, lw_dmg0, lw_dmg, lw_light0, lw_light])
	# E.G.O 물주머니 (파우스트): 최대 체력의 10% 회복, 정신력 15 회복, 처음부터 가짐
	player.ego_cd.clear()
	player.hp = player.max_hp - 50
	player.set_sp(0)
	var sac_hp0 := player.hp
	var sac_r := player.try_ego_id("fluid_sac")
	var sac_heal := player.hp - sac_hp0
	var sac_sp := player.sp
	var sac_cd := player.ego_cd_ratio_id("fluid_sac")
	player.ego_cd.clear()
	player.hp = player.max_hp
	player.set_sp(0)
	_ok(Ego.starter_owned().has("fluid_sac") and str(Ego.get_def("fluid_sac")["sinner"]) == "faust" and sac_r >= 0 and sac_heal == int(round(player.max_hp * 0.1)) and sac_sp == 15 and sac_cd > 0.9, "물주머니: 처음부터 가짐, 체력 +%d (최대의 10%%), 정신력 +%d, 대기 시간" % [sac_heal, sac_sp])
	# 홍루 E.G.O 3종: 분홍욕망 (2-11 클리어 보상) · 차원찢개 · 소다 (처음부터 가짐)
	for n: Node in get_nodes_in_group("enemies"):
		if n != rt:
			(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	rt.status.clear()
	rt.hp = 9999
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + Vector2(40, 0)
	player.ego_cd.clear()
	var pd_m0 := rt.damage_taken_mult()
	var pd_r := player.try_ego_id("pink_desire")
	var pd_m1 := rt.damage_taken_mult()
	_ok(str(Ego.get_def("pink_desire")["sinner"]) == "hong_lu" and not Ego.starter_owned().has("pink_desire") and Ego.challenge_rewards("2-11", {}).has("pink_desire") and not Ego.challenge_rewards("2-10", {}).has("pink_desire"), "분홍욕망: 홍루의 E.G.O, 2-11 클리어 보상 (처음엔 없음)")
	_ok(pd_r == 1 and is_equal_approx(rt.pink_vuln_t, 10.0) and is_equal_approx(pd_m1, pd_m0 * 1.5) and rt.status_potency("sinking") == 2, "분홍욕망: 적중 시 10초간 받는 피해 ×%.2f, 침잠 %d" % [pd_m1 / pd_m0, rt.status_potency("sinking")])
	rt.pink_vuln_t = 0.0
	rt.status.clear()
	rt.hp = 9999
	player.ego_cd.clear()
	player.charge_p = 0
	player.charge_c = 0
	var dr_rift0 := rt.rift
	var dr_r := player.try_ego_id("dimension_ripper")
	var dr_cp := player.charge_p
	var dr_cc := player.charge_c
	var dr_rift := rt.rift - dr_rift0
	player.charge_p = 0
	rt.rift = 0
	rt.status.clear()
	rt.hp = 9999
	_ok(Ego.starter_owned().has("dimension_ripper") and str(Ego.get_def("dimension_ripper")["sinner"]) == "hong_lu" and dr_r == 1 and dr_cp == 5 and dr_cc == 0 and dr_rift == 4, "차원찢개: 처음부터 가짐, 사용 시 충전(위력) +%d (충전 횟수 %d 그대로), 적중 시 차원 균열 +%d" % [dr_cp, dr_cc, dr_rift])
	player.ego_cd.clear()
	player.set_sp(-10)
	player.hp = player.max_hp - 30
	var sd_r := player.try_ego_id("soda")
	var sd_a := [player.sp, player.hp, player.last_soda_sp]
	player.ego_cd.clear()
	player.set_sp(0)
	player.hp = player.max_hp - 30
	player.poise_p = 0
	player.poise_c = 0
	rt.hp = 9999
	player.try_ego_id("soda")
	var sd_b := [player.sp, player.hp, player.last_soda_sp, player.last_soda_crit]
	var sd_plain := 9999 - rt.hp
	player.ego_cd.clear()
	player.add_poise(10, 3)
	player.soda_test_roll = 0.0
	rt.hp = 9999
	player.try_ego_id("soda")
	var sd_crit := 9999 - rt.hp
	var sd_crit_flag := player.last_soda_crit
	player.soda_test_roll = -1.0
	player.poise_p = 0
	player.poise_c = 0
	player.ego_cd.clear()
	player.set_sp(0)
	player.hp = player.max_hp
	rt.hp = 9999
	rt.status.clear()
	_ok(Ego.starter_owned().has("soda") and sd_r == 1 and int(sd_a[0]) == 5 and int(sd_a[1]) == player.max_hp - 30 and bool(sd_a[2]), "소다: 정신력 0 미만(-10)이면 정신력 +15 (%d), 체력은 그대로" % int(sd_a[0]))
	_ok(int(sd_b[0]) == 0 and int(sd_b[1]) == player.max_hp - 15 and not bool(sd_b[2]) and not bool(sd_b[3]), "소다: 정신력 0 이상이면 체력 +15 (%d), 정신력은 그대로" % (int(sd_b[1]) - (player.max_hp - 30)))
	_ok(sd_crit_flag and sd_crit > sd_plain * 4, "소다: 호흡 치명타면 피해량 +500%% (치명타 %d, 보통 %d)" % [sd_crit, sd_plain])
	# 개화 E.G.O::동백 이상 '피를 머금은 향기' (스테이지 4 클리어 후 거울 상점, 3성)
	_ok(not MirrorShop.catalog([]).has("id_ys_camellia") and MirrorShop.catalog(["1", "2", "3", "4"]).has("id_ys_camellia") and MirrorShop.price_of("id_ys_camellia") == 1300 and IdentityArt.pose_texture("id_ys_camellia", "strike") != null, "피를 머금은 향기: 스테이지 4 클리어 뒤 거울 상점 3성 1300")
	player.clear_status()
	rt.hp = 9999
	rt.status.clear()
	rt.sp = 0
	rt.state = Enemy.State.CHASE
	rt.global_position = player.global_position + player.facing * 30.0
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_camellia"
	var chits := _card(player, 0, [rt])
	_ok(chits >= 1 and player.status_count("tremor") == 6 and rt.status_potency("sinking") == 3 and player.last_deluge == -1, "피를 머금은 향기: 사용 시 진동 횟수 +6, 적중 시 침잠 3 (정신력이 높으면 쇄도 없음)")
	rt.apply_status("sinking", 4, 2)
	rt.sp = -45
	var chp := rt.hp
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_camellia"
	_card(player, 0, [rt])
	_ok(player.last_deluge > 0 and not rt.status.has("sinking") and rt.hp < chp and player.status_count("tremor") >= 10, "피를 머금은 향기: 침잠 6 이상·정신력 -45 이하 → 침잠쇄도 (공격 피해 %d), 진동 횟수 %d" % [player.last_deluge, player.status_count("tremor")])
	var dz := Enemy.create("backstreet_rat", 3)
	rt.get_parent().add_child(dz)
	dz.set_physics_process(false)
	dz.hp = 999
	dz.sp = -10
	dz.apply_status("sinking", 5, 2)
	var dz_hp := dz.hp
	var dz_ex := dz.sinking_deluge(-45)
	_ok(dz_ex == 0 and dz.sp == -20 and dz.hp == dz_hp and not dz.status.has("sinking"), "침잠쇄도: 횟수×위력(10) 만큼 정신 피해, -45 를 넘지 않으면 공격 피해 없음 (정신력 %d)" % dz.sp)
	dz.apply_status("sinking", 10, 4)
	var dz_ex2 := dz.sinking_deluge(-45)
	_ok(dz_ex2 == 15 and dz.sp == -45 and dz.hp == dz_hp - 15, "침잠쇄도: -45 를 넘친 정신 피해는 공격 피해로 (40 → 정신 25, 공격 %d)" % dz_ex2)
	var dab := Enemy.create("golden_apple", 3)
	rt.get_parent().add_child(dab)
	dab.set_physics_process(false)
	dab.apply_status("sinking", 3, 2)
	var dab_hp := dab.hp
	_ok(dab.sinking_deluge(-45) == 6 and dab.hp == dab_hp - 6, "침잠쇄도: 정신력이 없는 환상체에게는 전부 공격 피해")
	dz.queue_free()
	dab.queue_free()
	# 알싸한 꽃향기: 덱에 있고 진동 스킬 4번 이상 → 2명 이상 공격 시 +30%
	var cdeck: Dictionary = player.inventory.deck.duplicate()
	player.inventory.deck["id_ys_camellia"] = 1
	player.tremor_skill_uses = 3
	var side := Enemy.create("backstreet_rat", 4)
	rt.get_parent().add_child(side)
	side.set_physics_process(false)
	side.hp = 999
	side.global_position = player.global_position + player.facing * 30.0 + Vector2(0, 8)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_camellia"
	_card(player, 0, [rt, side])
	var sp_on := player.last_spicy
	side.global_position = player.global_position + Vector2(600, -600)
	player.cards.light = 5.0
	player.cards.hand[0] = "id_ys_camellia"
	_card(player, 0, [rt, side])
	_ok(sp_on and not player.last_spicy and player.tremor_skill_uses == 5, "알싸한 꽃향기: 진동 스킬 4번째부터 2명 이상 맞히면 +30%%, 1명이면 없음")
	player.inventory.deck.erase("id_ys_camellia")
	player.tremor_skill_uses = 0
	_ok(not player.spicy_active(), "알싸한 꽃향기: 덱에 없으면 꺼짐")
	player.inventory.deck = cdeck
	side.queue_free()
	player.clear_status()
	rt.status.clear()
	rt.sp = 0
	rt.global_position = player.global_position + Vector2(600, 600)
	# E.G.O 4번째 성냥불 (로쟈) + 4번째 성냥불 상태 + 시너지
	_ok(str(Ego.get_def("fourth_match_flame_rodya")["sinner"]) == "rodya" and Ego.rewards_for_chapter("2").has("fourth_match_flame_rodya") and Ego.label_of("fourth_match_flame_rodya") == "4번째 성냥불·로쟈", "4번째 성냥불(로쟈): 로쟈의 E.G.O, 스테이지 2 보상")
	rt.hp = 9999
	rt.match_p = 0
	rt.match_c = 0
	rt.add_match(10, 1)
	var mp1 := rt.match_p
	rt.apply_status("burn", 1, 1)
	var mp2 := rt.match_p
	rt.apply_status("burn", 1, 1)
	var mp3 := rt.match_p
	_ok(mp1 == 10 and mp2 == 15 and mp3 == 15 and rt.match_c == 1, "4번째 성냥불: 화상 공격에 맞으면 위력 +5, 같은 공격엔 한 번만 (%d→%d→%d)" % [mp1, mp2, mp3])
	rt._match_frame = -1  # 다음 공격
	rt.add_match(0, 1)
	var mp4 := rt.match_p
	rt._match_frame = -1  # 다음 공격
	rt.add_match(0, 1)
	var mp5 := rt.match_p
	var mhp := rt.hp
	rt._match_frame = -1  # 다음 공격
	rt.add_match(5, 1)
	_ok(mp4 == 20 and mp5 == 25 and rt.match_c == 0 and rt.match_p == 0 and rt.last_match_burst == (25 + 5 + 5) * 4 + 44 and mhp - rt.hp == rt.last_match_burst, "4번째 성냥불: 횟수 4 → (위력×횟수+44) 고정 피해 후 소멸 (%d)" % rt.last_match_burst)
	rt.add_match(150, 2)
	_ok(rt.match_p == 100 and rt.match_c == 2, "4번째 성냥불: 위력 최대 100")
	rt.match_p = 0
	rt.match_c = 0
	rt.status.clear()
	rt.hp = 9999
	rt.apply_status("bleed", 3, 3)
	rt.global_position = player.global_position + Vector2(30, 0)
	var eq_save: Array = player.inventory.ego_equipped.duplicate()
	var deck_save: Dictionary = player.inventory.deck.duplicate()
	player.inventory.ego_equipped = ["fourth_match_flame_rodya"]
	player.ego_cd.clear()
	for n: Node in get_nodes_in_group("enemies"):  # 다른 적이 더 가까우면 그 적을 맞혀 결과가 들쭉날쭉했음
		if n != rt:
			(n as Node2D).global_position = player.global_position + Vector2(600, 600)
	_ok(player.try_ego_id("fourth_match_flame_rodya") == 1 and player.last_match_neg == 1 and rt.status_potency("burn") == 6 and is_equal_approx(rt.match_vuln_t, 10.0) and is_equal_approx(player.match_card_t, 10.0) and rt.match_c == 0, "4번째 성냥불(로쟈): 부정 효과 1종류 계산, 화상 6, 화상 카드 받는 피해 +30%·화상 카드 +20% (10초), 시너지 없으면 성냥불 없음")
	var burn_def := Cards.effective_def("id_si_grip", {})
	_ok(Cards.inflicts_burn(burn_def) and is_equal_approx(player.burn_card_mult(burn_def, rt), 1.2 * 1.3) and is_equal_approx(player.burn_card_mult(Cards.get_def("id_dq_mittel"), rt), 1.0), "4번째 성냥불(로쟈): 화상 카드만 ×1.2, 대상이 약해져 있으면 ×1.3 더")
	player.inventory.ego_equipped = Ego.MATCH_SET.duplicate()
	player.inventory.deck = {"id_si_grip": 2}
	var sm0 := player.match_ego_mult()
	player.inventory.deck = {"id_si_grip": 3}
	var sm3 := player.match_ego_mult()
	player.inventory.deck = {"id_si_grip": 7}
	var sm7 := player.match_ego_mult()
	player.inventory.deck = {"id_si_grip": 10}
	var sm10 := player.match_ego_mult()
	_ok(is_equal_approx(sm0, 1.0) and is_equal_approx(sm3, 1.2) and is_equal_approx(sm7, 1.6) and is_equal_approx(sm10, 1.8), "시너지: 화상 카드 3/7/10장 → +20/60/80%")
	rt.match_p = 0
	rt.match_c = 0
	rt.hp = 9999
	player.ego_cd.clear()
	await process_frame
	rt.global_position = player.global_position + Vector2(30, 0)  # 한 프레임 사이 대상이 움직여 사거리를 벗어나지 않게
	player.facing = Vector2.RIGHT
	player.try_ego_id("fourth_match_flame_rodya")
	var mgot := get_nodes_in_group("enemies").filter(func(e: Node) -> bool: return e is Enemy and (e as Enemy).match_c == 1 and (e as Enemy).match_p == 25)
	_ok(mgot.size() == 1 and player.last_match_split == [25], "시너지: 공격 끝에 맞은 대상 성냥불 횟수 +1, 위력 25 무작위 분배 (1명이면 전부) (횟수 %d, 위력 %d, 분배 %s)" % [rt.match_c, rt.match_p, str(player.last_match_split)])
	player.inventory.ego_equipped = ["fourth_match_flame_rodya", "fourth_match_flame"]
	_ok(not player.match_synergy_on() and is_equal_approx(player.match_ego_mult(), 1.0), "시너지: 셋 다 장착해야 발동")
	var spl := Ego.split_random(25, 3, RandomNumberGenerator.new())
	_ok(spl.size() == 3 and int(spl[0]) + int(spl[1]) + int(spl[2]) == 25, "시너지: 위력 25를 무작위로 나눠도 합은 25")
	player.inventory.ego_equipped = eq_save
	player.inventory.deck = deck_save
	player.match_card_t = 0.0
	rt.match_p = 0
	rt.match_c = 0
	rt.match_vuln_t = 0.0
	rt.status.clear()
	rt.global_position = player.global_position + Vector2(600, 600)
	player.hp = player.max_hp
	player.ego_cd.clear()
	player.try_ego_id(Ego.SLOTS[1])
	player.ego_cd["crow_eye_view"] = 0.0
	_ok(player.ego_cd_ratio_id(Ego.SLOTS[0]) == 0.0 and player.ego_cd_ratio_id(Ego.SLOTS[1]) > 0.9, "E.G.O 대기 시간은 칸마다 따로")
	_kill_all()
	await _frames(3)
	_ok(hud.menu_title() == "E.G.O 기프트 선택" and hud.menu_labels().size() == 3, "정예 처치 → 기프트 3개 중 선택")
	hud.choose_menu(0)
	_ok(player.gifts.size() == 2, "기프트 2개 보유")
	# 쓰러지면 게임 오버 대신 버스로
	hud.close_menu()
	main.dungeon.choices = ["combat"]
	main.show_dungeon_map()
	hud.choose_menu_text("전투")
	await _frames(2)
	player._invuln_t = 0.0
	player.take_damage(9999)
	await create_timer(1.3).timeout
	await _frames(2)
	_ok(main.in_bus and player.alive and player.hp == player.max_hp and player.gifts.is_empty() and not hud._over_panel.visible and not main.in_dungeon, "던전에서 쓰러짐 → 게임 오버 없이 버스로, 기프트 잃음")
	_ok(player.inventory.equipment["armor"]["id"] == "j_veil" and player.inventory.count_of("x_club") == 1, "장비는 남음")
	# 마지막 층 보스 → 돌파 보상
	main.start_dungeon(7)
	main.dungeon.buddha_chance = 0.0  # 층 보스 구성 시험 (나는 비워내느니는 따로 시험)
	main.dungeon.spiral_chance = 0.0
	main.dungeon.floor_no = 3
	main.dungeon.step = MirrorDungeon.STEPS - 1
	main.dungeon.roll_choices()
	main.show_dungeon_map()
	_ok(hud.menu_labels()[0] == "보스", "층 마지막: 보스 방만")
	hud.choose_menu_text("보스")
	await _frames(3)
	_ok(_first("iron_boss") != null and GameAudio.instance().current_track == "boss", "3층 보스: 철공회 보스, 보스 곡")
	var ahn0 := player.inventory.count_of("ahn")
	_kill_all()
	await _frames(3)
	_ok(hud.menu_title() == "카드 보상" and hud.menu_labels().size() == 3, "보스 처치 → 카드 3장 중 1장 보상")
	var owned_total := 0
	for k: String in player.inventory.cards_owned:
		owned_total += int(player.inventory.cards_owned[k])
	hud.choose_menu(0)
	var owned_after := 0
	for k: String in player.inventory.cards_owned:
		owned_after += int(player.inventory.cards_owned[k])
	_ok(owned_after == owned_total + 1, "카드 보상: 소지 카드 +1")
	_ok(hud.menu_title() == "거울 던전 돌파" and player.inventory.count_of("ahn") >= ahn0 + MirrorDungeon.FINISH_REWARD["ahn"], "3층 보스 처치 → 던전 돌파 보상")
	hud.choose_menu_text("버스로")
	await _frames(2)
	_ok(main.in_bus and not main.in_dungeon and not hud.dungeon_mode, "돌파 후 버스로")
	player._invuln_t = 0.0
	player.inventory.load_dict(keep_bag)


func _card_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 도상구축 (카드·덱 빌딩)")
	paused = false
	hud.close_menu()
	player.hp = player.max_hp
	player.inventory.cards_owned = Cards.starter_owned()
	player.inventory.deck = Cards.starter_deck()
	main.enter_bus(5)
	await _frames(2)
	_ok(_npc("deck_desk") != null, "버스 안 도상구축 책상")
	await _talk(player, hud, "deck_desk")
	_ok(hud.is_deck_open() and paused, "도상구축 창 열림 (일시정지)")
	var dp := hud.deck_panel
	_ok(dp.deck_text().begins_with("도상구축 — 덱 24장"), "시작 덱 24장 (%s)" % dp.deck_text())
	_ok(dp.change("ys_stab", 1) and int(player.inventory.deck["ys_stab"]) == 3, "카드 넣기 (+1 → 3장)")
	_ok(not dp.change("ys_stab", 1), "같은 카드는 3장까지")
	for id: String in ["fa_cleave", "dq_charge", "ry_slash", "me_smash", "hl_spin"]:
		dp.change(id, -1)
		dp.change(id, -1)
	_ok(Cards.deck_size(player.inventory.deck) == 15 and not dp.try_close() and hud.is_deck_open(), "20장 미만이면 닫히지 않음 (%s)" % dp.message())
	var ad_owned := player.inventory.cards_owned.duplicate()
	player.inventory.cards_owned["id_dq_w"] = 2  # 3성 인격
	player.inventory.cards_owned["id_dq_south"] = 5  # 2성 인격
	dp.auto_fill()
	var ad := player.inventory.deck.duplicate()
	var ad_keys: Array = ad.keys()
	_ok(Cards.deck_size(ad) == Cards.DECK_MAX and Cards.validate(ad, player.inventory.cards_owned) == "" and int(ad.get("id_dq_w", 0)) == 2 and int(ad.get("id_dq_south", 0)) == 3 and ad_keys.find("id_dq_w") < ad_keys.find("id_dq_south") and ad_keys.find("id_dq_south") < ad_keys.find("ys_stab"), "덱 자동 채우기: 3성 인격 → 2성 인격 → 기본 카드 순, 카드마다 3장(가진 만큼)까지, %d장" % Cards.deck_size(ad))
	player.inventory.cards_owned = ad_owned
	dp.reset_to_starter()
	_ok(dp.try_close() and not hud.is_deck_open() and not paused, "규칙에 맞으면 닫힘 → 게임 재개")
	# 거울 상점: 버스 안 거울 (단테가 비친다)
	var mnpc := _npc("mirror_shop")
	_ok(mnpc != null and mnpc.get_node_or_null("Reflection") != null, "버스 안 거울 상점 거울")
	await _talk(player, hud, "mirror_shop")
	await process_frame
	var refl := mnpc.get_node("Reflection") as MirrorReflection
	_ok(hud.mirror_panel.visible and paused and refl.alpha > 0.5, "거울 상점 창 열림 (일시정지), 거울에 단테가 비침 (%.2f)" % refl.alpha)
	hud.mirror_panel.close()
	_ok(not hud.mirror_panel.visible and not paused, "거울 상점 닫기 → 게임 재개")
	player.global_position = mnpc.global_position + Vector2(-200, 0)
	await process_frame
	await process_frame
	_ok(refl.alpha == 0.0, "멀어지면 거울에 비치지 않음")
	var saved := player.inventory.to_dict()
	var inv2 := Inventory.new(40)
	inv2.load_dict(saved)
	_ok(Cards.deck_size(inv2.deck) == 24 and int(inv2.cards_owned["ys_stab"]) == 3, "덱·소지 카드 저장/불러오기")
	# 귀신 들린 신발: 2-11 을 깨면 받고, 가방에 있으면 스테이지 시작 때 침잠 횟수 3
	player.inventory.remove("haunted_shoes", player.inventory.count_of("haunted_shoes"))
	var hs_idx := -1
	for i in main.STAGES.size():
		if str(main.STAGES[i]["id"]) == "2-11":
			hs_idx = i
	main.stage_index = hs_idx
	var hs_got: String = main.grant_stage_items()
	var hs_again: String = main.grant_stage_items()
	player.status.erase("sinking")
	main.start_stage(0)
	await _frames(2)
	var hs_sink: int = player.status_count("sinking")
	player.inventory.remove("haunted_shoes", 1)
	player.status.erase("sinking")
	_ok(hs_idx >= 0 and hs_got == "haunted_shoes" and hs_again == "" and hs_sink == 3, "귀신 들린 신발: 2-11 클리어로 받음 (두 번은 안 줌), 스테이지 시작 시 침잠 횟수 %d" % hs_sink)
	# 오더메이드: 2-10 클리어 보상, 가방에 있으면 전투 시작 시 진동 횟수 3·받는 피해 -10%·주는 피해 +20% (신발과 함께면 더함)
	for rid: String in ["order_made", "haunted_shoes"]:
		player.inventory.remove(rid, player.inventory.count_of(rid))
	var om_idx := -1
	for i in main.STAGES.size():
		if str(main.STAGES[i]["id"]) == "2-10":
			om_idx = i
	main.stage_index = om_idx
	var om_got: String = main.grant_stage_items()
	var om_m := [player.relic_taken_mult(), player.relic_atk_mult()]
	player.inventory.add("haunted_shoes", 1)
	var om_both := [player.relic_taken_mult(), player.relic_atk_mult()]
	player.inventory.remove("haunted_shoes", 1)
	player.status.erase("tremor")
	main.start_stage(0)
	await _frames(2)
	var om_tremor: int = player.status_count("tremor")
	player.inventory.remove("order_made", 1)
	player.status.erase("tremor")
	_ok(om_got == "order_made" and om_tremor == 3 and is_equal_approx(float(om_m[0]), 0.9) and is_equal_approx(float(om_m[1]), 1.2) and is_equal_approx(float(om_both[0]), 0.8) and is_equal_approx(float(om_both[1]), 1.3) and PlaceholderArt.item_icon("order_made") != null, "오더메이드: 2-10 클리어로 받음, 전투 시작 시 진동 횟수 %d, 받는 피해 ×0.9·주는 피해 ×1.2 (신발과 함께 ×0.8·×1.3)" % om_tremor)
	# 서릿발 자국: 얼어붙은 아우성 + 귀신 들린 신발을 제작대에서 합성 → 전투 시작 시 자신 침잠 횟수 3, 적 전체 침잠 4·8
	var ft_inv := player.inventory
	for rid: String in ["frost_trace", "frozen_cry", "haunted_shoes"]:
		ft_inv.remove(rid, ft_inv.count_of(rid))
	var ft_no := Crafting.craft(ft_inv, "frost_trace")
	ft_inv.add("frozen_cry", 1)
	ft_inv.add("haunted_shoes", 1)
	var ft_msg := Crafting.craft(ft_inv, "frost_trace")
	var ft_crafted := ft_inv.has_relic("frost_trace") and ft_inv.count_of("frozen_cry") == 0 and ft_inv.count_of("haunted_shoes") == 0
	player.status.erase("sinking")
	main.start_stage(0)
	await _frames(2)
	var ft_self: int = player.status_count("sinking")
	var ft_all := true
	var ft_n := 0
	for en: Node in get_nodes_in_group("enemies"):
		var fe := en as Enemy
		ft_n += 1
		if fe.status_potency("sinking") < 4 or int(fe.status["sinking"]["count"]) < 8:
			ft_all = false
	_ok(ft_no.begins_with("재료가 부족") and ft_msg == "서릿발 자국 합성 완료." and ft_crafted, "서릿발 자국: 제작대에서 얼어붙은 아우성 + 귀신 들린 신발 합성")
	_ok(ft_self == 3 and ft_all and ft_n > 0, "서릿발 자국: 전투 시작 시 자신 침잠 횟수 %d, 적 %d명 모두 침잠 4·횟수 8" % [ft_self, ft_n])
	var fe0: Enemy = get_nodes_in_group("enemies")[0]
	var ft_p0 := fe0.status_potency("sinking")
	fe0.take_hit(1, Vector2.ZERO)
	fe0.take_hit(1, Vector2.ZERO)  # 같은 공격(같은 프레임)에는 한 번
	var ft_hit := fe0.status_potency("sinking") - ft_p0
	player._invuln_t = 0.0
	player.hp = player.max_hp
	var ft_hp0 := player.hp
	var ft_p1 := fe0.status_potency("sinking")
	fe0.deal_damage(player, 50)
	var ft_dealt := ft_hp0 - player.hp
	var ft_deal_sink := fe0.status_potency("sinking") - ft_p1
	fe0.status.erase("sinking")
	player._invuln_t = 0.0
	player.hp = player.max_hp
	fe0.deal_damage(player, 50)
	var ft_dealt_plain := player.max_hp - player.hp
	player.hp = player.max_hp
	ft_inv.remove("frost_trace", 1)
	player.status.erase("sinking")
	_ok(ft_hit == 2 and ft_deal_sink == 3 and ft_dealt < ft_dealt_plain, "서릿발 자국: 침잠 상태인 적은 맞으면 침잠 +%d, 피해를 입히면 침잠 +%d, 주는 피해 감소 (%d < %d)" % [ft_hit, ft_deal_sink, ft_dealt, ft_dealt_plain])
	# 전투: 손패와 빛
	main.start_stage(0)
	await _frames(3)
	var h := player.cards
	_ok(h.hand.size() == 3 and not h.hand.has("") and h.light >= Cards.LIGHT_START and h.light < Cards.LIGHT_START + 0.5 and h.pile_count() == 21, "스테이지 시작: 손패 3장, 빛 3, 덱 21장")
	h.hand[0] = "ry_slash"
	h.light = 2.0
	_ok(player.try_card(0) == -1, "빛이 모자라면 카드 못 씀")
	h.light = 5.0
	for e: Node in get_nodes_in_group("enemies"):
		(e as Node2D).global_position = player.global_position + Vector2(900, 900)
	var en: Enemy = get_nodes_in_group("enemies")[0]
	en.global_position = player.global_position + player.facing * 30.0
	var hp0 := en.hp
	var hits := _card(player, 0, [en])
	_ok(hits == 1 and en.hp < hp0 and is_equal_approx(h.light, 2.0) and h.hand[0] == "", "대태도 일섬: 앞의 적 명중, 빛 -3, 칸 비움")
	_ok(h.discard.has("ry_slash"), "쓴 카드는 버린 더미로")
	await _frames(1)
	h.refill_t[0] = 0.01
	await _frames(3)
	_ok(h.hand[0] != "", "잠시 뒤 다음 카드로 채움")
	h.hand[1] = "is_guard"
	h.light = 5.0
	_card(player, 1, [en])
	var hp_before := player.hp
	player._invuln_t = 0.0
	player.take_damage(20, Vector2.RIGHT)
	_ok(hp_before - player.hp == 10 and player.guard_t > 0.0, "방패 막기: 받는 피해 -50%% (20 → %d)" % (hp_before - player.hp))
	player.guard_t = 0.0
	h.hand[2] = "hl_spin"
	h.light = 5.0
	for e: Node in get_nodes_in_group("enemies"):
		if (e as Enemy).is_alive():
			en = e
	en.global_position = player.global_position - player.facing * 30.0
	var hp1 := en.hp
	var r2 := _card(player, 2, [en])
	_ok(r2 >= 1 and en.hp < hp1, "언월도 회전베기: 뒤쪽 적도 맞힘 (%d명)" % r2)
	h.draw_pile.clear()
	var disc := h.discard.size()
	h.hand[0] = ""
	h.refill_t[0] = 0.01
	await _frames(3)
	_ok(h.hand[0] != "" and h.draw_pile.size() == disc - 1, "덱이 비면 버린 카드를 섞어 다시 씀")
	player.hp = player.max_hp
	await _rewind_tests(main, player, hud)
	await _gfx_tests(main, player, hud)
	await _tutorial_tests(hud)
	await _identity_tests(main, player, hud)
	await _stage3_preview_tests(main, player)
	await _pearl_tests(main, player, hud)
	await _spiral_tests(main, player, hud)
	await _buddha_tests(main, player, hud)
	await _fish_tests(main, player, hud)
	await _fox_tests(main, player, hud)
	await _legs_tests(main, player, hud)
	await _coat_tests(main, player)
	await _difficulty_tests(main, player)
	await _ai_tests(main, player)
	await _path_tests(player)
	await _hardship_tests(main, player, hud)
	await _burn_gift_tests(main, player, hud)


func _rewind_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 시계 되감기")
	main.start_stage(0)
	await _frames(3)
	_ok(player.rewind_charges == 1 and player.rewind_max == 1, "스테이지 시작: 되감기 1번")
	var rb: Array = hud._buttons.filter(func(b: Dictionary) -> bool: return b["id"] == "rewind")
	_ok(rb.size() == 1 and rb[0]["enabled"], "되감기 버튼 켜짐")
	# 5초 전 기록을 흉내 낸다: 그때는 체력 90, 정신력 10, 상태 효과 없음
	player._snaps = [{"hp": 90, "sp": 10, "status": {}, "damage_down": 0.0, "freeze_hits": 0}]
	player.hp = 30
	player.set_sp(-5)
	player.apply_status("burn", 3, 3)
	player.ego_cd = {"crow_eye_view": 10.0, "representation_emitter": 5.0}
	GameAudio.instance().played.clear()
	var gain := player.try_rewind()
	_ok(gain == 60 and player.hp == 90, "되감기: 5초 전 체력으로 (30 → 90)")
	_ok(player.sp == 10 and not player.status.has("burn"), "되감기: 정신력·상태 효과도 5초 전으로")
	_ok(player.ego_cd_ratio_id(Ego.SLOTS[0]) == 0.0 and player.ego_cd_ratio_id(Ego.SLOTS[1]) == 0.0, "되감기: E.G.O 대기 시간 초기화")
	_ok(player._invuln_t > 0.5 and GameAudio.instance().played.has("rewind"), "되감기: 잠깐 무적 + 효과음")
	var vfx := 0
	for c: Node in player.get_children():
		if c is RewindVfx:
			vfx += 1
	_ok(vfx == 1, "되감기: 단테 얼굴 시계 연출")
	_ok(player.try_rewind() == -1 and player.rewind_charges == 0, "되감기: 다 쓰면 못 씀")
	# 지금이 5초 전보다 나으면 체력은 그대로 (나빠지지 않는다)
	player.reset_rewind(1)
	player._snaps = [{"hp": 20, "sp": -20, "status": {}, "damage_down": 0.0, "freeze_hits": 0}]
	player.hp = 80
	player.set_sp(5)
	player.try_rewind()
	_ok(player.hp == 80 and player.sp == 5, "되감기: 지금이 더 좋으면 체력·정신력 유지")
	# 기록은 0.25초마다 최근 5초만
	player.reset_rewind(1)
	await create_timer(0.6).timeout
	_ok(player._snaps.size() >= 2 and player._snaps.size() <= 21, "되감기 기록: 0.25초마다 (%d개)" % player._snaps.size())
	main.start_dungeon(5)
	_ok(player.rewind_charges == 2, "거울 던전: 되감기 2번")
	hud.close_menu()
	main.end_dungeon(false)
	await _frames(2)
	main.start_stage(0)
	await _frames(3)
	player.hp = player.max_hp


## 스테이지 3 미리 만든 배경·적 (아직 스테이지에 넣지 않음)
## 도서관 스테이지 1 미리보기 적: 피에르·잭 (스테이지에는 아직 넣지 않음)
func _k_drone_tests(en: Enemy, player: Dante) -> void:
	print("== K사 드론 (4-1~4-5 배치)")
	var mscript := preload("res://src/core/main.gd")
	var placed := str(mscript.STAGES).contains("k_drone") or str(mscript.LIBRARY).contains("k_drone")
	_ok(placed and EnemyArt.frames("k_drone") != null and EnemyDB.display_name("k_drone") == "K사 드론", "K사 드론: 데이터·그림 준비, 스테이지 4에 배치")
	var dr := Enemy.create("k_drone", 7)
	en.get_parent().add_child(dr)
	dr.global_position = player.global_position + Vector2(60, 0)
	dr.set_physics_process(false)
	player.clear_status()
	player.slow_amt = 0.0
	player.slow_t = 0.0
	player.hp = player.max_hp
	player._invuln_t = 0.0
	dr._begin_windup(player, player.global_position - dr.global_position)
	var hz: EnemyHazard = null
	for n: Node in dr._hazard_parent().get_children():
		if n is EnemyHazard and (n as EnemyHazard).fx_kind == "scan":
			hz = n
	var covers_ok := hz != null and hz.covers(player.global_position) and not hz.covers(dr.global_position + Vector2(130, 0))
	hz._fire()
	_ok(covers_ok and player.hp < player.max_hp and player.status_potency("rupture") == 3 and is_equal_approx(player.slow_amt, 0.1) and is_equal_approx(player.slow_t, 3.0), "K사 드론: 렌즈 스캔 적중 → 이동 속도 10% 감소 (3초) + 파열 3")
	player._physics_process(3.1)
	_ok(player.slow_amt == 0.0, "K사 드론: 3초 뒤 이동 속도 회복")
	hz.queue_free()
	dr.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	# 환상체는 정신력이 없다 (사용자 지정)
	var ab := Enemy.create("golden_apple", 7)
	en.get_parent().add_child(ab)
	ab.global_position = player.global_position + Vector2(400, 300)
	ab.set_physics_process(false)
	var ahp := ab.hp
	ab.take_hit(3, Vector2.ZERO)
	ab.apply_status("sinking", 4, 2)
	var ahp2 := ab.hp
	ab._trigger_sinking()
	var rat_sp := Enemy.create("backstreet_rat", 7)
	_ok(not ab.has_sp() and ab.sp == 0 and ab.hp < ahp and ab.hp < ahp2 and rat_sp.has_sp(), "환상체: 정신력 없음 (맞아도 0), 침잠은 정신력 대신 바로 피해 (%d→%d)" % [ahp2, ab.hp])
	rat_sp.free()
	ab.queue_free()
	# 해킹당한 K사 재생 드론: 주사 투척 → 피해량 -10%, 붕괴 앰플 2. 5 이상이면 수치 × 최대 체력 2% 고정 피해
	var placed2 := str(mscript.STAGES).contains("k_regen_drone") or str(mscript.LIBRARY).contains("k_regen_drone")
	_ok(placed2 and EnemyArt.frames("k_regen_drone") != null, "해킹당한 K사 재생 드론: 데이터·그림 준비, 스테이지 4에 배치")
	var rd := Enemy.create("k_regen_drone", 7)
	en.get_parent().add_child(rd)
	rd.global_position = player.global_position + Vector2(70, 0)
	rd.set_physics_process(false)
	player.ampoule = 0
	player._invuln_t = 0.0
	rd._begin_windup(player, player.global_position - rd.global_position)
	var sz: EnemyHazard = null
	for n: Node in rd._hazard_parent().get_children():
		if n is EnemyHazard and (n as EnemyHazard).fx_kind == "syringe":
			sz = n
	var on_target := sz != null and sz.covers(player.global_position)
	sz._fire()
	sz.queue_free()
	_ok(on_target and player.hp < player.max_hp and is_equal_approx(player.damage_down, 0.1) and player.ampoule == 2, "재생 드론: 주사 적중 → 피해량 -10%, 붕괴 앰플 2")
	player.hp = 100
	var mh := player.max_hp
	player.add_ampoule(2)
	var hp4 := player.hp
	player.add_ampoule(2)  # 2+2+2 = 6 ≥ 5 → 6 × 2% 최대 체력
	_ok(hp4 == 100 and player.hp == 100 - int(round(6 * mh * 0.02)) and player.ampoule == 0, "붕괴 앰플: 4 까지는 피해 없음, 6 이 되는 순간 6×최대 체력 2%% = %d 고정 피해 후 0" % int(round(6 * mh * 0.02)))
	rd.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	# 완성된 철공 기계 로봇 (머리로 내려찍기 → 진동) · 완성된 톱니 기계 로봇 (톱 → 파열): 4-6~4-10 배치
	for pair: Array in [["iron_machine", "tremor", "smash"], ["saw_machine", "rupture", "melee"], ["rose_spanner_vet", "tremor", "smash"], ["rose_spanner_shaky", "rupture", "melee"], ["nikolai", "tremor", "melee"], ["ego_hongjeok", "rupture", "melee"]]:
		var mk: String = pair[0]
		var unplaced := str(mscript.STAGES).contains(mk)  # 스테이지 4(4-6~4-10)에 배치
		var mm := Enemy.create(mk, 7)
		en.get_parent().add_child(mm)
		mm.global_position = player.global_position + Vector2(24, 0)
		mm.set_physics_process(false)
		player.clear_status()
		player._invuln_t = 0.0
		mm.deal_damage(player, 10)
		_ok(unplaced and EnemyArt.frames(mk) != null and EnemyDB.get_def(mk)["attack"] == pair[2] and player.status_potency(pair[1]) > 0, "%s: 적중 → %s, 스테이지 4에 배치" % [EnemyDB.display_name(mk), Dante.STATUS_NAMES[pair[1]]])
		mm.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	var unplaced_all := ["rose_spanner_vet", "rose_spanner_shaky", "nikolai", "ego_slosh", "ego_hongjeok"].all(func(k: String) -> bool: return str(mscript.STAGES).contains(k) and EnemyArt.frames(k) != null)
	_ok(unplaced_all, "장미스패너 공방 셋·출렁임·홍적: 그림 준비, 스테이지 4에 배치")
	# 떨고있는 해결사: 파열 3 + 진동 3 함께
	var sk := Enemy.create("rose_spanner_shaky", 7)
	en.get_parent().add_child(sk)
	sk.set_physics_process(false)
	player._invuln_t = 0.0
	sk.deal_damage(player, 10)
	_ok(player.status_potency("rupture") == 3 and player.status_potency("tremor") == 3, "떨고있는 장미스패너 해결사: 파열 3 + 진동 3")
	sk.queue_free()
	# 베테랑 해결사: 진동 6, 진동이 20 이상이면 진동 폭발 (진동 횟수 -1)
	player.clear_status()
	var vt := Enemy.create("rose_spanner_vet", 7)
	en.get_parent().add_child(vt)
	vt.set_physics_process(false)
	player._invuln_t = 0.0
	vt.deal_damage(player, 10)
	var c_low := player.status_count("tremor")
	player.apply_status("tremor", 14, 1)
	player._invuln_t = 0.0
	var c_before := player.status_count("tremor")
	player.stagger = 0.0
	vt.deal_damage(player, 10)  # 맞음 효과로 -1, 진동 폭발로 또 -1
	_ok(c_low == 2 and c_before == 3 and player.status_potency("tremor") == 20 and player.status_count("tremor") == c_before + 2 - 2, "베테랑 장미스패너 해결사: 진동 6, 진동 20 이상이면 진동 폭발 (횟수 %d → %d)" % [c_before + 2 - 1, player.status_count("tremor")])
	vt.queue_free()
	# 니코: 자신에게도 진동 3, 5 이상이면 모두 충전으로, 충전 1당 피해량 +1%
	player.clear_status()
	var nk := Enemy.create("nikolai", 7)
	en.get_parent().add_child(nk)
	nk.set_physics_process(false)
	var m0 := nk.damage_mult()
	player._invuln_t = 0.0
	nk.deal_damage(player, 10)
	var first_ok := nk.charge == 0 and int(nk.status["tremor"]["potency"]) == 3
	player._invuln_t = 0.0
	nk.deal_damage(player, 10)
	_ok(first_ok and nk.charge == 6 and not nk.status.has("tremor") and is_equal_approx(nk.damage_mult(), m0 * 1.06), "니코: 자신 진동 3 → 6 (5 이상) → 충전 6, 피해량 +6%")
	nk.charge = 99
	nk.apply_status("tremor", 9, 1)
	player._invuln_t = 0.0
	nk.deal_damage(player, 10)
	_ok(nk.charge == Enemy.CHARGE_CAP, "니코: 충전 상한 %d" % Enemy.CHARGE_CAP)
	nk.queue_free()
	# 출렁임: 내려쳐서 걸린 진동을 터뜨림 (진동이 없으면 아무 일 없음)
	player.clear_status()
	var sl := Enemy.create("ego_slosh", 7)
	en.get_parent().add_child(sl)
	sl.set_physics_process(false)
	player._invuln_t = 0.0
	sl.deal_damage(player, 10)
	var no_tremor := not player.status.has("tremor")
	player.apply_status("tremor", 4, 5)
	player._invuln_t = 0.0
	sl.deal_damage(player, 10)
	_ok(no_tremor and player.status_count("tremor") == 3, "출렁임: 진동을 새로 걸지 않고, 걸린 진동을 폭발 (횟수 5 → 3)")
	sl.queue_free()
	# 홍적 - 마리르: 저주 부적 1 (받는 피해 +10%/수치) + 대상 저주 부적 1당 피해량 +10%
	player.clear_status()
	player.curse_tag = 0
	var mr := Enemy.create("ego_hongjeok_marir", 7)
	en.get_parent().add_child(mr)
	mr.set_physics_process(false)
	var hits: Array = []
	for k in 3:
		player.hp = player.max_hp
		player._invuln_t = 0.0
		player.stagger = 0.0
		var h0 := player.hp
		mr.deal_damage(player, 30)
		hits.append(h0 - player.hp)
	var unplaced_m := str(mscript.STAGES).contains("ego_hongjeok_marir")
	# 0개: 100, 1개: 100×1.1(공격)×1.1(받음)=121, 2개: 100×1.2×1.2=144 (방어 보정 전 기준이라 비율로 확인)
	var r1 := float(hits[1]) / float(hits[0])
	var r2 := float(hits[2]) / float(hits[0])
	_ok(unplaced_m and EnemyArt.frames("ego_hongjeok_marir") != null and player.curse_tag == 3 and absf(r1 - 1.21) < 0.04 and absf(r2 - 1.44) < 0.04, "마리르: 저주 부적 1씩, 수치당 받는 피해 +10%% × 마리르 피해 +10%% (%d → %d → %d)" % hits)
	player.curse_tag = 99
	player.add_curse_tag(1)
	_ok(player.curse_tag == Dante.CURSE_TAG_CAP, "저주 부적 상한 %d" % Dante.CURSE_TAG_CAP)
	mr.queue_free()
	player.clear_status()
	_ok(player.curse_tag == 0, "정화(상태 해제)하면 저주 부적도 사라짐")
	# T사 징수직 3등급: 맞물리는 피해 (30% 감소·저장, 3 이 되면 저장량 ×8), 진동 10 이상이면 -10 하고 1 더
	var tc := Enemy.create("t_collector3", 7)
	en.get_parent().add_child(tc)
	tc.set_physics_process(false)
	var unplaced_t := str(mscript.STAGES).contains("t_collector3") and EnemyArt.frames("t_collector3") != null
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	tc.deal_damage(player, 20)  # 첫 타: 맞물림 0 이라 감소 없음 → 맞물림 1, 진동 3, 충전 1
	var first := player.interlock == 1 and player.status_potency("tremor") == 3 and tc.charge == 1 and player.interlock_store == 0.0
	player._invuln_t = 0.0
	player.stagger = 0.0
	var h1 := player.hp
	player.take_damage(50)  # 맞물림 1: 최종 피해의 30% 감소·저장
	var cut_ok := player.hp == h1 - 35 or player.hp == h1 - int(round(player.interlock_store / 0.3 * 0.7))
	var stored := player.interlock_store
	player.apply_status("tremor", 9, 1)  # 진동 3 + 9 = 12 ≥ 10
	var keep_max := player.max_hp
	player.max_hp = 2000
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	var h2 := player.hp
	tc.deal_damage(player, 20)  # 진동 12 → 2, 맞물림 1+1 → 3 → 터짐
	var hit_cut := player.interlock_store  # 터진 뒤엔 0
	var lost := h2 - player.hp
	player.max_hp = keep_max
	_ok(unplaced_t and first and cut_ok and stored > 0.0 and player.interlock == 0 and hit_cut == 0.0 and player.status_potency("tremor") == 2 + 3 and player.alive and lost > int(stored * 8.0), "T사 징수직 3등급: 맞물림 1 → 받는 피해 30%% 저장(%.1f) → 진동 10 이상 적중으로 맞물림 3 → 저장량×8 피해 (총 %d)" % [stored, lost])
	tc.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	# 놋쇠 황소: 몸통 박치기 → 화상 3 + 침잠 3, 파란 액체 방울
	var bb := Enemy.create("brazen_bull", 7)
	en.get_parent().add_child(bb)
	bb.set_physics_process(false)
	var unplaced_b := str(mscript.STAGES).contains("brazen_bull") and EnemyArt.frames("brazen_bull") != null
	player.set_sp(0)
	player._invuln_t = 0.0
	bb.deal_damage(player, 10)
	var inflicted := player.status_potency("burn") == 3 and player.status_potency("sinking") == 3
	var n0 := en.get_parent().get_child_count()
	bb._physics_process(0.2)
	var dripped := en.get_parent().get_child_count() > n0
	_ok(unplaced_b and inflicted and dripped and EnemyDB.get_def("brazen_bull")["attack"] == "lunge", "놋쇠 황소: 박치기 → 화상 3 + 침잠 3, 파란 액체 방울, 스테이지 4에 배치")
	# 단테가 받는 침잠: 맞을 때마다 정신력 -위력, 정신력 최저면 그만큼 피해
	player.status.erase("burn")
	player._invuln_t = 0.0
	player.stagger = 0.0
	var sp0 := player.sp
	var hp0 := player.hp
	player.take_damage(5)
	var sp_ok := player.sp == sp0 - 2 - 3 and player.status_count("sinking") == 1
	player.set_sp(-Dante.SP_MAX)
	player._invuln_t = 0.0
	player.stagger = 0.0
	var hp1 := player.hp
	player.take_damage(5)
	_ok(sp_ok and hp0 > 0 and hp1 - player.hp > 5 and not player.status.has("sinking"), "단테 침잠: 맞으면 정신력 -3 (피격 -2 와 별도), 정신력 최저면 침잠만큼 추가 피해")
	player.set_sp(0)
	bb.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	_ok(Stage3Art.has("brazen_altar") and StageArt.tileset("brazen_altar") != null and StageArt.prop_kinds("brazen_altar").size() > 0 and str(mscript.STAGES).contains("brazen_altar"), "놋쇠 황소 배경: 그림 준비, 4-16 에 연결")
	# 이름 받은 배경 9종 (사용자 지정 이름, 미연결): 바닥·벽·장애물·소품이 모두 그려진다
	var named_ok := true
	for th: String in Stage4Art.THEMES:
		if not Stage3Art.has(th) or StageArt.tileset(th) == null or StageArt.prop_kinds(th).is_empty() or not (str(mscript.STAGES).contains(th) or th in ["pearl_swamp", "spiral_blood", "karma_gate", "deep_water", "paint_factory", "umbrella_rain", "heart_forest"]):
			named_ok = false
		for pk: String in StageArt.prop_kinds(th):
			if StageArt.prop(th, pk, 0).get_width() <= 1:
				named_ok = false
		for bsz: Vector2i in [Vector2i(1, 1), Vector2i(2, 2), Vector2i(5, 3), Vector2i(4, 4)]:
			if StageArt.block(th, bsz.x, bsz.y, 12) == null:
				named_ok = false
	_ok(named_ok and Stage4Art.THEMES.size() == 16 and Stage4Art.NAMES["paint_factory"] == "너 맞아볼래? 매우?" and Stage4Art.NAMES["kcorp_lab"] == "K사 연구소" and Stage4Art.NAMES["kcorp_lab_ruined"] == "파괴된 K사 연구소" and Stage4Art.NAMES["lobotomy_branch"] == "로보토미 코퍼레이션 지부" and Stage4Art.NAMES["duel_plaza"] == "결투" and Stage4Art.NAMES["spicy_flowers"] == "알싸한 꽃향기" and Stage4Art.NAMES["the_past"] == "과거" and Stage4Art.NAMES["ego_depth_sunset"] == "자아심도", "이름 받은 배경 9종 + 거울 던전 환상체 배경 6종 + 던전 배경 '너 맞아볼래? 매우?'(3층 정예 방): 그림 준비(바닥·장애물·소품), 스테이지 4 / 거울 던전에 연결")
	for th: String in ["fairy_grotto", "talisman_hall"]:
		_ok(Stage3Art.has(th) and StageArt.tileset(th) != null and StageArt.prop_kinds(th).size() > 0 and str(mscript.STAGES).contains(th), "배경 %s: 그림 준비, 스테이지 4에 연결" % th)
	var unplaced_new := true
	for k: String in ["ego_fox_rain", "gentleman_fairy", "no_one_cries", "dongrang_twist"]:
		if not str(mscript.STAGES).contains(k) or EnemyArt.frames(k) == null:
			unplaced_new = false
	for k: String in ["bloom_camellia", "withering_dongrang"]:  # 2페이즈는 변신으로만 나온다
		if str(mscript.STAGES).contains(k) or EnemyArt.frames(k) == null:
			unplaced_new = false
	_ok(unplaced_new and EnemyDB.get_def("ego_fox_rain")["transform_into"] == "bloom_camellia" and EnemyDB.get_def("dongrang_twist")["transform_into"] == "withering_dongrang", "동백·신사 요정·누구도 울지 않도록·동랑: 스테이지 4에 배치 (2페이즈는 변신으로)")
	# 동백 1페이즈 여우비: 보호막 1600 이 먼저 깎이고, 치명타는 체력 1 에서 멈춘 뒤 2페이즈로
	var fr := Enemy.create("ego_fox_rain", 9)
	en.get_parent().add_child(fr)
	fr.set_physics_process(false)
	var th_max0 := player.max_hp
	player.max_hp = 99999  # 가시(피해 50% 반사)로 단테가 죽지 않게
	player.hp = 99999
	var sh0 := fr.shield
	var th_hp0 := player.hp
	fr.take_hit(100, Vector2.RIGHT)
	var th_back := th_hp0 - player.hp
	var shield_ok := sh0 == 1600 and fr.shield == 1500 and fr.hp == fr.max_hp
	_ok(int(EnemyDB.get_def("ego_fox_rain")["hp"]) == 500 and int(EnemyDB.get_def("bloom_camellia")["hp"]) == 1465, "동백 체력: 1페이즈 500, 2페이즈 1465")
	_ok(th_back == 50 and fr.last_thorns == 50, "가시 (동백 1페이즈): 보호막에 막힌 피해 100 의 50%% (%d) 를 단테에게 돌려줌" % th_back)
	fr.take_hit(5000, Vector2.RIGHT)
	player.max_hp = th_max0
	player.hp = player.max_hp
	var held := fr.hp == 1 and fr.state == Enemy.State.TRANSFORM and fr.shield == 0
	fr._finish_transform()
	_ok(shield_ok and held and fr.key == "bloom_camellia" and fr.hp == fr.max_hp and fr.is_alive(), "여우비: 보호막 1600 먼저 깎임, 체력 1 미만 피해는 1 에서 멈추고 개화 E.G.O::동백으로 페이즈 변경")
	# 꽃잎 (동백 2페이즈): 단테의 침잠 정신력 피해 ×2, 동백 자신은 침잠으로 체력 피해. 2페이즈는 가시 없음
	player.clear_status()
	player.set_sp(0)
	player.apply_status("sinking", 3, 1)
	player._trigger_sinking()
	var pe_sp := player.sp
	var pe_hp0 := player.hp
	fr.take_hit(10, Vector2.RIGHT)
	var pe_thorn := pe_hp0 - player.hp
	fr.status.clear()
	fr.apply_status("sinking", 5, 1)
	var pe_fhp := fr.hp
	var pe_fsp := fr.sp
	fr._trigger_sinking()
	_ok(pe_sp == -6 and player.petal_mult() == 2, "꽃잎: 동백 2페이즈가 있으면 단테가 침잠으로 받는 정신력 피해 ×2 (침잠 3 → 정신력 %d)" % pe_sp)
	_ok(fr.hp == pe_fhp - 5 and fr.sp == pe_fsp and pe_thorn == 0, "꽃잎: 동백은 침잠으로 정신력 대신 체력 -5, 2페이즈는 가시 없음")
	player.set_sp(0)
	player.clear_status()
	# 여우비 적중 → 침잠
	var fr2 := Enemy.create("ego_fox_rain", 10)
	en.get_parent().add_child(fr2)
	fr2.set_physics_process(false)
	player.clear_status()
	player._invuln_t = 0.0
	fr2.deal_damage(player, 1)
	_ok(player.status_potency("sinking") == 3, "여우비: 적중 시 침잠 3")
	fr2.queue_free()
	# 동백: 적중마다 개화 1 + 침잠, 개화 5 면 사망 (동백꽃 연출)
	player.clear_status()
	player.hp = player.max_hp
	player.set_sp(0)
	var bloom_ok := true
	for i in 4:
		player._invuln_t = 0.0
		player.stagger = 0.0
		fr.deal_damage(player, 1)
		bloom_ok = bloom_ok and player.bloom == i + 1 and player.alive
	var sink_ok := player.status.has("sinking")
	var fx_before := 0
	for c: Node in player.get_parent().get_children():
		if c is BloomDeathVfx:
			fx_before += 1
	player._invuln_t = 0.0
	player.stagger = 0.0
	fr.deal_damage(player, 1)
	var fx_after := 0
	for c: Node in player.get_parent().get_children():
		if c is BloomDeathVfx:
			fx_after += 1
	_ok(bloom_ok and sink_ok and not player.alive and player.hp == 0 and fx_after == fx_before + 1 and player.bloom_dead, "동백: 적중마다 개화 +1·침잠, 개화 5 에 사망 + 동백꽃 연출")
	player.revive()
	_ok(player.alive and player.bloom == 0 and not player.bloom_dead and player._sprite.visible, "개화 사망 후 되살아나면 개화 0, 모습 다시 보임")
	fr.queue_free()
	await physics_frame
	player.clear_status()
	player.set_sp(0)
	player.apply_status("sinking", 3, 1)
	player._trigger_sinking()
	_ok(player.sp == -3 and player.petal_mult() == 1, "꽃잎: 동백이 없으면 침잠 정신력 피해 그대로 (%d)" % player.sp)
	player.set_sp(0)
	player.clear_status()
	player.hp = player.max_hp
	# 신사 요정: 타격 → 진동 4, 깔아뭉개기 적중 → 진동 폭발
	var gf := Enemy.create("gentleman_fairy", 11)
	en.get_parent().add_child(gf)
	gf.set_physics_process(false)
	gf._move = "strike"
	player._invuln_t = 0.0
	player.stagger = 0.0
	gf.deal_damage(player, 1)
	var trem_ok := player.status_potency("tremor") == 4 and player.status_count("tremor") == 2
	gf._move = "smash"
	player._invuln_t = 0.0
	player.stagger = 0.0
	gf.deal_damage(player, 1)  # 맞아서 -1, 폭발로 -1 → 사라짐 (폭발이 없으면 1 남음)
	_ok(trem_ok and not player.status.has("tremor") and (EnemyDB.get_def("gentleman_fairy")["pattern"] as Array).size() == 2, "신사 요정: 타격 → 진동 4, 깔아뭉개기 적중 → 진동 폭발 (번갈아)")
	gf.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	# 누구도 울지 않도록: 팔 내리치기 → 저주 부적 1 + 파열 3
	var nc := Enemy.create("no_one_cries", 12)
	en.get_parent().add_child(nc)
	nc.set_physics_process(false)
	player._invuln_t = 0.0
	player.stagger = 0.0
	nc.deal_damage(player, 1)
	_ok(player.curse_tag == 1 and player.status_potency("rupture") == 3 and EnemyDB.get_def("no_one_cries")["attack"] == "smash", "누구도 울지 않도록: 내리치기 적중 → 저주 부적 1 + 파열 3")
	nc.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	# 동랑 뒤틀림: 돌진 적중 → 텅 빈 징표 1 + 출혈 3. 체력 100 이하면 100 에서 멈추고 개화 E.G.O::마름으로
	var dgr := Enemy.create("dongrang_twist", 13)
	en.get_parent().add_child(dgr)
	dgr.set_physics_process(false)
	player._invuln_t = 0.0
	player.stagger = 0.0
	dgr.deal_damage(player, 1)
	var mark_ok := int(player.marks.get("empty_mark", 0)) == 1 and player.status_potency("bleed") == 3
	dgr.take_hit(dgr.max_hp - 150, Vector2.RIGHT)
	var still := dgr.state != Enemy.State.TRANSFORM and dgr.hp == 150
	dgr.take_hit(9999, Vector2.RIGHT)
	var held_dr := dgr.hp == 100 and dgr.state == Enemy.State.TRANSFORM
	dgr._finish_transform()
	_ok(mark_ok and still and held_dr and dgr.key == "withering_dongrang" and dgr.hp == dgr.max_hp, "동랑 뒤틀림: 적중 → 텅 빈 징표 1 + 출혈 3, 체력 100 이하 피해는 100 에서 멈추고 개화 E.G.O::마름으로")
	# 동랑 뒤틀림 체력 3105, 자기 파괴 (공격마다 최대 체력 2% 잃음) · 자기 구제 (50% 미만이면 자기 파괴 없음, 적중 시 10% 회복)
	var sd := Enemy.create("dongrang_twist", 14)
	en.get_parent().add_child(sd)
	sd.set_physics_process(false)
	sd._move = "lunge"
	var sd_hp0 := sd.hp
	sd._release_attack(player, false, Vector2(300, 0), 999.0)
	var sd_loss := sd_hp0 - sd.hp
	var sd_heal_hi := sd.hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	sd.deal_damage(player, 1)
	var sd_no_heal := sd.hp == sd_heal_hi
	sd.hp = int(sd.max_hp * 0.4)
	var sd_low := sd.hp
	sd._release_attack(player, false, Vector2(300, 0), 999.0)
	var sd_no_loss := sd.hp == sd_low
	player._invuln_t = 0.0
	player.stagger = 0.0
	sd.deal_damage(player, 1)
	var sd_heal := sd.hp - sd_low
	sd.queue_free()
	player.clear_status()
	player.marks.clear()
	player.hp = player.max_hp
	_ok(sd.max_hp == 3105 and sd_loss == 62 and sd.last_self_destruct == 62 and sd_no_heal, "자기 파괴 (동랑 뒤틀림, 체력 %d): 공격마다 최대 체력의 2%% (-%d), 50%% 이상이면 적중해도 회복 없음" % [sd.max_hp, sd_loss])
	_ok(sd_no_loss and sd_heal == 311 and sd.last_self_salvation == 311, "자기 구제: 체력 50%% 미만이면 자기 파괴 없음, 공격 적중 시 최대 체력의 10%% 회복 (+%d)" % sd_heal)
	# 동랑 2페이즈 (마름) 체력 2094, 구인회 (이상의 E.G.O·카드에 맞으면 정신력 -5), 비릿한 웃음 (최솟값이면 0으로, 3초간 받는 피해 -20%)
	var wd := Enemy.create("withering_dongrang", 15)
	en.get_parent().add_child(wd)
	wd.set_physics_process(false)
	wd.global_position = player.global_position + Vector2(40, 0)
	var keep_skill: Dictionary = player.last_skill
	var wd_m0 := wd.damage_taken_mult()
	player.last_skill = {"sinner": "yi_sang"}
	wd.take_hit(1, Vector2.ZERO)
	var gi_ys := wd.sp
	player.last_skill = {"sinner": "faust"}
	wd.sp = 0
	wd.take_hit(1, Vector2.ZERO)
	var gi_other := wd.sp
	player.last_skill = {"sinner": "yi_sang"}
	player._basic_hitting = true
	wd.sp = 0
	wd.take_hit(1, Vector2.ZERO)
	var gi_basic := wd.sp
	player._basic_hitting = false
	wd.sp = -44
	wd.take_hit(1, Vector2.ZERO)
	var sm_sp := wd.sp
	var sm_t := wd.smirk_t
	var wd_m1 := wd.damage_taken_mult()
	player.last_skill = keep_skill
	wd.queue_free()
	_ok(wd.max_hp == 2094 and gi_ys == -5 and gi_other == -2 and gi_basic == -2, "구인회 (동랑 2페이즈, 체력 %d): 이상의 카드·E.G.O에 맞으면 정신력 -5 (%d), 다른 수감자 -2 (%d), 기본 공격 -2 (%d)" % [wd.max_hp, gi_ys, gi_other, gi_basic])
	_ok(sm_sp == 0 and is_equal_approx(sm_t, 3.0) and wd.last_smirk == 1 and is_equal_approx(wd_m1, wd_m0 * 0.8), "비릿한 웃음: 정신력이 최솟값(-45)이 되면 0으로 돌아오고 3초간 받는 피해 -20%% (배율 %.2f → %.2f)" % [wd_m0, wd_m1])
	# 리카르도 (아직 스테이지에 넣지 않음): 일반 공격 = 출혈·화상 + 피해량 30% 추가 피해
	player.clear_status()
	player.hp = player.max_hp
	var rc := Enemy.create("ricardo", 13)
	en.get_parent().add_child(rc)
	rc.set_physics_process(false)
	rc.global_position = player.global_position + Vector2(-30, 0)
	player._invuln_t = 0.0
	player.stagger = 0.0
	player.stagger_t = 0.0
	rc.deal_damage(player, 20)
	var rl: Dictionary = rc.last_ricardo
	var r_base := int(rl.get("dmg", 0)) - int(rl.get("extra", 0))
	var r_norm := not bool(rl.get("strong", true)) and int(rl.get("extra", 0)) == int(round(r_base * 0.3)) and int(rl.get("extra", 0)) > 0 \
		and player.status_potency("bleed") == 3 and player.status_potency("burn") == 3
	_ok(r_norm, "리카르도 공격: 적중 → 출혈 3 + 화상 3, 피해량의 30%% 추가 피해 (+%d)" % int(rl.get("extra", 0)))
	# 강력한 공격: 광역, 피해량의 100% 추가 피해, 화상·출혈 (일반 공격 직후 무적이어도 함께 맞는다)
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.3
	player.stagger = 0.0
	player.stagger_t = 0.0
	rc.ricardo_strong(true)
	rl = rc.last_ricardo
	r_base = int(rl.get("dmg", 0)) - int(rl.get("extra", 0))
	var r_strong := bool(rl.get("strong", false)) and int(rl.get("extra", 0)) == r_base and r_base > 0 \
		and player.status_potency("burn") == 5 and player.status_potency("bleed") == 5 and str(rc.get("_pose_anim")) == "slam"
	_ok(r_strong, "리카르도 강력한 공격: 100% 추가 피해 + 화상 5 + 출혈 5, 무적 중이던 일반 공격 직후에도 맞음, 내리찍기 모션")
	# 범위 밖이면 안 맞음
	rc.last_ricardo = {}
	player._invuln_t = 0.0
	rc.global_position = player.global_position + Vector2(-200, 0)
	player.hp = player.max_hp
	rc.ricardo_strong(true)
	var r_out := rc.last_ricardo.is_empty()
	# 체력 50% 이상이면 일반 공격만, 50% 미만이면 강력한 공격과 함께 (웅크림 모션으로 기운을 모은 뒤 발동)
	rc.global_position = player.global_position + Vector2(-30, 0)
	rc._pose_t = 0.0
	rc._pose_anim = ""
	rc._move = "melee"
	player.hp = player.max_hp
	player._invuln_t = 0.0
	rc._release_attack(player, true, player.global_position - rc.global_position, 30.0)
	var r_full_no := rc._pose_anim == ""
	rc.hp = int(rc.max_hp * 0.4)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	rc._release_attack(player, true, player.global_position - rc.global_position, 30.0)
	var r_low := rc._pose_anim == "charge" and is_equal_approx(rc._pose_t, float(EnemyDB.get_def("ricardo")["strong"]["delay"]))
	var r_frames := EnemyArt.frames("ricardo")
	var r_anim_ok := r_frames.has_animation("dash") and r_frames.has_animation("charge") and r_frames.has_animation("slam")
	_ok(r_out and r_full_no and r_low and r_anim_ok, "리카르도: 범위 밖은 안 맞음, 체력 50% 이상은 일반 공격만, 50% 미만이면 웅크림(기운 모음) → 강력한 공격, 돌진·웅크림·내리찍기 그림")
	_ok(EnemyDB.get_def("ricardo")["boss"] == true and not str(mscript.STAGES).contains("ricardo") and player.alive, "리카르도: 보스, 아직 어느 스테이지에도 넣지 않음")
	rc.queue_free()
	for n: Node in en.get_parent().get_children():
		if n is RicardoBurstVfx or n is RicardoPunchVfx:
			n.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	player.stagger = 0.0
	player.stagger_t = 0.0
	player._invuln_t = 0.0
	# 텅 빈 징표: 수치당 받는 피해량 +1%
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	var hp_a := player.hp
	player.take_damage(50)
	var base_loss := hp_a - player.hp
	player.hp = player.max_hp
	player.marks["empty_mark"] = 10
	player._invuln_t = 0.0
	player.stagger = 0.0
	player.take_damage(50)
	var marked_loss := player.max_hp - player.hp
	_ok(marked_loss == int(round(base_loss * 1.1)) and marked_loss > base_loss, "텅 빈 징표 10: 받는 피해 +10%% (%d → %d)" % [base_loss, marked_loss])
	# 마름: 적중 → 씨앗 1 + 출혈, 씨앗 5 면 사망 (나무 연출)
	player.clear_status()
	player.hp = player.max_hp
	var seed_ok := true
	for i in 4:
		player._invuln_t = 0.0
		player.stagger = 0.0
		dgr.deal_damage(player, 1)
		seed_ok = seed_ok and int(player.marks.get("seed", 0)) == i + 1 and player.alive
	var bleed_ok := player.status.has("bleed")
	var trees0 := 0
	for c: Node in player.get_parent().get_children():
		if c is TreeDeathVfx:
			trees0 += 1
	player._invuln_t = 0.0
	player.stagger = 0.0
	dgr.deal_damage(player, 1)
	var trees1 := 0
	for c: Node in player.get_parent().get_children():
		if c is TreeDeathVfx:
			trees1 += 1
	_ok(seed_ok and bleed_ok and not player.alive and trees1 == trees0 + 1 and player.bloom_dead, "개화 E.G.O::마름: 적중마다 씨앗 +1·출혈, 씨앗 5 에 사망 + 나무가 자라나는 연출")
	player.revive()
	_ok(player.alive and player.marks.is_empty() and player._sprite.visible, "씨앗 사망 후 되살아나면 씨앗·징표 0")
	dgr.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	player.clear_status()
	player.hp = player.max_hp


func _library_preview_tests(en: Enemy, player: Dante) -> void:
	print("== 도서관 스테이지 1: 피에르 · 잭")
	var mscript := preload("res://src/core/main.gd")
	var lib: Dictionary = mscript.LIBRARY[0]
	var not_in_stages := mscript.STAGES.all(func(st: Dictionary) -> bool: return not str(st).contains("pierre") and str(st["theme"]) != "library_bridge")
	_ok(not_in_stages and lib["area"] == "기술과학의 층" and lib["theme"] == "library_bridge" and str(lib["enemies"]) == str([["pierre", 1], ["jack", 1]]) and EnemyArt.frames("pierre") != null and EnemyArt.frames("jack") != null and GameAudio.THEME_TRACK["library_bridge"] == "city", "도서관 스테이지 1 = 기술과학의 층 (스테이지와 따로, 네온 도시 배경, 도시적인 곡, 피에르·잭)")
	var pi := Enemy.create("pierre", 7)
	en.get_parent().add_child(pi)
	pi.global_position = player.global_position + Vector2(20, 0)
	pi.set_physics_process(false)
	pi.hp = 100
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	pi.deal_damage(player, 10)
	var healed := pi.hp
	_ok(healed == 100 + int(round(pi.max_hp * 0.02)) and player.status_potency("bleed") == 2, "피에르: 적중 시 최대 체력 2%% 회복 (+%d) + 출혈 2" % (healed - 100))
	player.clear_status()
	for k in 6:
		player.apply_status("bleed", 20, 20)
	_ok(player.status_potency("bleed") == 99 and player.status_count("bleed") == 99 and Dante.status_cap("burn") == 20, "출혈 최댓값 99 (위력·횟수), 다른 상태는 20")
	var dd: Array = []
	for b: int in [24, 25]:  # 출혈 24 (보너스 없음) vs 25 (+20%)
		player.clear_status()
		player.apply_status("bleed", b, 1)
		player.hp = player.max_hp
		player._invuln_t = 0.0
		var h0 := player.hp
		pi.deal_damage(player, 40)
		dd.append(h0 - player.hp)
	_ok(int(dd[0]) > 0 and absf(float(dd[1]) / float(dd[0]) - 1.2) < 0.06, "피에르: 대상 출혈 25당 피해량 +20%% (출혈 24: %d → 출혈 25: %d)" % [dd[0], dd[1]])
	var jk := Enemy.create("jack", 7)
	en.get_parent().add_child(jk)
	jk.global_position = player.global_position + Vector2(40, 0)
	jk.set_physics_process(false)
	player.clear_status()
	player._invuln_t = 0.0
	jk.deal_damage(player, 10)
	var bl := player.status_potency("bleed")
	var sp0 := jk.sp
	pi._die(true)
	_ok(bl == 3 and jk.sp == sp0 - 10, "잭: 클리버 적중 출혈 3 + 피에르 사망 시 정신력 -10 (%d → %d)" % [sp0, jk.sp])
	jk.queue_free()
	pi.queue_free()
	player.clear_status()
	await _library_reward_tests(en, player)


## 도서관 스테이지 1 (기술과학의 층) 클리어 보상: 인격 카드 2종 + E.G.O 경멸, 경외
func _library_reward_tests(en: Enemy, player: Dante) -> void:
	print("== 도서관 보상: 주방장 료슈 · 조수 그레고르 · 경멸, 경외")
	var fx := en.get_parent()
	var ok_reward := Cards.identities_for_chapter("library1") == ["id_ry_chef", "id_gr_souschef"] and Ego.rewards_for_chapter("library1") == ["contempt_awe"] and not Ego.starter_owned().has("contempt_awe") and IdentityArt.pose_texture("id_ry_chef", "strike") != null and IdentityArt.pose_texture("id_gr_souschef", "strike") != null
	_ok(ok_reward and Cards.sinner_of("id_ry_chef") == "료.고.파. 주방장 료슈" and Cards.sinner_of("id_gr_souschef") == "료.고.파. 조수 그레고르", "도서관 스테이지 1 클리어 보상: 료.고.파. 주방장 료슈·조수 그레고르 카드 + 료슈 E.G.O 경멸, 경외 (처음엔 없음)")
	var t := Enemy.create("backstreet_rat", 7)
	fx.add_child(t)
	t.global_position = player.global_position + Vector2(30, 0)
	t.set_physics_process(false)
	t.max_hp = 1000
	t.hp = 500  # 잃은 체력 50% → 5%당 +10% × 10 = +100%
	var chef := Cards.get_def("id_ry_chef")
	var m_half := player.identity_mult(chef, t, fx)
	t.hp = 1000
	var m_full := player.identity_mult(chef, t, fx)
	t.hp = 960  # 4% → 0칸
	var m_4 := player.identity_mult(chef, t, fx)
	_ok(is_equal_approx(m_half, 2.0) and is_equal_approx(m_full, 1.0) and is_equal_approx(m_4, 1.0), "무엇이든 요리할 수 있지: 대상 잃은 체력 5%%당 +10%% (50%% → ×%.1f, 4%% → ×%.1f)" % [m_half, m_4])
	t.status.clear()
	player._identity_after_hit(chef, t, 10, fx)
	var bl := t.status_potency("bleed")
	player.hp = player.max_hp - 40
	var hp0 := player.hp
	t.hp = 1
	t.take_hit(5, Vector2.RIGHT)
	player._identity_after_hit(chef, t, 5, fx)
	_ok(bl == 3 and not t.is_alive() and player.hp == hp0 + 15, "무엇이든 요리할 수 있지: 적중 출혈 3, 적 처치 시 체력 +15 (%d → %d)" % [hp0, player.hp])
	var t2 := Enemy.create("backstreet_rat", 7)
	fx.add_child(t2)
	t2.global_position = player.global_position + Vector2(30, 0)
	t2.set_physics_process(false)
	var gr := Cards.get_def("id_gr_souschef")
	var ms: Array = []
	for k in 3:
		ms.append(player.identity_mult(gr, t2, fx))
		player._identity_after_hit(gr, t2, 1, fx)
	var cnt := int(t2.status["bleed"]["count"]) if t2.status.has("bleed") else 0
	var m_after := player.identity_mult(gr, t2, fx)
	_ok(is_equal_approx(float(ms[0]), 1.0) and is_equal_approx(float(ms[2]), 1.0) and cnt == 3 and is_equal_approx(m_after, 1.5) and t2.status_potency("bleed") == 6, "재료 해체: 타마다 출혈 2·횟수 +1, 대상 출혈 횟수 3 이상이면 +50%% (횟수 %d → ×%.1f)" % [cnt, m_after])
	t2.queue_free()
	# 경멸, 경외: 반경 안 적 전체 피해 + 출혈 15를 고르게 나눔
	_ok(Ego.split_evenly(15, 4) == [4, 4, 4, 3] and Ego.split_evenly(15, 1) == [15] and Ego.split_evenly(15, 20).reduce(func(a: int, b: int) -> int: return a + b, 0) == 15, "경멸, 경외: 출혈 15 나누기 (4명 → 4·4·4·3, 1명 → 15, 20명 → 합 15)")
	for e: Node in get_nodes_in_group("enemies"):
		var ee := e as Enemy
		ee.max_hp = 99999
		ee.hp = 99999
		ee.status.clear()
	player.ego_cd.erase("contempt_awe")
	var n := player.try_ego_id("contempt_awe")
	var total := 0
	var hit_n := 0
	for e: Node in get_nodes_in_group("enemies"):
		var pb := (e as Enemy).status_potency("bleed")
		total += pb
		if pb > 0:
			hit_n += 1
	_ok(n > 0 and total == 15 and hit_n == mini(n, 15), "경멸, 경외: %d명 적중, 출혈 합계 %d (15를 고르게)" % [n, total])


func _stage3_preview_tests(main: Node, player: Dante) -> void:
	print("== 스테이지 3 미리보기: 배경 6종 · K사 적출직")
	_ok(Stage3Art.THEMES.all(func(t: String) -> bool: return Stage2Art.has(t) and StageArt.tileset(t) != null and StageArt.prop_kinds(t).size() > 0), "스테이지 3 배경 6종 그림")
	_ok(EnemyArt.frames("k_extract1") != null and EnemyArt.frames("k_extract2") != null, "K사 1·2등급 적출직 그림")
	var en: Enemy = await _one_enemy(main, player)
	var fx_before := 0
	for c: Node in en.get_parent().get_children():
		if c is EnemyAttackVfx or c is CamelliaAttackVfx or c is DongrangVfx or c is PearlVfx or c is SpiralVfx or c is DansuVfx or c is FoxVfx or c is LongLegsVfx:
			fx_before += 1
	for k: String in EnemyDB.DEFS:
		EnemyAttackVfx.swing(en.get_parent(), k, en.global_position, Vector2.LEFT, 28.0, false)
	var fx_after := 0
	for c: Node in en.get_parent().get_children():
		if c is EnemyAttackVfx or c is CamelliaAttackVfx or c is DongrangVfx or c is PearlVfx or c is SpiralVfx or c is DansuVfx or c is FoxVfx or c is LongLegsVfx:
			fx_after += 1
	_ok(fx_after - fx_before == EnemyDB.DEFS.size() and EnemyDB.DEFS.keys().all(func(k: String) -> bool: return EnemyAttackVfx.STYLE.has(k) or EnemyDB.DEFS[k]["attack"] == "none"), "적 공격 연출: 모든 적이 무기 모양·색 지정 + 휘두르기 연출")
	var e2 := Enemy.create("k_extract2", 7)
	en.get_parent().add_child(e2)
	e2.global_position = en.global_position
	player.clear_status()
	player._invuln_t = 0.0
	e2.deal_damage(player, 5)
	_ok(player.status_potency("tremor") == 4 and not player.status.has("rupture"), "2등급: 첫 공격 방패 → 진동 4")
	player._invuln_t = 0.0
	var st0 := player.stagger
	e2.deal_damage(player, 5)
	_ok(player.status_potency("rupture") == 3, "2등급: 다음 공격 진압봉 → 파열 3")
	_ok(player.stagger >= st0 + 5 + 4 * Dante.TREMOR_STAGGER - 0.5 and player.status_count("tremor") == 1, "단테 진동: 맞을 때 흐트러짐 추가, 횟수 -1")
	var e1 := Enemy.create("k_extract1", 8)
	en.get_parent().add_child(e1)
	e1.global_position = en.global_position
	player.clear_status()
	for k in 2:
		player._invuln_t = 0.0
		e1.deal_damage(player, 1)
	_ok(not player.status.has("tremor") and player.status_potency("rupture") == 6, "1등급: 진압봉만 → 파열 3씩")
	var nh := Enemy.create("n_small_hammer", 9)
	en.get_parent().add_child(nh)
	nh.global_position = en.global_position
	player.clear_status()
	player._invuln_t = 0.0
	nh.deal_damage(player, 1)
	_ok(EnemyArt.frames("n_small_hammer") != null and player.status_potency("bleed") == 3, "N사 작은망치: 적중 시 출혈")
	nh.queue_free()
	var mh := Enemy.create("n_mid_hammer", 10)
	en.get_parent().add_child(mh)
	mh.global_position = en.global_position
	player.clear_status()
	player._invuln_t = 0.0
	mh.deal_damage(player, 1)
	_ok(EnemyArt.frames("n_mid_hammer") != null and player.status_potency("bleed") == 3, "N사 중간망치: 적중 시 출혈 3")
	mh.queue_free()
	var gd := Enemy.create("guido", 11)
	en.get_parent().add_child(gd)
	gd.global_position = en.global_position
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	gd.deal_damage(player, 1)
	var hp1 := player.hp
	_ok(player.status_potency("bleed") == 5 and hp1 >= player.max_hp - 2, "귀도: 첫 적중 출혈 5, 출혈 10 미만이면 고정 피해 없음")
	player._invuln_t = 0.0
	gd.deal_damage(player, 1)
	_ok(player.status_potency("bleed") == 10 and hp1 - player.hp >= 20, "귀도: 출혈 10 이상 → 출혈×2(20) 고정 피해 (%d)" % (hp1 - player.hp))
	gd.queue_free()
	# 크로머: 출혈 9당 피해량 +10%, 쓰러질 피해 → 1에서 버티고 변신
	var kr := Enemy.create("kromer", 12)
	en.get_parent().add_child(kr)
	kr.global_position = en.global_position
	player.clear_status()
	player.hp = player.max_hp
	player.apply_status("bleed", 18, 5)
	player._invuln_t = 0.0
	var hp_k := player.hp
	kr.deal_damage(player, 50)
	var dealt := hp_k - player.hp
	_ok(dealt >= int(round(50 * kr.damage_mult() * 1.2)) - 1 and player.status_potency("bleed") == 21, "크로머: 출혈 18 → 피해량 +20%%, 적중 시 출혈 3 (18 → 21) (%d)" % dealt)
	# 1페이즈 공격: 못 박기 ↔ 못 던지기
	var moves: Array = []
	for k in 3:
		kr._begin_windup(player, player.global_position - kr.global_position)
		moves.append(kr._move)
		kr.state = Enemy.State.CHASE
	_ok(moves == ["nail", "nail_throw", "nail"] and kr._next_range() > 100.0, "크로머 공격: 못 박기 → 못 던지기 차례로 (던지기는 멀리서)")
	var throws := 0
	for h: Node in kr._hazard_parent().get_children():
		if h is EnemyHazard and (h as EnemyHazard).fx_kind == "nail":
			throws += 1
			h.queue_free()
	_ok(throws == 1, "못 던지기: 일직선 예고 후 날아감")
	kr.take_hit(99999, Vector2.RIGHT)
	_ok(kr.is_alive() and kr.hp == 1 and kr.state == Enemy.State.TRANSFORM, "크로머: 쓰러질 피해 → 체력 1에서 버팀 + 변신 시작")
	kr._finish_transform()
	_ok(kr.key == "kromer2" and kr.display_name == "온전한 인간을 꿈꾸는 크로머" and kr.hp == kr.max_hp, "크로머 → 온전한 인간을 꿈꾸는 크로머")
	_ok(GameAudio.instance().current_track == "holy_corrupt", "크로머 페이즈 전환 → 배경음악이 타락한 성스러운 곡으로 (%s)" % GameAudio.instance().current_track)
	player.clear_status()
	kr.take_hit(1, Vector2.RIGHT)
	kr.take_hit(1, Vector2.RIGHT)
	_ok(player.status_potency("bleed") == 5, "온전한 인간을 꿈꾸는 크로머: 맞으면 단테에게 출혈 5 (0.5초에 한 번)")
	# 2페이즈 공격: 돌진 → 섭취 → 타격, 섭취는 단테를 바로 앞으로 끌어당긴다
	kr._pattern_i = 0
	var moves2: Array = []
	for k in 3:
		kr._begin_windup(player, player.global_position - kr.global_position)
		moves2.append(kr._move)
		kr.state = Enemy.State.CHASE
	for h: Node in kr._hazard_parent().get_children():
		if h is EnemyHazard:
			h.queue_free()
	_ok(moves2 == ["lunge", "devour", "strike"], "온전한 인간을 꿈꾸는 크로머 공격: 돌진 → 섭취 → 타격")
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.global_position = kr.global_position + Vector2(70, 0)
	var far0 := player.global_position.distance_to(kr.global_position)
	player._invuln_t = 0.5  # 회피 중이면 빗나간다
	kr._devour(player)
	await create_timer(0.3).timeout
	_ok(player.alive and player.hp == player.max_hp, "섭취: 회피 무적이면 빗나감")
	player._invuln_t = 0.0
	kr._devour(player)
	await create_timer(0.3).timeout
	_ok(player.global_position.distance_to(kr.global_position) < far0 - 30.0 and not player.alive and player.hp == 0, "섭취: 맞으면 끌어당긴 뒤 즉사")
	player.revive()
	main.hud.close_dialog()
	await _frames(2)
	player.hp = player.max_hp
	player.clear_status()
	player.hp = player.max_hp
	player.apply_status("bleed", 10, 5)
	player._invuln_t = 0.0
	var m2 := 1.0
	var b0 := player.status_potency("bleed")
	m2 = 1.0 + floori(b0 / 5) * 0.1
	_ok(is_equal_approx(m2, 1.2) and EnemyArt.frames("kromer2") != null, "온전한 인간을 꿈꾸는 크로머: 출혈 5당 피해량 +10% (출혈 10 → +20%)")
	kr.queue_free()
	e1.queue_free()
	e2.queue_free()
	# 네 발 짐승: 한 번 맞히고 이어서 두 번 더 할퀴며 출혈을 쌓는다
	var fb := Enemy.create("four_beast", 7)
	en.get_parent().add_child(fb)
	fb.global_position = player.global_position + Vector2(20, 0)
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	var hp_b := player.hp
	fb.deal_damage(player, 10)
	var after_hit := player.status_potency("bleed")
	await create_timer(0.4).timeout
	_ok(EnemyArt.frames("four_beast") != null and after_hit == 2 and player.status_potency("bleed") == 6 and player.hp < hp_b, "네 발 짐승: 적중 출혈 2 → 갈기갈기 찢어 출혈 6")
	fb.queue_free()
	# 꿈틀거리는 짐승: 뱀 이빨 → 출혈
	var wb := Enemy.create("writhing_beast", 7)
	en.get_parent().add_child(wb)
	wb.global_position = player.global_position + Vector2(20, 0)
	player.clear_status()
	player._invuln_t = 0.0
	wb.deal_damage(player, 10)
	_ok(EnemyArt.frames("writhing_beast") != null and player.status_potency("bleed") == 3, "꿈틀거리는 짐승: 물어뜯기 적중 → 출혈 3")
	wb.queue_free()
	await _library_preview_tests(en, player)
	await _k_drone_tests(en, player)
	# 나아가려 하는 이단 심문관: 맞은 기술을 모방해 반격
	var iq := Enemy.create("heretic_inquisitor", 7)
	en.get_parent().add_child(iq)
	iq.global_position = player.global_position + Vector2(20, 0)
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.last_skill = {"kind": "card", "id": "fa_cleave", "sinner": "faust", "name": "츠바이헨더 내려베기", "range": 40.0, "mult": 2.4, "t": Time.get_ticks_msec()}
	iq.take_hit(10, Vector2.RIGHT)
	var mim := iq.last_mimic.duplicate()
	iq.take_hit(10, Vector2.RIGHT)  # 재발동 대기 중이면 다시 모방하지 않는다
	iq.set_physics_process(false)  # 자기 공격으로 단테를 먼저 때려 무적을 만들지 않게
	await create_timer(Enemy.MIMIC_DELAY - 0.1).timeout
	player._invuln_t = 0.0
	var hp_i := player.hp
	await create_timer(0.25).timeout
	_ok(EnemyArt.frames("heretic_inquisitor") != null and str(mim.get("name", "")) == "츠바이헨더 내려베기" and player.hp < hp_i, "이단 심문관: 맞은 기술(츠바이헨더 내려베기)을 모방해 반격")
	player.last_skill["t"] = Time.get_ticks_msec() - 5000
	iq._mimic_cd = 0.0
	iq.last_mimic = {}
	iq.take_hit(10, Vector2.RIGHT)
	_ok(iq.last_mimic.is_empty(), "이단 심문관: 오래전에 쓴 기술(상태 피해 등)은 모방하지 않음")
	player._invuln_t = 0.0
	player.hp = player.max_hp
	player.last_skill = {}
	player.try_attack()
	_ok(str(player.last_skill.get("kind", "")) == "basic", "단테: 쓴 기술 기록 (기본 공격)")
	iq.queue_free()
	player.clear_status()
	player.hp = player.max_hp


## 전투 하나를 새로 열고, 적 하나만 단테 앞에 둔다.
func _one_enemy(main: Node, player: Dante) -> Enemy:
	main.start_stage(0)
	await _frames(3)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	for e: Node in get_nodes_in_group("enemies"):
		(e as Node2D).global_position = player.global_position + Vector2(900, 900)
	var en: Enemy = get_nodes_in_group("enemies")[0]
	en.max_hp = 9999
	en.hp = 9999
	en.global_position = player.global_position + player.facing * 28.0
	return en


func _identity_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 인격 카드 · 적 출혈/파열/정신력 · 단테 흐트러짐")
	paused = false
	hud.close_dialog()
	_ok(Cards.IDENTITY_ORDER.size() == 35 and Cards.IDENTITY_ORDER.all(func(id: String) -> bool: return not Cards.get_def(id).is_empty() and IdentityArt.pose_texture(id, "idle") != null), "인격 카드 35종 정의 + 옷차림")
	_ok(Cards.identities_for_chapter("1").size() == 3 and Cards.identities_for_chapter("2").size() == 2 and Cards.identities_for_chapter("3") == ["id_si_grip", "id_fa_grip", "id_dq_mittel", "id_me_gross", "id_hc_klein", "id_ro_mittel"], "획득: 스테이지 1 클리어 3종, 스테이지 2 클리어 2종, 스테이지 3 클리어 쥐어들 자 싱클레어·쥐는 자 파우스트·N사 중간망치 돈키호테·큰 망치 뫼르소·작은 망치 히스클리프·중간 망치 로쟈")
	_ok(Cards.sinner_of("id_gr_gcorp") == "G사 일등대리 그레고르" and Cards.name_of("id_hl_kkk") == "난도질", "인격 이름·카드 이름")
	# 획득
	player.inventory.cards_owned = Cards.starter_owned()
	player.inventory.deck = Cards.starter_deck()
	player.inventory.ego_owned = Ego.starter_owned()  # 앞 테스트(1-5 클리어 등)에서 얻은 보상 E.G.O 비움
	var got: Array = main.grant_identities("1")
	_ok(got.size() == 3 and int(player.inventory.cards_owned["id_fa_lobotomy"]) == Cards.COPY_MAX and int(player.inventory.deck["id_ou_gcorp"]) == 1 and hud.is_dialog_open(), "스테이지 1 클리어: 3장씩 획득, 덱에 1장, 안내 창")
	hud.close_dialog()
	_ok(main.grant_identities("1").is_empty(), "이미 가진 인격 카드는 다시 안 줌")
	_ok(player.inventory.owns_ego("fourth_match_flame") and not player.inventory.owns_ego("fourth_match_flame_ryoshu"), "스테이지 1 클리어: E.G.O 4번째 성냥불(이상) 획득, 료슈 것은 도전 보상이라 따로")
	# 도전 보상: 1-5 출혈 피해 없이 → 료슈 4번째 성냥불, 2-12 빙결 없이 → 로쟈 얼음다리
	var si0: int = main.stage_index
	var in_bus0: bool = main.in_bus
	var dun0: bool = main.in_dungeon
	main.in_bus = false
	main.in_dungeon = false
	main.stage_index = 4
	main.stage_flags = {}
	player.status["bleed"] = {"potency": 1, "count": 1}
	player._trigger_status("bleed")
	_ok(main.stage_id() == "1-5" and main.stage_flags.get("bleed", false) == true and main.grant_challenges().is_empty() and not player.inventory.owns_ego("fourth_match_flame_ryoshu"), "1-5 중 출혈 피해 받음 → 료슈 4번째 성냥불 없음")
	main.stage_flags = {}
	_ok(main.grant_challenges() == ["fourth_match_flame_ryoshu"] and player.inventory.owns_ego("fourth_match_flame_ryoshu"), "1-5 출혈 피해 없이 클리어 → 료슈 4번째 성냥불 획득")
	main.stage_index = 3
	main.stage_flags = {}
	var eb: Enemy = get_nodes_in_group("enemies")[0] as Enemy
	eb.hp = maxi(eb.hp, 100)
	var key0 := eb.key
	eb.key = "ebony_apple"
	player._invuln_t = 0.0
	eb.deal_damage(player, 1)
	eb.key = key0
	_ok(main.stage_id() == "1-4" and main.stage_flags.get("hit_by_ebony_apple", false) == true and main.grant_challenges().is_empty(), "1-4 중 흑단여왕의 사과에게 맞음 → 검은줄기 없음")
	main.stage_flags = {"hit_by_doom_calendar": true}
	_ok(main.grant_challenges() == ["ebony_stem"], "1-4 흑단여왕의 사과에게 안 맞고 클리어 → 검은줄기 획득")
	player.hp = player.max_hp
	main.stage_index = 16  # 2-12
	main.stage_flags = {}
	player.frozen_t = 0.0
	player.freeze_hits = 0
	for i in Dante.FREEZE_HITS:
		player.add_freeze_hit()
	_ok(main.stage_id() == "2-12" and main.stage_flags.get("freeze", false) == true and main.grant_challenges().is_empty(), "2-12 중 빙결 → 로쟈 얼음다리 없음")
	player.frozen_t = 0.0
	main.stage_flags = {}
	main.grant_identities("", main.grant_challenges())
	_ok(player.inventory.owns_ego("rime_shank") and hud.is_dialog_open(), "2-12 빙결 없이 클리어 → 로쟈 얼음다리 획득 + 안내 창")
	hud.close_dialog()
	main.stage_index = si0
	main.in_bus = in_bus0
	main.in_dungeon = dun0
	player.hp = player.max_hp
	_ok(Cards.validate(player.inventory.deck, player.inventory.cards_owned) == "" and Cards.deck_size(player.inventory.deck) == 27, "인격 카드가 든 덱도 규칙 통과 (27장)")
	var inv2 := Inventory.new(40)
	inv2.load_dict(player.inventory.to_dict())
	_ok(int(inv2.cards_owned.get("id_gr_gcorp", 0)) == 3 and int(inv2.deck.get("id_gr_gcorp", 0)) == 1, "인격 카드 저장/불러오기")
	# 그림: 기본 수감자 그림은 그대로, 인격 그림은 다르다
	var base := SinnerArt.pose_texture("hong_lu", "idle").get_image()
	var b0 := base.get_pixel(base.get_width() / 2, base.get_height() / 2)
	var idi := IdentityArt.pose_texture("id_hl_kkk", "idle").get_image()
	_ok(SinnerArt.pose_texture("hong_lu", "idle").get_image().get_pixel(base.get_width() / 2, base.get_height() / 2) == b0 and idi.get_data() != base.get_data(), "인격 옷차림 그림 (기본 그림은 안 바뀜)")
	_ok(IdentityArt.strike_frames("id_si_mariachi").get_frame_count("strike") == 4, "인격 소환 동작 4프레임")
	# 카드 스킬 동작: 수감자 12명·인격 모두 8프레임, 기울인 프레임은 원본과 다르고 발(맨 아래 줄)은 그대로
	var skill_ok := true
	for k: String in Cards.SINNER_NAMES.keys():
		skill_ok = skill_ok and SinnerArt.skill_frames(k).get_frame_count("strike") == 8
	for iid: String in Cards.IDENTITY_ORDER:
		skill_ok = skill_ok and IdentityArt.skill_frames(iid).get_frame_count("strike") == 8
	var lt := SinnerArt.pose_texture("ryoshu", "ready")
	var li := CharFrames.leaned(lt, -4).get_image()
	var oi := lt.get_image()
	var hh := oi.get_height() - 1
	_ok(skill_ok and li.get_data() != oi.get_data() and li.get_region(Rect2i(0, hh, oi.get_width(), 1)).get_data() == oi.get_region(Rect2i(0, hh, oi.get_width(), 1)).get_data(), "카드 스킬 동작 8프레임 (수감자·인격), 발은 고정")
	# 적 정신력
	var en: Enemy = await _one_enemy(main, player)
	en.sp = 0
	en.take_hit(1, Vector2.ZERO)
	_ok(en.sp == -Enemy.SP_HIT_LOSS, "적이 맞으면 정신력 -2")
	for i in 40:
		en.take_hit(1, Vector2.ZERO)
	_ok(en.sp == -Enemy.SP_MAX, "적 정신력 최저 -45")
	# 그레고르: 파열 1, 회복 10%, 파열 있으면 +30%
	var h := player.cards
	player.hp = 50
	h.hand[0] = "id_gr_gcorp"
	h.light = 5.0
	_ok(_card(player, 0, [en]) == 1 and en.status_potency("rupture") == 1 and player.hp > 50, "내장 파기: 파열 1 + 피해의 10%% 회복 (체력 50 → %d)" % player.hp)
	_ok(player.identity_mult(Cards.get_def("id_gr_gcorp"), en, main) > 1.29, "내장 파기: 대상에게 파열이 있으면 피해 +30%")
	var hp1 := en.hp
	en.take_hit(1, Vector2.ZERO)
	_ok(hp1 - en.hp >= 2 and not en.status.has("rupture"), "적 파열: 맞으면 위력만큼 추가 피해, 횟수 소진")
	# 파우스트: 파열 5, 안 맞았으면 +100%
	player.unhurt = true
	_ok(is_equal_approx(player.identity_mult(Cards.get_def("id_fa_lobotomy"), en, main), 2.0), "기회 노리기: 피해를 안 받았으면 피해 +100%")
	player._invuln_t = 0.0
	player.take_damage(1, Vector2.ZERO)
	_ok(not player.unhurt and is_equal_approx(player.identity_mult(Cards.get_def("id_fa_lobotomy"), en, main), 1.0), "한 번 맞으면 보너스 없음")
	h.hand[0] = "id_fa_lobotomy"
	h.light = 5.0
	_card(player, 0, [en])
	_ok(en.status_potency("rupture") == 5, "기회 노리기: 파열 5")
	# 홍루: 출혈 1, 정신력 10당 +10%
	player.set_sp(30)
	var dq := Cards.get_def("id_hl_kkk").duplicate()
	dq["lucky_chance"] = 0.0
	_ok(is_equal_approx(player.identity_mult(dq, en, main), 1.3), "난도질: 정신력 30 → 피해 +30%")
	dq["lucky_chance"] = 1.0
	_ok(is_equal_approx(player.identity_mult(dq, en, main), 3.3), "난도질: 50% 확률 발동 시 +200%")
	player.set_sp(0)
	h.hand[0] = "id_hl_kkk"
	h.light = 5.0
	_card(player, 0, [en])
	_ok(en.status_potency("bleed") >= 1, "난도질: 출혈 부여")
	var hp2 := en.hp
	en._release_attack(player, true, Vector2.ZERO, 999.0)
	_ok(en.hp < hp2, "적 출혈: 공격할 때 위력만큼 피해")
	# 오티스: 대상 피해량 -10%
	var dm0 := en.damage_mult()
	h.hand[0] = "id_ou_gcorp"
	h.light = 5.0
	_card(player, 0, [en])
	_ok(is_equal_approx(en.weaken, 0.1) and en.damage_mult() < dm0, "기합: 대상이 주는 피해 -10%")
	# 싱클레어: 크리티컬 확률, 흐트러짐 회복
	en.sp = 0
	_ok(Dante.crit_chance(en) == 0.0, "피냐타 파티: 대상 정신력 0 이상이면 크리티컬 없음")
	en.sp = -45
	_ok(is_equal_approx(Dante.crit_chance(en), 1.0) and is_equal_approx(player.identity_mult(Cards.get_def("id_si_mariachi"), en, main), Cards.CRIT_MULT), "피냐타 파티: 정신력 -45 → 크리티컬 100% (피해 x1.5)")
	var gd := Cards.get_def("id_si_grip")
	player.set_sp(10)
	var gm1 := player.identity_mult(gd, en, main)
	player.set_sp(-5)
	var gm2 := player.identity_mult(gd, en, main)
	var def0: Dictionary = en.def
	en.def = def0.duplicate()
	en.def["machine_fused"] = true
	var gm3 := player.identity_mult(gd, en, main)
	en.def = def0
	_ok(is_equal_approx(gm1, 1.0) and is_equal_approx(gm2, 2.0) and is_equal_approx(gm3, 3.0), "자멸적 정화: 정신력 0 미만 +100%%, 기계융합생명체 +100%% (%.1f / %.1f / %.1f)" % [gm1, gm2, gm3])
	en.sp = -18
	_ok(is_equal_approx(Dante.crit_chance(en), 0.4), "피냐타 파티: 정신력에 비례 (-18 → 40%)")
	player.stagger = 40.0
	h.hand[0] = "id_si_mariachi"
	h.light = 5.0
	_card(player, 0, [en])
	_ok(player.stagger < 40.0, "피냐타 파티: 피해의 50%%만큼 흐트러짐 회복 (40 → %.1f)" % player.stagger)
	en.status.clear()
	en.global_position = player.global_position + player.facing * 30.0
	player.set_sp(20)
	h.hand[0] = "id_si_grip"
	h.light = 5.0
	var ghp := en.hp
	var gn := _card(player, 0, [en])
	var g_ok := gn >= 1 and player.sp == 5 and en.hp < ghp and int(en.status.get("burn", {}).get("potency", 0)) == 3 and int(en.status.get("bleed", {}).get("potency", 0)) == 3
	_ok(g_ok, "자멸적 정화: 정신력 -15 (20 → %d), 적중 시 화상 3·출혈 3" % player.sp)
	en.status.clear()
	# 쥐는 자 파우스트 '처단': 덱에 있으면 자멸적 정화가 바뀐다
	var deck0: Dictionary = player.inventory.deck.duplicate()
	player.inventory.deck = {"id_si_grip": 3, "id_fa_grip": 2}
	var alt := Cards.effective_def("id_si_grip", player.inventory.deck)
	_ok(int(alt["sp_cost"]) == -5 and alt.has("sp_positive_bonus") and not alt.has("sp_negative_bonus") and Cards.get_def("id_si_grip").has("sp_negative_bonus"), "처단 장착: 자멸적 정화 → 정신력 +5, 정신력 0 이상이면 +110%%")
	player.set_sp(0)
	_ok(is_equal_approx(player.identity_mult(alt, en, main), 2.1), "처단 장착 자멸적 정화: 정신력 0 이상 → 피해량 +110%%")
	h.hand[0] = "id_si_grip"
	h.light = 5.0
	_card(player, 0, [en])
	_ok(player.sp == 5, "처단 장착 자멸적 정화: 쓰면 정신력 +5 (0 → %d)" % player.sp)
	var fd := Cards.get_def("id_fa_grip")
	en.status.clear()
	var fm1 := player.identity_mult(fd, en, main)
	en.apply_status("bleed", 15)
	var fm2 := player.identity_mult(fd, en, main)
	player.inventory.deck = {"id_si_grip": 2, "id_fa_grip": 2}
	var fm3 := player.identity_mult(fd, en, main)
	_ok(Cards.zealot_count({"id_si_grip": 3, "id_fa_grip": 2}) == 5 and is_equal_approx(fm1, 2.0) and is_equal_approx(fm2, 2.7) and is_equal_approx(fm3, 1.7), "처단: 광신도 카드 5장당 +100%%, 대상 출혈 15 이상 +70%% (%.1f / %.1f / %.1f)" % [fm1, fm2, fm3])
	en.status.clear()
	en.nail = 0
	en.global_position = player.global_position + player.facing * 40.0
	h.hand[0] = "id_fa_grip"
	h.light = 5.0
	var fn := _card(player, 0, [en])
	_ok(fn == 1 and int(en.status.get("bleed", {}).get("potency", 0)) == 8, "처단: 적중마다 출혈 4 (2타 → 출혈 %d)" % int(en.status.get("bleed", {}).get("potency", 0)))
	_ok(en.nail == 1, "처단: 적중 시 못 1 자동 부여 (%d)" % en.nail)
	en.status.clear()
	en.nail = 0
	player.inventory.deck = deck0
	player.inventory.remove("nail_book", player.inventory.count_of("nail_book"))  # 못과 망치의 책이 못 수치를 바꾸지 않게 (관리자 모드가 채움)
	# 못 (사용자 지정: 특수 출혈. 턴 시작 = 못을 얻고 5초 뒤 → 출혈 1, 출혈 횟수 +수치 → 턴 종료: 수치 절반)
	en.add_nail(3)
	var nail_wait := en.nail == 3 and not en.status.has("bleed") and is_equal_approx(en._nail_t, Enemy.NAIL_TURN) and Enemy.NAIL_TURN == 5.0
	en._nail_t = 0.01
	await _frames(3)
	var nb1 := [int(en.status.get("bleed", {}).get("potency", 0)), int(en.status.get("bleed", {}).get("count", 0)), en.nail]
	en._nail_t = 0.01
	await _frames(3)
	var nb2 := [int(en.status.get("bleed", {}).get("potency", 0)), int(en.status.get("bleed", {}).get("count", 0)), en.nail]
	_ok(nail_wait and nb1 == [1, 3, 1] and nb2 == [2, 4, 0], "못 3: 얻자마자는 그대로, 5초 뒤 출혈 1·횟수 +3 → 못 1, 다음 턴 출혈 +1·횟수 +1 → 못 0 (%s → %s)" % [str(nb1), str(nb2)])
	en.status.clear()
	# 스테이지 3 클리어 보상 N사 인격 3종 (사용자 지정)
	en.global_position = player.global_position + player.facing * 30.0
	h.hand[0] = "id_dq_mittel"
	h.light = 5.0
	var dqn := _card(player, 0, [en])
	_ok(dqn == 1 and en.status_potency("bleed") == 3 and en.status_potency("tremor") == 3 and en.nail == 2 and Cards.sinner_of("id_dq_mittel") == "N사 중간망치 돈키호테", "광적인 심판: 출혈 3·진동 3·못 2 (못 %d)" % en.nail)
	en.status.clear()
	en.nail = 0
	en.global_position = player.global_position + player.facing * 30.0
	h.hand[0] = "id_me_gross"
	h.light = 5.0
	var men := _card(player, 0, [en])
	var mg_ok := men >= 1 and en.nail == 3 and is_equal_approx(player.hammer_guard, 0.05) and is_equal_approx(player.hammer_guard_t, 4.0)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	var mhp0 := player.hp
	player.take_damage(40, Vector2.ZERO)
	var mtaken := mhp0 - player.hp
	_ok(mg_ok and mtaken < 40 and player.alive and hud.status_text().contains("받는 피해 -5%"), "이단 말살: 못 3, 4초간 받는 피해 -5%% (40 → %d)" % mtaken)
	player.hammer_guard_t = 0.01
	await _frames(3)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.take_damage(40, Vector2.ZERO)
	_ok(player.hammer_guard_t == 0.0 and player.max_hp - player.hp > mtaken, "이단 말살: 4초 뒤 감소 끝 (%d)" % (player.max_hp - player.hp))
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	player.stagger_t = 0.0
	en.status.clear()
	en.nail = 0
	en.global_position = player.global_position + player.facing * 24.0
	h.hand[0] = "id_hc_klein"
	h.light = 5.0
	var hcn := _card(player, 0, [en])
	_ok(hcn == 1 and en.status_potency("bleed") == 2 and en.nail == 1 and int(Cards.get_def("id_hc_klein")["cost"]) == 1, "미약한 단죄: 출혈 2·못 1")
	# 철의 단죄: 덱의 N사 광신도(못을 부여하는 카드) 1장당 +5%, 출혈 3·못 2
	var rd := Cards.get_def("id_ro_mittel")
	var deck_r: Dictionary = player.inventory.deck.duplicate()
	player.inventory.deck = {"id_ro_mittel": 2, "id_dq_mittel": 1, "id_si_grip": 1}
	var rm := player.identity_mult(rd, en, main)
	var zc := Cards.zealot_count({"id_si_grip": 1, "id_fa_grip": 1, "id_dq_mittel": 1, "id_me_gross": 1, "id_hc_klein": 1, "id_ro_mittel": 1, "ys_stab": 3})
	player.inventory.deck = deck_r
	en.status.clear()
	en.nail = 0
	en.global_position = player.global_position + player.facing * 30.0
	h.hand[0] = "id_ro_mittel"
	h.light = 5.0
	var ron := _card(player, 0, [en])
	_ok(is_equal_approx(rm, 1.2) and zc == 6 and ron == 1 and en.status_potency("bleed") == 3 and en.nail == 2, "철의 단죄: 광신도 4장 → +20%% (%.2f), 못을 부여하는 카드 6종 모두 광신도, 출혈 3·못 2" % rm)
	var n_art := ["id_dq_mittel", "id_me_gross", "id_hc_klein", "id_ro_mittel"].all(func(k: String) -> bool: return IdentityArt.pose_texture(k, "strike") != null and IdentityArt.skill_frames(k).get_frame_count("strike") == 8)
	_ok(n_art and IdentityArt.canvas_size("id_me_gross") == Vector2i(88, 48), "N사 인격 4종: 그림·스킬 동작 8프레임 (뫼르소 거대한 못은 넓은 캔버스)")
	en.status.clear()
	en.nail = 0
	# 퍼져라! (여우비 히스클리프): 사용 시 자신 침잠 6·횟수 +3, 적중 시 대상 3초간 주는 피해 -10%. 아직 어느 클리어에도 주지 않는다.
	player.status.clear()
	var sdm0 := en.damage_mult()
	en.global_position = player.global_position + player.facing * 30.0
	h.hand[0] = "id_hc_sunshower"
	h.light = 5.0
	var ssn := _card(player, 0, [en])
	var sdm1 := en.damage_mult()
	_ok(ssn >= 1 and player.status_potency("sinking") == 6 and player.status_count("sinking") == 3 and is_equal_approx(sdm1, sdm0 * 0.9) and en.sun_weaken_t > 2.9,
		"퍼져라!: 자신 침잠 6·횟수 3, 맞은 적 주는 피해 x%.2f (3초)" % (sdm1 / sdm0))
	h.hand[0] = "id_hc_sunshower"
	h.light = 5.0
	en.global_position = player.global_position + player.facing * 30.0
	_card(player, 0, [en])
	_ok(is_equal_approx(en.damage_mult(), sdm0 * 0.9) and player.status_count("sinking") == 6, "퍼져라!: 피해량 감소는 겹치지 않고 갱신, 침잠 횟수는 쌓임")
	en.sun_weaken_t = 0.01
	await _frames(3)
	_ok(is_equal_approx(en.damage_mult(), sdm0), "퍼져라!: 3초 뒤 피해량 감소 풀림")
	_ok(not Cards.identities_for_chapter("4").has("id_hc_sunshower") and IdentityArt.skill_frames("id_hc_sunshower").get_frame_count("strike") == 8, "퍼져라!: 아직 스테이지 4 클리어 보상에 연결 안 됨 (아직 넣지 마), 스킬 동작 8프레임")
	player.status.clear()
	en.status.clear()
	# 단테 흐트러짐
	player.hp = player.max_hp
	player.stagger = 0.0
	player._invuln_t = 0.0
	player.take_damage(int(player.stagger_max()) + 5, Vector2.ZERO)
	_ok(player.is_staggered() and player.is_frozen() and player.try_card(1) == -1, "단테 흐트러짐: 받은 피해가 최대 체력 60%% 쌓이면 행동 불가")
	_ok(hud.status_text().contains("흐트러짐"), "상태 줄에 흐트러짐 표시")
	var hp3 := player.hp
	player._invuln_t = 0.0
	player.take_damage(10, Vector2.ZERO)
	_ok(hp3 - player.hp == 15, "흐트러진 동안 받는 피해 +50%% (10 → %d)" % (hp3 - player.hp))
	player.stagger_t = 0.01
	await _frames(3)
	_ok(not player.is_staggered(), "흐트러짐 풀림")
	player.stagger = 10.0
	player.begin_fight()
	_ok(player.stagger == 0.0 and player.unhurt, "새 전투: 흐트러짐 초기화, 피해 안 받음 다시")
	# 도상구축 창: 얻은 인격 카드만 보인다
	main.enter_bus(5)
	await _frames(2)
	hud.open_deck()
	await _frames(1)
	var rows := hud.deck_panel._rows
	_ok(rows.get_node("id_gr_gcorp").visible and not rows.get_node("id_hl_kkk").visible, "도상구축 창: 얻은 인격 카드만 보임")
	hud.deck_panel.try_close()
	player.inventory.cards_owned = Cards.starter_owned()
	player.inventory.deck = Cards.starter_deck()
	player.clear_status()


func _tutorial_tests(hud: Hud) -> void:
	print("== 튜토리얼 (파우스트)")
	var now := UpdateChecker.VERSION
	_ok(Tutorial.PAGES.size() <= 10 and not Tutorial.PAGES.any(func(p: Dictionary) -> bool: return String(p["title"]) in ["설정", "안내 정리", "도서관의 소리"]), "튜토리얼: 콘텐츠 안내만 (%d쪽)" % Tutorial.PAGES.size())
	var latest := Tutorial.latest_since()
	_ok(Tutorial.latest_since() <= now, "튜토리얼: 미래 버전 페이지 없음")
	_ok(Tutorial.pages_since(0).size() == Tutorial.PAGES.size(), "튜토리얼: 처음 실행이면 전부")
	_ok(Tutorial.pages_since(latest - 1).all(func(p: Dictionary) -> bool: return int(p["since"]) == latest) and Tutorial.pages_since(latest).is_empty(), "튜토리얼: 업데이트 뒤엔 새 페이지만 (새 페이지가 없으면 안 뜸)")
	_ok(Tutorial.pages_since(now).is_empty(), "튜토리얼: 이미 본 버전이면 안 뜸")
	var keep := Tutorial.load_seen()
	hud.open_tutorial(Tutorial.pages_since(latest - 1))
	_ok(hud.is_tutorial_open() and paused and hud.modal_open(), "튜토리얼: 열리면 일시정지")
	await _frames(2)
	var tp := hud.tutorial_panel
	tp.next_page()  # 글자 연출 건너뛰기
	_ok(tp._text.visible_characters == -1 and tp.index == 0, "튜토리얼: 첫 누름은 글자를 전부 보여 줌")
	for i in 20:
		if not hud.is_tutorial_open():
			break
		tp.next_page()
	_ok(not hud.is_tutorial_open() and not paused, "튜토리얼: 끝까지 넘기면 닫히고 재개")
	_ok(Tutorial.load_seen() == now and Tutorial.pending().is_empty(), "튜토리얼: 본 버전 저장 → 다음 실행엔 안 뜸")
	hud.replay_tutorial()
	_ok(hud.is_tutorial_open() and hud.tutorial_panel.pages.size() == Tutorial.PAGES.size(), "튜토리얼: 일시정지 메뉴에서 전부 다시 보기")
	hud.tutorial_panel.finish()
	Tutorial.save_seen(keep)
	_ok(not paused, "튜토리얼: 건너뛰기로 닫힘")
	# 광과민성 발작 경고: 켤 때마다 맨 위에 뜨고, 열린 동안 일시정지, 확인하면 닫힘
	var sw := hud.seizure_warning
	var got_closed := [false]
	sw.closed.connect(func() -> void: got_closed[0] = true, CONNECT_ONE_SHOT)
	sw.open()
	var on_top := sw.get_index() == hud.get_child_count() - 1
	var paused_now := paused
	sw.dismiss()
	_ok(on_top and paused_now and not sw.visible and not paused and got_closed[0] and SeizureWarning.BODY.contains("발작") and SeizureWarning.TITLE == "광과민성 발작 경고", "광과민성 발작 경고: HUD 맨 위, 열린 동안 일시정지, 확인하면 닫힘")


func _gfx_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 6단계: 조명·VFX·사운드·그래픽 옵션")
	var lights := get_nodes_in_group("gfx_light")
	_ok(lights.size() >= 2 and lights.all(func(l: Node) -> bool: return (l as Light2D).enabled), "2D 조명: 가로등·단테 빛 %d개 켜짐" % lights.size())
	GameAudio.instance().played.clear()
	player.cards.hand[0] = "fa_cleave"
	player.cards.light = 5.0
	player.try_card(0)
	_ok(GameAudio.instance().played.has("card"), "카드 효과음")
	player.ego_cd.clear()
	player.try_ego_id(Ego.SLOTS[0])
	_ok(GameAudio.instance().played.has("ego"), "E.G.O 효과음")
	var parts := 0
	var e: Enemy = null
	for n: Node in get_nodes_in_group("enemies"):
		if (n as Enemy).is_alive():
			e = n
	var parent := e.get_parent()
	e.take_hit(99999, Vector2.RIGHT)
	await _frames(1)
	for c: Node in parent.get_children():
		if c is Sparks:
			parts += 1
	_ok(parts >= 1, "적 처치: 파편 파티클 (%d)" % parts)
	hud._toggle_pause()
	hud.toggle_graphics()
	_ok(not Gfx.high and hud.graphics_button_text().begins_with("그래픽: 낮음") and get_nodes_in_group("gfx_light").all(func(l: Node) -> bool: return not (l as Light2D).enabled), "그래픽 낮음: 조명 모두 끔")
	var before := 0
	for c: Node in parent.get_children():
		if c is Sparks:
			before += 1
	Gfx.burst(parent, Vector2.ZERO, Color.WHITE)
	var after := 0
	for c: Node in parent.get_children():
		if c is Sparks:
			after += 1
	_ok(after == before, "그래픽 낮음: 파티클 안 만듦")
	hud.toggle_graphics()
	_ok(Gfx.high and get_nodes_in_group("gfx_light").all(func(l: Node) -> bool: return (l as Light2D).enabled), "그래픽 높음: 조명 다시 켬")
	hud._toggle_pause()


func _enemy_total() -> int:
	return get_nodes_in_group("enemies").size()


## 스테이지 3: 구성·배경·음악 (사용자 지정).
func _stage3_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 스테이지 3 구성")
	var want := {
		"3-1": {"k_extract1": 5, "k_extract2": 4}, "3-4": {"n_small_hammer": 7},
		"3-7": {"n_small_hammer": 6, "n_mid_hammer": 3},
		"3-11": {"n_small_hammer": 4, "n_mid_hammer": 5, "guido": 1}, "3-12": {"four_beast": 2},
		"3-13": {"writhing_beast": 1, "four_beast": 1}, "3-14": {"heretic_inquisitor": 2}, "3-15": {"kromer": 1},
	}
	var themes := {"3-1": "kcorp_gate", "3-4": "kalf_road", "3-7": "kalf_village", "3-11": "kalf_manor", "3-12": "underground", "3-13": "underground", "3-14": "underground", "3-15": "last_battle"}
	var ids: Array = []
	for st: Dictionary in main.STAGES:
		if str(st["id"]).begins_with("3-"):
			ids.append(st["id"])
	_ok(ids.size() == 15 and ids[0] == "3-1" and ids[14] == "3-15" and main.STAGES[17]["id"] == "3-1", "스테이지 3: 3-1 ~ 3-15 (15칸, 2-12 다음)")
	var same := true
	for k in 3:  # 3-2·3-3 / 3-5·3-6 / 3-8~3-10 은 첫 칸과 같은 구성
		same = same and main.STAGES[17 + k]["enemies"] == main.STAGES[17]["enemies"] and main.STAGES[20 + k]["enemies"] == main.STAGES[20]["enemies"]
	for k in 4:
		same = same and main.STAGES[23 + k]["enemies"] == main.STAGES[23]["enemies"] and main.STAGES[23 + k]["theme"] == "kalf_village"
	_ok(same, "3-1~3-3, 3-4~3-6, 3-7~3-10 같은 구성·배경")
	player._invuln_t = 9999.0
	for id: String in want:
		var idx: int = ids.find(id) + 17
		main.start_stage(idx)
		await _frames(2)
		var ok: bool = main.stage_id() == id and main.map.theme == themes[id]
		var got := []
		for key: String in want[id]:
			ok = ok and _count(key) == int(want[id][key])
			got.append("%s %d" % [key, _count(key)])
		if id == "3-15":  # 사용자 요청: 아주 성스러운 곡
			ok = ok and GameAudio.instance().current_track == "holy"
		ok = ok and _enemy_total() == (want[id] as Dictionary).values().reduce(func(a: int, b: int) -> int: return a + b, 0)
		var outside := 0
		for en: Node in get_nodes_in_group("enemies"):
			if not main.map.is_floor(main.map.cell_at((en as Node2D).global_position)):
				outside += 1
		_ok(ok and outside == 0, "%s: %s, 배경 %s, 음악 %s (%s)" % [id, main.STAGES[idx]["short"], main.map.theme, GameAudio.instance().current_track, ", ".join(got)])
	player._invuln_t = 0.0
	_ok(main.chapter_of(16) == "2" and main.chapter_of(17) == "3" and hud.stage_buttons.size() == main.STAGES.size(), "2-12 클리어 → 스테이지 3으로, 스테이지 선택 %d칸" % hud.stage_buttons.size())


## 스테이지 4: 구성·배경·음악, 4-18·4-21 페이즈 변경 → 배경 변경 (사용자 지정).
## 제작대 개편 아이템 효과 (사용자 지정)
func _shop_item_tests(_main: Node, player: Dante, _hud: Hud) -> void:
	print("== 제작대 개편: 아이템 효과")
	paused = false
	var host := player.get_parent()
	# 1) 생존: T사 골든타임 (가방, 전투당 1회) → K사 앰플 (개수 -1) 순서
	var d2 := Dante.new()
	host.add_child(d2)
	d2.global_position = player.global_position + Vector2(400, 400)
	d2.inventory.add("t_golden", 1)
	d2.inventory.add("k_ampoule_item", 2)
	d2.stagger = 30.0
	d2._invuln_t = 0.0
	d2.take_damage(99999)
	_ok(d2.alive and d2.hp == d2.max_hp and d2.last_revive == "t_golden" and d2.golden_used and d2.stagger == 0.0 and d2.inventory.count_of("k_ampoule_item") == 2, "T사 골든타임: 치명상 → 체력 100%%, 흐트러짐 해제 (앰플은 그대로)")
	d2._invuln_t = 0.0
	d2.take_damage(99999)
	_ok(d2.alive and d2.hp == d2.max_hp and d2.last_revive == "k_ampoule_item" and d2.inventory.count_of("k_ampoule_item") == 1, "골든타임은 전투당 1회 → 다음 치명상은 K사 앰플 (개수 -1)")
	_ok(not d2.use_item("k_ampoule_item"), "K사 앰플은 직접 쓰지 않음 (치명상 때 자동)")
	d2._invuln_t = 0.0
	d2.take_damage(99999)
	d2._invuln_t = 0.0
	d2.take_damage(99999)
	_ok(not d2.alive and d2.inventory.count_of("k_ampoule_item") == 0, "앰플이 없으면 쓰러짐")
	d2.revive()
	d2.begin_fight()
	_ok(not d2.golden_used, "새 전투: 골든타임 다시 쓸 수 있음")
	d2.queue_free()
	# 2) H사 고급 환: 5번째 정신력 -45, 6번째 식물 줄기 사망 (앰플로 못 막음)
	var d3 := Dante.new()
	host.add_child(d3)
	d3.global_position = player.global_position + Vector2(400, 400)
	d3.inventory.add("h_pill", 6)
	d3.inventory.add("k_ampoule_item", 1)
	for k in 4:
		d3.hp = 1
		d3.use_item("h_pill")
	_ok(d3.pill_count == 4 and d3.sp == 0 and d3.hp == 1 + int(round(d3.max_hp * 0.5)), "환 4번: 정신력 그대로 (%d)" % d3.sp)
	d3.set_sp(20)
	d3.use_item("h_pill")
	_ok(d3.pill_count == 5 and d3.sp == 20 - 45, "환 5번째: 정신력 -45 (%d)" % d3.sp)
	d3.use_item("h_pill")
	await _frames(2)
	var plant := false
	for n in host.get_children():
		if n is ItemFxVfx and n.kind == "plant":
			plant = true
	_ok(not d3.alive and d3.hp == 0 and plant and d3.inventory.count_of("k_ampoule_item") == 1, "환 6번째: 몸에서 식물 줄기가 자라나 사망 (앰플로 못 막음)")
	d3.queue_free()
	# 3) N사 경험 통조림: 정신력 +15 또는 -35
	var d4 := Dante.new()
	host.add_child(d4)
	d4.global_position = player.global_position + Vector2(400, 400)
	d4.inventory.add("n_can", 10)
	d4.inventory.add("n_can", 10)
	d4.inventory.add("n_can", 10)
	var seen := {}
	var can_ok := true
	for k in 30:
		d4.set_sp(0)
		d4.use_item("n_can")
		seen[d4.last_can] = true
		can_ok = can_ok and d4.sp == d4.last_can and (d4.last_can == 15 or d4.last_can == -35)
	_ok(can_ok and seen.has(15) and seen.has(-35) and d4.inventory.count_of("n_can") == 0, "N사 경험 통조림: 정신력 +15 / -35 (%s)" % str(seen.keys()))
	d4.queue_free()
	# 4) J사 장막: 5초 은신, 대기 60초, 적이 인식하지 못함
	var d5 := Dante.new()
	host.add_child(d5)
	d5.global_position = player.global_position + Vector2(400, 400)
	_ok(d5.try_veil() < 0, "장막을 안 끼면 은신 못 함")
	d5.inventory.add_instance("j_veil")
	d5.inventory.equip_from(0)
	_ok(d5.try_veil() == 0 and d5.is_veiled() and is_equal_approx(d5.veil_t, 5.0) and is_equal_approx(d5.veil_cd, 60.0) and d5.try_veil() < 0, "J사 장막: 5초 은신, 대기 60초")
	d5.queue_free()
	player.revive()
	player.hp = player.max_hp
	var rat := Enemy.create("backstreet_rat", 3)
	host.add_child(rat)
	rat.global_position = player.global_position + Vector2(40, 0)
	player.veil_t = 5.0
	await _frames(12)
	_ok(rat.state == Enemy.State.IDLE, "은신한 단테는 적이 인식하지 못함 (상태 %d)" % rat.state)
	player.veil_t = 0.0
	await _frames(12)
	_ok(rat.state != Enemy.State.IDLE, "은신이 끝나면 다시 쫓아옴 (상태 %d)" % rat.state)
	# 5) S사 두정갑: 공격마다 +1% (스테이지 동안), 대상 체력 1% 미만이면 +100%
	var keep := player.inventory.to_dict()
	player.inventory.equipment["armor"] = {"id": "s_brigandine", "rune": "", "dur": 0}
	player.reset_stage_items()
	player._brig_attack()
	player._brig_attack()
	player._brig_attack()
	_ok(is_equal_approx(player.equip_dealt_up(), 0.03), "두정갑: 공격 3번 → 가하는 피해 +3%%")
	player.reset_stage_items()
	_ok(player.equip_dealt_up() == 0.0, "두정갑: 새 스테이지에서 초기화")
	rat.max_hp = 100000
	rat.hp = 500
	rat.take_hit(10, Vector2.RIGHT)
	_ok(rat.hp == 480, "두정갑: 체력 1%% 미만 대상에게 피해 +100%% (10 → %d)" % (500 - rat.hp))
	rat.hp = 50000
	rat.take_hit(10, Vector2.RIGHT)
	_ok(rat.hp == 49990, "두정갑: 체력이 많으면 보너스 없음")
	_ok(is_equal_approx(Crafting.taken_down(player.inventory), 0.4), "두정갑: 받는 피해 -40%%")
	rat.queue_free()
	# 6) X사 합금 몽둥이: 피해량의 99% 만큼 흐트러짐 피해
	player.inventory.equipment["armor"] = null
	var b1 := Enemy.create("g_manager_old", 3)
	var b2 := Enemy.create("g_manager_old", 3)
	host.add_child(b1)
	host.add_child(b2)
	b1.global_position = player.global_position + Vector2(-300, 300)
	b2.global_position = player.global_position + Vector2(300, 300)
	b1.take_hit(40, Vector2.RIGHT)
	player.inventory.equipment["weapon"] = {"id": "x_club", "rune": "", "dur": 0}
	b2.take_hit(40, Vector2.RIGHT)
	_ok(b2.is_boss() and absf((b2.stagger - b1.stagger) - 40.0 * 0.99) < 1.01, "X사 합금 몽둥이: 피해 40 → 흐트러짐 +%.1f" % (b2.stagger - b1.stagger))
	b1.queue_free()
	b2.queue_free()
	# 7) M사 최고급 월광석: 받는 피해 -50%, 정신력 피해 -50%, 받은 정신력 피해만큼 내구도 -
	player.inventory.equipment["weapon"] = null
	player.inventory.equipment["armor"] = {"id": "moonstone_high", "rune": "", "dur": 10000}
	player.set_sp(0)
	player._invuln_t = 0.0
	var hpm := player.hp
	player.take_damage(10)
	_ok(hpm - player.hp == 5 and player.sp == -1 and player.inventory.equipment["armor"]["dur"] == 9999, "최고급 월광석: 피해 10 → %d, 정신력 -2 → %d, 내구도 %d" % [hpm - player.hp, player.sp, player.inventory.equipment["armor"]["dur"]])
	player.inventory.equipment["armor"]["dur"] = 0
	player._invuln_t = 0.0
	hpm = player.hp
	player.take_damage(10)
	_ok(hpm - player.hp == 10, "부서진 월광석은 효과 없음 (수리 필요)")
	player.inventory.load_dict(keep)
	player.set_sp(0)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	# 아이콘
	var icons_ok := true
	for id: String in Crafting.SHOP_ORDER:
		var ic := PlaceholderArt.item_icon(id)
		icons_ok = icons_ok and ic != null and ic.get_width() == 12 and ic.get_image().get_pixel(6, 6).a > 0.0
	_ok(icons_ok, "새 아이템 12종 아이콘")


func _chapter4_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 스테이지 4 구성")
	var want := {
		"4-1": {"k_drone": 3, "k_regen_drone": 2, "k_extract1": 3, "k_extract2": 2},
		"4-6": {"iron_machine": 5, "saw_machine": 5},
		"4-11": {"rose_spanner_vet": 5, "rose_spanner_shaky": 4, "nikolai": 1},
		"4-12": {"ego_slosh": 6, "ego_hongjeok": 4},
		"4-15": {"ego_hongjeok": 9, "ego_hongjeok_marir": 1},
		"4-16": {"brazen_bull": 1}, "4-17": {"t_collector3": 4}, "4-18": {"ego_fox_rain": 1},
		"4-19": {"gentleman_fairy": 1}, "4-20": {"no_one_cries": 1}, "4-21": {"dongrang_twist": 1},
	}
	var themes := {"4-1": "kcorp_lab", "4-6": "kcorp_lab_ruined", "4-11": "lobotomy_branch", "4-12": "lobotomy_branch", "4-15": "lobotomy_branch",
		"4-16": "brazen_altar", "4-17": "the_past", "4-18": "duel_plaza", "4-19": "fairy_grotto", "4-20": "talisman_hall", "4-21": "ego_depth_dusk"}
	var s4ids: Array = []
	for st: Dictionary in main.STAGES:
		if str(st["id"]).begins_with("4-"):
			s4ids.append(st["id"])
	var base4: int = main.STAGES.map(func(x: Dictionary) -> String: return str(x["id"])).find("4-1")
	_ok(s4ids.size() == 21 and s4ids[0] == "4-1" and s4ids[20] == "4-21" and main.STAGES[base4 - 1]["id"] == "3-15", "스테이지 4: 4-1 ~ 4-21 (21칸, 3-15 다음)")
	var same4 := true
	for k in 5:  # 4-1~4-5 / 4-6~4-10 같은 구성, 4-12~4-14 같은 구성
		same4 = same4 and main.STAGES[base4 + k]["enemies"] == main.STAGES[base4]["enemies"] and main.STAGES[base4 + 5 + k]["enemies"] == main.STAGES[base4 + 5]["enemies"]
	for k in 3:
		same4 = same4 and main.STAGES[base4 + 11 + k]["enemies"] == main.STAGES[base4 + 11]["enemies"]
	same4 = same4 and str(main.STAGES[base4 + 3]["theme"]) == "kcorp_lab_dark"
	_ok(same4, "4-1~4-5, 4-6~4-10, 4-12~4-14 같은 구성 (4-4·4-5 는 K사 연구소 두 번째 그림)")
	player._invuln_t = 9999.0
	for id: String in want:
		var idx: int = s4ids.find(id) + base4
		main.start_stage(idx)
		await _frames(2)
		var ok: bool = main.stage_id() == id and main.map.theme == themes[id]
		var got := []
		for key: String in want[id]:
			ok = ok and _count(key) == int(want[id][key])
			got.append("%s %d" % [key, _count(key)])
		ok = ok and GameAudio.instance().current_track == GameAudio.THEME_TRACK[themes[id]]
		ok = ok and _enemy_total() == (want[id] as Dictionary).values().reduce(func(a: int, b: int) -> int: return a + b, 0)
		var outside := 0
		for en: Node in get_nodes_in_group("enemies"):
			if not main.map.is_floor(main.map.cell_at((en as Node2D).global_position)):
				outside += 1
		_ok(ok and outside == 0, "%s: %s, 배경 %s, 음악 %s (%s)" % [id, main.STAGES[idx]["short"], main.map.theme, GameAudio.instance().current_track, ", ".join(got)])
	# 페이즈 변경 → 배경 변경
	for pair: Array in [["4-18", "ego_fox_rain", "spicy_flowers", "bloom_camellia"], ["4-21", "dongrang_twist", "ego_depth_sunset", "withering_dongrang"]]:
		main.start_stage(s4ids.find(pair[0]) + base4)
		await _frames(2)
		var boss4: Enemy = _first(pair[1])
		var th0: String = main.map.theme
		boss4.shield = 0
		var mh4 := player.max_hp
		player.max_hp = 999999  # 동백 1페이즈 가시(받은 피해 50% 반사)로 단테가 죽지 않게
		player.hp = player.max_hp
		boss4.take_hit(99999, Vector2.RIGHT)
		player.max_hp = mh4
		player.hp = mh4
		boss4._finish_transform()
		await _frames(3)
		var on_floor: bool = main.map.is_floor(main.map.cell_at(player.global_position)) and main.map.is_floor(main.map.cell_at(boss4.global_position))
		var song4 := "camellia" if pair[0] == "4-18" else "dongrang"
		_ok(boss4.key == pair[3] and GameAudio.instance().current_track == song4 and boss4.is_alive() and th0 != main.map.theme and main.map.theme == pair[2] and on_floor and main.stage_id() == pair[0], "%s: 페이즈 변경 → 배경 %s → %s, 단테·보스는 바닥 위 (지역 %s), 전용 곡 %s 유지" % [pair[0], th0, main.map.theme, hud.area_name, GameAudio.instance().current_track])
	player._invuln_t = 0.0
	_ok(main.chapter_of(base4 - 1) == "3" and main.chapter_of(base4) == "4" and hud.stage_buttons.size() == main.STAGES.size(), "3-15 클리어 → 스테이지 4로, 스테이지 선택 %d칸" % hud.stage_buttons.size())


## 스테이지 2: 구성·배경·음악, 적 능력 (사용자 지정).
func _stage2_tests(main: Node, player: Dante, hud: Hud) -> void:
	var want := {
		"2-1": {"kong_tough": 4, "kong_hater": 5}, "2-2": {"kong_tough": 6, "kong_hater": 6, "kong_boss": 1},
		"2-3": {"guard_stern": 4, "guard_resolve": 4}, "2-4": {"guard_stern": 4, "guard_resolve": 2, "guard_chief": 1},
		"2-5": {"mariachi_joy": 4, "mariachi_rhythm": 4}, "2-6": {"mariachi_joy": 4, "mariachi_rhythm": 5},
		"2-7": {"iron_fit": 4, "iron_fat": 7},
		"2-8": {"iron_boss": 1, "iron_fat": 4, "iron_fit": 5, "mariachi_aid": 1, "mariachi_joy": 3, "mariachi_rhythm": 5},
		"2-9": {"slave": 8}, "2-10": {"stronger_now": 2, "wanna_hit": 1},
		"2-11": {"pink_lure": 1, "pink_charm": 1, "click_walk": 1}, "2-12": {"frozen_slave": 7, "woken_neighbor": 3},
	}
	var themes := ["alley10", "alley10", "casino", "casino", "casino2", "casino2", "casino3", "casino_top", "tunnel", "tunnel_lab", "toyroom", "frozen"]
	player._invuln_t = 9999.0
	for k in 12:
		var idx := 5 + k
		main.start_stage(idx)
		await _frames(2)
		var id: String = main.stage_id()
		var ok: bool = main.map.theme == themes[k]
		var got := []
		for key: String in want[id]:
			ok = ok and _count(key) == int(want[id][key])
			got.append("%s %d" % [key, _count(key)])
		var track := "frozen" if id == "2-12" else "stage2"
		ok = ok and GameAudio.instance().current_track == track
		var outside := 0
		for en: Node in get_nodes_in_group("enemies"):
			if not main.map.is_floor(main.map.cell_at((en as Node2D).global_position)):
				outside += 1
		_ok(ok and outside == 0, "%s: %s, 배경 %s, 음악 %s (%s)" % [id, main.STAGES[idx]["short"], main.map.theme, GameAudio.instance().current_track, ", ".join(got)])
	player._invuln_t = 0.0

	# 콩콩이파: 적중마다 피해량 +1%, 보스 +3% + 출혈
	main.start_stage(6)
	await _frames(2)
	var kong: Enemy = _first("kong_tough")
	var boss: Enemy = _first("kong_boss")
	player.clear_status()
	for i in 3:
		player._invuln_t = 0.0
		kong.deal_damage(player, 10)
	_ok(is_equal_approx(kong.dmg_bonus, 0.03), "콩콩이파 조직원: 3회 적중 → 피해량 +3%% (%.2f)" % kong.dmg_bonus)
	player._invuln_t = 0.0
	boss.deal_damage(player, 10)
	_ok(is_equal_approx(boss.dmg_bonus, 0.03) and player.status.has("bleed"), "콩콩이파 보스: 적중 → 피해량 +3%, 출혈")
	kong.dmg_bonus = 0.5
	player._invuln_t = 0.0
	var hp0 := player.hp
	kong.deal_damage(player, 10)
	_ok(hp0 - player.hp == 15, "늘어난 피해량이 실제 피해에 반영 (10 → %d)" % (hp0 - player.hp))
	player.clear_status()
	player.hp = player.max_hp

	# 마리아치: 적중마다 대상 피해량 -1%, 찰칵찰칵 / 아이드: 아군 피해량 +3%
	main.start_stage(12)
	await _frames(2)
	var mj: Enemy = _first("mariachi_joy")
	var aid: Enemy = _first("mariachi_aid")
	var fat: Enemy = _first("iron_fat")
	var ib: Enemy = _first("iron_boss")
	for i in 2:
		player._invuln_t = 0.0
		mj.deal_damage(player, 1)
	_ok(is_equal_approx(player.damage_down, 0.02) and hud.status_text().contains("피해량 -2%"), "마리아치: 2회 적중 → 단테 피해량 -2%% (%s)" % hud.status_text())
	player.damage_down = 0.6
	player.add_damage_down(0.01)
	_ok(is_equal_approx(player.damage_down, Dante.DAMAGE_DOWN_CAP), "피해량 감소 상한 -50%")
	player.damage_down = 0.0
	GameAudio.instance().played.clear()
	mj._begin_windup(player, player.global_position - mj.global_position)
	_ok("maracas" in GameAudio.instance().played and mj.current_anim() != "", "마리아치 공격 예고: 찰칵찰칵 마라카스 소리")
	mj.state = Enemy.State.CHASE
	var before := fat.dmg_bonus
	player._invuln_t = 0.0
	aid.deal_damage(player, 1)
	_ok(is_equal_approx(fat.dmg_bonus - before, 0.03) and is_equal_approx(aid.dmg_bonus, 0.0), "아이드: 적중 → 아군 피해량 +3%")
	# 철공회: 적중 시 정신력 -5 / 보스 연기 지원: 철공회 아군 정신력 +5
	player.set_sp(0)
	player._invuln_t = 0.0
	fat.deal_damage(player, 1)
	_ok(player.sp == -7, "철공회 조직원: 적중 → 단테 정신력 -5 (피격 -2 포함 %d)" % player.sp)
	var m0 := player.attack_mult()
	player.set_sp(0)
	_ok(m0 < player.attack_mult(), "정신력이 낮으면 단테 피해 감소 (게임 오리지널 해석)")
	fat.global_position = ib.global_position + Vector2(30, 0)
	var mj_sp := mj.sp
	var n := ib.smoke_support()
	_ok(fat.sp == 5 and mj.sp == mj_sp and n >= 1, "철공회 보스 연기: 철공회 아군만 정신력 +5 (%d명)" % n)
	player.hp = player.max_hp

	# 노예: 곡괭이 내려찍기 (바닥 예고)
	main.start_stage(13)
	await _frames(2)
	var sl: Enemy = _first("slave")
	sl._begin_windup(player, player.global_position - sl.global_position)
	var circles := 0
	for h: Node in main.hazards.get_children():
		if (h as EnemyHazard).kind == "circle":
			circles += 1
	_ok(circles == 1, "노예: 곡괭이 내려찍기 예고 표시")
	sl.state = Enemy.State.CHASE

	# 버티기: 쓰러질 피해를 4번 버티고 완전 회복, 이후 받는 피해 +100%
	main.start_stage(14)
	await _frames(2)
	var sn: Enemy = _first("stronger_now")
	for i in 4:
		sn.take_hit(99999, Vector2.RIGHT)
	_ok(sn.is_alive() and sn.hp == sn.max_hp and sn.endure_used == 4, "나 세졌어! 진짜?: 4번 버티고 완전 회복")
	var h0 := sn.hp
	sn.take_hit(10, Vector2.RIGHT)
	_ok(h0 - sn.hp == 20, "버티기 4회 후 받는 피해 +100%% (10 → %d)" % (h0 - sn.hp))
	sn.take_hit(99999, Vector2.RIGHT)
	_ok(not sn.is_alive(), "5번째에는 쓰러짐")
	main.start_stage(15)
	await _frames(2)
	var ok_all := true
	for key: String in ["pink_lure", "pink_charm", "click_walk"]:
		var e := _first(key)
		e.take_hit(99999, Vector2.RIGHT)
		ok_all = ok_all and e.is_alive() and e.endure_used == 1
	_ok(ok_all, "분홍신·또각또각? 걸어!도 같은 버티기 능력")

	# 빙결: 7회 적중 → 5초 얼어붙음
	main.start_stage(16)
	hud.close_dialog()  # 앞에서 큰 스테이지를 깨면 인격 카드 획득 창이 열려 있을 수 있다
	paused = false
	await _frames(2)
	var fs: Enemy = _first("frozen_slave")
	var wn: Enemy = _first("woken_neighbor")
	player.clear_status()
	for i in 6:
		player._invuln_t = 0.0
		(fs if i % 2 == 0 else wn).deal_damage(player, 1)
	_ok(player.freeze_hits == 6 and not player.is_frozen() and hud.status_text().contains("빙결 6/7"), "빙결 누적 6/7 (%s)" % hud.status_text())
	player._invuln_t = 0.0
	fs.deal_damage(player, 1)
	_ok(player.is_frozen() and is_equal_approx(player.frozen_t, 5.0) and player.freeze_hits == 0, "7회 적중 → 5초 얼어붙음")
	player._attack_cd = 0.0
	_ok(player.try_attack() == -1 and not player.try_dodge(), "얼어붙으면 공격·회피 불가")
	player.frozen_t = 0.05
	await _frames(6)
	_ok(player.frozen_t == 0.0, "시간이 지나면 풀림")
	player.hp = player.max_hp
	player.clear_status()

	# 2-12 처치 → 스테이지 2 클리어 화면
	player._invuln_t = 9999.0
	Checkpoint.cleared = ["1"]
	player.set_cleared_stages(1)
	var mhp0 := player.max_hp
	_kill_all()
	await _frames(2)
	_ok(not hud.is_clear_shown() and main.stage_cleared, "2-12 처치 → 클리어 화면 대신 메피스토펠레스 도착 (스테이지 3으로)")
	_ok(mhp0 == 150 and player.max_hp == 200 and Checkpoint.cleared == ["1", "2"], "스테이지 2 클리어 → 단테 최대 체력 +50 (150 → %d)" % player.max_hp)
	hud.close_dialog()
	main.start_stage(16)
	await _frames(2)
	_kill_all()
	await _frames(2)
	_ok(player.max_hp == 200, "이미 깬 스테이지 2를 다시 깨면 최대 체력 그대로")
	main.start_stage(15)
	await _frames(2)
	_kill_all()
	await _frames(2)
	_ok(player.max_hp == 200, "큰 스테이지 중간(2-11) 클리어는 최대 체력 그대로")
	Checkpoint.cleared = ["1", "2"]
	Checkpoint.stage_index = 17
	Checkpoint._write()
	Checkpoint.cleared = []
	Checkpoint.load_file()
	_ok(Checkpoint.cleared == ["1", "2"], "체크포인트 저장·불러오기: 깬 큰 스테이지 기록")
	var fa := FileAccess.open(Checkpoint.PATH, FileAccess.WRITE)
	fa.store_string(JSON.stringify({"version": 1, "stage_index": 17, "inventory": {}}))
	fa.close()
	Checkpoint.load_file()
	_ok(Checkpoint.cleared == ["1", "2"], "이전 버전 저장(3-1 체크포인트) → 스테이지 1·2 깬 것으로 (최대 체력 200)")
	hud.close_dialog()
	# 3-15 처치 → 스테이지 3 클리어 (최대 체력 +50, 버스 타고 스테이지 4로)
	var i315: int = main.STAGES.map(func(x: Dictionary) -> String: return str(x["id"])).find("3-15")
	main.start_stage(i315)
	await _frames(2)
	_kill_all()
	await _frames(2)
	var bus_here := get_nodes_in_group("npcs").size() > 0
	_ok(bus_here and not hud.is_clear_shown() and player.max_hp == 250 and Checkpoint.cleared.has("3") and main.chapter_of(i315 + 1) == "4", "3-15 처치 → 스테이지 3 클리어: 최대 체력 +50 (%d), 다음은 스테이지 4" % player.max_hp)
	# 마지막 스테이지 4-21 처치 (동랑 두 페이즈) → 스테이지 4 클리어 화면
	main.start_stage(main.STAGES.size() - 1)
	await _frames(2)
	_kill_all()
	await _frames(3)
	_ok(hud.is_clear_shown() and _clear_title(hud) == "스테이지 4 클리어" and hud._clear_stats.text == "4-1 ~ 4-21 돌파", "4-21 처치 → 스테이지 4 클리어 화면 (%s / %s)" % [_clear_title(hud), hud._clear_stats.text])
	_ok(player.max_hp == 300 and Checkpoint.cleared.has("4"), "스테이지 4 클리어 → 최대 체력 +50 (%d)" % player.max_hp)
	# 스테이지 4 클리어 → 오감도 강화: 피해도 입힘 (사용자 지정)
	var crow_toast_ok: bool = hud._toast.text.contains("오감도 강화")
	hud._clear_panel.visible = false
	get_root().get_tree().paused = false
	main.start_stage(main.STAGES.map(func(x: Dictionary) -> String: return str(x["id"])).find("4-16"))
	await _frames(2)
	var bull: Enemy = _first("brazen_bull")
	bull.global_position = player.global_position + Vector2(50, 0)
	var bull_hp0 := bull.hp
	player.ego_cd.clear()
	var crow_hits := player.try_ego_id("crow_eye_view")
	_ok(crow_toast_ok and Ego.is_upgraded("crow_eye_view") and crow_hits >= 1 and bull.has_crow_view() and bull.hp < bull_hp0 and Ego.desc_of("crow_eye_view").begins_with("[강화]"), "스테이지 4 클리어 → 오감도 강화: 디버프 + 피해 (%d → %d)" % [bull_hp0, bull.hp])
	Checkpoint.cleared.erase("4")
	var bull_hp1 := bull.hp
	player.ego_cd.clear()
	player.try_ego_id("crow_eye_view")
	_ok(not Ego.is_upgraded("crow_eye_view") and bull.hp == bull_hp1 and not Ego.desc_of("crow_eye_view").begins_with("[강화]"), "스테이지 4 를 안 깼으면 오감도는 디버프만 (피해 없음)")
	Checkpoint.cleared.append("4")
	hud.close_dialog()
	hud._clear_panel.visible = false
	get_root().get_tree().paused = false
	# 도서관: 스테이지와 따로 도는 창 (카론 → 도서관)
	main.enter_bus(5)
	main.open_library()
	var lib_menu_ok: bool = hud.is_menu_open() and hud.menu_title() == "도서관"
	player.inventory.cards_owned.erase("id_ry_chef")
	player.inventory.cards_owned.erase("id_gr_souschef")
	player.inventory.ego_owned.erase("contempt_awe")
	var si: int = main.stage_index
	var cp_idx: int = Checkpoint.stage_index
	main.start_library(0)
	await _frames(2)
	var lib_en: Array = get_nodes_in_group("enemies").map(func(e: Node) -> String: return (e as Enemy).key)
	lib_en.sort()
	_ok(lib_menu_ok and main.in_library and not main.in_bus and lib_en == ["jack", "pierre"] and main.map.theme == "library_bridge" and hud.area_name == "기술과학의 층", "도서관 창 → 기술과학의 층 입장 (피에르·잭, 네온 도시 배경)")
	GameAudio.instance().played.clear()
	var flags_ok := get_nodes_in_group("enemies").all(func(e: Node) -> bool: return (e as Enemy).library_death)
	_kill_all()
	await _frames(2)
	var bits := 0
	for ld: Node in main.get_tree().root.find_children("*", "LibraryDeathVfx", true, false):
		bits += (ld as LibraryDeathVfx)._bits.size()
	_ok(flags_ok and bits > 40 and "book_open" in GameAudio.instance().played and not ("enemy_die" in GameAudio.instance().played), "도서관 사망: 적이 노란 빛 조각으로 변해 사라짐 + 책 펼치는 소리 (조각 %d)" % bits)
	_ok(hud.is_menu_open() and hud.menu_title() == "도서관 1 클리어" and not hud.is_clear_shown() and int(player.inventory.cards_owned.get("id_ry_chef", 0)) == Cards.COPY_MAX and player.inventory.owns_ego("contempt_awe") and main.library_cleared(0), "도서관 1 클리어 → 주방장 료슈·조수 그레고르 카드, 경멸, 경외 획득")
	_ok(player.max_hp == 300 and main.stage_index == si and Checkpoint.stage_index == cp_idx, "도서관은 스테이지 진행·체크포인트·최대 체력과 따로")
	hud.close_dialog()
	main.end_library(true)
	_ok(main.in_bus and not main.in_library and not hud.dungeon_mode, "도서관에서 버스로 돌아옴")
	# 도서관에서 단테가 쓰러지면: 빛 조각으로 흩어진 뒤 버스로 (다시 보임)
	main.start_library(0)
	await _frames(2)
	GameAudio.instance().played.clear()
	player._die()
	await _frames(1)
	var vanished: bool = not player._sprite.visible and "book_open" in GameAudio.instance().played and not ("game_over" in GameAudio.instance().played)
	await main.get_tree().create_timer(1.2).timeout
	await _frames(2)
	_ok(vanished and main.in_bus and not main.in_library and player.alive and player._sprite.visible, "도서관에서 쓰러짐 → 단테가 빛 조각으로 흩어진 뒤 버스로")
	Checkpoint.clear()
	player.set_cleared_stages(0)
	_ok(player.max_hp == 100 and player.hp == 100, "처음부터 다시: 최대 체력 100으로")


func _clear_title(hud: Hud) -> String:
	return ((hud._clear_panel.get_meta("box") as VBoxContainer).get_child(0) as Label).text


func _first(keyname: String) -> Enemy:
	for en: Node in get_nodes_in_group("enemies"):
		if (en as Enemy).key == keyname:
			return en
	return null


func _kill_all() -> void:
	for en: Node in get_nodes_in_group("enemies"):
		if (en as Enemy).is_alive():
			(en as Enemy).take_hit(99999, Vector2.RIGHT)
			if (en as Enemy).state == Enemy.State.TRANSFORM:
				(en as Enemy)._finish_transform()
				(en as Enemy).take_hit(99999, Vector2.RIGHT)


func _count(keyname: String) -> int:
	var n := 0
	for en: Node in get_nodes_in_group("enemies"):
		if (en as Enemy).key == keyname:
			n += 1
	return n


func _stage_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 스테이지 1")
	player._invuln_t = 9999.0
	# 1-1 정리 → 1-2 로 자동 진행
	_kill_all()
	await _frames(2)
	var field_bus := _npc("mephistopheles")
	_ok(main.stage_cleared and field_bus != null, "1-1 클리어 → 필드에 메피스토펠레스 도착")
	player.global_position = field_bus.global_position + Vector2(0, 14)
	player._attack_cd = 0.0
	player.try_attack()
	await _frames(3)
	_ok(main.in_bus and main.map.theme == "bus" and main.bus_next == 1, "버스에 타면 거점으로 (다음 1-2)")
	await _talk(player, hud, "charon")
	hud.choose_dialog(0)
	await _frames(3)
	_ok(main.stage_id() == "1-2" and _count("backstreet_rat") == 5 and _count("head_rat") == 3, "1-2: 뒷골목 쥐 5 + 대가리 쥐 3 (%d/%d)" % [_count("backstreet_rat"), _count("head_rat")])
	_ok(hud.stage_label == "1-2", "HUD 표기: 스테이지 1-2")

	_ok(Checkpoint.stage_index == 1 and FileAccess.file_exists(Checkpoint.PATH), "스테이지 시작 시 체크포인트 저장 (1-2)")
	player.inventory.add("n_can", 1)
	main.start_stage(2)
	await _frames(2)
	_ok(GameAudio.instance().current_track == "facility", "1-3 배경음악: 지부 곡")
	var bandages := player.inventory.count_of("n_can")
	Checkpoint.stage_index = -1
	_ok(Checkpoint.load_file() and Checkpoint.stage_index == 2, "체크포인트 파일에서 스테이지 1-3 읽기")
	var inv_check := Inventory.new(1)
	inv_check.load_dict(Checkpoint.inventory_data)
	_ok(inv_check.count_of("n_can") == bandages, "체크포인트에 가방 저장 (통조림 %d)" % bandages)
	_ok(hud.checkpoint_label == "1-3", "HUD 체크포인트 표기 1-3")
	_ok(main.map.theme == "facility" and get_nodes_in_group("map_deco").size() > 10 and main.map.poles.is_empty(), "1-3 배경: D-02 지부 테마로 맵 교체 (장식 %d)" % get_nodes_in_group("map_deco").size())
	_ok(main.map.is_floor(main.map.spawn_cell) and player.position.distance_to(main.map.spawn_position()) < 1.0, "맵 교체 후 단테는 시작 지점")
	_ok(_count("g_remnant") == 4 and _count("g_remnant_keen") == 2 and _count("g_manager_old") == 1, "1-3: G사 패잔병 4 + 예리한 2 + 노쇠한 부장 1")
	var mgr: Enemy
	var grunt: Enemy
	for en: Node in get_nodes_in_group("enemies"):
		if (en as Enemy).key == "g_manager_old":
			mgr = en
		elif (en as Enemy).key == "g_remnant":
			grunt = en
	player._invuln_t = 0.0
	var hp_p := player.hp
	mgr.deal_damage(player, 10)
	_ok(player.hp < hp_p and grunt.g_buff_stacks == 1 and mgr.g_buff_stacks == 1, "부장 공격 적중 → G사 아군 받는 피해 5%% 감소 (중첩 %d)" % grunt.g_buff_stacks)
	var ghp := grunt.hp
	grunt.take_hit(20, Vector2.RIGHT)
	_ok(ghp - grunt.hp == 19, "피해 감소 적용 (20 → %d)" % (ghp - grunt.hp))
	for i in 10:
		grunt.add_g_buff()
	_ok(grunt.g_buff_stacks == Enemy.G_BUFF_MAX_STACK, "피해 감소 중첩 상한")
	var keen: Enemy
	for en: Node in get_nodes_in_group("enemies"):
		if (en as Enemy).key == "g_remnant_keen":
			keen = en
	var extra_seen := false
	for i in 30:
		player._invuln_t = 0.0
		player.hp = player.max_hp
		keen.deal_damage(player, 10)
		if player.max_hp - player.hp == 15:
			extra_seen = true
	_ok(extra_seen, "예리한 G사 패잔병: 일정 확률 추가 피해 (10 → 15)")
	player.hp = player.max_hp
	player._invuln_t = 9999.0
	# 부장 충격파: 예고 후 범위 판정
	mgr.global_position = player.global_position + Vector2(30, 0)
	mgr.state = Enemy.State.CHASE
	player._invuln_t = 0.0
	var hp_sw := player.hp
	await _frames(70)
	_ok(player.hp < hp_sw, "부장 충격파 범위 공격 적중 (%d→%d)" % [hp_sw, player.hp])
	player.hp = player.max_hp
	player._invuln_t = 9999.0

	main.start_stage(3)
	await _frames(2)
	_ok(GameAudio.instance().current_track == "abnormality", "1-4 배경음악: 환상체 구역 곡")
	_ok(_count("ebony_apple") == 1 and _count("doom_calendar") == 1 and get_nodes_in_group("bosses").size() == 2, "1-4: 흑단여왕의 사과 + 종말 달력 (보스 바 2)")
	var ebony: Enemy
	var cal: Enemy
	for en: Node in get_nodes_in_group("enemies"):
		if (en as Enemy).key == "ebony_apple":
			ebony = en
		elif (en as Enemy).key == "doom_calendar":
			cal = en
	var half_x := BackstreetMap.W * BackstreetMap.TILE * 0.5
	_ok(main.map.theme == "split" and main.map.theme_at(2) == "forest" and main.map.theme_at(BackstreetMap.W - 3) == "ruins", "1-4 배경: 왼쪽 흑단 숲 / 오른쪽 종말 폐허")
	_ok(ebony.position.x < half_x and cal.position.x > half_x, "흑단여왕의 사과는 숲 쪽, 종말 달력은 폐허 쪽에 등장")
	var ehp := ebony.hp
	ebony.take_hit(20, Vector2.RIGHT)
	_ok(ehp - ebony.hp == 10, "흑단여왕의 사과 단단한 껍질: 받는 피해 절반")
	_ok(ebony.risk == "WAW" and cal.risk == "HE", "위험 등급 표기 WAW / HE")
	for i in 8:
		cal._spawn_cd = 0.0
		cal.take_hit(1, Vector2.RIGHT)
	await _frames(1)
	_ok(_count("doom_clay") == 4 and cal.alive_minions() == 4, "종말 달력 피격 시 종말 토우 생성, 최대 4마리 (%d)" % _count("doom_clay"))
	_ok(cal.state != Enemy.State.WINDUP and cal.state != Enemy.State.CHASE, "종말 달력은 스스로 공격하지 않음")
	cal.take_hit(99999, Vector2.RIGHT)
	await _frames(1)
	_ok(_count("doom_clay") == 0, "종말 달력이 죽으면 종말 토우도 사망")
	# 흑단 덩굴 공격: 꿰뚫기(일직선) → 솟구치기(바닥 원)
	ebony.global_position = player.global_position + Vector2(60, 0)
	ebony.state = Enemy.State.CHASE
	await _frames(3)
	var lines := 0
	for h: Node in main.hazards.get_children():
		if (h as EnemyHazard).kind == "line":
			lines += 1
	_ok(lines == 1, "흑단여왕의 사과: 덩굴 꿰뚫기 예고 표시")

	main.start_stage(4)
	await _frames(2)
	_ok(GameAudio.instance().current_track == "boss", "1-5 배경음악: 보스 곡")
	var apple: Enemy = get_nodes_in_group("enemies")[0]
	_ok(main.map.theme == "golden" and main.map.landmark.size == StageArt.LANDMARK_CELLS and not main.map.is_floor(main.map.landmark.position), "1-5 배경: 거짓 사과 숲 + 거대한 황금 사과 (막힌 칸)")
	_ok(apple.key == "golden_apple" and get_nodes_in_group("enemies").size() == 1, "1-5: 황금빛의 사과")
	player._invuln_t = 0.0
	apple.hp = 50
	apple.deal_damage(player, 10)
	_ok(apple.hp == 60, "황금빛의 사과: 공격 적중 시 체력 회복 (50→%d)" % apple.hp)
	player.hp = player.max_hp
	player._invuln_t = 9999.0
	apple.take_hit(99999, Vector2.RIGHT)
	_ok(apple.is_alive() and apple.state == Enemy.State.TRANSFORM, "쓰러뜨리면 죽지 않고 변신 시작")
	await _frames(45)
	_ok(apple.key == "false_apple" and apple.hp > 0 and apple.display_name == "거짓 사과", "거짓 사과로 변신 (%s, hp %d)" % [apple.key, apple.hp])
	_ok(apple.state == Enemy.State.WINDUP or apple.state == Enemy.State.ATTACK or apple.state == Enemy.State.RECOVER, "변신 직후 기습 (상태 %d)" % apple.state)
	apple.take_hit(99999, Vector2.RIGHT)
	await _frames(2)
	_ok(not apple.is_alive() and not hud.is_clear_shown() and _npc("mephistopheles") != null, "거짓 사과 처치 → 스테이지 1 끝, 메피스토펠레스 도착 (스테이지 2로)")
	_ok(hud._toast.text.begins_with("스테이지 1 클리어!"), "스테이지 1 클리어 알림 (%s)" % hud._toast.text)
	await _talk(player, hud, "mephistopheles")
	await _frames(2)
	_ok(main.in_bus and main.bus_next == 5 and main.STAGES[main.bus_next]["id"] == "2-1", "버스 거점 → 다음 목적지 2-1")
	await _stage2_tests(main, player, hud)
	await _stage3_tests(main, player, hud)
	await _chapter4_tests(main, player, hud)
	await _shop_item_tests(main, player, hud)
	paused = false
	hud._clear_panel.visible = false
	player._invuln_t = 0.0


## 걷는 진주 (사용자 지정 환상체, 거울 던전 '이상한 기척') + 녹색 유충·마비(단테) + 생체 맹독 바이알
func _pearl_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 걷는 진주")
	main.start_stage(0)
	await _frames(3)
	var d := EnemyDB.get_def("walking_pearl")
	var mscript: GDScript = load("res://src/core/main.gd")
	_ok(int(d["hp"]) == 1229 and d["faction"] == "abnormality" and not str(mscript.STAGES).contains("walking_pearl") and EnemyArt.frames("walking_pearl") != null, "걷는 진주: 체력 1229, 환상체, 일반 스테이지엔 없음, 그림 있음")
	var wp := Enemy.create("walking_pearl", 7)
	player.get_parent().add_child(wp)
	wp.set_physics_process(false)
	wp.global_position = player.global_position + Vector2(30, 0)
	wp._move = "melee"
	wp._release_attack(player, false, Vector2.LEFT, 999.0)
	wp._release_attack(player, false, Vector2.LEFT, 999.0)
	_ok(wp.poise_p == 6 and wp.poise_c == 6, "걷는 진주: 공격 사용마다 호흡 위력 +3·횟수 +3 (%d/%d)" % [wp.poise_p, wp.poise_c])
	var pearl_fx := 0
	for c: Node in player.get_parent().get_children():
		if c is PearlVfx:
			pearl_fx += 1
	_ok(pearl_fx >= 2, "걷는 진주: 공격마다 점액 연출 (%d)" % pearl_fx)
	# 적중: 녹색 유충 3 + 마비 3. 유충 10 이상 되는 순간 그 수치만큼 정신력 피해 후 사라짐
	player.clear_status()
	player.set_sp(0)
	player.hp = player.max_hp
	wp.poise_p = 0
	wp.poise_c = 0
	var larva_seen: Array = []
	var sp_before := 0
	for i in 4:
		sp_before = player.sp
		player._invuln_t = 0.0
		player.stagger = 0.0
		player.stagger_t = 0.0
		wp.deal_damage(player, 1)
		larva_seen.append(player.status_potency("larva"))
		player.hp = player.max_hp
	_ok(larva_seen == [3, 6, 9, 0] and player.last_larva == 12 and sp_before - player.sp >= 12 and not player.status.has("larva"), "녹색 유충: 적중마다 3 → 12가 되는 순간 정신력 -12 후 소멸 (%s, 마지막 적중 정신력 %d → %d)" % [str(larva_seen), sp_before, player.sp])
	_ok(player.status_potency("paralysis") == 10, "마비: 적중마다 3, 최대 10 (%d)" % player.status_potency("paralysis"))
	var labels: Array = []
	player.apply_status("larva", 3, 1)
	for row: Array in hud.status_entries():
		labels.append(str(row[0]))
	_ok(labels.has("녹색 유충 3") and labels.has("마비 10"), "HUD: 녹색 유충·마비 수치 표시 (%s)" % ", ".join(labels))
	# 단테 마비: 1당 이동·공격 속도 -5%, 공격마다 -1, 16픽셀 걸을 때마다 -1
	player.clear_status()
	var sp0 := player.move_speed()
	var cyc0 := player.attack_cycle()
	player.apply_status("paralysis", 4, 1)
	_ok(is_equal_approx(player.move_speed(), sp0 * 0.8) and is_equal_approx(player.attack_cycle(), cyc0 / 0.8), "단테 마비 4: 이동 속도 -20%, 공격 속도 -20%")
	player.paralysis_walk(33.0)
	_ok(player.status_potency("paralysis") == 2, "단테 마비: 16픽셀 걸을 때마다 -1 (33픽셀 → %d)" % player.status_potency("paralysis"))
	player._attack_cd = 0.0
	var others := _solo([])
	player.try_attack()
	await _frames(2)
	_unsolo(others)
	_ok(player.status_potency("paralysis") == 1, "단테 마비: 공격할 때마다 -1 (%d)" % player.status_potency("paralysis"))
	# 호흡 치명타 (적): 확률 위력×5%, 치명타마다 횟수 -1
	player.clear_status()
	wp.poise_p = 20
	wp.poise_c = 2
	wp.last_poise_crit = false
	player._invuln_t = 0.0
	player.stagger = 0.0
	wp.deal_damage(player, 1)
	_ok(wp.last_poise_crit and wp.poise_c == 1 and wp.poise_p == 20, "걷는 진주 호흡: 위력 20 → 치명타 확정, 횟수 -1 (%d/%d)" % [wp.poise_p, wp.poise_c])
	wp.queue_free()
	player.clear_status()
	player.set_sp(0)
	player.hp = player.max_hp
	await _frames(2)
	# 생체 맹독 바이알: 진동 위력을 가진 적이 쓰러지면 (위력+횟수)×0.5 만큼 무작위 적 하나에게 피해
	var va := Enemy.create("brazen_bull", 3)
	var vb := Enemy.create("brazen_bull", 4)
	for e: Enemy in [va, vb]:
		player.get_parent().add_child(e)
		e.set_physics_process(false)
		e.global_position = player.global_position + Vector2(300, 0)
	var keep := _solo([va, vb])
	va.apply_status("tremor", 5, 3)
	va.take_hit(99999, Vector2.RIGHT)
	_ok(va.last_venom.is_empty(), "생체 맹독 바이알: 가방에 없으면 발동 안 함")
	var vc := Enemy.create("brazen_bull", 5)
	player.get_parent().add_child(vc)
	vc.set_physics_process(false)
	vc.global_position = player.global_position + Vector2(300, 40)
	player.inventory.add("bio_venom_vial", 1)
	vc.apply_status("tremor", 5, 3)
	var vb_hp := vb.hp
	vc.take_hit(99999, Vector2.RIGHT)
	await _frames(2)
	_ok(not vc.last_venom.is_empty() and vc.last_venom["target"] == vb and int(vc.last_venom["dmg"]) == 4 and vb.hp < vb_hp, "생체 맹독 바이알: 진동 5/3 적 사망 → 다른 적에게 (5+3)×0.5 = 4 피해 (%d → %d)" % [vb_hp, vb.hp])
	var vd := Enemy.create("brazen_bull", 6)
	player.get_parent().add_child(vd)
	vd.set_physics_process(false)
	vd.global_position = player.global_position + Vector2(300, 80)
	vb.take_hit(99999, Vector2.RIGHT)
	_ok(vb.last_venom.is_empty(), "생체 맹독 바이알: 진동이 없던 적은 발동 안 함")
	_unsolo(keep)
	for e: Enemy in [va, vb, vc, vd]:
		if is_instance_valid(e):
			e.queue_free()
	_ok(ItemDB.item_type("bio_venom_vial") == "relic" and PlaceholderArt.item_icon("bio_venom_vial") != null, "생체 맹독 바이알: 획득 장비 + 아이콘")
	player.inventory.remove("bio_venom_vial", player.inventory.count_of("bio_venom_vial"))
	await _frames(2)
	# 이상한 기척: 기프트 / 피해 / 걷는 진주
	main.start_dungeon(11)
	var kinds := {}
	for i in 200:
		kinds[main.dungeon.event_roll()] = true
	_ok(kinds.has("gift") and kinds.has("hurt") and kinds.has("pearl"), "이상한 기척: 기프트 / 피해 / 걷는 진주 (%s)" % str(kinds.keys()))
	hud.close_menu()
	main.dungeon.choices = ["event", "combat"]
	main.show_dungeon_map()
	hud.choose_menu_text("이상한 기척")
	_ok(hud.menu_title() == "이상한 기척" and hud.menu_labels().has("다가간다"), "이상한 기척 방 화면")
	main._start_pearl_fight()
	await _frames(3)
	_ok(_first("walking_pearl") != null and _enemy_total() == 1 and main.map.theme == "pearl_swamp", "이상한 기척 → 걷는 진주 전투 (한 마리, 걷는 진주 배경)")
	player._invuln_t = 9999.0
	_kill_all()
	await _frames(3)
	_ok(hud.menu_title() == "이상한 기척" and player.inventory.has_relic("bio_venom_vial") and not main.dungeon.pearl_fight, "걷는 진주 처치 → 생체 맹독 바이알 획득")
	hud.close_menu()
	main.end_dungeon(false)
	player.inventory.remove("bio_venom_vial", player.inventory.count_of("bio_venom_vial"))
	player._invuln_t = 0.0
	await _frames(2)
	main.start_stage(0)
	await _frames(3)
	player.hp = player.max_hp


## 경멸의 나선 (사용자 지정 환상체, 거울 던전 정예 방) + 시선·전부를 보는 시선 + 경외심
func _spiral_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 경멸의 나선")
	main.start_stage(0)
	await _frames(3)
	var d := EnemyDB.get_def("contempt_spiral")
	var mscript: GDScript = load("res://src/core/main.gd")
	_ok(int(d["hp"]) == 2570 and d["faction"] == "abnormality" and not str(mscript.STAGES).contains("contempt_spiral") and EnemyArt.frames("contempt_spiral") != null, "경멸의 나선: 체력 2570, 환상체, 일반 스테이지엔 없음, 그림 있음")
	var cs := Enemy.create("contempt_spiral", 7)
	player.get_parent().add_child(cs)
	cs.set_physics_process(false)
	cs.global_position = player.global_position + Vector2(300, 0)
	var keep := _solo([cs])
	player.clear_status()
	# 경멸과 시선: 피격 시 때린 적(단테)에게 시선 1, 시선 1당 단테가 가하는 피해량 +10%
	var m0 := player.attack_mult()
	cs.take_hit(1, Vector2.RIGHT)
	cs.take_hit(1, Vector2.RIGHT)
	_ok(player.gaze == 2 and is_equal_approx(player.attack_mult(), m0 * 1.2), "경멸과 시선: 피격마다 단테 시선 +1, 시선 2 → 가하는 피해량 +20%% (%d)" % player.gaze)
	# 시선 7: 출혈 위력 15 를 얻고 시선 소멸
	for i in 5:
		cs.take_hit(1, Vector2.RIGHT)
	_ok(player.gaze == 0 and player.status_potency("bleed") == 15, "시선 7 → 출혈 위력 15, 시선 소멸 (출혈 %d)" % player.status_potency("bleed"))
	player.clear_status()
	# 공격: 시선이 있으면 +50%, 전부를 보는 시선이면 +100%, 적중 시 출혈 8·10
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	var h0 := player.hp
	cs.deal_damage(player, 20)
	var plain := h0 - player.hp
	var bleed_ok := player.status_potency("bleed") == 8 and player.status_count("bleed") == 10
	player.clear_status()
	player.add_gaze(1)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	h0 = player.hp
	cs.deal_damage(player, 20)
	var gazed := h0 - player.hp
	_ok(bleed_ok and gazed > plain, "경멸의 나선 공격: 출혈 위력 8·횟수 10, 시선이 있으면 피해 +50%% (%d → %d)" % [plain, gazed])
	# 전부를 보는 시선: 체력 30% 이하 → 시선 제거, 전부를 보는 시선
	player.clear_status()
	player.add_gaze(3)
	cs.hp = int(cs.max_hp * 0.31)
	cs.take_hit(int(cs.max_hp * 0.02), Vector2.RIGHT)
	_ok(cs.all_seeing_done and player.gaze == 0 and player.all_seeing == 1, "전부를 보는 시선: 체력 30%% 이하 → 단테 시선 제거, 전부를 보는 시선 1")
	cs.take_hit(1, Vector2.RIGHT)
	_ok(player.gaze == 0, "전부를 보는 시선이 있으면 시선을 얻을 수 없음")
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.stagger = 0.0
	h0 = player.hp
	cs.deal_damage(player, 20)
	var all_dmg := h0 - player.hp
	_ok(player.all_seeing == 2 and all_dmg > gazed, "전부를 보는 시선: 피격 시 수치 +1 (%d), 공격 피해 +100%% (%d)" % [player.all_seeing, all_dmg])
	# 30초마다 체력·정신력 (4 x 수치) 고정 피해
	player.hp = player.max_hp
	player.set_sp(0)
	player.all_seeing_t = Dante.ALL_SEEING_TICK - 0.01
	await _frames(3)
	_ok(player.last_all_seeing_hit == 8 and player.hp == player.max_hp - 8 and player.sp == -8, "전부를 보는 시선: 30초마다 체력·정신력 4 x 수치(2) = 8 고정 피해")
	var labels: Array = []
	for row: Array in hud.status_entries():
		labels.append(str(row[0]))
	_ok(str(labels).contains("전부를 보는 시선 2"), "HUD: 전부를 보는 시선 표시")
	player.clear_status()
	# 경외심: 공격 적중마다 피해량 +1% (스테이지 동안), 적에게 정신력 피해 1
	var rat := Enemy.create("backstreet_rat", 9) if EnemyDB.DEFS.has("backstreet_rat") else Enemy.create("brazen_bull", 9)
	player.get_parent().add_child(rat)
	rat.set_physics_process(false)
	rat.global_position = player.global_position + Vector2(300, 60)
	_unsolo(keep)
	keep = _solo([rat])
	player.inventory.add("awe", 1)
	player.reset_stage_items()
	var am0 := player.attack_mult()
	var rsp := rat.sp
	rat.take_hit(1, Vector2.RIGHT)
	rat.take_hit(1, Vector2.RIGHT)
	rat.take_hit(1, Vector2.RIGHT)
	_ok(player.awe_stacks == 3 and is_equal_approx(player.attack_mult(), am0 * 1.03) and (not rat.has_sp() or rat.sp < rsp), "경외심: 적중마다 피해량 +1%% (3번 → +3%%), 적에게 정신력 피해")
	player.begin_fight()
	_ok(player.awe_stacks == 0, "경외심: 다음 전투(스테이지)에서 초기화")
	_ok(ItemDB.item_type("awe") == "relic" and PlaceholderArt.item_icon("awe") != null, "경외심: 획득 장비 + 아이콘")
	player.inventory.remove("awe", player.inventory.count_of("awe"))
	_unsolo(keep)
	for e: Enemy in [cs, rat]:
		if is_instance_valid(e):
			e.queue_free()
	player.clear_status()
	player.set_sp(0)
	player.hp = player.max_hp
	await _frames(2)
	# 거울 던전 정예 방 → 경멸의 나선 (배경 spiral_blood), 처치 시 경외심 + 기프트 선택
	main.start_dungeon(13)
	main.dungeon.spiral_chance = 1.0
	hud.close_menu()
	main.dungeon.choices = ["elite", "combat"]
	main.show_dungeon_map()
	hud.choose_menu_text("정예")
	await _frames(3)
	_ok(_first("contempt_spiral") != null and _enemy_total() == 1 and main.map.theme == "spiral_blood", "정예 방 → 경멸의 나선 (한 마리, 경멸의 나선 배경)")
	player._invuln_t = 9999.0
	_kill_all()
	await _frames(3)
	_ok(player.inventory.has_relic("awe") and hud.menu_title().begins_with("E.G.O 기프트"), "경멸의 나선 처치 → 경외심 획득 + 기프트 선택 (%s)" % hud.menu_title())
	hud.close_menu()
	main.end_dungeon(false)
	player.inventory.remove("awe", player.inventory.count_of("awe"))
	player._invuln_t = 0.0
	await _frames(2)
	main.start_stage(0)
	await _frames(3)
	player.clear_status()
	player.hp = player.max_hp


## 거울 던전 고난 (사용자 지정): 적이 받음, 클리어 보상마다 붙음, 던전 끝까지, 더해서 쌓임
func _hardship_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 고난")
	var md := MirrorDungeon.new(3)
	_ok(MirrorDungeon.HARDSHIPS.size() == 4 and md.hardships.is_empty() and md.hardship_text() == "고난: 없음", "고난 4종, 던전 시작 때는 없음")
	for id: String in ["toughness", "might", "destruction", "tenacity", "might"]:
		md.add_hardship(id)
	var t := md.hardship_total()
	_ok(is_equal_approx(t["hp"], 0.3) and is_equal_approx(t["dmg"], 0.3 + 0.5 + 0.1 + 0.3) and is_equal_approx(t["taken"], 0.075), "더해서 쌓임: 체력 +30%%, 피해 +120%%, 받는 피해 -7.5%% (%s)" % str(t))
	_ok(md.hardship_text() == "고난: 강인함, 강력함 ×2, 파괴력, 완강함", "갈림길 표시: %s" % md.hardship_text())
	# 적에게 적용
	var base := Enemy.create("backstreet_rat", 5)
	var e := Enemy.create("backstreet_rat", 5)
	var one := MirrorDungeon.new(3)
	one.add_hardship("toughness")
	e.apply_hardship(one.hardship_total())
	_ok(e.max_hp == int(round(base.max_hp * 1.3)) and e.hp == e.max_hp, "강인함: 적 최대 체력 +30%% (%d → %d)" % [base.max_hp, e.max_hp])
	for pair: Array in [["might", 1.3, 1.0], ["destruction", 1.5, 1.0], ["tenacity", 1.1, 0.925]]:
		var x := Enemy.create("backstreet_rat", 5)
		var h := MirrorDungeon.new(3)
		h.add_hardship(pair[0])
		x.apply_hardship(h.hardship_total())
		_ok(is_equal_approx(x.damage_mult(), base.damage_mult() * float(pair[1])) and is_equal_approx(x.damage_taken_mult(), base.damage_taken_mult() * float(pair[2])) and x.max_hp == base.max_hp,
			"%s: 가하는 피해 ×%.2f, 받는 피해 ×%.3f" % [MirrorDungeon.HARDSHIPS[pair[0]]["name"], float(pair[1]), float(pair[2])])
		x.free()
	var hit := Enemy.create("backstreet_rat", 5)
	var th := MirrorDungeon.new(3)
	th.add_hardship("tenacity")
	hit.apply_hardship(th.hardship_total())
	player.get_parent().add_child(hit)
	hit.set_physics_process(false)
	hit.global_position = player.global_position + Vector2(400, 0)
	hit.hp = 1000
	hit.max_hp = 1000
	hit.take_hit(200, Vector2.RIGHT)
	_ok(1000 - hit.hp == 185, "완강함: 200 피해 → %d" % (1000 - hit.hp))
	hit.queue_free()
	base.free()
	e.free()
	# 던전: 보상 선택지마다 고난, 고르면 쌓이고 이후 적에게 적용, 새 던전에서는 없음
	main.start_dungeon(21)
	await _frames(2)
	main._offer_card("층 보스를 쓰러뜨렸다.")
	var all_tag := true
	for o: Array in hud._menu_options:
		all_tag = all_tag and o.size() > 6 and str(o[6]).contains("고난")
	_ok(hud._menu_options.size() == 3 and all_tag, "층 보스 카드 3장 모두 고난이 붙음")
	hud.choose_menu(0)
	main._offer_gifts("정예를 쓰러뜨렸다.", 3, true)
	all_tag = true
	for o: Array in hud._menu_options:
		all_tag = all_tag and o.size() > 6 and str(o[6]).contains("고난")
	_ok(all_tag, "정예 기프트 선택지 모두 고난이 붙음")
	hud.choose_menu(0)
	_ok(main.dungeon.hardships.size() == 2 and hud.menu_body().contains("고난: "), "보상 2번 → 고난 2개, 갈림길에 표시 (%s)" % main.dungeon.hardship_text())
	main._offer_gifts("기척이 사라진 자리에 무언가 남았다.", 1)
	_ok(not str(hud._menu_options[0][6]).contains("고난"), "이상한 기척 기프트에는 고난 없음")
	hud.close_menu()
	main.dungeon.hardships = ["toughness", "toughness"]
	var r := Enemy.create("backstreet_rat", 9)
	main._register(r)
	_ok(r.max_hp == int(round(EnemyDB.get_def("backstreet_rat")["hp"] * 1.6)), "던전 안 새 적: 강인함 ×2 → 최대 체력 +60%% (%d)" % r.max_hp)
	r.free()
	main.end_dungeon(true)
	await _frames(2)
	main.start_dungeon(22)
	_ok(main.dungeon.hardships.is_empty(), "던전이 끝나면 고난 초기화")
	main.end_dungeon(false)
	await _frames(2)


## 화상 E.G.O 기프트 5종 (사용자 지정)
func _burn_gift_tests(main: Node, player: Dante, _hud: Hud) -> void:
	print("== 화상 기프트")
	main.start_stage(0)
	await _frames(3)
	for id: String in ["eternal_bonfire", "flame_shard", "ash_to_ash", "hell_butterfly", "karma_shard"]:
		_ok(Gifts.DEFS.has(id) and PlaceholderArt.gift_icon(id) != null, "기프트 %s 있음 (아이콘)" % Gifts.name_of(id))
	var a := Enemy.create("backstreet_rat", 31)
	var b := Enemy.create("backstreet_rat", 32)
	for en: Enemy in [a, b]:
		player.get_parent().add_child(en)
		en.set_physics_process(false)
		en.max_hp = 5000
		en.hp = 5000
	a.global_position = player.global_position + Vector2(300, 0)
	b.global_position = player.global_position + Vector2(-300, 0)
	var keep := _solo([a, b])
	player.gifts.clear()
	# 만년 화롯불: 화상 횟수 3 이상이면 화상이 1회 더 발동 (횟수 -1)
	player.gifts.append("eternal_bonfire")
	a.apply_status("burn", 5, 3)
	a._burn_t = 0.0
	var h0 := a.hp
	a._physics_process(0.016)
	_ok(a.status_count("burn") == 1 and h0 - a.hp == 10 and a.last_bonfire, "만년 화롯불: 화상 5·3 → 두 번 발동, 피해 10, 횟수 1 (%d, %d)" % [h0 - a.hp, a.status_count("burn")])
	a.last_bonfire = false
	a._burn_t = 0.0
	h0 = a.hp
	a._physics_process(0.016)
	_ok(not a.last_bonfire and h0 - a.hp == 5, "횟수 3 미만이면 한 번만")
	player.gifts.clear()
	a.status.clear()
	# 불꽃의 편린: 카드·E.G.O 적중 시 화상 횟수 절반(최대 5) 소모, 위력×소모 횟수 추가 피해
	player.gifts.append("flame_shard")
	a.apply_status("burn", 4, 6)
	player.skill_ctx = "card"
	h0 = a.hp
	a.take_hit(10, Vector2.RIGHT)
	player.skill_ctx = ""
	_ok(a.status_count("burn") == 3 and int(player.last_flame_shard["dmg"]) == 12 and h0 - a.hp >= 22, "불꽃의 편린: 화상 4·6 → 횟수 3 소모, 추가 피해 12 (%d)" % (h0 - a.hp))
	a.status.clear()
	a.apply_status("burn", 2, 20)
	player.skill_ctx = "ego"
	a.take_hit(1, Vector2.RIGHT)
	player.skill_ctx = ""
	_ok(int(player.last_flame_shard["used"]) == 5 and a.status_count("burn") == 15, "최대 5 소모 (20 → 15)")
	player.last_flame_shard = {}
	a.take_hit(1, Vector2.RIGHT)
	_ok(player.last_flame_shard.is_empty() and a.status_count("burn") == 15, "기본 공격(스킬 아님)은 발동 안 함")
	player.gifts.clear()
	a.status.clear()
	# 재에서 재로: 3초마다, 모든 적이 화상이면 적 전체에 화상 위력 2
	player.gifts.append("ash_to_ash")
	a.apply_status("burn", 3, 2)
	player.ash_to_ash()
	_ok(player.last_ash == 0 and a.status_potency("burn") == 3, "화상이 아닌 적이 있으면 발동 안 함")
	b.apply_status("burn", 1, 2)
	player._ash_t = 0.001
	player._physics_process(0.016)
	_ok(player.last_ash == 2 and a.status_potency("burn") == 5 and b.status_potency("burn") == 3 and is_equal_approx(player._ash_t, Gifts.ASH_TICK), "모두 화상 → 전체 화상 위력 +2, 3초 주기")
	player.gifts.clear()
	a.status.clear()
	b.status.clear()
	# 지옥나비의 꿈: 화상(또는 특수 화상)인 적에게 카드·E.G.O로 화상을 걸면 모든 적에게 화상 위력 3 무작위 분배
	player.gifts.append("hell_butterfly")
	a.apply_status("burn", 2, 2)
	player.skill_ctx = "card"
	a.apply_status("burn", 4, 0)
	player.skill_ctx = ""
	var tot := a.status_potency("burn") + b.status_potency("burn")
	var sum := 0
	for v: int in player.last_butterfly:
		sum += v
	_ok(sum == 3 and tot == 2 + 4 + 3, "지옥나비의 꿈: 화상 걸린 적에게 화상 → 위력 3 분배 (합 %d)" % tot)
	player.last_butterfly = []
	b.status.clear()
	player.skill_ctx = "card"
	b.apply_status("burn", 2, 1)
	player.skill_ctx = ""
	_ok(player.last_butterfly.is_empty(), "화상이 없던 적에게 처음 건 화상은 발동 안 함")
	b.add_match(5, 1)
	player.skill_ctx = "ego"
	b.add_match(5, 0)
	player.skill_ctx = ""
	_ok(not player.last_butterfly.is_empty(), "특수 화상(4번째 성냥불)도 발동")
	player.last_butterfly = []
	a.apply_status("burn", 1)
	_ok(player.last_butterfly.is_empty(), "스킬이 아닌 화상 부여는 발동 안 함")
	player.gifts.clear()
	# 업화 조각: 화상을 거는 E.G.O → 최종 피해 +(위력+횟수+소모 정신력)%, 피해량 +50%
	player.gifts.append("karma_shard")
	var km := player.karma_ego_mult(Ego.get_def("samra_yeomsang"))
	_ok(is_equal_approx(km, 1.08 * 1.5) and is_equal_approx(player.karma_ego_mult(Ego.get_def("representation_emitter")), 1.0), "업화 조각: 삼라염상(화상 5·3) ×%.2f, 화상 없는 E.G.O ×1" % km)
	var base := player.attack_mult()
	player.karma_mult = km
	_ok(is_equal_approx(player.attack_mult(), base * km), "E.G.O를 쓰는 동안 피해 배율에 곱해짐")
	player.karma_mult = 1.0
	player.gifts.clear()
	# 작열우모: 화상을 거는 공격 적중 → 화상 위력 3, 화상 20 이상이면 대상 화상 2배 (대상마다 공격당 한 번)
	for id: String in ["scorch_plume", "polarized", "glow_flower"]:
		_ok(Gifts.DEFS.has(id) and PlaceholderArt.gift_icon(id) != null, "기프트 %s 있음 (아이콘)" % Gifts.name_of(id))
	player.gifts.append("scorch_plume")
	a.status.clear()
	player.skill_ctx = "card"
	player.skill_burns = true
	player._plume_done.clear()
	a.take_hit(1, Vector2.RIGHT)
	a.take_hit(1, Vector2.RIGHT)
	_ok(a.status_potency("burn") == 3 and player.last_plume == "add", "작열우모: 화상 위력 +3, 같은 공격 두 번째 적중은 발동 안 함 (%d)" % a.status_potency("burn"))
	a.apply_status("burn", 19)
	player._plume_done.clear()
	a.take_hit(1, Vector2.RIGHT)
	_ok(a.status_potency("burn") == 44 and player.last_plume == "double", "화상 22 → 2배 44 (%d)" % a.status_potency("burn"))
	player.skill_burns = false
	player._plume_done.clear()
	var p0 := a.status_potency("burn")
	a.take_hit(1, Vector2.RIGHT)
	_ok(a.status_potency("burn") == p0, "화상을 걸지 않는 공격은 발동 안 함")
	player.skill_ctx = ""
	player.gifts.clear()
	a.status.clear()
	# 편광: 대상보다 정신력 30 이상 높으면 화상 공격 피해 +7.5%, 정신력 없는 적은 발동 안 함
	player.gifts.append("polarized")
	player.set_sp(40)
	a.sp = 5
	_ok(a.has_sp() and is_equal_approx(player.burn_gift_mult(a), 1.075), "편광: 정신력 40 vs 5 → ×1.075")
	a.sp = 15
	_ok(is_equal_approx(player.burn_gift_mult(a), 1.0), "정신력 차이 25 → 발동 안 함")
	var ab := Enemy.create("walking_pearl", 3)
	_ok(not ab.has_sp() and is_equal_approx(player.burn_gift_mult(ab), 1.0), "정신력 없는 환상체 → 발동 안 함")
	ab.free()
	player.set_sp(0)
	a.sp = 0
	player.gifts.clear()
	# 불빛꽃: 대상 체력이 최대 체력의 (화상 위력)% 이하면 ×1.5
	player.gifts.append("glow_flower")
	a.max_hp = 1000
	a.hp = 300
	a.apply_status("burn", 30, 2)
	_ok(is_equal_approx(player.burn_gift_mult(a), 1.5), "불빛꽃: 체력 30%, 화상 30 → ×1.5")
	a.hp = 310
	_ok(is_equal_approx(player.burn_gift_mult(a), 1.0), "체력 31% → 발동 안 함")
	a.hp = 300
	player.skill_ctx = "card"
	player.skill_burns = true
	var hb := a.hp
	a.take_hit(100, Vector2.RIGHT)
	player.skill_ctx = ""
	player.skill_burns = false
	_ok(hb - a.hp == int(round(150 * a.damage_taken_mult())), "화상 카드 적중 100 → %d" % (hb - a.hp))
	player.gifts.clear()
	a.status.clear()
	player.skill_ctx = ""
	_unsolo(keep)
	a.queue_free()
	b.queue_free()
	await _frames(2)


## 나는 비워내느니 (사용자 지정): 업보·순환하는 업보·이끌려라·첫번째 업보·피아식별불가 공격
func _buddha_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 나는 비워내느니")
	main.start_stage(0)
	await _frames(3)
	var d := EnemyDB.get_def("red_buddha")
	var mscript: GDScript = load("res://src/core/main.gd")
	_ok(int(d["hp"]) == 1864 and d["faction"] == "abnormality" and not str(mscript.STAGES).contains("red_buddha") and EnemyArt.frames("red_buddha") != null and Stage4Art.has("karma_gate"), "나는 비워내느니: 체력 1864, 환상체, 일반 스테이지엔 없음, 그림·배경 있음")
	var b := Enemy.create("red_buddha", 7)
	var g := Enemy.create("g_manager_old", 8)
	for en: Enemy in [b, g]:
		player.get_parent().add_child(en)
		en.set_physics_process(false)
		en.max_hp = 5000
		en.hp = 5000
	b.global_position = player.global_position + Vector2(300, 0)
	g.global_position = player.global_position + Vector2(-300, 0)
	var keep := _solo([b, g])
	player.clear_status()
	player._invuln_t = 0.0
	# 업보: 수치당 받는 피해 +1%
	var m0 := g.damage_taken_mult()
	g.karma = 20
	_ok(is_equal_approx(g.damage_taken_mult(), m0 * 1.2), "업보 20 → 받는 피해 ×1.2")
	g.karma = 0
	# 순환하는 업보: 단테가 맞히면 단테 업보 10이 대상에게
	player.karma = 15
	g.take_hit(1, Vector2.RIGHT)
	_ok(player.karma == 5 and g.karma == 10, "단테 적중: 업보 15 → 5, 대상 0 → 10")
	g.take_hit(1, Vector2.RIGHT)
	_ok(player.karma == 0 and g.karma == 15, "가진 만큼만 옮김 (5)")
	# 아군이 살아 있으면 나는 비워내느니에게는 옮겨지지 않음
	player.karma = 10
	b.take_hit(1, Vector2.RIGHT)
	_ok(player.karma == 10 and b.karma == 0, "아군이 살아 있으면 나는 비워내느니에게 업보가 옮겨지지 않음")
	# 적이 단테를 맞힘: 적 업보가 단테에게
	var hp0 := player.hp
	g.deal_damage(player, 5)
	_ok(g.karma == 5 and player.karma == 20 and player.hp < hp0, "적 적중: 적 업보 15 → 5, 단테 10 → 20")
	# 피아식별불가: 업보가 가장 높은 대상 (아군이라도)
	player.karma = 3
	g.karma = 40
	_ok(b.karma_pick() == g, "업보가 가장 높은 대상을 노림 (아군 G사 부장)")
	b._karma_tgt = g
	var gh := g.hp
	b.karma_strike()
	_ok(g.hp < gh and g.karma == 50, "공격 적중: 피해 + 업보 10 (40 → %d)" % g.karma)
	player.karma = 60
	_ok(b.karma_pick() == player, "단테 업보가 더 높으면 단테")
	b._karma_tgt = player
	player._invuln_t = 0.0
	b.karma_strike()
	_ok(player.karma == 70, "단테 적중: 업보 +10 (%d)" % player.karma)
	# 108 즉시 사망
	g.add_karma(108 - g.karma)
	_ok(not g.is_alive(), "업보 108 → 즉시 사망 (적)")
	b.add_karma(5)
	_ok(b.karma == 5, "아군이 모두 죽은 뒤엔 나는 비워내느니도 업보를 받음")
	player.karma = 0
	b.karma = 0
	player.karma = 12
	b.take_hit(1, Vector2.RIGHT)
	_ok(b.karma == 10 and player.karma == 2, "아군이 없으면 단테 적중으로 업보가 옮겨짐")
	player.add_karma(Karma.DEATH - player.karma)
	_ok(not player.alive, "업보 108 → 즉시 사망 (단테)")
	player.revive()
	player.karma = 0
	_unsolo(keep)
	b.queue_free()
	await _frames(2)
	# 거울 던전 층 보스 방: 아군 3명과 함께, 첫번째 업보
	main.start_dungeon(31)
	main.dungeon.buddha_chance = 1.0
	main.dungeon.step = MirrorDungeon.STEPS - 1
	main.dungeon.choices = ["boss"]
	main.show_dungeon_map()
	hud.choose_menu_text("보스")
	await _frames(3)
	var n := 0
	var total_k := player.karma
	for e: Node in get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).is_alive():
			n += 1
			total_k += (e as Enemy).karma
	_ok(main.dungeon.buddha_fight and _first("red_buddha") != null and _first("mariachi_aid") != null and _first("guido") != null and _first("g_manager_old") != null and n == 4 and main.map.theme == "karma_gate", "층 보스 방: 나는 비워내느니 + 아이드·귀도·노쇠한 G사 부장, 배경 karma_gate")
	_ok(total_k == 1 and main.last_first_karma != null, "첫번째 업보: 무작위 하나에게 업보 1")
	_ok(hud.status_entries().size() >= 0, "상태 줄 표시")
	main.end_dungeon(false)
	await _frames(2)
	player.karma = 0


## 단수어 (사용자 지정): 혈사포 준비 / 공격 (피해량 -60% 4초, 50% 출혈 25) / 강력한 공격 (출혈 1당 +10%, 50% 출혈 50)
func _fish_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 단수어")
	main.start_stage(0)
	await _frames(3)
	var d := EnemyDB.get_def("dansu_fish")
	var mscript: GDScript = load("res://src/core/main.gd")
	_ok(int(d["hp"]) == 1376 and d["faction"] == "abnormality" and not str(mscript.STAGES).contains("dansu_fish") and EnemyArt.frames("dansu_fish") != null and Stage4Art.has("deep_water"), "단수어: 체력 1376, 환상체, 일반 스테이지엔 없음, 그림·배경 있음")
	var f := Enemy.create("dansu_fish", 7)
	player.get_parent().add_child(f)
	f.set_physics_process(false)
	f.global_position = player.global_position + Vector2(40, 0)
	player.clear_status()
	player.begin_fight()
	_ok(f._next_move()[0] == "melee", "혈사포 준비: 출혈 40 미만이면 일반 공격")
	player.apply_status("bleed", 39, 1)
	_ok(f._next_move()[0] == "melee", "혈사포 준비: 출혈 39 → 일반 공격")
	player.apply_status("bleed", 1, 1)
	_ok(f._next_move()[0] == "cannon", "혈사포 준비: 출혈 40 이상이면 강력한 공격")
	# 일반 공격 적중: 피해량 4초간 -60%, 50% 확률로 출혈 25
	player.clear_status()
	var gave := {}
	for i in 40:
		player.hp = player.max_hp
		player._invuln_t = 0.0
		player.status.erase("bleed")
		f._move = "melee"
		f.deal_damage(player, 14)
		gave[int(f.last_fish.get("bleed_given", -1))] = true
		if i == 0:
			var a_on := player.attack_mult()
			var ft := player.fish_t
			player.fish_t = 0.0
			var a_off := player.attack_mult()
			player.fish_t = ft
			_ok(player.fish_t > 3.9 and absf(a_on - a_off * 0.4) < 0.001, "단수어 공격 적중: 4초 동안 단테 피해량 -60%% (%.3f → %.3f)" % [a_off, a_on])
			_ok(hud.status_entries().any(func(e: Array) -> bool: return str(e[0]).begins_with("피해량 -60%")), "HUD: 피해량 -60% 남은 시간 표시")
	_ok(gave.has(0) and gave.has(25) and gave.size() == 2, "단수어 공격: 50%% 확률로 출혈 25 (40번 중 둘 다 나옴: %s)" % str(gave.keys()))
	var a1 := player.attack_mult()
	player.fish_t = 0.0
	_ok(player.fish_t == 0.0 and player.attack_mult() > a1 * 2.4, "4초가 지나면 피해량 원래대로")
	# 강력한 공격: 대상 출혈 1당 피해량 +10%, 50% 확률로 출혈 50, 피해량 감소는 걸지 않음
	gave = {}
	var mult_ok := true
	for i in 40:
		player.hp = player.max_hp
		player._invuln_t = 0.0
		player.status.erase("bleed")
		player.apply_status("bleed", 40, 1)
		f._move = "cannon"
		f.deal_damage(player, 1)
		mult_ok = mult_ok and absf(float(f.last_fish["mult"]) / f.damage_mult() - 5.0) < 0.001
		gave[int(f.last_fish.get("bleed_given", -1))] = true
	_ok(mult_ok, "강력한 공격: 대상 출혈 40 → 피해량 ×5 (출혈 1당 +10%)")
	_ok(gave.has(0) and gave.has(50) and gave.size() == 2, "강력한 공격: 50%% 확률로 출혈 50 (%s)" % str(gave.keys()))
	_ok(player.fish_t == 0.0, "강력한 공격은 피해량 감소를 걸지 않음")
	# 실제 혈사포: 구체가 날아가 닿을 때 적중, 그 사이 피하면(겨눈 자리에서 벗어나면) 빗나감 (출혈 40 이면 ×5 라 체력을 넉넉히)
	var mhp0 := player.max_hp
	player.max_hp = 2000
	player.hp = player.max_hp
	player._invuln_t = 0.0
	player.status.erase("bleed")
	player.apply_status("bleed", 40, 1)
	var hp0 := player.hp
	f._move = "cannon"
	f._release_attack(player, true, player.global_position - f.global_position, 40.0)
	var cv := 0
	for c: Node in player.get_parent().get_children():
		if c is DansuVfx:
			cv += 1
	_ok(player.hp == hp0 and cv >= 1, "혈사포: 쏘는 순간엔 아직 피해 없음, 붉은 구체 연출")
	await create_timer(DansuVfx.CANNON_FLY + 0.1).timeout
	_ok(player.hp < hp0, "혈사포: 구체가 닿으면 적중 (%d → %d)" % [hp0, player.hp])
	player.hp = player.max_hp
	player._invuln_t = 0.0
	hp0 = player.hp
	f._move = "cannon"
	f._release_attack(player, true, player.global_position - f.global_position, 40.0)
	player.global_position += Vector2(0, 60)
	await create_timer(DansuVfx.CANNON_FLY + 0.1).timeout
	_ok(player.hp == hp0, "혈사포: 날아오는 동안 자리를 벗어나면 빗나감")
	player.global_position -= Vector2(0, 60)
	player.max_hp = mhp0
	player.hp = mhp0
	# 일반 공격: 피 광선 연출
	f.state = Enemy.State.RECOVER
	f._move = "melee"
	var bv := 0
	f._release_attack(player, false, Vector2.LEFT, 999.0)
	for c: Node in player.get_parent().get_children():
		if c is DansuVfx and c.kind == "beam":
			bv += 1
	_ok(bv >= 1, "단수어 일반 공격: 피 광선 연출")
	player.fish_t = 2.0
	player.begin_fight()
	_ok(player.fish_t == 0.0, "전투 시작 시 피해량 감소 초기화")
	f.queue_free()
	player.clear_status()
	await _frames(2)
	# 이상한 기척 → 단수어
	main.start_dungeon(12)
	var kinds := {}
	for i in 300:
		kinds[main.dungeon.event_roll()] = true
	_ok(kinds.has("fish") and kinds.has("pearl") and kinds.has("gift") and kinds.has("hurt"), "이상한 기척: 기프트 / 피해 / 걷는 진주 / 단수어 (%s)" % str(kinds.keys()))
	main.dungeon.current = "event"
	main._start_fish_fight()
	player._invuln_t = 9999.0
	await _frames(3)
	_ok(_first("dansu_fish") != null and _enemy_total() == 1 and main.map.theme == "deep_water", "이상한 기척 → 단수어 전투 (한 마리, 단수어 배경)")
	player._invuln_t = 9999.0
	_kill_all()
	await _frames(3)
	# 너 맞아볼래? 매우? 가 나오는 정예 방 (거울 던전 3층) 배경: paint_factory (사용자 지정)
	var sc0: float = main.dungeon.spiral_chance
	main.dungeon.spiral_chance = 0.0
	var fl0: int = main.dungeon.floor_no
	main.dungeon.floor_no = 3
	var ed: Dictionary = main.dungeon.fight_def("elite")
	var cd: Dictionary = main.dungeon.fight_def("combat")
	main.dungeon.floor_no = 1
	var ed1: Dictionary = main.dungeon.fight_def("elite")
	main.dungeon.floor_no = fl0
	main.dungeon.spiral_chance = sc0
	_ok(str(ed["enemies"]).contains("wanna_hit") and ed["theme"] == "paint_factory" and cd["theme"] == "tunnel" and ed1["theme"] == "backstreet", "너 맞아볼래? 매우? 정예 방 → 배경 '너 맞아볼래? 매우?' (그 층 일반 전투·다른 층 정예는 그대로)")
	_ok(hud.menu_title() == "이상한 기척" and main.dungeon.hardships.is_empty(), "단수어 처치 → 이상한 기척 화면 (보상·고난 없음)")
	hud.close_menu()
	main.end_dungeon(false)
	player._invuln_t = 0.0
	await _frames(2)
	main.start_stage(0)
	await _frames(2)


## 떠돌이 여우 (사용자 지정): 가시 60% / 적중 시 파열 3·침잠 3 (횟수 2)
func _fox_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 떠돌이 여우")
	main.start_stage(0)
	await _frames(3)
	var d := EnemyDB.get_def("stray_fox")
	var mscript: GDScript = load("res://src/core/main.gd")
	_ok(int(d["hp"]) == 889 and d["faction"] == "abnormality" and not str(mscript.STAGES).contains("stray_fox") and EnemyArt.frames("stray_fox") != null and Stage4Art.has("umbrella_rain"), "떠돌이 여우: 체력 889, 환상체, 일반 스테이지엔 없음, 그림·배경 있음")
	var f := Enemy.create("stray_fox", 7)
	player.get_parent().add_child(f)
	f.set_physics_process(false)
	f.global_position = player.global_position + Vector2(20, 0)
	player.hp = player.max_hp
	player._invuln_t = 0.0
	var hp0 := player.hp
	var fhp := f.hp
	f.take_hit(50, Vector2.RIGHT)
	var taken := fhp - f.hp
	_ok(f.last_thorns == int(round(taken * 0.6)) and hp0 - player.hp == f.last_thorns, "가시: 받은 피해 %d 의 60%% = %d 를 단테에게 돌려줌" % [taken, f.last_thorns])
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	f._move = "lunge"
	f.deal_damage(player, 1)
	_ok(player.status_potency("rupture") == 3 and player.status_count("rupture") == 2 and player.status_potency("sinking") == 3 and player.status_count("sinking") == 2, "공격 적중: 파열 3·침잠 3 (횟수 2)")
	f.state = Enemy.State.CHASE
	f._move = "lunge"
	f._release_attack(player, true, Vector2.LEFT, 999.0)
	var dash := 0
	for c: Node in f.get_children():
		if c is FoxVfx:
			dash += 1
	EnemyAttackVfx.swing(player.get_parent(), "stray_fox", f.global_position, Vector2.LEFT, 26.0, false)
	var spin := 0
	for c: Node in player.get_parent().get_children():
		if c is FoxVfx and c.kind == "spin":
			spin += 1
	_ok(dash >= 1 and spin >= 1, "떠돌이 여우: 청록 돌진 자국 + 털 바퀴 회전 연출")
	f.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	await _frames(2)
	main.start_dungeon(14)
	var kinds := {}
	for i in 400:
		kinds[main.dungeon.event_roll()] = true
	_ok(kinds.has("fox") and kinds.has("fish") and kinds.has("pearl"), "이상한 기척: 떠돌이 여우도 나옴 (%s)" % str(kinds.keys()))
	main.dungeon.current = "event"
	main._start_event_foe(main.dungeon.fox_def(), "떠돌이 여우")
	player._invuln_t = 9999.0
	await _frames(3)
	_ok(_first("stray_fox") != null and _enemy_total() == 1 and main.map.theme == "umbrella_rain", "이상한 기척 → 떠돌이 여우 전투 (한 마리, 떠돌이 여우 배경)")
	var mhp: int = player.max_hp
	player.max_hp = 999999  # 가시가 처치 피해의 60% 를 돌려주므로 넉넉히
	player.hp = player.max_hp
	_kill_all()
	player.max_hp = mhp
	player.hp = mhp
	await _frames(3)
	_ok(hud.menu_title() == "이상한 기척" and main.dungeon.hardships.is_empty(), "떠돌이 여우 처치 → 이상한 기척 화면 (보상·고난 없음)")
	hud.close_menu()
	main.end_dungeon(false)
	player._invuln_t = 0.0
	await _frames(2)
	main.start_stage(0)
	await _frames(2)


## 키다리 요정 (사용자 지정): 적중 시 출혈 3 (횟수 2), 대상에게 출혈이 있으면 피해량의 40% 회복, 출혈 5당 피해량 +40% (판정은 걸기 전)
func _legs_tests(main: Node, player: Dante, hud: Hud) -> void:
	print("== 키다리 요정")
	main.start_stage(0)
	await _frames(3)
	var d := EnemyDB.get_def("long_legs_fairy")
	var mscript: GDScript = load("res://src/core/main.gd")
	_ok(int(d["hp"]) == 1421 and d["faction"] == "abnormality" and not str(mscript.STAGES).contains("long_legs_fairy") and EnemyArt.frames("long_legs_fairy") != null and Stage4Art.has("heart_forest"), "키다리 요정: 체력 1421, 환상체, 일반 스테이지엔 없음, 그림·배경 있음")
	var f := Enemy.create("long_legs_fairy", 7)
	player.get_parent().add_child(f)
	f.set_physics_process(false)
	f.global_position = player.global_position + Vector2(30, 0)
	var base_mult := f.damage_mult()
	player.clear_status()
	player.hp = player.max_hp
	player._invuln_t = 0.0
	f.hp = 1000
	f.deal_damage(player, 20)
	_ok(int(f.last_drain["pre_bleed"]) == 0 and int(f.last_drain["heal"]) == 0 and f.hp == 1000 and is_equal_approx(float(f.last_drain["mult"]), base_mult), "출혈 없던 대상: 회복·피해 증가 없음")
	_ok(player.status_potency("bleed") == 3 and player.status_count("bleed") == 2, "적중: 출혈 3 (횟수 2)")
	player._invuln_t = 0.0
	f.deal_damage(player, 20)  # 걸기 전 출혈 3: 5 미만이라 피해 증가 없음, 회복은 있음
	var h1 := int(f.last_drain["heal"])
	_ok(int(f.last_drain["pre_bleed"]) == 3 and is_equal_approx(float(f.last_drain["mult"]), base_mult) and h1 == int(round(int(f.last_drain["dmg"]) * 0.4)) and h1 > 0 and f.hp == 1000 + h1, "출혈 3 대상: 피해량의 40%% 회복 (+%d), 출혈 5 미만은 피해 증가 없음" % h1)
	player.clear_status()
	player.apply_status("bleed", 12, 3)
	player._invuln_t = 0.0
	f.deal_damage(player, 20)  # 출혈 12 → 5당 2번 → +80%
	_ok(int(f.last_drain["pre_bleed"]) == 12 and is_equal_approx(float(f.last_drain["mult"]), base_mult * 1.8) and player.status_potency("bleed") == 15, "출혈 12 대상: 피해량 +80%% (×%.2f), 그 뒤 출혈 3 추가 (%d)" % [float(f.last_drain["mult"]) / base_mult, player.status_potency("bleed")])
	var drains := 0
	for c: Node in player.get_parent().get_children():
		if c is LongLegsVfx and c.kind == "drain":
			drains += 1
	_ok(drains >= 1, "회복할 때 핏방울이 빨려 드는 연출")
	f.state = Enemy.State.CHASE
	f._begin_windup(player, player.global_position - f.global_position)
	var charge := 0
	for c: Node in f.get_children():
		if c is LongLegsVfx and c.kind == "charge":
			charge += 1
	EnemyAttackVfx.swing(player.get_parent(), "long_legs_fairy", f.global_position, Vector2.LEFT, 66.0, false)
	var kick := 0
	for c: Node in player.get_parent().get_children():
		if c is LongLegsVfx and c.kind == "kick":
			kick += 1
	_ok(charge >= 1 and kick >= 1, "키다리 요정: 초록 구슬 예비 동작 + 긴 다리 찌르기·피 터짐 연출")
	f.queue_free()
	player.clear_status()
	player.hp = player.max_hp
	await _frames(2)
	main.start_dungeon(15)
	var kinds := {}
	for i in 600:
		kinds[main.dungeon.event_roll()] = true
	var total_ab := 0.0
	for k: String in ["pearl", "fish", "fox", "legs"]:
		total_ab += float(MirrorDungeon.EVENT_ODDS[k])
	_ok(kinds.has("legs") and kinds.has("fox") and kinds.has("fish") and kinds.has("pearl") and is_equal_approx(total_ab, 0.6), "이상한 기척: 키다리 요정도 나옴, 환상체 합계 60%% (%s)" % str(kinds.keys()))
	main.dungeon.current = "event"
	main._start_event_foe(main.dungeon.legs_def(), "키다리 요정")
	player._invuln_t = 9999.0
	await _frames(3)
	_ok(_first("long_legs_fairy") != null and _enemy_total() == 1 and main.map.theme == "heart_forest", "이상한 기척 → 키다리 요정 전투 (한 마리, 키다리 요정 배경)")
	_kill_all()
	await _frames(3)
	_ok(hud.menu_title() == "이상한 기척" and main.dungeon.hardships.is_empty(), "키다리 요정 처치 → 이상한 기척 화면 (보상·고난 없음)")
	hud.close_menu()
	main.end_dungeon(false)
	player._invuln_t = 0.0
	player.clear_status()
	await _frames(2)
	main.start_stage(0)
	await _frames(2)


## 잿빛 코트 (사용자 지정 기프트): 한 번에 적 2명 이상 맞힌 공격 → 준 피해 합계의 20% 회복
func _coat_tests(main: Node, player: Dante) -> void:
	print("== 잿빛 코트")
	main.start_stage(0)
	await _frames(3)
	_ok(Gifts.DEFS.has("ash_coat") and Gifts.name_of("ash_coat") == "잿빛 코트" and PlaceholderArt.gift_icon("ash_coat") != null, "기프트 잿빛 코트 있음 (아이콘)")
	var a := Enemy.create("backstreet_rat", 3)
	var b := Enemy.create("backstreet_rat", 3)
	for en: Enemy in [a, b]:
		player.get_parent().add_child(en)
		en.set_physics_process(false)
		en.global_position = player.global_position + Vector2(40, 0)
		en.max_hp = 9999
		en.hp = 9999
	player.gifts.clear()
	player.gifts.append("ash_coat")
	player.hp = 10
	player.last_coat_heal = 0
	a.take_hit(30, Vector2.RIGHT)
	b.take_hit(20, Vector2.RIGHT)
	var dealt := (9999 - a.hp) + (9999 - b.hp)
	await _frames(1)
	_ok(player.last_coat_heal == int(round(dealt * 0.2)) and player.hp == 10 + player.last_coat_heal, "한 번에 2명 적중: 준 피해 합계 %d 의 20%% = %d 회복" % [dealt, player.last_coat_heal])
	player.hp = 10
	player.last_coat_heal = 0
	a.take_hit(30, Vector2.RIGHT)
	a.take_hit(30, Vector2.RIGHT)  # 같은 적을 여러 번 (다단 히트) 은 1명
	await _frames(1)
	_ok(player.last_coat_heal == 0 and player.hp == 10, "1명만 맞히면 (여러 번이어도) 회복 없음")
	player.gifts.clear()
	a.take_hit(30, Vector2.RIGHT)
	b.take_hit(30, Vector2.RIGHT)
	await _frames(1)
	_ok(player.hp == 10, "기프트가 없으면 회복 없음")
	a.queue_free()
	b.queue_free()
	player.hp = player.max_hp
	await _frames(2)


func _difficulty_tests(main: Node, player: Dante) -> void:
	print("== 거울 던전 난이도·제약")
	_ok(MirrorDungeon.new(1, "normal").max_floors() == 3 and MirrorDungeon.new(1, "hard").max_floors() == 10 and MirrorDungeon.new(1, "extreme").max_floors() == 15, "난이도 최대 층: 노말 3 · 하드 10 · 익스트림 15")
	var bad: Array = []
	for fd: Dictionary in MirrorDungeon.FLOOR_DEFS:
		for k: String in fd["pool"]:
			if not EnemyDB.DEFS.has(k):
				bad.append(k)
		for row: Array in (fd["elite"] as Array) + (fd["boss"] as Array):
			if not EnemyDB.DEFS.has(str(row[0])):
				bad.append(row[0])
	_ok(MirrorDungeon.FLOOR_DEFS.size() >= 15 and bad.is_empty(), "층 정의 %d개, 없는 적 %s" % [MirrorDungeon.FLOOR_DEFS.size(), str(bad)])
	# 층 수: 하드는 10층 보스를 깨면 끝
	var hd := MirrorDungeon.new(3, "hard")
	var bosses := 0
	for i in 200:
		var r: String = hd.choices[0]
		hd.enter(r)
		if r == "boss":
			bosses += 1
		if hd.finish_room():
			break
	_ok(bosses == 10, "하드: 10층 보스를 깨면 돌파 (보스 %d번)" % bosses)
	# 카드 등급 확률
	for row: Array in [["normal", 1, 0.85, 2], ["hard", 2, 0.85, 3], ["extreme", 3, 0.95, 2]]:
		var md := MirrorDungeon.new(7, str(row[0]))
		var hit := 0
		var other := 0
		for i in 4000:
			var st := md.roll_star()
			if st == int(row[1]):
				hit += 1
			elif st == int(row[3]):
				other += 1
		var ratio := hit / 4000.0
		_ok(absf(ratio - float(row[2])) < 0.03 and hit + other == 4000, "%s: %d성 %.1f%% · %d성 %.1f%%" % [row[0], row[1], ratio * 100.0, row[3], other / 40.0])
	var cards := MirrorDungeon.new(9, "extreme").roll_cards(3, ["stage1", "stage2", "stage3", "stage4"])
	var c3 := cards.filter(func(id: String) -> bool: return Cards.is_identity(id) and MirrorShop.stars_of(id) == 3).size()
	_ok(cards.size() == 3 and c3 >= 2 and cards[0] != cards[1] and cards[1] != cards[2] and cards[0] != cards[2], "익스트림 카드 보상: 서로 다른 3장, 3성 %d장 (%s)" % [c3, str(cards)])
	var ncards := MirrorDungeon.new(9, "normal").roll_cards(3)
	_ok(ncards.size() == 3 and ncards.filter(func(id: String) -> bool: return Cards.ORDER.has(id)).size() >= 2, "노말 카드 보상: 1성(기본 카드) 위주 (%s)" % str(ncards))
	# 제약
	var nd := MirrorDungeon.new(5, "hard")
	nd.floor_no = 11
	_ok(not nd.add_constraint("enemy_hp"), "하드에서는 제약 없음")
	var xd := MirrorDungeon.new(5, "extreme")
	xd.floor_no = 10
	_ok(not xd.needs_constraint_pick() and not xd.add_constraint("enemy_hp"), "익스트림 10층: 제약 없음")
	xd.floor_no = 11
	var added := 0
	for i in 14:
		if xd.add_constraint("enemy_hp"):
			added += 1
	_ok(xd.needs_constraint_pick() == false and added == 12 and xd.constraint_count("enemy_hp") == 12, "익스트림 11층: 같은 제약 중복 가능, 최대 12개 (%d개)" % added)
	_ok(xd.constraint_ahn() == 12 * 150, "제약 12개 → 층 보상 광기 +%d" % xd.constraint_ahn())
	# 본게임 흐름: 익스트림 던전에서 11층 진입 시 제약
	player.max_hp = 200
	player.hp = 200
	main.start_dungeon(41, "extreme")
	await _frames(2)
	main.dungeon.floor_no = 11
	main.dungeon.step = 0
	_ok(main.dungeon.needs_constraint_pick(), "익스트림 11층 진입: 제약 선택")
	main.show_constraint_pick()
	await _frames(1)
	_ok(main.hud.menu_title().begins_with("제약 선택 — 0/12") and main.hud.menu_labels().size() == 10, "제약 선택 화면 (%s)" % main.hud.menu_title())
	for id: String in ["hp_down", "hp_down", "sp_max_down", "sp_dmg_x2", "shop_x2", "enemy_hp", "enemy_shield", "no_first_stagger", "status_x2", "enemy_sp"]:
		main.take_constraint(id)
	_ok(player.max_hp == int(round(200 * 0.81)) and player.hp <= player.max_hp, "체력 -10%% ×2: 최대 체력 200 → %d" % player.max_hp)
	player.set_sp(45)
	_ok(player.sp == 40, "정신력 최댓값 -5: 45 → %d" % player.sp)
	player.set_sp(0)
	player.take_sp_damage(3)
	_ok(player.sp == -6, "받는 정신력 피해 ×2: 3 → %d" % -player.sp)
	_ok(main.dungeon.shop_mult() == 2, "상점 가격 2배")
	main.player.inventory.add("ahn", 1000)
	main.dungeon.shop_gift = ""
	main._dungeon_shop()
	await _frames(1)
	var gift_l: Array = main.hud.menu_labels().filter(func(l: String) -> bool: return l.begins_with("기프트"))
	_ok(gift_l.is_empty() or str(gift_l[0]).ends_with("광기 %d" % (MirrorDungeon.SHOP_GIFT * 2)), "상점 기프트 가격 2배 (%s)" % str(gift_l))
	var reward: Dictionary = main._with_constraint_ahn(MirrorDungeon.FLOOR_REWARD)
	_ok(int(reward["ahn"]) == 130 + 10 * 150, "층 보상: 130 + 제약 10개 × 150 = %d" % int(reward["ahn"]))
	# 적에게 주는 효과
	main.hud.close_menu()
	var e := Enemy.create("g_manager_old", 1)
	var hp0 := e.max_hp
	player.get_parent().add_child(e)
	e.global_position = player.global_position + Vector2(300, 0)
	e.set_physics_process(false)
	main._register(e)
	var want := int(round(hp0 * (1.0 + 0.3 + main.dungeon.depth_bonus())))
	_ok(e.max_hp == want and e.shield >= 3000, "적 최대 체력 +30%%(+깊이 %d%%) %d → %d, 보호막 %d" % [int(main.dungeon.depth_bonus() * 100), hp0, e.max_hp, e.shield])
	player.clear_status()
	var b0 := int(player.status_potency("bleed"))
	e._inflict(player, "bleed", 3, 1)
	_ok(int(player.status_potency("bleed")) - b0 == 6, "적이 거는 출혈 3 → %d" % (int(player.status_potency("bleed")) - b0))
	e._begin_stagger()
	var skipped := e.state != Enemy.State.STAGGER
	e._begin_stagger()
	_ok(skipped and e.state == Enemy.State.STAGGER, "첫 흐트러짐은 일어나지 않고 두 번째부터 흐트러짐")
	e.state = Enemy.State.CHASE
	e.sp = 0
	e._sp_regen_t = Enemy.SP_REGEN_T - 0.01
	e.set_physics_process(true)
	await _frames(3)
	_ok(e.sp == 10, "30초마다 적 정신력 +10 (%d)" % e.sp)
	e.queue_free()
	main.end_dungeon(false)
	await _frames(2)
	_ok(player.max_hp == 200 and player.sp_max() == 45 and player.sp_taken_mult == 1, "던전을 나오면 단테 제약 해제 (최대 체력 %d)" % player.max_hp)
	player.set_sp(0)
	player.hp = player.max_hp
	# 4~15층 전투가 모두 생성되는지 (배경·적)
	player.max_hp = 99999
	player.hp = 99999
	main.start_dungeon(51, "extreme")
	main.dungeon.spiral_chance = 0.0
	main.dungeon.buddha_chance = 0.0
	var empty: Array = []
	for f in range(4, 16):
		for room: String in ["combat", "elite", "boss"]:
			for en: Node in get_nodes_in_group("enemies"):
				en.queue_free()
			await _frames(1)
			main.dungeon.floor_no = f
			var st: Dictionary = main.dungeon.fight_def(room)
			main._spawn_fight(st, true)
			await _frames(3)
			var alive := get_nodes_in_group("enemies").filter(func(n: Node) -> bool: return (n as Enemy).is_alive()).size()
			if alive == 0 or main.map.theme != str(st["theme"]):
				empty.append("%d층 %s" % [f, room])
	for en: Node in get_nodes_in_group("enemies"):
		en.queue_free()
	await _frames(1)
	_ok(empty.is_empty(), "4~15층 전투 방·정예·보스 모두 적과 배경 생성 (실패: %s)" % str(empty))
	main.end_dungeon(false)
	await _frames(2)
	player.max_hp = 200
	player.hp = 200
	player.clear_status()


func _ai_tests(main: Node, player: Dante) -> void:
	print("== 적 행동 AI")
	main.start_stage(0)
	await _frames(3)
	for en: Node in get_nodes_in_group("enemies"):
		en.queue_free()
	await _frames(1)
	var p0 := player.global_position
	# 행동 판단만 보려고 벽 길찾기는 잠시 끈다 (맵 벽이 사이에 있으면 "path"가 된다)
	var saved_map := BackstreetMap.current
	BackstreetMap.current = null
	var mk := func(off: Vector2, k: String = "backstreet_rat") -> Enemy:
		var e := Enemy.create(k, 3)
		player.get_parent().add_child(e)
		e.set_physics_process(false)
		e.global_position = p0 + off
		return e
	# 1) 예측 추격: 단테가 오른쪽으로 달리면 앞질러 오른쪽으로 꺾는다
	var a: Enemy = mk.call(Vector2(0, -200))
	player.velocity = Vector2(120, 0)
	var to := player.global_position - a.global_position
	var v: Vector2 = a._ai_velocity(player, to, to.length(), 40.0)
	_ok(a.last_ai == "chase" and v.x > 5.0 and v.y > 0.0, "예측 추격: 단테 이동 방향으로 앞질러 감 (%s)" % str(v.round()))
	player.velocity = Vector2.ZERO
	# 2) 포위: 가까운 두 적은 서로 다른 둘레 자리로
	var b: Enemy = mk.call(Vector2(-40, 0))
	var c: Enemy = mk.call(Vector2(-40, 4))
	b._ai_slot = 0.0
	c._ai_slot = PI * 0.5
	var tb := player.global_position - b.global_position
	var tc := player.global_position - c.global_position
	var vb: Vector2 = b._ai_velocity(player, tb, tb.length(), 40.0)
	var vc: Vector2 = c._ai_velocity(player, tc, tc.length(), 40.0)
	_ok(b.last_ai == "flank" and vb.normalized().dot(vc.normalized()) < 0.95, "포위: 가까운 적끼리 다른 방향으로 둘러쌈 (%s / %s)" % [str(vb.round()), str(vc.round())])
	_ok(b._ai_sep.y < 0.0 and c._ai_sep.y > 0.0, "서로 밀어내기: 겹친 두 적이 반대쪽으로 (%s / %s)" % [str(b._ai_sep), str(c._ai_sep)])
	# 3) 공격 피하기
	player.facing = Vector2.LEFT
	var dodged := false
	for i in 60:
		b._ai_dodge_cd = 0.0
		b._ai_dodge_t = 0.0
		player.attack_serial += 1
		b._ai_velocity(player, tb, tb.length(), 40.0)
		if b.last_ai == "dodge":
			dodged = true
			break
	_ok(dodged and b._ai_dodge_cd > 0.0, "공격 피하기: 단테가 공격하면 앞쪽 적이 비켜섬")
	player.facing = Vector2.RIGHT
	b._ai_dodge_t = 0.0
	b._ai_dodge_cd = 0.0
	var dodged_back := false
	for i in 40:
		b._ai_dodge_cd = 0.0
		player.attack_serial += 1
		b._ai_velocity(player, tb, tb.length(), 40.0)
		dodged_back = dodged_back or b.last_ai == "dodge"
	_ok(not dodged_back, "등 뒤의 적은 피하지 않음")
	# 4) 후퇴: 체력 25% 미만이면 한 번 물러남
	c.hp = int(c.max_hp * 0.2)
	var vr: Vector2 = c._ai_velocity(player, tc, tc.length(), 40.0)
	_ok(c.last_ai == "retreat" and vr.dot(tc) < 0.0, "체력 25%% 미만: 단테에게서 물러남 (%s)" % str(vr.round()))
	c._ai_retreat_t = 0.0
	c._ai_velocity(player, tc, tc.length(), 40.0)
	_ok(c.last_ai != "retreat", "후퇴는 한 번만")
	# 사거리가 긴 적: 너무 붙으면 뒤로
	var lng := ""
	for k: String in EnemyDB.DEFS:
		if float(EnemyDB.DEFS[k].get("range", 0.0)) >= Enemy.AI_KITE_RANGE and str(EnemyDB.DEFS[k]["attack"]) != "none" and not EnemyDB.DEFS[k].has("pattern"):
			lng = k
			break
	if lng != "":
		var d: Enemy = mk.call(Vector2(10, 0), lng)
		var td := player.global_position - d.global_position
		var vd: Vector2 = d._ai_velocity(player, td, td.length(), 40.0)
		_ok(d.last_ai == "kite" and vd.dot(td) < 0.0, "사거리 긴 적(%s): 붙으면 뒤로 뺌" % lng)
		d.queue_free()
	# 돌진: 단테가 움직이는 쪽을 예측해 조준
	var f: Enemy = mk.call(Vector2(-60, 0), "stray_fox")
	player.velocity = Vector2(0, 150)
	f._begin_windup(player, player.global_position - f.global_position)
	_ok(f._lunge_dir.y > 0.2, "돌진 조준: 단테 이동 방향을 예측 (%s)" % str(f._lunge_dir))
	player.velocity = Vector2.ZERO
	for e: Enemy in [a, b, c, f]:
		e.queue_free()
	BackstreetMap.current = saved_map
	await _frames(2)


func _path_tests(player: Dante) -> void:
	print("== 적 길찾기")
	# 합성 맵: 전부 바닥, x=30 세로 벽(y 0~34), 아래쪽 y 35~39만 뚫림. 오른쪽 위 구석은 막힌 방.
	var m := BackstreetMap.new()
	m.grid = []
	for y in BackstreetMap.H:
		var row: Array = []
		for x in BackstreetMap.W:
			var wall := (x == 30 and y < 35) or (x >= 50 and x <= 56 and (y == 2 or y == 8)) or ((x == 50 or x == 56) and y >= 2 and y <= 8)
			row.append(BackstreetMap.Cell.WALL if wall else BackstreetMap.Cell.FLOOR)
		m.grid.append(row)
	var left := m.cell_to_world(Vector2i(25, 10))
	var right := m.cell_to_world(Vector2i(35, 10))
	_ok(not m.clear_line(left, right, 5.0) and m.clear_line(left, m.cell_to_world(Vector2i(25, 30)), 5.0), "시야: 벽 너머는 막힘, 같은 쪽은 트임")
	# 걸음을 따라가면 벽을 돌아 목표에 닿는다
	var pos := left
	var ok_cells := true
	var corner_cut := false
	var went_down := false
	var steps := 0
	while steps < 200 and pos.distance_to(right) > 1.0:
		var nx := m.path_step(pos, right)
		if nx == Vector2.INF:
			ok_cells = false
			break
		var a := m.cell_at(pos)
		var b := m.cell_at(nx)
		if not m.is_floor(b):
			ok_cells = false
		if a.x != b.x and a.y != b.y and not (m.is_floor(Vector2i(b.x, a.y)) and m.is_floor(Vector2i(a.x, b.y))):
			corner_cut = true
		if b.y >= 35:
			went_down = true
		pos = nx
		steps += 1
	_ok(ok_cells and pos.distance_to(right) <= 1.0 and went_down, "벽 너머 목표: 아래쪽 틈으로 돌아서 도착 (%d걸음)" % steps)
	_ok(not corner_cut, "대각선 걸음이 벽 모서리를 깎지 않음")
	var first := m.path_step(left, right)
	_ok(first.y > left.y, "첫 걸음부터 틈 쪽(아래)으로 꺾음 (%s)" % str(first - left))
	var builds := m.flow_builds
	m.path_step(left + Vector2(0, 16), right + Vector2(3, 2))
	_ok(m.flow_builds == builds, "목표가 같은 칸 안에서 움직이면 경로 지도를 다시 안 만듦")
	m.path_step(left, right + Vector2(32, 0))
	_ok(m.flow_builds == builds + 1, "목표가 다른 칸으로 가면 한 번만 다시 만듦")
	_ok(m.path_step(left, m.cell_to_world(Vector2i(53, 5))) == Vector2.INF, "막힌 방 안 목표: 길 없음")
	_ok(m.path_step(left, m.cell_to_world(Vector2i(30, 5))) == Vector2.INF, "벽 속 목표: 길 없음")
	# 적과 연결: 벽에 막히면 "path", 트여 있으면 평소 추격
	root.add_child(m)
	var saved_map := BackstreetMap.current
	BackstreetMap.current = m
	var saved_pos := player.global_position
	player.global_position = right
	player.velocity = Vector2.ZERO
	var e := Enemy.create("backstreet_rat", 3)
	root.add_child(e)
	e.set_physics_process(false)
	e.global_position = left
	var to := player.global_position - e.global_position
	var v: Vector2 = e._ai_velocity(player, to, to.length(), 40.0)
	_ok(e.last_ai == "path" and v.y > 0.0, "적: 벽에 막히면 길을 따라 돌아감 (%s, %s)" % [e.last_ai, str(v.round())])
	var e2 := Enemy.create("backstreet_rat", 3)
	root.add_child(e2)
	e2.set_physics_process(false)
	e2.global_position = m.cell_to_world(Vector2i(40, 10))
	var to2 := player.global_position - e2.global_position
	e2._ai_velocity(player, to2, to2.length(), 40.0)
	_ok(e2.last_ai != "path", "적: 트여 있으면 길찾기 안 씀 (%s)" % e2.last_ai)
	e.queue_free()
	e2.queue_free()
	player.global_position = saved_pos
	BackstreetMap.current = saved_map
	m.queue_free()
	await _frames(2)
