class_name FluidSacVfx
extends FxNode
## 물주머니 (파우스트 E.G.O) 연출. 사용자 제공 일러스트·각성 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  단테 뒤로 반투명한 붉은 물주머니가 부풀어 오른다 (콩팥 모양, 속에 검은 형체·떠오르는 거품, 출렁이는 테두리)
##  0.30  붉은 액체 줄기가 몸 둘레를 휘감아 돈다 (덩어리진 사슬 모양)
##  0.75  화면이 붉게 차오르며 주머니가 터진다 (흔들림·붉은 번쩍)
##  0.85  붉은 물방울이 사방으로 흩어져 떨어지고, 단테 둘레로 회복 빛 고리와 위로 오르는 붉은 방울이 남는다
##  (적을 치는 폭발은 넣지 않음: 사용자 지정 효과에 피해가 없다)

const RED := Color(0.9, 0.1, 0.12)
const RED_HI := Color(1.0, 0.45, 0.4)
const DARK := Color(0.15, 0.01, 0.03)
const T_COIL := 0.3
const T_BURST := 0.75
var facing := Vector2.RIGHT
var _bubbles: Array = []  ## [x, 시작 위상, 크기]
var _drops: Array = []    ## [각도, 속도, 크기]
var _rise: Array = []     ## [x, 시작, 속도]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> FluidSacVfx:
	var v := FluidSacVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 10:
		_bubbles.append([randf_range(-12.0, 12.0), randf(), randf_range(1.0, 2.5)])
	for i in 30:
		_drops.append([randf() * TAU, randf_range(40.0, 110.0), randf_range(1.5, 3.5)])
	for i in 12:
		_rise.append([randf_range(-14.0, 14.0), T_BURST + randf() * 0.6, randf_range(20.0, 40.0)])


## 주머니 중심 (단테 뒤 위쪽)
func _sac_c() -> Vector2:
	return Vector2(-facing.x * 10.0, -34.0)


func _sac_scale() -> float:
	if t < T_BURST:
		return Fx.ease_out(minf(1.0, t / 0.35)) * (1.0 + 0.06 * sin(t * 18.0))
	return (1.0 + (t - T_BURST) * 3.0) if t < T_BURST + 0.08 else 0.0


func _sac_pts(sc: float) -> PackedVector2Array:
	var c := _sac_c()
	var pts := PackedVector2Array()
	for i in 28:
		var ang := TAU * i / 28.0
		# 콩팥 모양: 한쪽이 오목
		var dent := 0.22 * maxf(0.0, cos(ang - PI * (0.0 if facing.x < 0.0 else 1.0)))
		var wob := 0.05 * sin(ang * 4.0 + t * 9.0)
		var rr := (1.0 - dent + wob)
		pts.append(c + Vector2(cos(ang) * 20.0 * rr, sin(ang) * 26.0 * rr) * sc)
	return pts


func _update(_delta: float) -> void:
	if t >= T_BURST and not _fired.has("burst"):
		_fired["burst"] = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 3.5)
		Gfx.flash(get_parent(), global_position + _sac_c(), RED, 1.6, 2.0, 0.4)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _sac_c(), 40.0, 0.014, 0.4)


