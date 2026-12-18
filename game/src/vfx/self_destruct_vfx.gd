class_name SelfDestructVfx
extends FxNode
## 동랑 패시브 연출, 게임 오리지널.
##  자기 파괴 (heal = false): 몸에서 검붉은 균열이 사방으로 갈라지고 핏방울이 튀며 검은 연기가 피어오름, 붉은 번쩍임
##  자기 구제 (heal = true): 바깥에서 연녹색 빛 고리가 안으로 조여들고, 마른 잎 같은 빛 조각이 몸으로 모였다가 위로 떠오름

const BLOOD := Color(0.75, 0.05, 0.08)
const CRACK := Color(1.0, 0.25, 0.2)
const LEAF := Color(0.6, 0.95, 0.55)
const GOLD := Color(1.0, 0.9, 0.5)
var heal := false
var _cracks: Array = []  ## [각도, 길이, 꺾임]
var _drops: Array = []   ## [각도, 속도, 크기]
var _leaves: Array = []  ## [각도, 거리, 크기]


static func spawn(parent: Node, at: Vector2, is_heal: bool) -> SelfDestructVfx:
	var v := SelfDestructVfx.new()
	v.life = 0.85
	v.global_position = at
	v.heal = is_heal
	v.z_index = 21
	for i in 7:
		v._cracks.append([i * TAU / 7.0 + randf_range(-0.3, 0.3), randf_range(10.0, 18.0), randf_range(-0.6, 0.6)])
	for i in 12:
		v._drops.append([-PI * 0.5 + randf_range(-1.5, 1.5), randf_range(25.0, 60.0), randf_range(1.0, 2.2)])
	for i in 22:
		v._leaves.append([randf() * TAU, randf_range(26.0, 52.0), randf_range(1.2, 2.4)])
	parent.add_child(v)
	if Gfx.high:
		Gfx.flash(parent, at, LEAF if is_heal else CRACK, 0.9, 1.2, 0.2)
	return v


func _draw_base() -> void:
	if heal:
		return
	# 검붉은 균열 (꺾인 선, 밝은 테두리) + 검은 연기 + 핏방울
	var g := Fx.ease_out(minf(1.0, t / 0.12))
	var a := 1.0 - clampf((t - 0.35) / 0.35, 0.0, 1.0)
	for c: Array in _cracks:
		var d := Vector2.RIGHT.rotated(float(c[0]))
		var mid := d * float(c[1]) * 0.5 * g
		var end := mid + d.rotated(float(c[2])) * float(c[1]) * 0.5 * g
		draw_line(Vector2.ZERO, mid, Color(1.0, 0.6, 0.5, 0.7 * a), 2.6)
		draw_line(mid, end, Color(1.0, 0.6, 0.5, 0.7 * a), 2.0)
		draw_line(Vector2.ZERO, mid, Color(0.25, 0.0, 0.02, a), 1.6)
		draw_line(mid, end, Color(0.25, 0.0, 0.02, a), 1.0)
	for k in 3:
		var q := clampf((t - k * 0.06) / 0.6, 0.0, 1.0)
		if q > 0.0 and q < 1.0:
			draw_circle(Vector2((k - 1) * 6.0, -6.0 - 20.0 * q), 4.0 + 6.0 * q, Color(0.08, 0.04, 0.06, 0.5 * (1.0 - q)))
	var dq := clampf((t - 0.05) / 0.55, 0.0, 1.0)
	if dq > 0.0 and dq < 1.0:
		for s: Array in _drops:
			var d := Vector2(cos(float(s[0])), sin(float(s[0])))
			var p := d * float(s[1]) * Fx.ease_out(dq) + Vector2(0, 70.0 * dq * dq)
			draw_circle(p, float(s[2]) * (1.0 - dq * 0.4), Color(BLOOD, 1.0 - dq))


func draw_glow(ci: CanvasItem) -> void:
	if heal:
		# 안으로 조여드는 빛 고리 3겹 + 모여드는 잎 조각 → 몸을 감싸는 빛 기둥, 위로 떠오르는 잎과 반짝임
		var q := clampf(t / 0.35, 0.0, 1.0)
		var a := 1.0 - clampf((t - 0.45) / 0.35, 0.0, 1.0)
		var up := clampf((t - 0.3) / 0.5, 0.0, 1.0)
		for k in 3:
			var kq := clampf((t - k * 0.06) / 0.35, 0.0, 1.0)
			if kq < 1.0:
				var rr := (52.0 - k * 10.0) * (1.0 - Fx.ease_out(kq)) + 5.0
				Fx.ring(ci, Vector2(0, 0), rr, 2.6 - k * 0.6, Color(LEAF if k != 1 else GOLD, 0.9 * (1.0 - kq * 0.5)), 0.6)
		Fx.glow(ci, Vector2.ZERO, 10.0 + 18.0 * q, Color(LEAF, 0.7 * a))
		Fx.glow(ci, Vector2.ZERO, 6.0 + 8.0 * q, Color(GOLD, 0.8 * a))
		if t > 0.25:  # 빛 기둥
			var pa := a * clampf((t - 0.25) / 0.1, 0.0, 1.0)
			var w := 9.0 * (1.0 - up * 0.6)
			ci.draw_rect(Rect2(-w, -60.0 * Fx.ease_out(up) - 6.0, w * 2.0, 60.0 * Fx.ease_out(up) + 12.0), Color(LEAF, 0.22 * pa))
			ci.draw_rect(Rect2(-w * 0.4, -60.0 * Fx.ease_out(up) - 6.0, w * 0.8, 60.0 * Fx.ease_out(up) + 12.0), Color(GOLD, 0.35 * pa))
			Fx.ring(ci, Vector2(0, 4), 14.0 + 10.0 * up, 1.6 * pa, Color(LEAF, pa), 0.35)
		for l: Array in _leaves:
			var d := Vector2.RIGHT.rotated(float(l[0]))
			var r := float(l[1]) * (1.0 - Fx.ease_out(q))
			var sway := sin(t * 9.0 + float(l[0]) * 3.0) * 6.0 * up
			var p := d * r * (1.0 - up * 0.3) + Vector2(sway, -float(l[1]) * 1.6 * up)
			var c := LEAF.lerp(GOLD, float(l[2]) / 2.4)
			Fx.streak(ci, p, p + d.rotated(PI * 0.5) * float(l[2]) * 2.2, float(l[2]) * 0.8, Color(c, a))
			ci.draw_circle(p, float(l[2]) * 0.8, Color(c, a))
			if int(l[0] * 10.0) % 3 == 0 and t > 0.3:  # 반짝임
				var tw := 0.5 + 0.5 * sin(t * 30.0 + float(l[1]))
				Fx.glow(ci, p, 3.0 * tw, Color(1, 1, 0.85, a * tw))
		return
	var a := 1.0 - clampf((t - 0.2) / 0.3, 0.0, 1.0)
	Fx.glow(ci, Vector2.ZERO, 16.0, Color(CRACK, 0.6 * a))
	for c: Array in _cracks:
		var d := Vector2.RIGHT.rotated(float(c[0]))
		Fx.streak(ci, Vector2.ZERO, d * float(c[1]) * 0.5, 1.2 * a, Color(CRACK, a))
