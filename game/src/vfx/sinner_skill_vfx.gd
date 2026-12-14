class_name SinnerSkillVfx
extends FxNode
## 기본 수감자 카드 연출 (고퀄리티, 게임 오리지널, 사용자 제공 스킬 영상의 흐름만 참고).
## 공통 문법: 수감자 색 잔상 → 먹빛 붓질 / 흰 찌르기 줄기 + 세로 흰 고리 → 주황 타격 섬광.
## (원작 영상의 주황 고리·파편은 합 연출이라 넣지 않는다.)
##
## 수감자별:
##  이상      흰 찌르기 세 번 + 세로 흰 고리 + 흰 초승달 마무리, 옅은 주황 잔상
##  파우스트  긴 흰 찌르기 + 세로 흰 고리 + 회색 가시 고리, 녹색 잔상
##  돈키호테  아주 긴 랜스 줄기 + 세로 고리 + 회색 연기 + 검은 속도선, 녹색 잔상
##  료슈      크고 검은 붓 초승달 두 겹(붉은 테)
##  뫼르소    회색 난타 줄기 뭉치 + 세로 회색 줄기 기둥 + 흙먼지, 푸른 잔상
##  홍루      먹빛 붓 소용돌이 고리 + 붉은 불티 자락
##  히스클리프 크게 휘두른 회색 붓 타원 + 붉은 잔상
##  이스마엘  방패 둘레 회색 붓 고리 + 푸른 잔상 (막기)
##  로쟈      내려찍은 자리 회색 소용돌이 + 붉은 잔상
##  싱클레어  넓은 먹빛 붓 타원 + 녹색 가시 터짐, 보라 잔상
##  오티스    가는 흰 찌르기 두 번 + 작은 세로 고리 + 바닥 핏줄
##  그레고르  굵은 회색 판 줄기 두 번 + 붉은 조각

const GHOST := {
	"yi_sang": Color(1.0, 0.75, 0.5, 0.5), "faust": Color(0.45, 0.9, 0.55, 0.55), "don_quixote": Color(0.45, 0.9, 0.55, 0.55),
	"meursault": Color(0.45, 0.65, 1.0, 0.55), "hong_lu": Color(1.0, 0.45, 0.35, 0.5), "heathcliff": Color(1.0, 0.45, 0.3, 0.5),
	"ishmael": Color(0.45, 0.65, 1.0, 0.55), "rodya": Color(1.0, 0.4, 0.35, 0.5), "sinclair": Color(0.7, 0.45, 1.0, 0.55),
	"outis": Color(0.75, 0.8, 0.85, 0.45), "gregor": Color(0.85, 0.6, 0.45, 0.45), "ryoshu": Color(1.0, 0.3, 0.3, 0.45),
}
## 타격 시각 (초)
const HITS := {
	"yi_sang": [0.06, 0.16, 0.26], "outis": [0.06, 0.18], "gregor": [0.06, 0.18], "meursault": [0.08, 0.2],
}

var key := ""
var facing := Vector2.RIGHT
var reach := 40.0
var _fired: Array = []
var _rnd: Array = []  ## 미리 뽑아 둔 무작위 값 (깜빡임 없이)


static func spawn(parent: Node, k: String, origin: Vector2, dir: Vector2, rng_: float) -> SinnerSkillVfx:
	var v := SinnerSkillVfx.new()
	v.key = k
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.reach = rng_
	v.life = 0.85
	v.global_position = origin + Vector2(0, -12)
	v.z_index = 21
	for i in 40:
		v._rnd.append(randf())
	parent.add_child(v)
	if GHOST.has(k):
		Fx.ghosts(parent, SinnerArt.pose_texture(k, "strike"), origin + Vector2(0, -6), v.facing, GHOST[k], 3, 10.0)
	if k == "don_quixote" or k == "meursault":
		Sparks.burst(parent, origin - v.facing * 8.0, Color(0.55, 0.5, 0.45), 10, 30.0, 90.0, 0.5, -v.facing, 0.8, 2.0, Vector2(0, -20), 3.0)
	return v


func _hits() -> Array:
	return HITS.get(key, [0.1])


func _r(i: int) -> float:
	return float(_rnd[i % _rnd.size()])


func _update(_delta: float) -> void:
	var hs := _hits()
	while _fired.size() < hs.size() and t >= float(hs[_fired.size()]):
		_fired.append(true)
		var at := global_position + facing * minf(reach, 40.0) * 0.8
		if key == "ishmael":
			at = global_position
		var col := Color(1.0, 0.62, 0.2)
		if key == "sinclair":
			col = Color(0.45, 1.0, 0.5)
		Sparks.burst(get_parent(), at, col, 12, 60.0, 190.0, 0.4, facing, 1.1, 1.3, Vector2(0, 80), 3.0)
		if _fired.size() == hs.size():
			Shockwave.spawn(get_parent(), at, 36.0, 0.012, 0.35)


