class_name DongrangVfx
extends FxNode
## 동랑 공격 연출 (사용자 제공 영상의 흐름을 참고해 새로 그림, 영상·이미지는 넣지 않음).
##  dash  (뒤틀림 돌진 시작): 뒤로 길게 끌리는 갈색 붓 속도선 + 발밑 흙먼지 + 주황 불티
##  burst (뒤틀림 물기 적중): 검붉은 가시가 사방으로 터지고, 가운데 갈색 붓 얼룩, 주황 불티, 마른 잎 조각, 바닥 핏줄
##  wither (마름 쟁기 내려찍기): 쟁기 궤적의 커다란 갈색 반원 붓질 → 바닥에서 검은 판자 조각들이 솟구침,
##          가로로 그어지는 회색 날빛, 주황 불티·흙먼지, 바닥 핏줄

const BROWN := Color(0.55, 0.4, 0.26)
const BROWN_DK := Color(0.24, 0.15, 0.08)
const BLOOD := Color(0.5, 0.03, 0.05)
const BLOOD_LT := Color(0.85, 0.15, 0.12)
const EMBER := Color(1.0, 0.55, 0.15)
const LEAF := Color(0.85, 0.72, 0.45)
const INK := Color(0.05, 0.04, 0.04)

var mode := "burst"
var dir := Vector2.RIGHT
var size := 30.0
var _s := 1.0
var _spikes: Array = []  ## [각도, 길이, 폭, 지연]
var _bits: Array = []    ## [각도, 속도, 크기, 회전]
var _slabs: Array = []   ## [x, 높이, 폭, 기울기, 지연]
var _lines: Array = []   ## [y, 길이, 굵기, 지연]


static func spawn(parent: Node, m: String, at: Vector2, d: Vector2, size_v: float) -> DongrangVfx:
	var v := DongrangVfx.new()
	v.mode = m
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v._s = 1.0 if v.dir.x >= 0.0 else -1.0
	v.size = size_v
	v.life = {"dash": 0.6, "burst": 0.85, "wither": 1.1}.get(m, 0.8)
	v.global_position = at
	v.z_index = 20
	for i in 20:
		v._spikes.append([i * TAU / 20.0 + randf_range(-0.12, 0.12), randf_range(0.7, 1.25), randf_range(3.0, 6.0), randf_range(0.0, 0.05)])
	for i in 20:
		v._bits.append([randf() * TAU, randf_range(30.0, 90.0), randf_range(1.2, 2.6), randf_range(-9.0, 9.0)])
	for i in 7:
		v._slabs.append([randf_range(-1.0, 1.0), randf_range(14.0, 30.0), randf_range(4.0, 8.0), randf_range(-0.45, 0.45), randf_range(0.0, 0.12)])
	for i in 9:
		v._lines.append([randf_range(-26.0, -2.0), randf_range(40.0, 90.0), randf_range(1.5, 4.0), randf_range(0.0, 0.1)])
	parent.add_child(v)
	match m:
		"burst":
			Gfx.flash(parent, at, BLOOD_LT, 1.0, 1.5, 0.22)
			Sparks.burst(parent, at, EMBER, 18, 60.0, 180.0, 0.5, Vector2.ZERO, PI, 1.4, Vector2(0, 120))
			Sparks.burst(parent, at, BLOOD_LT, 14, 50.0, 150.0, 0.45, Vector2.UP, 1.2, 1.6, Vector2(0, 260))
			if Gfx.high:
				Shockwave.spawn(parent, at, size_v * 1.8, 0.014, 0.4)
		"wither":
			Sparks.burst(parent, at, Color(0.6, 0.5, 0.38, 0.8), 14, 20.0, 80.0, 0.7, Vector2.ZERO, PI, 2.6, Vector2(0, -10), 5.0)
		"dash":
			Sparks.burst(parent, at, EMBER, 8, 30.0, 90.0, 0.4, -v.dir, 0.6, 1.1, Vector2.ZERO)
	return v


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


var _boom := false


