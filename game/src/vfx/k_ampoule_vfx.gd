class_name KAmpouleVfx
extends FxNode
## K사 앰플을 얻을 때 연출 (게임 오리지널): 몸 옆에 초록 약물이 든 앰플이 떠올라 목덜미에 꽂히고,
## 초록 빛이 몸을 타고 퍼진다. 수치 4 이상(과다 투여)이면 초록 빛이 거칠게 부풀고 화면이 초록으로 번쩍인다.

const GREEN := Color(0.48, 1.0, 0.3)
const LIME := Color(0.8, 1.0, 0.5)
var host: Node2D
var overdose := false
var _sparks: Array = []


static func spawn(parent: Node, who: Node2D, od: bool) -> KAmpouleVfx:
	var v := KAmpouleVfx.new()
	v.host = who
	v.overdose = od
	v.life = 1.4 if od else 0.9
	v.global_position = who.global_position
	v.z_index = 23
	for i in (24 if od else 10):
		v._sparks.append([randf() * TAU, randf_range(10.0, 30.0 if not od else 60.0), randf_range(1.0, 3.0)])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	if is_instance_valid(host):
		global_position = host.global_position
	if t >= 0.3 and not has_meta("in"):
		set_meta("in", true)
		Gfx.flash(get_parent(), global_position + Vector2(0, -16), GREEN, 1.4 if overdose else 0.7, 1.4, 0.25)
		if overdose:
			var cam := get_viewport().get_camera_2d() if get_viewport() else null
			if cam and cam.has_method("shake"):
				cam.call("shake", 4.0)


func _draw_base() -> void:
	if overdose:
		var q := (t - 0.3) / 1.0
		if q > 0.0 and q < 1.0:
			draw_rect(Rect2(-420, -260, 840, 520), Color(0.2, 0.6, 0.1, 0.3 * sin(PI * q)))
	# 앰플 (유리관 + 초록 약물) 이 떠올라 목덜미로 꽂힌다
	var aq := t / 0.3
	if aq < 1.2:
		var p := Vector2(10, -34).lerp(Vector2(3, -22), clampf(aq, 0.0, 1.0))
		var a := 1.0 - clampf((aq - 1.0) / 0.2, 0.0, 1.0)
		draw_rect(Rect2(p + Vector2(-1.5, -5), Vector2(3, 7)), Color(0.85, 0.95, 0.9, 0.7 * a))
		draw_rect(Rect2(p + Vector2(-1, -2), Vector2(2, 4)), Color(GREEN, a))
		draw_line(p + Vector2(0, 2), p + Vector2(-1, 5), Color(0.9, 0.9, 0.9, a), 1.0)


func draw_glow(ci: CanvasItem) -> void:
	var q := (t - 0.3) / (life - 0.3)
	if q <= 0.0 or q >= 1.0:
		return
	var a := 1.0 - q
	var big := 2.0 if overdose else 1.0
	Fx.glow(ci, Vector2(0, -14), (10.0 + 10.0 * q) * big, Color(GREEN, 0.6 * a))
	Fx.ring(ci, Vector2(0, -14), (6.0 + 16.0 * q) * big, 1.5 * a, Color(LIME, a), 0.8)
	for k in 3:  # 몸을 타고 퍼지는 초록 맥
		var y := -22.0 + k * 7.0
		ci.draw_line(Vector2(-5, y + q * 6.0), Vector2(5, y + 2.0 + q * 6.0), Color(GREEN, a), 1.0)
	for s: Array in _sparks:
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var p := Vector2(0, -14) + d * float(s[1]) * Fx.ease_out(q)
		Fx.streak(ci, p, p - d * float(s[2]) * big, 1.0, Color(GREEN, a))
