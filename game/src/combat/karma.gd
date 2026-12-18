class_name Karma
extends RefCounted
## 업보 (사용자 지정: 환상체 '나는 비워내느니' 전투에서만).
## 수치당 받는 피해량 +1%, 108이 되는 즉시 사망 (사용자 확인: 턴이 없으므로 즉시).
## 순환하는 업보: 모든 캐릭터는 공격 적중 시 자신의 업보를 10씩 공격 대상에게 옮긴다 (사용자 확인: 때린 쪽 업보가 줄고 맞은 쪽이 얻음).
## 나는 비워내느니의 아군이 살아 있는 동안에는 나는 비워내느니에게 업보가 옮겨지지 않는다.

const STEP := 10
const DEATH := 108
const DMG_PER := 0.01
const COLOR := Color("#ff2a3a")
const BOSS_KEY := "red_buddha"


## 지금 업보 전투인가 (나는 비워내느니가 살아 있음)
static func boss(tree: SceneTree) -> Enemy:
	if tree == null:
		return null
	for e: Node in tree.get_nodes_in_group("enemies"):
		if e is Enemy and (e as Enemy).key == BOSS_KEY and (e as Enemy).is_alive():
			return e
	return null


## 나는 비워내느니의 아군(함께 나온 적)이 살아 있는가
static func allies_alive(tree: SceneTree, b: Enemy) -> bool:
	for e: Node in tree.get_nodes_in_group("enemies"):
		if e is Enemy and e != b and (e as Enemy).is_alive():
			return true
	return false


## 순환하는 업보: attacker 가 target 을 맞혔을 때. 옮긴 양을 돌려준다.
static func transfer(tree: SceneTree, attacker: Node, target: Node) -> int:
	if attacker == null or target == null or attacker == target:
		return 0
	var b := boss(tree)
	if b == null:
		return 0
	if target == b and allies_alive(tree, b):
		return 0
	var have := int(attacker.get("karma"))
	var amt := mini(STEP, have)
	if amt <= 0:
		return 0
	attacker.set("karma", have - amt)
	if attacker is CanvasItem:
		(attacker as CanvasItem).queue_redraw()
	target.call("add_karma", amt)
	return amt
