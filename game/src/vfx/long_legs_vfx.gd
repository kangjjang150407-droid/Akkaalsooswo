class_name LongLegsVfx
extends FxNode
## 키다리 요정 관련 연출 (사용자 제공 스킬 영상의 흐름을 참고해 새로 그림, 모양·색 세부는 게임 오리지널).
##  charge : 예비 동작 — 클로버를 쥔 손 앞에 초록 빛 알갱이가 소용돌이치며 모여 빛나는 구슬이 된다 (몸을 따라감)
##  kick   : 찌르기 — 긴 다리를 앞으로 곧게 뻗어 하얗게 타는 초록 궤적이 길게 뻗고, 끝에서 붉은 피가 터진다.
##           발밑에서 흙먼지가 뒤로 밀려나고, 돌 파편이 튀고, 바닥에 핏자국이 길게 남는다
##  drain  : 회복 — 출혈이 있던 대상에게서 핏방울이 키다리 요정 쪽으로 빨려 들어간다

const GREEN := Color(0.35, 1.0, 0.62)
const GREEN_HI := Color(0.85, 1.0, 0.9)
const BLOOD := Color(0.62, 0.04, 0.07)
const BLOOD_HI := Color(1.0, 0.18, 0.2)
const DUST := Color(0.48, 0.4, 0.3)
const ROCK := Color(0.42, 0.36, 0.32)
const INK := Color(0.03, 0.02, 0.02)
const HIP := Vector2(0, -30)  ## 찌르기 궤적 시작점 (요정 엉덩이 높이, 끝은 대상 몸통)

var kind := "kick"
var dir := Vector2.RIGHT
var reach := 60.0
var _bits: Array = []   ## [각도, 속도, 크기, 지연]
var _rocks: Array = []  ## [각도, 속도, 크기, 회전]
var _dust: Array = []   ## [x 비율, 반지름, 지연]
var _shook := false


static func spawn(parent: Node, k: String, at: Vector2, d: Vector2 = Vector2.RIGHT, reach_v: float = 60.0, dur: float = 0.8) -> LongLegsVfx:
	var v := LongLegsVfx.new()
	v.kind = k
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v.reach = reach_v
	v.global_position = at
	v.z_index = 22
	v.life = {"charge": dur, "kick": 1.15, "drain": 0.7}.get(k, 1.0)
	for i in 36:
		v._bits.append([randf() * TAU, randf_range(40.0, 170.0), randf_range(1.5, 4.0), randf_range(0.0, 0.18)])
	for i in 9:
		v._rocks.append([randf_range(-1.3, 1.3), randf_range(70.0, 170.0), randf_range(2.0, 4.0), randf() * TAU])
	for i in 7:
		v._dust.append([randf_range(-0.2, 0.9), randf_range(6.0, 12.0), randf_range(0.0, 0.12)])
	parent.add_child(v)
	match k:
		"charge":
			if Gfx.high:
				Sparks.burst(parent, at, GREEN, 10, 20.0, 60.0, 0.5, Vector2.ZERO, PI, 1.2, Vector2.ZERO)
		"kick":
			var tip := at + v.dir * reach_v
			Gfx.flash(parent, at + v.dir * reach_v * 0.4, GREEN, 1.2, 1.4, 0.2)
			Gfx.flash(parent, tip, BLOOD_HI, 1.4, 1.8, 0.35)
			if Gfx.high:
				Shockwave.spawn(parent, tip, 50.0, 0.02, 0.4)
				Sparks.burst(parent, tip, BLOOD_HI, 34, 60.0, 220.0, 0.55, v.dir, 1.1, 1.8, Vector2(0, 260))
				Sparks.burst(parent, at + v.dir * reach_v * 0.5, GREEN_HI, 16, 50.0, 160.0, 0.35, v.dir, 0.25, 1.3, Vector2.ZERO)
				Sparks.burst(parent, at + Vector2(0, 14), DUST, 12, 30.0, 90.0, 0.6, -v.dir, 0.5, 2.2, Vector2(0, 60))
		"drain":
			Gfx.flash(parent, at, BLOOD_HI, 0.8, 1.0, 0.25)
	return v


