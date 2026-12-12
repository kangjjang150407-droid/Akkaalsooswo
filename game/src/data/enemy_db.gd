class_name EnemyDB
extends RefCounted
## 스테이지 1 적 정의. 이름·외형·행동 설명은 사용자 제공 설정을 따른다.
## 체력·피해·속도·확률 같은 수치는 게임 밸런스용 임시값(게임 오리지널)이다.
##
## 스테이지 1 강화(사용자 요청): 체력 약 +35%, 피해 약 +25%, 속도 약 +7% (수치는 게임 오리지널).
## inflict: [상태 효과, 위력, 횟수] — 공격 적중 시 부여 (사용자 지정: 흑단여왕의 사과 파열,
##   종말 달력 화상(공격은 종말 토우가 한다), 황금빛의 사과·거짓 사과 출혈). 위력·횟수는 임시값.
## attack: melee(무기·팔 휘두르기) / shockwave(충격파) / lunge(돌진 기습) / ebony(덩굴 꿰뚫기·솟구치기) / none(공격 안 함)

const DROP_COMMON := [
	["ahn", 5, 15, 1.0],
	["scrap_metal", 1, 3, 0.7],
	["cloth_scrap", 1, 2, 0.5],
	["bandage", 1, 1, 0.18],
	["rusty_knife", 1, 1, 0.05],
]
const DROP_BOSS := [
	["ahn", 60, 120, 1.0],
	["scrap_metal", 3, 6, 1.0],
	["bandage", 1, 2, 0.8],
]

const DEFS := {
	"backstreet_rat": {
		"name": "뒷골목 쥐", "art": "backstreet_rat", "hp": 46, "speed": 56.0, "damage": 9,
		"attack": "melee", "range": 17.0, "hit_range": 23.0, "windup": 0.5, "recover": 0.65,
		"radius": 6.0, "faction": "backstreet",
	},
	"head_rat": {
		"name": "대가리 쥐", "art": "head_rat", "hp": 96, "speed": 50.0, "damage": 14,
		"attack": "melee", "range": 19.0, "hit_range": 26.0, "windup": 0.6, "recover": 0.7,
		"radius": 7.0, "faction": "backstreet",
	},
	"g_remnant": {
		"name": "G사 패잔병", "art": "g_remnant", "hp": 80, "speed": 58.0, "damage": 12,
		"attack": "melee", "range": 19.0, "hit_range": 27.0, "windup": 0.55, "recover": 0.65,
		"radius": 6.0, "faction": "g_corp", "extra_chance": 0.25,
	},
	"g_remnant_keen": {
		"name": "예리한 G사 패잔병", "art": "g_remnant_keen", "hp": 100, "speed": 66.0, "damage": 13,
		"attack": "melee", "range": 19.0, "hit_range": 27.0, "windup": 0.45, "recover": 0.55,
		"radius": 6.0, "faction": "g_corp", "extra_chance": 0.45,
	},
	"g_manager_old": {
		"name": "노쇠한 G사 부장", "art": "g_manager_old", "hp": 260, "speed": 32.0, "damage": 18,
		"attack": "shockwave", "range": 44.0, "hit_range": 52.0, "windup": 0.9, "recover": 1.1,
		"radius": 8.0, "faction": "g_corp", "buff_allies": true, "boss": true, "knock_resist": 0.6,
	},
	"ebony_apple": {
		"name": "흑단여왕의 사과", "art": "ebony_apple", "risk": "WAW", "hp": 640, "speed": 24.0, "damage": 21,
		"attack": "ebony", "range": 110.0, "hit_range": 0.0, "windup": 0.85, "recover": 1.0,
		"radius": 11.0, "faction": "abnormality", "defense": 0.5, "boss": true, "knock_resist": 1.0,
		"inflict": ["rupture", 3, 2],
	},
	"doom_calendar": {
		"name": "종말 달력", "art": "doom_calendar", "risk": "HE", "hp": 340, "speed": 12.0, "damage": 0,
		"attack": "none", "range": 0.0, "hit_range": 0.0, "windup": 1.0, "recover": 1.0,
		"radius": 10.0, "faction": "abnormality", "boss": true, "knock_resist": 1.0,
		"spawns": "doom_clay", "spawn_max": 4, "spawn_cd": 0.8,
	},
	"doom_clay": {
		"name": "종말 토우", "art": "doom_clay", "hp": 52, "speed": 54.0, "damage": 10,
		"attack": "melee", "range": 17.0, "hit_range": 24.0, "windup": 0.5, "recover": 0.6,
		"radius": 6.0, "faction": "abnormality", "no_drop": true,
		"inflict": ["burn", 2, 3],  # 종말 달력의 공격 = 종말 토우
	},
	"golden_apple": {
		"name": "황금빛의 사과", "art": "golden_apple", "risk": "HE", "hp": 270, "speed": 41.0, "damage": 13,
		"attack": "melee", "range": 16.0, "hit_range": 22.0, "windup": 0.55, "recover": 0.7,
		"radius": 8.0, "faction": "abnormality", "boss": true, "knock_resist": 0.7,
		"lifesteal": true, "transform_into": "false_apple", "inflict": ["bleed", 2, 2],
	},
	"false_apple": {
		"name": "거짓 사과", "art": "false_apple", "risk": "HE", "hp": 340, "speed": 50.0, "damage": 18,
		"attack": "lunge", "range": 70.0, "hit_range": 20.0, "windup": 0.6, "recover": 0.9,
		"radius": 10.0, "faction": "abnormality", "boss": true, "knock_resist": 0.8, "lifesteal": true,
		"inflict": ["bleed", 3, 3],
	},
}


static func get_def(key: String) -> Dictionary:
	return DEFS.get(key, DEFS["backstreet_rat"])


static func display_name(key: String) -> String:
	return get_def(key)["name"]
