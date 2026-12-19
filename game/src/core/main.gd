extends Node2D
## 진입점: 맵·단테·적·카메라·HUD를 만들고 스테이지 진행을 관리한다.
## 스테이지 구성은 사용자 지정(스테이지 1: 1-1 ~ 1-5, 스테이지 2: 2-1 ~ 2-12, 스테이지 3: 3-1 ~ 3-15, 스테이지 4: 4-1 ~ 4-21).
## 도서관은 스테이지와 따로 도는 모드 (사용자 지정: 따로 창). 카론에게 '도서관'을 고르면 도서관 창이 열린다.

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
	# 스테이지 3 (사용자 지정 구성·배경). 3-11은 칼프 마을 두 번째 배경, 3-13의 "꿈틀거리는 이단 심문관"은 꿈틀거리는 짐승으로 해석
	{"id": "3-1", "area": "K사 검문소", "short": "K사 검문소", "theme": "kcorp_gate", "regions": ["k_corp_checkpoint"], "enemies": [["k_extract1", 5], ["k_extract2", 4]]},
	{"id": "3-2", "area": "K사 검문소", "short": "K사 검문소", "theme": "kcorp_gate", "regions": ["k_corp_checkpoint"], "enemies": [["k_extract1", 5], ["k_extract2", 4]]},
	{"id": "3-3", "area": "K사 검문소", "short": "K사 검문소", "theme": "kcorp_gate", "regions": ["k_corp_checkpoint"], "enemies": [["k_extract1", 5], ["k_extract2", 4]]},
	{"id": "3-4", "area": "칼프 마을로 가는 길", "short": "칼프 마을 길", "theme": "kalf_road", "regions": ["road_to_kalf"], "enemies": [["n_small_hammer", 7]]},
	{"id": "3-5", "area": "칼프 마을로 가는 길", "short": "칼프 마을 길", "theme": "kalf_road", "regions": ["road_to_kalf"], "enemies": [["n_small_hammer", 7]]},
	{"id": "3-6", "area": "칼프 마을로 가는 길", "short": "칼프 마을 길", "theme": "kalf_road", "regions": ["road_to_kalf"], "enemies": [["n_small_hammer", 7]]},
	{"id": "3-7", "area": "칼프 마을", "short": "칼프 마을", "theme": "kalf_village", "regions": ["kalf_village"], "enemies": [["n_small_hammer", 6], ["n_mid_hammer", 3]]},
	{"id": "3-8", "area": "칼프 마을", "short": "칼프 마을", "theme": "kalf_village", "regions": ["kalf_village"], "enemies": [["n_small_hammer", 6], ["n_mid_hammer", 3]]},
	{"id": "3-9", "area": "칼프 마을", "short": "칼프 마을", "theme": "kalf_village", "regions": ["kalf_village"], "enemies": [["n_small_hammer", 6], ["n_mid_hammer", 3]]},
	{"id": "3-10", "area": "칼프 마을", "short": "칼프 마을", "theme": "kalf_village", "regions": ["kalf_village"], "enemies": [["n_small_hammer", 6], ["n_mid_hammer", 3]]},
	{"id": "3-11", "area": "칼프 마을", "short": "칼프 마을", "theme": "kalf_manor", "regions": ["kalf_village"], "enemies": [["n_small_hammer", 4], ["n_mid_hammer", 5], ["guido", 1]]},
	{"id": "3-12", "area": "지하", "short": "지하", "theme": "underground", "regions": ["kalf_underground"], "enemies": [["four_beast", 2]]},
	{"id": "3-13", "area": "지하", "short": "지하", "theme": "underground", "regions": ["kalf_underground"], "enemies": [["writhing_beast", 1], ["four_beast", 1]]},
	{"id": "3-14", "area": "지하", "short": "지하", "theme": "underground", "regions": ["kalf_underground"], "enemies": [["heretic_inquisitor", 2]]},
	{"id": "3-15", "area": "최후의 전투", "short": "최후의 전투", "theme": "last_battle", "regions": ["kalf_last_battle"], "enemies": [["kromer", 1]]},
	# 스테이지 4 (사용자 지정 구성·배경). 4-1~4-3/4-4~4-5 는 K사 연구소 두 그림을 나눠 씀(게임 오리지널 배정).
	# 4-16·4-19·4-20 지역 이름은 배경 이름이 정해지지 않아 적 이름을 씀(게임 오리지널 임시). phase_theme: 보스가 페이즈를 바꾸면 배경이 바뀐다 (사용자 지정)
	{"id": "4-1", "area": "K사 연구소", "short": "K사 연구소", "theme": "kcorp_lab", "regions": ["k_corp_lab"], "enemies": [["k_drone", 3], ["k_regen_drone", 2], ["k_extract1", 3], ["k_extract2", 2]]},
	{"id": "4-2", "area": "K사 연구소", "short": "K사 연구소", "theme": "kcorp_lab", "regions": ["k_corp_lab"], "enemies": [["k_drone", 3], ["k_regen_drone", 2], ["k_extract1", 3], ["k_extract2", 2]]},
	{"id": "4-3", "area": "K사 연구소", "short": "K사 연구소", "theme": "kcorp_lab", "regions": ["k_corp_lab"], "enemies": [["k_drone", 3], ["k_regen_drone", 2], ["k_extract1", 3], ["k_extract2", 2]]},
	{"id": "4-4", "area": "K사 연구소", "short": "K사 연구소", "theme": "kcorp_lab_dark", "regions": ["k_corp_lab"], "enemies": [["k_drone", 3], ["k_regen_drone", 2], ["k_extract1", 3], ["k_extract2", 2]]},
	{"id": "4-5", "area": "K사 연구소", "short": "K사 연구소", "theme": "kcorp_lab_dark", "regions": ["k_corp_lab"], "enemies": [["k_drone", 3], ["k_regen_drone", 2], ["k_extract1", 3], ["k_extract2", 2]]},
	{"id": "4-6", "area": "파괴된 K사 연구소", "short": "파괴된 연구소", "theme": "kcorp_lab_ruined", "regions": ["k_corp_lab_ruined"], "enemies": [["iron_machine", 5], ["saw_machine", 5]]},
	{"id": "4-7", "area": "파괴된 K사 연구소", "short": "파괴된 연구소", "theme": "kcorp_lab_ruined", "regions": ["k_corp_lab_ruined"], "enemies": [["iron_machine", 5], ["saw_machine", 5]]},
	{"id": "4-8", "area": "파괴된 K사 연구소", "short": "파괴된 연구소", "theme": "kcorp_lab_ruined", "regions": ["k_corp_lab_ruined"], "enemies": [["iron_machine", 5], ["saw_machine", 5]]},
	{"id": "4-9", "area": "파괴된 K사 연구소", "short": "파괴된 연구소", "theme": "kcorp_lab_ruined", "regions": ["k_corp_lab_ruined"], "enemies": [["iron_machine", 5], ["saw_machine", 5]]},
	{"id": "4-10", "area": "파괴된 K사 연구소", "short": "파괴된 연구소", "theme": "kcorp_lab_ruined", "regions": ["k_corp_lab_ruined"], "enemies": [["iron_machine", 5], ["saw_machine", 5]]},
	{"id": "4-11", "area": "로보토미 코퍼레이션 지부", "short": "로보토미 지부", "theme": "lobotomy_branch", "regions": ["lobotomy_branch_s4"], "enemies": [["rose_spanner_vet", 5], ["rose_spanner_shaky", 4], ["nikolai", 1]]},
	{"id": "4-12", "area": "로보토미 코퍼레이션 지부", "short": "로보토미 지부", "theme": "lobotomy_branch", "regions": ["lobotomy_branch_s4"], "enemies": [["ego_slosh", 6], ["ego_hongjeok", 4]]},
	{"id": "4-13", "area": "로보토미 코퍼레이션 지부", "short": "로보토미 지부", "theme": "lobotomy_branch", "regions": ["lobotomy_branch_s4"], "enemies": [["ego_slosh", 6], ["ego_hongjeok", 4]]},
	{"id": "4-14", "area": "로보토미 코퍼레이션 지부", "short": "로보토미 지부", "theme": "lobotomy_branch", "regions": ["lobotomy_branch_s4"], "enemies": [["ego_slosh", 6], ["ego_hongjeok", 4]]},
	{"id": "4-15", "area": "로보토미 코퍼레이션 지부", "short": "로보토미 지부", "theme": "lobotomy_branch", "regions": ["lobotomy_branch_s4"], "enemies": [["ego_hongjeok", 9], ["ego_hongjeok_marir", 1]]},
	{"id": "4-16", "area": "놋쇠 황소", "short": "놋쇠 황소", "theme": "brazen_altar", "regions": ["brazen_bull_area"], "enemies": [["brazen_bull", 1]]},
	{"id": "4-17", "area": "과거", "short": "과거", "theme": "the_past", "regions": ["the_past"], "enemies": [["t_collector3", 4]]},
	{"id": "4-18", "area": "결투", "short": "결투", "theme": "duel_plaza", "phase_theme": "spicy_flowers", "phase_short": "알싸한 꽃향기", "regions": ["duel_camellia"], "enemies": [["ego_fox_rain", 1]]},
	{"id": "4-19", "area": "신사 요정", "short": "신사 요정", "theme": "fairy_grotto", "regions": ["gentleman_fairy_area"], "enemies": [["gentleman_fairy", 1]]},
	{"id": "4-20", "area": "누구도 울지 않도록", "short": "누구도 울지 않도록", "theme": "talisman_hall", "regions": ["no_one_cries_area"], "enemies": [["no_one_cries", 1]]},
	{"id": "4-21", "area": "자아심도", "short": "자아심도", "theme": "ego_depth_dusk", "phase_theme": "ego_depth_sunset", "regions": ["ego_depth"], "enemies": [["dongrang_twist", 1]]},
]

