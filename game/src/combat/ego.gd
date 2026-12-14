class_name Ego
extends RefCounted
## E.G.O 스킬 정의. 이름·소유 수감자는 원작, 효과·수치는 게임 오리지널.
## 오감도: 이상의 E.G.O (원작 이름). "광역 디버프" 는 사용자 지정, 세부 수치는 게임 오리지널.
## 라 샹그레 데 산초: 돈키호테의 E.G.O (사용자 제공 이름). "단일 딜링, 적중 시 피해의 50% 회복" 은 사용자 지정,
##   사거리·피해 배율·대기 시간은 게임 오리지널.
## 삼라염상: 료슈의 E.G.O (사용자 제공 이름·일러스트). "단일 대상, 적중 시 화상 부여" 는 사용자 지정,
##   사거리·피해 배율·화상 위력/횟수·대기 시간은 게임 오리지널.
## 허환경: 홍루의 E.G.O (사용자 제공 이름·일러스트). "광역 공격, 적중 시 침잠 5 부여" 는 사용자 지정,
##   반경·피해 배율·침잠 횟수 3·대기 시간은 게임 오리지널.
## 타인의 사슬: 뫼르소의 E.G.O (사용자 제공 이름·일러스트). "적중 시 대상의 피해량 -20%, 자신의 피해량 -20%" 는 사용자 지정,
##   사슬 4갈래(가까운 적 4명까지)·사거리·피해 배율·지속 8초·대기 시간은 게임 오리지널.
## 표상 방출기: 파우스트의 E.G.O (사용자 제공 이름). "광역 딜링기" 는 사용자 지정, 세부 수치는 게임 오리지널.

const DEFS := {
	"crow_eye_view": {
		"name": "오감도", "sinner": "yi_sang",
		"desc": "주변 적 전체에 오감도: 이동 속도 -35%, 주는 피해 -25%, 받는 피해 +20% (6초)",
		"cooldown": 18.0, "radius": 120.0, "duration": 6.0,
		"slow": 0.35, "weaken": 0.25, "expose": 0.20,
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
}
## 가진 E.G.O 전체 (가방의 E.G.O 목록 순서). 장착은 최대 EQUIP_MAX 개 (사용자 지정),
## 장착한 것만 화면 오른쪽 E.G.O 버튼 3칸·키(E/R/T)에 나온다.
const EQUIP_MAX := 3
const SINNER_NAMES := {"yi_sang": "이상", "faust": "파우스트", "don_quixote": "돈키호테", "ryoshu": "료슈", "meursault": "뫼르소", "hong_lu": "홍루"}
const SLOTS := ["crow_eye_view", "representation_emitter", "la_sangre_de_sancho", "samra_yeomsang", "chains_of_others", "heohwangyeong"]


## 처음 장착: 앞의 3개 (예전 저장의 E.G.O 칸 그대로)
static func default_equipped() -> Array:
	return SLOTS.slice(0, EQUIP_MAX)


static func get_def(id: String) -> Dictionary:
	return DEFS.get(id, {})


static func name_of(id: String) -> String:
	return str(DEFS.get(id, {}).get("name", ""))
