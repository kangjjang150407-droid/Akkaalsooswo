class_name Crafting
extends RefCounted
## 버스 제작대: 아이템 구매·괴문자 새기기·수리·합성. 화면과 분리된 순수 로직.
## 제작대 개편 (사용자 지정): 예전 장비·붕대·강화·재료를 없애고, 광기로 새 아이템을 산다. 수리·합성은 그대로.
## 장비 칸 (사용자 지정): 무기 = X사 합금 몽둥이 / 방어구 = J사 장막, M사 월광석 (하급·최고급), R사 파워드 아머 슈트, S사 두정갑.
## 괴문자 (사용자 지정): 공격 괴문자는 무기에, 방어 괴문자는 방어구에 새긴다. 새긴 장비에 남는다.
## 효과 중첩 (사용자 지정): 장비·괴문자의 피해 증가·감소는 서로 더한다.

const REPAIR_AHN_PER_POINT := 1

## 광기로 사는 아이템과 값 (사용자 지정)
const SHOP := {
	"k_ampoule_item": 5000, "moonstone_low": 2500, "moonstone_high": 50000, "h_pill": 35000,
	"j_veil": 60000, "n_can": 5000, "q_rune_atk": 10000, "q_rune_def": 10000,
	"r_suit": 5000, "s_brigandine": 40000, "t_golden": 40000, "x_club": 20000,
}
const SHOP_ORDER := ["k_ampoule_item", "h_pill", "n_can", "t_golden", "x_club", "q_rune_atk", "q_rune_def",
	"moonstone_low", "moonstone_high", "r_suit", "s_brigandine", "j_veil"]

## 획득 장비 합성 (사용자 지정 합성법): id → {재료: 개수}
const RECIPES := {
	# 서릿발 자국 (사용자 지정 합성: 얼어붙은 아우성 + 귀신 들린 신발)
	"frost_trace": {"cost": {"frozen_cry": 1, "haunted_shoes": 1}},
	# 완전함 (사용자 지정 합성: 불결함 + 못과 망치의 책)
	"completeness": {"cost": {"impurity": 1, "nail_book": 1}},
	# 생강꽃, 안경 그리고 전해진 편지 (사용자 지정 합성: 생강꽃 가지 + 깨진 안경)
	"ginger_letter": {"cost": {"ginger_branch": 1, "broken_glasses": 1}},
}
const RECIPE_ORDER := ["frost_trace", "completeness", "ginger_letter"]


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


## 합성한다. 결과 문구를 돌려준다.
static func craft(inv: Inventory, id: String) -> String:
	if not RECIPES.has(id):
		return "합성할 수 없는 장비입니다."
	var cost: Dictionary = RECIPES[id]["cost"]
	if not has_cost(inv, cost):
		return "재료가 부족합니다. (%s)" % cost_text(cost)
	_pay(inv, cost)  # 재료 칸이 비므로 가방이 가득 차도 된다
	inv.add(id, 1)
	return "%s 합성 완료." % ItemDB.display_name(id)


# ───────────────── 구매 ─────────────────

static func price_of(id: String) -> int:
	return int(SHOP.get(id, 0))


## 광기로 산다. 결과 문구를 돌려준다.
static func buy(inv: Inventory, id: String) -> String:
	if not SHOP.has(id):
		return "팔지 않는 아이템입니다."
	var price := price_of(id)
	if inv.count_of("ahn") < price:
		return "광기가 부족합니다. (광기 %s)" % Inventory.short_num(price)
	if ItemDB.item_type(id) == "equipment":
		if not inv.add_instance(id):
			return "가방이 가득 찼습니다."
	elif inv.add(id, 1) > 0:
		return "가방이 가득 찼습니다."
	inv.remove("ahn", price)
	return "%s 구매 완료." % ItemDB.display_name(id)


# ───────────────── 괴문자 ─────────────────

