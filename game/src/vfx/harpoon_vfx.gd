class_name HarpoonVfx
extends FxNode
## 작살박이 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  청록 물빛 작살이 단테 쪽에서 대상으로 날아간다 (뾰족한 물살 + 물방울)
##  0.14  꽂힘: 대상에 세로로 선 청록 물 고리(밝은 테) + 꿰뚫는 붉은 광선 + 핏방울 + 집중선
##  0.30  팽팽한 작살줄이 단테까지 이어졌다가 당겨진다
##  0.40  대상 발밑에서 짙은 녹색 물보라가 솟구쳤다 흩어진다

const T_HIT := 0.14

var from_local := Vector2.ZERO  ## 던진 곳 (이 노드 = 대상 기준)
var _dir := Vector2.RIGHT
var _bubbles: Array = []  ## [위치 비율, 옆 흔들림, 크기]
var _blood: Array = []    ## [방향, 속도, 크기]
var _splash: Array = []   ## [각도, 길이, 폭, 지연]
var _fired := false


static func spawn(parent: Node, from: Vector2, target: Vector2) -> HarpoonVfx:
	var v := HarpoonVfx.new()
	v.life = 1.2
	v.global_position = target
	v.z_index = 7
	v.from_local = from - target
	v._dir = (-v.from_local).normalized() if v.from_local.length() > 0.01 else Vector2.RIGHT
	for i in 10:
		v._bubbles.append([randf(), randf_range(-6, 6), randf_range(1.0, 2.2)])
	for i in 12:
		v._blood.append([v._dir.rotated(randf_range(-0.5, 0.5)), randf_range(30, 80), randf_range(1.5, 3.0)])
	for i in 16:
		v._splash.append([randf_range(-PI * 0.95, -PI * 0.05), randf_range(18, 38), randf_range(0.1, 0.2), randf_range(0.0, 0.12)])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	if not _fired and t >= T_HIT:
		_fired = true
		var fx := get_parent()
		Sparks.burst(fx, global_position, Color(0.4, 0.95, 0.85), 18, 60.0, 200.0, 0.5, _dir, 0.9, 1.3, Vector2(0, 80), 3.0)
		Sparks.burst(fx, global_position, Color(0.85, 0.1, 0.08), 10, 50.0, 140.0, 0.5, _dir, 0.6, 1.4, Vector2(0, 120), 3.0)
		Shockwave.spawn(fx, global_position, 50.0, 0.014, 0.4)


## 작살 머리 위치 (날아가는 중)
func _head() -> Vector2:
	return from_local.lerp(Vector2.ZERO, Fx.ease_out(clampf(t / T_HIT, 0.0, 1.0), 1.5))


func _draw_base() -> void:
	# 작살줄 (검은 줄, 꽂힌 뒤 팽팽했다가 당겨지며 사라짐)
	var rf := 1.0 - clampf((t - 0.55) / 0.35, 0.0, 1.0)
	if rf > 0.0:
		var head := _head()
		var sag := 6.0 * (1.0 - clampf((t - T_HIT) / 0.15, 0.0, 1.0))
		var pts := PackedVector2Array()
		for i in 13:
			var u := float(i) / 12.0
			pts.append(from_local.lerp(head, u) + Vector2(0, sin(u * PI) * sag))
		draw_polyline(pts, Color(0.12, 0.1, 0.08, 0.9 * rf), 1.4, true)
	# 작살 (날아가는 중엔 머리에, 꽂힌 뒤엔 대상에 박힘)
	var hf := 1.0 - clampf((t - 0.6) / 0.3, 0.0, 1.0)
	if hf > 0.0:
		var h := _head()
		var back := h - _dir * 16.0
		draw_line(back, h, Color(0.3, 0.24, 0.18, hf), 2.0, true)
		var side := _dir.orthogonal()
		draw_colored_polygon(PackedVector2Array([h + _dir * 6.0, h + side * 3.0, h - side * 3.0]), Color(0.85, 0.9, 0.92, hf))
		draw_line(h + side * 2.0, h - _dir * 4.0 + side * 5.0, Color(0.85, 0.9, 0.92, hf), 1.2, true)
	# 물보라 (짙은 녹색 뾰족한 물살)
	var w := t - 0.38
	if w > 0.0:
		for s: Array in _splash:
			var p := clampf((w - float(s[3])) / 0.5, 0.0, 1.0)
			if p <= 0.0 or p >= 1.0:
				continue
			var a := float(s[0])
			var ln := float(s[1]) * sin(p * PI)
			var base := Vector2(cos(a) * 8.0, 8.0)
			var tip := base + Vector2.from_angle(a) * ln
			var wd := float(s[2])
			var l := base + Vector2.from_angle(a - PI * 0.5) * ln * wd
			var r := base + Vector2.from_angle(a + PI * 0.5) * ln * wd
			var col := Color(0.06, 0.32, 0.26, 0.9 * (1.0 - p))
			Fx.tri(self, l, tip, r, col, Color(0.2, 0.6, 0.5, 0.0), col)


