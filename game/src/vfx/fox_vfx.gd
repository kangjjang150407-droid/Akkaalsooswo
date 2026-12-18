class_name FoxVfx
extends FxNode
## 떠돌이 여우 관련 연출 (사용자 제공 스킬 영상의 흐름을 참고해 새로 그림, 모양·색 세부는 게임 오리지널).
##  dash : 돌진 — 몸 뒤로 하얗게 타는 청록 빛 자국이 길게 늘어지고, 앞쪽에 세로 베기 자국이 긁힌다 (몸을 따라감)
##  spin : 적중 — 몸을 말아 갈색 털이 소용돌이치는 바퀴처럼 굴러 들이받는다. 가운데는 검은 구멍,
##         청록 베기선 두 줄이 가로지르고 청록 파편·흙 부스러기가 튄다

const TEAL := Color(0.35, 1.0, 0.78)
const TEAL_HI := Color(0.85, 1.0, 0.95)
const FUR := Color(0.45, 0.32, 0.2)
const FUR_HI := Color(0.66, 0.5, 0.34)
const FUR_DK := Color(0.16, 0.1, 0.06)
const INK := Color(0.04, 0.03, 0.03)

var kind := "spin"
var dir := Vector2.RIGHT
var _bits: Array = []    ## [각도, 속도, 크기, 지연]
var _strands: Array = [] ## 털 소용돌이 [반지름 비율, 시작 각, 길이, 굵기]
var _hit_done := false


static func spawn(parent: Node, k: String, at: Vector2, d: Vector2 = Vector2.RIGHT) -> FoxVfx:
	var v := FoxVfx.new()
	v.kind = k
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v.global_position = at
	v.z_index = 22
	v.life = {"dash": 0.5, "spin": 1.0}.get(k, 1.0)
	for i in 30:
		v._bits.append([randf() * TAU, randf_range(50.0, 150.0), randf_range(1.5, 4.0), randf_range(0.0, 0.15)])
	for i in 22:
		v._strands.append([randf_range(0.35, 1.0), randf() * TAU, randf_range(0.8, 2.2), randf_range(1.5, 3.5)])
	parent.add_child(v)
	match k:
		"dash":
			Gfx.flash(parent, at, TEAL, 1.2, 1.4, 0.25)
			if Gfx.high:
				Sparks.burst(parent, at, TEAL_HI, 14, 40.0, 120.0, 0.35, -v.dir, 0.5, 1.4, Vector2.ZERO)
		"spin":
			Gfx.flash(parent, at, TEAL, 1.0, 1.6, 0.3)
			if Gfx.high:
				Shockwave.spawn(parent, at, 56.0, 0.02, 0.45)
				Sparks.burst(parent, at, TEAL, 30, 60.0, 200.0, 0.5, Vector2.ZERO, PI, 1.6, Vector2(0, 160))
				Sparks.burst(parent, at, FUR_HI, 16, 40.0, 130.0, 0.6, Vector2.UP, 1.2, 2.0, Vector2(0, 280))
	return v


func _update(_delta: float) -> void:
	if not _hit_done and kind == "spin":
		_hit_done = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 5.0)


func _fade() -> float:
	return 1.0 - clampf((t - life * 0.65) / (life * 0.35), 0.0, 1.0)


## 바퀴 크기: 확 커졌다가 끝에서 줄어든다
func _wheel_r() -> float:
	return 20.0 * Fx.ease_out(clampf(t / 0.12, 0.0, 1.0)) * (1.0 - clampf((t - 0.6) / 0.35, 0.0, 1.0))


