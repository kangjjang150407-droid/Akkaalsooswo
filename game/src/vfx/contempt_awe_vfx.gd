class_name ContemptAweVfx
extends FxNode
## 경멸, 경외 연출 (료슈 E.G.O, 광역). 사용자 제공 일러스트·스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  둘레가 핏빛으로 어두워지고, 단테 앞에 금빛 칼날이 세로로 번쩍인다
##  0.10  들쭉날쭉한 금빛 불꽃 초승달이 납작한 고리로 둘레를 휩쓸고, 뒤에 세로로 선 금빛 고리
##  0.38  금빛 번개 같은 갈라진 불꽃 줄기들이 양옆으로 뻗어 나간다 (끝이 갈래로 찢어짐)
##  0.70  화면이 거의 까맣게 잠기고, 단테 자리에 붉은 세로 칼선 + 위쪽을 가로지르는 금빛 들쭉날쭉한 줄
##  0.95  색이 뒤집힌 섬광 두 번 (흰 바탕에 푸른 줄 → 흰 바탕에 검은 줄)
##  1.07  흩어져라: 반경 전체를 수십 줄의 붉은·주황 칼선이 엇갈려 긋고 금빛 불티가 튄다

const T_RING := 0.10
const T_BOLT := 0.38
const T_DARK := 0.70
const T_INV := 0.95
const T_SCATTER := 1.07
const GOLD := Color(1.0, 0.74, 0.12)
const GOLD_HI := Color(1.0, 0.95, 0.55)
const RED := Color(1.0, 0.16, 0.06)
const BLOOD := Color(0.6, 0.02, 0.03)
var radius := 120.0
var facing := Vector2.RIGHT
var _bolts: Array = []    ## [끝점 배열(들쭉날쭉), 굵기, 지연]
var _cuts: Array = []     ## 흩어지는 칼선 [중심, 각도, 길이, 굵기, 지연, 색]
var _inv_lines: Array = []  ## 반전 섬광 줄 [a, b, 굵기]
var _embers: Array = []
var _top := PackedVector2Array()  ## 위쪽을 가로지르는 금빛 줄
var _fired := 0


