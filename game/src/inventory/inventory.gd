class_name Inventory
extends RefCounted
## 칸 단위 인벤토리. 화면과 분리된 순수 로직이라 단독으로 테스트할 수 있다.
## 칸은 null(빈 칸) 또는 {"id": String, "count": int}.

signal changed

## 화폐 광기 (사용자 지정: 안 대신 광기, 가방 칸이 아니라 지갑·코인처럼 화면에 따로 떠 있다, 최댓값 없음).
## 예전 코드·저장과 맞추려고 안쪽 id 는 "ahn" 그대로 쓴다: add/count_of/remove("ahn") 은 가방이 아닌 lunacy 를 쓴다.
const CURRENCY := "ahn"
var lunacy := 0
var size: int
var slots: Array = []


## 단위 표시 (사용자 지정): 1 · 10 · 100 · 1k · 10k. 1000 이상은 k (소수 한 자리, 내림, .0 은 생략)
static func short_num(n: int) -> String:
	if n < 1000:
		return str(n)
	var tenth := n / 100  # 1k 의 1/10 단위 (내림)
	if tenth % 10 == 0 or tenth >= 100:
		return "%dk" % (tenth / 10)
	return "%d.%dk" % [tenth / 10, tenth % 10]


func _init(slot_count: int = 40) -> void:
	size = slot_count
	slots.resize(size)
	slots.fill(null)


## 아이템을 넣고, 넣지 못한 남은 개수를 돌려준다.
func add(id: String, count: int) -> int:
	if count <= 0 or not ItemDB.has_item(id):
		return count
	if id == CURRENCY:  # 광기: 지갑에 (최댓값 없음)
		lunacy += count
		changed.emit()
		return 0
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
			if left <= 0:
				break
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
	if id == CURRENCY:
		return lunacy
	var total := 0
	for s: Variant in slots:
		if s != null and s["id"] == id:
			total += s["count"]
	return total


## 개수가 충분할 때만 빼고 true를 돌려준다.
func remove(id: String, count: int) -> bool:
	if count <= 0 or count_of(id) < count:
		return false
	if id == CURRENCY:
		lunacy -= count
		changed.emit()
		return true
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
		"cards_owned": cards_owned.duplicate(), "deck": deck.duplicate(), "ego_equipped": ego_equipped.duplicate(), "ego_owned": ego_owned.duplicate(), "lunacy": lunacy}


func load_dict(d: Dictionary) -> void:
	size = int(d.get("size", size))
	slots = (d.get("slots", []) as Array).duplicate(true)
	slots.resize(size)
	# 광기: 예전 저장의 가방 속 안은 광기로 옮긴다
	var lu := int(d.get("lunacy", 0))
	for i in size:
		var sl: Variant = slots[i]
		if sl is Dictionary and str((sl as Dictionary).get("id", "")) == CURRENCY:
			lu += int((sl as Dictionary).get("count", 0))
			slots[i] = null
	lunacy = maxi(0, lu)
	for i in size:  # 없어진 예전 아이템 (제작대 개편: 장비·붕대·재료) 은 버린다
		var sv: Variant = slots[i]
		if sv is Dictionary and not ItemDB.has_item(str((sv as Dictionary).get("id", ""))):
			slots[i] = null
	cards_owned = _int_dict(d.get("cards_owned", Cards.starter_owned()))
	deck = _int_dict(d.get("deck", Cards.starter_deck()))
	# 가진 E.G.O: 저장에 없으면(예전 저장) 처음 것만. 처음부터 가지는 E.G.O 는 늘 넣는다 (새로 추가된 것 포함).
	ego_owned = Ego.starter_owned()
	var eo: Variant = d.get("ego_owned")
	if eo is Array:
		for v: Variant in eo:
			if not Ego.get_def(str(v)).is_empty() and not ego_owned.has(str(v)):
				ego_owned.append(str(v))
	ego_equipped = Ego.default_equipped()
	var ee: Variant = d.get("ego_equipped")
	if ee is Array:
		ego_equipped = []
		for v: Variant in ee:
			var id := str(v)
			ego_equipped.append(id if ego_owned.has(id) and not ego_equipped.has(id) else "")
		ego_equipped.resize(Ego.EQUIP_MAX)
		for i in Ego.EQUIP_MAX:
			if ego_equipped[i] == null:
				ego_equipped[i] = ""
	var eq: Variant = d.get("equipment", {})
	equipment = {"weapon": null, "armor": null}
	if eq is Dictionary:
		for k: String in equipment:
			var v: Variant = (eq as Dictionary).get(k)
			if v is Dictionary and ItemDB.has_item(str(v["id"])):  # 없어진 예전 장비 (제작대 개편) 는 버린다
				equipment[k] = {"id": str(v["id"]), "rune": str(v.get("rune", "")), "dur": int(v.get("dur", 0))}
	changed.emit()


