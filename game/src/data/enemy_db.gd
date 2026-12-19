class_name EnemyDB
extends RefCounted
## 스테이지 1·2 적 정의. 이름·외형·행동 설명은 사용자 제공 설정을 따른다.
## 체력·피해·속도·확률 같은 수치는 게임 밸런스용 임시값(게임 오리지널)이다.
##
## 스테이지 1 강화(사용자 요청): 체력 약 +35%, 피해 약 +25%, 속도 약 +7% (수치는 게임 오리지널).
## inflict: [상태 효과, 위력, 횟수] — 공격 적중 시 부여 (사용자 지정: 흑단여왕의 사과 파열,
##   종말 달력 화상(공격은 종말 토우가 한다), 황금빛의 사과·거짓 사과 출혈). 위력·횟수는 임시값.
## attack: melee(무기·팔 휘두르기) / shockwave(충격파) / lunge(돌진 기습) / ebony(덩굴 꿰뚫기·솟구치기) / none(공격 안 함)

const DROP_COMMON := [
	["ahn", 5, 15, 1.0],
]
const DROP_BOSS := [
	["ahn", 60, 120, 1.0],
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
		"unique_drop": "ebony_brooch",  # 흑단 브로치 (사용자 지정: 처치 후 전리품). 아직 없으면 반드시 떨어뜨림 (게임 오리지널)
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
		"unique_drop": "trapped_maggots",  # 갇힌 구더기 (사용자 지정: 처치 시 획득). 가방에 없으면 반드시 떨어뜨림 (게임 오리지널)
	},
	# ───────────── 스테이지 2 (사용자 지정 이름·구성·능력, 수치는 게임 오리지널 임시값) ─────────────
	# self_dmg_up: 적중마다 자기 피해량 +비율 / ally_dmg_up: 적중마다 아군 피해량 +비율
	# target_dmg_down: 적중마다 대상(단테) 피해량 -비율 / target_sp_down: 적중마다 대상 정신력 감소
	# smoke_support: 일정 간격으로 연기를 뿜어 같은 세력 아군 정신력 +값 / endure: 쓰러질 피해를 버티고 완전 회복(횟수)
	# freeze_hit: 적중 횟수를 쌓아 FREEZE_HITS 회째에 대상이 FREEZE_TIME 초 얼어붙음 / maraca: 공격 예고 때 마라카스 소리
	"kong_tough": {
		"name": "세보이고 싶었던 콩콩이파 조직원", "art": "kong_tough", "hp": 120, "speed": 60.0, "damage": 13,
		"attack": "melee", "range": 19.0, "hit_range": 27.0, "windup": 0.5, "recover": 0.6,
		"radius": 6.0, "faction": "kongkong", "self_dmg_up": 0.01,
	},
	"kong_hater": {
		"name": "콩을 싫어하는 콩콩이파 조직원", "art": "kong_hater", "hp": 140, "speed": 56.0, "damage": 15,
		"attack": "melee", "range": 19.0, "hit_range": 27.0, "windup": 0.55, "recover": 0.65,
		"radius": 6.0, "faction": "kongkong", "self_dmg_up": 0.01,
	},
	"kong_boss": {
		"name": "콩콩이파 보스", "art": "kong_boss", "hp": 560, "speed": 62.0, "damage": 19,
		"attack": "melee", "range": 19.0, "hit_range": 27.0, "windup": 0.45, "recover": 0.55,
		"radius": 7.0, "faction": "kongkong", "boss": true, "knock_resist": 0.6,
		"self_dmg_up": 0.03, "inflict": ["bleed", 2, 2],
	},
	"guard_stern": {
		"name": "무뚝뚝한 카지노 경호원", "art": "guard_stern", "hp": 150, "speed": 54.0, "damage": 14,
		"attack": "melee", "range": 19.0, "hit_range": 27.0, "windup": 0.55, "recover": 0.65,
		"radius": 6.0, "faction": "casino",
	},
	"guard_resolve": {
		"name": "마음을 다잡는 카지노 경호원", "art": "guard_resolve", "hp": 140, "speed": 52.0, "damage": 16,
		"attack": "melee", "range": 24.0, "hit_range": 32.0, "windup": 0.65, "recover": 0.7,
		"radius": 6.0, "faction": "casino",
	},
	"guard_chief": {
		"name": "카지노 경호원 대장", "art": "guard_chief", "hp": 620, "speed": 50.0, "damage": 22,
		"attack": "shockwave", "range": 40.0, "hit_range": 48.0, "windup": 0.85, "recover": 1.0,
		"radius": 7.0, "faction": "casino", "boss": true, "knock_resist": 0.6,
	},
	"mariachi_joy": {
		"name": "신나하는 마리아치 조직원", "art": "mariachi_joy", "hp": 130, "speed": 58.0, "damage": 24,
		"attack": "melee", "range": 19.0, "hit_range": 28.0, "windup": 0.7, "recover": 0.7,
		"radius": 6.0, "faction": "mariachi", "maraca": true, "target_dmg_down": 0.01,
	},
	"mariachi_rhythm": {
		"name": "리듬을 타는 마리아치 조직원", "art": "mariachi_rhythm", "hp": 120, "speed": 62.0, "damage": 22,
		"attack": "melee", "range": 18.0, "hit_range": 26.0, "windup": 0.65, "recover": 0.65,
		"radius": 6.0, "faction": "mariachi", "maraca": true, "target_dmg_down": 0.01,
	},
	"mariachi_aid": {
		"name": "마리아치 보스 아이드", "art": "mariachi_aid", "hp": 700, "speed": 56.0, "damage": 26,
		"attack": "melee", "range": 20.0, "hit_range": 29.0, "windup": 0.7, "recover": 0.7,
		"radius": 7.0, "faction": "mariachi", "boss": true, "knock_resist": 0.6, "maraca": true,
		"ally_dmg_up": 0.03,
	},
	"iron_fit": {
		"name": "운동을 많이 한 철공회 조직원", "art": "iron_fit", "hp": 170, "speed": 58.0, "damage": 17,
		"attack": "melee", "range": 24.0, "hit_range": 33.0, "windup": 0.55, "recover": 0.6,
		"radius": 6.0, "faction": "iron", "target_sp_down": 5,
	},
	"iron_fat": {
		"name": "밥을 많이 먹은 철공회 조직원", "art": "iron_fat", "hp": 220, "speed": 44.0, "damage": 19,
		"attack": "melee", "range": 20.0, "hit_range": 28.0, "windup": 0.7, "recover": 0.75,
		"radius": 8.0, "faction": "iron", "target_sp_down": 5, "knock_resist": 0.3,
	},
	"iron_boss": {
		"name": "철공회 보스", "art": "iron_boss", "hp": 950, "speed": 26.0, "damage": 24,
		"attack": "melee", "range": 26.0, "hit_range": 36.0, "windup": 0.9, "recover": 1.0,
		"radius": 13.0, "faction": "iron", "boss": true, "knock_resist": 1.0,
		"smoke_support": 5, "smoke_cd": 4.0, "smoke_range": 170.0,
	},
	"slave": {
		"name": "노예", "art": "slave", "hp": 150, "speed": 48.0, "damage": 22,
		"attack": "smash", "range": 26.0, "hit_range": 16.0, "windup": 0.8, "recover": 0.8,
		"radius": 6.0, "faction": "tunnel",
	},
	"stronger_now": {
		"name": "나 세졌어! 진짜?", "art": "stronger_now", "hp": 110, "speed": 56.0, "damage": 18,
		"attack": "melee", "range": 26.0, "hit_range": 34.0, "windup": 0.6, "recover": 0.65,
		"radius": 7.0, "faction": "casino_underground", "boss": true, "knock_resist": 0.5, "endure": 4,
	},
	"wanna_hit": {
		"name": "너 맞아볼래? 매우?", "art": "wanna_hit", "hp": 160, "speed": 52.0, "damage": 24,
		"attack": "lunge", "range": 64.0, "hit_range": 20.0, "windup": 0.65, "recover": 0.85,
		"radius": 8.0, "faction": "abnormality", "boss": true, "knock_resist": 0.7, "endure": 4,
	},
	"pink_lure": {
		"name": "홀리는 분홍신", "art": "pink_lure", "hp": 110, "speed": 60.0, "damage": 16,
		"attack": "melee", "range": 18.0, "hit_range": 26.0, "windup": 0.5, "recover": 0.6,
		"radius": 6.0, "faction": "casino_underground", "boss": true, "knock_resist": 0.4, "endure": 4,
	},
	"pink_charm": {
		"name": "매혹하는 분홍신", "art": "pink_charm", "hp": 120, "speed": 62.0, "damage": 18,
		"attack": "melee", "range": 18.0, "hit_range": 26.0, "windup": 0.5, "recover": 0.6,
		"radius": 6.0, "faction": "casino_underground", "boss": true, "knock_resist": 0.4, "endure": 4,
	},
	"click_walk": {
		"name": "또각또각? 걸어!", "art": "click_walk", "hp": 150, "speed": 54.0, "damage": 20,
		"attack": "lunge", "range": 60.0, "hit_range": 20.0, "windup": 0.6, "recover": 0.8,
		"radius": 7.0, "faction": "abnormality", "boss": true, "knock_resist": 0.5, "endure": 4,
	},
	"frozen_slave": {
		"name": "얼어버린 노예", "art": "frozen_slave", "hp": 150, "speed": 50.0, "damage": 14,
		"attack": "melee", "range": 22.0, "hit_range": 30.0, "windup": 0.6, "recover": 0.7,
		"radius": 6.0, "faction": "frozen", "freeze_hit": true,
	},
	"woken_neighbor": {
		"name": "깨어난 이웃", "art": "woken_neighbor", "hp": 210, "speed": 54.0, "damage": 17,
		"attack": "melee", "range": 20.0, "hit_range": 28.0, "windup": 0.6, "recover": 0.7,
		"radius": 7.0, "faction": "frozen", "freeze_hit": true, "knock_resist": 0.3,
	},
	# ── 스테이지 3 (미리 만든 적, 아직 어느 스테이지에도 넣지 않음) ──
	# 사용자 지정: 방패나 진압봉을 휘둘러 제압. 방패 적중 시 진동 4, 진압봉 적중 시 파열 3.
	# inflict_cycle: 공격마다 차례로 바뀌는 [무기 이름, 상태 효과, 위력, 횟수]. 횟수·체력 등 수치는 게임 오리지널.
	# 1등급은 참고 그림에 방패가 없어 진압봉만 쓴다 (해석, 사용자 확인 필요).
	"k_extract1": {
		"name": "K사 1등급 적출직", "art": "k_extract1", "hp": 190, "speed": 58.0, "damage": 16,
		"attack": "melee", "range": 22.0, "hit_range": 30.0, "windup": 0.5, "recover": 0.6,
		"radius": 7.0, "faction": "k_corp", "knock_resist": 0.3,
		"inflict_cycle": [["진압봉", "rupture", 3, 2]],
	},
	"k_extract2": {
		"name": "K사 2등급 적출직", "art": "k_extract2", "hp": 230, "speed": 50.0, "damage": 15,
		"attack": "melee", "range": 22.0, "hit_range": 30.0, "windup": 0.6, "recover": 0.7,
		"radius": 8.0, "faction": "k_corp", "defense": 0.2, "knock_resist": 0.5,
		"inflict_cycle": [["방패", "tremor", 4, 2], ["진압봉", "rupture", 3, 2]],
	},
	# 사용자 지정: 망치를 내리치고 못으로 고정하며 공격, 적중 시 출혈. 출혈 위력·횟수와 수치는 게임 오리지널.
	"n_small_hammer": {
		"name": "N사 작은망치", "art": "n_small_hammer", "hp": 210, "speed": 46.0, "damage": 18,
		"attack": "melee", "range": 22.0, "hit_range": 30.0, "windup": 0.7, "recover": 0.75,
		"radius": 8.0, "faction": "n_corp", "defense": 0.15, "knock_resist": 0.5,
		"inflict": ["bleed", 3, 2],
	},
	# 사용자 지정: 망치를 내리쳐 못을 박아 고정, 적중 시 출혈 3. 횟수·체력 등 수치는 게임 오리지널.
	"n_mid_hammer": {
		"name": "N사 중간망치", "art": "n_mid_hammer", "hp": 320, "speed": 40.0, "damage": 24,
		"attack": "melee", "range": 26.0, "hit_range": 34.0, "windup": 0.85, "recover": 0.9,
		"radius": 9.0, "faction": "n_corp", "defense": 0.2, "knock_resist": 0.7,
		"inflict": ["bleed", 3, 2],
	},
	# 사용자 지정: 공격 적중 시 못을 박음, 출혈 5 부여, 대상의 출혈이 10 이상이면 출혈×2 만큼 고정 피해.
	# 보스 취급·체력 등 수치, 출혈 횟수 3, "출혈 10 이상"을 이번 출혈을 더한 뒤에 확인하는 것은 게임 오리지널(해석).
	"guido": {
		"name": "N사 큰 망치 귀도", "art": "guido", "hp": 900, "speed": 44.0, "damage": 22,
		"attack": "melee", "range": 28.0, "hit_range": 38.0, "windup": 0.75, "recover": 0.8,
		"radius": 10.0, "faction": "n_corp", "defense": 0.3, "boss": true, "knock_resist": 0.9,
		"inflict": ["bleed", 5, 3], "bleed_execute": [10, 2.0],
	},
	# 사용자 지정: 적중 시 출혈 3, 대상의 출혈 9당 피해량 +10%,
	# 체력이 1 미만으로 내려가는 피해를 받으면 1에서 버티고 '온전한 인간을 꿈꾸는 크로머'가 된다.
	# bleed_scale: [출혈 몇 당, 피해량 증가]. 보스 취급·수치·출혈 횟수는 게임 오리지널.
	"kromer": {
		"name": "N사 쥐는 자 크로머", "art": "kromer", "hp": 700, "speed": 56.0, "damage": 18,
		"attack": "melee", "range": 22.0, "hit_range": 30.0, "windup": 0.55, "recover": 0.65,
		"radius": 8.0, "faction": "n_corp", "boss": true, "knock_resist": 0.7,
		"inflict": ["bleed", 3, 3], "bleed_scale": [9, 0.1], "transform_into": "kromer2",
		"pattern": [["nail", 22.0], ["nail_throw", 110.0]],  # 사용자 지정: 못을 박음 / 못 던지기 (번갈아)
	},
	# 사용자 지정: 적중 시 출혈 3, 피격 시 출혈 5 부여, 대상의 출혈 5당 피해량 +10%.
	# hurt_inflict: 맞을 때 때린 단테에게 부여 [상태, 위력, 횟수, 재발동 대기(초)] — 대상·대기 시간은 게임 오리지널(해석).
	"kromer2": {
		"name": "온전한 인간을 꿈꾸는 크로머", "art": "kromer2", "hp": 1100, "speed": 40.0, "damage": 24,
		"attack": "melee", "range": 34.0, "hit_range": 44.0, "windup": 0.7, "recover": 0.75,
		"radius": 14.0, "faction": "n_corp", "boss": true, "knock_resist": 1.0, "defense": 0.2,
		"inflict": ["bleed", 3, 3], "bleed_scale": [5, 0.1], "hurt_inflict": ["bleed", 5, 3, 0.5],
		"pattern": [["lunge", 70.0], ["devour", 80.0], ["strike", 34.0]],  # 사용자 지정: 돌진 / 배의 손으로 끌어당겨 섭취 / 타격
		"phase_music": "holy_corrupt",  # 사용자 요청: 페이즈 전환 시 약간 타락한 성스러운 노래로
	},
	# 사용자 지정: 적중 시 출혈을 부여하고 갈기갈기 찢음.
	# rend: 첫 적중 뒤 추가로 할퀴는 횟수·출혈 위력·횟수·간격 [n, 위력, 횟수, 초]. 피해는 한 번만 (단테 피격 무적 0.45초 때문).
	# 출혈 수치·추가 할퀴기 2회·체력 등은 게임 오리지널. 소속은 등의 봉인을 보고 N사로 해석.
	"four_beast": {
		"name": "네 발 짐승", "art": "four_beast", "hp": 360, "speed": 62.0, "damage": 18,
		"attack": "melee", "range": 26.0, "hit_range": 34.0, "windup": 0.5, "recover": 0.7,
		"radius": 12.0, "faction": "n_corp", "knock_resist": 0.6,
		"inflict": ["bleed", 2, 1], "rend": [2, 2, 1, 0.12],
	},
	# 사용자 지정: 피격 시 자신을 피격한 기술을 모방하여 반격함.
	# 반격 피해 = 자기 공격력 × 그 기술 배율(1~2.5배), 반격 지연 0.35초·재발동 대기 1.6초, 체력 등은 게임 오리지널.
	"heretic_inquisitor": {
		"name": "나아가려 하는 이단 심문관", "art": "heretic_inquisitor", "hp": 1000, "speed": 38.0, "damage": 20,
		"attack": "melee", "range": 32.0, "hit_range": 42.0, "windup": 0.8, "recover": 0.8,
		"radius": 13.0, "faction": "n_corp", "boss": true, "defense": 0.25, "knock_resist": 0.95,
		"mimic": true,
	},
	# 사용자 지정: 뱀의 이빨로 물어뜯으며 적중 시 출혈 부여. 출혈 수치·체력 등은 게임 오리지널.
	"writhing_beast": {
		"name": "꿈틀거리는 짐승", "art": "writhing_beast", "hp": 480, "speed": 34.0, "damage": 22,
		"attack": "melee", "range": 36.0, "hit_range": 46.0, "windup": 0.7, "recover": 0.85,
		"radius": 12.0, "faction": "n_corp", "defense": 0.3, "knock_resist": 0.85,
		"inflict": ["bleed", 3, 2],
	},
	# ── 도서관 스테이지 1 (기술과학의 층) ──
	# 사용자 지정: 셰프 나이프로 베며 적중 시 최대 체력 2% 회복 + 출혈, 대상 출혈 25당 피해량 +20%.
	# 출혈 수치·체력·피해 등은 게임 오리지널. 소속은 지정되지 않아 비워 둔다.
	"pierre": {
		"name": "피에르", "art": "pierre", "hp": 320, "speed": 50.0, "damage": 14,
		"attack": "melee", "range": 24.0, "hit_range": 32.0, "windup": 0.45, "recover": 0.55,
		"radius": 8.0, "knock_resist": 0.4,
		"inflict": ["bleed", 2, 2], "heal_max_pct": 0.02, "bleed_scale": [25, 0.2],
	},
	# 사용자 지정: 거대한 클리버로 공격, 적중 시 출혈, 피에르 사망 시 정신력 -10. 수치는 게임 오리지널.
	"jack": {
		"name": "잭", "art": "jack", "hp": 420, "speed": 40.0, "damage": 22,
		"attack": "melee", "range": 28.0, "hit_range": 38.0, "windup": 0.75, "recover": 0.85,
		"radius": 10.0, "knock_resist": 0.6,
		"inflict": ["bleed", 3, 2], "grieve": ["pierre", 10],
	},
	# K사 드론 (사용자 지정, 아직 어느 스테이지에도 넣지 않음): 렌즈로 스캔, 적중 시 대상 이동 속도 10% 감소 + 파열 3.
	# 체력·사거리·속도 감소 지속 시간(3초)·파열 횟수 등 수치는 게임 오리지널.
	"k_drone": {
		"name": "K사 드론", "art": "k_drone", "hp": 150, "speed": 62.0, "damage": 10,
		"attack": "scan", "range": 80.0, "hit_range": 104.0, "windup": 0.7, "recover": 0.9,
		"radius": 9.0, "faction": "k_corp", "knock_resist": 0.2,
		"inflict": ["rupture", 3, 2], "slow_on_hit": [0.1, 3.0],
	},
	# 해킹당한 K사 재생 드론 (사용자 지정, 아직 어느 스테이지에도 넣지 않음): 팔에서 초록 액체 주사를 던진다.
	# 적중 시 대상 피해량 -10%, 붕괴 앰플 2. 체력·사거리·투척 범위 등 수치는 게임 오리지널.
	"k_regen_drone": {
		"name": "해킹당한 K사 재생 드론", "art": "k_regen_drone", "hp": 200, "speed": 46.0, "damage": 12,
		"attack": "syringe", "range": 90.0, "hit_range": 110.0, "windup": 0.8, "recover": 1.0,
		"radius": 9.0, "faction": "k_corp", "knock_resist": 0.3,
		"target_dmg_down": 0.1, "ampoule_on_hit": 2,
	},
	# 완성된 철공 기계 로봇 (사용자 지정, 아직 어느 스테이지에도 넣지 않음): 머리로 내려찍고 진동 부여.
	# 진동 위력 4·횟수 2, 체력·범위 등 수치는 게임 오리지널. 소속(철공회 여부)은 자료에 없어 지정하지 않음.
	"iron_machine": {
		"name": "완성된 철공 기계 로봇", "art": "iron_machine", "hp": 380, "speed": 36.0, "damage": 24,
		"attack": "smash", "range": 30.0, "hit_range": 20.0, "windup": 0.95, "recover": 1.0,
		"radius": 11.0, "knock_resist": 0.7,
		"inflict": ["tremor", 4, 2],
	},
	# 완성된 톱니 기계 로봇 (사용자 지정, 아직 어느 스테이지에도 넣지 않음): 톱으로 갈아 공격, 파열 부여.
	# 파열 위력 3·횟수 2, 체력·사거리 등 수치는 게임 오리지널. 소속은 자료에 없어 지정하지 않음.
	"saw_machine": {
		"name": "완성된 톱니 기계 로봇", "art": "saw_machine", "hp": 340, "speed": 34.0, "damage": 20,
		"attack": "melee", "range": 32.0, "hit_range": 42.0, "windup": 0.7, "recover": 0.8,
		"radius": 12.0, "knock_resist": 0.7,
		"inflict": ["rupture", 3, 2],
	},
	# 베테랑 장미스패너 공방 해결사 (사용자 지정, 아직 어느 스테이지에도 넣지 않음): 망치를 내려쳐 진동 6,
	# 대상의 진동이 20 이상이면 진동 폭발. 진동 횟수 2, 체력·범위 등 수치는 게임 오리지널.
	"rose_spanner_vet": {
		"name": "베테랑 장미스패너 공방 해결사", "art": "rose_spanner_vet", "hp": 360, "speed": 44.0, "damage": 22,
		"attack": "smash", "range": 30.0, "hit_range": 20.0, "windup": 0.85, "recover": 0.9,
		"radius": 8.0, "knock_resist": 0.5,
		"inflict": ["tremor", 6, 2], "tremor_burst_at": 20,
	},
	# 떨고있는 장미스패너 공방 해결사 (사용자 지정, 배치 지시 없음 → 미배치): 톱으로 갈아내 파열 3·진동 3.
	# 횟수(각 2), 체력·사거리 등 수치는 게임 오리지널.
	"rose_spanner_shaky": {
		"name": "떨고있는 장미스패너 공방 해결사", "art": "rose_spanner_shaky", "hp": 240, "speed": 52.0, "damage": 16,
		"attack": "melee", "range": 28.0, "hit_range": 38.0, "windup": 0.6, "recover": 0.7,
		"radius": 7.0, "knock_resist": 0.3,
		"inflict": ["rupture", 3, 2], "inflict_extra": [["tremor", 3, 2]],
	},
	# 장미스패너 공방 대표 니코 (사용자 지정, 배치 지시 없음 → 미배치): 스패너로 공격, 적중 시 자신과 대상에게 진동.
	# 자신의 진동이 5 이상이면 자신의 진동을 모두 충전으로 바꾸고, 충전 1당 피해량 +1%.
	# 진동 양(위력 3·횟수 2), 충전 상한 20, 체력 등 수치는 게임 오리지널. 보스 여부는 지정되지 않아 일반 적.
	"nikolai": {
		"name": "장미스패너 공방 대표 니코", "art": "nikolai", "hp": 520, "speed": 48.0, "damage": 20,
		"attack": "melee", "range": 30.0, "hit_range": 40.0, "windup": 0.65, "recover": 0.75,
		"radius": 8.0, "knock_resist": 0.5,
		"inflict": ["tremor", 3, 2], "self_tremor": [3, 2], "tremor_to_charge": 5, "charge_dmg": 0.01,
	},
	# 로보토미 E.G.O::출렁임 (사용자 지정, 배치 지시 없음 → 미배치): 무기를 내려쳐 진동 폭발.
	# 진동을 새로 걸지는 않고 걸려 있는 진동만 터뜨린다(해석). 체력·범위 등 수치는 게임 오리지널.
	"ego_slosh": {
		"name": "로보토미 E.G.O::출렁임", "art": "ego_slosh", "hp": 300, "speed": 42.0, "damage": 21,
		"attack": "smash", "range": 32.0, "hit_range": 20.0, "windup": 0.8, "recover": 0.9,
		"radius": 8.0, "knock_resist": 0.5,
		"tremor_burst_on_hit": true,
	},
	# 로보토미 E.G.O::홍적 (사용자 지정, 배치 지시 없음 → 미배치): 부적이 붙은 몽둥이를 휘둘러 공격, 적중 시 파열 5.
	# 파열 횟수 2, 체력·사거리 등 수치는 게임 오리지널.
	"ego_hongjeok": {
		"name": "로보토미 E.G.O::홍적", "art": "ego_hongjeok", "hp": 300, "speed": 46.0, "damage": 19,
		"attack": "melee", "range": 30.0, "hit_range": 42.0, "windup": 0.65, "recover": 0.75,
		"radius": 8.0, "knock_resist": 0.4,
		"inflict": ["rupture", 5, 2],
	},
	# 로보토미 E.G.O::홍적 - 마리르 (사용자 지정, 배치 지시 없음 → 미배치): 부적 몽둥이로 공격,
	# 적중 시 붙여진 저주 부적 1, 대상의 저주 부적 1당 피해량 +10%. (저주 부적: 1당 받는 피해량 +10%)
	# 저주 부적 상한 10·쓰러지거나 정화될 때까지 유지, 체력 등 수치는 게임 오리지널.
	"ego_hongjeok_marir": {
		"name": "로보토미 E.G.O::홍적 - 마리르", "art": "ego_hongjeok_marir", "hp": 340, "speed": 48.0, "damage": 17,
		"attack": "melee", "range": 32.0, "hit_range": 46.0, "windup": 0.6, "recover": 0.7,
		"radius": 8.0, "knock_resist": 0.4,
		"curse_tag_on_hit": 1, "curse_tag_dmg": 0.1,
	},
	# T사 징수직 3등급 직원 (사용자 지정, 배치 지시 없음 → 미배치): 무기를 내려쳐 맞물리는 피해 1,
	# 대상 진동이 10 이상이면 진동 -10 하고 맞물리는 피해 1 더, 진동 3 부여, 충전을 얻음.
	# 진동 검사를 진동 3 부여보다 먼저 하는 순서·충전 1(효과는 지정 없음)·진동 횟수 2, 체력 등 수치는 게임 오리지널.
	"t_collector3": {
		"name": "T사 징수직 3등급 직원", "art": "t_collector3", "hp": 380, "speed": 40.0, "damage": 20,
		"attack": "smash", "range": 34.0, "hit_range": 22.0, "windup": 0.85, "recover": 0.9,
		"radius": 9.0, "faction": "t_corp", "knock_resist": 0.6,
		"interlock_on_hit": 1, "interlock_tremor": [10, 10, 1], "inflict": ["tremor", 3, 2], "charge_on_hit": 1,
	},
	# 놋쇠 황소 (사용자 지정, 배치 지시 없음 → 미배치): 몸통 박치기, 화상·침잠 부여, 정체 불명의 파란 액체를 흘리는 연출.
	# 화상·침잠 위력 3·횟수 2, 체력·돌진 거리 등 수치는 게임 오리지널. 보스·소속은 지정되지 않음.
	"brazen_bull": {
		"name": "놋쇠 황소", "art": "brazen_bull", "hp": 520, "speed": 46.0, "damage": 24,
		"attack": "lunge", "range": 80.0, "hit_range": 24.0, "windup": 0.75, "recover": 1.0,
		"radius": 12.0, "faction": "abnormality", "knock_resist": 0.8,
		"inflict": ["burn", 3, 2], "inflict_extra": [["sinking", 3, 2]], "blue_drip": true,
	},
	# 경멸의 나선 (사용자 지정: 체력 2570, 거울 던전 정예 방, 처치 보상 경외심).
	# 패시브 '경멸과 시선': 피격 시 때린 적에게 시선 1. '전부를 보는 시선': 체력 30% 이하가 되면 적의 시선을 없애고 전부를 보는 시선 부여.
	# 공격: 대상에게 전부를 보는 시선이면 피해 +100%, 시선이면 +50%, 적중 시 출혈 위력 8·횟수 10.
	# 공격 피해·속도·사거리(금빛 광선이라 길게)·예고 시간·반경은 게임 오리지널.
	"contempt_spiral": {
		"name": "경멸의 나선", "art": "contempt_spiral", "hp": 2570, "speed": 22.0, "damage": 18,
		"attack": "melee", "range": 110.0, "hit_range": 120.0, "windup": 1.0, "recover": 1.2,
		"radius": 12.0, "faction": "abnormality", "boss": true, "knock_resist": 1.0, "no_drop": true,
		"gaze_on_hit": 1, "all_seeing_at": 0.3, "gaze_dmg": [1.0, 0.5], "inflict": ["bleed", 8, 10],
	},
	# 나는 비워내느니 (사용자 지정: 체력 1864, 거울 던전 층 보스 방에서만 등장).
	# 순환하는 업보·이끌려라(아이드·귀도·노쇠한 G사 부장 아군)·첫번째 업보·피아식별불가 공격(업보가 가장 높은 대상, 적중 시 업보 10)은 사용자 지정.
	# 움직이지 않는 석상, 공격 피해·예비 동작·회복 시간 등 나머지 수치는 게임 오리지널.
	"red_buddha": {
		"name": "나는 비워내느니", "art": "red_buddha", "hp": 1864, "speed": 0.0, "damage": 22,
		"attack": "karma", "range": 9999.0, "hit_range": 9999.0, "windup": 1.4, "recover": 2.2,
		"radius": 14.0, "faction": "abnormality", "boss": true, "knock_resist": 1.0, "no_drop": true,
		"karma_hit": 10, "allies": [["mariachi_aid", 1], ["guido", 1], ["g_manager_old", 1]], "first_karma": 1,
	},
	# 걷는 진주 (사용자 지정: 체력 1229, 거울 던전 '이상한 기척' 방에서만 등장, 처치 보상 생체 맹독 바이알).
	# 공격: 사용할 때 자신에게 호흡 위력 +3·횟수 +3 (사용자 확인: 공격마다 쌓임), 적중 시 녹색 유충 3·마비 3 (사용자 확인).
	# 속도·피해·사거리·반경 등 나머지 수치는 게임 오리지널.
	"walking_pearl": {
		"name": "걷는 진주", "art": "walking_pearl", "hp": 1229, "speed": 30.0, "damage": 20,
		"attack": "melee", "range": 40.0, "hit_range": 46.0, "windup": 0.8, "recover": 1.0,
		"radius": 13.0, "faction": "abnormality", "knock_resist": 0.9, "no_drop": true,
		"self_poise": [3, 3], "inflict": ["larva", 3, 1], "inflict_extra": [["paralysis", 3, 1]],
	},
	# 단수어 (사용자 지정: 체력 1376, 거울 던전 '이상한 기척' 방에서만 등장).
	# 패시브 '혈사포 준비': 대상(단테)의 출혈이 40 이상이면 강력한 공격을 쓴다.
	# 공격: 적중 시 대상의 피해량 4초 동안 -60%, 50% 확률로 출혈 25.
	# 강력한 공격: 대상의 출혈 1당 피해량 +10%, 50% 확률로 출혈 50.
	# (출혈 횟수 1, 속도·피해·사거리·반경·예고 시간, 광선·혈사포 연출은 게임 오리지널)
	"dansu_fish": {
		"name": "단수어", "art": "dansu_fish", "hp": 1376, "speed": 28.0, "damage": 14,
		"attack": "melee", "range": 64.0, "hit_range": 74.0, "windup": 0.9, "recover": 1.1,
		"radius": 13.0, "faction": "abnormality", "knock_resist": 0.9, "no_drop": true,
		"fish": {"down": 0.6, "down_t": 4.0, "chance": 0.5, "bleed": 25, "cannon_at": 40, "cannon_per": 0.1, "cannon_bleed": 50, "cannon_range": 120.0, "cannon_windup": 0.5},
	},
	# 떠돌이 여우 (사용자 지정: 체력 889, 거울 던전 '이상한 기척' 방에서만 등장).
	# 패시브 '가시': 피격 시 받은 피해량의 60% 를 공격자에게 돌려줌. 공격: 적중 시 파열 3·침잠 3 (사용자 확인: 횟수 2).
	# (돌진 공격 방식, 속도·피해·사거리·반경·예고 시간, 돌진·회전 연출은 게임 오리지널)
	"stray_fox": {
		"name": "떠돌이 여우", "art": "stray_fox", "hp": 889, "speed": 46.0, "damage": 16,
		"attack": "lunge", "range": 90.0, "hit_range": 26.0, "windup": 0.75, "recover": 0.9,
		"radius": 11.0, "faction": "abnormality", "knock_resist": 0.8, "no_drop": true,
		"thorns": 0.6, "inflict": ["rupture", 3, 2], "inflict_extra": [["sinking", 3, 2]],
	},
	# 키다리 요정 (사용자 지정: 체력 1421, 거울 던전 '이상한 기척' 방에서만 등장).
	# 공격: 적중 시 출혈 부여 (사용자 확인: 출혈 3·횟수 2), 대상에게 출혈이 있으면 피해량의 40% 만큼 체력 회복,
	# 대상의 출혈 5당 피해량 +40% (사용자 확인: 둘 다 이번 공격의 출혈을 걸기 전 수치로 판정).
	# (긴 다리 찌르기 방식, 속도·피해·사거리·반경·예고 시간, 그림·연출은 게임 오리지널)
	"long_legs_fairy": {
		"name": "키다리 요정", "art": "long_legs_fairy", "hp": 1421, "speed": 34.0, "damage": 15,
		"attack": "melee", "range": 58.0, "hit_range": 66.0, "windup": 0.8, "recover": 1.0,
		"radius": 11.0, "faction": "abnormality", "knock_resist": 0.85, "no_drop": true,
		"inflict": ["bleed", 3, 2], "bleed_scale": [5, 0.4], "bleed_drain": 0.4,
	},
	# 사용자 지정 (아직 넣지 마): 동백 — 2페이즈.
	# 1페이즈 로보토미 E.G.O::여우비: 보호막 1600 으로 시작, 적중 시 침잠. 체력이 1 미만으로 내려갈 피해를 받으면 1 에서 멈추고 페이즈 변경.
	# 2페이즈 개화 E.G.O::동백: 적중 시 개화 1 + 침잠. (피해·침잠 수치 3/2·보스 처리는 게임 오리지널)
	# 체력 1페이즈 500·2페이즈 1465 (사용자 지정).
	# 1페이즈 패시브 '가시' (사용자 지정): 피격 시 받은 피해량의 50% 를 공격자에게 돌려줌 (직접 공격만, 보호막에 막힌 피해 포함 — 사용자 확인).
	# 2페이즈 패시브 '꽃잎' (사용자 지정): 적(단테)이 침잠으로 받는 정신력 피해 ×2, 동백 자신은 침잠으로 정신력 대신 체력 피해.
	"ego_fox_rain": {
		"name": "로보토미 E.G.O::여우비", "art": "ego_fox_rain", "hp": 500, "speed": 50.0, "damage": 15,
		"attack": "melee", "range": 26.0, "hit_range": 32.0, "windup": 0.55, "recover": 0.7,
		"radius": 8.0, "boss": true, "knock_resist": 0.7, "shield": 1600,
		"inflict": ["sinking", 3, 2], "transform_into": "bloom_camellia", "thorns": 0.5,
	},
	"bloom_camellia": {
		"name": "개화 E.G.O::동백", "art": "bloom_camellia", "hp": 1465, "speed": 52.0, "damage": 18,
		"attack": "melee", "range": 28.0, "hit_range": 34.0, "windup": 0.6, "recover": 0.7,
		"radius": 9.0, "boss": true, "knock_resist": 0.75,
		"inflict": ["sinking", 3, 2], "bloom_on_hit": 1, "petal": 2,
	},
	# 사용자 지정 (아직 넣지 마): 신사 요정 — 타격하듯 치며 진동 부여 / 깔아뭉개듯 내려눌러 적중 시 진동 폭발 (번갈아 사용).
	# 진동 수치 4·2, 체력·피해 등은 게임 오리지널
	"gentleman_fairy": {
		"name": "신사 요정", "art": "gentleman_fairy", "hp": 620, "speed": 38.0, "damage": 17,
		"attack": "strike", "range": 26.0, "hit_range": 32.0, "windup": 0.6, "recover": 0.8,
		"radius": 13.0, "faction": "abnormality", "knock_resist": 0.85,
		"pattern": [["strike", 26.0], ["smash", 34.0]], "move_inflict": {"strike": ["tremor", 4, 2]}, "move_burst": ["smash"],
	},
	# 사용자 지정 (아직 넣지 마): 누구도 울지 않도록 — 팔을 내리쳐 적중 시 붙여진 저주 부적 + 파열.
	# 저주 부적 1, 파열 3·2, 체력·피해 등은 게임 오리지널
	"no_one_cries": {
		"name": "누구도 울지 않도록", "art": "no_one_cries", "hp": 560, "speed": 40.0, "damage": 18,
		"attack": "smash", "range": 30.0, "hit_range": 24.0, "windup": 0.7, "recover": 0.85,
		"radius": 10.0, "faction": "abnormality", "knock_resist": 0.8,
		"inflict": ["rupture", 3, 2], "curse_tag_on_hit": 1,
	},
	# 사용자 지정 (아직 넣지 마): 동랑 — 2페이즈.
	# 뒤틀림 페이즈: 돌진, 적중 시 텅 빈 징표 + 출혈. 체력이 100 이하라면 100 미만으로 내려가지 않고 페이즈 변경.
	# 개화 E.G.O::마름 페이즈: 무기를 내려침, 적중 시 씨앗 + 출혈.
	# 텅 빈 징표: 수치당 받는 피해량 +1% / 씨앗: 수치가 5 이상이면 사망 (나무들이 몸에 자라남). 출혈 3·2, 징표·씨앗 1, 피해·마름 체력은 게임 오리지널
	# 뒤틀림 체력 3105 (사용자 지정). 패시브 '자기 파괴' (사용자 지정): 공격마다 최대 체력의 2% 를 잃음.
	# 패시브 '자기 구제' (사용자 지정): 체력이 50% 미만이면 자기 파괴가 발동하지 않고, 공격 적중 시 최대 체력의 10% 회복.
	"dongrang_twist": {
		"name": "동랑 (뒤틀림)", "art": "dongrang_twist", "hp": 3105, "speed": 52.0, "damage": 19,
		"attack": "lunge", "range": 80.0, "hit_range": 24.0, "windup": 0.7, "recover": 0.9,
		"radius": 12.0, "boss": true, "knock_resist": 0.8, "phase_at": 100,
		"inflict": ["bleed", 3, 2], "mark_on_hit": ["empty_mark", 1], "transform_into": "withering_dongrang",
		"self_destruct": 0.02, "self_salvation": [0.5, 0.1],
	},
	"withering_dongrang": {
		# 체력·구인회·비릿한 웃음은 사용자 제공 (구인회: 이상의 E.G.O·카드에 맞으면 정신력 -2 대신 -5, 비릿한 웃음: 정신력이 최솟값이 되면 0으로, 3초간 받는 피해 -20%)
		"name": "개화 E.G.O::마름", "art": "withering_dongrang", "hp": 2094, "guinhoe": ["yi_sang", 5], "smirk": [3.0, 0.2], "speed": 46.0, "damage": 20,
		"attack": "smash", "range": 32.0, "hit_range": 26.0, "windup": 0.7, "recover": 0.8,
		"radius": 9.0, "boss": true, "knock_resist": 0.75,
		"inflict": ["bleed", 3, 2], "mark_on_hit": ["seed", 1],
	},
	# 사용자 지정 (아직 넣지 마): 리카르도 (보스).
	# 공격: 적중 시 출혈·화상 부여, 피해량의 30%만큼 추가 피해. 체력이 50% 미만이면 강력한 공격과 함께 사용.
	# 강력한 공격: 광역, 피해량의 100%만큼 추가 피해, 화상·출혈 부여.
	# (체력·속도·피해·사거리·상태 수치·강력한 공격 반경과 0.45초 뒤 발동은 게임 오리지널)
	"ricardo": {
		"name": "리카르도", "art": "ricardo", "hp": 1100, "speed": 50.0, "damage": 20,
		"attack": "melee", "range": 26.0, "hit_range": 34.0, "windup": 0.6, "recover": 0.75,
		"radius": 10.0, "boss": true, "knock_resist": 0.85,
		"inflict": ["bleed", 3, 2], "inflict_extra": [["burn", 3, 2]], "extra_ratio": 0.3,
		"strong_below": 0.5, "strong": {"radius": 70.0, "delay": 0.45, "extra_ratio": 1.0, "inflict": [["burn", 5, 3], ["bleed", 5, 3]]},
	},
}


static func get_def(key: String) -> Dictionary:
	return DEFS.get(key, DEFS["backstreet_rat"])


static func display_name(key: String) -> String:
	return get_def(key)["name"]
