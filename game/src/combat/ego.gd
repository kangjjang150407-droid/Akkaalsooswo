class_name Ego
extends RefCounted
## E.G.O 스킬 정의. 이름·소유 수감자는 원작, 효과·수치는 게임 오리지널.
## 오감도: 이상의 E.G.O (원작 이름). "광역 디버프" 는 사용자 지정, 세부 수치는 게임 오리지널.
##   강화 (사용자 지정: 스테이지 4 클리어 시, 오감도가 피해를 입힘): 디버프를 건 뒤 같은 적들에게 피해.
##   피해 배율(기본 공격의 200%, 받는 피해 +20% 디버프가 먼저 걸린 상태로 계산)은 게임 오리지널.
## 라 샹그레 데 산초: 돈키호테의 E.G.O (사용자 제공 이름). "단일 딜링, 적중 시 피해의 50% 회복" 은 사용자 지정,
##   사거리·피해 배율·대기 시간은 게임 오리지널.
## 삼라염상: 료슈의 E.G.O (사용자 제공 이름·일러스트). "단일 대상, 적중 시 화상 부여" 는 사용자 지정,
##   사거리·피해 배율·화상 위력/횟수·대기 시간은 게임 오리지널.
## 허환경: 홍루의 E.G.O (사용자 제공 이름·일러스트). "광역 공격, 적중 시 침잠 5 부여" 는 사용자 지정,
##   반경·피해 배율·침잠 횟수 3·대기 시간은 게임 오리지널.
## 타인의 사슬: 뫼르소의 E.G.O (사용자 제공 이름·일러스트). "적중 시 대상의 피해량 -20%, 자신의 피해량 -20%" 는 사용자 지정,
##   사슬 4갈래(가까운 적 4명까지)·사거리·피해 배율·지속 8초·대기 시간은 게임 오리지널.
## 시체자루: 히스클리프의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 대상의 이동 속도·공격 속도 -20%, 자신의 피해량 +20%" 는 사용자 지정,
##   사거리·피해 배율·지속 8초·대기 시간은 게임 오리지널.
## 작살박이: 이스마엘의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 대상의 이동 속도 -60%, 공격 속도 -60%" 는 사용자 지정,
##   사거리·피해 배율·지속 5초·대기 시간은 게임 오리지널.
## 던져지는 것: 로쟈의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 대상의 출혈 +4" 는 사용자 지정,
##   던진 도끼가 지나는 길의 적 전부 적중·사거리·피해 배율·출혈 횟수 3·대기 시간은 게임 오리지널.
## 지식나무의 가지: 싱클레어의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 대상의 정신력이 0 미만이라면 피해량 +100%" 는 사용자 지정,
##   사거리·피해 배율·대기 시간은 게임 오리지널. 정신력은 맞기 전 값으로 판정.
## 토 파토스 마토스: 오티스의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 파열 4 부여" 는 사용자 지정,
##   일직선 관통(사거리 안 직선 위 적 전부)·사거리·피해 배율·파열 횟수 3·대기 시간은 게임 오리지널.
## 어느날 갑자기: 그레고르의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 화상·출혈·진동·파열·침잠 중 무작위 디버프 하나 부여" 는 사용자 지정,
##   사거리·피해 배율·디버프 위력 4·횟수 3·대기 시간은 게임 오리지널.
## 표상 방출기: 파우스트의 E.G.O (사용자 제공 이름). "광역 딜링기" 는 사용자 지정, 세부 수치는 게임 오리지널.
## 4번째 성냥불: 이상의 E.G.O (사용자 제공 이름·일러스트·영상). "광역기, 적중 시 화상 3 부여, 스테이지 1 클리어 보상" 은 사용자 지정,
##   반경·피해 배율·화상 횟수 3·대기 시간은 게임 오리지널.
## 4번째 성냥불 (료슈): 료슈의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 화상 7 부여, 대상의 화상 수치×2/1.5 만큼 고정 피해,
##   피해량 +20%, 1-5 를 출혈 피해를 받지 않고 클리어하면 얻음" 은 사용자 지정. 대상 1명·사거리·피해 배율·화상 횟수 3·대기 시간은 게임 오리지널.
##   "피해량 +20%" 는 이 E.G.O 일격의 피해 배율에 곱하는 것으로 해석했다.
## 나사빠진 일격: 뫼르소의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 자신의 피해량 +30%, 이동·공격 속도 +30%, 받는 피해량 +300%,
##   스테이지 2 클리어 보상" 은 사용자 지정. 대상 1명·사거리·피해 배율·지속 8초·대기 시간은 게임 오리지널.
## 얼음다리: 로쟈의 E.G.O (사용자 제공 이름·일러스트·영상). "침잠 5 부여, 진동 폭발 1회, 2-12 를 빙결되지 않고 클리어하면 얻음" 은 사용자 지정.
##   진동 폭발 = 대상에게 걸린 진동을 그 자리에서 한 번 터뜨림(진동이 없으면 일어나지 않음, 게임 오리지널 해석).
##   대상 1명·사거리·피해 배율·침잠 횟수 3·대기 시간은 게임 오리지널.
## 검은줄기: 오티스의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 파열·출혈 부여, 1-4 를 흑단여왕의 사과에게 피해를 받지 않고
##   클리어하면 얻음" 은 사용자 지정. 가장 가까운 적 둘레 범위·피해 배율·파열·출혈 위력 3·횟수 3·대기 시간은 게임 오리지널.
## 눈속임: 그레고르의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 진동 6 부여, 진동 폭발 1회, 스테이지 1 클리어 보상" 은 사용자 지정.
##   대상 1명·사거리·피해 배율·진동 횟수 3·대기 시간은 게임 오리지널. 진동을 건 뒤에 터뜨린다.
## 경멸, 경외: 료슈의 E.G.O (사용자 제공 이름·일러스트·영상). "광역 딜링기, 적중한 적에게 출혈 15를 균등하게 나눠서 부여,
##   도서관 스테이지 1 보상" 은 사용자 지정 (도서관 창에서 기술과학의 층 클리어 시 획득). 반경·피해 배율·출혈 횟수 3·대기 시간,
##   나누고 남는 출혈을 가까운 적부터 1씩 더 주는 것은 게임 오리지널.
## 여우비: 이상의 E.G.O (사용자 제공 이름·일러스트·영상). "사용 시 진동을 부여하는 스킬(=카드)의 피해량 +60%, 3초 동안 받는 피해량 -30%,
##   공격 적중 시 정신력 15 회복, 스테이지 4 클리어 보상" 은 사용자 지정. 피해량 +60% 지속 10초·정신력은 E.G.O 자체 공격이
##   한 명이라도 맞으면 한 번 회복 (사용자 확인). 둘레에 비를 내리는 광역 공격·반경·피해 배율·대기 시간은 게임 오리지널.
## 4번째 성냥불 (로쟈): 로쟈의 E.G.O (사용자 제공 이름·일러스트·영상). "대상의 부정적인 효과 1당 피해량 +5%, 사용 시 화상을 부여하는 카드의
##   피해량 +20%, 적중 시 화상 6, 화상을 부여하는 스킬(=카드)로 받는 피해량 +30%, 스테이지 2 클리어 보상" 은 사용자 지정.
##   두 증가 효과의 지속 10초·대상 1명·사거리·피해 배율·화상 횟수 3·대기 시간, 부정적인 효과를 '걸린 종류 수'로 센 것은 게임 오리지널.
## 4번째 성냥불 시너지 (사용자 지정): 4번째 성냥불 이상·료슈·로쟈를 모두 장착하면, 덱의 화상 카드가 3/5/7/10장 이상일 때
##   4번째 성냥불 E.G.O 피해 +20/40/60/80%, 4번째 성냥불 E.G.O 공격이 끝나면 맞은 대상 모두 4번째 성냥불 횟수 +1,
##   위력 25를 맞은 대상에게 무작위로 나눠 부여. 4번째 성냥불 상태 규칙은 enemy.gd (사용자 지정).
## 여우비 (오티스): 오티스의 E.G.O (사용자 제공 이름·일러스트·영상). "사용 시 호흡 7 얻음, 공격 적중 시 침잠 7 부여 및 진동 폭발 1회,
##   스테이지 4 클리어 보상" 은 사용자 지정. 호흡 횟수 3·침잠 횟수 3·뛰어올라 내리꽂는 대상 1명·사거리·피해 배율·대기 시간은 게임 오리지널.
## 물주머니: 파우스트의 E.G.O (사용자 제공 이름·일러스트·영상). "최대 체력의 10%만큼 체력 회복, 정신력 15 회복" 은 사용자 지정.
##   얻는 조건이 없어 처음부터 가진다 (사용자 규칙: 지정 안 한 조건은 없음). 대기 시간 25초·적이 없어도 쓸 수 있음은 게임 오리지널.
## 분홍욕망: 홍루의 E.G.O (사용자 제공 이름·일러스트·영상). "적중 시 대상이 받는 피해량 +50%, 침잠 2 부여, 2-11 클리어 보상" 과
##   지속 10초(사용자 확인)는 사용자 지정. 대상 1명·사거리·피해 배율·침잠 횟수 3·대기 시간은 게임 오리지널.
## 차원찢개: 홍루의 E.G.O (사용자 제공 이름·일러스트·영상). "사용 시 충전 5 얻음, 적중 시 차원 균열 4 부여" 는 사용자 지정.
##   얻는 조건이 없어 처음부터 가진다. '충전 5'는 충전 위력 (사용자 규칙: '횟수'가 붙어야 충전 횟수). 대상 1명·사거리·피해 배율·대기 시간은 게임 오리지널.
## 소다: 홍루의 E.G.O (사용자 제공 이름·일러스트·영상). "정신력이 0 미만이면 정신력 15, 0 이상이면 체력 15 회복 (사용자 정정),
##   크리티컬 적중 시 피해량 +500%" 는 사용자 지정. 얻는 조건이 없어 처음부터 가진다. 크리티컬은 게임의 호흡 치명타 규칙
##   (위력×5% 확률, 횟수 -1)으로 판정하고 치명타 배율에 +500%를 더 곱함, 회복은 적이 없어도 됨, 대상 1명·사거리·피해 배율·대기 시간은 게임 오리지널.
##   호흡 규칙(위력×5% 확률로 치명타, 치명타 피해 120%, 치명타마다 횟수 -1)은 원작 규칙을 따르고, 단테의 기본 공격·카드에 적용 (게임 오리지널 적용 범위).