func _update(_delta: float) -> void:
	if mode == "burst" and not _boom:
		_boom = true
		_shake(3.0)
	if mode == "wither" and not _boom and t >= 0.2:  # 쟁기가 땅에 닿음
		_boom = true
		_shake(4.5)
		var par := get_parent()
		Gfx.flash(par, global_position, EMBER, 1.2, 1.8, 0.28)
		Sparks.burst(par, global_position, EMBER, 22, 60.0, 200.0, 0.6, Vector2.UP, 1.1, 1.4, Vector2(0, 220))
		Sparks.burst(par, global_position, INK, 10, 50.0, 150.0, 0.7, Vector2.UP, 1.0, 2.2, Vector2(0, 300))
		if Gfx.high:
			Shockwave.spawn(par, global_position, size * 2.2, 0.02, 0.5)


func _draw_base() -> void:
	match mode:
		"dash":
			_dash_base()
		"burst":
			_burst_base()
		"wither":
			_wither_base()


func draw_glow(ci: CanvasItem) -> void:
	match mode:
		"dash":
			var a := 1.0 - clampf(t / life, 0.0, 1.0)
			for l: Array in _lines:
				var q := clampf((t - float(l[3])) / 0.3, 0.0, 1.0)
				if q > 0.0:
					var p0 := Vector2(0, float(l[0]))
					Fx.streak(ci, p0 - dir * float(l[1]) * 0.3 * q, p0 - dir * float(l[1]) * (0.3 + 0.5 * q), 0.6 * a, Color(EMBER, 0.5 * a))
		"burst":
			var a := 1.0 - clampf((t - 0.15) / 0.6, 0.0, 1.0)
			Fx.glow(ci, Vector2.ZERO, size * 1.2, Color(BLOOD_LT, 0.55 * a))
			Fx.glow(ci, Vector2.ZERO, size * 0.5, Color(EMBER, 0.6 * a))
			for b: Array in _bits:
				if int(float(b[0]) * 10.0) % 3 == 0:
					var q := clampf(t / 0.7, 0.0, 1.0)
					var p := Vector2(cos(float(b[0])), sin(float(b[0]))) * float(b[1]) * Fx.ease_out(q) * 0.6 + Vector2(0, 30.0 * q * q)
					Fx.glow(ci, p, 2.5 * (1.0 - q), Color(EMBER, 1.0 - q))
		"wither":
			_wither_glow(ci)


# ───────── 돌진 ─────────

func _dash_base() -> void:
	var a := 1.0 - clampf(t / life, 0.0, 1.0)
	for l: Array in _lines:  # 뒤로 끌리는 갈색 붓 속도선
		var q := clampf((t - float(l[3])) / 0.25, 0.0, 1.0)
		if q <= 0.0:
			continue
		var p0 := Vector2(0, float(l[0]))
		var p1 := p0 - dir * float(l[1]) * Fx.ease_out(q)
		draw_line(p0 - dir * 4.0, p1, Color(BROWN, 0.7 * a), float(l[2]))
		draw_line(p0 - dir * 8.0, p1.lerp(p0, 0.3), Color(BROWN_DK, 0.6 * a), float(l[2]) * 0.4)
	for k in 4:  # 발밑 흙먼지
		var q := clampf((t - k * 0.05) / 0.5, 0.0, 1.0)
		if q > 0.0 and q < 1.0:
			var p := -dir * (10.0 + k * 12.0) * (0.5 + q) + Vector2(0, -3.0 - 4.0 * q)
			draw_circle(p, 5.0 + 6.0 * q, Color(0.45, 0.36, 0.26, 0.5 * (1.0 - q)))
			draw_arc(p, 5.0 + 6.0 * q, PI * 1.1, PI * 1.9, 8, Color(0.75, 0.62, 0.45, 0.4 * (1.0 - q)), 1.0)


# ───────── 물기 적중 ─────────

