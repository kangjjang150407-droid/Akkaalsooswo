class_name GManagerVortexVfx
extends FxNode
## 노쇠한 G사 부장 충격파 연출. 사용자 제공 스킬 영상의 흐름을 참고해 절차적으로 새로 그린 게임 오리지널 연출
## (영상·원작 이미지는 게임에 넣지 않음). 예고 동안 머리에 주황 빛이 모이고(EnemyAttackVfx.charge), 터지면:
##  0.00  범위를 덮는 검은 소용돌이(나선 팔) + 흙빛 안개
##  0.00~ 가운데 검은 핵을 두른 금빛 가시 고리(꽃잎처럼 바깥으로 뻗는 짧은 획들, 천천히 돈다)
##  0.05~ 바깥으로 퍼지는 가는 금빛 고리 두 겹 + 떠다니는 금빛 불티
##  끝    가시 고리가 줄어들며 소용돌이와 함께 사라진다

const GOLD := Color(1.0, 0.68, 0.12)
const GOLD_HI := Color(1.0, 0.86, 0.4)
const DARK := Color(0.05, 0.045, 0.06)
var radius := 52.0
var _spikes: Array = []  ## [각도, 안쪽 반지름 배율, 길이 배율, 굵기]
var _motes: Array = []   ## [각도, 반지름 배율, 크기]


static func spawn(parent: Node, at: Vector2, r: float) -> GManagerVortexVfx:
	var v := GManagerVortexVfx.new()
	v.life = 1.3
	v.radius = r
	v.global_position = at
	v.z_index = 4
	for i in 64:
		v._spikes.append([TAU * i / 64.0 + randf_range(-0.05, 0.05), randf_range(0.3, 0.42), randf_range(0.18, 0.4), randf_range(1.2, 2.4)])
	for i in 18:
		v._motes.append([randf() * TAU, randf_range(0.4, 1.3), randf_range(0.8, 1.6)])
	parent.add_child(v)
	Sparks.burst(parent, at, GOLD, 18, 50.0, 140.0, 0.6, Vector2.ZERO, PI, 1.2, Vector2.ZERO, 2.0)
	if Gfx.high:
		Shockwave.spawn(parent, at, r * 1.3, 0.016, 0.5)
	return v


func _fade() -> float:
	return clampf(t / 0.08, 0.0, 1.0) * (1.0 - clampf((t - life + 0.35) / 0.35, 0.0, 1.0))


func _draw_base() -> void:
	var a := _fade()
	# 검은 소용돌이: 어두운 원판 + 돌아가는 나선 팔
	draw_circle(Vector2.ZERO, radius * 1.05, Color(DARK, 0.42 * a))
	var rot := t * 2.2
	for arm in 4:
		var pts := PackedVector2Array()
		for i in 22:
			var u := float(i) / 21.0
			var ang := rot + arm * TAU / 4.0 + u * 2.6
			pts.append(Vector2(cos(ang), sin(ang) * 0.92) * radius * (0.15 + 0.9 * u))
		draw_polyline(pts, Color(0.22, 0.17, 0.1, 0.55 * a), 4.0)
	draw_circle(Vector2.ZERO, radius * 0.3, Color(0.02, 0.02, 0.03, 0.6 * a))


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	var shrink := 1.0 - 0.35 * clampf((t - 0.6) / 0.7, 0.0, 1.0)
	# 흙빛 안개 (처음 번쩍)
	var f0 := clampf(t / 0.25, 0.0, 1.0)
	Fx.glow(ci, Vector2.ZERO, radius * 1.2, Color(0.75, 0.5, 0.15, 0.3 * (1.0 - f0)))
	# 금빛 가시 고리
	var spin := t * 0.8
	for s: Array in _spikes:
		var ang := float(s[0]) + spin
		var d := Vector2(cos(ang), sin(ang) * 0.92)
		var r0 := radius * float(s[1]) * shrink
		var r1 := r0 + radius * float(s[2]) * shrink
		Fx.streak(ci, d * r0, d * r1, float(s[3]), Color(GOLD, 0.95 * a))
	Fx.glow(ci, Vector2.ZERO, radius * 0.6 * shrink, Color(GOLD, 0.18 * a))
	# 바깥으로 퍼지는 가는 금빛 고리 두 겹
	for k in 2:
		var f := clampf((t - 0.05 - k * 0.12) / 0.9, 0.0, 1.0)
		if f > 0.0:
			Fx.ring(ci, Vector2.ZERO, radius * (0.8 + 0.45 * Fx.ease_out(f)) + k * 6.0, 1.4, Color(GOLD_HI, 0.8 * (1.0 - f) * a), 0.92)
	# 떠다니는 불티
	for m: Array in _motes:
		var ang := float(m[0]) + t * 1.5
		var p := Vector2(cos(ang), sin(ang) * 0.92) * radius * float(m[1])
		Fx.glow(ci, p, float(m[2]) * 2.0, Color(GOLD_HI, 0.7 * a))
