class_name SmirkVfx
extends FxNode
## 비릿한 웃음 (동랑 2페이즈) 연출, 게임 오리지널.
##  발동 순간: 몸 앞에 먹빛 초승달 웃음이 찢어지듯 벌어짐 (옅은 붉은 테두리, 이빨 자국),
##   바닥까지 떨어졌던 정신력 조각이 소용돌이치며 몸으로 빨려 들어가 0 으로 돌아옴, 붉은 번쩍임·충격파
##  지속 (3초): 몸을 감싸는 검붉은 일렁임 + 피해를 막아내는 금 간 막, 끝날 때 흩어짐

const INK := Color(0.08, 0.02, 0.04)
const RIM := Color(1.0, 0.55, 0.55)
const PALE := Color(0.95, 0.85, 0.8)
var _motes: Array = []  ## [각도, 거리, 크기, 회전 속도]
var _drips: Array = []  ## [x, 속도, 길이]


static func spawn(host: Node2D, offset: Vector2, dur: float) -> SmirkVfx:
	var v := SmirkVfx.new()
	v.life = dur
	v.position = offset
	v.z_index = 22
	for i in 26:
		v._motes.append([randf() * TAU, randf_range(36.0, 70.0), randf_range(1.0, 2.4), randf_range(4.0, 8.0)])
	for i in 7:
		v._drips.append([randf_range(-16.0, 16.0), randf_range(14.0, 30.0), randf_range(3.0, 7.0)])
	host.add_child(v)
	var fx := host.get_parent()
	if fx:
		var at := host.global_position + offset
		Gfx.flash(fx, at, Color("#c84a5a"), 1.0, 1.6, 0.25)
		if Gfx.high:
			Shockwave.spawn(fx, at, 60.0, 0.014, 0.45)
			Sparks.burst(fx, at, Color("#ff8a8a"), 14, 30.0, 90.0, 0.6, Vector2.UP, 1.4, 1.6, Vector2(0, 140))
	return v


func _grin(ci: CanvasItem, w: float, open: float, col: Color, width: float) -> void:
	# 위로 휜 초승달 입: 윗선과 아랫선
	var pts_top := PackedVector2Array()
	var pts_bot := PackedVector2Array()
	for i in 17:
		var u := i / 16.0 * 2.0 - 1.0
		var x := u * w
		var ytop := -u * u * w * 0.3 + w * 0.1 - u * w * 0.12
		pts_top.append(Vector2(x, ytop))
		pts_bot.append(Vector2(x, ytop + open * (1.0 - u * u)))
	ci.draw_polyline(pts_top, col, width)
	ci.draw_polyline(pts_bot, col, width)


