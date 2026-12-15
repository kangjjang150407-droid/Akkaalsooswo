class_name MatchSlashVfx
extends FxNode
## 4번째 성냥불 (료슈) 연출 (게임 오리지널, 사용자 제공 영상은 참고만 — 영상·원작 이미지는 게임에 넣지 않음):
##  0.00  꼬리가 긴 혜성 같은 불꽃 돌진 (끝이 밝고 굵다, 뒤로 불꽃 혀와 불티)
##  0.16  대상에서 점화: 검은 파편 + 주황 불꽃 덩이
##  0.22  아래에서 위로 크게 그어 올리는 불꽃 초승달 (검은 날 테) → 0.32 내려 긋는 큰 사선 둘이 엇갈림
##  0.45  대상 위에 들쭉날쭉한 붓질 불꽃 획 여러 개 (검은 속 + 굵은 주황 테, 가장자리에서 불꽃이 핥듯 떨림)
##  1.05  화면을 채우는 해바라기 모양 불꽃 폭발 (가운데는 어둡고 가시가 겹겹이 뾰족)
##  1.25  온통 타오르는 주황 아지랑이 + 위로 날리는 불티

const ORANGE := Color(1.0, 0.42, 0.06)
const YELLOW := Color(1.0, 0.82, 0.3)
const HOT := Color(1.0, 0.97, 0.75)
const SOOT := Color(0.09, 0.02, 0.02)
const T_IGNITE := 0.16
const T_UP := 0.22
const T_DOWN := 0.32
const T_GLYPH := 0.45
const T_SUN := 1.05
var target := Vector2.ZERO   ## 이 노드 기준 대상 위치
var _strokes: Array = []      ## 붓질 획: [점 배열, 굵기, 지연]
var _spikes: Array = []       ## 폭발 가시 [각도, 길이, 폭, 층]
var _embers: Array = []       ## [위치, 속도, 크기, 지연]
var _tongues: Array = []      ## 돌진 길의 불꽃 혀 [비율, 길이, 위상]
var _fired := 0


static func spawn(parent: Node, from: Vector2, to: Vector2) -> MatchSlashVfx:
	var v := MatchSlashVfx.new()
	v.life = 1.95
	v.global_position = from
	v.target = to - from
	v.z_index = 22
	for i in 5:  # 지그재그 붓질 획 (영상의 불꽃 획을 흉내 낸 추상 모양, 글자 아님)
		var pts := PackedVector2Array()
		var start := v.target + Vector2(randf_range(-26, 14), randf_range(-38, -8))
		var step := Vector2(randf_range(7, 12), randf_range(5, 10)).rotated(randf_range(-0.5, 0.5))
		var p := start
		for j in 7:
			pts.append(p)
			p += step.rotated(1.0 if j % 2 == 0 else -1.0) * randf_range(0.8, 1.4)
		v._strokes.append([pts, randf_range(4.0, 6.5), i * 0.04])
	for layer in 3:
		var n := 30 + layer * 6
		for i in n:
			v._spikes.append([TAU * i / n + randf_range(-0.06, 0.06) + layer * 0.07, randf_range(0.7, 1.0) * (1.0 - layer * 0.18), randf_range(5.0, 9.0) * (1.0 - layer * 0.2), layer])
	for i in 48:
		v._embers.append([v.target + Vector2(randf_range(-120, 120), randf_range(-40, 30)), Vector2(randf_range(-30, 30), randf_range(-70, -20)), randf_range(1.0, 2.4), randf_range(0.0, 0.4)])
	for i in 10:
		v._tongues.append([randf_range(0.05, 0.9), randf_range(6, 14), randf() * TAU])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	var tp := global_position + target
	if _fired == 0 and t >= T_IGNITE:
		_fired = 1
		Sparks.burst(fx, tp, ORANGE, 22, 80.0, 220.0, 0.5, Vector2.ZERO, PI, 1.3, Vector2(0, 40), 2.5)
		Sparks.burst(fx, tp, Color(0.12, 0.05, 0.04), 12, 60.0, 160.0, 0.5, Vector2.UP, 1.2, 2.2, Vector2(0, 200), 2.0)
	if _fired == 1 and t >= T_DOWN:
		_fired = 2
		Gfx.flash(fx, tp, ORANGE, 1.3, 1.2, 0.3)
	if _fired == 2 and t >= T_SUN:
		_fired = 3
		Gfx.flash(fx, tp, YELLOW, 2.0, 4.0, 0.5)
		Shockwave.spawn(fx, tp, 90.0, 0.025, 0.5)
		Sparks.burst(fx, tp, YELLOW, 30, 100.0, 320.0, 0.6, Vector2.ZERO, PI, 1.6, Vector2(0, 30), 2.0)