## 도서관 스테이지 (사용자 지정: 스테이지와 따로). key = 보상 키 (Cards/Ego 의 chapter·REWARD_CHAPTER 값).
## 피에르·잭 각 1명 구성은 게임 오리지널 배정.
const LIBRARY := [
	{"id": "도서관 1", "key": "library1", "area": "기술과학의 층", "short": "기술과학의 층", "theme": "library_bridge", "regions": ["library_stage1"], "enemies": [["pierre", 1], ["jack", 1]]},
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
var in_dungeon := false
var in_library := false   ## 도서관 스테이지 안 (스테이지 진행·체크포인트와 따로)
var library_index := 0
var dungeon: MirrorDungeon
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
	add_to_group("gfx_listener")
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
	Gfx.prewarm(player)

	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.bind(player)
	player.died.connect(_on_player_died_main)
	player.challenge_event.connect(_on_challenge_event)
	hud.restart_requested.connect(_restart)
	var list: Array = []
	for st: Dictionary in STAGES:
		list.append([st["id"], st["short"]])
	hud.set_stage_list(list)
	hud.stage_selected.connect(_on_stage_selected)

	if Checkpoint.has() and not Checkpoint.inventory_data.is_empty():
		player.inventory.load_dict(Checkpoint.inventory_data)
	player.set_cleared_stages(Checkpoint.cleared.size())  # 깬 큰 스테이지마다 최대 체력 +50
	# 이전 버전 저장: 이미 스테이지 1을 지났으면 그 인격 카드를 준다 (대화창 없이)
	for ch_i in range(1, int(chapter_of(first))):
		for id: String in Cards.identities_for_chapter(str(ch_i)):
			if int(player.inventory.cards_owned.get(id, 0)) == 0:
				player.inventory.cards_owned[id] = Cards.COPY_MAX
		for eid: String in Ego.rewards_for_chapter(str(ch_i)):
			player.inventory.grant_ego(eid)
	enter_bus(first)

	if SeizureWarning.auto_show:  # 게임을 켤 때마다 광과민성 발작 경고부터 (닫으면 튜토리얼)
		hud.seizure_warning.closed.connect(_after_seizure_warning, CONNECT_ONE_SHOT)
		hud.seizure_warning.open()
	else:
		_after_seizure_warning()

	updater = UpdateChecker.new()
	updater.update_available.connect(_on_update_available)
	add_child(updater)


func _after_seizure_warning() -> void:
	if Tutorial.auto_open:
		hud.open_tutorial(Tutorial.pending())  # 첫 실행: 전부 / 업데이트 뒤: 새 페이지만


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
	var bench := Npc.object("workbench", "제작대", NpcArt.workbench(), "제작")
	bench.position = map.cell_to_world(BackstreetMap.BUS_WORKBENCH)
	bench.interacted.connect(_on_npc)
	world.add_child(bench)
	var desk := Npc.object("deck_desk", "도상구축", NpcArt.deck_desk(), "덱")
	desk.position = map.cell_to_world(BackstreetMap.BUS_DECK_DESK)
	desk.interacted.connect(_on_npc)
	world.add_child(desk)
	var mirror := Npc.object("mirror_shop", "거울 상점", NpcArt.mirror_shop(), "상점")
	mirror.position = map.cell_to_world(BackstreetMap.BUS_MIRROR_SHOP)
	var refl := MirrorReflection.new()  # 거울에 단테가 비친다
	refl.name = "Reflection"
	var mtex := NpcArt.mirror_shop()
	refl.face = Rect2(Vector2(NpcArt.MIRROR_FACE.position) - Vector2(mtex.get_width() / 2.0, mtex.get_height()), Vector2(NpcArt.MIRROR_FACE.size))
	mirror.add_child(refl)
	mirror.interacted.connect(_on_npc)
	world.add_child(mirror)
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
				start_stage(bus_next)], ["조금 더 있기", null], ["거울 던전", open_dungeon_difficulty], ["도서관", open_library]])
		"workbench":
			open_workbench()
		"deck_desk":
			hud.open_deck()
		"mirror_shop":
			hud.open_mirror_shop()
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


