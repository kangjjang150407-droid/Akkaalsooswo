class_name PearlVfx
extends FxNode
## 걷는 진주 관련 연출 (참고 영상을 보고 그린 절차적 연출, 모양·색 세부는 게임 오리지널).
##  attack : 걷는 진주 공격 — 껍데기에서 초록 점액이 솟구쳐 대상을 덮어 삼키고, 앞쪽으로 큰 점액 분사가 터진 뒤
##           바닥에 초록 웅덩이가 남는다 (어두운 점액 덩어리 + 밝은 테두리 / 가산 빛)
##  larva  : 녹색 유충 10 이상 — 몸에서 초록 유충들이 꿈틀거리며 터져 나와 흩어진다 (정신력 피해)
##  venom  : 생체 맹독 바이알 — 쓰러진 적에게서 초록 독액 방울이 포물선을 그리며 다른 적에게 날아가 터진다

const SLIME := Color(0.45, 0.95, 0.3)
const SLIME_HI := Color(0.8, 1.0, 0.55)
const GOO := Color(0.1, 0.24, 0.06)
const GOO_MID := Color(0.2, 0.45, 0.1)
const WORM := Color(0.12, 0.2, 0.06)

var kind := "attack"
var dir := Vector2.RIGHT
var reach := 46.0
var target := Vector2.ZERO  ## venom: 날아갈 곳 (자기 좌표 기준)
var _blobs: Array = []   ## [각도 오프셋, 속도, 크기, 지연]
var _drops: Array = []   ## 웅덩이 둘레 방울 [각도, 거리, 크기]
var _worms: Array = []   ## larva: [각도, 거리, 굵기, 위상]
var _hit_done := false


static func spawn(parent: Node, k: String, at: Vector2, d: Vector2 = Vector2.RIGHT, r: float = 46.0, to: Vector2 = Vector2.ZERO) -> PearlVfx:
	var v := PearlVfx.new()
	v.kind = k
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v.reach = r
	v.global_position = at
	v.target = to - at
	v.z_index = 22
	v.life = {"attack": 1.9, "larva": 1.1, "venom": 0.9}.get(k, 1.0)
	for i in 34:
		v._blobs.append([randf_range(-0.5, 0.5), randf_range(0.6, 1.25), randf_range(2.0, 5.5), randf_range(0.0, 0.18)])
	for i in 14:
		v._drops.append([randf() * TAU, randf_range(0.7, 1.15), randf_range(1.5, 3.5)])
	for i in 9:
		v._worms.append([randf() * TAU, randf_range(14.0, 34.0), randf_range(3.2, 4.6), randf() * TAU])
	parent.add_child(v)
	match k:
		"attack":
			Gfx.flash(parent, at + v.dir * r * 0.8, SLIME, 1.5, 1.9, 0.35)
			if Gfx.high:
				Shockwave.spawn(parent, at + v.dir * r * 0.8, 48.0, 0.016, 0.45)
				Sparks.burst(parent, at + Vector2(0, -14), SLIME, 22, 40.0, 120.0, 0.55, Vector2.UP, 0.7, 1.8, Vector2(0, 220))
		"larva":
			Gfx.flash(parent, at, SLIME, 1.3, 1.6, 0.3)
			if Gfx.high:
				Shockwave.spawn(parent, at, 40.0, 0.014, 0.4)
				Sparks.burst(parent, at, SLIME, 24, 40.0, 130.0, 0.6, Vector2.UP, PI, 1.6, Vector2(0, 160))
		"venom":
			Gfx.flash(parent, at, SLIME, 0.9, 1.2, 0.25)
			if Gfx.high:
				Sparks.burst(parent, at, SLIME, 12, 30.0, 90.0, 0.4, Vector2.UP, 1.0, 1.4, Vector2(0, 160))
	return v