# ─────────── 공통 붓·줄기 그리기 ───────────

## 붓 초승달/타원 띠 (center 기준, rx·ry 타원, a0→a1 진행 prog). 몸통 색 + 테 색(바깥쪽).
func _brush(ci: CanvasItem, c: Vector2, rx: float, ry: float, rot: float, a0: float, a1: float, prog: float, w: float, body: Color, edge: Color) -> void:
	if prog <= 0.0 or body.a <= 0.01:
		return
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var pts2 := PackedVector2Array()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for i in 25:
		var u := float(i) / 24.0
		var a := lerpf(a0, a1, u * prog)
		var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(rot)
		pts.append(c + p)
		var ww := sin(u * PI) * w + 0.4
		ws.append(ww)
		cs.append(Color(body, body.a * (0.25 + 0.75 * u)))
		pts2.append(c + p * (1.0 + ww * 0.5 / maxf(rx, 1.0)))
		ws2.append(ww * 0.35)
		cs2.append(Color(edge, edge.a * u))
	Fx.ribbon(ci, pts, ws, cs)
	if edge.a > 0.01:
		Fx.ribbon(ci, pts2, ws2, cs2)


func _fade(t0: float, dur: float) -> float:
	return 1.0 - clampf((t - t0) / dur, 0.0, 1.0)


func _flip() -> float:
	return 1.0 if facing.x >= 0.0 else -1.0


# ─────────── 바닥(일반 섞기): 먹빛 붓질·연기·먼지 ───────────

