class_name EbonyVfx
extends FxNode
## 검은줄기 연출 (게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  범위 바닥에 검은 뿌리 그림자가 번지고 흙먼지가 인다
##  0.10  날카로운 검은 줄기(흰·분홍 날)가 차례로 비스듬히 솟는다
##  0.30  녹색 잎이 흩날린다
##  0.75  줄기가 가라앉으며 사라진다

var radius := 55.0
var _stems: Array = []   ## [밑동, 높이, 기울기, 폭, 지연]
var _leaves: Array = []  ## [위치, 속도, 회전, 지연]
var _dust: Array = []    ## [위치, 크기]


static func spawn(parent: Node, at: Vector2, r: float) -> EbonyVfx:
	var v := EbonyVfx.new()
	v.life = 1.3
	v.radius = r
	v.global_position = at
	v.z_index = 21
	for i in 16:
		var a := randf() * TAU
		var d := sqrt(randf()) * r
		v._stems.append([Vector2(cos(a) * d, sin(a) * d * 0.45 + 4), randf_range(26, 48), randf_range(-0.45, 0.45), randf_range(2.5, 4.5), randf_range(0.0, 0.25)])
	for i in 18:
		v._leaves.append([Vector2(randf_range(-r, r), randf_range(-30, 0)), Vector2(randf_range(-40, 40), randf_range(-50, -10)), randf() * TAU, randf_range(0.2, 0.4)])
	for i in 10:
		v._dust.append([Vector2(randf_range(-r, r), randf_range(-r * 0.35, r * 0.35) + 6), randf_range(6, 12)])
	parent.add_child(v)
	Sparks.burst(parent, at, Color(0.95, 0.85, 0.95), 14, 60.0, 180.0, 0.5, Vector2(0, -1), 0.8, 1.2, Vector2(0, 60), 2.0)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.8) / 0.5, 0.0, 1.0)


func _draw_base() -> void:
	var f := _fade()
	# 검은 뿌리 그림자
	var g := Fx.ease_out(clampf(t / 0.15, 0.0, 1.0), 2.0)
	var poly := PackedVector2Array()
	for i in 28:
		var a := TAU * i / 28.0
		poly.append(Vector2(cos(a) * radius * g * (0.9 + 0.1 * sin(i * 3.1)), sin(a) * radius * 0.42 * g + 6))
	draw_colored_polygon(poly, Color(0.06, 0.04, 0.06, 0.55 * f))
	# 흙먼지
	for ds: Array in _dust:
		var dk := clampf((t - 0.1) / 0.6, 0.0, 1.0)
		if dk <= 0.0:
			continue
		draw_circle((ds[0] as Vector2) + Vector2(0, -dk * 8.0), float(ds[1]) * (0.6 + dk), Color(0.45, 0.35, 0.22, 0.35 * (1.0 - dk)))
	# 검은 줄기 (흰·분홍 날)
	for s: Array in _stems:
		var sk := t - 0.1 - float(s[4])
		if sk <= 0.0:
			continue
		var up := Fx.ease_out(clampf(sk / 0.08, 0.0, 1.0), 3.0) * (1.0 - clampf((t - 0.85) / 0.35, 0.0, 1.0))
		if up <= 0.0:
			continue
		var base: Vector2 = s[0]
		var h := float(s[1]) * up
		var tip := base + Vector2(float(s[2]) * h, -h)
		var w := float(s[3])
		draw_colored_polygon(PackedVector2Array([base + Vector2(-w, 0), tip, base + Vector2(w, 0)]), Color(0.12, 0.08, 0.12, 0.95))
		draw_line(base + Vector2(w * 0.6, 0), tip, Color(0.98, 0.88, 0.96, 0.95), 1.2)
	# 녹색 잎
	for lf: Array in _leaves:
		var lk := t - float(lf[3])
		if lk <= 0.0:
			continue
		var q := clampf(lk / 0.8, 0.0, 1.0)
		if q >= 1.0:
			continue
		var pos: Vector2 = lf[0] + (lf[1] as Vector2) * lk + Vector2(sin(lk * 7.0 + float(lf[2])) * 4.0, 30.0 * lk * lk)
		var rot := float(lf[2]) + lk * 6.0
		var dx := Vector2.from_angle(rot) * 2.5
		var dy := Vector2.from_angle(rot + PI * 0.5) * 1.2
		draw_colored_polygon(PackedVector2Array([pos - dx, pos + dy, pos + dx, pos - dy]), Color(0.35, 0.75, 0.3, 0.9 * (1.0 - q)))


func draw_glow(ci: CanvasItem) -> void:
	# 줄기 끝 반짝임
	for s: Array in _stems:
		var sk := t - 0.1 - float(s[4])
		if sk <= 0.0 or sk > 0.25:
			continue
		var q := sk / 0.25
		var base: Vector2 = s[0]
		var h := float(s[1]) * Fx.ease_out(clampf(sk / 0.08, 0.0, 1.0), 3.0)
		Fx.glow(ci, base + Vector2(float(s[2]) * h, -h), 6.0, Color(1.0, 0.85, 0.95, 0.9 * (1.0 - q)))
		Fx.streak(ci, base, base + Vector2(float(s[2]) * h, -h), 2.0, Color(1.0, 0.8, 0.95, 0.6 * (1.0 - q)))
