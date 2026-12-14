class_name SlashVfx
extends FxNode
## 공격 궤적 (고퀄리티 발광, 게임 오리지널).
## - 참격: 머리가 굵고 꼬리가 가늘어지는 초승달 빛 띠 + 넓은 잔광 + 끝의 섬광, 휘두른 방향으로 불꽃이 튄다.
## - 관통(thrust): 앞으로 뻗는 빛줄기 + 흰 심 + 양옆 속도선 + 끝 섬광.
## - 충격(impact): 퍼지는 부드러운 충격파 고리 + 가운데 섬광 + 방사 빛줄기.

var direction := Vector2.RIGHT
var radius := 22.0
var arc_deg := 150.0
var color := Color(1, 0.92, 0.85)
var thrust := false
var impact := false


static func spawn(parent: Node, pos: Vector2, dir: Vector2, tint: Color, rad: float = 22.0) -> SlashVfx:
	var v := SlashVfx.new()
	v.life = 0.22
	v.position = pos
	v.direction = dir.normalized() if dir.length() > 0.001 else Vector2.RIGHT
	v.color = tint
	v.radius = rad
	v.z_index = 20
	parent.add_child(v)
	return v


## 타격 충격파 (둔기·주먹).
static func spawn_impact(parent: Node, pos: Vector2, dir: Vector2, tint: Color, rad: float = 12.0) -> SlashVfx:
	var v := spawn(parent, pos, dir, tint, rad)
	v.impact = true
	v.life = 0.24
	Sparks.burst(parent, pos, tint, 8, 60.0, 160.0, 0.3, Vector2.ZERO, PI, 1.4, Vector2(0, 140), 5.0)
	return v


## 찌르기 궤적 (관통).
static func spawn_thrust(parent: Node, pos: Vector2, dir: Vector2, tint: Color, length: float = 34.0) -> SlashVfx:
	var v := spawn(parent, pos, dir, tint, length)
	v.thrust = true
	Sparks.burst(parent, pos + v.direction * length, tint, 5, 70.0, 150.0, 0.25, v.direction, 0.5, 1.2, Vector2.ZERO, 6.0)
	return v


func _ready() -> void:
	super._ready()
	if not thrust and not impact:  # 휘두른 끝에서 불꽃이 튄다
		var end := direction.rotated(deg_to_rad(arc_deg) * 0.5)
		Sparks.burst(get_parent(), position + end * radius, color, 5, 60.0, 140.0, 0.28, end.orthogonal(), 0.7, 1.2, Vector2(0, 100), 5.0)


func draw_glow(ci: CanvasItem) -> void:
	var p := clampf(t / life, 0.0, 1.0)
	if thrust:
		_draw_thrust(ci, p)
	elif impact:
		_draw_impact(ci, p)
	else:
		_draw_arc(ci, p)


func _draw_arc(ci: CanvasItem, p: float) -> void:
	var base := direction.angle()
	var half := deg_to_rad(arc_deg) * 0.5
	var head := lerpf(-half, half, Fx.ease_out(p * 2.0, 2.0))
	var tail := lerpf(-half, half, clampf(p * 2.0 - 0.7, 0.0, 1.0))
	if head - tail < 0.03:
		return
	var fade := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
	var n := 20
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var wide := PackedFloat32Array()
	var cs := PackedColorArray()
	var cw := PackedColorArray()
	var hot := color.lerp(Color.WHITE, 0.6)
	for i in n + 1:
		var k := float(i) / n  # 0 꼬리 → 1 머리
		pts.append(Vector2.from_angle(base + lerpf(tail, head, k)) * radius)
		var w := radius * 0.45 * pow(k, 0.8)
		ws.append(w)
		wide.append(w * 2.6)
		cs.append(Color(color.lerp(hot, k), fade * (0.25 + 0.75 * k)))
		cw.append(Color(color, 0.28 * fade * k))
	Fx.ribbon(ci, pts, wide, cw)   # 넓은 잔광
	Fx.ribbon(ci, pts, ws, cs)     # 본 궤적
	var inner := PackedVector2Array()
	var iw := PackedFloat32Array()
	var ic := PackedColorArray()
	for i in n + 1:  # 흰 심 (안쪽으로 살짝)
		var k := float(i) / n
		inner.append(pts[i] * 0.96)
		iw.append(radius * 0.12 * pow(k, 0.8))
		ic.append(Color(1, 1, 1, fade * k))
	Fx.ribbon(ci, inner, iw, ic)
	Fx.glow(ci, pts[n], radius * 0.55, Color(hot, 0.9 * fade))


func _draw_thrust(ci: CanvasItem, p: float) -> void:
	var head := radius * Fx.ease_out(p * 2.6, 2.0)
	var tail := radius * clampf(p * 2.0 - 0.5, 0.0, 1.0)
	var fade := 1.0 - clampf((p - 0.35) / 0.65, 0.0, 1.0)
	var side := direction.orthogonal()
	Fx.streak(ci, direction * (tail - 6.0), direction * (head + 8.0), 12.0, Color(color, 0.55 * fade))
	Fx.streak(ci, direction * tail, direction * (head + 5.0), 3.5, Color(1, 1, 1, fade))
	for s: float in [-1.0, 1.0]:
		Fx.streak(ci, direction * tail * 0.6 + side * 6.0 * s, direction * head * 0.85 + side * 4.0 * s, 1.6, Color(color, 0.6 * fade))
	Fx.glow(ci, direction * head, 11.0, Color(color.lerp(Color.WHITE, 0.5), fade))


func _draw_impact(ci: CanvasItem, p: float) -> void:
	var e := Fx.ease_out(p, 3.0)
	var r := radius * (0.3 + 1.1 * e)
	var fade := 1.0 - p
	Fx.glow(ci, Vector2.ZERO, radius * 1.2 * (1.0 - p) + 3.0, Color(color.lerp(Color.WHITE, 0.5), fade))
	Fx.ring(ci, Vector2.ZERO, r, 7.0 * (1.0 - e) + 1.5, Color(color, fade), 1.0, 0.0, 36)
	for k in 8:
		var d := Vector2.from_angle(direction.angle() + (k - 3.5) * 0.45)
		Fx.streak(ci, d * r * 0.7, d * (r + 8.0 * (1.0 - p)), 2.0, Color(1, 1, 1, fade * 0.8))
