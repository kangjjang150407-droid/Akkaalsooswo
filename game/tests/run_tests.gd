extends SceneTree
## 테스트 실행기.
## 실행: godot --headless --path game --script res://tests/run_tests.gd
## 1) 단위 테스트 (tests/test_*.gd)  2) 스모크 테스트: 실제 메인 씬을 띄워 이동·공격·처치·획득·HUD 터치를 자동 조작한다.

const UNIT_TESTS := ["res://tests/test_inventory.gd"]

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

	print("== 스모크 테스트 (메인 씬)")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	var player: Dante = main.player
	var hud: Hud = main.hud
	_ok(player != null and player.alive, "단테 생성")
	_ok(main.map.floor_count() > 300, "맵 생성 (바닥 %d칸)" % main.map.floor_count())
	var m: BackstreetMap = main.map
	_ok(m.buildings.size() >= 10 and m.props.size() >= 5 and m.poles.size() >= 3, "뒷골목 배치: 건물 %d·소품 %d·전봇대 %d" % [m.buildings.size(), m.props.size(), m.poles.size()])
	var spawn_clear := true
	for b: Dictionary in m.buildings:
		if (b["rect"] as Rect2i).has_point(m.spawn_cell):
			spawn_clear = false
	_ok(spawn_clear and m.is_floor(m.spawn_cell), "시작 지점이 비어 있음")
	var enemies := get_nodes_in_group("enemies")
	_ok(enemies.size() == 7, "1층 적 7명 생성 (%d)" % enemies.size())
	_ok(int(ProjectSettings.get_setting("display/window/handheld/orientation")) == 4, "화면 방향: 가로 고정(sensor landscape) 설정")

	# 애니메이션 데이터
	var df := CharFrames.dante()
	var anims_ok := true
	for a: String in ["idle", "walk", "command", "dodge", "hurt"]:
		anims_ok = anims_ok and df.has_animation(a) and df.get_frame_count(a) >= 1
	_ok(anims_ok and df.get_frame_count("walk") == 4, "단테 애니메이션 5종 (걷기 4프레임)")
	var tf := CharFrames.thug()
	_ok(tf.has_animation("windup") and tf.get_frame_count("attack") == 2 and tf.get_frame_count("walk") == 4, "불량배 애니메이션 (걷기·예고·공격)")
	var strikes_ok := true
	for k: String in Dante.SUMMONS:
		strikes_ok = strikes_ok and SinnerArt.strike_frames(k).get_frame_count("strike") == 4
	_ok(strikes_ok and Dante.SUMMONS.size() == 6, "소환 수감자 6명(이상·파우스트·돈키호테·료슈·뫼르소·홍루) 공격 동작 4프레임")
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
	var e: BackstreetThug = enemies[0]
	e.global_position = player.global_position + Vector2(14, 0)
	e.state = BackstreetThug.State.RECOVER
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
	var e2: BackstreetThug = enemies[1]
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
	e2.state = BackstreetThug.State.CHASE
	e2.global_position = player.global_position + Vector2(10, 0)
	await _frames(3)
	_ok(e2.current_anim() == "windup", "적 공격 예고 시 windup 애니메이션 (%s)" % e2.current_anim())
	e2.global_position = player.global_position + Vector2(-200, 0)
	e2.state = BackstreetThug.State.IDLE

	# 처치 → 전리품 → 획득
	var ahn_before := player.inventory.count_of("ahn")
	var sp_before := player.sp
	e.take_hit(9999, Vector2.RIGHT)
	_ok(player.sp == mini(sp_before + 3, Dante.SP_MAX), "처치 시 정신력 +3 (%d→%d)" % [sp_before, player.sp])
	await _frames(2)
	var loot := get_nodes_in_group("loot")
	_ok(loot.size() >= 1, "처치 시 전리품 드롭 (%d개)" % loot.size())
	_ok(get_nodes_in_group("enemies").size() == 6, "남은 적 6명")
	for l: Node in loot:
		(l as Node2D).global_position = player.global_position
	await _frames(30)
	_ok(player.inventory.count_of("ahn") > ahn_before, "전리품 자동 획득 (안 %d)" % player.inventory.count_of("ahn"))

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
	player.inventory.add("bandage", 2)
	player.hp = 50
	_ok(player.use_item("bandage") and player.hp == 75, "붕대 사용 시 체력 +25")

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
	hud._toggle_inventory()
	await process_frame
	_ok(not paused, "가방 닫으면 재개")

	# 사망 → 게임 오버
	player._invuln_t = 0.0
	player.take_damage(9999)
	await process_frame
	_ok(not player.alive and hud._over_panel.visible, "사망 시 게임 오버 화면")

	print("== 결과: %d 통과, %d 실패" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)