## 괴문자를 장착 중인 무기·방어구에 새긴다. 결과 문구를 돌려준다.
static func engrave(inv: Inventory, rune_id: String) -> String:
	var r := ItemDB.get_item(rune_id)
	if str(r.get("type", "")) != "rune":
		return "괴문자가 아닙니다."
	if inv.count_of(rune_id) <= 0:
		return "%s 이(가) 없습니다." % ItemDB.display_name(rune_id)
	var slot := str(r["rune_slot"])
	var e: Variant = inv.equipment[slot]
	if e == null:
		return "장착한 %s 가 없습니다." % ("무기" if slot == "weapon" else "방어구")
	if str(e.get("rune", "")) != "":
		return "%s 에는 이미 괴문자가 새겨져 있습니다." % ItemDB.display_name(e["id"])
	inv.remove(rune_id, 1)
	e["rune"] = rune_id
	inv.changed.emit()
	return "%s 에 %s 을(를) 새겼습니다." % [ItemDB.display_name(e["id"]), ItemDB.display_name(rune_id)]


# ───────────────── 장착 장비 수치 ─────────────────

## 최대 내구도. 0 이면 내구도가 없는 (부서지지 않는) 장비.
static func max_dur(inst: Dictionary) -> int:
	return int(ItemDB.get_item(inst["id"]).get("durability", 0))


static func is_broken(inst: Variant) -> bool:
	return inst == null or (max_dur(inst) > 0 and int(inst["dur"]) <= 0)


## 장착 중이고 부서지지 않은 장비 id 인지.
static func has_equipped(inv: Inventory, id: String) -> bool:
	if inv == null:
		return false
	for k: String in inv.equipment:
		var e: Variant = inv.equipment[k]
		if e != null and str(e["id"]) == id and not is_broken(e):
			return true
	return false


## 장비·괴문자 수치 합 (부서진 장비는 장비 자체 수치만 빠지고, 새긴 괴문자도 함께 꺼진다).
static func _sum(inv: Inventory, key: String) -> float:
	if inv == null:
		return 0.0
	var s := 0.0
	for k: String in inv.equipment:
		var e: Variant = inv.equipment[k]
		if is_broken(e):
			continue
		s += float(ItemDB.get_item(e["id"]).get(key, 0.0))
		var rune := str(e.get("rune", ""))
		if rune != "":
			s += float(ItemDB.get_item(rune).get(key, 0.0))
	return s


## 가하는 피해량 증가 합 (몽둥이 +100%, 공격 괴문자 +70%, 슈트 +10%)
static func dealt_up(inv: Inventory) -> float:
	return _sum(inv, "dmg_up")


## 받는 피해량 감소 합 (월광석·방어 괴문자·슈트·두정갑)
static func taken_down(inv: Inventory) -> float:
	return _sum(inv, "taken_down")


## 정신력 피해 감소 합 (최고급 월광석 -50%)
static func sp_taken_down(inv: Inventory) -> float:
	return _sum(inv, "sp_taken_down")


## 정신력 피해를 받으면 그만큼 내구도가 깎이는 장비 (월광석). 방금 부서졌으면 true.
static func sp_wear(inv: Inventory, amount: int) -> bool:
	var broke := false
	for k: String in inv.equipment:
		var e: Variant = inv.equipment[k]
		if e == null or not ItemDB.get_item(e["id"]).get("sp_wear", false) or int(e["dur"]) <= 0:
			continue
		e["dur"] = maxi(0, int(e["dur"]) - amount)
		if int(e["dur"]) == 0:
			broke = true
	return broke


static func describe(inst: Variant) -> String:
	if inst == null:
		return "없음"
	var s := ItemDB.display_name(inst["id"])
	var rune := str(inst.get("rune", ""))
	if rune != "":
		s += " [%s]" % ItemDB.display_name(rune).replace("Q사 ", "").replace(" 강화 괴문자", " 괴문자")
	if max_dur(inst) > 0:
		s += " (내구 %d/%d%s)" % [int(inst["dur"]), max_dur(inst), ", 부서짐" if int(inst["dur"]) <= 0 else ""]
	return s


# ───────────────── 수리 ─────────────────

static func repair_cost(inst: Variant) -> int:
	if inst == null or max_dur(inst) <= 0:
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
		if e != null and max_dur(e) > 0:
			e["dur"] = max_dur(e)
	inv.changed.emit()
	return "장비를 모두 수리했습니다." + ("" if free else " (광기 %d)" % total)