func _draw_base() -> void:
	var f := facing
	var fl := _flip()
	var rot := f.angle()
	match key:
		"ryoshu":  # 크고 검은 붓 초승달 두 겹
			var p1 := Fx.ease_out(t / 0.1, 2.0)
			_brush(self, f * 10.0, reach * 0.75, reach * 0.62, rot, -PI * 0.85 * fl, PI * 0.55 * fl, p1, 9.0, Color(0.04, 0.03, 0.03, 0.95 * _fade(0.3, 0.4)), Color(0.9, 0.1, 0.08, 0.95 * _fade(0.3, 0.4)))
			var p2 := Fx.ease_out(clampf((t - 0.12) / 0.1, 0.0, 1.0), 2.0)
			_brush(self, f * 14.0 + Vector2(0, 2), reach * 0.6, reach * 0.35, rot, PI * 0.7 * fl, -PI * 0.6 * fl, p2, 6.0, Color(0.06, 0.04, 0.04, 0.9 * _fade(0.4, 0.4)), Color(0.78, 0.78, 0.82, 0.9 * _fade(0.4, 0.4)))
		"hong_lu":  # 먹빛 붓 소용돌이 고리
			var p := Fx.ease_out(t / 0.18, 2.0)
			_brush(self, Vector2(0, 4), reach * 0.85, reach * 0.4, 0.0, -PI * 0.5, PI * 1.5, p, 7.0, Color(0.06, 0.06, 0.07, 0.85 * _fade(0.35, 0.4)), Color(0.78, 0.78, 0.82, 0.85 * _fade(0.35, 0.4)))
			_brush(self, Vector2(0, 0), reach * 0.6, reach * 0.28, 0.1, PI * 0.5, PI * 2.4, clampf((t - 0.08) / 0.15, 0.0, 1.0), 4.0, Color(0.3, 0.3, 0.32, 0.8 * _fade(0.4, 0.35)), Color(0.78, 0.78, 0.82, 0.8 * _fade(0.4, 0.35)))
		"heathcliff":  # 크게 휘두른 회색 붓 타원
			var p := Fx.ease_out(t / 0.14, 2.0)
			_brush(self, f * 6.0 + Vector2(0, 2), reach * 0.9, reach * 0.42, 0.0, PI * 1.1 * fl, PI * 2.9 * fl, p, 8.0, Color(0.45, 0.45, 0.47, 0.85 * _fade(0.3, 0.4)), Color(0.78, 0.78, 0.82, 0.85 * _fade(0.3, 0.4)))
			_brush(self, f * 6.0, reach * 0.75, reach * 0.34, 0.0, PI * 1.2 * fl, PI * 2.6 * fl, p, 3.0, Color(0.08, 0.07, 0.07, 0.8 * _fade(0.3, 0.4)), Color(0.78, 0.78, 0.82, 0.8 * _fade(0.3, 0.4)))
		"sinclair":  # 넓은 먹빛 붓 타원
			var p := Fx.ease_out(t / 0.14, 2.0)
			_brush(self, f * 8.0, reach * 0.8, reach * 0.5, rot, -PI * 0.9 * fl, PI * 0.9 * fl, p, 9.0, Color(0.05, 0.05, 0.06, 0.9 * _fade(0.3, 0.4)), Color(0.78, 0.78, 0.82, 0.9 * _fade(0.3, 0.4)))
			_brush(self, f * 8.0, reach * 0.65, reach * 0.4, rot, -PI * 0.8 * fl, PI * 0.8 * fl, p, 3.0, Color(0.5, 0.5, 0.52, 0.8 * _fade(0.3, 0.4)), Color(0.78, 0.78, 0.82, 0.8 * _fade(0.3, 0.4)))
		"rodya":  # 내려찍은 자리 회색 소용돌이
			var c := f * reach * 0.9 + Vector2(0, 8)
			var p := Fx.ease_out(clampf((t - 0.04) / 0.15, 0.0, 1.0), 2.0)
			_brush(self, c, 22.0, 9.0, 0.0, PI, PI * 3.0, p, 4.0, Color(0.5, 0.5, 0.52, 0.85 * _fade(0.3, 0.4)), Color(0.78, 0.78, 0.82, 0.85 * _fade(0.3, 0.4)))
			_brush(self, c + Vector2(0, -4), 16.0, 7.0, 0.2, 0.0, PI * 1.8, p, 3.0, Color(0.12, 0.1, 0.1, 0.8 * _fade(0.3, 0.4)), Color(0.78, 0.78, 0.82, 0.8 * _fade(0.3, 0.4)))
		"ishmael":  # 방패 둘레 회색 붓 고리
			var p := Fx.ease_out(t / 0.2, 2.0)
			_brush(self, Vector2(0, 2), 22.0, 12.0, 0.0, -PI * 0.5, PI * 1.6, p, 5.0, Color(0.45, 0.45, 0.48, 0.85 * _fade(0.4, 0.4)), Color(0.78, 0.78, 0.82, 0.85 * _fade(0.4, 0.4)))
		"gregor":  # 굵은 회색 판 줄기 두 번
			for k in 2:
				var tk := t - float(_hits()[k])
				if tk < 0.0 or tk > 0.4:
					continue
				var a := _fade(float(_hits()[k]) + 0.1, 0.3)
				var c := f * (reach * 0.7) + f.orthogonal() * (k * 6.0 - 3.0)
				var sd := f.orthogonal()
				draw_colored_polygon(PackedVector2Array([c - f * 22.0 + sd * 3.0, c + f * 18.0 + sd * 1.0, c + f * 22.0, c + f * 18.0 - sd * 1.0, c - f * 22.0 - sd * 3.0]), Color(0.62, 0.62, 0.64, 0.9 * a))
				draw_colored_polygon(PackedVector2Array([c + sd * 12.0, c + f * 3.0, c - sd * 12.0, c - f * 3.0]), Color(0.75, 0.75, 0.78, 0.7 * a))
		"meursault":  # 흙먼지
			var dp := clampf((t - 0.1) / 0.6, 0.0, 1.0)
			if dp > 0.0 and dp < 1.0:
				for i in 6:
					var pos := f * (10.0 + i * 8.0) + Vector2(0, 12.0 - (i % 2) * 3.0)
					draw_circle(pos, (4.0 + i % 3) * (0.6 + 0.7 * dp), Color(0.45, 0.37, 0.27, 0.45 * (1.0 - dp)))
		"don_quixote":  # 회색 연기 + 검은 속도선
			var dp := clampf(t / 0.6, 0.0, 1.0)
			for i in 5:
				var pos := -f * (6.0 + i * 7.0 * Fx.ease_out(dp)) + Vector2(0, 8.0 - i)
				draw_circle(pos, (4.0 + i * 0.8) * (0.7 + 0.5 * dp), Color(0.35, 0.35, 0.37, 0.5 * (1.0 - dp)))
			var sf := _fade(0.15, 0.3)
			for i in 6:
				var y := (_r(i) - 0.5) * 22.0
				var x0 := -20.0 + _r(i + 7) * 20.0
				draw_line(f * x0 + f.orthogonal() * y, f * (x0 + reach) + f.orthogonal() * y, Color(0.05, 0.05, 0.06, 0.8 * sf), 1.0, true)
		"outis":  # 바닥에 그어진 가는 핏줄
			var bp := Fx.ease_out(clampf((t - 0.06) / 0.2, 0.0, 1.0), 2.0)
			draw_line(-f * 20.0 + Vector2(0, 12), -f * 20.0 + f * (reach + 30.0) * bp + Vector2(0, 12), Color(0.45, 0.05, 0.05, 0.8 * _fade(0.5, 0.35)), 1.2, true)


