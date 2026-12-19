class_name MirrorDungeon
extends RefCounted
## 거울 던전 한 번의 진행 상태 (4단계 로그라이크). 화면과 분리된 순수 로직.
## 설계서 4.3: 층마다 갈림길에서 다음 방을 골라 내려가고, 방 배치·적 구성·보상은 무작위.
## 방 유형: 전투, 정예, 이상한 기척(위험한 선택지), 상점, 휴식, 보물, 보스.
## 원작 거울 던전의 세부 규칙은 확인하지 않았으므로 층 수·방 수·확률·보상은 모두 게임 오리지널이다.
## 적은 스테이지 1·2에서 쓰는 사용자 지정 적을 다시 쓴다.

const FLOORS := 3  ## 노말 난이도의 층 수 (하드·익스트림은 DIFFICULTY 의 floors)

## 던전 난이도 (사용자 지정): 최대 층 수와 층 보스 카드 보상의 등급 확률.
## stars: [[등급, 확률], ...] — 1성 = 기본 수감자 카드, 2·3성 = 인격 카드 (MirrorShop.stars_of).
## 노말 3층은 기존 그대로. 확률 수치(85/15, 85/15, 95/5)는 사용자가 고른 값.
const DIFFICULTY := {
	"normal": {"name": "노말", "floors": 3, "stars": [[1, 0.85], [2, 0.15]], "desc": "최대 3층 · 1성 카드 위주, 낮은 확률로 2성"},
	"hard": {"name": "하드", "floors": 10, "stars": [[2, 0.85], [3, 0.15]], "desc": "최대 10층 · 2성 카드 위주, 낮은 확률로 3성"},
	"extreme": {"name": "익스트림", "floors": 15, "stars": [[3, 0.95], [2, 0.05]], "desc": "최대 15층 · 11층부터 제약 · 3성 카드 위주, 매우 낮은 확률로 2성"},
}
const DIFFICULTY_ORDER := ["normal", "hard", "extreme"]
const DEPTH_STEP := 0.05  ## 게임 오리지널: 4층부터 한 층 내려갈 때마다 적 최대 체력·피해량 +5%

## 제약 (사용자 지정, 익스트림 11층부터): 층에 들어갈 때 고른다. 같은 제약을 여러 번 고를 수 있고(효과 중첩),
## 그 던전이 끝날 때까지 쌓인다. 던전 전체에서 최대 12개. 고른 제약 1개마다 층 보상 광기 +150 (사용자 지정).
## 중첩 방식(게임 오리지널): '×2'·'-10%' 는 곱으로, 나머지는 더해서 쌓인다.
const CONSTRAINT_FROM := 11
const CONSTRAINT_MAX := 12
const CONSTRAINT_AHN := 150
const CONSTRAINTS := {
	"hp_down": {"tag": "체력 -10%", "name": "체력 -10%", "desc": "단테 최대 체력 -10%"},
	"shop_x2": {"tag": "상점 2배", "name": "상점 가격 2배", "desc": "상점 내 모든 기능의 가격 2배"},
	"sp_dmg_x2": {"tag": "정신력 피해 2배", "name": "정신력 피해 ×2", "desc": "받는 정신력 피해량 ×2"},
	"sp_max_down": {"tag": "정신력 -5", "name": "정신력 최댓값 -5", "desc": "단테 정신력 최댓값 5 감소"},
	"enemy_sp": {"tag": "적 정신력 회복", "name": "적 정신력 회복", "desc": "30초마다 모든 적이 정신력 10 회복"},
	"no_first_stagger": {"tag": "흐트러짐 삭제", "name": "첫 흐트러짐 삭제", "desc": "모든 적의 흐트러짐 구간 중 첫 번째 구간 삭제"},
	"enemy_shield": {"tag": "보호막 3000", "name": "보호막 3000", "desc": "모든 적에게 보호막 3000 부여"},
	"enemy_hp": {"tag": "적 체력 +30%", "name": "적 체력 +30%", "desc": "모든 적의 최대 체력 +30%"},
	"status_x2": {"tag": "상태 부여 2배", "name": "상태 부여 2배", "desc": "적이 공격으로 부여하는 화상·출혈·진동·파열·침잠 부여량 2배"},
}
const STEPS := 5  ## 한 층: 고르는 방 4개 + 보스 방

