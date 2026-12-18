class_name SpiralVfx
extends FxNode
## 경멸의 나선 관련 연출 (사용자 제공 스킬 영상의 흐름을 참고해 새로 그림, 모양·색 세부는 게임 오리지널).
##  attack     : 금빛 가지를 펼친 뒤 금빛·주황 광선 여러 줄이 대상에게 꽂히고, 이어 금빛 불덩이 분사, 대상 아래 핏자국
##  gaze       : 시선 +1 — 단테 머리 위에 금빛 가시 눈이 떠서 붉은 눈동자가 깜빡인다
##  gaze_burst : 시선 7 — 눈이 찢어지며 피가 터져 나온다 (출혈)
##  all_seeing : 전부를 보는 시선 — 큰 금빛 눈이 열리고 가시 고리가 단테를 둘러싼다 (30초 고정 피해 때도)
##  awaken     : 경멸의 나선 체력 30% 이하 — 금빛 가지와 검은 날개 그림자가 펼쳐지며 붉게 번쩍인다

const GOLD := Color(1.0, 0.78, 0.25)
const GOLD_HI := Color(1.0, 0.95, 0.55)
const EMBER := Color(1.0, 0.45, 0.12)
const BLOOD := Color(0.85, 0.06, 0.08)
const BLOOD_DK := Color(0.3, 0.02, 0.03)
const INK := Color(0.05, 0.03, 0.02)

var kind := "attack"
var dir := Vector2.RIGHT
var reach := 120.0
var _rays: Array = []    ## [각도 오프셋, 시작 옆 거리, 굵기, 지연]
var _bits: Array = []    ## [각도, 거리, 크기, 속도]
var _hit_done := false


static func spawn(parent: Node, k: String, at: Vector2, d: Vector2 = Vector2.RIGHT, r: float = 120.0) -> SpiralVfx:
	var v := SpiralVfx.new()
	v.kind = k
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v.reach = r
	v.global_position = at
	v.z_index = 23
	v.life = {"attack": 1.5, "gaze": 0.9, "gaze_burst": 1.0, "all_seeing": 1.6, "awaken": 1.4}.get(k, 1.0)
	for i in 6:
		v._rays.append([randf_range(-0.05, 0.05), (i - 2.5) * 5.0, randf_range(1.6, 3.2), i * 0.03])
	for i in 30:
		v._bits.append([randf() * TAU, randf_range(10.0, 50.0), randf_range(1.0, 2.6), randf_range(0.6, 1.4)])
	parent.add_child(v)
	match k:
		"attack":
			Gfx.flash(parent, at + Vector2(0, -20), GOLD, 1.3, 1.6, 0.3)
		"gaze":
			Gfx.flash(parent, at, GOLD, 0.6, 0.8, 0.2)
		"gaze_burst":
			Gfx.flash(parent, at, BLOOD, 1.4, 1.6, 0.3)
			if Gfx.high:
				Shockwave.spawn(parent, at, 40.0, 0.016, 0.4)
				Sparks.burst(parent, at, BLOOD, 30, 50.0, 150.0, 0.6, Vector2.UP, PI, 1.8, Vector2(0, 260))
		"all_seeing":
			Gfx.flash(parent, at + Vector2(0, -30), GOLD, 1.2, 1.7, 0.45)
			if Gfx.high:
				Shockwave.spawn(parent, at, 70.0, 0.02, 0.55)
				Sparks.burst(parent, at + Vector2(0, -30), GOLD, 28, 40.0, 130.0, 0.7, Vector2.ZERO, PI, 1.6, Vector2(0, 60))
		"awaken":
			Gfx.flash(parent, at, BLOOD, 2.0, 2.4, 0.5)
			if Gfx.high:
				Shockwave.spawn(parent, at, 90.0, 0.024, 0.6)
				Sparks.burst(parent, at, GOLD, 40, 60.0, 180.0, 0.8, Vector2.ZERO, PI, 1.8, Vector2(0, 80))
	return v


