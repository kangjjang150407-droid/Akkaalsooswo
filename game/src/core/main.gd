extends Node2D
## 진입점: 맵·단테·적·카메라·HUD를 만들고 스테이지 진행을 관리한다.
## 스테이지 구성은 사용자 지정(스테이지 1: 1-1 ~ 1-5, 스테이지 2: 2-1 ~ 2-12).

const ENEMY_MIN_DIST := 140.0
const BOSS_MIN_DIST := 170.0
const STAGES := [
	{"id": "1-1", "area": "뒷골목", "short": "뒷골목", "theme": "backstreet", "regions": ["backstreet"], "enemies": [["backstreet_rat", 9]]},
	{"id": "1-2", "area": "뒷골목", "short": "뒷골목", "theme": "backstreet", "regions": ["backstreet"], "enemies": [["backstreet_rat", 5], ["head_rat", 3]]},
	{"id": "1-3", "area": "로보토미 코퍼레이션 D-02 지부", "short": "D-02 지부", "theme": "facility", "regions": ["lobotomy_d02"], "enemies": [["g_remnant", 4], ["g_remnant_keen", 2], ["g_manager_old", 1]]},
	{"id": "1-4", "area": "흑단여왕의 사과 · 종말 달력", "short": "흑단·종말", "theme": "split", "regions": ["ebony_queen_area", "doom_calendar_area"], "enemies": [["ebony_apple", 1, "left"], ["doom_calendar", 1, "right"]]},
	{"id": "1-5", "area": "황금빛의 사과", "short": "황금빛의 사과", "theme": "golden", "regions": ["false_apple_area"], "enemies": [["golden_apple", 1]]},
	# 스테이지 2 (사용자 지정 구성·배경)
	{"id": "2-1", "area": "10구 뒷골목", "short": "10구 뒷골목", "theme": "alley10", "regions": ["district10_backstreet"], "enemies": [["kong_tough", 4], ["kong_hater", 5]]},
	{"id": "2-2", "area": "10구 뒷골목", "short": "10구 뒷골목", "theme": "alley10", "regions": ["district10_backstreet"], "enemies": [["kong_tough", 6], ["kong_hater", 6], ["kong_boss", 1]]},
	{"id": "2-3", "area": "J사 로보토미 지부 위 카지노 내부", "short": "카지노 내부", "theme": "casino", "regions": ["j_casino_hall"], "enemies": [["guard_stern", 4], ["guard_resolve", 4]]},
	{"id": "2-4", "area": "J사 로보토미 지부 위 카지노 내부", "short": "카지노 내부", "theme": "casino", "regions": ["j_casino_hall"], "enemies": [["guard_stern", 4], ["guard_resolve", 2], ["guard_chief", 1]]},
	{"id": "2-5", "area": "J사 로보토미 지부 위 카지노 2층", "short": "카지노 2층", "theme": "casino2", "regions": ["j_casino_2f"], "enemies": [["mariachi_joy", 4], ["mariachi_rhythm", 4]]},
	{"id": "2-6", "area": "J사 로보토미 지부 위 카지노 2층", "short": "카지노 2층", "theme": "casino2", "regions": ["j_casino_2f"], "enemies": [["mariachi_joy", 4], ["mariachi_rhythm", 5]]},
	{"id": "2-7", "area": "J사 로보토미 지부 위 카지노 3층", "short": "카지노 3층", "theme": "casino3", "regions": ["j_casino_3f"], "enemies": [["iron_fit", 4], ["iron_fat", 7]]},
	{"id": "2-8", "area": "J사 로보토미 지부 위 카지노 꼭대기층", "short": "꼭대기층", "theme": "casino_top", "regions": ["j_casino_top"], "enemies": [["iron_boss", 1], ["iron_fat", 4], ["iron_fit", 5], ["mariachi_aid", 1], ["mariachi_joy", 3], ["mariachi_rhythm", 5]]},
	{"id": "2-9", "area": "J사 로보토미 지부 위 카지노 지하 땅굴", "short": "지하 땅굴", "theme": "tunnel", "regions": ["j_casino_tunnel"], "enemies": [["slave", 8]]},
	{"id": "2-10", "area": "J사 로보토미 지부 위 카지노 지하 땅굴?!", "short": "지하 땅굴?!", "theme": "tunnel_lab", "regions": ["j_casino_tunnel_lab"], "enemies": [["stronger_now", 2], ["wanna_hit", 1]]},
	{"id": "2-11", "area": "J사 로보토미 지부 위 카지노 내부!!!!!", "short": "카지노 내부!!!!!", "theme": "toyroom", "regions": ["j_casino_toyroom"], "enemies": [["pink_lure", 1], ["pink_charm", 1], ["click_walk", 1]]},
	{"id": "2-12", "area": "얼어붙은 곳", "short": "얼어붙은 곳", "theme": "frozen", "regions": ["frozen_place"], "enemies": [["frozen_slave", 7], ["woken_neighbor", 3]]},
]