func _update(_delta: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if kind == "attack" and not _hit_done and t >= 0.22:  # 분사가 터지는 순간
		_hit_done = true
		var tip := global_position + dir * reach * 0.85
		Gfx.flash(get_parent(), tip, SLIME_HI, 1.8, 2.2, 0.3)
		if Gfx.high:
			Shockwave.spawn(get_parent(), tip, 62.0, 0.02, 0.5)
			Sparks.burst(get_parent(), tip, SLIME, 40, 60.0, 200.0, 0.7, dir, 0.9, 2.0, Vector2(0, 260))
			Sparks.burst(get_parent(), tip, SLIME_HI, 18, 30.0, 120.0, 0.5, Vector2.UP, PI, 1.4, Vector2(0, 200))
		if cam and cam.has_method("shake"):
			cam.call("shake", 4.5)
	elif kind == "venom" and not _hit_done and t >= life * 0.55:
		_hit_done = true
		var at := global_position + target
		Gfx.flash(get_parent(), at, SLIME, 1.3, 1.6, 0.3)
		if Gfx.high:
			Shockwave.spawn(get_parent(), at, 36.0, 0.014, 0.4)
			Sparks.burst(get_parent(), at, SLIME, 22, 40.0, 140.0, 0.5, Vector2.UP, PI, 1.6, Vector2(0, 200))
		if cam and cam.has_method("shake"):
			cam.call("shake", 2.0)
	elif kind == "larva" and not _hit_done:
		_hit_done = true
		if cam and cam.has_method("shake"):
			cam.call("shake", 3.0)


## 분사 구름 덩어리들: [위치, 반지름, 알파]. 입구에서 앞쪽으로 부풀며 밀려나간다
func _lobes() -> Array:
	var out: Array = []
	var u := clampf((t - 0.18) / 0.5, 0.0, 1.0)
	if u <= 0.0 or u >= 1.0:
		return out
	var tip := dir * reach * 0.85
	var side := dir.orthogonal()
	var fade := 1.0 - clampf((u - 0.55) / 0.45, 0.0, 1.0)
	for k in 9:
		var along := float(k) / 8.0
		var dist := 8.0 + along * 70.0 * Fx.ease_out(u, 2.0)
		var off := side * sin(k * 2.1) * (4.0 + along * 14.0) * u
		var r := (5.0 + along * 9.0) * (0.6 + 0.4 * u)
		out.append([tip + dir * dist + off + Vector2(0, -6.0 - along * 4.0), r, fade])
	return out


func _fade() -> float:
	return 1.0 - clampf((t - life * 0.72) / (life * 0.28), 0.0, 1.0)


## 공격: 덮어 삼키는 점액 돔 + 분사 원뿔 + 웅덩이 (어두운 본체)
func _draw_base() -> void:
	var a := _fade()
	match kind:
		"attack":
			var tip := dir * reach * 0.85
			var side := dir.orthogonal()
			# 웅덩이 (바닥, 오래 남음)
			var pool := Fx.ease_out(clampf((t - 0.25) / 0.4, 0.0, 1.0))
			if pool > 0.0:
				Fx.ellipse(self, tip + Vector2(0, 10), 24.0 * pool, Color(GOO, 0.85 * a), 0.38)
				Fx.ellipse(self, tip + Vector2(4, 10), 16.0 * pool, Color(GOO_MID, 0.75 * a), 0.36)
				for dr: Array in _drops:
					var p := tip + Vector2(0, 10) + Vector2(cos(float(dr[0])), sin(float(dr[0])) * 0.38) * 26.0 * float(dr[1]) * pool
					draw_circle(p, float(dr[2]) * pool, Color(GOO, 0.85 * a))
			# 껍데기에서 대상까지 솟구치는 점액 줄기
			var surge := clampf(t / 0.2, 0.0, 1.0)
			var gone := clampf((t - 0.45) / 0.35, 0.0, 1.0)
			if gone < 1.0:
				var pts := PackedVector2Array()
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in 11:
					var u := float(i) / 10.0 * surge
					var p := dir * reach * 0.85 * u + Vector2(0, -14.0 * sin(u * PI) - 10.0 * (1.0 - u))
					p += side * sin(u * 7.0 + t * 12.0) * 2.0
					pts.append(p)
					ws.append((8.0 + 5.0 * sin(u * PI)) * (1.0 - gone))
					cs.append(Color(GOO_MID, 0.92 * (1.0 - gone)))
				Fx.ribbon(self, pts, ws, cs)
			# 대상을 덮어 삼키는 돔
			var eng := Fx.ease_out(clampf((t - 0.1) / 0.2, 0.0, 1.0)) * (1.0 - clampf((t - 0.7) / 0.4, 0.0, 1.0))
			if eng > 0.0:
				var wob := 1.0 + sin(t * 30.0) * 0.06
				Fx.ellipse(self, tip + Vector2(0, -6), 15.0 * eng * wob, Color(GOO, 0.9 * a), 1.15)
				Fx.ellipse(self, tip + Vector2(-3, -10), 9.0 * eng, Color(GOO_MID, 0.8 * a), 1.1)
				for k in 6:  # 흘러내리는 점액
					var x := (k - 2.5) * 5.0
					var drip := 6.0 + 10.0 * clampf((t - 0.3 - k * 0.04) / 0.5, 0.0, 1.0)
					draw_line(tip + Vector2(x, 4), tip + Vector2(x, 4 + drip * eng), Color(GOO, 0.9 * a), 2.6)
					draw_circle(tip + Vector2(x, 4 + drip * eng), 1.8, Color(GOO, 0.9 * a))
			# 앞쪽으로 뿜어지는 점액 구름 (겹친 덩어리: 어두운 바탕 + 중간색 안쪽)
			for L: Array in _lobes():
				Fx.ellipse(self, L[0], L[1], Color(GOO, 0.92 * float(L[2])), 0.75)
				Fx.ellipse(self, (L[0] as Vector2) + Vector2(-1, -float(L[1]) * 0.25), float(L[1]) * 0.7, Color(GOO_MID, 0.85 * float(L[2])), 0.7)
			# 앞쪽으로 터지는 점액 덩어리
			for b: Array in _blobs:
				var u := clampf((t - 0.22 - float(b[3])) / 0.55, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var d := dir.rotated(float(b[0]))
				var p := tip + d * 70.0 * float(b[1]) * Fx.ease_out(u, 2.0) + Vector2(0, 40.0 * u * u - 8.0)
				draw_circle(p, float(b[2]) * (1.0 - u * 0.5), Color(GOO, 0.9 * (1.0 - u)))
		"larva":
			for w: Array in _worms:
				var u := Fx.ease_out(clampf(t / 0.5, 0.0, 1.0), 2.0)
				var ang: float = float(w[0])
				var base := Vector2(cos(ang), sin(ang) * 0.7) * float(w[1]) * u
				var pts := PackedVector2Array()
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in 7:
					var s := float(i) / 6.0
					var along := Vector2(cos(ang), sin(ang) * 0.7) * (s * 14.0)
					var wig := Vector2(-sin(ang), cos(ang)) * sin(s * 6.0 + t * 14.0 + float(w[3])) * 2.0
					pts.append(base - along + wig)
					ws.append(float(w[2]) * (1.0 - s * 0.5))
					cs.append(Color(WORM, 0.95 * a))
				Fx.ribbon(self, pts, ws, cs)
			Fx.ellipse(self, Vector2(0, 8), 16.0 * Fx.ease_out(clampf(t / 0.3, 0.0, 1.0)), Color(GOO, 0.7 * a), 0.4)
		"venom":
			var u := clampf(t / (life * 0.55), 0.0, 1.0)
			if u < 1.0:
				var p := target * u + Vector2(0, -36.0 * sin(u * PI))
				draw_circle(p, 7.0, Color(GOO, 0.95))
				draw_circle(p + Vector2(-1.5, -1.5), 4.0, Color(GOO_MID, 0.95))
				for k in 6:  # 꼬리 방울
					var uu := maxf(0.0, u - 0.05 * (k + 1))
					draw_circle(target * uu + Vector2(0, -36.0 * sin(uu * PI)), 5.0 - k * 0.7, Color(GOO_MID, 0.8))
			else:
				var s := Fx.ease_out(clampf((t - life * 0.55) / 0.25, 0.0, 1.0))
				Fx.ellipse(self, target + Vector2(0, 6), 14.0 * s, Color(GOO, 0.8 * a), 0.4)


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	match kind:
		"attack":
			var tip := dir * reach * 0.85
			var surge := clampf(t / 0.2, 0.0, 1.0)
			var gone := clampf((t - 0.45) / 0.35, 0.0, 1.0)
			# 껍데기 입구에서 새는 빛
			Fx.glow(ci, Vector2(0, -14), 26.0 * (1.0 - gone), Color(SLIME, 0.55 * (1.0 - gone)))
			if gone < 1.0:  # 점액 줄기 테두리
				var prev := Vector2(0, -10)
				for i in range(1, 11):
					var u := float(i) / 10.0 * surge
					var p := dir * reach * 0.85 * u + Vector2(0, -14.0 * sin(u * PI) - 10.0 * (1.0 - u))
					Fx.streak(ci, prev, p, 2.2, Color(SLIME_HI, 0.7 * (1.0 - gone)))
					prev = p
			var eng := Fx.ease_out(clampf((t - 0.1) / 0.2, 0.0, 1.0)) * (1.0 - clampf((t - 0.7) / 0.4, 0.0, 1.0))
			if eng > 0.0:
				Fx.ring(ci, tip + Vector2(0, -6), 15.0 * eng, 1.6, Color(SLIME_HI, 0.85 * a), 1.15)
				Fx.glow(ci, tip + Vector2(0, -6), 22.0 * eng, Color(SLIME, 0.22 * a))
				Fx.ellipse(ci, tip + Vector2(-5, -14), 3.0 * eng, Color(1, 1, 0.9, 0.7 * a))  # 반들거리는 하이라이트
			# 분사: 덩어리진 점액 구름의 밝은 윤곽 (본체는 _draw_base)
			for L: Array in _lobes():
				Fx.ring(ci, L[0], L[1], 1.6, Color(SLIME_HI, 0.85 * float(L[2])), 0.75)
				Fx.glow(ci, L[0], float(L[1]) * 1.3, Color(SLIME, 0.18 * float(L[2])))
			for b: Array in _blobs:
				var u := clampf((t - 0.22 - float(b[3])) / 0.55, 0.0, 1.0)
				if u <= 0.0 or u >= 1.0:
					continue
				var d := dir.rotated(float(b[0]))
				var p := tip + d * 70.0 * float(b[1]) * Fx.ease_out(u, 2.0) + Vector2(0, 40.0 * u * u - 8.0)
				Fx.ring(ci, p, float(b[2]) * (1.0 - u * 0.5), 1.0, Color(SLIME_HI, 0.8 * (1.0 - u)))
			var pool := Fx.ease_out(clampf((t - 0.25) / 0.4, 0.0, 1.0))
			if pool > 0.0:  # 웅덩이 테두리와 거품
				Fx.ring(ci, tip + Vector2(0, 10), 24.0 * pool, 1.4, Color(SLIME, 0.75 * a), 0.38)
				Fx.glow(ci, tip + Vector2(0, 10), 30.0 * pool, Color(SLIME, 0.25 * a))
				for k in 5:
					var bp := tip + Vector2(sin(k * 2.3) * 16.0, 10.0 + cos(k * 1.7) * 4.0)
					var bub := fmod(t * 1.6 + k * 0.37, 1.0)
					Fx.ring(ci, bp, 1.0 + bub * 2.2, 0.8, Color(SLIME_HI, 0.7 * (1.0 - bub) * a))
		"larva":
			var g := Fx.ease_out(clampf(t / 0.25, 0.0, 1.0))
			Fx.glow(ci, Vector2.ZERO, 38.0 * g, Color(SLIME, 0.5 * a))
			Fx.ring(ci, Vector2.ZERO, 30.0 * g, 1.6, Color(SLIME_HI, 0.8 * a), 0.7)
			for w: Array in _worms:
				var u := Fx.ease_out(clampf(t / 0.5, 0.0, 1.0), 2.0)
				var ang: float = float(w[0])
				var base := Vector2(cos(ang), sin(ang) * 0.7) * float(w[1]) * u
				var prev := base
				for i in range(1, 7):  # 꿈틀거리는 몸의 밝은 윤곽
					var s := float(i) / 6.0
					var along := Vector2(cos(ang), sin(ang) * 0.7) * (s * 14.0)
					var wig := Vector2(-sin(ang), cos(ang)) * sin(s * 6.0 + t * 14.0 + float(w[3])) * 2.0
					var p := base - along + wig
					Fx.streak(ci, prev, p, 1.4, Color(SLIME_HI, 0.75 * a))
					prev = p
				Fx.glow(ci, base, 7.0, Color(SLIME, 0.5 * a))
		"venom":
			var u := clampf(t / (life * 0.55), 0.0, 1.0)
			if u < 1.0:
				var p := target * u + Vector2(0, -36.0 * sin(u * PI))
				Fx.glow(ci, p, 18.0, Color(SLIME, 0.6))
				Fx.ring(ci, p, 7.0, 1.4, Color(SLIME_HI, 0.9))
				Fx.ellipse(ci, p + Vector2(-2.5, -2.5), 1.6, Color(1, 1, 0.9, 0.9))
			else:
				var s := Fx.ease_out(clampf((t - life * 0.55) / 0.25, 0.0, 1.0))
				Fx.glow(ci, target, 26.0 * s, Color(SLIME, 0.55 * a))
				Fx.ring(ci, target, 18.0 * s, 1.6, Color(SLIME_HI, 0.8 * a), 0.6)