## 도전 보상 기록: 이번 스테이지 중에 일어난 일 ("bleed" 출혈 피해, "freeze" 빙결). 스테이지를 시작할 때 비운다.
var stage_flags := {}


func _on_challenge_event(flag: String) -> void:
	if not in_bus and not in_dungeon and not in_library:
		stage_flags[flag] = true


## 작은 스테이지 클리어 보상 획득 장비 (사용자 지정: 오더메이드 = 2-10, 귀신 들린 신발 = 2-11, 얼어붙은 아우성 = 2-12 클리어)
const CHAPTER_ITEM_REWARDS := {"3": ["nail_book", "impurity"], "4": ["broken_glasses"]}
const DOOM_KILLS_FOR_FATE := 40  ## 불타는 운명 (사용자 지정)
const STAGE_ITEM_REWARDS := {"2-10": "order_made", "2-11": "haunted_shoes", "2-12": "frozen_cry", "4-18": "ginger_branch"}


## 이 스테이지 클리어 보상 획득 장비를 준다 (이미 가방에 있으면 다시 주지 않음, 게임 오리지널)
## 받은 것 이름들을 ", " 로 이어 돌려준다 (없으면 "")
func grant_stage_items() -> String:
	var ids: Array = []
	if STAGE_ITEM_REWARDS.has(stage_id()):
		ids.append(str(STAGE_ITEM_REWARDS[stage_id()]))
	var last_of_chapter := stage_index + 1 >= STAGES.size() or chapter_of(stage_index + 1) != chapter_of(stage_index)
	if last_of_chapter:  # 큰 스테이지 클리어 보상 (스테이지 3: 못과 망치의 책·불결함)
		ids.append_array(CHAPTER_ITEM_REWARDS.get(chapter_of(stage_index), []))
	var got: Array = []
	for id: String in ids:
		if player.inventory.has_relic(id) or player.pick_up(id, 1) > 0:
			continue
		got.append(id)
		hud.show_toast("%s 획득! — %s" % [ItemDB.display_name(id), str(ItemDB.get_item(id).get("description", ""))])
	return ", ".join(got)


## 불타는 운명: 종말 달력 처치 총합이 40 이상이면 (아직 없을 때) 가방에 넣는다.
func grant_burning_fate() -> bool:
	Checkpoint.load_records()
	if Checkpoint.doom_kills < DOOM_KILLS_FOR_FATE or player.inventory.has_relic("burning_fate"):
		return false
	if player.pick_up("burning_fate", 1) > 0:
		return false
	hud.show_toast("%s 획득! — %s" % [ItemDB.display_name("burning_fate"), str(ItemDB.get_item("burning_fate").get("description", ""))])
	return true


## 획득 장비 전투 시작 효과. 오더메이드: 진동 횟수 3. 서릿발 자국 (가방에 있으면): 전투 시작 시 자신이 침잠 횟수 3, 적 전체에게 침잠 위력 4·횟수 8
func frost_trace_start() -> void:
	if player.inventory.has_relic("order_made"):  # 오더메이드: 전투 시작 시 진동 횟수 3
		player.add_status_count("tremor", 3)
	if not player.inventory.has_relic("frost_trace"):
		return
	player.add_status_count("sinking", 3)
	for en: Node in get_tree().get_nodes_in_group("enemies"):
		var e := en as Enemy
		if e != null and e.is_alive():
			e.apply_status("sinking", 4, 8)


## 이번 스테이지 도전 보상 E.G.O 를 준다 (얻은 id 목록)
func grant_challenges() -> Array:
	return Ego.challenge_rewards(stage_id(), stage_flags).filter(func(eid: String) -> bool: return player.inventory.grant_ego(eid))


## 스테이지 시작: 남은 적·예고 표시를 치우고 구성대로 적을 배치한다.
func start_stage(index: int) -> void:
	stage_index = clampi(index, 0, STAGES.size() - 1)
	stage_flags = {}
	var st: Dictionary = STAGES[stage_index]
	_spawn_fight(st, st["theme"] != map.theme)
	player.reset_rewind(1)  # 시계 되감기: 스테이지마다 1번
	grant_burning_fate()  # 가방이 차서 못 받았으면 다음 스테이지에 다시
	if player.inventory.has_relic("haunted_shoes"):  # 귀신 들린 신발: 스테이지 시작 시 침잠 횟수 3
		player.add_status_count("sinking", 3)
	Codes.fill_items(player.inventory)
	# 체크포인트: 스테이지 시작 시점(가방 포함)을 저장
	Checkpoint.save(stage_index, player.inventory)
	hud.checkpoint_label = st["id"]
	hud.show_toast("스테이지 %s — %s · 체크포인트 저장" % [st["id"], st["area"]])


## 전투 구역을 펼친다: 스테이지와 거울 던전 전투 방이 같이 쓴다.
func _spawn_fight(st: Dictionary, rebuild: bool) -> void:
	in_bus = false
	stage_cleared = false
	_next_wave_t = -1.0
	_clear_actors()
	player.reset_cards()
	player.begin_fight()
	if rebuild:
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
	frost_trace_start()
	GameAudio.music_for_theme(st["theme"])
	hud.area_name = st["short"]
	hud.stage_label = st["id"]
	hud.enemies_left = _enemy_count()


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
	var c := Color(0.76, 0.82, 0.88) if map.theme == "backstreet" else StageArt.tint(map.theme)
	# 6단계 조명: 그래픽 높음이면 화면을 조금 어둡게 하고 가로등·단테 빛이 밝힌다
	return Color(c.r * Gfx.DIM, c.g * Gfx.DIM, c.b * Gfx.DIM) if Gfx.high else c


## 그래픽 옵션이 바뀌면 (Gfx.set_high → 그룹 gfx_listener).
func apply_gfx() -> void:
	tint.color = _theme_tint(player.position.x if player else 0.0)