# ─────────── 빛(가산): 찌르기 줄기·고리·타격 섬광 ───────────

func draw_glow(ci: CanvasItem) -> void:
	var f := facing
	var fl := _flip()
	var rot := f.angle()
	match key:
		"yi_sang":
			for k in 3:
				_thrust(ci, float(_hits()[k]), reach * 0.9, 4.0, k % 2 == 0, (k - 1) * 3.0)
			var p := Fx.ease_out(clampf((t - 0.32) / 0.1, 0.0, 1.0), 2.0)
			_brush(ci, f * 6.0, reach * 0.7, reach * 0.4, rot, -PI * 0.6 * fl, PI * 0.6 * fl, p, 4.0, Color(0.95, 0.95, 1.0, 0.8 * _fade(0.45, 0.3)), Color(1, 0.8, 0.5, 0.6 * _fade(0.45, 0.3)))
		"faust":
			_thrust(ci, 0.1, reach * 1.1, 7.0, true, 0.0)
			_spike_ring(ci, f * reach * 0.75, 0.12)
		"don_quixote":
			_thrust(ci, 0.1, reach * 1.2, 7.0, true, 0.0)
			_spike_ring(ci, f * reach * 0.9, 0.12)
		"outis":
			for k in 2:
				_thrust(ci, float(_hits()[k]), reach * 0.95, 3.0, true, (k * 2 - 1) * 3.0)
		"ryoshu":
			var p1 := Fx.ease_out(t / 0.1, 2.0)
			_brush(ci, f * 10.0, reach * 0.75 + 3.0, reach * 0.62 + 3.0, rot, -PI * 0.85 * fl, PI * 0.55 * fl, p1, 2.0, Color(0.9, 0.08, 0.06, 0.9 * _fade(0.3, 0.4)), Color(0, 0, 0, 0))
			_impact(ci, f * reach * 0.8, 0.1, 1.0)
		"hong_lu":
			for i in 8:  # 붉은 불티 자락
				var a := _r(i) * TAU + t * 6.0
				var pos := Vector2(cos(a) * reach * 0.8, sin(a) * reach * 0.36 + 4.0)
				Fx.glow(ci, pos, 3.0, Color(1.0, 0.35, 0.2, 0.8 * _fade(0.3, 0.4)))
			_impact(ci, f * reach * 0.8, 0.12, 1.0)
		"heathcliff":
			_impact(ci, f * reach * 0.85, 0.1, 1.3)
		"sinclair":
			_impact(ci, f * reach * 0.8, 0.1, 1.0)
			_green_burst(ci, f * reach * 0.8, 0.1)
		"rodya":
			_impact(ci, f * reach * 0.9 + Vector2(0, 6), 0.08, 1.2)
		"meursault":
			for k in 2:
				_scribble(ci, float(_hits()[k]), k)
			_impact(ci, f * reach * 0.9, 0.2, 1.3)
			var pk := t - 0.2  # 세로 회색 줄기 기둥
			if pk > 0.0:
				var pf := _fade(0.3, 0.3)
				for i in 7:
					var x := (_r(i + 3) - 0.5) * 10.0
					Fx.streak(ci, f * reach * 0.9 + Vector2(x, 8), f * reach * 0.9 + Vector2(x * 1.4, -34.0 - _r(i) * 10.0), 1.4, Color(0.8, 0.8, 0.82, 0.7 * pf))
		"gregor":
			for k in 2:
				_impact(ci, f * reach * 0.8 + f.orthogonal() * (k * 6.0 - 3.0), float(_hits()[k]), 0.7)
		"ishmael":
			var gf := _fade(0.25, 0.4)
			Fx.glow(ci, Vector2(0, -2), 20.0, Color(0.45, 0.65, 1.0, 0.45 * gf))
			Fx.ring(ci, Vector2(0, 2), 22.0, 1.2, Color(0.8, 0.9, 1.0, 0.8 * gf), 0.55)


