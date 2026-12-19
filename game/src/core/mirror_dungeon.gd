class_name MirrorDungeon
extends RefCounted
## 거울 던전 한 번의 진행 상태 (4단계 로그라이크). 화면과 분리된 순수 로직.
## 설계서 4.3: 층마다 갈림길에서 다음 방을 골라 내려가고, 방 배치·적 구성·보상은 무작위.
## 방 유형: 전투, 정예, 이상한 기척(위험한 선택지), 상점, 휴식, 보물, 보스.
## 원작 거울 던전의 세부 규칙은 확인하지 않았으므로 층 수·방 수·확률·보상은 모두 게임 오리지널이다.
## 적은 스테이지 1·2에서 쓰는 사용자 지정 적을 다시 쓴다.

const FLOORS := 3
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
var floor_no := 1         ## 1..FLOORS
var step := 0             ## 이번 층에서 지난 방 수
var path: Array = []      ## 이번 층에서 고른 방 유형
var choices: Array = []   ## 지금 고를 수 있는 다음 방
var current := ""         ## 들어가 있는 방
var shop_gift := ""
var rooms_cleared := 0
var rng := RandomNumberGenerator.new()


func _init(seed_value: int = 0) -> void:
	rng.seed = seed_value if seed_value != 0 else randi()
	roll_choices()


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
		if floor_no >= FLOORS:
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


## 이상한 기척: 다가가면 기프트 / 피해 / 걷는 진주 / 단수어 / 떠돌이 여우 (사용자 지정: 세 환상체는 이 방에서 나온다. 확률은 게임 오리지널)
const EVENT_ODDS := {"gift": 0.25, "hurt": 0.15, "pearl": 0.2, "fish": 0.2, "fox": 0.2}  ## 사용자 요청으로 환상체 확률 상향 (30% → 60%)
var pearl_fight := false  ## 이번 방의 전투가 걷는 진주인가 (처치 보상: 생체 맹독 바이알)


func event_roll() -> String:
	var r := rng.randf()
	if r < float(EVENT_ODDS["gift"]):
		return "gift"
	if r < float(EVENT_ODDS["gift"]) + float(EVENT_ODDS["hurt"]):
		return "hurt"
	var acc := float(EVENT_ODDS["gift"]) + float(EVENT_ODDS["hurt"])
	for k: String in ["pearl", "fish"]:
		acc += float(EVENT_ODDS[k])
		if r < acc:
			return k
	return "fox"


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