func _register(e: Enemy) -> void:
	if in_dungeon and dungeon != null:  # 거울 던전 고난 (사용자 지정) + 깊이 보정 + 익스트림 제약
		e.apply_hardship(dungeon.enemy_mods())
	e.died.connect(_on_enemy_died)
	e.summoned.connect(_on_enemy_summoned)
	e.phase_changed.connect(_on_enemy_phase_changed, CONNECT_DEFERRED)


func _on_enemy_summoned(m: Enemy) -> void:
	_register(m)
	m.library_death = in_library
	hud.enemies_left = _enemy_count()


## 보스 페이즈 변경 → 배경 변경 (사용자 지정: 4-18 결투 → 알싸한 꽃향기, 4-21 자아심도 해질녘 → 노을).
## 맵을 새 배경으로 다시 만들고, 단테·적은 가장 가까운 바닥으로 옮긴다 (배치는 게임 오리지널).
func _on_enemy_phase_changed(_e: Enemy) -> void:
	if in_library or in_dungeon or in_bus:
		return
	var nt := str(STAGES[stage_index].get("phase_theme", ""))
	if nt == "" or map.theme == nt:
		return
	var ppos := player.position
	var keep: Array = []
	for en: Node in get_tree().get_nodes_in_group("enemies"):
		keep.append([en, (en as Node2D).position])
	_rebuild_map(nt)
	player.position = map.nearest_floor_position(ppos)
	for pair: Array in keep:
		var en: Node2D = pair[0]
		if is_instance_valid(en):
			en.position = map.nearest_floor_position(pair[1])
	camera.reset_smoothing()
	_apply_theme_look()
	if STAGES[stage_index].has("phase_short"):
		hud.area_name = str(STAGES[stage_index]["phase_short"])


func _on_enemy_died(_e: Enemy) -> void:
	player.on_enemy_killed()
	if _e != null and _e.key == "doom_calendar":  # 불타는 운명: 모든 컨텐츠에서 종말 달력 총합 40번 처치
		Checkpoint.add_doom_kill()
		grant_burning_fate()
	hud.enemies_left = _enemy_count()
	if hud.enemies_left == 0 and player.alive and not stage_cleared:
		stage_cleared = true
		if in_dungeon:
			_dungeon_room_cleared()
			return
		if in_library:
			_library_cleared()
			return
		var extra := grant_challenges()
		grant_stage_items()
		var last_of_chapter := stage_index + 1 >= STAGES.size() or chapter_of(stage_index + 1) != chapter_of(stage_index)
		if last_of_chapter and Checkpoint.mark_cleared(chapter_of(stage_index)):  # 큰 스테이지 클리어: 최대 체력 +50 (사용자 지정)
			player.add_stage_clear_hp()
			for eid: String in Ego.upgrades_for_chapter(chapter_of(stage_index)):  # 스테이지 4: 오감도 강화 (사용자 지정)
				DamageNumber.spawn(world, player.global_position + Vector2(0, -60), "E.G.O %s 강화!" % Ego.name_of(eid), Color("#d8d8e0"))
				hud.show_toast("E.G.O %s 강화 — %s" % [Ego.name_of(eid), Ego.desc_of(eid)])
		if stage_index + 1 < STAGES.size():
			_spawn_bus_on_field(extra)
		else:
			var ch := chapter_of(stage_index)
			grant_identities(ch, extra)
			hud.show_stage_clear("스테이지 %s 클리어" % ch, "%s ~ %s 돌파" % [STAGES[first_of_chapter(ch)]["id"], stage_id()])


## 스테이지 클리어: 단테 가까운 곳에 메피스토펠레스가 도착한다. 타면 버스 거점으로.
func _spawn_bus_on_field(extra: Array = []) -> void:
	var bus := Npc.bus()
	bus.position = _bus_spot()
	bus.interacted.connect(_on_npc)
	world.add_child(bus)
	GameAudio.play("stage_clear", 0.0)
	if chapter_of(stage_index + 1) != chapter_of(stage_index):  # 큰 스테이지의 마지막 (예: 1-5 → 스테이지 2)
		grant_identities(chapter_of(stage_index), extra)
		hud.show_toast("스테이지 %s 클리어! 최대 체력 +50 · 메피스토펠레스를 타고 스테이지 %s로" % [chapter_of(stage_index), chapter_of(stage_index + 1)])
	else:
		hud.show_toast("스테이지 %s 클리어 — 메피스토펠레스가 도착했다" % stage_id())
		if not extra.is_empty():
			grant_identities("", extra)


## 큰 스테이지 클리어 보상: 인격 카드 (사용자 지정 획득 조건). 3장을 갖고, 덱에 자리가 있으면 1장 넣는다.
## 이미 가진 카드는 다시 주지 않는다. 받은 카드 id 목록을 돌려준다.
## extra: 이미 준 도전 보상 E.G.O (같은 안내 창에 함께 보여 준다).
func grant_identities(ch: String, extra: Array = []) -> Array:
	var got: Array = []
	var inv := player.inventory
	for id: String in Cards.identities_for_chapter(ch):
		if int(inv.cards_owned.get(id, 0)) > 0:
			continue
		inv.cards_owned[id] = Cards.COPY_MAX
		if Cards.deck_size(inv.deck) < Cards.DECK_MAX:
			inv.deck[id] = 1
		got.append(id)
	# E.G.O 보상 (예: 스테이지 1 → 이상 '4번째 성냥불', 사용자 지정)
	var egos: Array = Ego.rewards_for_chapter(ch).filter(func(eid: String) -> bool: return inv.grant_ego(eid)) + extra
	if not got.is_empty() or not egos.is_empty():
		var lines: Array = got.map(func(id: String) -> String: return "%s - %s" % [Cards.sinner_of(id), Cards.name_of(id)])
		for eid: String in egos:
			lines.append("E.G.O %s - %s%s" % [Ego.SINNER_NAMES.get(Ego.get_def(eid)["sinner"], ""), Ego.name_of(eid), (" (%s!)" % Ego.CHALLENGES[eid]["text"]) if Ego.CHALLENGES.has(eid) else ""])
		var tail := "\n\n도상구축 책상에서 덱을, 가방에서 E.G.O 장착을 조정할 수 있습니다." if not egos.is_empty() else "\n\n도상구축 책상에서 덱을 조정할 수 있습니다."
		hud.show_dialog("인격 카드 획득" if egos.is_empty() else "스테이지 클리어 보상", "\n".join(lines) + tail, [["확인", null]])
		GameAudio.play("card")
	return got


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
	# 관리자로 건너뛴 큰 스테이지도 깬 것으로 친다: 앞의 큰 스테이지마다 최대 체력 +50 (사용자 지정)
	var grew := false
	for i in index:
		if chapter_of(i) != chapter_of(index) and Checkpoint.mark_cleared(chapter_of(i)):
			grew = true
	if grew:
		player.set_cleared_stages(Checkpoint.cleared.size())
		hud.show_toast("건너뛴 스테이지 포함 — 최대 체력 %d" % player.max_hp)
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