const DEFS := {
	"crow_eye_view": {
		"name": "오감도", "sinner": "yi_sang",
		"desc": "주변 적 전체에 오감도: 이동 속도 -35%, 주는 피해 -25%, 받는 피해 +20% (6초)",
		"cooldown": 18.0, "radius": 120.0, "duration": 6.0,
		"slow": 0.35, "weaken": 0.25, "expose": 0.20,
		"upgrade_chapter": "4", "upgrade_mult": 2.0,
		"upgrade_desc": "[강화] 주변 적 전체에 오감도: 이동 속도 -35%, 주는 피해 -25%, 받는 피해 +20% (6초), 그리고 피해 (기본 공격의 200%)",
	},
	"representation_emitter": {
		"name": "표상 방출기", "sinner": "faust",
		"desc": "주변 적 전체에 큰 피해 (기본 공격의 250%), 가까울수록 더 크게 (최대 +50%)",
		"cooldown": 22.0, "radius": 115.0, "mult": 2.5, "close_bonus": 0.5,
	},
	"la_sangre_de_sancho": {
		"name": "라 샹그레 데 산초", "sinner": "don_quixote",
		"desc": "가장 가까운 적 하나를 꿰뚫어 큰 피해 (기본 공격의 450%), 준 피해의 50%만큼 체력 회복",
		"cooldown": 20.0, "range": 110.0, "mult": 4.5, "lifesteal": 0.5,
	},
	"samra_yeomsang": {
		"name": "삼라염상", "sinner": "ryoshu",
		"desc": "가장 가까운 적 하나를 불꽃으로 베어 큰 피해 (기본 공격의 400%), 화상 5 (3회)",
		"cooldown": 20.0, "range": 100.0, "mult": 4.0, "burn": [5, 3],
	},
	"chains_of_others": {
		"name": "타인의 사슬", "sinner": "meursault",
		"desc": "가까운 적 4명까지 사슬로 묶어 피해 (기본 공격의 200%), 맞은 적이 주는 피해 -20%, 단테가 주는 피해 -20% (8초)",
		"cooldown": 18.0, "range": 110.0, "mult": 2.0, "targets": 4, "duration": 8.0,
		"target_down": 0.2, "self_down": 0.2,
	},
	"heohwangyeong": {
		"name": "허환경", "sinner": "hong_lu",
		"desc": "둘레의 적 전체를 크게 베어 피해 (기본 공격의 250%), 맞은 적에게 침잠 5 (맞을 때마다 정신력 -5, 정신력이 바닥이면 피해 5, 3회)",
		"cooldown": 22.0, "radius": 95.0, "mult": 2.5, "sinking": [5, 3],
	},
	"bodysack": {
		"name": "시체자루", "sinner": "heathcliff",
		"desc": "가장 가까운 적 하나를 자루로 크게 내리쳐 피해 (기본 공격의 350%), 맞은 적의 이동 속도·공격 속도 -20%, 단테가 주는 피해 +20% (8초)",
		"cooldown": 20.0, "range": 90.0, "mult": 3.5, "duration": 8.0,
		"target_slow": 0.2, "self_up": 0.2,
	},
	"snagharpoon": {
		"name": "작살박이", "sinner": "ishmael",
		"desc": "가장 가까운 적 하나에게 작살을 던져 꿰뚫어 피해 (기본 공격의 300%), 맞은 적의 이동 속도·공격 속도 -60% (5초)",
		"cooldown": 22.0, "range": 140.0, "mult": 3.0, "duration": 5.0, "target_slow": 0.6,
	},
	"what_is_cast": {
		"name": "던져지는 것", "sinner": "rodya",
		"desc": "가장 가까운 적 쪽으로 얼음빛 도끼를 던져 지나는 길의 적 전부에 피해 (기본 공격의 300%), 맞은 적에게 출혈 +4 (3회)",
		"cooldown": 18.0, "range": 150.0, "width": 18.0, "mult": 3.0, "bleed": [4, 3],
	},
	"branch_of_knowledge": {
		"name": "지식나무의 가지", "sinner": "sinclair",
		"desc": "가장 가까운 적 하나를 가지 도끼로 크게 베어 피해 (기본 공격의 350%), 대상의 정신력이 0 미만이면 피해량 +100%",
		"cooldown": 18.0, "range": 80.0, "mult": 3.5, "low_sp_bonus": 1.0,
	},
	"to_pathos_mathos": {
		"name": "토 파토스 마토스", "sinner": "outis",
		"desc": "가장 가까운 적 쪽으로 칼끝에서 불꽃 일격을 쏘아 직선 위 적 전부에 피해 (기본 공격의 300%), 맞은 적에게 파열 4 (3회)",
		"cooldown": 20.0, "range": 170.0, "width": 14.0, "mult": 3.0, "rupture": [4, 3],
	},
	"suddenly_one_day": {
		"name": "어느날 갑자기", "sinner": "gregor",
		"desc": "변해 버린 팔을 길게 뻗어 가장 가까운 적 하나를 후려쳐 피해 (기본 공격의 300%), 화상·출혈·진동·파열·침잠 중 무작위 하나 4 (3회)",
		"cooldown": 18.0, "range": 120.0, "mult": 3.0, "debuffs": ["burn", "bleed", "tremor", "rupture", "sinking"], "potency": 4, "count": 3,
	},
	"fourth_match_flame": {
		"name": "4번째 성냥불", "sinner": "yi_sang",
		"desc": "둘레를 불길로 크게 휩쓸어 반경 안의 적 전체에 피해 (기본 공격의 300%), 맞은 적에게 화상 3 (3회)",
		"cooldown": 24.0, "radius": 130.0, "mult": 3.0, "burn": [3, 3],
	},
	"fourth_match_flame_ryoshu": {
		"name": "4번째 성냥불", "sinner": "ryoshu",
		"desc": "가장 가까운 적에게 불꽃을 두르고 달려들어 베어 큰 피해 (기본 공격의 400% ×1.2), 화상 7 (3회) 뒤 대상의 화상 수치×2/1.5 만큼 고정 피해",
		"cooldown": 24.0, "range": 120.0, "mult": 4.0, "dmg_up": 0.2, "burn": [7, 3], "burn_fixed": 2.0 / 1.5,
	},
	"screwloose_wallop": {
		"name": "나사빠진 일격", "sinner": "meursault",
		"desc": "가장 가까운 적 하나를 크게 후려쳐 피해 (기본 공격의 450%), 맞히면 8초 동안 단테가 주는 피해 +30%·이동 속도 +30%·공격 속도 +30%, 대신 받는 피해 +300%",
		"cooldown": 22.0, "range": 80.0, "mult": 4.5, "duration": 8.0,
		"self_up": 0.3, "speed_up": 0.3, "attack_speed_up": 0.3, "taken_up": 3.0,
	},
	"rime_shank": {
		"name": "얼음다리", "sinner": "rodya",
		"desc": "뛰어올라 가장 가까운 적 하나를 얼음 도끼로 내리찍어 피해 (기본 공격의 350%), 침잠 5 (3회), 대상의 진동을 한 번 터뜨림",
		"cooldown": 20.0, "range": 100.0, "mult": 3.5, "sinking": [5, 3], "tremor_burst": 1,
	},
	"ebony_stem": {
		"name": "검은줄기", "sinner": "outis",
		"desc": "가장 가까운 적 둘레 바닥에서 날카로운 검은 줄기가 솟아 범위 안의 적 전부에 피해 (기본 공격의 250%), 파열 3·출혈 3 (각 3회)",
		"cooldown": 20.0, "range": 130.0, "area": 55.0, "mult": 2.5, "rupture": [3, 3], "bleed": [3, 3],
	},
	# 도서관 스테이지 1 (기술과학의 층) 클리어 보상 (사용자 지정)
	"contempt_awe": {
		"name": "경멸, 경외", "sinner": "ryoshu",
		"desc": "둘레를 금빛·핏빛 칼날로 크게 휩쓸어 반경 안의 적 전체에 피해 (기본 공격의 300%), 맞은 적들에게 출혈 15를 고르게 나눠 부여 (3회)",
		"cooldown": 24.0, "radius": 120.0, "mult": 3.0, "bleed_total": 15, "bleed_count": 3,
	},
	"legerdemain": {
		"name": "눈속임", "sinner": "gregor",
		"desc": "금빛 열매를 쥔 팔로 가장 가까운 적 하나를 크게 후려쳐 피해 (기본 공격의 300%), 진동 6 (3회)을 걸고 곧바로 진동을 한 번 터뜨림",
		"cooldown": 18.0, "range": 90.0, "mult": 3.0, "tremor": [6, 3], "tremor_burst": 1,
	},
	# 스테이지 4 클리어 보상 (사용자 지정)
	"sunshower": {
		"name": "여우비", "sinner": "yi_sang",
		"desc": "둘레에 여우비를 내려 반경 안의 적 전체에 피해 (기본 공격의 250%), 맞히면 정신력 +15. 10초 동안 진동을 거는 카드의 피해량 +60%, 3초 동안 받는 피해 -30%",
		"cooldown": 24.0, "radius": 110.0, "mult": 2.5, "sp_gain": 15,
		"tremor_card_up": 0.6, "tremor_card_t": 10.0, "guard": 0.3, "guard_t": 3.0,
	},
	"fourth_match_flame_rodya": {
		"name": "4번째 성냥불", "sinner": "rodya",
		"desc": "가장 가까운 적 하나를 불타는 도끼로 크게 베어 피해 (기본 공격의 350%, 대상의 부정적인 효과 1종류당 +5%), 화상 6 (3회), 맞은 적은 화상 카드로 받는 피해 +30% (10초). 쓰면 10초 동안 화상을 거는 카드의 피해량 +20%",
		"cooldown": 22.0, "range": 100.0, "mult": 3.5, "neg_bonus": 0.05, "burn": [6, 3],
		"burn_card_up": 0.2, "burn_card_t": 10.0, "vuln": 0.3, "vuln_t": 10.0,
	},
	"fluid_sac": {
		"name": "물주머니", "sinner": "faust",
		"desc": "붉은 물주머니를 터뜨려 최대 체력의 10%만큼 체력 회복, 정신력 15 회복",
		"cooldown": 25.0, "heal_ratio": 0.1, "sp_gain": 15,
	},
	"pink_desire": {
		"name": "분홍욕망", "sinner": "hong_lu",
		"desc": "분홍 실을 사방에서 당겨 가장 가까운 적 하나를 옭아매고 베어 피해 (기본 공격의 350%), 맞은 적은 10초 동안 받는 피해 +50%, 침잠 2 (3회)",
		"cooldown": 22.0, "range": 110.0, "mult": 3.5, "vuln": 0.5, "vuln_t": 10.0, "sinking": [2, 3],
	},
	"dimension_ripper": {
		"name": "차원찢개", "sinner": "hong_lu",
		"desc": "충전 5를 얻고, 차원을 찢는 톱날로 가장 가까운 적 하나를 크게 베어 피해 (기본 공격의 350%), 차원 균열 4 (5 이상이면 수치만큼 파열로 바뀜)",
		"cooldown": 20.0, "range": 110.0, "mult": 3.5, "charge": 5, "rift": 4,
	},
	"soda": {
		"name": "소다", "sinner": "hong_lu",
		"desc": "정신력이 0 미만이면 정신력 15, 0 이상이면 체력 15 회복. 그물로 가장 가까운 적 하나를 후려쳐 피해 (기본 공격의 300%), 호흡 치명타가 나면 피해량 +500%",
		"cooldown": 22.0, "range": 100.0, "mult": 3.0, "heal": 15, "crit_bonus": 5.0,
	},
	"sunshower_outis": {
		"name": "여우비", "sinner": "outis",
		"desc": "호흡 7 (3회)을 얻고, 뛰어올라 가장 가까운 적 하나에 우산 창을 내리꽂아 피해 (기본 공격의 350%), 침잠 7 (3회), 대상의 진동을 한 번 터뜨림",
		"cooldown": 22.0, "range": 120.0, "mult": 3.5, "poise": [7, 3], "sinking": [7, 3], "tremor_burst": 1,
	},
}
## 가진 E.G.O 전체 (가방의 E.G.O 목록 순서). 장착은 최대 EQUIP_MAX 개 (사용자 지정),
## 장착한 것만 화면 오른쪽 E.G.O 버튼 3칸·키(E/R/T)에 나온다.
const EQUIP_MAX := 3
const SINNER_NAMES := {"yi_sang": "이상", "faust": "파우스트", "don_quixote": "돈키호테", "ryoshu": "료슈", "meursault": "뫼르소", "hong_lu": "홍루", "heathcliff": "히스클리프", "ishmael": "이스마엘", "rodya": "로쟈", "sinclair": "싱클레어", "outis": "오티스", "gregor": "그레고르"}
const SLOTS := ["crow_eye_view", "representation_emitter", "la_sangre_de_sancho", "samra_yeomsang", "chains_of_others", "heohwangyeong", "bodysack", "snagharpoon", "what_is_cast", "branch_of_knowledge", "to_pathos_mathos", "suddenly_one_day", "fourth_match_flame", "fourth_match_flame_ryoshu", "screwloose_wallop", "rime_shank", "ebony_stem", "legerdemain", "contempt_awe", "sunshower", "sunshower_outis", "fourth_match_flame_rodya", "fluid_sac", "pink_desire", "dimension_ripper", "soda"]
## 큰 스테이지 클리어 보상으로 얻는 E.G.O (사용자 지정): id → 스테이지 번호. 그 외는 처음부터 가진다.
const REWARD_CHAPTER := {"fourth_match_flame": "1", "screwloose_wallop": "2", "legerdemain": "1", "contempt_awe": "library1", "sunshower": "4", "sunshower_outis": "4", "fourth_match_flame_rodya": "2"}
## 도전 보상 E.G.O (사용자 지정): 정해진 스테이지를 조건대로 클리어하면 얻는다.
## flag: 그 스테이지 중에 이 일이 한 번이라도 일어나면 실패 ("bleed" = 단테가 출혈 피해를 받음, "freeze" = 단테가 빙결됨,
##   "hit_by_<적 key>" = 그 적의 공격에 맞음)
const CHALLENGES := {
	"fourth_match_flame_ryoshu": {"stage": "1-5", "flag": "bleed", "text": "출혈 피해를 받지 않고 클리어"},
	"rime_shank": {"stage": "2-12", "flag": "freeze", "text": "빙결되지 않고 클리어"},
	"ebony_stem": {"stage": "1-4", "flag": "hit_by_ebony_apple", "text": "흑단여왕의 사과에게 피해를 받지 않고 클리어"},
	"pink_desire": {"stage": "2-11", "flag": "none", "text": "클리어"},  # 사용자 지정: 2-11 클리어 (조건 없음, flag "none" 은 일어나지 않음)
}