func _draw_base() -> void:
	var a := _fade()
	var side := dir.orthogonal()
	match kind:
		"dash":  # 앞쪽 세로 베기 자국 (어두운 바탕)
			var u := clampf(t / 0.2, 0.0, 1.0)
			for k in 3:
				var x := dir * (6.0 + k * 4.0)
				var h := 16.0 * u * (1.0 - k * 0.2)
				draw_line(x - side * h + Vector2(0, -2), x + side * h * 0.6, Color(INK, 0.6 * a), 2.6)
		"spin":
			var r := _wheel_r()
			if r > 0.5:
				var rot := t * 26.0
				draw_circle(Vector2.ZERO, r, Color(FUR_DK, 0.95))
				draw_circle(Vector2.ZERO, r * 0.82, Color(FUR, 0.95))
				for st: Array in _strands:  # 소용돌이치는 털결 (밝고 어두운 호)
					var rr := r * float(st[0])
					var a0 := float(st[1]) + rot * (1.2 - float(st[0]) * 0.5)
					var pts := Fx.arc_points(Vector2.ZERO, rr, a0, a0 + float(st[2]), 8)
					draw_polyline(pts, FUR_HI if int(float(st[3]) * 10.0) % 2 == 0 else FUR_DK, float(st[3]))
				draw_circle(Vector2.ZERO, r * 0.3, Color(INK, 0.95))  # 가운데 검은 구멍
				# 바퀴 테두리가 찢긴 털 조각처럼 튀어나온다
				for k in 10:
					var ang := rot * 0.8 + TAU * k / 10.0
					var p0 := Vector2.from_angle(ang) * r
					var p1 := Vector2.from_angle(ang + 0.25) * (r + 5.0)
					draw_line(p0, p1, Color(FUR_DK, 0.9), 2.2)
			# 흙 부스러기 (포물선)
			for b: Array in _bits:
				var u := clampf((t - float(b[3])) / 0.6, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0 or int(float(b[2]) * 10.0) % 3 != 0:
					continue
				var p := Vector2.from_angle(float(b[0])) * float(b[1]) * 0.45 * Fx.ease_out(u) + Vector2(0, 60.0 * u * u)
				draw_circle(p, float(b[2]) * 0.6, Color(FUR_DK, 0.9 * (1.0 - u)))
			# 바닥 긁힌 자국
			draw_line(-dir * 20.0 + Vector2(0, 14), dir * 24.0 + Vector2(0, 14), Color(INK, 0.5 * a), 3.0)


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	var side := dir.orthogonal()
	match kind:
		"dash":  # 몸 뒤로 늘어지는 하얀 청록 빛 자국
			var grow := Fx.ease_out(clampf(t / 0.15, 0.0, 1.0))
			var ln := 70.0 * grow
			Fx.streak(ci, Vector2.ZERO, -dir * ln, 14.0 * a, Color(TEAL, 0.5 * a))
			Fx.streak(ci, Vector2.ZERO, -dir * ln * 0.8, 7.0 * a, Color(TEAL_HI, 0.85 * a))
			for k in 4:
				var off := side * (k - 1.5) * 4.0
				Fx.streak(ci, off, off - dir * ln * (0.6 + 0.1 * k), 1.2, Color(TEAL_HI, 0.7 * a))
			Fx.glow(ci, Vector2.ZERO, 22.0, Color(TEAL, 0.45 * a))
			var u := clampf(t / 0.2, 0.0, 1.0)
			for k in 3:
				var x := dir * (6.0 + k * 4.0)
				var h := 16.0 * u * (1.0 - k * 0.2)
				Fx.streak(ci, x - side * h + Vector2(0, -2), x + side * h * 0.6, 1.2, Color(TEAL, 0.7 * a))
		"spin":
			var r := _wheel_r()
			if r > 0.5:
				Fx.ring(ci, Vector2.ZERO, r + 1.0, 2.0, Color(TEAL, 0.8))  # 털 바퀴 둘레의 청록 빛
				Fx.ring(ci, Vector2.ZERO, r * 1.35, 1.2, Color(TEAL, 0.35))
				Fx.glow(ci, Vector2.ZERO + Vector2.from_angle(t * 9.0) * r * 1.3, 10.0, Color(TEAL, 0.25))
			# 가로지르는 청록 베기선 두 줄
			var s := clampf((t - 0.05) / 0.12, 0.0, 1.0) * (1.0 - clampf((t - 0.45) / 0.3, 0.0, 1.0))
			if s > 0.0:
				for k in 2:
					var d := dir.rotated(-0.45 + k * 0.2)
					Fx.streak(ci, -d * 46.0 * s + side * (k * 6.0 - 3.0), d * 46.0 * s, 2.2, Color(TEAL_HI, 0.95))
					Fx.streak(ci, -d * 46.0 * s, d * 46.0 * s, 6.0, Color(TEAL, 0.35))
			# 청록 파편
			for b: Array in _bits:
				var u := clampf((t - float(b[3])) / 0.6, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0 or int(float(b[2]) * 10.0) % 3 == 0:
					continue
				var dd := Vector2.from_angle(float(b[0]))
				var p := dd * float(b[1]) * 0.45 * Fx.ease_out(u) + Vector2(0, 40.0 * u * u)
				Fx.shard(ci, p, dd, float(b[2]) * (1.0 - u * 0.5), Color(TEAL, 0.9 * (1.0 - u)))