# ───────────────────────── 제작대 (사용자 지정 개편: 구매·괴문자·수리·합성) ─────────────────────────

func open_workbench(msg: String = "") -> void:
	var inv := player.inventory
	var body := "무기: %s\n방어구: %s\n광기 %s" % [Crafting.describe(inv.equipment["weapon"]), Crafting.describe(inv.equipment["armor"]), Inventory.short_num(inv.count_of("ahn"))]
	if msg != "":
		body = msg + "\n\n" + body
	hud.show_menu("제작대", body, [
		["아이템 구매", _workbench_shop],
		["괴문자 새기기", _workbench_engrave],
		["수리 (광기 %d)" % (Crafting.repair_cost(inv.equipment["weapon"]) + Crafting.repair_cost(inv.equipment["armor"])), func() -> void: open_workbench(Crafting.repair(player.inventory))],
		["합성", _workbench_craft],
		["닫기", null],
	])


func _workbench_shop(msg: String = "") -> void:
	var inv := player.inventory
	var opts: Array = []
	for id: String in Crafting.SHOP_ORDER:
		var price := Crafting.price_of(id)
		var have := inv.count_of(id)
		opts.append(["%s — 광기 %s%s" % [ItemDB.display_name(id), Inventory.short_num(price), (" (가진 것 %d)" % have) if have > 0 else ""], func() -> void:
			_workbench_shop(Crafting.buy(player.inventory, id)), inv.count_of("ahn") >= price])
	opts.append(["뒤로", open_workbench])
	hud.show_menu("아이템 구매", (msg + "\n" if msg != "" else "") + "광기 %s · 장비는 가방에서 '장착'한다." % Inventory.short_num(inv.count_of("ahn")), opts)


func _workbench_engrave(msg: String = "") -> void:
	var inv := player.inventory
	var opts: Array = []
	for id: String in ["q_rune_atk", "q_rune_def"]:
		var slot := str(ItemDB.get_item(id)["rune_slot"])
		var e: Variant = inv.equipment[slot]
		var where := "무기" if slot == "weapon" else "방어구"
		var ok: bool = inv.count_of(id) > 0 and e != null and str(e.get("rune", "")) == ""
		opts.append(["%s (%d개) → %s %s" % [ItemDB.display_name(id), inv.count_of(id), where, Crafting.describe(e)], func() -> void:
			_workbench_engrave(Crafting.engrave(player.inventory, id)), ok])
	opts.append(["뒤로", open_workbench])
	hud.show_menu("괴문자 새기기", (msg + "\n" if msg != "" else "") + "공격 괴문자는 장착한 무기에, 방어 괴문자는 장착한 방어구에 새긴다. 새긴 괴문자는 그 장비에 남는다.", opts)


func _workbench_craft(msg: String = "") -> void:
	var opts: Array = []
	for id: String in Crafting.RECIPE_ORDER:
		var r: Dictionary = Crafting.RECIPES[id]
		opts.append(["%s — %s" % [ItemDB.display_name(id), Crafting.cost_text(r["cost"])], func() -> void:
			_workbench_craft(Crafting.craft(player.inventory, id)), Crafting.has_cost(player.inventory, r["cost"])])
	opts.append(["뒤로", open_workbench])
	hud.show_menu("합성", (msg + "\n" if msg != "" else "") + "획득 장비 두 개를 합쳐 새 획득 장비를 만든다.", opts)


# ───────────────────────── 거울 던전 (4단계) ─────────────────────────

## 거울 던전 난이도 고르기 (사용자 지정: 노말·하드·익스트림)
func open_dungeon_difficulty() -> void:
	var opts: Array = []
	for d: String in MirrorDungeon.DIFFICULTY_ORDER:
		var dd: Dictionary = MirrorDungeon.DIFFICULTY[d]
		opts.append(["%s — %s" % [dd["name"], dd["desc"]], func() -> void:
			GameAudio.play("bus_engine", 0.0)
			start_dungeon(0, d)])
	opts.append(["돌아가기", func() -> void: hud.close_menu()])
	hud.show_menu("거울 던전 난이도", "난이도에 따라 최대 층 수와 층 보스 카드 보상의 등급이 달라진다.", opts)


func start_dungeon(seed_value: int = 0, diff: String = "normal") -> void:
	dungeon = MirrorDungeon.new(seed_value if seed_value != 0 else rng.randi(), diff)
	in_dungeon = true
	hud.dungeon_mode = true
	player.gifts.clear()
	player.reset_rewind(2)  # 시계 되감기: 던전 한 번에 2번 (방이 바뀌어도 다시 차지 않음)
	if player.hp < player.max_hp:
		player.heal(player.max_hp - player.hp)
	show_dungeon_map()


func _gift_text() -> String:
	if player.gifts.is_empty():
		return "E.G.O 기프트: 없음"
	var names: Array[String] = []
	for g: String in player.gifts:
		names.append("%s(%s)" % [Gifts.name_of(g), Gifts.desc_of(g)])
	return "E.G.O 기프트: " + ", ".join(names)


## 던전 화면 오른쪽 위 정보·기프트 아이콘 줄
func _dg_extra(more: Dictionary = {}) -> Dictionary:
	var ex := {"info": "체력 %d/%d · 광기 %s" % [player.hp, player.max_hp, Inventory.short_num(player.inventory.count_of("ahn"))], "gifts": player.gifts.duplicate()}
	if dungeon != null and not dungeon.constraints.is_empty():  # 익스트림 제약: 던전 화면 오른쪽 아래에 표시
		ex["constraints"] = dungeon.constraints.duplicate()
	ex.merge(more, true)
	return ex


func show_dungeon_map() -> void:
	var opts: Array = []
	for r: String in dungeon.choices:
		opts.append([MirrorDungeon.ROOM_NAMES[r], _enter_room.bind(r), true, MirrorDungeon.ROOM_DESC.get(r, ""), r])
	opts.append(["던전 포기 (버스로)", func() -> void: end_dungeon(false), true, "", "leave", true])
	var body := "%s\n%s\n%s" % [dungeon.path_text(), _gift_text(), dungeon.hardship_text()]
	hud.show_screen("map", "거울 던전 [%s] %d층 — 방 %d/%d" % [dungeon.difficulty_name(), dungeon.floor_no, dungeon.step + 1, MirrorDungeon.STEPS], body, opts,
		_dg_extra({"path": dungeon.path.duplicate(), "step": dungeon.step, "steps": MirrorDungeon.STEPS, "floor": dungeon.floor_no, "floors": dungeon.max_floors()}))


