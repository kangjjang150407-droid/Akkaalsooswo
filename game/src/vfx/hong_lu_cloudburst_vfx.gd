class_name HongLuCloudburstVfx
extends FxNode
## 구름 파열 (흑운회 와카슈 홍루) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  몸을 낮춰 달려든다 (먹빛 잔상)
##  0.15  주황 가로 베기 + 주황 불티, 검은 먹물 초승달 (흰 테두리) + 돌 조각, 바닥 피 자국
##  0.35  먹물 소용돌이 베기 두 번 (검은 붓자국 초승달이 겹쳐 돈다)
##  0.75  구름 무늬가 새겨진 커다란 흰 사선 베기 + 주황 불티 + 흙먼지 (번쩍·흔들림·충격파)
##  1.05  발차기로 걷어찬다 (흰 반원 + 먼지)

const INK := Color(0.06, 0.06, 0.08)
const WHITE := Color(1.0, 1.0, 1.0)
const GREY := Color(0.75, 0.75, 0.8)
const ORANGE := Color(1.0, 0.55, 0.15)
const T_CUT := 0.15
const T_SWIRL := 0.35
const T_CLOUD := 0.75
const T_KICK := 1.05
var facing := Vector2.RIGHT
var dash := 60.0
var _embers: Array = []  ## [각도, 속도, 길이, 시작]
var _rocks: Array = []   ## [각도, 속도, 크기, 회전]
var _dust: Array = []    ## [가로, 크기]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> HongLuCloudburstVfx:
	var v := HongLuCloudburstVfx.new()
	v.life = 1.7
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_kurokumo", "ready"), at, v.facing, Color(0.05, 0.05, 0.08, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 22:
		_embers.append([randf_range(-0.6, 0.6), randf_range(30.0, 80.0), randf_range(2.0, 5.0), T_CUT if i < 11 else T_CLOUD])
	for i in 10:
		_rocks.append([randf_range(-PI * 0.9, -PI * 0.1), randf_range(30.0, 70.0), randf_range(1.2, 2.5), randf() * TAU])
	for i in 8:
		_dust.append([randf_range(-14.0, 14.0), randf_range(5.0, 9.0)])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_CUT and not _fired.has("cut"):
		_fired["cut"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position + _target(), ORANGE, 1.0, 1.3, 0.2)
	if t >= T_CLOUD and not _fired.has("cloud"):
		_fired["cloud"] = true
		_shake(4.0)
		Gfx.flash(get_parent(), global_position + _target(), WHITE, 1.6, 1.8, 0.3)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_hl_kurokumo", "strike"), global_position + _p(dash * 0.5, 10.0), facing, Color(0.9, 0.9, 1.0, 0.7), 3, 8.0)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _target(), 34.0, 0.014, 0.35)
	if t >= T_KICK and not _fired.has("kick"):
		_fired["kick"] = true
		_shake(2.5)


## 붓자국 초승달: 가운데가 굵고 양끝이 가는 띠 (먹물이면 흰 테두리를 먼저 깐다)
func _brush(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, w: float, col: Color, edge: Color, grow: float, squash: float = 1.0) -> void:
	var a_end := lerpf(a0, a1, clampf(grow, 0.0, 1.0))
	var pts := Fx.arc_points(Vector2.ZERO, r, a0, a_end, 24)
	for k in pts.size():
		pts[k] = c + Vector2(pts[k].x, pts[k].y * squash)
	var ws := PackedFloat32Array()
	var ws2 := PackedFloat32Array()
	var cs := PackedColorArray()
	var cs2 := PackedColorArray()
	for k in pts.size():
		var f := float(k) / maxf(1.0, pts.size() - 1.0)
		var w0 := w * sin(PI * f) * (0.6 + 0.4 * f) + 0.4
		ws.append(w0)
		ws2.append(w0 + 1.5)
		cs.append(col)
		cs2.append(edge)
	if edge.a > 0.0:
		Fx.ribbon(ci, pts, ws2, cs2)
	Fx.ribbon(ci, pts, ws, cs)


