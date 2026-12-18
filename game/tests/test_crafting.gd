extends RefCounted
## 4단계 단위 테스트: 제작대 개편(구매·장비 합산·괴문자·월광석 내구도·수리), E.G.O 기프트, 거울 던전 진행.


func _check(errors: Array, cond: bool, msg: String) -> void:
	if not cond:
		errors.append(msg)


func test_buy_with_lunacy() -> Array:
	var e: Array = []
	var inv := Inventory.new(10)
	_check(e, Crafting.buy(inv, "x_club").begins_with("광기가 부족"), "광기 없으면 실패")
	inv.add("ahn", 100000)
	_check(e, Crafting.buy(inv, "x_club") == "X사 합금 몽둥이 구매 완료." and inv.count_of("ahn") == 80000, "몽둥이 20000")
	_check(e, Crafting.buy(inv, "k_ampoule_item").ends_with("구매 완료.") and inv.count_of("ahn") == 75000 and inv.count_of("k_ampoule_item") == 1, "K사 앰플 5000")
	_check(e, Crafting.buy(inv, "moonstone_low").ends_with("구매 완료.") and inv.count_of("ahn") == 72500, "하급 월광석 2500")
	_check(e, Crafting.buy(inv, "nope") == "팔지 않는 아이템입니다.", "없는 상품")
	var prices := {"k_ampoule_item": 5000, "moonstone_low": 2500, "moonstone_high": 50000, "h_pill": 35000, "j_veil": 60000, "n_can": 5000,
		"q_rune_atk": 10000, "q_rune_def": 10000, "r_suit": 5000, "s_brigandine": 40000, "t_golden": 40000, "x_club": 20000}
	for id: String in prices:
		_check(e, Crafting.price_of(id) == int(prices[id]) and Crafting.SHOP_ORDER.has(id), "가격 %s" % id)
	for id: String in ["bandage", "scrap_metal", "cloth_scrap", "rusty_knife", "workshop_dagger", "workshop_sword", "cloth_vest", "patched_coat"]:
		_check(e, not ItemDB.has_item(id), "기존 아이템 제거 %s" % id)
	return e


func test_equip_sum_and_rune() -> Array:
	var e: Array = []
	var inv := Inventory.new(10)
	inv.add_instance("x_club")
	inv.add_instance("s_brigandine")
	_check(e, Crafting.dealt_up(inv) == 0.0 and Crafting.taken_down(inv) == 0.0, "맨몸 0")
	_check(e, inv.equip_from(0) and is_equal_approx(Crafting.dealt_up(inv), 1.0), "몽둥이 +100%")
	_check(e, inv.equip_from(1) and is_equal_approx(Crafting.taken_down(inv), 0.4), "두정갑 -40%")
	inv.add("q_rune_def", 1)
	inv.add("q_rune_atk", 2)
	_check(e, Crafting.engrave(inv, "q_rune_def").contains("새겼습니다") and is_equal_approx(Crafting.taken_down(inv), 0.7), "방어 괴문자 → 방어구: -40% + -30% = -70%")
	_check(e, Crafting.engrave(inv, "q_rune_atk").contains("새겼습니다") and is_equal_approx(Crafting.dealt_up(inv), 1.7), "공격 괴문자 → 무기: +100% + +70%")
	_check(e, Crafting.engrave(inv, "q_rune_atk").contains("이미 괴문자"), "한 장비에 괴문자 하나")
	_check(e, inv.count_of("q_rune_atk") == 1, "실패하면 괴문자 안 씀")
	inv.unequip("weapon")
	_check(e, Crafting.dealt_up(inv) == 0.0, "벗으면 무기 효과 없음")
	var i := 0
	for k in inv.size:
		if inv.slots[k] != null and inv.slots[k]["id"] == "x_club":
			i = k
	_check(e, str(inv.slots[i].get("rune", "")) == "q_rune_atk", "새긴 괴문자는 그 장비에 남음 (가방)")
	inv.equip_from(i)
	_check(e, is_equal_approx(Crafting.dealt_up(inv), 1.7), "다시 끼면 괴문자 효과 그대로")
	var inv2 := Inventory.new(10)
	inv2.load_dict(JSON.parse_string(JSON.stringify(inv.to_dict())))
	_check(e, inv2.equipment["weapon"]["rune"] == "q_rune_atk" and inv2.equipment["armor"]["rune"] == "q_rune_def", "괴문자도 저장·불러오기 (JSON 왕복)")
	var inv3 := Inventory.new(10)
	inv3.load_dict({"size": 10, "slots": [{"id": "bandage", "count": 3}], "equipment": {"weapon": {"id": "workshop_dagger", "lv": 2, "dur": 40}, "armor": null}})
	_check(e, inv3.used_slots() == 0 and inv3.equipment["weapon"] == null, "예전 저장의 없어진 장비·붕대는 버림")
	return e


func test_moonstone_wear_and_repair() -> Array:
	var e: Array = []
	var inv := Inventory.new(10)
	inv.add_instance("moonstone_low")
	_check(e, inv.slots[0]["dur"] == 1000, "하급 월광석 내구도 1000")
	inv.equip_from(0)
	_check(e, is_equal_approx(Crafting.taken_down(inv), 0.25) and Crafting.sp_taken_down(inv) == 0.0, "하급: 받는 피해 -25%")
	_check(e, not Crafting.sp_wear(inv, 30) and inv.equipment["armor"]["dur"] == 970, "정신력 피해 30 → 내구도 -30")
	_check(e, Crafting.sp_wear(inv, 5000) and inv.equipment["armor"]["dur"] == 0 and Crafting.is_broken(inv.equipment["armor"]), "내구도 0 → 부서짐")
	_check(e, Crafting.taken_down(inv) == 0.0 and Crafting.describe(inv.equipment["armor"]).contains("부서짐"), "부서지면 효과 없음")
	inv.add("ahn", 999)
	_check(e, Crafting.repair(inv).begins_with("광기가 부족"), "수리비 모자람")
	inv.add("ahn", 1)
	_check(e, Crafting.repair_cost(inv.equipment["armor"]) == 1000 and Crafting.repair(inv).begins_with("장비를 모두 수리") and inv.equipment["armor"]["dur"] == 1000 and inv.count_of("ahn") == 0, "수리 (광기 1000)")
	_check(e, Crafting.repair(inv) == "수리할 장비가 없습니다.", "멀쩡하면 수리 안 함")
	var inv2 := Inventory.new(10)
	inv2.add_instance("moonstone_high")
	inv2.equip_from(0)
	_check(e, inv2.equipment["armor"]["dur"] == 10000 and is_equal_approx(Crafting.taken_down(inv2), 0.5) and is_equal_approx(Crafting.sp_taken_down(inv2), 0.5), "최고급: 내구도 10000, 받는 피해 -50%, 정신력 피해 -50%")
	var inv3 := Inventory.new(10)
	inv3.add_instance("r_suit")
	inv3.equip_from(0)
	_check(e, Crafting.repair_cost(inv3.equipment["armor"]) == 0 and not Crafting.sp_wear(inv3, 50) and is_equal_approx(Crafting.dealt_up(inv3), 0.1), "슈트는 내구도 없음, 가하는 +10%")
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
