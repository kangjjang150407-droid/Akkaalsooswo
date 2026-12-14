class_name HeohwanVfx
extends FxNode
## 허환경 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 둘레로 기울어진 큰 푸른 물빛 고리 베기가 휘돈다 (흰 테 + 물방울)
##  0.05  붉은 천 자락이 펄럭이며 휘감기고, 흰 종잇조각이 흩날린다
##  0.40  반경 안에 푸른 안개 기둥이 피어오르며 반짝이고, 바닥에 물결 고리가 겹겹이 퍼진다

const SWEEP_T := 0.3
var radius := 95.0
var _papers: Array = []   ## [위치, 속도, 회전, 크기, 지연]
var _drops: Array = []    ## 고리 위 물방울 [각도, 바깥 거리]
var _ribbons: Array = []  ## 붉은 천 [기준 각도, 반지름, 위상]
var _mist: Array = []     ## 안개 덩이 [위치, 크기, 위상]


static func spawn(parent: Node, at: Vector2, r: float) -> HeohwanVfx:
	var v := HeohwanVfx.new()
	v.life = 1.5
	v.radius = r
	v.global_position = at
	v.z_index = 6
	for i in 16:
		v._papers.append([Vector2(randf_range(-r * 0.7, r * 0.7), randf_range(-40, 0)), Vector2(randf_range(-30, 30), randf_range(-40, -10)), randf() * TAU, randf_range(2.0, 3.5), randf_range(0.05, 0.35)])
	for i in 18:
		v._drops.append([randf() * TAU, randf_range(2, 10)])
	for i in 2:
		v._ribbons.append([i * PI + randf_range(-0.3, 0.3), r * randf_range(0.35, 0.55), randf() * TAU])
	for i in 12:
		v._mist.append([Vector2(randf_range(-r * 0.6, r * 0.6), randf_range(-50, 0)), randf_range(14, 24), randf() * TAU])
	parent.add_child(v)
	Sparks.burst(parent, at, Color(0.55, 0.8, 1.0), 20, 60.0, 200.0, 0.55, Vector2.ZERO, PI, 1.2, Vector2(0, 40), 2.5)
	Shockwave.spawn(parent, at, r, 0.014, 0.5)
	return v


func _fade() -> float:
	return 1.0 - clampf((t - 1.0) / 0.5, 0.0, 1.0)


## 기울어진 고리 위의 점
func _ring_pt(a: float, r: float) -> Vector2:
	return Vector2(cos(a) * r, sin(a) * r * 0.42).rotated(-0.25) + Vector2(0, -10)


func _draw_base() -> void:
	var f := _fade()
	# 붉은 천 자락 (펄럭이며 휘감김)
	var rf := 1.0 - clampf((t - 0.5) / 0.4, 0.0, 1.0)
	if t > 0.05 and rf > 0.0:
		for rb: Array in _ribbons:
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			var base := float(rb[0]) + t * 7.0
			for i in 12:
				var u := float(i) / 11.0
				var a := base - u * 1.4
				var p := _ring_pt(a, float(rb[1]) * (1.0 + 0.3 * u)) + Vector2(0, sin(u * 9.0 + t * 20.0 + float(rb[2])) * 3.0)
				pts.append(p)
				ws.append(4.0 * (1.0 - u * 0.6))
				cs.append(Color(0.55, 0.05, 0.06, 0.95 * rf * (1.0 - u * 0.5)))
			Fx.ribbon(self, pts, ws, cs)
	# 흰 종잇조각
	for pp: Array in _papers:
		var p := clampf((t - float(pp[4])) / 1.0, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var pos: Vector2 = pp[0] + (pp[1] as Vector2) * Fx.ease_out(p, 2.0) + Vector2(0, 20.0 * p * p)
		var rot := float(pp[2]) + t * 5.0
		var s := float(pp[3])
		var sq := absf(cos(t * 8.0 + float(pp[2])))  # 뒤집히며 납작해짐
		var dx := Vector2.from_angle(rot) * s
		var dy := Vector2.from_angle(rot + PI * 0.5) * s * (0.3 + 0.7 * sq)
		draw_colored_polygon(PackedVector2Array([pos - dx - dy, pos + dx - dy, pos + dx + dy, pos - dx + dy]), Color(0.97, 0.98, 1.0, 0.95 * (1.0 - p) * f))


func draw_glow(ci: CanvasItem) -> void:
	var f := _fade()
	# 1) 푸른 물빛 고리 베기
	var sp := Fx.ease_out(t / SWEEP_T, 2.0)
	var sf := 1.0 - clampf((t - SWEEP_T) / 0.35, 0.0, 1.0)
	if sf > 0.0:
		var r := radius * 0.85
		var a0 := -PI * 0.9
		var a1 := a0 + TAU * 0.95 * sp
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		var ws2 := PackedFloat32Array()
		var cs2 := PackedColorArray()
		for i in 41:
			var u := float(i) / 40.0
			pts.append(_ring_pt(lerpf(a0, a1, u), r))
			var w := (3.0 + 9.0 * u) * sf
			ws.append(w)
			cs.append(Color(0.2, 0.55, 1.0, 0.8 * u * sf))
			ws2.append(w * 0.25)
			cs2.append(Color(0.9, 0.97, 1.0, u * sf))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.ribbon(ci, pts, ws2, cs2)
		Fx.glow(ci, _ring_pt(a1, r), 14.0, Color(0.6, 0.85, 1.0, 0.8 * sf))
		# 고리 바깥 물방울
		for d: Array in _drops:
			var a := float(d[0])
			if fposmod(a - a0, TAU) > fposmod(a1 - a0, TAU) or sp < 0.05:
				continue
			var pos := _ring_pt(a, r + float(d[1]) + 10.0 * (1.0 - sf))
			Fx.glow(ci, pos, 2.6, Color(0.6, 0.85, 1.0, 0.9 * sf))
	# 붉은 천 자락의 옅은 빛
	var rf := 1.0 - clampf((t - 0.5) / 0.4, 0.0, 1.0)
	if t > 0.05 and rf > 0.0:
		for rb: Array in _ribbons:
			Fx.glow(ci, _ring_pt(float(rb[0]) + t * 7.0, float(rb[1])), 6.0, Color(1.0, 0.2, 0.2, 0.5 * rf))
	# 2) 푸른 안개 기둥 + 반짝임
	var mk := t - 0.4
	if mk > 0.0:
		var ma := clampf(mk / 0.2, 0.0, 1.0) * f
		for m: Array in _mist:
			var pos: Vector2 = m[0] + Vector2(sin(t * 1.5 + float(m[2])) * 3.0, -mk * 10.0)
			Fx.glow(ci, pos, float(m[1]), Color(0.35, 0.65, 1.0, 0.32 * ma))
			var tw := 0.5 + 0.5 * sin(t * 14.0 + float(m[2]) * 3.0)
			Fx.glow(ci, pos + Vector2(4, -6), 1.6, Color(0.9, 0.97, 1.0, tw * ma))
		# 바닥 물결 고리 (겹겹이 퍼짐)
		for j in 3:
			var q := fposmod(mk * 0.9 - j * 0.33, 1.0)
			Fx.ring(ci, Vector2(0, 4), radius * (0.3 + 0.7 * q), 1.4, Color(0.6, 0.85, 1.0, 0.8 * (1.0 - q) * ma), 0.28)
