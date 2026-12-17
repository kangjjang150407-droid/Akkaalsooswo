class_name WFieldDome
extends FxNode
## 충전 역장 (차원의 틈 W사 3등급 정리 요원 이상) 보호막 돔. 사용자 지정: '약간 보호막 같은 불투명한 돔'.
## 단테에게 붙어 다니며, 생김새·움직임은 게임 오리지널:
##  - 반쯤 비치는 푸른 돔 (위로 갈수록 옅음) + 위도·경도 격자선 + 위로 훑어 올라가는 주사선
##  - 바닥 테 고리, 테두리 발광, 떠다니는 청록 픽셀 조각, 이따금 표면을 타는 작은 전류
##  - 얻을 때: 아래에서 위로 차오르며 번쩍 / 맞을 때: 하얗게 번쩍이며 물결 / 끝날 때: 깨진 조각으로 흩어짐
##  - 역장 수치·남은 보호막이 적을수록 옅어지고, 끝나기 5초 전부터 깜빡인다

const BLUE := Color(0.16, 0.4, 0.95)
const CYAN := Color(0.45, 0.9, 1.0)
const DEEP := Color(0.05, 0.12, 0.35)
const RX := 26.0
const RY := 46.0
const BASE_Y := 5.0
var _rise := 0.0       ## 차오름 (0 → 1)
var _hit := 0.0        ## 맞았을 때 번쩍임
var _pulse := 0.0      ## 얻었을 때 번쩍임
var _vanish := -1.0    ## 사라지는 중이면 0 → 1
var _ripple_at := Vector2.ZERO
var _bits: Array = []  ## 떠다니는 조각 [각도, 높이 비율, 속도]
var _shards: Array = []  ## 깨질 때 조각 [위치, 속도, 크기, 회전]
var _arc_t := 0.0
var _arc_pts := PackedVector2Array()


func _ready() -> void:
	super._ready()
	life = 1.0e9
	z_index = 1
	for i in 10:
		_bits.append([randf() * TAU, randf(), randf_range(0.4, 1.2)])


func pulse() -> void:
	_pulse = 1.0
	_vanish = -1.0
	if Gfx.high:
		Gfx.flash(get_parent().get_parent(), global_position + Vector2(0, -12), CYAN, 1.0, 1.4, 0.3)


func hit() -> void:
	_hit = 1.0
	_ripple_at = Vector2(randf_range(-RX, RX) * 0.6, BASE_Y - RY * randf_range(0.3, 0.8))
	_new_arc()


func vanish() -> void:
	if _vanish >= 0.0:
		return
	_vanish = 0.0
	_shards.clear()
	for i in 16:
		var a := randf_range(PI, TAU)
		var p := Vector2(cos(a) * RX, BASE_Y + sin(a) * RY)
		_shards.append([p, (p - Vector2(0, BASE_Y - 10)).normalized() * randf_range(30.0, 70.0), randf_range(1.5, 3.0), randf() * TAU])
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", 1.5)


func _owner_ratio() -> float:
	var d := get_parent()
	if d == null or not ("field_c" in d):
		return 1.0
	return clampf(float(d.get("field_c")) / 10.0, 0.35, 1.0)


func _time_left() -> float:
	var d := get_parent()
	if d == null or not ("field_t" in d):
		return 30.0
	return float(d.get("field_t"))


func _update(delta: float) -> void:
	_rise = minf(1.0, _rise + delta * 3.0)
	_hit = maxf(0.0, _hit - delta * 3.5)
	_pulse = maxf(0.0, _pulse - delta * 2.0)
	_arc_t -= delta
	if _arc_t <= 0.0:
		_arc_t = randf_range(0.5, 1.4)
		_new_arc()
	if _vanish >= 0.0:
		_vanish += delta * 2.0
		for s: Array in _shards:
			s[0] = (s[0] as Vector2) + (s[1] as Vector2) * delta
			s[1] = (s[1] as Vector2) + Vector2(0, 90.0) * delta
			s[3] = float(s[3]) + delta * 8.0
		if _vanish >= 1.0:
			queue_free()


## 돔 표면을 타는 짧은 전류 (각진 꺾은선)
func _new_arc() -> void:
	_arc_pts = PackedVector2Array()
	var a := randf_range(PI * 1.1, PI * 1.9)
	for k in 5:
		var aa := a + k * 0.12
		var r := randf_range(0.85, 1.0)
		_arc_pts.append(Vector2(cos(aa) * RX * r, BASE_Y + sin(aa) * RY * r))


func _alpha() -> float:
	var a := _owner_ratio() * _rise
	var left := _time_left()
	if left < 5.0 and _vanish < 0.0:  # 끝나기 5초 전부터 깜빡임
		a *= 0.55 + 0.45 * absf(sin(t * (6.0 + (5.0 - left) * 2.0)))
	if _vanish >= 0.0:
		a *= maxf(0.0, 1.0 - _vanish * 2.0)
	return a


