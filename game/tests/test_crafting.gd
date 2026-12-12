extends RefCounted
## 4단계 단위 테스트: 장비(장착·내구도·저장), 제작대(제작·강화·수리), E.G.O 기프트, 거울 던전 진행.


func _check(errors: Array, cond: bool, msg: String) -> void:
	if not cond:
		errors.append(msg)


func test_craft_needs_materials_and_tier() -> Array:
	var e: Array = []
	var inv := Inventory.new(10)
	_check(e, Crafting.craft(inv, "workshop_dagger", 1).begins_with("재료가 부족"), "재료 없으면 실패")
	inv.add("scrap_metal", 10)
	inv.add("ahn", 200)
	_check(e, Crafting.craft(inv, "workshop_dagger", 1) == "공방 단검 제작 완료.", "단검 제작")
	_check(e, inv.count_of("scrap_metal") == 6 and inv.count_of("ahn") == 170, "재료 소모 (고철 %d, 안 %d)" % [inv.count_of("scrap_metal"), inv.count_of("ahn")])
	_check(e, inv.count_of("workshop_dagger") == 1, "가방에 들어감")
	_check(e, Crafting.craft(inv, "workshop_sword", 1) == "아직 만들 수 없는 장비입니다.", "2단계 레시피는 잠김")
	return e


func test_equip_wear_and_bonus() -> Array:
	var e: Array = []
	var inv := Inventory.new(10)
	inv.add_instance("workshop_dagger")
	inv.add_instance("cloth_vest")
	_check(e, Crafting.attack_bonus(inv) == 0, "맨손 보너스 0")
	_check(e, inv.equip_from(0) and Crafting.attack_bonus(inv) == 3, "단검 장착 → 공격 +3")
	_check(e, inv.slots[0] == null, "장착하면 가방 칸이 빔")
	_check(e, inv.equip_from(1) and Crafting.defense_bonus(inv) == 2, "조끼 장착 → 방어 +2")
	inv.add_instance("rusty_knife")
	var i := 0
	for k in inv.size:
		if inv.slots[k] != null and inv.slots[k]["id"] == "rusty_knife":
			i = k
	inv.equip_from(i)
	_check(e, inv.equipment["weapon"]["id"] == "rusty_knife" and inv.count_of("workshop_dagger") == 1, "바꿔 끼면 이전 장비는 가방으로")
	inv.equipment["weapon"]["dur"] = 1
	_check(e, Crafting.wear(inv, "weapon") and Crafting.attack_bonus(inv) == 0, "내구도 0 → 부서져 보너스 없음")
	_check(e, Crafting.describe(inv.equipment["weapon"]).contains("부서짐"), "부서짐 표시")
	var d := inv.to_dict()
	var inv2 := Inventory.new(10)
	inv2.load_dict(JSON.parse_string(JSON.stringify(d)))
	_check(e, inv2.equipment["armor"]["id"] == "cloth_vest" and inv2.equipment["weapon"]["dur"] == 0, "장비도 저장·불러오기 (JSON 왕복)")
	return e


func test_upgrade_and_repair() -> Array:
	var e: Array = []
	var inv := Inventory.new(10)
	inv.add_instance("workshop_dagger")
	inv.equip_from(0)
	inv.add("scrap_metal", 2)
	inv.add("ahn", 100)
	_check(e, Crafting.upgrade(inv, "weapon").ends_with("강화 성공."), "강화 +1")
	_check(e, Crafting.attack_bonus(inv) == 4 and inv.count_of("scrap_metal") == 0 and inv.count_of("ahn") == 80, "강화 수치·비용")
	_check(e, Crafting.upgrade(inv, "weapon").begins_with("재료가 부족"), "재료 없으면 강화 실패")
	inv.equipment["weapon"]["lv"] = Crafting.MAX_LEVEL
	_check(e, Crafting.upgrade(inv, "weapon").begins_with("이미 최대"), "최대 강화")
	inv.equipment["weapon"]["dur"] = 50
	_check(e, Crafting.repair_cost(inv.equipment["weapon"]) == 30, "수리비 = 모자란 내구도 × 1안")
	_check(e, Crafting.repair(inv).begins_with("장비를 모두 수리") and inv.equipment["weapon"]["dur"] == 80 and inv.count_of("ahn") == 50, "수리")
	_check(e, Crafting.repair(inv) == "수리할 장비가 없습니다.", "멀쩡하면 수리 안 함")
	return e


func test_gifts() -> Array:
	var e: Array = []
	var owned := ["sharp_spring", "thick_coat"]
	_check(e, is_equal_approx(Gifts.total(owned, "atk_mult"), 0.15) and is_equal_approx(Gifts.total(owned, "taken_mult"), -0.15), "기프트 효과 합")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var p := Gifts.pick(owned, 3, rng)
	_check(e, p.size() == 3 and not p.has("sharp_spring") and not p.has("thick_coat"), "이미 가진 기프트는 다시 안 나옴 %s" % [p])
	_check(e, Gifts.name_of("wishing_power") == "소망력" and is_equal_approx(Gifts.total(["wishing_power"], "atk_mult"), 0.03), "소망력: 적중 피해 +3%")
	_check(e, is_equal_approx(Gifts.total(["wishing_power", "sharp_spring"], "atk_mult"), 0.18), "소망력 + 날 선 태엽 = +18%")
	var icon := PlaceholderArt.gift_icon("wishing_power")
	_check(e, icon != null and icon.get_width() == 12, "소망력 문신 아이콘")
	return e


func test_dungeon_progress() -> Array:
	var e: Array = []
	var d := MirrorDungeon.new(42)
	var rooms := 0
	var finished := false
	var saw_boss := 0
	for guard in 40:
		_check(e, d.choices.size() >= 1 and d.choices.size() <= 3, "갈림길 1~3개")
		if d.is_boss_next():
			_check(e, d.choices == ["boss"], "층 마지막은 보스 방")
		else:
			_check(e, d.choices.has("combat") and d.choices.size() >= 2, "보스 전에는 전투 포함 2~3갈래 %s" % [d.choices])
		var r: String = d.choices[0]
		if r == "boss":
			saw_boss += 1
		_check(e, d.enter(r), "방 들어가기")
		if r in ["combat", "elite", "boss"]:
			var f := d.fight_def(r)
			var n := 0
			for row: Array in f["enemies"]:
				n += int(row[1])
				_check(e, EnemyDB.DEFS.has(row[0]), "없는 적 %s" % row[0])
			_check(e, n >= 1, "전투 방에 적이 있음")
		rooms += 1
		if d.finish_room():
			finished = true
			break
	_check(e, finished and rooms == MirrorDungeon.FLOORS * MirrorDungeon.STEPS and saw_boss == MirrorDungeon.FLOORS, "3층 × 5방 뒤 끝 (방 %d, 보스 %d)" % [rooms, saw_boss])
	_check(e, not d.enter("nope"), "없는 방은 못 고름")
	return e
