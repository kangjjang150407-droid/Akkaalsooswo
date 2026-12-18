class_name DansuVfx
extends FxNode
## 단수어 관련 연출 (사용자 제공 스킬 영상의 흐름을 참고해 새로 그림, 모양·색 세부는 게임 오리지널).
##  beam   : 공격 — 입 앞에 검붉은 가시 폭발 원이 터지고, 입에서 대상 쪽으로 굵은 피 광선이 뿜어졌다가 가늘어지며 사라진다.
##           광선 아래 바닥에는 핏자국이 남는다
##  charge : 혈사포 예고 — 양팔을 벌린 몸 앞으로 붉은 빛과 핏방울이 빨려 들어 모인다
##  cannon : 강력한 공격(혈사포) — 붉게 빛나는 가시 구체가 핏줄기 꼬리를 끌며 날아가 대상에서 붉은 파편으로 터진다

const RED := Color(1.0, 0.12, 0.14)
const RED_HI := Color(1.0, 0.5, 0.45)
const BLOOD := Color(0.42, 0.02, 0.05)
const BLOOD_MID := Color(0.62, 0.05, 0.08)
const INK := Color(0.06, 0.01, 0.02)

var kind := "beam"
var dir := Vector2.RIGHT
var length := 90.0
var _spikes: Array = []  ## [각도, 길이 배율, 굵기]
var _drops: Array = []   ## [거리 비율, 옆 오프셋, 크기, 지연]
var _shards: Array = []  ## [각도, 속도, 크기, 회전]
var _hit_done := false
var _burst_done := false


static func spawn(parent: Node, k: String, at: Vector2, d: Vector2 = Vector2.RIGHT, ln: float = 90.0, dur: float = 1.0) -> DansuVfx:
	var v := DansuVfx.new()
	v.kind = k
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v.length = maxf(20.0, ln)
	v.global_position = at
	v.z_index = 22
	v.life = {"beam": 1.15, "charge": dur, "cannon": 1.5}.get(k, 1.0)
	for i in 30:
		v._spikes.append([TAU * i / 30.0 + randf_range(-0.08, 0.08), randf_range(0.6, 1.35), randf_range(1.2, 3.2)])
	for i in 22:
		v._drops.append([randf(), randf_range(-8.0, 8.0), randf_range(1.2, 3.4), randf_range(0.0, 0.3)])
	for i in 26:
		v._shards.append([randf() * TAU, randf_range(50.0, 150.0), randf_range(3.0, 7.0), randf_range(-8.0, 8.0)])
	parent.add_child(v)
	match k:
		"beam":
			Gfx.flash(parent, at, RED, 1.6, 1.8, 0.35)
			if Gfx.high:
				Shockwave.spawn(parent, at, 46.0, 0.018, 0.4)
				Sparks.burst(parent, at, RED, 26, 60.0, 180.0, 0.5, Vector2.ZERO, PI, 1.6, Vector2(0, 160))
				Sparks.burst(parent, at + v.dir * v.length * 0.5, BLOOD_MID, 18, 30.0, 110.0, 0.6, v.dir, 0.5, 1.8, Vector2(0, 260))
		"charge":
			Gfx.flash(parent, at, RED, 0.9, 1.2, 0.3)
		"cannon":
			Gfx.flash(parent, at, RED, 1.5, 1.6, 0.3)
			if Gfx.high:
				Sparks.burst(parent, at, RED_HI, 18, 40.0, 140.0, 0.4, v.dir, 0.6, 1.4, Vector2(0, 120))
	return v


## 혈사포 구체가 대상에 닿는 시각 (초)
const CANNON_FLY := 0.34


