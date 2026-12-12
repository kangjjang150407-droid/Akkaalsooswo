extends RefCounted
## Inventory 단위 테스트. 각 test_ 함수는 실패 메시지 배열을 돌려준다(비어 있으면 통과).


func _check(errors: Array, cond: bool, msg: String) -> void:
	if not cond:
		errors.append(msg)


func test_add_stacks_into_existing_slot() -> Array:
	var e: Array = []
	var inv := Inventory.new(5)
	_check(e, inv.add("scrap_metal", 10) == 0, "10개 넣기 실패")
	_check(e, inv.add("scrap_metal", 5) == 0, "5개 추가 실패")
	_check(e, inv.used_slots() == 1, "같은 아이템은 한 칸에 쌓여야 함 (used=%d)" % inv.used_slots())
	_check(e, inv.count_of("scrap_metal") == 15, "총 개수 15여야 함")
	return e


func test_overflow_returns_leftover() -> Array:
	var e: Array = []
	var inv := Inventory.new(2)
	# rusty_knife 는 stack 1 → 2칸이면 2개까지만
	var left := inv.add("rusty_knife", 3)
	_check(e, left == 1, "남은 개수 1이어야 함 (left=%d)" % left)
	_check(e, inv.used_slots() == 2, "2칸이 차야 함")
	return e


func test_stack_limit_splits_slots() -> Array:
	var e: Array = []
	var inv := Inventory.new(5)
	inv.add("bandage", 25)  # stack 10 → 10, 10, 5
	_check(e, inv.used_slots() == 3, "붕대 25개는 3칸 (used=%d)" % inv.used_slots())
	_check(e, inv.count_of("bandage") == 25, "붕대 총 25개")
	return e


func test_unknown_item_rejected() -> Array:
	var e: Array = []
	var inv := Inventory.new(5)
	_check(e, inv.add("no_such_item", 3) == 3, "없는 아이템은 거절해야 함")
	_check(e, inv.used_slots() == 0, "칸이 비어 있어야 함")
	return e


func test_remove() -> Array:
	var e: Array = []
	var inv := Inventory.new(5)
	inv.add("bandage", 12)
	_check(e, not inv.remove("bandage", 13), "부족하면 빼지 않아야 함")
	_check(e, inv.count_of("bandage") == 12, "실패한 제거 후 개수 유지")
	_check(e, inv.remove("bandage", 11), "11개 제거 성공해야 함")
	_check(e, inv.count_of("bandage") == 1, "1개 남아야 함")
	_check(e, inv.used_slots() == 1, "빈 칸은 정리되어야 함")
	return e


func test_move_swap_and_merge() -> Array:
	var e: Array = []
	var inv := Inventory.new(4)
	inv.add("scrap_metal", 5)  # 0
	inv.add("cloth_scrap", 2)  # 1
	inv.move(0, 1)
	_check(e, inv.slots[0]["id"] == "cloth_scrap" and inv.slots[1]["id"] == "scrap_metal", "다른 아이템은 맞바꿔야 함")
	inv.slots[3] = {"id": "scrap_metal", "count": 4}
	inv.move(3, 1)
	_check(e, inv.slots[3] == null and inv.slots[1]["count"] == 9, "같은 아이템은 합쳐야 함")
	return e


func test_save_roundtrip() -> Array:
	var e: Array = []
	var inv := Inventory.new(4)
	inv.add("ahn", 120)
	var d := inv.to_dict()
	var inv2 := Inventory.new(1)
	inv2.load_dict(d)
	_check(e, inv2.size == 4 and inv2.count_of("ahn") == 120, "저장 후 불러오기 결과가 같아야 함")
	return e