static func _jag(a: Vector2, b: Vector2, n: int, amp: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var d := b - a
	var perp := Vector2(-d.y, d.x).normalized()
	for i in n + 1:
		var u := float(i) / n
		var off := 0.0 if i == 0 or i == n else randf_range(-amp, amp)
		pts.append(a + d * u + perp * off)
	return pts


static func spawn(parent: Node, at: Vector2, r: float, dir: Vector2) -> ContemptAweVfx:
	var v := ContemptAweVfx.new()
	v.life = 1.9
	v.radius = r
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	for i in 9:  # 양옆으로 뻗는 갈라진 금빛 줄기
		var side := 1.0 if i % 3 != 2 else -1.0
		var ang := randf_range(-0.35, 0.25) + (0.0 if side > 0 else PI)
		var len := r * randf_range(0.9, 1.5)
		var a := Vector2(randf_range(-8, 8), randf_range(-14, 4))
		var b := a + Vector2.from_angle(ang) * len * Vector2(1, 0.6)
		var pts := _jag(a, b, 10, 5.0)
		var fork := _jag(pts[6], pts[6] + Vector2.from_angle(ang + randf_range(-0.6, 0.6)) * len * 0.35, 4, 3.0)
		v._bolts.append([pts, randf_range(2.0, 4.5), randf_range(0.0, 0.12), fork])
	for i in 34:  # 엇갈리는 칼선
		var c := Vector2(randf_range(-r, r), randf_range(-r * 0.45, r * 0.35))
		var col := RED if i % 3 != 0 else Color(1.0, 0.5, 0.08)
		v._cuts.append([c, randf() * PI, randf_range(r * 0.7, r * 1.6), randf_range(2.0, 6.0), randf_range(0.0, 0.18), col])
	for i in 12:
		var c := Vector2(randf_range(-r, r), randf_range(-r * 0.5, r * 0.4))
		var d := Vector2.from_angle(randf() * PI) * r * 1.4
		v._inv_lines.append([c - d, c + d, randf_range(3.0, 9.0)])
	for i in 40:
		v._embers.append([Vector2(randf_range(-r, r), randf_range(-r * 0.4, r * 0.3)), Vector2(randf_range(-40, 40), randf_range(-60, 10)), randf_range(0.4, 0.8), randf_range(1.0, 2.6)])
	v._top = _jag(Vector2(-r * 1.2, -r * 0.55), Vector2(r * 1.2, -r * 0.75), 14, 3.0)
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	if _fired == 0 and t >= T_RING:
		_fired = 1
		Gfx.flash(fx, global_position, GOLD, 1.2, radius / 45.0, 0.35)
	if _fired == 1 and t >= T_BOLT:
		_fired = 2
		Sparks.burst(fx, global_position, GOLD, 18, 120.0, 300.0, 0.4, Vector2.ZERO, PI, 1.4, Vector2(0, 40), 3.0)
	if _fired == 2 and t >= T_SCATTER:
		_fired = 3
		Gfx.flash(fx, global_position, RED, 1.8, radius / 30.0, 0.5)
		Shockwave.spawn(fx, global_position, radius, 0.022, 0.5)
		Sparks.burst(fx, global_position, GOLD_HI, 30, 80.0, 280.0, 0.6, Vector2.ZERO, PI, 1.6, Vector2(0, 60), 2.5)
		Sparks.burst(fx, global_position, BLOOD, 18, 60.0, 200.0, 0.6, Vector2.ZERO, PI, 1.8, Vector2(0, 220), 2.5)


## 화면 전체를 덮는 사각형 (카메라가 어디를 보든 가리도록 넉넉히)
func _screen(col: Color) -> void:
	draw_rect(Rect2(-700, -420, 1400, 840), col)


func _draw_base() -> void:
	# 핏빛으로 어두워지는 둘레 → 0.70 부터 거의 까맣게
	var tint := sin(clampf(t / 0.7, 0.0, 1.0) * PI * 0.5) * 0.35
	var dark := clampf((t - T_DARK) / 0.12, 0.0, 1.0) * (1.0 - clampf((t - T_INV) / 0.05, 0.0, 1.0))
	if t < T_INV:
		_screen(Color(0.25 * (1.0 - dark), 0.0, 0.01, tint + dark * 0.6))
	# 반전 섬광: 흰 바탕에 푸른 줄 → 흰 바탕에 검은 줄
	var inv := t - T_INV
	if inv >= 0.0 and inv < 0.12:
		var blue := inv < 0.06
		_screen(Color(0.92, 0.97, 1.0, 0.92) if blue else Color(0.97, 0.97, 0.97, 0.92))
		for l: Array in _inv_lines:
			draw_line(l[0], l[1], Color(0.1, 0.2, 0.95) if blue else Color(0.05, 0.05, 0.06), float(l[2]))
	# 흩어지는 칼선 뒤 핏빛 잔광
	var s := t - T_SCATTER
	if s > 0.0 and s < 0.8:
		_screen(Color(0.5, 0.05, 0.02, 0.35 * (1.0 - s / 0.8)))


func _jag_draw(ci: CanvasItem, pts: PackedVector2Array, n: int, w: float, col: Color, core: Color) -> void:
	for i in mini(n, pts.size() - 1):
		Fx.streak(ci, pts[i], pts[i + 1], w, col)
		Fx.streak(ci, pts[i], pts[i + 1], w * 0.35, core)


func draw_glow(ci: CanvasItem) -> void:
	var fl := 1.0 if facing.x >= 0.0 else -1.0
	# 0) 세로 금빛 칼날 번쩍임
	if t < 0.25:
		var a := 1.0 - t / 0.25
		Fx.streak(ci, Vector2(10 * fl, 10), Vector2(14 * fl, -46), 3.0, Color(GOLD_HI, a))
		Fx.glow(ci, Vector2(12 * fl, -20), 14.0, Color(GOLD, 0.7 * a))
	# 1) 납작한 금빛 초승달 고리 + 세로 고리
	var rf := t - T_RING
	if rf > 0.0 and rf < 0.55:
		var p := rf / 0.55
		var head := PI + TAU * 1.1 * Fx.ease_out(minf(1.0, p * 1.6), 2.0) * fl
		var fade := 1.0 - clampf((p - 0.5) / 0.5, 0.0, 1.0)
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 33:
			var u := float(k) / 32.0
			var ang := head - fl * PI * 1.5 * (1.0 - u)
			var rr := radius * 0.85 + sin(k * 1.7 + t * 30.0) * 3.0
			pts.append(Vector2(cos(ang) * rr, sin(ang) * rr * 0.42))
			ws.append(14.0 * pow(u, 1.3) + 0.5)
			cs.append(Color(GOLD, fade * u))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.glow(ci, pts[32], 16.0, Color(GOLD_HI, fade))
		var vr := 34.0
		var span := PI * 1.6 * Fx.ease_out(minf(1.0, p * 2.0), 2.0)
		var vp := Fx.arc_points(Vector2(-6 * fl, -30), vr, -PI * 0.5, -PI * 0.5 + span * fl, 24)
		var vw := PackedFloat32Array()
		var vc := PackedColorArray()
		for k in vp.size():
			var u := float(k) / (vp.size() - 1)
			vw.append(6.0 * u + 0.5)
			vc.append(Color(GOLD, fade * (0.3 + 0.7 * u)))
		Fx.ribbon(ci, vp, vw, vc)
	# 2) 갈라진 금빛 불꽃 줄기
	var bf := t - T_BOLT
	if bf > 0.0 and bf < 0.45:
		for b: Array in _bolts:
			var lt := bf - float(b[2])
			if lt <= 0.0:
				continue
			var p := clampf(lt / 0.33, 0.0, 1.0)
			var pts: PackedVector2Array = b[0]
			var shown := int(ceil((pts.size() - 1) * Fx.ease_out(minf(1.0, p * 3.0), 2.0)))
			var a := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
			_jag_draw(ci, pts, shown, float(b[1]) + 2.0, Color(GOLD, a), Color(GOLD_HI, a))
			if shown >= 7:
				_jag_draw(ci, b[3], 4, float(b[1]), Color(GOLD, a * 0.8), Color(GOLD_HI, a))
	# 3) 어둠 속 붉은 세로 칼선 + 위쪽 금빛 가로 줄
	var df := t - T_DARK
	if df > 0.08 and t < T_INV:
		var a := clampf((df - 0.08) / 0.06, 0.0, 1.0)
		Fx.streak(ci, Vector2(4 * fl, 14), Vector2(4 * fl, -70), 4.0, Color(RED, a))
		Fx.streak(ci, Vector2(4 * fl, 14), Vector2(4 * fl, -70), 1.2, Color(1, 0.7, 0.6, a))
		_jag_draw(ci, _top, int(14 * clampf((df - 0.1) / 0.1, 0.0, 1.0)), 3.0, Color(GOLD, a), Color(GOLD_HI, a))
	# 4) 흩어져라: 엇갈리는 칼선
	var s := t - T_SCATTER
	if s > 0.0 and s < 0.75:
		for c: Array in _cuts:
			var lt := s - float(c[4])
			if lt <= 0.0:
				continue
			var p := clampf(lt / 0.5, 0.0, 1.0)
			var d := Vector2.from_angle(float(c[1])) * Vector2(1, 0.6)
			var half := float(c[2]) * 0.5 * Fx.ease_out(minf(1.0, p * 4.0), 2.0)
			var a := 1.0 - clampf((p - 0.35) / 0.65, 0.0, 1.0)
			var cc: Vector2 = c[0]
			Fx.streak(ci, cc - d * half, cc + d * half, float(c[3]), Color(c[5], a))
			Fx.streak(ci, cc - d * half * 0.8, cc + d * half * 0.8, float(c[3]) * 0.3, Color(1.0, 0.85, 0.6, a))
		Fx.glow(ci, Vector2.ZERO, 30.0 + 40.0 * s, Color(GOLD_HI, 0.8 * (1.0 - s / 0.75)))
		for e: Array in _embers:
			var lt := s
			if lt > float(e[2]) + 0.3:
				continue
			var p := lt / (float(e[2]) + 0.3)
			Fx.glow(ci, (e[0] as Vector2) + (e[1] as Vector2) * lt, float(e[3]) * 2.0, Color(GOLD, 1.0 - p))