const ROOM_NAMES := {
	"combat": "전투", "elite": "정예", "event": "이상한 기척", "shop": "상점",
	"rest": "휴식", "treasure": "보물", "boss": "보스",
}
## 갈림길 카드 설명 (게임 오리지널)
const ROOM_DESC := {
	"combat": "적 무리와 싸운다", "elite": "강한 적 · 이기면 E.G.O 기프트", "event": "무슨 일이 일어날지 모른다",
	"shop": "광기로 기프트·수리", "rest": "체력 회복 또는 무료 수리", "treasure": "광기를 줍는다", "boss": "층의 주인 · 이기면 카드 보상",
}
## 갈림길에 나올 방 가중치
const ROOM_WEIGHTS := {"combat": 40, "elite": 12, "event": 14, "shop": 10, "rest": 10, "treasure": 14}

## 층별 배경·적 구성
const FLOOR_DEFS := [
	{"theme": "backstreet", "area": "뒷골목",
		"pool": ["backstreet_rat", "head_rat", "g_remnant", "g_remnant_keen"], "count": [6, 8],
		"elite": [["kong_boss", 1], ["kong_tough", 2]],
		"boss": [["g_manager_old", 1], ["g_remnant", 3], ["g_remnant_keen", 2]]},
	{"theme": "casino", "area": "카지노",
		"pool": ["kong_tough", "kong_hater", "guard_stern", "guard_resolve", "mariachi_rhythm", "mariachi_joy"], "count": [7, 9],
		"elite": [["guard_chief", 1], ["guard_stern", 2]],
		"boss": [["mariachi_aid", 1], ["mariachi_joy", 2], ["mariachi_rhythm", 2]]},
	{"theme": "tunnel", "area": "땅굴",
		"pool": ["iron_fit", "iron_fat", "slave", "frozen_slave"], "count": [7, 9],
		"elite": [["wanna_hit", 1]], "elite_theme": "paint_factory",  # 사용자 지정: 너 맞아볼래? 매우? 가 나오는 정예 방의 배경
		"boss": [["iron_boss", 1], ["iron_fat", 2], ["iron_fit", 2]]},
	# 4층부터 (사용자 지정: 기존 스테이지의 적·배경을 다시 쓴다. 층 구성은 게임 오리지널)
	{"theme": "alley10", "area": "10구 뒷골목",
		"pool": ["kong_tough", "kong_hater", "guard_stern", "guard_resolve"], "count": [7, 9],
		"elite": [["kong_boss", 1], ["kong_hater", 2]],
		"boss": [["guard_chief", 1], ["guard_stern", 2], ["guard_resolve", 2]]},
	{"theme": "frozen", "area": "얼어붙은 곳",
		"pool": ["frozen_slave", "slave", "iron_fit", "iron_fat"], "count": [7, 9],
		"elite": [["stronger_now", 2]],
		"boss": [["woken_neighbor", 2], ["frozen_slave", 3]]},
	{"theme": "kcorp_gate", "area": "K사 검문소",
		"pool": ["k_extract1", "k_extract2", "n_small_hammer"], "count": [7, 9],
		"elite": [["k_extract2", 3]],
		"boss": [["n_mid_hammer", 2], ["k_extract2", 3]]},
	{"theme": "kalf_village", "area": "칼프 마을",
		"pool": ["n_small_hammer", "n_mid_hammer", "k_extract1"], "count": [7, 9],
		"elite": [["n_mid_hammer", 3]],
		"boss": [["guido", 1], ["n_small_hammer", 3]]},
	{"theme": "underground", "area": "지하",
		"pool": ["four_beast", "writhing_beast", "n_mid_hammer"], "count": [3, 4],
		"elite": [["heretic_inquisitor", 1]],
		"boss": [["heretic_inquisitor", 2], ["four_beast", 1]]},
	{"theme": "kcorp_lab", "area": "K사 연구소",
		"pool": ["k_drone", "k_regen_drone", "k_extract1", "k_extract2"], "count": [8, 10],
		"elite": [["k_extract2", 2], ["k_regen_drone", 2]],
		"boss": [["k_extract2", 4], ["k_regen_drone", 3]]},
	{"theme": "kcorp_lab_ruined", "area": "파괴된 K사 연구소",
		"pool": ["iron_machine", "saw_machine"], "count": [8, 10],
		"elite": [["saw_machine", 4]],
		"boss": [["iron_machine", 4], ["saw_machine", 4]]},
	{"theme": "lobotomy_branch", "area": "로보토미 코퍼레이션 지부",
		"pool": ["rose_spanner_vet", "rose_spanner_shaky", "ego_slosh", "ego_hongjeok"], "count": [7, 9],
		"elite": [["ego_hongjeok_marir", 1], ["ego_hongjeok", 2]],
		"boss": [["nikolai", 1], ["rose_spanner_vet", 3]]},
	{"theme": "the_past", "area": "과거",
		"pool": ["t_collector3", "ego_slosh"], "count": [5, 7],
		"elite": [["t_collector3", 3]],
		"boss": [["t_collector3", 5]]},
	{"theme": "casino_top", "area": "카지노 꼭대기층",
		"pool": ["iron_fat", "iron_fit", "mariachi_joy", "mariachi_rhythm"], "count": [8, 10],
		"elite": [["mariachi_aid", 1], ["mariachi_joy", 2]],
		"boss": [["iron_boss", 1], ["mariachi_aid", 1], ["iron_fat", 3]]},
	{"theme": "tunnel_lab", "area": "지하 땅굴?!",
		"pool": ["iron_fit", "slave", "frozen_slave", "iron_fat"], "count": [8, 10],
		"elite": [["wanna_hit", 1]], "elite_theme": "paint_factory",
		"boss": [["stronger_now", 3], ["wanna_hit", 1]]},
	{"theme": "kalf_manor", "area": "칼프 마을 저택",
		"pool": ["n_small_hammer", "n_mid_hammer", "heretic_inquisitor"], "count": [5, 7],
		"elite": [["heretic_inquisitor", 2]],
		"boss": [["guido", 1], ["n_mid_hammer", 3], ["heretic_inquisitor", 1]]},
]