func draw_glow(ci: CanvasItem) -> void:
	var h := _head()
	# 날아가는 물빛 작살 꼬리
	var ff := 1.0 - clampf((t - T_HIT) / 0.15, 0.0, 1.0)
	if ff > 0.0:
		var tail := h - _dir * minf(70.0, from_local.length())
		Fx.streak(ci, tail, h, 9.0, Color(0.25, 0.85, 0.8, 0.7 * ff))
		Fx.streak(ci, tail.lerp(h, 0.4), h, 3.0, Color(0.85, 1.0, 0.98, ff))
		Fx.glow(ci, h, 10.0, Color(0.5, 1.0, 0.95, ff))
		for b: Array in _bubbles:
			var pos := tail.lerp(h, float(b[0])) + _dir.orthogonal() * float(b[1])
			Fx.ring(ci, pos, float(b[2]) + 1.0, 0.8, Color(0.6, 1.0, 0.95, 0.7 * ff), 1.0, 0.0, 10)
	var k := t - T_HIT
	if k <= 0.0:
		return
	# 세로로 선 청록 물 고리
	var rp := clampf(k / 0.45, 0.0, 1.0)
	var ra := 1.0 - rp
	if ra > 0.0:
		var rr := 14.0 + 12.0 * Fx.ease_out(rp, 3.0)
		Fx.ring(ci, Vector2.ZERO, rr, 6.0 * ra + 1.0, Color(0.15, 0.7, 0.6, 0.7 * ra), 0.38, PI * 0.5, 40)
		Fx.ring(ci, Vector2.ZERO, rr, 1.4, Color(0.7, 1.0, 0.95, ra), 0.38, PI * 0.5, 40)
	# 꿰뚫는 붉은 광선 + 핏방울
	var bf := 1.0 - clampf(k / 0.3, 0.0, 1.0)
	if bf > 0.0:
		Fx.streak(ci, -_dir * 40.0, _dir * 34.0, 6.0 * bf + 1.0, Color(1.0, 0.35, 0.3, 0.8 * bf))
		Fx.streak(ci, -_dir * 30.0, _dir * 26.0, 1.6, Color(1.0, 0.85, 0.7, bf))
		Fx.glow(ci, Vector2.ZERO, 18.0, Color(1.0, 0.55, 0.2, 0.8 * bf))
		# 집중선
		for i in 10:
			var a := TAU * i / 10.0 + 0.2
			Fx.streak(ci, Vector2.from_angle(a) * 30.0, Vector2.from_angle(a) * (44.0 + 6.0 * (i % 3)), 1.2, Color(0.8, 1.0, 0.95, 0.5 * bf))
	var bp := clampf(k / 0.5, 0.0, 1.0)
	if bp < 1.0:
		for b: Array in _blood:
			var pos := (b[0] as Vector2) * float(b[1]) * Fx.ease_out(bp) + Vector2(0, 26.0 * bp * bp)
			Fx.glow(ci, pos, float(b[2]) * 2.0, Color(0.8, 0.06, 0.05, 0.8 * (1.0 - bp)))
