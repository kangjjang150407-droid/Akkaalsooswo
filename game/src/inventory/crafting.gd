class_name Crafting
extends RefCounted
## 버스 제작대: 장비 제작·강화·수리 (4단계). 화면과 분리된 순수 로직.
## 레시피·비용·수치는 모두 게임 오리지널이다 (설계서 4.4: 거점 제작대, 레시피 해금, 강화, 내구도·수리).
## 공방 장비 → (추가 예정) 특색 해결사급 → E.G.O 장비 순으로 해금한다. 지금은 공방 장비 2단계까지.

const MAX_LEVEL := 5
const LEVEL_STAT := 1          ## 강화 1단계마다 공격 피해·방어 +1
const REPAIR_AHN_PER_POINT := 1

## id → {재료: 개수}, tier: 해금 단계 (1: 처음부터, 2: 스테이지 2에 도달하면)
const RECIPES := {
	"workshop_dagger": {"cost": {"scrap_metal": 4, "ahn": 30}, "tier": 1},
	"cloth_vest": {"cost": {"cloth_scrap": 5, "ahn": 30}, "tier": 1},
	"workshop_sword": {"cost": {"scrap_metal": 8, "cloth_scrap": 2, "ahn": 80}, "tier": 2},
	"patched_coat": {"cost": {"cloth_scrap": 6, "scrap_metal": 4, "ahn": 80}, "tier": 2},
	# 서릿발 자국 (사용자 지정 합성: 얼어붙은 아우성 + 귀신 들린 신발)
	"frost_trace": {"cost": {"frozen_cry": 1, "haunted_shoes": 1}, "tier": 1},
	# 완전함 (사용자 지정 합성: 불결함 + 못과 망치의 책)
	"completeness": {"cost": {"impurity": 1, "nail_book": 1}, "tier": 1},
	# 생강꽃, 안경 그리고 전해진 편지 (사용자 지정 합성: 생강꽃 가지 + 깨진 안경)
	"ginger_letter": {"cost": {"ginger_branch": 1, "broken_glasses": 1}, "tier": 1},
}
const RECIPE_ORDER := ["workshop_dagger", "cloth_vest", "workshop_sword", "patched_coat", "frost_trace", "completeness", "ginger_letter"]


static func cost_text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for id: String in cost:
		parts.append("%s %d" % [ItemDB.display_name(id), int(cost[id])])
	return ", ".join(parts)


static func has_cost(inv: Inventory, cost: Dictionary) -> bool:
	for id: String in cost:
		if inv.count_of(id) < int(cost[id]):
			return false
	return true


static func _pay(inv: Inventory, cost: Dictionary) -> void:
	for id: String in cost:
		inv.remove(id, int(cost[id]))


static func unlocked(id: String, tier: int) -> bool:
	return int(RECIPES[id]["tier"]) <= tier


## 만든다. 결과 문구를 돌려준다.
static func craft(inv: Inventory, id: String, tier: int) -> String:
	if not RECIPES.has(id) or not unlocked(id, tier):
		return "아직 만들 수 없는 장비입니다."
	var cost: Dictionary = RECIPES[id]["cost"]
	if not has_cost(inv, cost):
		return "재료가 부족합니다. (%s)" % cost_text(cost)
	if ItemDB.item_type(id) == "relic":  # 획득 장비 합성: 재료를 쓰고 가방에 넣는다 (재료 칸이 비므로 가방이 가득 차도 된다)
		_pay(inv, cost)
		inv.add(id, 1)
		return "%s 합성 완료." % ItemDB.display_name(id)
	if inv.used_slots() >= inv.size:
		return "가방이 가득 찼습니다."
	_pay(inv, cost)
	inv.add_instance(id)
	return "%s 제작 완료." % ItemDB.display_name(id)


# ───────────────── 장착 장비 수치 ─────────────────

static func max_dur(inst: Dictionary) -> int:
	return int(ItemDB.get_item(inst["id"]).get("durability", 1))


static func is_broken(inst: Variant) -> bool:
	return inst == null or int(inst["dur"]) <= 0


## 장착 무기의 공격 피해 보너스 (부서지면 0).
static func attack_bonus(inv: Inventory) -> int:
	var w: Variant = inv.equipment["weapon"]
	if is_broken(w):
		return 0
	return int(ItemDB.get_item(w["id"]).get("atk", 0)) + int(w["lv"]) * LEVEL_STAT


## 장착 방어구의 받는 피해 감소 (부서지면 0).
static func defense_bonus(inv: Inventory) -> int:
	var a: Variant = inv.equipment["armor"]
	if is_broken(a):
		return 0
	return int(ItemDB.get_item(a["id"]).get("def", 0)) + int(a["lv"]) * LEVEL_STAT


## 쓸 때마다 내구도 -1. 0이 되면 부서짐(수치 없음, 수리 가능). 방금 부서졌으면 true.
static func wear(inv: Inventory, slot_name: String) -> bool:
	var e: Variant = inv.equipment[slot_name]
	if e == null or int(e["dur"]) <= 0:
		return false
	e["dur"] = int(e["dur"]) - 1
	return int(e["dur"]) == 0


static func describe(inst: Variant) -> String:
	if inst == null:
		return "없음"
	var lv := int(inst["lv"])
	var s := ItemDB.display_name(inst["id"]) + ("+%d" % lv if lv > 0 else "")
	return "%s (내구 %d/%d%s)" % [s, int(inst["dur"]), max_dur(inst), ", 부서짐" if int(inst["dur"]) <= 0 else ""]


# ───────────────── 강화·수리 ─────────────────

static func upgrade_cost(inst: Dictionary) -> Dictionary:
	var lv := int(inst["lv"])
	return {"scrap_metal": 2 * (lv + 1), "ahn": 20 * (lv + 1)}


static func upgrade(inv: Inventory, slot_name: String) -> String:
	var e: Variant = inv.equipment[slot_name]
	if e == null:
		return "장착한 장비가 없습니다."
	if int(e["lv"]) >= MAX_LEVEL:
		return "이미 최대 강화(+%d)입니다." % MAX_LEVEL
	var cost := upgrade_cost(e)
	if not has_cost(inv, cost):
		return "재료가 부족합니다. (%s)" % cost_text(cost)
	_pay(inv, cost)
	e["lv"] = int(e["lv"]) + 1
	inv.changed.emit()
	return "%s 강화 성공." % describe(e)


static func repair_cost(inst: Variant) -> int:
	if inst == null:
		return 0
	var missing := max_dur(inst) - int(inst["dur"])
	return 0 if missing <= 0 else maxi(5, missing * REPAIR_AHN_PER_POINT)


static func repair(inv: Inventory, free := false) -> String:
	var total := 0
	for k: String in inv.equipment:
		total += repair_cost(inv.equipment[k])
	if total == 0:
		return "수리할 장비가 없습니다."
	if not free:
		if inv.count_of("ahn") < total:
			return "광기가 부족합니다. (광기 %d)" % total
		inv.remove("ahn", total)
	for k: String in inv.equipment:
		var e: Variant = inv.equipment[k]
		if e != null:
			e["dur"] = max_dur(e)
	inv.changed.emit()
	return "장비를 모두 수리했습니다." + ("" if free else " (광기 %d)" % total)