const SHOP_GIFT := 60
const FLOOR_REWARD := {"ahn": 130}  ## 사용자 지정: 1층마다 광기 +130
const FINISH_REWARD := {"ahn": 280}  ## 마지막 층: 층 보상 130 + 돌파 보너스 150

## 고난 (사용자 지정): 클리어 보상마다 하나씩 붙고, 받으면 그 던전이 끝날 때까지 적이 강해진다. 여러 개는 더해서 쌓인다.
## hp: 적 최대 체력 +, dmg: 적이 가하는 피해량 +, taken: 적이 받는 피해량 -
const HARDSHIPS := {
	"toughness": {"name": "강인함", "desc": "적 최대 체력 +30%", "hp": 0.3, "dmg": 0.0, "taken": 0.0},
	"might": {"name": "강력함", "desc": "적 피해량 +30%", "hp": 0.0, "dmg": 0.3, "taken": 0.0},
	"destruction": {"name": "파괴력", "desc": "적 피해량 +50%", "hp": 0.0, "dmg": 0.5, "taken": 0.0},
	"tenacity": {"name": "완강함", "desc": "적 받는 피해 -7.5% · 피해 +10%", "hp": 0.0, "dmg": 0.1, "taken": 0.075},
}

var hardships: Array = []  ## 받은 고난 id (중복 가능)
var difficulty := "normal"
var constraints: Array = []  ## 고른 제약 id (중복 가능, 최대 CONSTRAINT_MAX)
var floor_no := 1         ## 1..max_floors()
var step := 0             ## 이번 층에서 지난 방 수
var path: Array = []      ## 이번 층에서 고른 방 유형
var choices: Array = []   ## 지금 고를 수 있는 다음 방
var current := ""         ## 들어가 있는 방
var shop_gift := ""
var rooms_cleared := 0
var rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0, diff: String = "normal") -> void:
	rng.seed = seed_value if seed_value != 0 else randi()
	difficulty = diff if DIFFICULTY.has(diff) else "normal"
	roll_choices()