var map: BackstreetMap
var world: Node2D
var player: Dante
var camera: GameCamera
var hud: Hud
var stage_index := 0
var hazards: Node2D
var stage_cleared := false
var in_bus := false
var bus_next := 0  ## 버스에서 출발하면 갈 스테이지
var wires: WireOverlay
var tint: CanvasModulate
var atmosphere: BackstreetAtmosphere
var rng := RandomNumberGenerator.new()
var _next_wave_t := -1.0
var updater: UpdateChecker
var _pending_update: Array = []  ## [버전 이름, 링크]: 다른 창이 열려 있으면 닫힌 뒤에 띄운다


func _ready() -> void:
	InputSetup.ensure()
	add_child(GameAudio.new())
	if not ItemDB.is_loaded():
		ItemDB.load_db()
	rng.randomize()
	# 체크포인트가 있으면 그 스테이지부터 시작한다
	Checkpoint.load_file()
	var first := clampi(Checkpoint.stage_index, 0, STAGES.size() - 1) if Checkpoint.has() else 0

	map = BackstreetMap.new()
	add_child(map)
	map.build(rng.randi(), "bus")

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
	wires = WireOverlay.new()
	add_child(wires)
	map.populate(world, wires)
	tint = CanvasModulate.new()
	add_child(tint)
	atmosphere = BackstreetAtmosphere.new()
	add_child(atmosphere)
	_apply_theme_look()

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
	var list: Array = []
	for st: Dictionary in STAGES:
		list.append([st["id"], st["short"]])
	hud.set_stage_list(list)
	hud.stage_selected.connect(_on_stage_selected)

	if Checkpoint.has() and not Checkpoint.inventory_data.is_empty():
		player.inventory.load_dict(Checkpoint.inventory_data)
	enter_bus(first)

	updater = UpdateChecker.new()
	updater.update_available.connect(_on_update_available)
	add_child(updater)


func _enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemies").size()


func stage_id() -> String:
	return STAGES[stage_index]["id"]


## 메피스토펠레스(버스) 거점: 베르길리우스가 다음 목적지를 알려 주고, 카론에게 말을 걸면 출발한다.
## 버스에 타면 체력을 회복한다 (게임 오리지널 규칙). 체크포인트도 여기서 저장한다.
func enter_bus(next_index: int) -> void:
	in_bus = true
	bus_next = clampi(next_index, 0, STAGES.size() - 1)
	_clear_actors()
	if map.theme != "bus":
		_rebuild_map("bus")
	else:
		player.position = map.spawn_position()
		_apply_theme_look()
	var verg := Npc.character("vergilius", "베르길리우스")
	verg.position = map.cell_to_world(BackstreetMap.BUS_VERGILIUS)
	verg.interacted.connect(_on_npc)
	world.add_child(verg)
	var charon := Npc.character("charon", "카론")
	charon.position = map.cell_to_world(BackstreetMap.BUS_CHARON)
	charon.interacted.connect(_on_npc)
	world.add_child(charon)
	if player.hp < player.max_hp:
		player.heal(player.max_hp - player.hp)
	player.clear_status()  # 버스에서 쉬면 상태 효과도 풀린다 (게임 오리지널 규칙)
	Codes.fill_items(player.inventory)
	Checkpoint.save(bus_next, player.inventory)
	hud.checkpoint_label = STAGES[bus_next]["id"]
	hud.stage_label = ""
	hud.area_name = "메피스토펠레스"
	hud.enemies_left = 0
	GameAudio.music("bus")
	hud.show_toast("메피스토펠레스 — 다음 목적지: 스테이지 %s" % STAGES[bus_next]["id"])