func _screen(col: Color) -> void:
	draw_rect(Rect2(target.x - 700, target.y - 420, 1400, 840), col)


func _draw_base() -> void:
	# 돌진 뒤의 검붉은 그을음
	var df := 1.0 - clampf((t - 0.2) / 0.5, 0.0, 1.0)
	if df > 0.0:
		for i in 9:
			var u := float(i) / 8.0
			var p := target * u * clampf(t / 0.16, 0.0, 1.0) + Vector2(sin(i * 2.3) * 4.0, -t * 20.0 * u)
			draw_circle(p, (4.0 + 4.0 * u) * (1.0 + t), Color(SOOT, 0.45 * df))
	# 붓질 획의 검은 속
	for s: Array in _strokes:
		var lt := t - T_GLYPH - float(s[2])
		var sf := clampf(lt / 0.1, 0.0, 1.0) * (1.0 - clampf((t - T_SUN + 0.05) / 0.15, 0.0, 1.0))
		if sf <= 0.0:
			continue
		var pts: PackedVector2Array = s[0]
		var n := maxi(2, int(ceil(pts.size() * clampf(lt / 0.12, 0.0, 1.0))))
		draw_polyline(pts.slice(0, n), Color(0.16, 0.03, 0.02, 0.95 * sf), float(s[1]))
	# 폭발 가운데 어두운 덩이 (해바라기 속)
	var bk := t - T_SUN
	if bk > 0.0 and bk < 0.55:
		var g := Fx.ease_out(clampf(bk / 0.15, 0.0, 1.0), 2.0)
		draw_circle(target, 34.0 * g, Color(0.12, 0.02, 0.01, 0.9 * (1.0 - clampf((bk - 0.12) / 0.2, 0.0, 1.0))))
	# 온통 타오르는 아지랑이
	var hz := t - T_SUN - 0.1
	if hz > 0.0:
		_screen(Color(0.9, 0.3, 0.02, 0.32 * (1.0 - clampf(hz / 0.75, 0.0, 1.0))))


func _crescent(ci: CanvasItem, f: float, dur: float, c: Vector2, a0: float, a1: float, rx: float, ry: float, w: float) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var sw := Fx.ease_out(minf(1.0, p * 2.5), 2.0)
	var fade := 1.0 - clampf((p - 0.35) / 0.65, 0.0, 1.0)
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for k in 25:
		var u := float(k) / 24.0
		var ang := lerpf(a0, a1, u * sw)
		pts.append(c + Vector2(cos(ang) * rx, sin(ang) * ry))
		ws.append(w * pow(u, 0.7) * (1.0 - pow(u, 6.0)) + 1.0 + sin(k * 2.1 + t * 40.0) * 1.5)
		cs.append(Color(ORANGE, fade * (0.3 + 0.7 * u)))
		ws2.append(w * 0.3 * pow(u, 0.7))
		cs2.append(Color(HOT, fade * u))
	Fx.ribbon(ci, pts, ws, cs)
	Fx.ribbon(ci, pts, ws2, cs2)
	Fx.glow(ci, pts[24], w, Color(YELLOW, fade))


