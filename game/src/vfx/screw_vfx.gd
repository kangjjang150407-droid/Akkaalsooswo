class_name ScrewVfx
extends FxNode
## 나사빠진 일격 연출 (게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 둘레에 형광 물감 얼룩(초록·자홍·청록)이 지직거리며 튄다 (어긋난 네모 조각)
##  0.16  청록 섬광
##  0.18  대상 쪽으로 가로로 길게 밀리는 물감 띠 (자홍 → 노랑 → 청록) + 어긋난 줄 조각 + 속도선
##  0.40  대상 자리에 형광 물감이 크게 튀어 번진다

const COLS := [Color(1.0, 0.2, 0.85), Color(1.0, 0.92, 0.2), Color(0.2, 0.95, 1.0), Color(0.35, 1.0, 0.3)]
var target := Vector2.ZERO
var _flecks: Array = []  ## 지직 조각 [위치, 크기, 색 번호, 지연]
var _bands: Array = []   ## 물감 띠 [세로 어긋남, 두께, 색 번호, 지연]
var _splats: Array = []  ## 튄 물감 [위치, 반지름, 색 번호]


static func spawn(parent: Node, from: Vector2, to: Vector2) -> ScrewVfx:
	var v := ScrewVfx.new()
	v.life = 1.2
	v.global_position = from
	v.target = to - from
	v.z_index = 21
	for i in 18:
		v._flecks.append([Vector2(randf_range(-22, 22), randf_range(-26, 10)), Vector2(randf_range(3, 9), randf_range(1.5, 4)), i % 4, randf_range(0.0, 0.15)])
	for i in 9:
		v._bands.append([randf_range(-12, 12), randf_range(3, 8), i % 3, i * 0.012])
	for i in 14:
		v._splats.append([v.target + Vector2(randf_range(-26, 26), randf_range(-16, 14)), randf_range(2.5, 7.0), i % 4])
	parent.add_child(v)
	Sparks.burst(parent, to, Color(1.0, 0.35, 0.9), 16, 80.0, 220.0, 0.5, Vector2.ZERO, PI, 1.2, Vector2(0, 30), 2.5)
	Sparks.burst(parent, to, Color(0.3, 1.0, 0.95), 12, 80.0, 200.0, 0.5, Vector2.ZERO, PI, 1.2, Vector2(0, 30), 2.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.75) / 0.45, 0.0, 1.0)


func _draw_base() -> void:
	var f := _fade()
	# 지직거리는 형광 조각 (단테 둘레, 0.25초)
	if t < 0.3:
		var ff := 1.0 - clampf((t - 0.18) / 0.12, 0.0, 1.0)
		for fl: Array in _flecks:
			if t < float(fl[3]):
				continue
			var jit := Vector2(roundf(sin(t * 60.0 + float(fl[3]) * 40.0)) * 3.0, 0)
			var c: Color = COLS[int(fl[2])]
			draw_rect(Rect2((fl[0] as Vector2) + jit, fl[1]), Color(c, 0.85 * ff))
	# 대상 자리에 번지는 물감
	var sk := t - 0.4
	if sk > 0.0:
		var g := Fx.ease_out(clampf(sk / 0.15, 0.0, 1.0), 2.0)
		for s: Array in _splats:
			var c: Color = COLS[int(s[2])]
			var p: Vector2 = s[0]
			draw_circle(p, float(s[1]) * g, Color(c, 0.75 * f))
			draw_circle(p + Vector2(float(s[1]) * 0.8, 1), float(s[1]) * 0.45 * g, Color(c, 0.6 * f))
	# 물감 띠 (가로로 밀림, 어긋난 조각)
	var bk := t - 0.18
	if bk > 0.0 and bk < 0.6:
		var bf := 1.0 - clampf((bk - 0.25) / 0.35, 0.0, 1.0)
		var dirx := signf(target.x) if absf(target.x) > 1.0 else 1.0
		for b: Array in _bands:
			var p := Fx.ease_out(clampf((bk - float(b[3])) / 0.18, 0.0, 1.0), 2.0)
			var y := target.y * p + float(b[0])
			var x0 := 0.0
			var x1 := (target.x + dirx * 30.0) * p
			var c: Color = COLS[int(b[2])]
			var shift: float = round(sin(t * 50.0 + float(b[0]))) * 4.0
			draw_rect(Rect2(minf(x0, x1) + shift, y, absf(x1 - x0), float(b[1])), Color(c, 0.7 * bf))


func draw_glow(ci: CanvasItem) -> void:
	# 청록 섬광
	if t > 0.14 and t < 0.32:
		var q := (t - 0.14) / 0.18
		Fx.glow(ci, target * 0.5, 60.0, Color(0.3, 1.0, 0.95, 0.55 * (1.0 - q)))
	# 속도선
	var bk := t - 0.18
	if bk > 0.0 and bk < 0.4:
		var q := bk / 0.4
		for i in 6:
			var y := target.y + (i - 2.5) * 6.0
			var x := target.x * clampf(bk / 0.15, 0.0, 1.0)
			Fx.streak(ci, Vector2(x - 60.0 * signf(target.x if absf(target.x) > 1.0 else 1.0), y), Vector2(x, y), 1.2, Color(1, 1, 1, 0.7 * (1.0 - q)))
		Fx.glow(ci, target, 22.0 * (1.0 - q), Color(1.0, 0.4, 0.95, 0.8 * (1.0 - q)))
	# 튄 물감 빛
	var sk := t - 0.4
	if sk > 0.0:
		var f := _fade()
		for s: Array in _splats:
			var c: Color = COLS[int(s[2])]
			Fx.glow(ci, s[0], float(s[1]) * 1.6, Color(c, 0.35 * f))