## NPC 대사는 사용자 제공 대사를 그대로 쓴다.
func _on_npc(npc: Npc) -> void:
	match npc.npc_id:
		"vergilius":
			hud.show_dialog("베르길리우스", "이번 목적지는 %s입니다, 관리자 단테." % STAGES[bus_next]["area"], [["확인", null]])
		"charon":
			hud.show_dialog("카론", "부릉부릉. 메피 출발할게.", [["출발", func() -> void:
				GameAudio.play("bus_engine", 0.0)
				start_stage(bus_next)], ["조금 더 있기", null]])
		"mephistopheles":
			GameAudio.play("bus_engine", 0.0)
			enter_bus(stage_index + 1)


func _clear_actors() -> void:
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		e.remove_from_group("enemies")
		e.remove_from_group("bosses")
		e.queue_free()
	for n: Node in get_tree().get_nodes_in_group("npcs"):
		n.remove_from_group("npcs")
		n.queue_free()
	for h: Node in hazards.get_children():
		h.queue_free()


## 스테이지 시작: 남은 적·예고 표시를 치우고 구성대로 적을 배치한다.
func start_stage(index: int) -> void:
	in_bus = false
	stage_index = clampi(index, 0, STAGES.size() - 1)
	stage_cleared = false
	_next_wave_t = -1.0
	_clear_actors()
	var st: Dictionary = STAGES[stage_index]
	if st["theme"] != map.theme:
		_rebuild_map(st["theme"])
	var total := 0
	var used := {}
	for row: Array in st["enemies"]:
		for i in int(row[1]):
			var e := Enemy.create(row[0], rng.randi())
			var min_dist := BOSS_MIN_DIST if e.is_boss() else ENEMY_MIN_DIST
			var side: String = row[2] if row.size() > 2 else ""
			# 같은 칸에 두 마리가 겹쳐 나오면 물리 엔진이 서로를 엉뚱한 방향(벽 속·맵 밖)으로 밀어낸다
			var pos := map.random_floor_position(rng, player.position, min_dist, side)
			for retry in 20:
				if not used.has(map.cell_at(pos)):
					break
				pos = map.random_floor_position(rng, player.position, min_dist, side)
			used[map.cell_at(pos)] = true
			e.position = pos
			_register(e)
			world.add_child(e)
			total += 1
	GameAudio.music_for_theme(st["theme"])
	hud.area_name = st["short"]
	hud.stage_label = st["id"]
	hud.enemies_left = _enemy_count()
	Codes.fill_items(player.inventory)
	# 체크포인트: 스테이지 시작 시점(가방 포함)을 저장
	Checkpoint.save(stage_index, player.inventory)
	hud.checkpoint_label = st["id"]
	hud.show_toast("스테이지 %s — %s · 체크포인트 저장" % [st["id"], st["area"]])


## 스테이지 배경이 바뀌면 맵을 새로 만들고 단테를 시작 지점으로 옮긴다.
func _rebuild_map(theme_name: String) -> void:
	for n: Node in get_tree().get_nodes_in_group("map_deco"):
		n.remove_from_group("map_deco")
		n.queue_free()
	for l: Node in get_tree().get_nodes_in_group("loot"):
		l.queue_free()
	map.build(rng.randi(), theme_name)
	camera.set_bounds(map.pixel_size())
	map.populate(world, wires)
	player.position = map.spawn_position()
	camera.reset_smoothing()
	_apply_theme_look()


func _apply_theme_look() -> void:
	atmosphere.set_theme(map.theme)
	tint.color = _theme_tint(player.position.x if player else 0.0)