func max_floors() -> int:
	return int(DIFFICULTY[difficulty]["floors"])


func difficulty_name() -> String:
	return str(DIFFICULTY[difficulty]["name"])


## 층 보스 카드 보상: 난이도 확률로 등급을 정하고 그 등급에서 서로 다른 카드 n 장.
## 2·3성은 거울 상점에 나오는 인격 카드 ('아직 넣지 마' 카드 제외). 그 등급이 비면 남은 등급에서 채운다.
func roll_cards(n: int, cleared_v: Variant = null) -> Array:
	var pools := {1: (Cards.ORDER as Array).duplicate(), 2: [], 3: []}
	for id: String in MirrorShop.catalog(cleared_v):
		(pools[MirrorShop.stars_of(id)] as Array).append(id)
	var out: Array = []
	while out.size() < n:
		var star := roll_star()
		if (pools[star] as Array).is_empty():
			star = -1
			for k: int in [3, 2, 1]:
				if not (pools[k] as Array).is_empty():
					star = k
					break
			if star < 0:
				break
		var pool: Array = pools[star]
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return out


func roll_star() -> int:
	var r := rng.randf()
	var rows: Array = DIFFICULTY[difficulty]["stars"]
	for row: Array in rows:
		r -= float(row[1])
		if r < 0.0:
			return int(row[0])
	return int(rows[rows.size() - 1][0])


## 4층부터 깊이 보정 (게임 오리지널)
func depth_bonus() -> float:
	return DEPTH_STEP * maxi(0, floor_no - 3)


# ── 제약 ──
func constraint_count(id: String) -> int:
	return constraints.count(id)


## 지금 층에서 제약을 더 고를 수 있나 (익스트림 11층부터, 최대 12개)
func can_add_constraint() -> bool:
	return difficulty == "extreme" and floor_no >= CONSTRAINT_FROM and constraints.size() < CONSTRAINT_MAX


func add_constraint(id: String) -> bool:
	if not CONSTRAINTS.has(id) or not can_add_constraint():
		return false
	constraints.append(id)
	return true


## 층에 막 들어왔고 제약을 고를 수 있으면 true (층 진입 때 제약 선택 화면)
func needs_constraint_pick() -> bool:
	return step == 0 and can_add_constraint()


## 층·돌파 보상에 더할 광기: 지금까지 고른 제약 수 × 150
func constraint_ahn() -> int:
	return constraints.size() * CONSTRAINT_AHN


## 상점 가격 배율: 상점 가격 2배 제약 하나마다 ×2
func shop_mult() -> int:
	return 1 << constraint_count("shop_x2")


## 던전 화면 아래 표시용: [[짧은 이름, 개수], ...] (CONSTRAINTS 순서)
static func constraint_chips(list: Array) -> Array:
	var out: Array = []
	for id: String in CONSTRAINTS:
		var c := list.count(id)
		if c > 0:
			out.append([str(CONSTRAINTS[id]["tag"]), c])
	return out


func constraint_text() -> String:
	if constraints.is_empty():
		return "제약: 없음"
	var parts: Array[String] = []
	for id: String in CONSTRAINTS:
		var c := constraint_count(id)
		if c > 0:
			parts.append(str(CONSTRAINTS[id]["name"]) + (" ×%d" % c if c > 1 else ""))
	return "제약 (%d/%d): %s" % [constraints.size(), CONSTRAINT_MAX, ", ".join(parts)]


## 적에게 줄 보정: 고난 + 깊이 + 제약 {hp, dmg, taken, shield, skip_stagger, status_mult, sp_regen}
func enemy_mods() -> Dictionary:
	var t := hardship_total()
	var d := depth_bonus()
	t["hp"] = float(t["hp"]) + d + 0.3 * constraint_count("enemy_hp")
	t["dmg"] = float(t["dmg"]) + d
	t["shield"] = 3000 * constraint_count("enemy_shield")
	t["skip_stagger"] = constraint_count("no_first_stagger")
	t["status_mult"] = 1 << constraint_count("status_x2")
	t["sp_regen"] = 10 * constraint_count("enemy_sp")
	return t


