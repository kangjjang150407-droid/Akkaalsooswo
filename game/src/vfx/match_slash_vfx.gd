class_name MatchSlashVfx
extends FxNode
## 4번째 성냥불 (료슈) 연출 (게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 쪽에서 대상까지 불꽃 돌진 자국 (주황 줄기 + 검붉은 그을음 + 불티)
##  0.12  대상에 X 자로 엇갈리는 불꽃 베기 두 줄
##  0.22  대상 둘레에 들쭉날쭉한 붓질 불꽃 획들 (검은 속 + 주황 테)
##  0.45  해바라기처럼 뾰족한 불꽃 폭발 (가운데는 어둡게) → 불티 흩날림

var target := Vector2.ZERO   ## 이 노드 기준 대상 위치
var _strokes: Array = []      ## 붓질 획: [점 배열, 굵기]
var _spikes: Array = []       ## 폭발 가시 [각도, 길이]
var _embers: Array = []       ## [위치, 속도, 크기]


static func spawn(parent: Node, from: Vector2, to: Vector2) -> MatchSlashVfx:
	var v := MatchSlashVfx.new()
	v.life = 1.35
	v.global_position = from
	v.target = to - from
	v.z_index = 21
	for i in 4:  # 지그재그 붓질 획 (영상의 불꽃 획을 흉내 낸 추상 모양, 글자 아님)
		var pts := PackedVector2Array()
		var start := v.target + Vector2(randf_range(-22, 10), randf_range(-26, -6))
		var step := Vector2(randf_range(6, 10), randf_range(4, 9)).rotated(randf_range(-0.4, 0.4))
		var p := start
		for j in 6:
			pts.append(p)
			p += step.rotated(0.9 if j % 2 == 0 else -0.9) * randf_range(0.8, 1.3)
		v._strokes.append([pts, randf_range(3.0, 5.0)])
	for i in 28:
		v._spikes.append([TAU * i / 28.0 + randf_range(-0.08, 0.08), randf_range(0.6, 1.0)])
	for i in 30:
		v._embers.append([v.target, Vector2.from_angle(randf() * TAU) * randf_range(30, 120) + Vector2(0, -30), randf_range(1.0, 2.2)])
	parent.add_child(v)
	Sparks.burst(parent, to, Color(1.0, 0.5, 0.15), 24, 80.0, 240.0, 0.6, Vector2.ZERO, PI, 1.2, Vector2(0, 30), 2.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.9) / 0.45, 0.0, 1.0)


func _draw_base() -> void:
	# 검붉은 그을음 (돌진 자국)
	var df := 1.0 - clampf((t - 0.2) / 0.5, 0.0, 1.0)
	if df > 0.0:
		for i in 8:
			var u := float(i) / 7.0
			var p := target * u + Vector2(sin(i * 2.3) * 4.0, -t * 20.0 * u)
			draw_circle(p, (4.0 + 4.0 * u) * (1.0 + t), Color(0.12, 0.03, 0.03, 0.5 * df))
	# 붓질 획의 검은 속
	var sf := clampf((t - 0.22) / 0.12, 0.0, 1.0) * (1.0 - clampf((t - 0.75) / 0.35, 0.0, 1.0))
	if sf > 0.0:
		for s: Array in _strokes:
			var pts: PackedVector2Array = s[0]
			var n := maxi(2, int(ceil(pts.size() * clampf((t - 0.22) / 0.15, 0.0, 1.0))))
			draw_polyline(pts.slice(0, n), Color(0.1, 0.02, 0.02, 0.9 * sf), float(s[1]))
	# 폭발 가운데 어두운 덩이
	var bk := t - 0.45
	if bk > 0.0 and bk < 0.5:
		var g := Fx.ease_out(clampf(bk / 0.2, 0.0, 1.0), 2.0)
		draw_circle(target, 12.0 * g, Color(0.15, 0.03, 0.02, 0.7 * (1.0 - bk / 0.5)))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	# 1) 불꽃 돌진 자국
	var dk := clampf(t / 0.14, 0.0, 1.0)
	var df := 1.0 - clampf((t - 0.14) / 0.35, 0.0, 1.0)
	if df > 0.0:
		Fx.streak(ci, Vector2.ZERO, target * dk, 9.0 * df, Color(1.0, 0.4, 0.08, 0.8 * df))
		Fx.streak(ci, Vector2.ZERO, target * dk, 3.0 * df, Color(1.0, 0.9, 0.55, df))
		Fx.glow(ci, target * dk, 14.0 * df, Color(1.0, 0.55, 0.15, 0.8 * df))
	# 2) X 자 불꽃 베기
	for k in 2:
		var st := 0.12 + k * 0.07
		var p := clampf((t - st) / 0.08, 0.0, 1.0)
		var xf := 1.0 - clampf((t - st - 0.12) / 0.3, 0.0, 1.0)
		if t < st or xf <= 0.0:
			continue
		var d := Vector2(1, -0.85 if k == 0 else 0.85).normalized() * 34.0
		var a := target - d
		var b := target - d + d * 2.0 * Fx.ease_out(p, 2.0)
		Fx.streak(ci, a, b, 8.0 * xf, Color(1.0, 0.35, 0.06, 0.9 * xf))
		Fx.streak(ci, a, b, 2.5 * xf, Color(1.0, 0.95, 0.7, xf))
	# 3) 붓질 획의 주황 테
	var sf := clampf((t - 0.22) / 0.12, 0.0, 1.0) * (1.0 - clampf((t - 0.75) / 0.35, 0.0, 1.0))
	if sf > 0.0:
		for s: Array in _strokes:
			var pts: PackedVector2Array = s[0]
			var n := maxi(2, int(ceil(pts.size() * clampf((t - 0.22) / 0.15, 0.0, 1.0))))
			for i in n - 1:
				Fx.streak(ci, pts[i], pts[i + 1], float(s[1]) + 4.0, Color(1.0, 0.45, 0.1, 0.75 * sf))
			Fx.glow(ci, pts[n - 1], 5.0, Color(1.0, 0.8, 0.4, 0.8 * sf))
	# 4) 뾰족한 불꽃 폭발
	var bk := t - 0.45
	if bk > 0.0 and bk < 0.5:
		var g := Fx.ease_out(clampf(bk / 0.18, 0.0, 1.0), 2.0)
		var bf := 1.0 - clampf((bk - 0.15) / 0.35, 0.0, 1.0)
		var rr := 46.0 * g
		Fx.glow(ci, target, rr * 1.4, Color(1.0, 0.45, 0.08, 0.6 * bf))
		for sp: Array in _spikes:
			var a := float(sp[0]) + bk * 0.6
			var inner := target + Vector2.from_angle(a) * rr * 0.35
			var tip := target + Vector2.from_angle(a) * rr * float(sp[1])
			var side := Vector2.from_angle(a + PI * 0.5) * 3.5 * g
			Fx.tri(ci, inner - side, inner + side, tip, Color(1.0, 0.75, 0.2, 0.9 * bf), Color(1.0, 0.75, 0.2, 0.9 * bf), Color(1.0, 0.4, 0.05, 0.0))
		Fx.ring(ci, target, rr * 0.4, 2.0, Color(1.0, 0.85, 0.4, 0.8 * bf))
	# 5) 불티
	if t > 0.45:
		var et := t - 0.45
		for e: Array in _embers:
			var pos: Vector2 = e[0] + (e[1] as Vector2) * et + Vector2(0, 40.0 * et * et)
			Fx.glow(ci, pos, float(e[2]) * 1.5, Color(1.0, 0.6, 0.2, (1.0 - clampf(et / 0.85, 0.0, 1.0)) * f))