func draw_glow(ci: CanvasItem) -> void:
	# 1) 혜성 같은 불꽃 돌진
	var dk := Fx.ease_out(clampf(t / 0.16, 0.0, 1.0), 2.0)
	var df := 1.0 - clampf((t - 0.16) / 0.3, 0.0, 1.0)
	if df > 0.0:
		var head := target * dk
		var tail := target * maxf(0.0, dk - 0.75)
		Fx.streak(ci, tail, head, 14.0 * df, Color(ORANGE, 0.75 * df))
		Fx.streak(ci, tail.lerp(head, 0.4), head, 6.0 * df, Color(YELLOW, df))
		Fx.glow(ci, head, 20.0 * df, Color(YELLOW, 0.9 * df))
		for tg: Array in _tongues:
			var u: float = tg[0]
			if u > dk:
				continue
			var base := target * u
			var lick := Vector2(-target.normalized().x * float(tg[1]), -float(tg[1]) * 0.6 + sin(t * 40.0 + float(tg[2])) * 3.0)
			Fx.streak(ci, base, base + lick, 3.0 * df, Color(ORANGE, 0.8 * df))
	# 2) 올려 긋는 큰 불꽃 초승달 → 내려 긋는 사선 둘
	_crescent(ci, t - T_UP, 0.35, target + Vector2(-6, 6), PI * 0.85, PI * 1.85, 46.0, 40.0, 14.0)
	for k in 2:
		var st := T_DOWN + k * 0.06
		var lt := t - st
		if lt <= 0.0 or lt > 0.4:
			continue
		var p := clampf(lt / 0.08, 0.0, 1.0)
		var xf := 1.0 - clampf((lt - 0.12) / 0.28, 0.0, 1.0)
		var top := target + Vector2(-4 + k * 12, -58)
		var bot := target + Vector2(-34 + k * 66, 22)
		var b := top.lerp(bot, Fx.ease_out(p, 2.0))
		Fx.streak(ci, top, b, 11.0 * xf, Color(ORANGE, 0.9 * xf))
		Fx.streak(ci, top, b, 3.0 * xf, Color(HOT, xf))
	# 3) 붓질 불꽃 획: 굵은 주황 테 + 가장자리 불꽃 떨림
	for s: Array in _strokes:
		var lt := t - T_GLYPH - float(s[2])
		var sf := clampf(lt / 0.1, 0.0, 1.0) * (1.0 - clampf((t - T_SUN + 0.05) / 0.15, 0.0, 1.0))
		if sf <= 0.0:
			continue
		var pts: PackedVector2Array = s[0]
		var n := maxi(2, int(ceil(pts.size() * clampf(lt / 0.12, 0.0, 1.0))))
		var jit := Vector2(sin(t * 50.0 + float(s[1])), cos(t * 43.0)) * 0.8
		for i in n - 1:
			Fx.streak(ci, pts[i] + jit, pts[i + 1] + jit, float(s[1]) + 7.0, Color(ORANGE, 0.85 * sf))
			Fx.streak(ci, pts[i], pts[i + 1], float(s[1]) + 2.0, Color(YELLOW, 0.5 * sf))
			var mid := pts[i].lerp(pts[i + 1], 0.5)
			var lick := Vector2(0, -6.0 - 4.0 * sin(t * 30.0 + i))
			Fx.streak(ci, mid, mid + lick, 2.5, Color(ORANGE, 0.7 * sf))
		Fx.glow(ci, pts[n - 1], 7.0, Color(YELLOW, 0.8 * sf))
	# 4) 해바라기 불꽃 폭발
	var bk := t - T_SUN
	if bk > 0.0 and bk < 0.6:
		var g := Fx.ease_out(clampf(bk / 0.16, 0.0, 1.0), 2.0)
		var bf := 1.0 - clampf((bk - 0.25) / 0.35, 0.0, 1.0)
		var rr := 150.0 * g
		Fx.glow(ci, target, rr * 1.1, Color(ORANGE, 0.55 * bf))
		for sp: Array in _spikes:
			var a := float(sp[0]) + bk * 0.4
			var layer := int(sp[3])
			var inner := target + Vector2.from_angle(a) * rr * 0.3
			var tip := target + Vector2.from_angle(a) * rr * float(sp[1])
			var side := Vector2.from_angle(a + PI * 0.5) * float(sp[2]) * g
			var col := [YELLOW, ORANGE, Color(1.0, 0.6, 0.15)][layer] as Color
			Fx.tri(ci, inner - side, inner + side, tip, Color(col, 0.9 * bf), Color(col, 0.9 * bf), Color(ORANGE, 0.0))
			var notch := inner.lerp(tip, 0.7) + side * 0.8  # 갈래 진 두 번째 끝
			Fx.tri(ci, inner, inner + side, notch + Vector2.from_angle(a) * 8.0, Color(col, 0.7 * bf), Color(col, 0.7 * bf), Color(ORANGE, 0.0))
		Fx.ring(ci, target, rr * 0.32, 4.0, Color(YELLOW, 0.9 * bf))
	# 5) 위로 날리는 불티
	if t > T_SUN:
		var et := t - T_SUN
		for e: Array in _embers:
			var lt := et - float(e[3])
			if lt <= 0.0:
				continue
			var pos: Vector2 = e[0] + (e[1] as Vector2) * lt
			Fx.glow(ci, pos, float(e[2]) * 1.6, Color(ORANGE, 1.0 - clampf(lt / 0.8, 0.0, 1.0)))
