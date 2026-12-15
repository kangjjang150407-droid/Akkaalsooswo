class_name HammerFx
extends RefCounted
## N사 망치 인격 카드(이단 말살·미약한 단죄) 연출이 함께 쓰는 그리기 도구 (게임 오리지널).


## 휘두르는 호 (리본): 중심 off, 반지름 rx·ry, a0 → a1, 끝으로 갈수록 굵고 밝다. flip = 좌우 방향
static func arc(ci: CanvasItem, f: float, dur: float, a0: float, a1: float, rx: float, ry: float, off: Vector2, wmax: float, col: Color, hot: Color, flip: float) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var sw := Fx.ease_out(p * 2.4, 2.0)
	var fade := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for k in 25:
		var u := float(k) / 24.0
		var ang := lerpf(a0, a1, u * sw)
		pts.append(off + Vector2(cos(ang) * rx * flip, sin(ang) * ry))
		ws.append(wmax * pow(u, 0.8) * (1.0 - pow(u, 8.0)) + 0.8)
		cs.append(Color(col, col.a * fade * (0.2 + 0.8 * u)))
		ws2.append(wmax * 0.3 * pow(u, 0.8))
		cs2.append(Color(hot, hot.a * fade * u))
	Fx.ribbon(ci, pts, ws, cs)
	if hot.a > 0.0:
		Fx.ribbon(ci, pts, ws2, cs2)


## 세로로 비스듬히 선 회색 고리 (가장자리만 보이는 원판): 0 → 1 동안 커지며 사라진다
static func tilted_ring(ci: CanvasItem, f: float, dur: float, c: Vector2, r0: float, r1: float, flip: float, col: Color) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var grow := Fx.ease_out(p * 1.8, 2.0)
	var a := 1.0 - clampf((p - 0.45) / 0.55, 0.0, 1.0)
	var rot := 1.3 * flip
	Fx.ring(ci, c, lerpf(r0, r1, grow), 2.4, Color(col, col.a * a), 0.3, rot)
	Fx.ring(ci, c, lerpf(r0, r1, grow) + 2.0, 0.8, Color(1, 1, 1, 0.5 * a), 0.3, rot)


## 금빛 가시 폭발 (가운데서 사방으로 뻗는 뾰족한 삼각형 + 흰 심)
static func spike_burst(ci: CanvasItem, f: float, dur: float, c: Vector2, spikes: Array, col: Color, hot: Color) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var k := Fx.ease_out(p * 2.5, 2.0)
	var a := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
	for sp: Array in spikes:
		var d := Vector2.from_angle(float(sp[0]))
		var side := d.orthogonal() * 2.0
		Fx.tri(ci, c + side, c - side, c + d * float(sp[1]) * k, Color(hot, a), Color(hot, a), Color(col, 0.0))
	Fx.glow(ci, c, 8.0 + 10.0 * k, Color(col, a))
	Fx.glow(ci, c, 4.0 + 3.0 * k, Color(1, 1, 1, a))


## 주황 조준 고리: 원 + 가로세로 짧은 선 (대상을 겨눈 듯)
static func target_ring(ci: CanvasItem, f: float, dur: float, c: Vector2, r: float, col: Color) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var a := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
	var rr := r * (0.8 + 0.2 * Fx.ease_out(p * 2.0, 2.0))
	Fx.ring(ci, c, rr, 1.6, Color(col, a))
	for d: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		Fx.streak(ci, c + d * rr * 0.55, c + d * rr * 1.25, 1.2, Color(col, a))


## 흙먼지 덩이: 바닥에서 부풀며 흩어진다
static func dust(ci: CanvasItem, f: float, dur: float, c: Vector2, size: float) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var a := 1.0 - p
	for k in 3:
		var o := Vector2((k - 1) * size * 0.6, -size * 0.25 * p * (1 + k % 2))
		ci.draw_circle(c + o, size * (0.4 + 0.6 * Fx.ease_out(p, 2.0)) * (0.8 + 0.2 * k), Color(0.78, 0.66, 0.42, 0.75 * a))