## 화면 색조. split 은 단테 위치에 따라 숲(초록)과 폐허(붉은빛) 사이를 섞는다.
func _theme_tint(px: float) -> Color:
	if map.theme == "split":
		var k := clampf((px / (BackstreetMap.W * BackstreetMap.TILE) - 0.4) / 0.2, 0.0, 1.0)
		return StageArt.tint("forest").lerp(StageArt.tint("ruins"), k)
	return Color(0.76, 0.82, 0.88) if map.theme == "backstreet" else StageArt.tint(map.theme)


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
			_spawn_bus_on_field()
		else:
			var ch := chapter_of(stage_index)
			hud.show_stage_clear("스테이지 %s 클리어" % ch, "%s ~ %s 돌파" % [STAGES[first_of_chapter(ch)]["id"], stage_id()])


## 스테이지 클리어: 단테 가까운 곳에 메피스토펠레스가 도착한다. 타면 버스 거점으로.
func _spawn_bus_on_field() -> void:
	var bus := Npc.bus()
	bus.position = _bus_spot()
	bus.interacted.connect(_on_npc)
	world.add_child(bus)
	GameAudio.play("stage_clear", 0.0)
	if chapter_of(stage_index + 1) != chapter_of(stage_index):  # 큰 스테이지의 마지막 (예: 1-5 → 스테이지 2)
		hud.show_toast("스테이지 %s 클리어! 메피스토펠레스를 타고 스테이지 %s로" % [chapter_of(stage_index), chapter_of(stage_index + 1)])
	else:
		hud.show_toast("스테이지 %s 클리어 — 메피스토펠레스가 도착했다" % stage_id())


## 큰 스테이지 번호: "2-12" → "2"
func chapter_of(index: int) -> String:
	return str(STAGES[clampi(index, 0, STAGES.size() - 1)]["id"]).get_slice("-", 0)


func first_of_chapter(ch: String) -> int:
	for i in STAGES.size():
		if chapter_of(i) == ch:
			return i
	return 0


## 단테 근처(60~120px)의 넓은 바닥. 버스가 놓일 가로 7칸이 비어 있는 곳을 고른다.
func _bus_spot() -> Vector2:
	var base := Vector2i(player.position / BackstreetMap.TILE)
	for r in range(4, 14):
		for dy in range(-r, r + 1):
			for dx in [-r, r]:
				var c := base + Vector2i(dx, dy)
				var ok := true
				for k in range(-3, 4):
					ok = ok and map.is_floor(c + Vector2i(k, 0)) and map.is_floor(c + Vector2i(k, -1))
				if ok:
					return map.cell_to_world(c) + Vector2(0, 8)
	return player.position + Vector2(70, 0)


## 새 버전 알림: '업데이트'를 누르면 기기에 맞는 다운로드 링크를 연다.
func _on_update_available(version_name: String, url: String) -> void:
	_pending_update = [version_name, url]


func _show_update_dialog() -> void:
	var url: String = _pending_update[1]
	var line := "최신 버전으로 업데이트 하세요."
	if _pending_update[0] != "":
		line += "\n(새 버전: %s, 지금 버전: %s)" % [_pending_update[0], UpdateChecker.VERSION_NAME]
	_pending_update = []
	hud.show_dialog("업데이트", line, [["업데이트", func() -> void: OS.shell_open(url)], ["나중에", null]])


## 관리자 권한(코드 MYCOCO): 깨지 않고도 고른 스테이지로 바로 간다.
func _on_stage_selected(index: int) -> void:
	if not Codes.is_admin():
		return
	if player.hp < player.max_hp:
		player.heal(player.max_hp - player.hp)
	player.clear_status()
	start_stage(index)


func _process(delta: float) -> void:
	if not _pending_update.is_empty() and not hud.modal_open():
		_show_update_dialog()
	if map.theme == "split" and player:
		tint.color = _theme_tint(player.position.x)
	if _next_wave_t > 0.0:
		_next_wave_t -= delta
		if _next_wave_t <= 0.0:
			start_stage(stage_index + 1)


## from_start 이면 체크포인트를 지우고 1-1 부터, 아니면 마지막 체크포인트부터.
func _restart(from_start: bool = false) -> void:
	if from_start:
		Checkpoint.clear()
	get_tree().reload_current_scene()