func _draw_base() -> void:
	# 화면이 붉게 차오름
	var rq := (t - (T_BURST - 0.25)) / 0.7
	if rq > 0.0 and rq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.55, 0.02, 0.04, 0.45 * sin(PI * rq)))
	# 물주머니 몸통 (반투명 붉은 막 + 속의 검은 형체)
	var sc := _sac_scale()
	if sc > 0.0:
		var pts := _sac_pts(sc)
		draw_colored_polygon(pts, Color(RED, 0.55))
		var c := _sac_c()
		# 속의 검은 형체 (웅크린 실루엣)
		var body := PackedVector2Array([c + Vector2(-5, -10) * sc, c + Vector2(5, -10) * sc, c + Vector2(7, 2) * sc, c + Vector2(3, 12) * sc, c + Vector2(-4, 12) * sc, c + Vector2(-7, 2) * sc])
		draw_colored_polygon(body, Color(DARK, 0.75))
		draw_circle(c + Vector2(0, -14) * sc, 4.0 * sc, Color(DARK, 0.75))
		# 위로 떠오르는 거품
		for b: Array in _bubbles:
			var v := fmod(float(b[1]) + t * 0.8, 1.0)
			var p := c + Vector2(float(b[0]), 20.0 - v * 40.0) * sc
			draw_arc(p, float(b[2]) * sc, 0.0, TAU, 8, Color(RED_HI, 0.8 * (1.0 - v)), 1.0)
	# 흩어져 떨어지는 붉은 물방울
	for d: Array in _drops:
		var q := (t - T_BURST) / 0.9
		if q <= 0.0 or q >= 1.0:
			continue
		var dir := Vector2.RIGHT.rotated(float(d[0]))
		var p := _sac_c() + dir * float(d[1]) * Fx.ease_out(q) + Vector2(0, 80.0 * q * q)
		draw_circle(p, float(d[2]) * (1.0 - q * 0.5), Color(RED, 0.9 * (1.0 - q)))
	# 바닥에 고이는 붉은 물
	if t > T_BURST:
		var fq := clampf((t - T_BURST) / 0.4, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 1.5) / 0.5, 0.0, 1.0)
		Fx.ellipse(self, Vector2(0, 6), 26.0 * fq, Color(0.5, 0.02, 0.05, 0.5 * fade), 0.3)


func draw_glow(ci: CanvasItem) -> void:
	var sc := _sac_scale()
	var c := _sac_c()
	if sc > 0.0:
		var pts := _sac_pts(sc)
		pts.append(pts[0])
		ci.draw_polyline(pts, Color(RED_HI, 0.85), 1.5, true)
		Fx.glow(ci, c, 30.0 * sc, Color(RED, 0.35))
		Fx.glow(ci, c + Vector2(6, -10) * sc, 6.0 * sc, Color(1.0, 0.8, 0.75, 0.6))  # 막의 하이라이트
	# 몸을 휘감는 붉은 액체 줄기 (덩어리 사슬)
	var kq := (t - T_COIL) / 0.9
	if kq > 0.0 and kq < 1.0:
		var a := sin(PI * kq)
		for k in 14:
			var f := float(k) / 14.0
			var ang := t * 6.0 + f * TAU * 1.2
			var rr := 18.0 + 6.0 * sin(f * 9.0 + t * 4.0)
			var p := Vector2(cos(ang) * rr, -14.0 + sin(ang) * rr * 0.45 - f * 20.0 + kq * 10.0)
			Fx.glow(ci, p, 4.0 + 2.0 * sin(f * 7.0), Color(RED, 0.8 * a))
			ci.draw_circle(p, 1.8, Color(RED_HI, a))
	# 터질 때 붉은 빛
	var bq := (t - T_BURST) / 0.45
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		Fx.glow(ci, c, 60.0 * Fx.ease_out(bq), Color(RED, 0.6 * a))
		Fx.ring(ci, c, 10.0 + 50.0 * Fx.ease_out(bq), 3.0 * a, Color(RED_HI, a))
	# 회복 빛 고리 + 위로 오르는 붉은 방울
	var hq := (t - T_BURST - 0.1) / 1.0
	if hq > 0.0 and hq < 1.0:
		var a := sin(PI * hq)
		Fx.ring(ci, Vector2(0, 6), 14.0 + hq * 8.0, 2.0, Color(RED_HI, 0.8 * a), 0.3)
		Fx.glow(ci, Vector2(0, -14), 20.0, Color(1.0, 0.4, 0.4, 0.3 * a))
	for r: Array in _rise:
		var q := (t - float(r[1])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var p := Vector2(float(r[0]), 4.0 - float(r[2]) * q)
		ci.draw_circle(p, 1.5, Color(RED_HI, 1.0 - q))
		Fx.glow(ci, p, 4.0, Color(RED, 0.5 * (1.0 - q)))