## 흰 찌르기 줄기 + 세로 흰 고리 (원작 기본 스킬의 관통 연출 흐름)
func _thrust(ci: CanvasItem, t0: float, ln: float, w: float, ring: bool, side: float) -> void:
	var k := t - t0 + 0.03
	if k <= 0.0:
		return
	var a := 1.0 - clampf((k - 0.06) / 0.22, 0.0, 1.0)
	if a <= 0.0:
		return
	var f := facing
	var o := f.orthogonal() * side
	var e := Fx.ease_out(clampf(k / 0.06, 0.0, 1.0), 2.0)
	var tail := -f * 6.0 + o
	var head := f * ln * e + o
	Fx.streak(ci, tail, head, w * 2.2 * a, Color(0.85, 0.88, 0.95, 0.4 * a))
	Fx.streak(ci, tail.lerp(head, 0.2), head, w * a, Color(1, 1, 1, 0.95 * a))
	Fx.glow(ci, head, w * 2.0, Color(1, 1, 1, 0.7 * a))
	if ring:
		var rp := f * ln * 0.55 + o
		Fx.ring(ci, rp, 10.0 + 6.0 * (1.0 - a), 1.6, Color(1, 1, 1, 0.9 * a), 0.3, f.angle() + PI * 0.5, 32)
	_impact(ci, f * ln * 0.9 + o, t0, 0.6)


## 회색 가시 고리 (세로 고리 둘레로 뻗는 짧은 회색 줄기들)
func _spike_ring(ci: CanvasItem, c: Vector2, t0: float) -> void:
	var k := t - t0
	if k <= 0.0:
		return
	var a := 1.0 - clampf((k - 0.05) / 0.3, 0.0, 1.0)
	if a <= 0.0:
		return
	var e := Fx.ease_out(clampf(k / 0.08, 0.0, 1.0), 3.0)
	var rot := facing.angle() + PI * 0.5
	for i in 20:
		var ang := TAU * i / 20.0
		var d := Vector2(cos(ang), sin(ang) * 0.32).rotated(rot)
		var r0 := 12.0 * e
		var r1 := r0 + (6.0 + _r(i) * 8.0) * e
		Fx.streak(ci, c + d * r0, c + d * r1, 1.2, Color(0.82, 0.82, 0.85, 0.85 * a))


## 주황 타격 섬광 (합 고리 없이 빛 + 별)
func _impact(ci: CanvasItem, c: Vector2, t0: float, scale_v: float) -> void:
	var k := t - t0
	if k <= 0.0:
		return
	var a := 1.0 - clampf(k / 0.3, 0.0, 1.0)
	if a <= 0.0:
		return
	Fx.glow(ci, c, 18.0 * scale_v, Color(1.0, 0.55, 0.15, 0.7 * a))
	Fx.glow(ci, c, 7.0 * scale_v, Color(1.0, 0.95, 0.8, a))
	Fx.star(ci, c, (14.0 * a + 4.0) * scale_v, Color(1.0, 0.85, 0.55, 0.7 * a))


## 녹색 가시 터짐 (싱클레어)
func _green_burst(ci: CanvasItem, c: Vector2, t0: float) -> void:
	var k := t - t0
	if k <= 0.0:
		return
	var a := 1.0 - clampf((k - 0.08) / 0.35, 0.0, 1.0)
	var e := Fx.ease_out(clampf(k / 0.1, 0.0, 1.0), 3.0)
	for i in 16:
		var d := Vector2.from_angle(TAU * i / 16.0 + _r(i) * 0.3)
		var ln := (10.0 + _r(i + 5) * 10.0) * e
		var sd := d.orthogonal() * 2.0
		Fx.tri(ci, c + sd, c + d * ln, c - sd, Color(0.2, 0.75, 0.35, 0.8 * a), Color(0.5, 1.0, 0.6, 0.0), Color(0.2, 0.75, 0.35, 0.8 * a))
	Fx.glow(ci, c, 14.0, Color(0.3, 0.9, 0.45, 0.5 * a))


## 회색 난타 줄기 뭉치 (뫼르소)
func _scribble(ci: CanvasItem, t0: float, seed_i: int) -> void:
	var k := t - t0 + 0.04
	if k <= 0.0:
		return
	var a := 1.0 - clampf((k - 0.06) / 0.2, 0.0, 1.0)
	if a <= 0.0:
		return
	var f := facing
	var sd := f.orthogonal()
	for i in 12:
		var y := (_r(i + seed_i * 13) - 0.5) * 16.0
		var x0 := _r(i + 20 + seed_i) * 14.0
		var ln := 18.0 + _r(i + 30) * 22.0
		var c := f * (x0 + 8.0) + sd * y
		Fx.streak(ci, c, c + f * ln + sd * (_r(i + 2) - 0.5) * 6.0, 1.3, Color(0.85, 0.85, 0.88, 0.75 * a))
