class_name Inventory
extends RefCounted
## 칸 단위 인벤토리. 화면과 분리된 순수 로직이라 단독으로 테스트할 수 있다.
## 칸은 null(빈 칸) 또는 {"id": String, "count": int}.

signal changed

var size: int
var slots: Array = []


func _init(slot_count: int = 40) -> void:
	size = slot_count
	slots.resize(size)
	slots.fill(null)


## 아이템을 넣고, 넣지 못한 남은 개수를 돌려준다.
func add(id: String, count: int) -> int:
	if count <= 0 or not ItemDB.has_item(id):
		return count
	var left := count
	var cap := ItemDB.max_stack(id)
	# 1) 같은 아이템이 있는 칸부터 채운다
	for i in size:
		var s: Variant = slots[i]
		if s != null and s["id"] == id and s["count"] < cap:
			var put: int = min(cap - s["count"], left)
			s["count"] += put
			left -= put
			if left == 0:
				break
	# 2) 빈 칸에 새로 넣는다
	if left > 0:
		for i in size:
			if slots[i] == null:
				var put: int = min(cap, left)
				slots[i] = {"id": id, "count": put}
				left -= put
				if left == 0:
					break
	if left != count:
		changed.emit()
	return left


func count_of(id: String) -> int:
	var total := 0
	for s: Variant in slots:
		if s != null and s["id"] == id:
			total += s["count"]
	return total


## 개수가 충분할 때만 빼고 true를 돌려준다.
func remove(id: String, count: int) -> bool:
	if count <= 0 or count_of(id) < count:
		return false
	var left := count
	for i in range(size - 1, -1, -1):
		var s: Variant = slots[i]
		if s != null and s["id"] == id:
			var take: int = min(s["count"], left)
			s["count"] -= take
			left -= take
			if s["count"] == 0:
				slots[i] = null
			if left == 0:
				break
	changed.emit()
	return true


## 칸 이동: 같은 아이템이면 합치고, 아니면 맞바꾼다.
func move(from: int, to: int) -> void:
	if from == to or from < 0 or to < 0 or from >= size or to >= size:
		return
	var a: Variant = slots[from]
	var b: Variant = slots[to]
	if a == null:
		return
	if b != null and b["id"] == a["id"]:
		var cap := ItemDB.max_stack(a["id"])
		var put: int = min(cap - b["count"], a["count"])
		b["count"] += put
		a["count"] -= put
		if a["count"] == 0:
			slots[from] = null
	else:
		slots[from] = b
		slots[to] = a
	changed.emit()


func used_slots() -> int:
	var n := 0
	for s: Variant in slots:
		if s != null:
			n += 1
	return n


## 종류별 첫 칸 순서대로, 해당 유형의 아이템 id 목록.
func ids_of_type(type: String) -> Array:
	var out: Array = []
	for s: Variant in slots:
		if s != null and ItemDB.item_type(s["id"]) == type and not out.has(s["id"]):
			out.append(s["id"])
	return out


func to_dict() -> Dictionary:
	return {"size": size, "slots": slots.duplicate(true), "equipment": equipment.duplicate(true),
		"cards_owned": cards_owned.duplicate(), "deck": deck.duplicate()}


func load_dict(d: Dictionary) -> void:
	size = int(d.get("size", size))
	slots = (d.get("slots", []) as Array).duplicate(true)
	slots.resize(size)
	cards_owned = _int_dict(d.get("cards_owned", Cards.starter_owned()))
	deck = _int_dict(d.get("deck", Cards.starter_deck()))
	var eq: Variant = d.get("equipment", {})
	equipment = {"weapon": null, "armor": null}
	if eq is Dictionary:
		for k: String in equipment:
			var v: Variant = (eq as Dictionary).get(k)
			if v is Dictionary:
				equipment[k] = {"id": str(v["id"]), "lv": int(v.get("lv", 0)), "dur": int(v.get("dur", 0))}
	changed.emit()


# ───────────────── 장비 (4단계) ─────────────────
## 장착 중인 장비: "weapon"/"armor" → {"id", "lv"(강화), "dur"(내구도)} 또는 null.
## 가방과 함께 to_dict 로 저장되므로 체크포인트에도 같이 남는다.
var equipment := {"weapon": null, "armor": null}

## 도상구축 (카드): 가진 카드 수와 덱 구성. id → 장수. 가방과 함께 저장된다.
var cards_owned: Dictionary = Cards.starter_owned()
var deck: Dictionary = Cards.starter_deck()


static func _int_dict(v: Variant) -> Dictionary:
	var out := {}
	if v is Dictionary:
		for k: Variant in v:
			if not Cards.get_def(str(k)).is_empty() and int(v[k]) > 0:
				out[str(k)] = int(v[k])
	return out


## 장비를 한 개(강화·내구도 정보 포함) 빈 칸에 넣는다. 넣으면 true.
func add_instance(id: String, lv: int = 0, dur: int = -1) -> bool:
	for i in size:
		if slots[i] == null:
			slots[i] = {"id": id, "count": 1, "lv": lv, "dur": dur if dur >= 0 else int(ItemDB.get_item(id).get("durability", 1))}
			changed.emit()
			return true
	return false


## 가방 i 번 칸의 장비를 장착한다. 이미 끼고 있던 장비는 그 칸으로 돌아간다.
func equip_from(i: int) -> bool:
	if i < 0 or i >= size or slots[i] == null:
		return false
	var s: Dictionary = slots[i]
	var item := ItemDB.get_item(s["id"])
	var slot_name := str(item.get("slot", ""))
	if item.get("type", "") != "equipment" or not equipment.has(slot_name):
		return false
	var inst := {"id": s["id"], "lv": int(s.get("lv", 0)), "dur": int(s.get("dur", int(item.get("durability", 1))))}
	var old: Variant = equipment[slot_name]
	equipment[slot_name] = inst
	slots[i] = null if old == null else {"id": old["id"], "count": 1, "lv": old["lv"], "dur": old["dur"]}
	changed.emit()
	return true


## 장비를 벗어 가방에 넣는다. 가방이 가득 차면 false.
func unequip(slot_name: String) -> bool:
	var old: Variant = equipment.get(slot_name)
	if old == null:
		return false
	if not add_instance(old["id"], old["lv"], old["dur"]):
		return false
	equipment[slot_name] = null
	changed.emit()
	return true
