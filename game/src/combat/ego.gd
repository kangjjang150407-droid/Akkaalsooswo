class_name Ego
extends RefCounted
## E.G.O 스킬 정의. 이름·소유 수감자는 원작, 효과·수치는 게임 오리지널.
## 오감도: 이상의 E.G.O (원작 이름). "광역 디버프" 는 사용자 지정, 세부 수치는 게임 오리지널.

const DEFS := {
	"crow_eye_view": {
		"name": "오감도", "sinner": "yi_sang",
		"desc": "주변 적 전체에 오감도: 이동 속도 -35%, 주는 피해 -25%, 받는 피해 +20% (6초)",
		"cooldown": 18.0, "radius": 120.0, "duration": 6.0,
		"slow": 0.35, "weaken": 0.25, "expose": 0.20,
	},
}
## 화면 오른쪽 E.G.O 버튼 3칸 (빈 칸은 잠금)
const SLOTS := ["crow_eye_view", "", ""]


static func get_def(id: String) -> Dictionary:
	return DEFS.get(id, {})


static func name_of(id: String) -> String:
	return str(DEFS.get(id, {}).get("name", ""))