func _draw_base() -> void:
	var g := Fx.ease_out(clampf(t / 0.18, 0.0, 1.0))
	var fade_in := 1.0 - clampf((t - 0.5) / 0.4, 0.0, 1.0)
	var end_a := 1.0 - clampf((t - (life - 0.35)) / 0.35, 0.0, 1.0)
	# 지속: 검붉은 일렁임 (몸 둘레의 먹빛 아지랑이)
	var hold := clampf(t / 0.3, 0.0, 1.0) * end_a
	for k in 6:
		var ang := t * 1.4 + k * TAU / 6.0
		var p := Vector2(cos(ang) * 18.0, sin(ang) * 9.0 + 4.0)
		draw_circle(p, 6.0 + 2.0 * sin(t * 5.0 + k), Color(INK, 0.22 * hold))
	# 발동: 먹빛 초승달 웃음 (안쪽은 칠하고 테두리는 옅은 붉은빛)
	if fade_in > 0.0:
		var w := 17.0 * g
		var open := 9.0 * g
		var poly := PackedVector2Array()
		for i in 17:
			var u := i / 16.0 * 2.0 - 1.0
			poly.append(Vector2(u * w, -u * u * w * 0.3 + w * 0.1 - u * w * 0.12 - 8.0))
		for i in 17:
			var u := 1.0 - i / 16.0 * 2.0
			poly.append(Vector2(u * w, -u * u * w * 0.3 + w * 0.1 - u * w * 0.12 + open * (1.0 - u * u) - 8.0))
		if w > 1.0:
			draw_colored_polygon(poly, Color(INK, 0.92 * fade_in))
		draw_set_transform(Vector2(0, -8))
		_grin(self, w + 1.0, open + 1.5, Color(RIM, 0.85 * fade_in), 1.4)
		# 이빨 자국
		for i in 7:
			var u := (i - 3) / 3.6
			var x := u * w
			var y := -u * u * w * 0.3 + w * 0.1 - u * w * 0.12
			draw_line(Vector2(x, y), Vector2(x, y + open * (1.0 - u * u) * 0.45), Color(PALE, 0.8 * fade_in), 1.0)
		draw_set_transform(Vector2.ZERO)
		# 입가에서 흘러내리는 먹 방울
		for d: Array in _drips:
			var q := clampf((t - 0.12) / 0.6, 0.0, 1.0)
			if q > 0.0:
				var top := Vector2(float(d[0]) * g, -2.0)
				var bot := top + Vector2(0, float(d[1]) * q)
				draw_line(top, bot, Color(INK, 0.85 * fade_in), 1.6)
				draw_circle(bot, 1.4, Color(RIM.darkened(0.4), 0.8 * fade_in))


func draw_glow(ci: CanvasItem) -> void:
	var fade_in := 1.0 - clampf((t - 0.5) / 0.4, 0.0, 1.0)
	var end_a := 1.0 - clampf((t - (life - 0.35)) / 0.35, 0.0, 1.0)
	# 빨려 들어오는 정신력 조각 (0 으로 돌아옴)
	var q := clampf(t / 0.5, 0.0, 1.0)
	if q < 1.0:
		for m: Array in _motes:
			var ang := float(m[0]) + float(m[3]) * t
			var r := float(m[1]) * (1.0 - Fx.ease_out(q))
			var p := Vector2(cos(ang), sin(ang) * 0.6) * r
			var p2 := Vector2(cos(ang - 0.25), sin(ang - 0.25) * 0.6) * (r + 6.0)
			Fx.streak(ci, p2, p, float(m[2]), Color(PALE.lerp(RIM, 0.5), 1.0 - q * 0.6))
		Fx.glow(ci, Vector2.ZERO, 8.0 + 22.0 * q, Color(RIM, 0.6 * (1.0 - q)))
	if fade_in > 0.0:
		Fx.glow(ci, Vector2(0, -8), 30.0, Color(0.9, 0.2, 0.25, 0.35 * fade_in))
		Fx.ring(ci, Vector2.ZERO, 14.0 + 40.0 * Fx.ease_out(clampf(t / 0.4, 0.0, 1.0)), 2.2 * fade_in, Color(RIM, fade_in), 0.5)
	# 지속: 피해를 막는 금 간 막 (일렁이는 타원 + 금)
	var hold := clampf((t - 0.3) / 0.3, 0.0, 1.0) * end_a
	if hold > 0.0:
		var pulse := 0.75 + 0.25 * sin(t * 6.0)
		Fx.ring(ci, Vector2(0, 2), 22.0, 1.4 * hold, Color(0.85, 0.35, 0.4, 0.55 * hold * pulse), 1.15)
		Fx.ring(ci, Vector2(0, 2), 18.0, 0.8 * hold, Color(PALE, 0.35 * hold * pulse), 1.15)
		for k in 4:
			var a := k * TAU / 4.0 + 0.6
			var base := Vector2(cos(a) * 22.0, sin(a) * 25.0 + 2.0)
			var inward := -base.normalized()
			Fx.streak(ci, base, base + inward * 5.0 + inward.orthogonal() * 2.0, 0.8 * hold, Color(PALE, 0.6 * hold))
		# 머리 위에 희미하게 남는 웃음
		_grin(ci, 7.0, 3.0, Color(RIM, 0.5 * hold * pulse), 1.0)
