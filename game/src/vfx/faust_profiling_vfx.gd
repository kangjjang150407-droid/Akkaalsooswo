class_name FaustProfilingVfx
extends FxNode
## 프로파일링 (남부 세븐 협회 4과 파우스트) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  짙은 녹색 잔상을 남기며 다가선다
##  0.10  주황 불티가 튀는 찌르기 선
##  0.30  청록 엇갈림 베기 다발 + 대상을 감싸며 도는 분석 고리 문양
##  0.55  세로 청록 고리 베기
##  0.75  각진 청록 수정 베기 + 주황 가로선 + 돌 조각 (화면 번쩍·흔들림)
##  1.00  검은 번짐 띠와 청록 가로 줄기 속으로 꿰뚫고 지나간다 (화면 어두워짐)
##  1.25  마지막 각진 청록 베기, 바닥 피 자국

const TEAL := Color(0.3, 1.0, 0.8)
const MINT := Color(0.7, 1.0, 0.9)
const CYAN := Color(0.3, 0.95, 1.0)
const ORANGE := Color(1.0, 0.55, 0.15)
const T_THRUST := 0.1
const T_CROSS := 0.3
const T_RING := 0.55
const T_CRYSTAL := 0.75
const T_PIERCE := 1.0
const T_LAST := 1.25
var facing := Vector2.RIGHT
var dash := 64.0
var _cross: Array = []   ## [각도, 길이, 시작 지연]
var _embers: Array = []  ## [앞 위치, 세로, 속도]
var _rocks: Array = []
var _shards: Array = []  ## 수정 조각 [각도, 속도, 크기]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> FaustProfilingVfx:
	var v := FaustProfilingVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_fa_seven", "ready"), at, v.facing, Color(0.1, 0.25, 0.2, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 7:
		_cross.append([randf_range(-0.9, -0.3) if i % 2 == 0 else randf_range(0.3, 0.9), randf_range(26.0, 40.0), i * 0.025])
	for i in 16:
		_embers.append([randf(), randf_range(-6.0, 6.0), randf_range(20.0, 60.0)])
	for i in 12:
		_rocks.append([randf_range(-PI * 0.9, -PI * 0.1), randf_range(40.0, 100.0), randf_range(1.5, 3.0), randf() * TAU])
	for i in 14:
		_shards.append([randf() * TAU, randf_range(30.0, 80.0), randf_range(2.0, 4.0)])


func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(0, y) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash * 0.75 + 6.0, 0.0)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_CROSS and not _fired.has("cross"):
		_fired["cross"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position + _target(), TEAL, 1.0, 1.3, 0.25)
	if t >= T_CRYSTAL and not _fired.has("crystal"):
		_fired["crystal"] = true
		_shake(4.0)
		Gfx.flash(get_parent(), global_position + _target(), TEAL, 1.5, 1.8, 0.3)
		Fx.ghosts(get_parent(), IdentityArt.pose_texture("id_fa_seven", "strike"), global_position + _p(dash * 0.5, 10.0), facing, Color(0.3, 1.0, 0.8, 0.7), 3, 8.0)
	if t >= T_PIERCE and not _fired.has("pierce"):
		_fired["pierce"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position + _target(), CYAN, 1.2, 1.5, 0.25)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position + _target(), 34.0, 0.014, 0.35)


## 각진 수정 띠: 꺾인 굵은 띠 (가운데가 넓고 양끝이 뾰족)
func _crystal(ci: CanvasItem, c: Vector2, len_v: float, ang: float, w: float, col: Color, core: Color, grow: float) -> void:
	var d := Vector2.RIGHT.rotated(ang)
	var n := Vector2(-d.y, d.x)
	var pts := PackedVector2Array([c - d * len_v * 0.5, c - d * len_v * 0.15 + n * 8.0, c + d * len_v * 0.15 - n * 4.0, c + d * len_v * 0.5 + n * 6.0])
	var used := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	var k_max := maxi(2, int(ceil(grow * pts.size())))
	for k in k_max:
		used.append(pts[k])
		var f := sin(PI * (k + 0.5) / pts.size())
		ws.append(w * f + 0.5)
		cs.append(col)
		ws2.append(w * 0.3 * f + 0.3)
		cs2.append(core)
	Fx.ribbon(ci, used, ws, cs)
	Fx.ribbon(ci, used, ws2, cs2)