# ───────────────── 장비 (4단계) ─────────────────
## 장착 중인 장비: "weapon"/"armor" → {"id", "rune"(새긴 괴문자, 없으면 ""), "dur"(내구도)} 또는 null.
## 가방과 함께 to_dict 로 저장되므로 체크포인트에도 같이 남는다.
var equipment := {"weapon": null, "armor": null}
## 획득 장비 (흑단 브로치 등): 가방에 있으면 효과가 켜진다 (사용자 지정)
func has_relic(id: String) -> bool:
	return count_of(id) > 0

## E.G.O 장착 칸 (최대 3, 빈 칸은 ""). 가방에서 장착·해제한다. 가방과 함께 저장된다.
var ego_equipped: Array = Ego.default_equipped()
## 가진 E.G.O id 목록 (보상 E.G.O 는 얻은 뒤에 들어온다). 가방과 함께 저장된다.
var ego_owned: Array = Ego.starter_owned()


func owns_ego(id: String) -> bool:
	return ego_owned.has(id)


## E.G.O 를 얻는다. 새로 얻었으면 true.
func grant_ego(id: String) -> bool:
	if Ego.get_def(id).is_empty() or ego_owned.has(id):
		return false
	ego_owned.append(id)
	changed.emit()
	return true


func is_ego_equipped(id: String) -> bool:
	return ego_equipped.has(id)


func ego_equipped_count() -> int:
	return ego_equipped.filter(func(x: String) -> bool: return x != "").size()


## 장착돼 있으면 해제, 아니면 빈 칸에 장착. 결과 문구를 돌려준다 (실패면 "" 아닌 이유 + ok=false 는 is_ego_equipped 로 확인).
func toggle_ego(id: String) -> String:
	if Ego.get_def(id).is_empty():
		return "없는 E.G.O"
	if not ego_owned.has(id):
		return "아직 얻지 못한 E.G.O"
	var i := ego_equipped.find(id)
	if i >= 0:
		ego_equipped[i] = ""
		changed.emit()
		return "%s 해제" % Ego.label_of(id)
	var empty := ego_equipped.find("")
	if empty < 0:
		return "E.G.O 는 %d개까지만 장착할 수 있습니다. 먼저 하나를 해제하세요." % Ego.EQUIP_MAX
	ego_equipped[empty] = id
	changed.emit()
	return "%s 장착 (%d번 칸)" % [Ego.label_of(id), empty + 1]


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


## 장비를 한 개(괴문자·내구도 정보 포함) 빈 칸에 넣는다. 넣으면 true.
func add_instance(id: String, rune: String = "", dur: int = -1) -> bool:
	for i in size:
		if slots[i] == null:
			slots[i] = {"id": id, "count": 1, "rune": rune, "dur": dur if dur >= 0 else int(ItemDB.get_item(id).get("durability", 0))}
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
	var inst := {"id": s["id"], "rune": str(s.get("rune", "")), "dur": int(s.get("dur", int(item.get("durability", 0))))}
	var old: Variant = equipment[slot_name]
	equipment[slot_name] = inst
	slots[i] = null if old == null else {"id": old["id"], "count": 1, "rune": str(old.get("rune", "")), "dur": old["dur"]}
	changed.emit()
	return true


## 장비를 벗어 가방에 넣는다. 가방이 가득 차면 false.
func unequip(slot_name: String) -> bool:
	var old: Variant = equipment.get(slot_name)
	if old == null:
		return false
	if not add_instance(old["id"], str(old.get("rune", "")), old["dur"]):
		return false
	equipment[slot_name] = null
	changed.emit()
	return true
