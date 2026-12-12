class_name CardHand
extends RefCounted
## 전투 중 덱 → 손패 3칸 → 버린 더미. 덱이 비면 버린 카드를 섞어 다시 쓴다.

var draw_pile: Array = []
var discard: Array = []
var hand: Array = ["", "", ""]
var refill_t: Array = [0.0, 0.0, 0.0]
var light := Cards.LIGHT_START
var rng := RandomNumberGenerator.new()


func setup(deck: Dictionary, seed_value: int = -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	draw_pile.clear()
	discard.clear()
	for id: String in deck:
		for i in int(deck[id]):
			draw_pile.append(id)
	_shuffle(draw_pile)
	hand = ["", "", ""]
	refill_t = [0.0, 0.0, 0.0]
	light = Cards.LIGHT_START
	for i in Cards.HAND:
		hand[i] = _draw()


func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t: Variant = a[i]
		a[i] = a[j]
		a[j] = t


func _draw() -> String:
	if draw_pile.is_empty():
		draw_pile = discard.duplicate()
		discard.clear()
		_shuffle(draw_pile)
	if draw_pile.is_empty():
		return ""
	return str(draw_pile.pop_back())


func tick(delta: float) -> void:
	light = minf(Cards.LIGHT_MAX, light + Cards.LIGHT_REGEN * delta)
	for i in Cards.HAND:
		if hand[i] == "" and refill_t[i] > 0.0:
			refill_t[i] = maxf(0.0, refill_t[i] - delta)
			if refill_t[i] == 0.0:
				hand[i] = _draw()


func add_light(v: float) -> void:
	light = minf(Cards.LIGHT_MAX, light + v)


func can_play(i: int) -> bool:
	if i < 0 or i >= Cards.HAND or hand[i] == "":
		return false
	return light >= float(Cards.get_def(hand[i])["cost"])


## 칸 i 의 카드를 내고 id 를 돌려준다 (못 내면 "").
func play(i: int) -> String:
	if not can_play(i):
		return ""
	var id: String = hand[i]
	light -= float(Cards.get_def(id)["cost"])
	discard.append(id)
	hand[i] = ""
	refill_t[i] = Cards.REFILL_TIME
	return id


func pile_count() -> int:
	return draw_pile.size()