## 익스트림 11층부터: 층에 들어갈 때 제약 고르기 (사용자 지정: 중복 가능, 던전 누적 최대 12개, 제약당 층 보상 광기 +150)
func show_constraint_pick(msg: String = "") -> void:
	var opts: Array = []
	for id: String in MirrorDungeon.CONSTRAINTS:
		var cid := id
		var c := dungeon.constraint_count(cid)
		opts.append(["%s%s" % [MirrorDungeon.CONSTRAINTS[cid]["desc"], " (×%d)" % c if c > 0 else ""], func() -> void:
			take_constraint(cid)
			show_constraint_pick("제약 '%s' 을(를) 받았다." % MirrorDungeon.CONSTRAINTS[cid]["name"]), dungeon.can_add_constraint()])
	opts.append(["%d층으로 들어간다" % dungeon.floor_no, show_dungeon_map])
	var body := "고른 제약 1개마다 층 보상 광기 +%d. 같은 제약을 또 고르면 효과가 겹친다.\n%s" % [MirrorDungeon.CONSTRAINT_AHN, dungeon.constraint_text()]
	hud.show_menu("제약 선택 — %d/%d" % [dungeon.constraints.size(), MirrorDungeon.CONSTRAINT_MAX], (msg + "\n" if msg != "" else "") + body, opts)


## 제약 하나를 받는다: 던전에 기록하고 단테 쪽 효과를 다시 계산한다.
func take_constraint(id: String) -> bool:
	if dungeon == null or not dungeon.add_constraint(id):
		return false
	player.apply_dungeon_constraints(dungeon.constraints)
	return true


func _enter_room(room: String) -> void:
	if not dungeon.enter(room):
		return
	match room:
		"combat", "elite", "boss":
			var st := dungeon.fight_def(room)
			_spawn_fight(st, true)
			if dungeon.buddha_fight:
				_begin_karma_fight()
			if room == "boss":
				GameAudio.music("boss")
			hud.show_toast("%s — %s" % [st["area"], MirrorDungeon.ROOM_NAMES[room]])
		"shop":
			_dungeon_shop()
		"rest":
			hud.show_screen("rest", "휴식", "꺼져 가는 불 앞에서 잠시 숨을 돌린다.", [
				["쉰다 (체력 50% 회복)", func() -> void:
					player.heal(mini(player.max_hp - player.hp, player.max_hp / 2))
					_next_room(), true, "체력 %d/%d → %d" % [player.hp, player.max_hp, mini(player.max_hp, player.hp + player.max_hp / 2)], "rest"],
				["장비를 손본다 (무료 수리)", func() -> void:
					hud.show_toast(Crafting.repair(player.inventory, true))
					_next_room(), true, "장착한 장비 내구도를 모두 채운다", "repair"],
			], _dg_extra())
		"treasure":
			var got: Array[String] = []
			for row: Array in dungeon.treasure():
				if ItemDB.item_type(row[0]) == "equipment":
					if player.inventory.add_instance(row[0]):
						got.append(ItemDB.display_name(row[0]))
				else:
					var left := player.inventory.add(row[0], int(row[1]))
					got.append("%s ×%d" % [ItemDB.display_name(row[0]), int(row[1]) - left])
			hud.show_screen("treasure", "보물", "상자 안에서 찾았다:\n" + ", ".join(got), [["계속", _next_room, true, "", "leave", true]], _dg_extra())
		"event":
			hud.show_screen("event", "이상한 기척", "어둠 속에서 무언가가 단테를 지켜본다. 다가갈까?\n(기프트를 얻거나, 다치거나, 무언가와 마주친다)", [
				["다가간다", func() -> void:
					var ev := dungeon.event_roll()
					if ev == "gift":
						_offer_gifts("기척이 사라진 자리에 무언가 남았다.", 1)
					elif ev == "pearl":
						_start_pearl_fight()
					elif ev == "fish":
						_start_fish_fight()
					elif ev == "fox":
						_start_event_foe(dungeon.fox_def(), "떠돌이 여우")
					elif ev == "legs":
						_start_event_foe(dungeon.legs_def(), "키다리 요정")
					else:
						player.take_damage(maxi(1, player.max_hp / 4))
						player.apply_status("bleed", 2, 2)
						if player.alive:
							hud.show_screen("event", "이상한 기척", "무언가가 할퀴고 사라졌다. (체력 -25%, 출혈)", [["계속", _next_room, true, "", "leave", true]], _dg_extra()), true, "기프트를 얻거나, 다치거나, 싸운다", "event"],
				["모른 척 지나간다", _next_room, true, "아무 일도 일어나지 않는다", "leave"],
			], _dg_extra())


## 나는 비워내느니 전투 시작: 첫번째 업보 — 무작위 캐릭터(단테·적 모두)에게 업보 1 (사용자 지정)
func _begin_karma_fight() -> void:
	var pool: Array = [player]
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).is_alive():
			pool.append(e)
	var who: Node = pool[rng.randi_range(0, pool.size() - 1)]
	who.call("add_karma", int(EnemyDB.get_def(Karma.BOSS_KEY).get("first_karma", 1)))
	last_first_karma = who
	hud.show_toast("나는 비워내느니 — 첫번째 업보")


var last_first_karma: Node = null  ## 테스트용


## 이상한 기척 → 걷는 진주 (사용자 지정 환상체). 쓰러뜨리면 생체 맹독 바이알
func _start_pearl_fight() -> void:
	dungeon.pearl_fight = true
	hud.close_menu()
	_spawn_fight(dungeon.pearl_def(), true)
	GameAudio.music("boss")
	hud.show_toast("기척의 정체 — 걷는 진주")


## 이상한 기척 → 단수어 (사용자 지정 환상체). 처치 보상은 지정되지 않아 일반 전투 방처럼 끝난다
func _start_fish_fight() -> void:
	_start_event_foe(dungeon.fish_def(), "단수어")


## 이상한 기척 → 보상이 정해지지 않은 환상체 한 마리 (단수어·떠돌이 여우)
var event_foe_name := ""


func _start_event_foe(st: Dictionary, foe_name: String) -> void:
	event_foe_name = foe_name
	hud.close_menu()
	_spawn_fight(st, true)
	GameAudio.music("boss")
	hud.show_toast("기척의 정체 — " + foe_name)