## 구름 무늬 (흰 소용돌이): 작은 나선
func _cloud(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for k in 14:
		var a := k * 0.55
		pts.append(c + Vector2.RIGHT.rotated(a) * r * (0.25 + k / 14.0))
	ci.draw_polyline(pts, col, 1.0, true)


func _draw_base() -> void:
	var tp := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var fa := facing.angle()
	# 먹물 초승달 (흰 테두리)
	var cq := (t - T_CUT) / 0.35
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq * cq
		var a0 := fa + PI * 0.7 * sgn
		_brush(self, tp, 17.0, a0, a0 - PI * 1.5 * sgn, 6.0, Color(INK, a), Color(GREY, 0.8 * a), cq * 3.0)
	# 먹물 소용돌이 두 번
	for i in 2:
		var sq := (t - T_SWIRL - i * 0.18) / 0.35
		if sq <= 0.0 or sq >= 1.0:
			continue
		var a := 1.0 - sq * sq
		var a0 := fa - PI * (0.3 + i * 0.5) * sgn
		_brush(self, tp + Vector2(i * 3.0 - 2.0, 1.0), 15.0 + i * 4.0, a0, a0 + PI * 1.6 * sgn, 5.0, Color(INK, a), Color(GREY, 0.6 * a), sq * 3.0, 0.8)
	# 구름 무늬 흰 사선 베기
	var wq := (t - T_CLOUD) / 0.35
	if wq > 0.0 and wq < 1.0:
		var a := 1.0 - wq * wq
		var a0 := fa - PI * 0.55 * sgn
		_brush(self, tp + Vector2(0, -2), 22.0, a0, a0 + PI * 0.9 * sgn, 9.0, Color(WHITE, a), Color(0, 0, 0, 0), wq * 3.5, 0.45)
		var arc := Fx.arc_points(Vector2.ZERO, 22.0, a0, a0 + PI * 0.9 * sgn, 6)
		for k in range(1, arc.size() - 1):
			if float(k) / arc.size() > wq * 3.5:
				break
			_cloud(self, tp + Vector2(0, -2) + Vector2(arc[k].x, arc[k].y * 0.45), 3.0, Color(INK, a))
	# 흙먼지
	for d: Array in _dust:
		var q := (t - T_CLOUD) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		draw_circle(tp + Vector2(float(d[0]), 10.0 - 5.0 * q), float(d[1]) * (0.6 + q * 0.6), Color(0.5, 0.43, 0.3, 0.5 * (1.0 - q)))
	# 돌 조각
	for r: Array in _rocks:
		var q := (t - T_CUT) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := tp + d * float(r[1]) * Fx.ease_out(q) + Vector2(0, 50.0 * q * q)
		var s := float(r[2])
		var rot := float(r[3]) + q * 8.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s).rotated(rot)]), Color(0.4, 0.36, 0.32, 1.0 - q * q))
	# 바닥 피 자국 (길게 끌린)
	var bq := clampf((t - T_CUT) / 0.4, 0.0, 1.0)
	var fade := 1.0 - clampf((t - 1.3) / 0.4, 0.0, 1.0)
	if bq > 0.0:
		var a := _p(-6.0, 11.0)
		draw_line(a, a + facing * (dash + 20.0) * bq, Color(0.55, 0.03, 0.05, 0.8 * fade), 1.0)
		for k in 4:
			draw_circle(tp + Vector2(0, 11) + facing * (k * 6.0 - 6.0) * bq, 0.9, Color(0.55, 0.04, 0.06, 0.8 * fade))


func draw_glow(ci: CanvasItem) -> void:
	var tp := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var fa := facing.angle()
	# 주황 가로 베기
	var hq := (t - T_CUT) / 0.22
	if hq > 0.0 and hq < 1.0:
		var a := 1.0 - hq
		var b0 := _p(dash * 0.2, 0.0)
		var b1 := tp + facing * 30.0 * Fx.ease_out(minf(1.0, hq * 4.0))
		Fx.streak(ci, b0, b1, 3.0 * a, Color(ORANGE, a))
		Fx.streak(ci, b0, b1, 1.2 * a, Color(1.0, 0.9, 0.6, a))
	for e: Array in _embers:
		var q := (t - float(e[3])) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := facing.rotated(float(e[0]))
		var p := tp + d * float(e[1]) * Fx.ease_out(q) + Vector2(0, 26.0 * q * q)
		Fx.streak(ci, p, p - d * float(e[2]), 1.1, Color(ORANGE, 1.0 - q))
	# 흰 사선 베기의 빛
	var wq := (t - T_CLOUD) / 0.35
	if wq > 0.0 and wq < 1.0:
		Fx.glow(ci, tp, 24.0 * (1.0 - wq), Color(WHITE, 0.55 * (1.0 - wq * wq)))
	# 발차기: 흰 반원 + 먼지
	var kq := (t - T_KICK) / 0.3
	if kq > 0.0 and kq < 1.0:
		var a := 1.0 - kq
		var c := _p(dash * 0.75 - 6.0, 2.0)
		_brush(ci, c, 9.0, fa + PI * 0.5 * sgn, fa - PI * 0.4 * sgn, 3.0, Color(GREY, a), Color(0, 0, 0, 0), kq * 4.0)
		Fx.ring(ci, tp + facing * 4.0, 6.0 + kq * 10.0, 1.5 * a, Color(WHITE, a), 0.7)