func _draw_base() -> void:
	var a := _alpha()
	if a > 0.0:
		var h := RY * Fx.ease_out(_rise)
		# 반쯤 비치는 돔 몸통 (아래쪽 진하고 위로 옅게): 가로띠를 쌓아 채운다
		for k in 12:
			var y0 := BASE_Y - h * k / 12.0
			var y1 := BASE_Y - h * (k + 1) / 12.0
			var w0 := RX * sqrt(maxf(0.0, 1.0 - pow((BASE_Y - y0) / RY, 2.0)))
			var w1 := RX * sqrt(maxf(0.0, 1.0 - pow((BASE_Y - y1) / RY, 2.0)))
			var f := float(k) / 12.0
			var col := DEEP.lerp(BLUE, f)
			col.a = (0.6 - f * 0.22) * a
			draw_colored_polygon(PackedVector2Array([Vector2(-w0, y0), Vector2(w0, y0), Vector2(w1, y1), Vector2(-w1, y1)]), col)
		# 바닥 그림자 테
		Fx.ellipse(self, Vector2(0, BASE_Y), RX + 2.0, Color(0.02, 0.05, 0.15, 0.35 * a), 0.28)
	# 깨진 조각
	if _vanish >= 0.0:
		for s: Array in _shards:
			var p: Vector2 = s[0]
			var sz := float(s[2])
			var rot := float(s[3])
			var c := Color(BLUE.lerp(CYAN, 0.4), 0.7 * (1.0 - _vanish))
			draw_colored_polygon(PackedVector2Array([p + Vector2(sz, 0).rotated(rot), p + Vector2(-sz * 0.6, sz * 0.7).rotated(rot), p + Vector2(-sz * 0.5, -sz * 0.8).rotated(rot)]), c)


func draw_glow(ci: CanvasItem) -> void:
	var a := _alpha()
	if a <= 0.0:
		return
	var h := RY * Fx.ease_out(_rise)
	var bright := 1.0 + _hit * 1.5 + _pulse * 1.2
	# 테두리 발광
	var rim := Fx.arc_points(Vector2(0, BASE_Y), RX, PI, TAU, 28)
	for i in rim.size():
		rim[i] = Vector2(rim[i].x, BASE_Y + (rim[i].y - BASE_Y) * (h / RY))
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for i in rim.size():
		ws.append(2.2 + _hit * 2.0)
		cs.append(Color(CYAN, minf(1.0, 0.55 * a * bright)))
	Fx.ribbon(ci, rim, ws, cs)
	# 경도선 (세로 격자)
	for m in [-0.66, -0.33, 0.0, 0.33, 0.66]:
		var mx := float(m)
		var pts := PackedVector2Array()
		for k in 9:
			var v := float(k) / 8.0
			var y := BASE_Y - h * v
			var w := RX * sqrt(maxf(0.0, 1.0 - v * v))
			pts.append(Vector2(w * mx, y))
		ci.draw_polyline(pts, Color(CYAN, 0.22 * a * bright), 1.0, true)
	# 위도선 (가로 격자, 위쪽으로 살짝 굽음)
	for k in [0.25, 0.5, 0.75]:
		var v := float(k)
		var y := BASE_Y - h * v
		var w := RX * sqrt(maxf(0.0, 1.0 - v * v))
		var pts := PackedVector2Array()
		for j in 11:
			var u := -1.0 + 2.0 * j / 10.0
			pts.append(Vector2(w * u, y + (1.0 - u * u) * 2.0))
		ci.draw_polyline(pts, Color(CYAN, 0.2 * a * bright), 1.0, true)
	# 위로 훑어 올라가는 주사선
	var sv := fmod(t * 0.6, 1.0)
	var sy := BASE_Y - h * sv
	var sw := RX * sqrt(maxf(0.0, 1.0 - sv * sv))
	Fx.streak(ci, Vector2(-sw, sy), Vector2(sw, sy), 2.0, Color(CYAN, 0.35 * a * (1.0 - sv)))
	# 바닥 테 고리
	Fx.ring(ci, Vector2(0, BASE_Y), RX + 1.0, 1.5, Color(CYAN, 0.5 * a * bright), 0.28)
	# 꼭대기 빛
	Fx.glow(ci, Vector2(0, BASE_Y - h * 0.9), 10.0, Color(CYAN, 0.18 * a * bright))
	# 떠다니는 픽셀 조각
	for b: Array in _bits:
		var ang := float(b[0]) + t * float(b[2])
		var v := fmod(float(b[1]) + t * 0.15 * float(b[2]), 1.0)
		var w := RX * sqrt(maxf(0.0, 1.0 - v * v)) * 0.95
		var p := Vector2(cos(ang) * w, BASE_Y - h * v)
		var front := sin(ang) > 0.0
		ci.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(CYAN, (0.8 if front else 0.35) * a))
	# 표면 전류
	if _arc_pts.size() > 1 and _arc_t > 0.25:
		var jag := PackedVector2Array()
		for p: Vector2 in _arc_pts:
			jag.append(Vector2(p.x, BASE_Y + (p.y - BASE_Y) * (h / RY)) + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)))
		ci.draw_polyline(jag, Color(0.85, 0.95, 1.0, 0.7 * a), 1.0, true)
	# 맞았을 때 물결과 하얀 번쩍임
	if _hit > 0.0:
		var q := 1.0 - _hit
		Fx.ring(ci, _ripple_at, 3.0 + q * 16.0, 2.0 * _hit, Color(0.9, 1.0, 1.0, _hit))
		Fx.glow(ci, _ripple_at, 12.0, Color(0.9, 1.0, 1.0, 0.6 * _hit))
	# 얻었을 때 아래에서 위로 차오르는 빛띠
	if _pulse > 0.0:
		var pv := 1.0 - _pulse
		var py := BASE_Y - h * pv
		var pw := RX * sqrt(maxf(0.0, 1.0 - pv * pv))
		Fx.streak(ci, Vector2(-pw, py), Vector2(pw, py), 4.0, Color(0.9, 1.0, 1.0, _pulse))