func _dungeon_shop(msg: String = "") -> void:
	if dungeon.shop_gift == "":
		var g := Gifts.pick(player.gifts, 1, dungeon.rng)
		dungeon.shop_gift = g[0] if not g.is_empty() else "-"
	var inv := player.inventory
	var opts: Array = []
	var mult := dungeon.shop_mult()  # 제약: 상점 가격 2배 (하나마다 ×2)
	if dungeon.shop_gift != "-":
		var gid := dungeon.shop_gift
		var gp := MirrorDungeon.SHOP_GIFT * mult
		opts.append(["기프트 %s — 광기 %d" % [Gifts.name_of(gid), gp], func() -> void:
			inv.remove("ahn", gp)
			player.gifts.append(gid)
			dungeon.shop_gift = "-"
			_dungeon_shop("%s 을(를) 얻었다." % Gifts.name_of(gid)), inv.count_of("ahn") >= gp, Gifts.desc_of(gid), "gift"])
	var rc0 := Crafting.repair_cost(inv.equipment["weapon"]) + Crafting.repair_cost(inv.equipment["armor"])
	var rc := rc0 * mult
	opts.append(["장비 수리 — 광기 %d" % rc, func() -> void:
		var msg2 := Crafting.repair(player.inventory)
		if mult > 1:  # 제약 '상점 가격 2배': 원래 값은 repair 가 냈으니 나머지를 더 낸다
			inv.remove("ahn", rc0 * (mult - 1))
		_dungeon_shop(msg2), rc > 0 and inv.count_of("ahn") >= rc, "장착한 장비 내구도를 채운다" if rc > 0 else "고칠 장비가 없다", "repair"])
	opts.append(["나간다", _next_room, true, "", "leave", true])
	hud.show_screen("shop", "상점", (msg + "\n" if msg != "" else "") + "거울 조각 사이에 노점이 펼쳐져 있다.", opts, _dg_extra())


## 기프트 n 개 중 하나 고르기 (정예 보상·이상한 기척).
func _offer_gifts(line: String, n: int = 3, hardship: bool = false) -> void:
	var picks := Gifts.pick(player.gifts, n, dungeon.rng)
	if picks.is_empty():
		var hd := dungeon.roll_hardship() if hardship else ""
		hud.show_screen("gift", "E.G.O 기프트", line + "\n(더 얻을 기프트가 없다)", [["계속", func() -> void:
			_take_hardship(hd)
			_next_room(), true, "", "leave", hd == "", MirrorDungeon.hardship_label(hd) if hd != "" else ""]], _dg_extra())
		return
	var opts: Array = []
	for g: String in picks:
		var hd := dungeon.roll_hardship() if hardship else ""
		opts.append([Gifts.name_of(g), func() -> void:
			player.gifts.append(g)
			_take_hardship(hd)
			_next_room(), true, Gifts.desc_of(g), "gift", false, MirrorDungeon.hardship_label(hd) if hd != "" else ""])
	hud.show_screen("gift", "E.G.O 기프트 선택", line + "\n하나를 고른다. 던전 안에서만 유지된다.", opts, _dg_extra())


## 도상구축 카드 보상: 3장 중 1장 (설계서 4.3). 얻은 카드는 던전 밖에서도 남는다.
func _offer_card(line: String) -> void:
	var opts: Array = []
	for id: String in dungeon.roll_cards(3):
		var cid := id
		var hd := dungeon.roll_hardship()
		var stars := MirrorShop.stars_of(cid) if Cards.is_identity(cid) else 1
		opts.append(["%s %s · %s" % ["★".repeat(stars), Cards.sinner_of(cid), Cards.name_of(cid)], func() -> void:
			_take_hardship(hd)
			player.inventory.cards_owned[cid] = int(player.inventory.cards_owned.get(cid, 0)) + 1
			hud.show_toast("카드 %s 을(를) 얻었다 (도상구축에서 덱에 넣기)" % Cards.name_of(cid))
			_next_room(), true, str(Cards.get_def(cid)["desc"]), "card", false, MirrorDungeon.hardship_label(hd)])
	hud.show_screen("card", "카드 보상", line + "\n카드 한 장을 고른다. 버스의 도상구축에서 덱에 넣을 수 있다.", opts, _dg_extra())


## 방을 마치고 다음 갈림길로. 던전이 끝났으면 보상 후 버스로.
func _next_room() -> void:
	if not in_dungeon:
		return
	if not player.alive:
		return
	var floor_before := dungeon.floor_no
	if dungeon.finish_room():
		var got := _give(_with_constraint_ahn(MirrorDungeon.FINISH_REWARD))
		hud.show_screen("finish", "거울 던전 돌파", "[%s] %d층을 모두 돌파했다.\n보상: %s\nE.G.O 기프트는 사라진다." % [dungeon.difficulty_name(), dungeon.max_floors(), got], [["버스로", func() -> void: end_dungeon(true), true, "메피스토펠레스로 돌아간다", "leave"]], _dg_extra())
		return
	if dungeon.floor_no != floor_before:
		var got := _give(_with_constraint_ahn(MirrorDungeon.FLOOR_REWARD))
		var go_on: Callable = show_constraint_pick if dungeon.needs_constraint_pick() else show_dungeon_map
		hud.show_screen("floor", "%d층 돌파" % floor_before, "보상: %s\n더 깊은 %d층으로 내려간다." % [got, dungeon.floor_no], [["내려간다", go_on, true, "%d층 · %s" % [dungeon.floor_no, dungeon.floor_def()["area"]], "floor"]], _dg_extra())
		return
	show_dungeon_map()


## 층·돌파 보상에 제약 광기를 더한다 (제약 1개마다 +150)
func _with_constraint_ahn(reward: Dictionary) -> Dictionary:
	var r := reward.duplicate()
	if dungeon != null and dungeon.constraint_ahn() > 0:
		r["ahn"] = int(r.get("ahn", 0)) + dungeon.constraint_ahn()
	return r


func _give(reward: Dictionary) -> String:
	var parts: Array[String] = []
	for id: String in reward:
		player.inventory.add(id, int(reward[id]))
		parts.append("%s ×%d" % [ItemDB.display_name(id), int(reward[id])])
	return ", ".join(parts)


