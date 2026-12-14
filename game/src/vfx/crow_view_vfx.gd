class_name CrowViewVfx
extends FxNode
## 오감도 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 둘레가 잿빛 안개로 바래며(흑백), 검은 까마귀 깃털이 소용돌이치며 퍼진다
##  0.05  단테 자리에 검은 연기 기둥이 솟고 안에서 흰 빛점이 반짝인다
##  0.10  바닥에 먹빛 고리가 반경 끝까지 번진다
##  0.55  반경 곳곳에 먹물이 확 튀어 번진다 (뾰족한 먹 가시)

var radius := 120.0
var _feathers: Array = []  ## [각도, 거리 배율, 회전, 지연, 크기]
var _splats: Array = []    ## [위치, 크기, 가시들[각도, 길이]]
var _glints: Array = []    ## [x, y, 위상]
var _puffs: Array = []     ## 연기 기둥 덩이 [x, 높이, 크기]


static func spawn(parent: Node, pos: Vector2, r: float) -> CrowViewVfx:
	var v := CrowViewVfx.new()
	v.life = 1.4
	v.radius = r
	v.global_position = pos
	v.z_index = 6
	for i in 26:
		v._feathers.append([randf() * TAU, randf_range(0.25, 1.0), randf() * TAU, randf_range(0.0, 0.25), randf_range(3.0, 5.5)])
	for i in 7:
		var a := randf() * TAU
		var p := Vector2(cos(a), sin(a) * 0.5) * r * randf_range(0.35, 0.85)
		var sp: Array = []
		for k in 9:
			sp.append([randf() * TAU, randf_range(5, 15)])
		v._splats.append([p, randf_range(4.0, 8.0), sp])
	for i in 8:
		v._glints.append([randf_range(-10, 10), randf_range(-46, -6), randf() * TAU])
	for i in 9:
		v._puffs.append([randf_range(-6, 6), i * 6.0, randf_range(9, 14)])
	parent.add_child(v)
	Sparks.burst(parent, pos, Color(0.85, 0.85, 0.9), 14, 40.0, 140.0, 0.6, Vector2.UP, PI, 1.0, Vector2(0, -20), 2.0)
	Shockwave.spawn(parent, pos, r * 0.8, 0.012, 0.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 0.95) / 0.45, 0.0, 1.0)


## 타원 다각형 (바닥 원근)
func _ellipse(r: float, sq: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(Vector2(cos(a) * r, sin(a) * r * sq))
	return pts


func _draw_base() -> void:
	var f := _fade()
	var grow := Fx.ease_out(t / 0.3, 2.5)
	# 잿빛 안개 (흑백으로 바래는 공간)
	draw_colored_polygon(_ellipse(radius * grow, 0.55), Color(0.62, 0.63, 0.67, 0.28 * f))
	draw_colored_polygon(_ellipse(radius * grow * 0.6, 0.55), Color(0.75, 0.76, 0.8, 0.14 * f))
	# 바닥 먹빛 고리
	var rp := Fx.ease_out(clampf((t - 0.1) / 0.45, 0.0, 1.0), 2.0)
	if rp > 0.0:
		Fx.ring(self, Vector2(0, 4), radius * rp, 3.0 * (1.0 - rp * 0.5) + 0.8, Color(0.05, 0.05, 0.07, 0.75 * f), 0.5)
	# 검은 연기 기둥
	var pa := 1.0 - clampf((t - 0.6) / 0.6, 0.0, 1.0)
	var ph := Fx.ease_out(clampf((t - 0.05) / 0.3, 0.0, 1.0), 2.0)
	if pa > 0.0:
		for pf: Array in _puffs:
			var y := -float(pf[1]) * ph - 2.0
			var x := float(pf[0]) + sin(t * 3.0 + float(pf[1])) * 2.0
			draw_circle(Vector2(x, y), float(pf[2]) * (0.7 + 0.3 * ph), Color(0.07, 0.07, 0.09, 0.5 * pa))
	# 까마귀 깃털 (검은 곡선 깃, 소용돌이치며 퍼짐)
	for fe: Array in _feathers:
		var p := clampf((t - float(fe[3])) / 1.0, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var ang := float(fe[0]) + p * 1.6
		var dist := radius * float(fe[1]) * Fx.ease_out(p, 2.0)
		var pos := Vector2(cos(ang) * dist, sin(ang) * dist * 0.5 - 20.0 * sin(p * PI))
		var d := Vector2.from_angle(float(fe[2]) + t * 4.0) * float(fe[4])
		var side := d.orthogonal() * 0.35
		var col := Color(0.04, 0.04, 0.05, 0.95 * (1.0 - p * p))
		Fx.tri(self, pos - d, pos + side, pos + d, col, col, Color(col, 0.0))
		Fx.tri(self, pos - d, pos - side * 0.4, pos + d, col, col, Color(col, 0.0))
	# 먹물 튀김 (뾰족한 먹 가시가 확 번졌다 옅어짐)
	var sk := t - 0.55
	if sk > 0.0:
		var e := Fx.ease_out(clampf(sk / 0.12, 0.0, 1.0), 3.0)
		var a := (1.0 - clampf((sk - 0.3) / 0.5, 0.0, 1.0)) * 0.9
		for s: Array in _splats:
			var c: Vector2 = s[0]
			draw_circle(c, float(s[1]) * e, Color(0.03, 0.03, 0.04, a))
			for sp: Array in s[2]:
				var dd := Vector2.from_angle(float(sp[0]))
				var tip := c + Vector2(dd.x, dd.y * 0.6) * (float(s[1]) + float(sp[1]) * e)
				var sd := dd.orthogonal() * float(s[1]) * 0.25
				Fx.tri(self, c + sd, tip, c - sd, Color(0.03, 0.03, 0.04, a), Color(0.03, 0.03, 0.04, a), Color(0.03, 0.03, 0.04, a))
				draw_circle(tip + Vector2(dd.x, dd.y * 0.6) * 3.0, 1.0, Color(0.03, 0.03, 0.04, a))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	var grow := Fx.ease_out(t / 0.3, 2.5)
	# 안개 가장자리의 은빛 테
	Fx.ring(ci, Vector2.ZERO, radius * grow, 2.0, Color(0.85, 0.87, 0.92, 0.35 * f * (1.0 - grow * 0.5)), 0.55)
	# 연기 기둥 안의 흰 빛점
	var pa := 1.0 - clampf((t - 0.6) / 0.6, 0.0, 1.0)
	if pa > 0.0:
		for g: Array in _glints:
			var tw := 0.5 + 0.5 * sin(t * 18.0 + float(g[2]))
			Fx.glow(ci, Vector2(float(g[0]), float(g[1])), 3.0, Color(1, 1, 1, tw * pa))
	# 시작 섬광
	var hf := 1.0 - clampf(t / 0.25, 0.0, 1.0)
	if hf > 0.0:
		Fx.glow(ci, Vector2(0, -10), 30.0, Color(0.9, 0.92, 1.0, 0.22 * hf))