func _draw_base() -> void:
	var tg := _target()
	# 꿰뚫을 때 검은 번짐 띠 + 화면 어두워짐
	var pq := (t - T_PIERCE) / 0.45
	if pq > 0.0 and pq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0, 0.02, 0.02, 0.3 * sin(PI * pq)))
		var a := 1.0 - pq
		for k in 5:
			var y := -10.0 + k * 5.0
			var x0 := -80.0 + k * 12.0
			var reach := Fx.ease_out(minf(1.0, pq * 4.0))
			draw_line(tg + Vector2(x0 * facing.x, y), tg + Vector2((x0 + 200.0 * reach) * facing.x, y + randf_range(-1, 1)), Color(0.02, 0.02, 0.03, 0.85 * a), 4.0 - k * 0.4)
	# 수정 베기 때 번쩍
	var fq := (t - T_CRYSTAL) / 0.2
	if fq > 0.0 and fq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.1, 0.35, 0.28, 0.25 * (1.0 - fq)))
	# 바닥 피 자국
	if t > T_CROSS:
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_CROSS) / 0.4, 0.0, 1.0)
		draw_line(_p(dash * 0.4, 14.0), _p(dash * 0.4 + 80.0 * q, 14.0), Color(0.55, 0.04, 0.06, 0.8 * fade), 1.5)
		draw_line(_p(dash * 0.5, 15.5), _p(dash * 0.5 + 55.0 * q, 15.5), Color(0.4, 0.02, 0.04, 0.6 * fade), 1.0)
	# 돌 조각
	for r: Array in _rocks:
		var rq := (t - T_CRYSTAL) / 0.8
		if rq <= 0.0 or rq >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(r[0]))
		var p := tg + d * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 60.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.42, 0.36, 0.3, 1.0 - rq * rq))


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	# 찌르기 선 + 주황 불티
	var hq := (t - T_THRUST) / 0.3
	if hq > 0.0 and hq < 1.0:
		var a := 1.0 - hq
		var reach := Fx.ease_out(minf(1.0, hq * 5.0))
		Fx.streak(ci, _p(4.0, 0.0), _p(4.0 + (dash + 30.0) * reach, 0.0), 2.0 * a, Color(MINT, a))
		for e: Array in _embers:
			var p := _p((dash + 30.0) * float(e[0]) * reach, float(e[1])) + facing * float(e[2]) * hq
			Fx.streak(ci, p, p - facing * 3.0, 1.2, Color(ORANGE, a))
	# 청록 엇갈림 베기 다발 + 분석 고리
	for c: Array in _cross:
		var q := (t - T_CROSS - float(c[2])) / 0.3
		if q <= 0.0 or q >= 1.0:
			continue
		var a := 1.0 - q
		var d := Vector2.RIGHT.rotated(float(c[0]) * sgn + (0.0 if sgn > 0.0 else PI))
		var half := float(c[1]) * Fx.ease_out(minf(1.0, q * 5.0))
		Fx.streak(ci, tg - d * half, tg + d * half, 2.5 * a, Color(TEAL, a))
		Fx.streak(ci, tg - d * half * 0.8, tg + d * half * 0.8, 0.8 * a, Color(1, 1, 1, a))
	var gq := (t - T_CROSS) / 0.6
	if gq > 0.0 and gq < 1.0:
		var a := sin(PI * gq)
		var r := 16.0 + gq * 6.0
		Fx.ring(ci, tg, r, 1.5, Color(TEAL, 0.8 * a), 0.45, t * 3.0)
		for k in 8:
			var ang := t * 4.0 + TAU * k / 8.0
			var p := tg + Vector2(cos(ang) * r, sin(ang) * r * 0.45)
			Fx.streak(ci, p, p + Vector2(cos(ang), sin(ang) * 0.45) * 4.0, 1.0, Color(MINT, a))
		Fx.glow(ci, tg, 24.0, Color(TEAL, 0.3 * a))
	# 세로 청록 고리 베기
	var rq := (t - T_RING) / 0.35
	if rq > 0.0 and rq < 1.0:
		var a := 1.0 - rq
		var a0 := -PI * 0.5
		var a1 := a0 + TAU * 0.85 * Fx.ease_out(minf(1.0, rq * 4.0)) * sgn
		var pts := Fx.arc_points(tg, 1.0, a0, a1, 26)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			var v := pts[k] - tg
			pts[k] = tg + Vector2(v.x * 12.0, v.y * 26.0)
			ws.append(3.0 * a * sin(PI * k / (pts.size() - 1.0)) + 0.4)
			cs.append(Color(TEAL, a))
		Fx.ribbon(ci, pts, ws, cs)
	# 각진 청록 수정 베기 + 주황 가로선 + 수정 조각
	var kq := (t - T_CRYSTAL) / 0.45
	if kq > 0.0 and kq < 1.0:
		var a := 1.0 - kq
		var grow := minf(1.0, kq * 5.0)
		_crystal(ci, tg + Vector2(-facing.x * 6.0, 6.0), 110.0, facing.angle() + 0.12 * sgn, 20.0 * a, Color(TEAL, 0.85 * a), Color(MINT, a), grow)
		Fx.streak(ci, tg - facing * 70.0 + Vector2(0, -8), tg + facing * 90.0 * grow + Vector2(0, -10), 3.0 * a, Color(ORANGE, a))
		Fx.glow(ci, tg, 36.0, Color(TEAL, 0.5 * a))
		for sh: Array in _shards:
			var d := Vector2.RIGHT.rotated(float(sh[0]))
			var p := tg + d * float(sh[1]) * Fx.ease_out(kq) + Vector2(0, 30.0 * kq * kq)
			Fx.shard(ci, p, d, float(sh[2]), Color(TEAL, a))
	# 꿰뚫는 청록 가로 줄기
	var pq := (t - T_PIERCE) / 0.4
	if pq > 0.0 and pq < 1.0:
		var a := 1.0 - pq
		var reach := Fx.ease_out(minf(1.0, pq * 4.0))
		for k in 3:
			var y := -6.0 + k * 6.0
			Fx.streak(ci, tg + Vector2(-90.0 * facing.x, y), tg + Vector2((-90.0 + 220.0 * reach) * facing.x, y), (6.0 - k * 1.5) * a, Color(CYAN, a))
		Fx.streak(ci, tg + Vector2(-90.0 * facing.x, 0), tg + Vector2((-90.0 + 230.0 * reach) * facing.x, -1), 1.0 * a, Color(1, 1, 1, a))
	# 마지막 각진 청록 베기
	var lq := (t - T_LAST) / 0.4
	if lq > 0.0 and lq < 1.0:
		var a := 1.0 - lq
		_crystal(ci, tg + Vector2(facing.x * 10.0, -6.0), 70.0, facing.angle() - 0.6 * sgn, 9.0 * a, Color(TEAL, 0.8 * a), Color(MINT, a), minf(1.0, lq * 5.0))
