class_name PinkDesireVfx
extends FxNode
## E.G.O 분홍욕망 (홍루) 연출. 사용자 제공 각성 영상의 흐름을 참고해 절차적으로 새로 그린 게임 오리지널 연출
## (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  화면이 점점 자홍빛으로 물들고, 사방 멀리서 분홍 실이 대상에게 팽팽히 뻗어 온다
##  0.30  실이 모이는 자리에 납작한 분홍 매듭 고리가 조여든다 + 붉은 실 두 가닥이 번쩍
##  0.55  실을 타고 달려들어 분홍 초승달로 두 번 벤다 (홍루 분홍 잔상)
##  1.05  굵은 붉은 실이 X자로 교차하며 조인다
##  1.30  흰·분홍 큰 폭발이 화면을 덮고 실이 끊어져 흩어진다 (충격파·크게 흔들림)

const PINK := Color(1.0, 0.35, 0.82)
const PINK_LT := Color(1.0, 0.75, 0.95)
const RED := Color(1.0, 0.12, 0.2)
const WHITE := Color(1.0, 0.97, 1.0)
const T_KNOT := 0.3
const T_SLASH := 0.55
const T_X := 1.05
const T_BURST := 1.3
var facing := Vector2.RIGHT
var caster := Vector2.ZERO  ## 대상 기준 시전자 위치
var _threads: Array = []  ## [각도, 길이, 시작 지연, 굵기]
var _sparks: Array = []   ## [각도, 속도, 길이, 시작]
var _shreds: Array = []   ## 끊어진 실 조각 [각도, 속도, 길이, 회전]
var _fired := {}


static func spawn(parent: Node, from: Vector2, at: Vector2, dir: Vector2) -> PinkDesireVfx:
	var v := PinkDesireVfx.new()
	v.life = 1.95
	v.global_position = at + Vector2(0, -8)
	v.caster = from - at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 12:
		_threads.append([i * TAU / 12.0 + randf_range(-0.2, 0.2), randf_range(160.0, 240.0), randf_range(0.0, 0.25), randf_range(0.8, 1.6)])
	for i in 50:
		var st := T_SLASH if i < 12 else (T_X if i < 20 else T_BURST)
		_sparks.append([randf() * TAU, randf_range(30.0, 110.0), randf_range(2.0, 7.0), st])
	for i in 16:
		_shreds.append([randf() * TAU, randf_range(30.0, 90.0), randf_range(6.0, 16.0), randf_range(-8.0, 8.0)])


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	if t >= T_KNOT and not _fired.has("knot"):
		_fired["knot"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position, PINK, 1.0, 1.4, 0.2)
	if t >= T_SLASH and not _fired.has("slash"):
		_fired["slash"] = true
		_shake(3.5)
		Gfx.flash(get_parent(), global_position, PINK, 1.4, 1.6, 0.25)
		Fx.ghosts(get_parent(), SinnerArt.strike_frames("hong_lu").get_frame_texture("strike", 0), global_position - facing * 4.0, facing, Color(1.0, 0.3, 0.8, 0.8), 3, 9.0)
	if t >= T_X and not _fired.has("x"):
		_fired["x"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position, RED, 1.3, 1.5, 0.2)
	if t >= T_BURST and not _fired.has("burst"):
		_fired["burst"] = true
		_shake(7.0)
		Gfx.flash(get_parent(), global_position, WHITE, 2.6, 2.8, 0.45)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position, 70.0, 0.03, 0.5)


## 실 한 가닥이 대상 쪽으로 뻗어 오는 정도 (0~1)
func _thread_q(th: Array) -> float:
	return clampf((t - float(th[2])) / 0.25, 0.0, 1.0)


func _draw_base() -> void:
	# 자홍빛으로 물드는 화면 (폭발 뒤 서서히 걷힘)
	var tint := clampf(t / 0.6, 0.0, 1.0) * (1.0 - clampf((t - T_BURST - 0.2) / 0.4, 0.0, 1.0))
	if tint > 0.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.45, 0.05, 0.3, 0.3 * tint))
	# 소용돌이 무늬 (화면이 일렁이는 느낌, 어두운 자홍 고리)
	if tint > 0.0:
		for k in 4:
			var rr := 30.0 + k * 26.0 + fmod(t * 30.0, 26.0)
			Fx.ring(self, Vector2.ZERO, rr, 3.0, Color(0.3, 0.02, 0.2, 0.25 * tint), 0.55, t * 0.6 + k)
	# 폭발 순간 화면 흰빛
	var bq := (t - T_BURST) / 0.35
	if bq > 0.0 and bq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(1.0, 0.85, 0.95, 0.55 * (1.0 - bq)))


