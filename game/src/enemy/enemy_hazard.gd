class_name EnemyHazard
extends Node2D
## 적 범위 공격: 예고(바닥 붉은 표시) → 발동 순간 범위 안이면 피해.
## kind: ring(충격파, 중심 원) / circle(바닥에서 솟구치는 덩굴) / line(일직선 꿰뚫기)

var kind := "circle"
var radius := 16.0
var dir := Vector2.RIGHT
var length := 100.0
var width := 10.0
var telegraph := 0.8
var damage := 10
var color := Color("#ff4a3a")
var owner_ref: WeakRef
var hit_method := ""  ## 비우지 않으면 주인의 이 함수로 맞힘을 처리 (예: 크로머의 섭취)
var fx_kind := ""  ## 발동 연출 (비우면 kind 로 정함: ring→ring, line→line, circle→erupt)

var _t := 0.0
var _fired := false
var _after := 0.0


static func spawn(parent: Node, owner_enemy: Node, k: String, pos: Vector2, dmg: int, tele: float) -> EnemyHazard:
	var h := EnemyHazard.new()
	h.kind = k
	h.position = pos
	h.damage = dmg
	h.telegraph = tele
	h.owner_ref = weakref(owner_enemy)
	parent.add_child(h)
	return h


func _physics_process(delta: float) -> void:
	if _fired:
		_after -= delta
		if _after <= 0.0:
			queue_free()
		queue_redraw()
		return
	_t += delta
	if _t >= telegraph:
		_fire()
	queue_redraw()


func _owner_alive() -> bool:
	var o: Object = owner_ref.get_ref() if owner_ref else null
	return o != null and o.has_method("is_alive") and o.is_alive()


func covers(p: Vector2) -> bool:
	var local := p - global_position
	match kind:
		"line":
			var along := local.dot(dir)
			var side := absf(local.dot(Vector2(-dir.y, dir.x)))
			return along >= 0.0 and along <= length and side <= width * 0.5 + 3.0
		_:
			return local.length() <= radius + 3.0


func _fire() -> void:
	_fired = true
	_after = 0.22
	if not _owner_alive():  # 주인이 먼저 죽으면 불발
		queue_free()
		return
	var fk: String = fx_kind if fx_kind != "" else str({"ring": "ring", "line": "line"}.get(kind, "erupt"))
	if fk == "g_vortex":  # 노쇠한 G사 부장: 검은 소용돌이 + 금빛 가시 고리 (영상 흐름 참고)
		GManagerVortexVfx.spawn(get_parent(), global_position, radius)
	elif fk == "wither":  # 마름: 갈색 반원 붓질 + 솟구치는 검은 판자 (영상 흐름 참고)
		var o: Object = owner_ref.get_ref()
		var dd := (global_position - (o as Node2D).global_position) if o is Node2D else Vector2.RIGHT
		DongrangVfx.spawn(get_parent(), "wither", global_position, dd, radius)
	else:
		EnemyAttackVfx.hazard(get_parent(), fk, global_position, color, radius, dir, length)
	var target := get_tree().get_first_node_in_group("player") as Node2D
	if target and target.get("alive") == true and covers(target.global_position):
		var o: Object = owner_ref.get_ref()
		if hit_method != "":
			o.call(hit_method, target)
		else:
			o.deal_damage(target, damage)


func _draw() -> void:
	var k := clampf(_t / maxf(0.01, telegraph), 0.0, 1.0)
	if _fired:
		var a := clampf(_after / 0.22, 0.0, 1.0)
		var c := Color(color.r, color.g, color.b, 0.75 * a)
		match kind:
			"line":
				draw_line(Vector2.ZERO, dir * length, c.lightened(0.3), width)
			"ring":
				draw_arc(Vector2.ZERO, radius * (1.0 - a * 0.25), 0, TAU, 40, c.lightened(0.3), 4.0)
			_:
				draw_circle(Vector2.ZERO, radius, c)
				for i in 5:  # 솟구친 덩굴 가시
					var ang := TAU * i / 5.0 + 0.4
					draw_line(Vector2.RIGHT.rotated(ang) * radius * 0.3, Vector2.RIGHT.rotated(ang) * radius * 0.2 + Vector2(0, -radius * 1.2), Color("#2a2420", a), 2.0)
		return
	if fx_kind == "syringe":  # 던진 주사: 예고 끝 0.3초 동안 드론 쪽에서 포물선으로 날아와, 꽂히는 순간 판정
		var fly := 1.0 - clampf((telegraph - _t) / 0.3, 0.0, 1.0)
		if fly > 0.0:
			var from := dir * length
			var q := from.lerp(Vector2.ZERO, fly) + Vector2(0, -sin(fly * PI) * 22.0)
			var tang := (-from).normalized()
			draw_line(q - tang * 7.0, q, Color("#d8f0e8"), 3.0)
			draw_line(q - tang * 6.0, q - tang * 1.0, color, 1.6)
			draw_line(q, q + tang * 3.0, Color.WHITE, 1.0)
	var fill := Color(color.r, color.g, color.b, 0.12 + 0.18 * k)
	var edge := Color(color.r, color.g, color.b, 0.5 + 0.4 * k)
	match kind:
		"line":
			var perp := Vector2(-dir.y, dir.x) * width * 0.5
			draw_colored_polygon(PackedVector2Array([perp, dir * length + perp, dir * length - perp, -perp]), fill)
			draw_line(perp, dir * length + perp, edge, 1.0)
			draw_line(-perp, dir * length - perp, edge, 1.0)
			draw_line(Vector2.ZERO, dir * length * k, edge, 2.0)
		_:
			draw_circle(Vector2.ZERO, radius, fill)
			draw_arc(Vector2.ZERO, radius, 0, TAU, 32, edge, 1.0)
			draw_arc(Vector2.ZERO, radius * k, 0, TAU, 32, edge, 1.5)
