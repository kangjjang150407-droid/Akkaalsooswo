class_name EmitterVfx
extends FxNode
## 표상 방출기 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 자리에서 흰 빛기둥이 위아래로 꽂힌다
##  0.04  바닥에 납작한 흰 타원 고리가 반경 끝에 번쩍 나타나 천천히 흐려진다 (안쪽은 그늘)
##  0.06  바닥이 중심에서 방사형으로 하얗게 금 간다
##  0.10  깨진 유리 같은 흰 파편들이 흩날리며 떨어지고, 삼각형 눈 문양이 떠오른다

var radius := 115.0
var _cracks: Array = []   ## [각도, 길이 배율, 꺾임들]
var _shards: Array = []   ## [x, y, 낙하 속도, 회전, 크기, 지연]
var _symbols: Array = []  ## [x, y, 크기, 지연]


static func spawn(parent: Node, pos: Vector2, r: float) -> EmitterVfx:
	var v := EmitterVfx.new()
	v.life = 1.35
	v.radius = r
	v.global_position = pos
	v.z_index = 6
	for i in 18:
		var bends: Array = []
		for k in 4:
			bends.append(randf_range(-0.25, 0.25))
		v._cracks.append([TAU * i / 18.0 + randf_range(-0.1, 0.1), randf_range(0.35, 0.8), bends])
	for i in 22:
		v._shards.append([randf_range(-r, r), randf_range(-r * 0.5, r * 0.2) - 20.0, randf_range(20, 60), randf() * TAU, randf_range(3.0, 7.0), randf_range(0.0, 0.3)])
	for i in 5:
		v._symbols.append([randf_range(-r * 0.6, r * 0.6), randf_range(-60, -20), randf_range(4.0, 6.5), randf_range(0.05, 0.35)])
	parent.add_child(v)
	Sparks.burst(parent, pos, Color(1.0, 1.0, 1.0), 20, 60.0, 220.0, 0.55, Vector2.ZERO, PI, 1.2, Vector2(0, 60), 2.5)
	Shockwave.spawn(parent, pos, r, 0.014, 0.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.85) / 0.5, 0.0, 1.0)


func _draw_base() -> void:
	var f := _fade()
	# 고리 안쪽 그늘
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(Vector2(cos(a) * radius, sin(a) * radius * 0.32 + 4.0))
	draw_colored_polygon(pts, Color(0.1, 0.07, 0.08, 0.35 * f * clampf(t / 0.08, 0.0, 1.0)))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	# 흰 빛기둥
	var pf := 1.0 - clampf((t - 0.05) / 0.45, 0.0, 1.0)
	if pf > 0.0:
		var h := 80.0 * Fx.ease_out(clampf(t / 0.06, 0.0, 1.0), 2.0)
		Fx.streak(ci, Vector2(0, -h), Vector2(0, 8), 10.0 * pf, Color(0.9, 0.92, 1.0, 0.45 * pf))
		Fx.streak(ci, Vector2(0, -h), Vector2(0, 8), 2.4, Color(1, 1, 1, pf))
		Fx.glow(ci, Vector2(0, 2), 22.0, Color(1, 1, 1, 0.7 * pf))
	# 바닥 흰 타원 고리 (번쩍 → 천천히 흐려짐)
	var ra := clampf(t / 0.04, 0.0, 1.0) * f
	if ra > 0.0:
		var flash := 1.0 - clampf((t - 0.04) / 0.25, 0.0, 1.0)
		Fx.ring(ci, Vector2(0, 4), radius, 6.0 + 6.0 * flash, Color(1, 0.95, 0.95, 0.35 * ra), 0.32)
		Fx.ring(ci, Vector2(0, 4), radius, 2.2, Color(1, 1, 1, 0.95 * ra), 0.32)
	# 방사형 균열
	var cp := Fx.ease_out(clampf((t - 0.06) / 0.15, 0.0, 1.0), 2.0)
	if cp > 0.0:
		for c: Array in _cracks:
			var a := float(c[0])
			var ln := radius * float(c[1]) * cp
			var prev := Vector2(0, 4)
			var bends: Array = c[2]
			for k in bends.size():
				var u := float(k + 1) / bends.size()
				var aa := a + float(bends[k])
				var p := Vector2(cos(aa) * ln * u, sin(aa) * ln * u * 0.32 + 4.0)
				Fx.streak(ci, prev, p, 1.2, Color(1, 1, 1, 0.8 * f))
				prev = p
	# 흩날리는 유리 파편
	for s: Array in _shards:
		var p := clampf((t - float(s[5])) / 1.0, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var pos := Vector2(float(s[0]), float(s[1]) + float(s[2]) * p)
		var d := Vector2.from_angle(float(s[3]) + t * 3.0)
		var sz := float(s[4])
		var a := 0.85 * (1.0 - p) * f
		Fx.tri(ci, pos + d * sz, pos + d.orthogonal() * sz * 0.4, pos - d * sz * 0.6, Color(1, 1, 1, a), Color(0.75, 0.78, 0.85, a * 0.6), Color(1, 1, 1, a * 0.3))
	# 떠오르는 삼각형 눈 문양
	for sy: Array in _symbols:
		var p := clampf((t - float(sy[3])) / 0.8, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var c := Vector2(float(sy[0]), float(sy[1]) - 14.0 * p)
		var s := float(sy[2])
		var a := sin(p * PI) * f
		var v0 := c + Vector2(0, -s)
		var v1 := c + Vector2(s * 0.9, s * 0.6)
		var v2 := c + Vector2(-s * 0.9, s * 0.6)
		var col := Color(1, 0.95, 0.9, 0.9 * a)
		Fx.streak(ci, v0, v1, 1.0, col)
		Fx.streak(ci, v1, v2, 1.0, col)
		Fx.streak(ci, v2, v0, 1.0, col)
		Fx.glow(ci, c + Vector2(0, s * 0.1), 2.0, col)