func _burst_base() -> void:
	var g := Fx.ease_out(clampf(t / 0.12, 0.0, 1.0))
	var a := 1.0 - clampf((t - 0.25) / 0.55, 0.0, 1.0)
	# 검붉은 가시 (바깥 짙은 피, 안쪽 밝은 테두리)
	for sp: Array in _spikes:
		var q := clampf((t - float(sp[3])) / 0.12, 0.0, 1.0)
		if q <= 0.0:
			continue
		var ang := float(sp[0])
		var d := Vector2(cos(ang), sin(ang))
		var n := d.orthogonal()
		var ln := size * float(sp[1]) * Fx.ease_out(q)
		var w := float(sp[2])
		var base := d * size * 0.25
		var pts := PackedVector2Array([base + n * w, base + d * ln, base - n * w])
		draw_colored_polygon(pts, Color(BLOOD, 0.95 * a))
		draw_line(base, base + d * ln * 0.85, Color(BLOOD_LT, 0.7 * a), 1.0)
		draw_line(base + n * w, base + d * ln, Color(INK, 0.6 * a), 0.8)
	# 가운데 갈색 붓 얼룩 (비스듬히 길쭉)
	var smear := PackedVector2Array()
	for i in 16:
		var ang := i * TAU / 16.0
		var r := size * 0.42 * g * (1.0 + 0.18 * sin(i * 2.7))
		smear.append(Vector2(cos(ang) * r * 0.55, sin(ang) * r).rotated(0.35 * _s))
	draw_colored_polygon(smear, Color(BROWN, 0.85 * a))
	for k in 5:  # 붓결
		var o := Vector2((k - 2) * 2.5, 0).rotated(0.35 * _s)
		draw_line(o + Vector2(0, -size * 0.35 * g).rotated(0.35 * _s), o + Vector2(0, size * 0.35 * g).rotated(0.35 * _s), Color(BROWN_DK, 0.5 * a), 1.0)
	# 마른 잎 조각
	var bq := clampf(t / 0.8, 0.0, 1.0)
	for b: Array in _bits:
		var d := Vector2(cos(float(b[0])), sin(float(b[0])))
		var p := d * float(b[1]) * Fx.ease_out(bq) * 0.6 + Vector2(0, 30.0 * bq * bq)
		draw_set_transform(p, float(b[3]) * bq, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, float(b[2]), Color(LEAF, 0.9 * (1.0 - bq)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# 바닥 핏줄
	var la := minf(1.0, t * 6.0) * (1.0 - clampf((t - 0.5) / 0.35, 0.0, 1.0))
	draw_line(Vector2(-size * 1.4, size * 0.45), Vector2(size * 2.2 * _s, size * 0.45), Color(BLOOD, 0.7 * la), 1.6)


# ───────── 마름 내려찍기 ─────────

func _wither_base() -> void:
	var o := Vector2(0, -2)
	# ① 커다란 갈색 반원 붓질 (뒤쪽 바닥 → 머리 위 → 앞쪽 바닥)
	var q1 := clampf(t / 0.2, 0.0, 1.0)
	var a1 := 1.0 - clampf((t - 0.3) / 0.35, 0.0, 1.0)
	if a1 > 0.0:
		var r := size * 1.25
		var a0 := PI if _s > 0.0 else 0.0
		var span := PI * _s * Fx.ease_out(q1)
		for k in 3:
			var pts := PackedVector2Array()
			var rr := r + (k - 1) * 4.0
			for i in 25:
				var ang := a0 + span * i / 24.0
				pts.append(o + Vector2(cos(ang) * rr, -absf(sin(ang)) * rr * 1.05))
			draw_polyline(pts, Color(BROWN if k == 1 else BROWN_DK, (0.9 if k == 1 else 0.6) * a1), 7.0 if k == 1 else 2.5)
	# ② 바닥에서 솟구치는 검은 판자 조각 (밝은 테두리)
	var q2 := clampf((t - 0.2) / 0.25, 0.0, 1.0)
	var a2 := 1.0 - clampf((t - 0.65) / 0.4, 0.0, 1.0)
	if q2 > 0.0 and a2 > 0.0:
		for sl: Array in _slabs:
			var q := Fx.ease_out(clampf(q2 * 1.3 - float(sl[4]), 0.0, 1.0))
			if q <= 0.0:
				continue
			var x := float(sl[0]) * size * 0.9
			var h := float(sl[1]) * q
			var w := float(sl[2])
			var tilt := float(sl[3])
			var bot := Vector2(x, 2)
			var up := Vector2(0, -1).rotated(tilt)
			var side := up.orthogonal() * w * 0.5
			var pts := PackedVector2Array([bot - side, bot + side, bot + side + up * h, bot - side + up * h * 0.9])
			draw_colored_polygon(pts, Color(INK, 0.95 * a2))
			draw_line(bot - side + up * h * 0.9, bot + side + up * h, Color(0.6, 0.5, 0.42, 0.8 * a2), 1.0)
			draw_line(bot + side, bot + side + up * h, Color(0.4, 0.3, 0.22, 0.6 * a2), 0.8)
	# 흙먼지
	var q3 := clampf((t - 0.2) / 0.8, 0.0, 1.0)
	if q3 > 0.0 and q3 < 1.0:
		for k in 8:
			var sx := (k - 3.5) / 3.5
			var p := Vector2(sx * size * 1.4 * (0.5 + q3), -4.0 - 6.0 * q3 - absf(sx) * 3.0)
			draw_circle(p, 6.0 + 7.0 * q3, Color(0.5, 0.4, 0.28, 0.5 * (1.0 - q3)))
			draw_arc(p, 6.0 + 7.0 * q3, PI * 1.1, PI * 1.9, 8, Color(0.8, 0.66, 0.48, 0.4 * (1.0 - q3)), 1.0)
	# 바닥 핏줄
	var la := minf(1.0, maxf(0.0, t - 0.2) * 6.0) * (1.0 - clampf((t - 0.8) / 0.3, 0.0, 1.0))
	draw_line(Vector2(-size * 2.0, 3), Vector2(size * 2.4, 3), Color(BLOOD, 0.7 * la), 1.6)


func _wither_glow(ci: CanvasItem) -> void:
	var o := Vector2(0, -2)
	var q1 := clampf(t / 0.2, 0.0, 1.0)
	var a1 := 1.0 - clampf((t - 0.3) / 0.35, 0.0, 1.0)
	if a1 > 0.0:  # 반원 끝의 옅은 빛
		var r := size * 1.25
		var a0 := PI if _s > 0.0 else 0.0
		var ang := a0 + PI * _s * Fx.ease_out(q1)
		var tip := o + Vector2(cos(ang) * r, -absf(sin(ang)) * r * 1.05)
		Fx.glow(ci, tip, 8.0 * a1, Color(LEAF, 0.6 * a1))
	# 가로로 그어지는 회색 날빛
	var q2 := clampf((t - 0.22) / 0.2, 0.0, 1.0)
	var a2 := 1.0 - clampf((t - 0.42) / 0.25, 0.0, 1.0)
	if q2 > 0.0 and a2 > 0.0:
		var w := size * 2.2 * Fx.ease_out(q2)
		Fx.streak(ci, Vector2(-w, -8), Vector2(w, -10), 3.0 * a2, Color(0.8, 0.8, 0.85, 0.7 * a2))
		Fx.streak(ci, Vector2(-w * 0.7, -8), Vector2(w * 0.7, -10), 1.0 * a2, Color(1, 1, 1, a2))
	# 터지는 주황 빛
	var q3 := clampf((t - 0.2) / 0.5, 0.0, 1.0)
	if q3 > 0.0 and q3 < 1.0:
		Fx.glow(ci, Vector2(0, -8), size * (0.6 + q3), Color(EMBER, 0.6 * (1.0 - q3)))
		for k in 6:
			var ang := -PI * 0.5 + (k - 2.5) * 0.35
			var p := Vector2(cos(ang), sin(ang)) * size * 1.6 * Fx.ease_out(q3)
			Fx.streak(ci, p * 0.4, p, 1.2 * (1.0 - q3), Color(EMBER, 1.0 - q3))