## 4번째 성냥불 시너지: 이 셋을 모두 장착해야 발동
const MATCH_SET := ["fourth_match_flame", "fourth_match_flame_ryoshu", "fourth_match_flame_rodya"]
const MATCH_TIERS := [[10, 0.8], [7, 0.6], [5, 0.4], [3, 0.2]]  ## 덱의 화상 카드 장 수 → 피해 증가
const MATCH_SYNERGY_POTENCY := 25


static func match_synergy(equipped: Array) -> bool:
	return MATCH_SET.all(func(id: String) -> bool: return equipped.has(id))


## 시너지 피해 배율 (덱의 화상 카드 장 수로)
static func match_synergy_mult(burn_cards: int) -> float:
	for tier: Array in MATCH_TIERS:
		if burn_cards >= int(tier[0]):
			return 1.0 + float(tier[1])
	return 1.0


## 위력 total 을 n명에게 무작위로 나눈다 (1씩 무작위 대상에게)
static func split_random(total: int, n: int, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	out.resize(n)
	out.fill(0)
	if n <= 0:
		return []
	for i in total:
		out[rng.randi_range(0, n - 1)] += 1
	return out


## 경멸, 경외: 출혈 total 을 n명에게 고르게 나눈다 (나머지는 가까운 적부터 1씩). 예: 15를 4명 → 4·4·4·3
static func split_evenly(total: int, n: int) -> Array:
	var out: Array = []
	if n <= 0:
		return out
	for i in n:
		out.append(total / n + (1 if i < total % n else 0))
	return out


## 처음 장착: 앞의 3개 (예전 저장의 E.G.O 칸 그대로)
static func default_equipped() -> Array:
	return SLOTS.slice(0, EQUIP_MAX)


## 처음부터 가진 E.G.O (보상 E.G.O 제외, SLOTS 순서)
static func starter_owned() -> Array:
	return SLOTS.filter(func(id: String) -> bool: return not REWARD_CHAPTER.has(id) and not CHALLENGES.has(id))


## 큰 스테이지 ch 클리어로 얻는 E.G.O id 목록
static func rewards_for_chapter(ch: String) -> Array:
	return SLOTS.filter(func(id: String) -> bool: return str(REWARD_CHAPTER.get(id, "")) == ch)


## 스테이지 stage_id 를 클리어했을 때 얻는 도전 보상 E.G.O. flags: 그 스테이지 중에 일어난 일 ("bleed", "freeze" → true)
static func challenge_rewards(stage_id: String, flags: Dictionary) -> Array:
	return SLOTS.filter(func(id: String) -> bool:
		var c: Dictionary = CHALLENGES.get(id, {})
		return not c.is_empty() and str(c["stage"]) == stage_id and not bool(flags.get(str(c["flag"]), false)))


## 가방·안내에 쓰는 이름: 같은 이름의 E.G.O 가 둘 이상이면 수감자 이름을 붙인다 (예: 4번째 성냥불·료슈)
static func label_of(id: String) -> String:
	var nm := name_of(id)
	for other: String in DEFS:
		if other != id and name_of(other) == nm:
			return "%s·%s" % [nm, SINNER_NAMES.get(str(DEFS[id]["sinner"]), "")]
	return nm


## 4번째 성냥불 (료슈): 화상을 건 뒤의 화상 수치로 고정 피해
static func burn_fixed_damage(burn_potency: int, d: Dictionary) -> int:
	return int(round(burn_potency * float(d.get("burn_fixed", 0.0))))


## 큰 스테이지 클리어로 강화된 E.G.O 인지 (upgrade_chapter 를 깼는지)
static func is_upgraded(id: String) -> bool:
	var ch := str(DEFS.get(id, {}).get("upgrade_chapter", ""))
	return ch != "" and Checkpoint.cleared.has(ch)


## 이 큰 스테이지를 깨면 강화되는 E.G.O 목록
static func upgrades_for_chapter(ch: String) -> Array:
	var out: Array = []
	for id: String in DEFS:
		if str(DEFS[id].get("upgrade_chapter", "")) == ch:
			out.append(id)
	return out


## 설명: 강화됐으면 강화 설명
static func desc_of(id: String) -> String:
	var d: Dictionary = DEFS.get(id, {})
	return str(d.get("upgrade_desc", d.get("desc", ""))) if is_upgraded(id) else str(d.get("desc", ""))


static func get_def(id: String) -> Dictionary:
	return DEFS.get(id, {})


static func name_of(id: String) -> String:
	return str(DEFS.get(id, {}).get("name", ""))


## 지식나무의 가지: 맞기 전 대상 정신력이 0 미만이면 추가 피해량 (그 외 0)
static func branch_bonus(target_sp: int, d: Dictionary) -> float:
	return float(d.get("low_sp_bonus", 0.0)) if target_sp < 0 else 0.0