func draw_glow(ci: CanvasItem) -> void:
	var end_a := 1.0 - clampf((t - T_BURST) / 0.15, 0.0, 1.0)
	# 사방에서 뻗어 오는 분홍 실 (팽팽하게 조여드는 동안 살짝 떨림)
	for th: Array in _threads:
		var q := _thread_q(th)
		if q <= 0.0 or end_a <= 0.0:
			continue
		var d := Vector2.RIGHT.rotated(float(th[0]))
		var far := d * float(th[1])
		var head := far.lerp(Vector2.ZERO, Fx.ease_out(q))
		var wob := Vector2(-d.y, d.x) * sin(t * 40.0 + float(th[0]) * 5.0) * (1.0 if q < 1.0 else 0.4)
		Fx.streak(ci, far, head + wob, (2.4 * float(th[3])) * end_a, Color(PINK, 0.55 * end_a))
		Fx.streak(ci, far, head + wob, 0.9, Color(PINK_LT, end_a))
		if q < 1.0:
			Fx.glow(ci, head, 5.0, Color(PINK_LT, end_a))
	# 매듭 고리 (납작한 분홍 고리가 조여듦) + 붉은 실 두 가닥
	var kq := (t - T_KNOT) / (T_BURST - T_KNOT)
	if kq > 0.0 and kq < 1.0:
		var squeeze := 1.0 - Fx.ease_out(minf(1.0, kq * 3.0)) * 0.6
		for k in 3:
			Fx.ring(ci, Vector2(0, -6 + k * 6), 16.0 * squeeze + k * 3.0, 1.8, Color(PINK_LT, 0.9 * end_a), 0.22)
		Fx.glow(ci, Vector2.ZERO, 10.0, Color(PINK, 0.6 * end_a))
	var rq := (t - T_KNOT) / 0.25
	if rq > 0.0 and rq < 1.0:
		var a := 1.0 - rq
		for s: float in [-1.0, 1.0]:
			var d := Vector2(0.55 * s, -1.0).normalized()
			Fx.streak(ci, d * 180.0, -d * 120.0, 5.0 * a, Color(RED, 0.8 * a))
			Fx.streak(ci, d * 180.0, -d * 120.0, 1.5 * a, Color(WHITE, a))
	# 분홍 초승달 두 번 베기
	for n in 2:
		var sq := (t - T_SLASH - n * 0.16) / 0.3
		if sq <= 0.0 or sq >= 1.0:
			continue
		var a := 1.0 - sq
		var g := Fx.ease_out(minf(1.0, sq * 3.0))
		var a0 := (-2.2 if n == 0 else 0.9) * (1.0 if facing.x >= 0.0 else -1.0)
		var span := 2.6 * g * (1.0 if n == 0 else -1.0) * (1.0 if facing.x >= 0.0 else -1.0)
		var pts := Fx.arc_points(Vector2(-facing.x * 6.0, 0), 40.0, a0, a0 + span, 24)
		var widths := PackedFloat32Array()
		var cols := PackedColorArray()
		for i in pts.size():
			var f := float(i) / maxf(1.0, pts.size() - 1)
			widths.append(11.0 * sin(PI * f) * a + 0.5)
			cols.append(Color(PINK.lerp(PINK_LT, f), a))
		Fx.ribbon(ci, pts, widths, cols)
		var core := PackedFloat32Array()
		for w in widths:
			core.append(w * 0.35)
		var wcols := PackedColorArray()
		for i in pts.size():
			wcols.append(Color(WHITE, a))
		Fx.ribbon(ci, pts, core, wcols)
	# 굵은 붉은 실 X자 교차
	var xq := (t - T_X) / 0.35
	if xq > 0.0 and xq < 1.0:
		var a := 1.0 - xq * xq
		var g := Fx.ease_out(minf(1.0, xq * 4.0))
		for s: float in [-1.0, 1.0]:
			var d := Vector2(0.7 * s, -1.0).normalized()
			Fx.streak(ci, d * 150.0 * g, -d * 150.0 * g, 12.0 * a, Color(RED, 0.75 * a))
			Fx.streak(ci, d * 150.0 * g, -d * 150.0 * g, 3.0 * a, Color(1.0, 0.6, 0.6, a))
		Fx.glow(ci, Vector2.ZERO, 22.0 * g, Color(RED, 0.6 * a))
	# 흰·분홍 큰 폭발
	var bq := (t - T_BURST) / 0.6
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		var g := Fx.ease_out(minf(1.0, bq * 3.0))
		Fx.glow(ci, Vector2.ZERO, 90.0 * g, Color(PINK, 0.7 * a))
		Fx.glow(ci, Vector2.ZERO, 46.0 * g, Color(WHITE, a))
		for k in 18:
			var d := Vector2.RIGHT.rotated(k * TAU / 18.0 + 0.1)
			Fx.streak(ci, d * 14.0 * g, d * (50.0 + 30.0 * float(k % 3)) * g, 3.0 * a, Color(PINK.lerp(WHITE, float(k % 2)), a))
		Fx.ring(ci, Vector2.ZERO, 30.0 + 80.0 * bq, 3.0 * a, Color(PINK_LT, a), 1.0)
		Fx.ring(ci, Vector2(0, 10), 20.0 + 70.0 * bq, 2.0 * a, Color(PINK, a), 0.25)
		# 끊어진 실 조각
		for sh: Array in _shreds:
			var d := Vector2.RIGHT.rotated(float(sh[0]))
			var p := d * float(sh[1]) * Fx.ease_out(bq) + Vector2(0, 30.0 * bq * bq)
			var r := d.rotated(float(sh[3]) * bq)
			Fx.streak(ci, p - r * float(sh[2]) * 0.5, p + r * float(sh[2]) * 0.5, 1.4, Color(PINK_LT, a))
	# 불티 (중력)
	for s: Array in _sparks:
		var q := (t - float(s[3])) / 0.6
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var p := d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 36.0 * q * q)
		var col := PINK if float(s[3]) != T_X else RED
		Fx.streak(ci, p, p - d * float(s[2]), 1.3, Color(col.lerp(WHITE, 0.4 * (1.0 - q)), 1.0 - q))