func _update(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if kind == "beam" and not _hit_done and t >= 0.14:
		_hit_done = true
		var tip := global_position + dir * length
		Gfx.flash(get_parent(), tip, RED, 1.4, 1.6, 0.3)
		if Gfx.high:
			Sparks.burst(get_parent(), tip, RED, 30, 60.0, 200.0, 0.55, dir, 0.9, 1.8, Vector2(0, 220))
			Sparks.burst(get_parent(), tip, BLOOD_MID, 16, 20.0, 90.0, 0.7, Vector2.UP, PI, 2.2, Vector2(0, 260))
		if cam and cam.has_method("shake"):
			cam.call("shake", 4.0)
	elif kind == "cannon" and not _hit_done and t >= CANNON_FLY:
		_hit_done = true
		var at := global_position + dir * length
		Gfx.flash(get_parent(), at, RED, 2.4, 2.8, 0.5)
		if Gfx.high:
			Shockwave.spawn(get_parent(), at, 90.0, 0.03, 0.6)
			Sparks.burst(get_parent(), at, RED, 50, 80.0, 260.0, 0.7, Vector2.ZERO, PI, 2.2, Vector2(0, 180))
			Sparks.burst(get_parent(), at, RED_HI, 22, 100.0, 240.0, 0.45, Vector2.UP, 1.0, 1.4, Vector2(0, 240))
			Sparks.burst(get_parent(), at, BLOOD_MID, 24, 30.0, 120.0, 0.9, Vector2.UP, PI, 2.4, Vector2(0, 300))
		if cam and cam.has_method("shake"):
			cam.call("shake", 8.0)
	elif kind == "charge" and not _burst_done and t >= life * 0.5 and Gfx.high:
		_burst_done = true
		Sparks.burst(get_parent(), global_position, RED_HI, 14, 20.0, 60.0, 0.4, Vector2.UP, PI, 1.2, Vector2(0, -40))


func _fade() -> float:
	return 1.0 - clampf((t - life * 0.7) / (life * 0.3), 0.0, 1.0)


## 광선 굵기: 확 뿜어졌다가 0.55초부터 가늘어진다
func _beam_w() -> float:
	var grow := Fx.ease_out(clampf((t - 0.06) / 0.1, 0.0, 1.0))
	var thin := 1.0 - clampf((t - 0.55) / 0.4, 0.0, 1.0)
	return 11.0 * grow * thin * (1.0 + sin(t * 40.0) * 0.06)


func _beam_reach() -> float:
	return length * Fx.ease_out(clampf((t - 0.04) / 0.12, 0.0, 1.0), 2.0)


## 가시 폭발 원 (입 앞 / 혈사포 착탄): 반지름 r, 가시가 사방으로 뻗는다
func _spiky(ci: CanvasItem, c: Vector2, r: float, col: Color, base: bool) -> void:
	if r <= 0.5:
		return
	if base:
		draw_circle(c, r * 0.8, col)
	for s: Array in _spikes:
		var a := float(s[0])
		var p0 := c + Vector2.from_angle(a) * r * 0.55
		var p1 := c + Vector2.from_angle(a) * r * float(s[1])
		if base:
			draw_line(p0, p1, col, float(s[2]))
		else:
			Fx.streak(ci, p0, p1, float(s[2]) * 0.6, col)


func _draw_base() -> void:
	var a := _fade()
	var side := dir.orthogonal()
	match kind:
		"beam":
			# 바닥 핏자국 (광선 아래, 오래 남음)
			for dr: Array in _drops:
				var u := clampf((t - 0.15 - float(dr[3])) / 0.25, 0.0, 1.0)
				if u <= 0.0:
					continue
				var p := dir * length * float(dr[0]) + side * float(dr[1]) * 0.4 + Vector2(0, 16)
				Fx.ellipse(self, p, float(dr[2]) * 1.6 * u, Color(BLOOD, 0.8 * a), 0.4)
			# 광선 본체: 검붉은 굵은 줄기 + 안쪽 핏빛 결
			var w := _beam_w()
			var reach := _beam_reach()
			if w > 0.3:
				var pts := PackedVector2Array()
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in 13:
					var u := float(i) / 12.0
					pts.append(dir * reach * u + side * sin(u * 9.0 - t * 30.0) * 1.2)
					ws.append(w * (0.55 + 0.45 * u) * (1.0 + 0.15 * sin(u * 13.0 + t * 25.0)))
					cs.append(Color(BLOOD, 0.95))
				Fx.ribbon(self, pts, ws, cs)
				for k in 3:  # 안쪽 결 (흐르는 핏줄)
					var off := (k - 1) * w * 0.22
					var p0 := side * off + dir * fmod(t * 260.0 + k * 30.0, maxf(1.0, reach * 0.6))
					draw_line(p0, p0 + dir * reach * 0.35, Color(BLOOD_MID, 0.9), 2.0)
			# 입 앞 가시 폭발 원 (두 번 맥동)
			var pulse := Fx.ease_out(clampf(t / 0.12, 0.0, 1.0)) * (1.0 - clampf((t - 0.7) / 0.35, 0.0, 1.0))
			var r := 13.0 * pulse * (0.85 + 0.15 * absf(sin(t * 14.0)))
			_spiky(self, Vector2.ZERO, r, Color(BLOOD, 0.95), true)
			draw_circle(Vector2.ZERO, r * 0.5, Color(INK, 0.9 * pulse))
		"charge":
			var g := clampf(t / life, 0.0, 1.0)
			draw_circle(Vector2.ZERO, 6.0 + 8.0 * g, Color(BLOOD, 0.9))
			for dr: Array in _drops:  # 빨려 드는 핏방울
				var u := fmod(g * 2.0 + float(dr[0]), 1.0)
				var ang := float(dr[0]) * TAU * 3.0
				var p := Vector2.from_angle(ang) * (60.0 * (1.0 - u)) * Vector2(1.0, 0.7)
				draw_circle(p, float(dr[2]) * (0.5 + u * 0.5), Color(BLOOD_MID, 0.9 * u))
		"cannon":
			var u := clampf(t / CANNON_FLY, 0.0, 1.0)
			if u < 1.0:
				var p := dir * length * u + Vector2(0, -10.0 * sin(u * PI))
				# 핏줄기 꼬리
				var pts := PackedVector2Array()
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in 9:
					var uu := maxf(0.0, u - 0.045 * i)
					pts.append(dir * length * uu + Vector2(0, -10.0 * sin(uu * PI)) + side * sin(i * 1.7 + t * 30.0) * 2.0)
					ws.append(14.0 * (1.0 - i / 9.0))
					cs.append(Color(BLOOD, 0.9 * (1.0 - i / 10.0)))
				Fx.ribbon(self, pts, ws, cs)
				_spiky(self, p, 15.0, Color(BLOOD, 1.0), true)
				draw_circle(p, 10.0, Color(BLOOD_MID, 1.0))
			else:
				var e := clampf((t - CANNON_FLY) / 0.9, 0.0, 1.0)
				var at := dir * length
				# 바닥 핏자국
				Fx.ellipse(self, at + Vector2(0, 14), 30.0 * Fx.ease_out(minf(1.0, e * 3.0)), Color(BLOOD, 0.8 * a), 0.35)
				# 붉은 파편 (날카로운 결정 조각이 사방으로)
				for s: Array in _shards:
					var d := Vector2.from_angle(float(s[0]))
					var q := at + d * float(s[1]) * Fx.ease_out(e, 2.5) * 0.6 + Vector2(0, 40.0 * e * e)
					var sz := float(s[2]) * (1.0 - e * 0.7)
					var rot := float(s[3]) * e
					var dd := d.rotated(rot)
					var pts := PackedVector2Array([q + dd * sz * 1.6, q + dd.orthogonal() * sz * 0.5, q - dd * sz * 0.6, q - dd.orthogonal() * sz * 0.5])
					draw_colored_polygon(pts, Color(BLOOD_MID, 0.95 * (1.0 - e)))
				# 터지는 가시 원
				var r := 34.0 * Fx.ease_out(minf(1.0, e * 4.0)) * (1.0 - clampf((e - 0.35) / 0.4, 0.0, 1.0))
				_spiky(self, at, r, Color(BLOOD, 0.95), true)


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	var side := dir.orthogonal()
	match kind:
		"beam":
			var w := _beam_w()
			var reach := _beam_reach()
			if w > 0.3:  # 광선 테두리 빛 + 끝의 번짐
				Fx.streak(ci, side * w * 0.45, side * w * 0.3 + dir * reach, 2.0, Color(RED, 0.9))
				Fx.streak(ci, -side * w * 0.45, -side * w * 0.3 + dir * reach, 2.0, Color(RED, 0.9))
				Fx.streak(ci, Vector2.ZERO, dir * reach, w * 0.35, Color(RED, 0.35))
				Fx.glow(ci, dir * reach, w * 2.2, Color(RED, 0.45))
				for k in 6:
					Fx.glow(ci, dir * reach * (k / 5.0), w * 1.4, Color(RED, 0.12))
			var pulse := Fx.ease_out(clampf(t / 0.12, 0.0, 1.0)) * (1.0 - clampf((t - 0.7) / 0.35, 0.0, 1.0))
			var r := 13.0 * pulse * (0.85 + 0.15 * absf(sin(t * 14.0)))
			_spiky(ci, Vector2.ZERO, r * 1.05, Color(RED, 0.85), false)
			Fx.ring(ci, Vector2.ZERO, r * 0.8, 1.6, Color(RED_HI, 0.8 * pulse))
			Fx.ring(ci, Vector2.ZERO, r * 1.3, 1.0, Color(RED, 0.5 * pulse), 1.6, PI * 0.5)  # 세로로 긴 고리 (영상의 타원 고리)
			Fx.glow(ci, Vector2.ZERO, r * 2.0, Color(RED, 0.4 * pulse))
			for dr: Array in _drops:
				var u := clampf((t - 0.15 - float(dr[3])) / 0.25, 0.0, 1.0)
				if u > 0.0:
					var p := dir * length * float(dr[0]) + side * float(dr[1]) * 0.4 + Vector2(0, 16)
					Fx.ring(ci, p, float(dr[2]) * 1.6 * u, 0.7, Color(RED, 0.4 * a), 0.4)
		"charge":
			var g := clampf(t / life, 0.0, 1.0)
			Fx.glow(ci, Vector2.ZERO, 18.0 + 26.0 * g, Color(RED, 0.4 + 0.4 * g))
			Fx.ring(ci, Vector2.ZERO, 6.0 + 8.0 * g, 1.4, Color(RED_HI, 0.9))
			Fx.ring(ci, Vector2.ZERO, 40.0 * (1.0 - fmod(t * 1.8, 1.0)), 1.2, Color(RED, 0.6 * fmod(t * 1.8, 1.0)))
			for dr: Array in _drops:
				var u := fmod(g * 2.0 + float(dr[0]), 1.0)
				var ang := float(dr[0]) * TAU * 3.0
				var p := Vector2.from_angle(ang) * (60.0 * (1.0 - u)) * Vector2(1.0, 0.7)
				Fx.streak(ci, p, p * 0.8, 1.2, Color(RED, 0.7 * u))
		"cannon":
			var u := clampf(t / CANNON_FLY, 0.0, 1.0)
			if u < 1.0:
				var p := dir * length * u + Vector2(0, -10.0 * sin(u * PI))
				Fx.glow(ci, p, 34.0, Color(RED, 0.7))
				Fx.ring(ci, p, 12.0, 2.4, Color(RED_HI, 1.0))
				_spiky(ci, p, 17.0, Color(RED, 0.95), false)
				for i in range(1, 7):
					var uu := maxf(0.0, u - 0.05 * i)
					Fx.glow(ci, dir * length * uu + Vector2(0, -10.0 * sin(uu * PI)), 14.0 - i, Color(RED, 0.3))
			else:
				var e := clampf((t - CANNON_FLY) / 0.9, 0.0, 1.0)
				var at := dir * length
				Fx.glow(ci, at, 70.0 * (1.0 - e * 0.6), Color(RED, 0.6 * (1.0 - e)))
				Fx.ring(ci, at, 20.0 + 50.0 * Fx.ease_out(e), 2.2, Color(RED_HI, 0.9 * (1.0 - e)))
				var r := 34.0 * Fx.ease_out(minf(1.0, e * 4.0)) * (1.0 - clampf((e - 0.35) / 0.4, 0.0, 1.0))
				_spiky(ci, at, r * 1.1, Color(RED, 0.9), false)
				for s: Array in _shards:
					var d := Vector2.from_angle(float(s[0]))
					var q := at + d * float(s[1]) * Fx.ease_out(e, 2.5) * 0.6 + Vector2(0, 40.0 * e * e)
					Fx.streak(ci, q, q - d * float(s[2]) * 1.4, 1.0, Color(RED_HI, 0.8 * (1.0 - e)))