func _update(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if kind == "attack" and not _hit_done and t >= 0.25:  # 광선이 꽂히는 순간
		_hit_done = true
		var tip := global_position + dir * reach * 0.92 + Vector2(0, -6)
		Gfx.flash(get_parent(), tip, GOLD, 1.2, 1.5, 0.3)
		if Gfx.high:
			Shockwave.spawn(get_parent(), tip, 50.0, 0.018, 0.45)
			Sparks.burst(get_parent(), tip, EMBER, 30, 60.0, 190.0, 0.55, -dir, 1.0, 1.6, Vector2(0, 200))
			Sparks.burst(get_parent(), tip, BLOOD, 20, 40.0, 130.0, 0.6, Vector2.UP, PI, 1.6, Vector2(0, 260))
		if cam and cam.has_method("shake"):
			cam.call("shake", 4.0)
	elif not _hit_done and kind in ["all_seeing", "awaken", "gaze_burst"]:
		_hit_done = true
		if cam and cam.has_method("shake"):
			cam.call("shake", {"all_seeing": 3.5, "awaken": 6.0, "gaze_burst": 2.5}[kind])


func _fade() -> float:
	return 1.0 - clampf((t - life * 0.7) / (life * 0.3), 0.0, 1.0)


## 꺾이며 뻗는 가시 가지 (점 목록)
func _branch(from: Vector2, ang: float, ln: float, seed_v: int) -> PackedVector2Array:
	var pts := PackedVector2Array([from])
	var p := from
	var a := ang
	for i in 4:
		p += Vector2.from_angle(a) * ln * 0.25
		pts.append(p)
		a += sin(seed_v * 1.7 + i * 2.3) * 0.7
	return pts


## 어두운 본체: 핏자국·검은 가지 외곽·검은 날개 그림자
func _draw_base() -> void:
	var a := _fade()
	match kind:
		"attack":
			var tip := dir * reach * 0.92
			var pool := Fx.ease_out(clampf((t - 0.3) / 0.4, 0.0, 1.0))
			if pool > 0.0:  # 대상 아래 길게 번진 핏자국
				Fx.ellipse(self, tip + Vector2(6, 10), 20.0 * pool, Color(BLOOD_DK, 0.85 * a), 0.25)
				Fx.ellipse(self, tip + Vector2(2, 10), 12.0 * pool, Color(BLOOD, 0.6 * a), 0.25)
			var open := Fx.ease_out(clampf(t / 0.22, 0.0, 1.0)) * (1.0 - clampf((t - 0.9) / 0.4, 0.0, 1.0))
			for k in 5:  # 펼친 가시 가지의 검은 외곽
				var pts := _branch(Vector2(0, -22), -PI * 0.5 + (k - 2) * 0.45 - dir.x * 0.4, 36.0 * open, k)
				draw_polyline(pts, Color(INK, 0.9 * a), 3.4)
			if t > 0.45 and t < 1.1:  # 날개 그림자
				var wg := Fx.ease_out(clampf((t - 0.45) / 0.2, 0.0, 1.0)) * (1.0 - clampf((t - 0.85) / 0.25, 0.0, 1.0))
				Fx.tri(self, Vector2(0, -24), Vector2(-dir.x * 34.0, -60.0) * wg + Vector2(0, -24) * (1.0 - wg), Vector2(-dir.x * 10.0, -10.0), Color(INK, 0.85 * wg), Color(INK, 0.2 * wg), Color(INK, 0.6 * wg))
		"gaze_burst":
			for b: Array in _bits:
				var u := clampf(t * float(b[3]) * 1.6, 0.0, 1.0)
				var p := Vector2.from_angle(float(b[0])) * float(b[1]) * Fx.ease_out(u) + Vector2(0, 40.0 * u * u - 10.0)
				draw_circle(p, float(b[2]) * (1.0 - u * 0.6), Color(BLOOD_DK, 0.9 * (1.0 - u)))
			Fx.ellipse(self, Vector2(0, 12), 16.0 * Fx.ease_out(clampf(t / 0.4, 0.0, 1.0)), Color(BLOOD_DK, 0.8 * a), 0.35)
		"all_seeing", "awaken":
			var g := Fx.ease_out(clampf(t / 0.35, 0.0, 1.0))
			var n := 10 if kind == "all_seeing" else 14
			var rr := (30.0 if kind == "all_seeing" else 46.0) * g
			for k in n:  # 둘러싼 가시 고리의 검은 가지
				var ang := TAU * k / n + t * 0.6
				var pts := _branch(Vector2.from_angle(ang) * rr * 0.6, ang, rr * 0.8, k)
				draw_polyline(pts, Color(INK, 0.85 * a), 3.0)
			if kind == "awaken":  # 양쪽으로 펼쳐지는 검은 날개
				for sd: float in [-1.0, 1.0]:
					Fx.tri(self, Vector2(0, -6), Vector2(sd * 70.0, -50.0) * g, Vector2(sd * 40.0, 16.0) * g, Color(INK, 0.9 * a), Color(INK, 0.25 * a), Color(INK, 0.5 * a))


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	match kind:
		"attack":
			var open := Fx.ease_out(clampf(t / 0.22, 0.0, 1.0)) * (1.0 - clampf((t - 0.9) / 0.4, 0.0, 1.0))
			for k in 5:  # 금빛 가지 (검은 외곽 위)
				var pts := _branch(Vector2(0, -22), -PI * 0.5 + (k - 2) * 0.45 - dir.x * 0.4, 36.0 * open, k)
				for i in pts.size() - 1:
					Fx.streak(ci, pts[i], pts[i + 1], 1.6, Color(GOLD if i < 3 else EMBER, 0.9 * a))
			var side := dir.orthogonal()
			var src := Vector2(0, -22)
			var tip := dir * reach * 0.92 + Vector2(0, -6)
			for r: Array in _rays:  # 광선: 발사 → 꽂힘 → 가늘어지며 사라짐
				var u := clampf((t - 0.12 - float(r[3])) / 0.13, 0.0, 1.0)
				var fade := 1.0 - clampf((t - 0.5) / 0.45, 0.0, 1.0)
				if u <= 0.0 or fade <= 0.0:
					continue
				var s0 := src + side * float(r[1])
				var e := s0.lerp(tip + side * float(r[1]) * 0.15, u)
				Fx.streak(ci, s0, e, float(r[2]) * 3.2 * fade, Color(EMBER, 0.45 * fade))
				Fx.streak(ci, s0, e, float(r[2]) * fade, Color(GOLD_HI, 0.95 * fade))
			var fb := clampf((t - 0.5) / 0.35, 0.0, 1.0)  # 이어지는 금빛 불덩이 분사
			if fb > 0.0 and fb < 1.0:
				var p := src.lerp(tip, Fx.ease_out(fb))
				Fx.glow(ci, p, 22.0 * (1.0 - fb * 0.4), Color(EMBER, 0.7 * (1.0 - fb)))
				Fx.glow(ci, p, 11.0, Color(GOLD_HI, 0.95 * (1.0 - fb)))
				Fx.streak(ci, p - dir * 30.0, p, 9.0 * (1.0 - fb), Color(GOLD, 0.7 * (1.0 - fb)))
			if t > 0.25:  # 꽂힌 자리의 빛
				var h := 1.0 - clampf((t - 0.25) / 0.6, 0.0, 1.0)
				Fx.glow(ci, tip, 34.0 * h, Color(EMBER, 0.55 * h))
				Fx.ring(ci, tip, 10.0 + 22.0 * (1.0 - h), 1.6, Color(GOLD_HI, 0.8 * h))
		"gaze":
			var g := Fx.ease_out(clampf(t / 0.2, 0.0, 1.0))
			_eye(ci, Vector2.ZERO, 8.0 * g, a, t * 6.0)
		"gaze_burst":
			var g := Fx.ease_out(clampf(t / 0.2, 0.0, 1.0))
			Fx.glow(ci, Vector2.ZERO, 34.0 * g, Color(BLOOD, 0.6 * a))
			Fx.ring(ci, Vector2.ZERO, 26.0 * g, 2.0, Color(1.0, 0.3, 0.25, 0.8 * a))
			_eye(ci, Vector2(0, -22), 10.0 * (1.0 - clampf(t / 0.5, 0.0, 1.0)), a, 0.0)
		"all_seeing", "awaken":
			var g := Fx.ease_out(clampf(t / 0.35, 0.0, 1.0))
			var n := 10 if kind == "all_seeing" else 14
			var rr := (30.0 if kind == "all_seeing" else 46.0) * g
			Fx.glow(ci, Vector2.ZERO, rr * 1.5, Color(GOLD if kind == "all_seeing" else BLOOD, 0.45 * a))
			Fx.ring(ci, Vector2.ZERO, rr, 2.0, Color(GOLD_HI, 0.85 * a), 0.6)
			for k in n:
				var ang := TAU * k / n + t * 0.6
				var pts := _branch(Vector2.from_angle(ang) * rr * 0.6, ang, rr * 0.8, k)
				for i in pts.size() - 1:
					Fx.streak(ci, pts[i], pts[i + 1], 1.4, Color(GOLD if i < 3 else EMBER, 0.85 * a))
			if kind == "all_seeing":
				_eye(ci, Vector2(0, -34), 16.0 * g, a, t * 3.0)
			for b: Array in _bits:
				var r: float = float(b[1]) * Fx.ease_out(clampf(t * float(b[3]), 0.0, 1.0))
				Fx.star(ci, Vector2.from_angle(float(b[0]) + t) * r, float(b[2]), Color(GOLD_HI, 0.7 * a))


## 금빛 가시 눈: 아몬드 윤곽 + 붉은 눈동자 + 위아래 가시
func _eye(ci: CanvasItem, c: Vector2, r: float, a: float, blink: float) -> void:
	if r <= 0.3:
		return
	var open := 0.45 + 0.15 * sin(blink)
	Fx.glow(ci, c, r * 2.2, Color(GOLD, 0.4 * a))
	Fx.ring(ci, c, r, 1.6, Color(GOLD_HI, 0.95 * a), open)
	Fx.ellipse(ci, c, r * 0.36, Color(1.0, 0.15, 0.1, 0.95 * a))
	Fx.ellipse(ci, c, r * 0.14, Color(1, 0.9, 0.8, a))
	for k in 5:  # 가시
		var x := (k - 2) * r * 0.4
		Fx.streak(ci, c + Vector2(x, -r * open), c + Vector2(x * 1.3, -r * (open + 0.6)), 1.2, Color(GOLD, 0.85 * a))
		Fx.streak(ci, c + Vector2(x, r * open), c + Vector2(x * 1.2, r * (open + 0.4)), 1.0, Color(EMBER, 0.7 * a))
