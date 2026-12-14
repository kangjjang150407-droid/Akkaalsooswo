class_name Ego
extends RefCounted
## E.G.O 스킬 정의. 이름·소유 수감자는 원작, 효과·수치는 게임 오리지널.
## 오감도: 이상의 E.G.O (원작 이름). "광역 디버프" 는 사용자 지정, 세부 수치는 게임 오리지널.
## 라 샹그레 데 산초: 돈키호테의 E.G.O (사용자 제공 이름). "단일 딜링, 적중 시 피해의 50% 회복" 은 사용자 지정,
##   사거리·피해 배율·대기 시간은 게임 오리지널.
## 삼라염상: 료슈의 E.G.O (사용자 제공 이름·일러스트). "단일 대상, 적중 시 화상 부여" 는 사용자 지정,
##   사거리·피해 배율·화상 위력/횟수·대기 시간은 게임 오리지널.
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
}
## 화면 오른쪽 E.G.O 버튼 3칸 (빈 칸은 잠금)
const SLOTS := ["crow_eye_view", "representation_emitter", "la_sangre_de_sancho", "samra_yeomsang"]


static func get_def(id: String) -> Dictionary:
	return DEFS.get(id, {})


static func name_of(id: String) -> String:
	return str(DEFS.get(id, {}).get("name", ""))