func floor_def() -> Dictionary:
	return FLOOR_DEFS[clampi(floor_no - 1, 0, FLOOR_DEFS.size() - 1)]


func is_boss_next() -> bool:
	return step >= STEPS - 1


## 다음 갈림길: 마지막은 보스 방 하나, 그 전에는 2~3개 (전투 하나는 꼭 포함).
func roll_choices() -> Array:
	choices.clear()
	if is_boss_next():
		choices.append("boss")
		return choices
	var n := rng.randi_range(2, 3)
	choices.append("combat")
	while choices.size() < n:
		var t := _weighted()
		if not choices.has(t):
			choices.append(t)
	# 순서 섞기
	for i in range(choices.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: String = choices[i]
		choices[i] = choices[j]
		choices[j] = tmp
	return choices


func _weighted() -> String:
	var total := 0
	for k: String in ROOM_WEIGHTS:
		total += int(ROOM_WEIGHTS[k])
	var r := rng.randi_range(1, total)
	for k: String in ROOM_WEIGHTS:
		r -= int(ROOM_WEIGHTS[k])
		if r <= 0:
			return k
	return "combat"


## 방을 고른다. 고를 수 없는 방이면 false.
func enter(room: String) -> bool:
	if not choices.has(room):
		return false
	current = room
	path.append(room)
	if room == "shop":
		shop_gift = ""
	return true


## 지금 방을 마쳤다. 보스 방이면 다음 층(또는 끝). 던전이 끝났으면 true.
func finish_room() -> bool:
	rooms_cleared += 1
	step += 1
	var was_boss := current == "boss"
	current = ""
	if was_boss:
		if floor_no >= max_floors():
			return true
		floor_no += 1
		step = 0
		path.clear()
	roll_choices()
	return false


## 전투 방의 구성 (스테이지 정의와 같은 꼴).
## 경멸의 나선 (사용자 지정: 정예 방으로 등장). 정예 방에서 나올 확률은 게임 오리지널
var spiral_chance := 0.5  ## 사용자 요청으로 상향 (0.3 → 0.5)
var spiral_fight := false  ## 이번 정예가 경멸의 나선인가 (처치 보상: 경외심)
## 나는 비워내느니 (사용자 지정: 층 보스 방으로 등장). 층 보스 방에서 나올 확률은 게임 오리지널
var buddha_chance := 0.5  ## 사용자 요청으로 상향 (0.3 → 0.5)
var buddha_fight := false


func fight_def(room: String) -> Dictionary:
	var fd := floor_def()
	var enemies: Array = []
	var theme: String = fd["theme"]
	spiral_fight = false
	buddha_fight = false
	match room:
		"elite":
			enemies = (fd["elite"] as Array).duplicate(true)
			theme = str(fd.get("elite_theme", theme))
			if rng.randf() < spiral_chance:
				enemies = [["contempt_spiral", 1]]
				theme = "spiral_blood"
				spiral_fight = true
		"boss":
			enemies = (fd["boss"] as Array).duplicate(true)
			if rng.randf() < buddha_chance:  # 이끌려라: 아이드·귀도·노쇠한 G사 부장이 아군으로 함께 나온다
				enemies = [["red_buddha", 1]] + (EnemyDB.get_def("red_buddha")["allies"] as Array).duplicate(true)
				theme = "karma_gate"
				buddha_fight = true
		_:
			var pool: Array = (fd["pool"] as Array).duplicate()
			var a: String = pool.pop_at(rng.randi_range(0, pool.size() - 1))
			var b: String = pool.pop_at(rng.randi_range(0, pool.size() - 1))
			var total := rng.randi_range(int(fd["count"][0]), int(fd["count"][1]))
			var na := total / 2 + rng.randi_range(0, 1)
			enemies = [[a, na], [b, total - na]]
	return {
		"id": "던전 %d-%d" % [floor_no, step + 1], "area": "거울 던전 %d층 · %s" % [floor_no, fd["area"]],
		"short": "거울 던전 %d층" % floor_no, "theme": theme, "regions": [], "enemies": enemies,
	}


func path_text() -> String:
	var parts: Array[String] = []
	for r: String in path:
		parts.append(ROOM_NAMES[r])
	parts.append("?")
	return " → ".join(parts)


## 보물 방: [[아이템, 개수], ...]
func treasure() -> Array:
	return [["ahn", rng.randi_range(40, 80)]]


## 이상한 기척: 다가가면 기프트 / 피해 / 걷는 진주 / 단수어 / 떠돌이 여우 / 키다리 요정 (사용자 지정: 네 환상체는 이 방에서 나온다. 확률은 게임 오리지널)
const EVENT_ODDS := {"gift": 0.25, "hurt": 0.15, "pearl": 0.15, "fish": 0.15, "fox": 0.15, "legs": 0.15}  ## 환상체 합계 60% (사용자 요청 상향), 키다리 요정 추가로 넷이 나눠 가짐
var pearl_fight := false  ## 이번 방의 전투가 걷는 진주인가 (처치 보상: 생체 맹독 바이알)


func event_roll() -> String:
	var r := rng.randf()
	if r < float(EVENT_ODDS["gift"]):
		return "gift"
	if r < float(EVENT_ODDS["gift"]) + float(EVENT_ODDS["hurt"]):
		return "hurt"
	var acc := float(EVENT_ODDS["gift"]) + float(EVENT_ODDS["hurt"])
	for k: String in ["pearl", "fish", "fox"]:
		acc += float(EVENT_ODDS[k])
		if r < acc:
			return k
	return "legs"


## 걷는 진주 전투 (한 마리)
func pearl_def() -> Dictionary:
	return {
		"id": "던전 %d-%d" % [floor_no, step + 1], "area": "거울 던전 %d층 · 이상한 기척" % floor_no,
		"short": "거울 던전 %d층" % floor_no, "theme": "pearl_swamp", "regions": [], "enemies": [["walking_pearl", 1]],
	}


## 단수어 전투 (한 마리, 보상은 지정되지 않아 없음)
func fish_def() -> Dictionary:
	return event_foe_def("dansu_fish", "deep_water")


## 떠돌이 여우 전투 (한 마리, 보상은 지정되지 않아 없음)
func fox_def() -> Dictionary:
	return event_foe_def("stray_fox", "umbrella_rain")


## 키다리 요정 전투 (한 마리, 보상은 지정되지 않아 없음)
func legs_def() -> Dictionary:
	return event_foe_def("long_legs_fairy", "heart_forest")


func event_foe_def(foe: String, theme: String) -> Dictionary:
	return {
		"id": "던전 %d-%d" % [floor_no, step + 1], "area": "거울 던전 %d층 · 이상한 기척" % floor_no,
		"short": "거울 던전 %d층" % floor_no, "theme": theme, "regions": [], "enemies": [[foe, 1]],
	}


## 보상에 붙일 고난 하나를 무작위로 (게임 오리지널: 4종 같은 확률)
func roll_hardship() -> String:
	var keys := HARDSHIPS.keys()
	return keys[rng.randi_range(0, keys.size() - 1)]


func add_hardship(id: String) -> void:
	if HARDSHIPS.has(id):
		hardships.append(id)


## 받은 고난의 합 {hp, dmg, taken}
func hardship_total() -> Dictionary:
	var t := {"hp": 0.0, "dmg": 0.0, "taken": 0.0}
	for id: String in hardships:
		for k: String in t:
			t[k] += float(HARDSHIPS[id][k])
	return t


static func hardship_label(id: String) -> String:
	return "고난 · %s\n%s" % [HARDSHIPS[id]["name"], HARDSHIPS[id]["desc"]]


## 갈림길 화면 줄: "고난: 강인함 ×2, 파괴력"
func hardship_text() -> String:
	if hardships.is_empty():
		return "고난: 없음"
	var counts := {}
	for id: String in hardships:
		counts[id] = int(counts.get(id, 0)) + 1
	var parts: Array[String] = []
	for id: String in HARDSHIPS:
		if counts.has(id):
			parts.append(HARDSHIPS[id]["name"] + (" ×%d" % counts[id] if counts[id] > 1 else ""))
	return "고난: " + ", ".join(parts)
