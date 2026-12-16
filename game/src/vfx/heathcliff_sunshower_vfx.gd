class_name HeathcliffSunshowerVfx
extends FxNode
## 퍼져라! 연출 (로보토미 E.G.O::여우비 히스클리프 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  흙빛 잔상을 끌며 우산 창으로 돌진
##  0.16  첫 타: 펼친 우산에 부딪치는 주황 섬광(별) + 주황 이중 고리 + 불티
##  0.50  다시 돌진: 흙빛 바람 줄기 → 청록 물보라가 터지며 앞으로 뻗는 흰 청록 빛줄기
##  0.62  청록 초승달 베기 세 줄 + 흩어지는 파편
##  0.95  몸을 돌리며 모래빛·청록 소용돌이
##  1.20  위로 찔러 올리기: 청록 빛기둥 + 겹겹이 도는 가로 청록 고리 + 옆으로 튀는 주황 불티 줄

const T_HIT1 := 0.16
const T_DASH2 := 0.5
const T_SLASH := 0.62
const T_SPIN := 0.95
const T_UP := 1.2
const DUST := Color(0.85, 0.62, 0.36, 0.6)
const ORANGE := Color(1.0, 0.55, 0.18)
const GOLD_HI := Color(1.0, 0.92, 0.7)
const TEAL := Color(0.35, 0.95, 0.8)
const TEAL_HI := Color(0.85, 1.0, 0.95)
const SAND := Color(0.8, 0.72, 0.55)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _splash: Array = []   ## 물보라 가장자리 들쭉날쭉: 반지름 배율
var _bits: Array = []     ## 파편: [방향, 속도, 크기]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> HeathcliffSunshowerVfx:
	var v := HeathcliffSunshowerVfx.new()
	v.life = 1.7
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 24:
		v._splash.append(randf_range(0.7, 1.25))
	for i in 10:
		v._bits.append([Vector2.from_angle(randf_range(-PI * 0.9, PI * 0.1)), randf_range(25, 55), randf_range(1.0, 2.2)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hc_sunshower", "ready"), at, v.facing, DUST, 3, 12.0)
	return v


func _hit_at() -> Vector2:
	return Vector2(26.0 * _flip, -6)


func _update(_delta: float) -> void:
	var fx := get_parent()
	var hit := global_position + _hit_at()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
		Gfx.flash(fx, hit, ORANGE, 1.0, 0.8, 0.2)
		Sparks.burst(fx, hit, ORANGE, 14, 60.0, 170.0, 0.45, Vector2.UP, PI, 1.2, Vector2(0, 120), 3.0)
	if _fired == 1 and t >= T_DASH2:
		_fired = 2
		Fx.ghosts(fx, IdentityArt.pose_texture("id_hc_sunshower", "strike"), global_position, facing, DUST, 3, 10.0)
	if _fired == 2 and t >= T_SLASH:
		_fired = 3
		Gfx.flash(fx, hit, TEAL, 0.9, 0.7, 0.18)
	if _fired == 3 and t >= T_UP:
		_fired = 4
		Gfx.flash(fx, hit + Vector2(0, -10), TEAL_HI, 1.0, 0.8, 0.22)
		Sparks.burst(fx, hit, ORANGE, 10, 80.0, 200.0, 0.4, Vector2(_flip, 0), 0.4, 1.0, Vector2.ZERO, 2.5)


func _draw_base() -> void:
	var c := _hit_at()
	# 베기 뒤 흩어지는 검은 파편
	var f := t - T_SLASH
	if f > 0.0 and f < 0.55:
		var p := f / 0.55
		for b: Array in _bits:
			var d: Vector2 = b[0]
			var pos := c + Vector2(d.x * _flip, d.y) * float(b[1]) * Fx.ease_out(p, 2.0) + Vector2(0, 40.0 * p * p)
			draw_rect(Rect2(pos, Vector2.ONE * float(b[2])), Color(0.08, 0.08, 0.1, 1.0 - p))


func draw_glow(ci: CanvasItem) -> void:
	var c := _hit_at()
	# 돌진: 흙빛 바람 줄기 (두 번)
	for t0: float in [0.0, T_DASH2]:
		var a := 1.0 - clampf((t - t0) / 0.2, 0.0, 1.0)
		if t >= t0 and a > 0.0:
			for k in 4:
				var y := -14.0 + k * 6.0
				Fx.streak(ci, Vector2(-44 * _flip, y), Vector2(-4 * _flip, y + 2), 3.5, Color(DUST, 0.7 * a))
	# 첫 타: 주황 별 섬광 + 이중 고리
	var f1 := t - T_HIT1
	if f1 > 0.0 and f1 < 0.4:
		var p := f1 / 0.4
		var a1 := 1.0 - p
		Fx.glow(ci, c, 26.0 * (1.0 - p * 0.4), Color(ORANGE, 0.55 * a1))
		Fx.star(ci, c, 22.0 * (1.0 - p * 0.5), Color(GOLD_HI, a1))
		Fx.ring(ci, c, 8.0 + 16.0 * Fx.ease_out(p), 2.5 * a1 + 0.5, Color(ORANGE, a1))
		Fx.ring(ci, c, 4.0 + 10.0 * Fx.ease_out(p), 1.5, Color(GOLD_HI, a1 * 0.8), 0.45, 0.5 * _flip)
	# 다시 돌진: 청록 물보라(들쭉날쭉 타원) + 앞으로 뻗는 흰 청록 빛줄기
	var f2 := t - (T_DASH2 + 0.08)
	if f2 > 0.0 and f2 < 0.4:
		var p := f2 / 0.4
		var a2 := 1.0 - p
		var pts := PackedVector2Array()
		var n := _splash.size()
		for i in n:
			var ang := TAU * i / n
			var r := (14.0 + 12.0 * Fx.ease_out(p)) * float(_splash[i])
			pts.append(c + Vector2(-8 * _flip, 4) + Vector2(cos(ang) * r * 1.5, sin(ang) * r * 0.55))
		ci.draw_colored_polygon(pts, Color(TEAL, 0.35 * a2))
		pts.append(pts[0])
		ci.draw_polyline(pts, Color(TEAL_HI, 0.9 * a2), 2.0)
		Fx.glow(ci, c + Vector2(-8 * _flip, 4), 22.0, Color(TEAL, 0.35 * a2))
		Fx.streak(ci, c + Vector2(-20 * _flip, 2), c + Vector2(26 * _flip, -2), 5.0 * a2 + 1.0, Color(TEAL_HI, a2))
	# 청록 초승달 베기 세 줄 (세로로 길쭉, 조금씩 어긋나게)
	for k in 3:
		var fs := t - T_SLASH - k * 0.05
		if fs > 0.0 and fs < 0.3:
			var p := fs / 0.3
			var a := 1.0 - p
			var cc := c + Vector2((k * 6 - 6) * _flip, 0)
			var arc := Fx.arc_points(Vector2.ZERO, 14.0, -PI * 0.5, PI * 0.5, 14)
			var w := PackedVector2Array()
			for q: Vector2 in arc:
				w.append(cc + Vector2(q.x * 0.35 * _flip, q.y * (0.8 + 0.4 * p)))
			ci.draw_polyline(w, Color(TEAL_HI, a), 2.0)
	# 몸을 돌리며 소용돌이: 두꺼운 모래빛 호 + 청록 호
	var f3 := t - T_SPIN
	if f3 > 0.0 and f3 < 0.35:
		var p := f3 / 0.35
		var a3 := 1.0 - p
		var sc := c + Vector2(-6 * _flip, -4)
		var rot := p * PI * 1.6 * _flip
		ci.draw_arc(sc, 16.0, rot, rot + PI * 1.3, 24, Color(SAND, 0.8 * a3), 5.0)
		ci.draw_arc(sc, 12.0, rot + PI, rot + PI * 2.0, 18, Color(TEAL, 0.7 * a3), 2.0)
	# 위로 찔러 올리기: 청록 빛기둥 + 겹겹이 가로 고리
	var f4 := t - T_UP
	if f4 > 0.0 and f4 < 0.5:
		var p := f4 / 0.5
		var a4 := 1.0 - p
		var base := c + Vector2(0, 8)
		Fx.streak(ci, base, base + Vector2(0, -60.0 * Fx.ease_out(minf(1.0, p * 3.0))), 15.0 * a4 + 2.0, Color(TEAL, 0.9 * a4))
		Fx.streak(ci, base, base + Vector2(0, -56.0 * Fx.ease_out(minf(1.0, p * 3.0))), 6.0 * a4 + 1.0, Color(TEAL_HI, a4))
		Fx.glow(ci, base + Vector2(0, -20), 20.0, Color(TEAL, 0.4 * a4))
		for k in 3:
			var y := -14.0 - k * 12.0
			Fx.ring(ci, base + Vector2(0, y), 10.0 + 8.0 * p + k * 2.0, 2.4, Color(TEAL_HI, a4), 0.22, 0.0)