## 전투 방 정리: 떨어진 전리품을 모두 줍고, 정예면 기프트 선택.
func _dungeon_room_cleared() -> void:
	for l: Node in get_tree().get_nodes_in_group("loot"):
		var d := l as LootDrop
		if d and is_instance_valid(d):
			player.pick_up(d.item_id, d.count)
			d.queue_free()
	var bonus := int(Gifts.total(player.gifts, "ahn_on_clear"))
	if bonus > 0:
		player.inventory.add("ahn", bonus)
	GameAudio.play("stage_clear", 0.0)
	if dungeon.pearl_fight:  # 걷는 진주 처치 보상 (사용자 지정): 생체 맹독 바이알
		dungeon.pearl_fight = false
		var line := "걷는 진주를 쓰러뜨렸다."
		if not player.inventory.has_relic("bio_venom_vial") and player.inventory.add("bio_venom_vial", 1) == 0:
			line += "\n껍데기 속에서 %s 을(를) 얻었다." % ItemDB.display_name("bio_venom_vial")
		elif not player.inventory.has_relic("bio_venom_vial"):
			line += "\n가방이 가득 차 %s 을(를) 챙기지 못했다." % ItemDB.display_name("bio_venom_vial")
		hud.show_screen("treasure", "이상한 기척", line, [["계속", _next_room, true, "다음 갈림길로", "leave"]], _dg_extra())
	elif dungeon.current == "event":  # 단수어·떠돌이 여우·키다리 요정: 처치 보상은 지정되지 않음
		hud.show_screen("treasure", "이상한 기척", "%s을(를) 쓰러뜨렸다." % event_foe_name, [["계속", _next_room, true, "다음 갈림길로", "leave"]], _dg_extra())
	elif dungeon.current == "elite":
		var eline := "정예를 쓰러뜨렸다."
		if dungeon.spiral_fight:  # 경멸의 나선 처치 보상 (사용자 지정): 경외심
			dungeon.spiral_fight = false
			eline = "경멸의 나선을 쓰러뜨렸다."
			if not player.inventory.has_relic("awe"):
				if player.inventory.add("awe", 1) == 0:
					eline += " %s 을(를) 얻었다." % ItemDB.display_name("awe")
				else:
					eline += " 가방이 가득 차 %s 을(를) 챙기지 못했다." % ItemDB.display_name("awe")
		_offer_gifts(eline, 3, true)
	elif dungeon.current == "boss":
		_offer_card("층 보스를 쓰러뜨렸다.")
	else:
		var hd := dungeon.roll_hardship()
		hud.show_screen("combat", "전투 정리", "방을 정리했다. 전리품을 챙겼다.\n보상에는 고난이 따라붙는다. 그 던전이 끝날 때까지 적이 강해진다.", [["계속", func() -> void:
			_take_hardship(hd)
			_next_room(), true, "다음 갈림길로", "leave", false, MirrorDungeon.hardship_label(hd)]], _dg_extra())


## 고난을 받는다: 그 던전이 끝날 때까지 이후 전투의 적에게 적용 (사용자 지정)
func _take_hardship(id: String) -> void:
	if id == "" or dungeon == null:
		return
	dungeon.add_hardship(id)
	hud.show_toast("고난 %s — %s" % [MirrorDungeon.HARDSHIPS[id]["name"], MirrorDungeon.HARDSHIPS[id]["desc"]])


## 던전을 나온다: 기프트는 사라지고 재료·장비는 남는다 (설계서 4.3).
func end_dungeon(success: bool) -> void:
	in_dungeon = false
	hud.dungeon_mode = false
	player.gifts.clear()
	player.clear_dungeon_constraints()
	hud.close_menu()
	enter_bus(bus_next)
	hud.show_toast("거울 던전 돌파! 버스로 돌아왔다" if success else "거울 던전에서 물러나 버스로 돌아왔다")


## 던전·도서관에서 쓰러지면 게임 오버 대신 버스로 (게임 오리지널 규칙).
func _on_player_died_main() -> void:
	if not in_dungeon and not in_library:
		return
	if in_library and not player.bloom_dead:  # 도서관: 단테도 노란 빛 조각으로 변해 사라진다 (개화 사망이면 동백꽃 연출이 우선)
		player.library_vanish()
	await get_tree().create_timer(1.0).timeout
	player.revive()
	if in_library:
		end_library(false)
	else:
		end_dungeon(false)


# ───────────────────────── 도서관 (스테이지와 따로) ─────────────────────────

## 도서관 창: 도서관 스테이지 목록. 고르면 그 층으로 간다. (사용자 지정: 따로 창)
func open_library() -> void:
	var opts: Array = []
	for i in LIBRARY.size():
		var st: Dictionary = LIBRARY[i]
		var done := library_cleared(i)
		opts.append(["%s — %s%s" % [st["id"], st["area"], "  (클리어)" if done else ""], start_library.bind(i)])
	opts.append(["돌아가기", func() -> void: hud.close_menu()])
	hud.show_menu("도서관", "도서관의 층을 고른다.\n처음 클리어하면 보상을 얻는다. 쓰러지면 버스로 돌아온다.", opts)


## 이 도서관 스테이지의 보상을 이미 다 받았는가 (보상 카드·E.G.O 를 모두 가짐)
func library_cleared(i: int) -> bool:
	var key: String = LIBRARY[i]["key"]
	for id: String in Cards.identities_for_chapter(key):
		if int(player.inventory.cards_owned.get(id, 0)) == 0:
			return false
	for eid: String in Ego.rewards_for_chapter(key):
		if not player.inventory.owns_ego(eid):
			return false
	return true


func start_library(i: int) -> void:
	hud.close_menu()
	GameAudio.play("bus_engine", 0.0)
	library_index = clampi(i, 0, LIBRARY.size() - 1)
	in_library = true
	hud.dungeon_mode = true  # 쓰러져도 게임 오버 화면 대신 버스로
	var st: Dictionary = LIBRARY[library_index]
	_spawn_fight(st, st["theme"] != map.theme)
	for e: Node in get_tree().get_nodes_in_group("enemies"):  # 도서관 사망 연출 (노란 빛 조각)
		(e as Enemy).library_death = true
	player.reset_rewind(1)
	hud.show_toast("%s — %s" % [st["id"], st["area"]])


func _library_cleared() -> void:
	GameAudio.play("stage_clear", 0.0)
	var st: Dictionary = LIBRARY[library_index]
	var got := grant_identities(str(st["key"]))
	var msg := "%s — %s 를 돌파했다." % [st["id"], st["area"]]
	if got.is_empty():
		msg += "\n(보상은 이미 받았다)"
	hud.show_menu("%s 클리어" % st["id"], msg, [["버스로", func() -> void: end_library(true)]])


func end_library(success: bool) -> void:
	in_library = false
	hud.dungeon_mode = false
	hud.close_menu()
	enter_bus(bus_next)
	hud.show_toast("도서관을 나와 버스로 돌아왔다" if success else "도서관에서 물러나 버스로 돌아왔다")
	hud.show_toast("거울 던전에서 쓰러졌다 — 버스로 돌아왔다 (기프트 잃음)")