func _update(_delta: float) -> void:
	if kind == "kick" and not _shook and t >= 0.06:
		_shook = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 6.0)


func _fade() -> float:
	return 1.0 - clampf((t - life * 0.6) / (life * 0.4), 0.0, 1.0)


## 다리가 뻗는 정도 (0.1초 만에 끝까지, 0.4초 뒤부터 거둬들임)
func _ext() -> float:
	return Fx.ease_out(clampf(t / 0.1, 0.0, 1.0)) * (1.0 - clampf((t - 0.4) / 0.25, 0.0, 1.0))


func _draw_base() -> void:
	var a := _fade()
	var side := dir.orthogonal()
	match kind:
		"kick":
			var tip := dir * reach
			# 바닥에 길게 남는 핏자국 (어두운 바탕)
			var trail := clampf((t - 0.05) / 0.2, 0.0, 1.0)
			draw_line(tip * 0.35 + Vector2(0, 16), tip * (0.35 + 0.9 * trail) + Vector2(0, 16), Color(BLOOD.darkened(0.3), 0.75 * a), 2.6)
			draw_line(tip * 0.5 + Vector2(0, 18), tip * (0.5 + 0.7 * trail) + Vector2(0, 18), Color(BLOOD, 0.5 * a), 1.4)
			# 흙먼지 구름 (발밑에서 뒤로 밀려남)
			for dd: Array in _dust:
				var u := clampf((t - float(dd[2])) / 0.8, 0.0, 1.0)
				if u <= 0.0:
					continue
				var p := tip * float(dd[0]) * 0.6 - dir * 30.0 * Fx.ease_out(u) + Vector2(0, 14 - 6.0 * u)
				draw_circle(p, float(dd[1]) * (0.6 + 0.8 * u), Color(DUST.darkened(0.2), 0.55 * (1.0 - u)))
			# 붉은 피 터짐: 검붉은 덩어리 + 길게 튄 핏줄기
			var bu := clampf((t - 0.06) / 0.18, 0.0, 1.0)
			if bu > 0.0:
				var br := 18.0 * Fx.ease_out(bu) * a
				draw_circle(tip, br, Color(BLOOD.darkened(0.25), 0.8 * a))
				draw_circle(tip + side * 3.0, br * 0.6, Color(BLOOD, 0.9 * a))
				for k in 9:
					var ang := dir.angle() + (k - 4) * 0.32
					var ln := br * (1.4 + 0.6 * sin(k * 2.7))
					draw_line(tip, tip + Vector2.from_angle(ang) * ln, Color(BLOOD, 0.85 * a), 2.4)
			# 핏방울 (포물선)
			for b: Array in _bits:
				var u := clampf((t - 0.06 - float(b[3])) / 0.6, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0 or int(float(b[2]) * 10.0) % 2 != 0:
					continue
				var d2 := Vector2.from_angle(dir.angle() + (float(b[0]) - PI) * 0.4)
				var p := tip + d2 * float(b[1]) * 0.5 * Fx.ease_out(u) + Vector2(0, 70.0 * u * u)
				draw_circle(p, float(b[2]) * 0.55, Color(BLOOD, 0.95 * (1.0 - u)))
			# 튀는 돌 파편 (모난 조각)
			for r: Array in _rocks:
				var u := clampf((t - 0.05) / 0.75, 0.0, 1.0)
				if u >= 1.0:
					continue
				var d3 := Vector2.from_angle(dir.angle() + float(r[0]))
				var p := tip + d3 * float(r[1]) * 0.55 * Fx.ease_out(u) + Vector2(0, 90.0 * u * u - 10.0)
				var sz := float(r[2])
				var rot := float(r[3]) + u * 9.0
				var pts := PackedVector2Array()
				for k in 5:
					pts.append(p + Vector2.from_angle(rot + TAU * k / 5.0) * sz * (0.7 + 0.3 * ((k * 3) % 2)))
				draw_colored_polygon(pts, Color(ROCK, 0.95 * (1.0 - u * 0.6)))
				draw_polyline(pts + PackedVector2Array([pts[0]]), Color(INK, 0.9 * (1.0 - u * 0.6)), 1.0)
		"drain":  # 핏방울이 요정 쪽으로 빨려 감
			for b: Array in _bits:
				var u := clampf((t - float(b[3]) * 2.0) / 0.45, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0 or int(float(b[2]) * 10.0) % 3 != 0:
					continue
				var start := Vector2.from_angle(float(b[0])) * 10.0
				var p := start.lerp(dir * 40.0 + side * sin(float(b[0]) * 3.0) * 8.0, (u * u))
				draw_circle(p, float(b[2]) * 0.6 * (1.0 - u * 0.5), Color(BLOOD, 0.95))


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	var side := dir.orthogonal()
	match kind:
		"charge":  # 소용돌이치며 모여드는 초록 알갱이 → 빛나는 구슬
			var u := clampf(t / life, 0.0, 1.0)
			var orb := 3.0 + 6.0 * Fx.ease_out(u)
			Fx.glow(ci, Vector2.ZERO, orb * 3.2, Color(GREEN, 0.35 + 0.3 * u))
			Fx.glow(ci, Vector2.ZERO, orb, Color(GREEN_HI, 0.85))
			Fx.ring(ci, Vector2.ZERO, orb * 1.6 + 2.0 * sin(t * 18.0), 1.2, Color(GREEN, 0.6))
			for i in 12:
				var ph := TAU * i / 12.0 + t * 6.0
				var rr := 26.0 * (1.0 - fposmod(u * 2.2 + i * 0.083, 1.0))
				Fx.glow(ci, Vector2.from_angle(ph) * rr, 2.2, Color(GREEN_HI, 0.8))
		"kick":
			var e := _ext()
			var tip := dir * reach
			if e > 0.0:  # 엉덩이 높이에서 다리를 따라 비스듬히 내리뻗는 하얗게 타는 초록 궤적
				var o := HIP
				var te := o.lerp(tip, e)
				Fx.streak(ci, o, te, 16.0 * a, Color(GREEN, 0.4 * a))
				Fx.streak(ci, o, te, 7.0 * a, Color(GREEN_HI, 0.9 * a))
				var kd := (tip - o).normalized()
				var kn := kd.orthogonal()
				for k in 4:
					var off := kn * (k - 1.5) * 4.5
					Fx.streak(ci, o + off - kd * 10.0, o + off + (tip - o) * e * (0.7 + 0.08 * k), 1.2, Color(GREEN_HI, 0.75 * a))
				Fx.glow(ci, te, 14.0, Color(GREEN_HI, 0.7 * a))
			# 초록 빛 조각 (궤적 둘레)
			for b: Array in _bits:
				var u := clampf((t - float(b[3])) / 0.5, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0 or int(float(b[2]) * 10.0) % 3 != 0:
					continue
				var p := tip * (0.3 + 0.6 * fposmod(float(b[0]), 1.0)) + side * (float(b[1]) - 100.0) * 0.12 * Fx.ease_out(u)
				Fx.shard(ci, p, dir, float(b[2]) * (1.0 - u * 0.5), Color(GREEN, 0.9 * (1.0 - u)))
			# 피 터짐의 붉은 빛
			var bu := clampf((t - 0.06) / 0.18, 0.0, 1.0)
			if bu > 0.0:
				Fx.glow(ci, tip, 26.0 * a, Color(BLOOD_HI, 0.55 * a))
				Fx.ring(ci, tip, 10.0 + 26.0 * Fx.ease_out(bu), 2.0 * a, Color(BLOOD_HI, 0.7 * (1.0 - bu * 0.6) * a))
		"drain":
			Fx.glow(ci, Vector2.ZERO, 14.0 * a, Color(BLOOD_HI, 0.4 * a))
			Fx.streak(ci, Vector2.ZERO, dir * 40.0 * clampf(t / 0.3, 0.0, 1.0), 2.0, Color(BLOOD_HI, 0.6 * a))
