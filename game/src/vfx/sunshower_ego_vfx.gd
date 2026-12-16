class_name SunshowerEgoVfx
extends FxNode
## 여우비 연출 (이상 E.G.O, 광역). 사용자 제공 일러스트·스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  단테 곁에 청록·흰빛의 세로 칼날 빛이 솟고, 바닥에서 흙탕물 가시가 튀어 오른다.
##        발밑엔 초록 타원 고리들이 겹겹이 번진다
##  0.20  하늘에서 접힌 우산들이 창처럼 바닥에 꽂힌다
##  0.45  앞쪽 위로 청록 거품 꽃(육각 거품 덩어리들)이 호를 그리며 터지고, 빛 띠가 그 사이를 훑는다
##  0.75  찢어진 짙은 청록 우산들이 반경 위로 아치를 이루며 펼쳐진다
##  1.00  반경 전체가 청록빛으로 물들고 굵은 빗줄기가 쏟아지며, 맞은 적마다 주황 베기 자국이 그어진다
##  1.60~ 비가 그치고 젖은 바닥이 반짝이며, 햇빛 고리(렌즈 빛)와 금빛 빛망울이 떠오른다 (여우비)

const TEAL := Color(0.3, 0.92, 0.72)
const TEAL_HI := Color(0.78, 1.0, 0.92)
const GREEN := Color(0.35, 1.0, 0.45)
const DARK := Color(0.06, 0.2, 0.19)
const MUD := Color(0.36, 0.27, 0.16)
const SUN := Color(1.0, 0.78, 0.38)
const T_SPEARS := 0.2
const T_BUBBLE := 0.45
const T_UMB := 0.75
const T_RAIN := 1.0
const T_SUN := 1.6
var radius := 110.0
var _rings: Array = []     ## 바닥 고리 [중심, 크기, 지연]
var _mud: Array = []       ## 흙탕물 가시 [x, 각도, 길이]
var _spears: Array = []    ## 꽂히는 접힌 우산 [x, y, 지연, 기울기]
var _bubbles: Array = []   ## 거품 [호 위치비, 바깥 거리, 크기, 회전, 지연]
var _umbrellas: Array = [] ## [중심, 크기, 기울기, 지연, 씨앗]
var _rain: Array = []      ## [x, y_end, 지연, 길이]
var _ripples: Array = []   ## [위치, 지연]
var _bokeh: Array = []     ## [위치, 크기, 위상]
var _hits: Array = []      ## 맞은 적 위치 (지역 좌표) [위치, 지연]


static func spawn(parent: Node, at: Vector2, r: float) -> SunshowerEgoVfx:
	var v := SunshowerEgoVfx.new()
	v.life = 2.5
	v.radius = r
	v.global_position = at
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


## 맞은 적 위치 등록 (전역 좌표)
func add_hit(at: Vector2) -> void:
	_hits.append([at - global_position, T_RAIN + 0.05 + randf() * 0.35])


func _build() -> void:
	var r := radius
	_rings.append([Vector2(0, 2), 26.0, 0.0])
	for i in 5:
		var ang := TAU * i / 5.0 + randf_range(-0.3, 0.3)
		_rings.append([Vector2(cos(ang) * randf_range(26.0, 48.0), sin(ang) * randf_range(10.0, 18.0) + 2.0), randf_range(14.0, 22.0), randf_range(0.08, 0.35)])
	for i in 10:
		_mud.append([randf_range(-26.0, 26.0), -PI * 0.5 + randf_range(-0.7, 0.7), randf_range(8.0, 20.0)])
	for i in 7:
		var ang := randf() * TAU
		var d := randf_range(0.35, 0.95) * r
		_spears.append([cos(ang) * d, sin(ang) * d * 0.45, T_SPEARS + randf() * 0.25, randf_range(-0.25, 0.25)])
	for i in 34:
		_bubbles.append([randf(), randf_range(-10.0, 12.0), randf_range(3.0, 6.5), randf() * TAU, randf() * 0.18])
	for i in 6:
		var f := (i + 0.5) / 6.0
		var ang := PI + f * PI
		_umbrellas.append([Vector2(cos(ang) * r * 0.75, sin(ang) * r * 0.32 - 34.0 + randf_range(-6.0, 6.0)), randf_range(18.0, 26.0), randf_range(-0.35, 0.35) + (f - 0.5) * 0.6, T_UMB + randf() * 0.15, randf() * 100.0])
	for i in 90:
		var ang := randf() * TAU
		var d := sqrt(randf()) * r
		_rain.append([cos(ang) * d, sin(ang) * d * 0.5, T_RAIN - 0.15 + randf() * 0.75, randf_range(14.0, 26.0)])
	for i in 16:
		var ang := randf() * TAU
		var d := sqrt(randf()) * r * 0.9
		_ripples.append([Vector2(cos(ang) * d, sin(ang) * d * 0.5), T_RAIN + randf() * 0.8])
	for i in 7:
		_bokeh.append([Vector2(randf_range(-r, r) * 0.8, randf_range(-90.0, -30.0)), randf_range(3.0, 9.0), randf() * TAU])


func _env(a: float, b: float, fin: float, fout: float) -> float:
	return clampf((t - a) / fin, 0.0, 1.0) * (1.0 - clampf((t - b) / fout, 0.0, 1.0))


## 거품 꽃 호: 단테 앞쪽 위로 크게 휘는 호
func _bubble_arc(f: float) -> Vector2:
	var ang := PI * 1.05 + f * PI * 0.9
	return Vector2(cos(ang) * radius * 0.55, sin(ang) * 30.0 - 20.0)


static func _hex(c: Vector2, r: float, rot: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 6:
		var a := rot + TAU * i / 6.0
		pts.append(c + Vector2(cos(a), sin(a)) * r * (0.85 + 0.15 * absf(sin(i * 1.9 + rot))))
	return pts


func _draw_base() -> void:
	var tint := _env(T_RAIN - 0.1, 1.7, 0.2, 0.5)
	# 젖은 바닥 (청록 물웅덩이)
	var wet := _env(0.9, 2.1, 0.3, 0.4)
	if wet > 0.0:
		Fx.ellipse(self, Vector2.ZERO, radius, Color(TEAL, 0.16 * wet), 0.5, 48)
		Fx.ellipse(self, Vector2.ZERO, radius * 0.6, Color(TEAL, 0.08 * wet), 0.5, 32)
		Fx.ring(self, Vector2.ZERO, radius * 0.95, 2.0, Color(TEAL, 0.3 * wet), 0.5, 0.0, 48)
	# 청록 화면 물듦
	if tint > 0.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.1, 0.55, 0.45, 0.16 * tint))
	# 흙탕물 가시
	var mq := clampf(t / 0.45, 0.0, 1.0)
	if mq < 1.0:
		for m: Array in _mud:
			var dv := Vector2.from_angle(float(m[1]))
			var g := Fx.ease_out(minf(1.0, mq * 3.0))
			var base_p := Vector2(float(m[0]), 2)
			var tip := base_p + dv * float(m[2]) * g
			var side := dv.orthogonal() * 2.2
			draw_colored_polygon(PackedVector2Array([base_p + side, base_p - side, tip]), Color(MUD, 0.9 * (1.0 - mq)))
			draw_circle(tip + dv * 4.0 * mq, 1.8 * (1.0 - mq), Color(MUD, 0.8 * (1.0 - mq)))
	# 꽂힌 접힌 우산
	for sp: Array in _spears:
		var dq := (t - float(sp[2])) / 0.08
		if dq <= 0.0:
			continue
		var fade := 1.0 - clampf((t - 1.3) / 0.3, 0.0, 1.0)
		if fade <= 0.0:
			continue
		var foot := Vector2(float(sp[0]), float(sp[1]))
		var up := Vector2(0, -1).rotated(float(sp[3]))
		var tip := foot + up * lerpf(-90.0, 0.0, minf(1.0, dq))
		var top := tip + up * 30.0
		var side := up.orthogonal()
		draw_colored_polygon(PackedVector2Array([tip, top - up * 8.0 + side * 3.5, top + up * 2.0, top - up * 8.0 - side * 3.5]), Color(DARK, 0.95 * fade))
		draw_line(tip, top, Color(0.02, 0.05, 0.05, fade), 1.0)
		draw_line(top, top + up * 5.0, Color(0.7, 0.6, 0.4, fade), 1.2)
	# 거품 꽃 (채움)
	var bq := (t - T_BUBBLE) / 0.65
	if bq > 0.0 and bq < 1.0:
		var reveal := Fx.ease_out(minf(1.0, bq * 3.0))
		var ba := 1.0 - clampf((bq - 0.55) / 0.45, 0.0, 1.0)
		for b: Array in _bubbles:
			if float(b[0]) > reveal:
				continue
			var p := _bubble_arc(float(b[0])) + Vector2(0, float(b[1])) - Vector2(0, 8.0 * bq)
			var rr := float(b[2]) * (0.6 + 0.4 * reveal) * (1.0 - 0.4 * maxf(0.0, bq - 0.6))
			draw_colored_polygon(_hex(p, rr, float(b[3]) + bq), Color(0.25, 0.75, 0.62, 0.38 * ba))
	# 찢어진 우산 아치
	for u: Array in _umbrellas:
		var g := Fx.ease_out(clampf((t - float(u[3])) / 0.22, 0.0, 1.0))
		if g <= 0.0:
			continue
		var ua := 0.95 * (1.0 - clampf((t - 1.9) / 0.5, 0.0, 1.0))
		if ua <= 0.0:
			continue
		var uc: Vector2 = u[0]
		_draw_umbrella(uc + Vector2(0, 6.0 * (t - float(u[3]))), float(u[1]) * g, float(u[2]), float(u[4]), ua)
	# 물결
	for rp: Array in _ripples:
		var rq := (t - float(rp[1])) / 0.5
		if rq > 0.0 and rq < 1.0:
			var rc: Vector2 = rp[0]
			Fx.ring(self, rc, 2.0 + 9.0 * rq, 1.0, Color(TEAL_HI, 0.65 * (1.0 - rq)), 0.42, 0.0, 16)
			if rq < 0.35:
				for k in 3:
					var sp := rc + Vector2((k - 1) * 2.5, -5.0 * sin(rq / 0.35 * PI))
					draw_rect(Rect2(sp, Vector2(1, 1)), Color(TEAL_HI, 0.8))


func _draw_umbrella(c: Vector2, s: float, rot: float, seed_v: float, ua: float) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var f := float(i) / 16.0
		var ang := PI + f * PI
		var tear := 1.0
		if i % 2 == 1:
			tear = 0.78 - 0.18 * absf(sin(seed_v + i))  # 살 사이 처진 천
		pts.append(c + Vector2(cos(ang) * s * tear, sin(ang) * s * 0.5 * tear).rotated(rot))
	pts.append(c + Vector2(0, s * 0.06).rotated(rot))
	if Geometry2D.triangulate_polygon(pts).size() > 0:
		draw_colored_polygon(pts, Color(0.1, 0.3, 0.28, ua))
	var rim := pts.slice(0, 17)
	draw_polyline(rim, Color(0.01, 0.05, 0.05, ua), 1.2)
	# 빛 받은 천 얼룩
	for i in range(3, 14, 4):
		var p := c.lerp(pts[i], 0.55)
		draw_circle(p, s * 0.1, Color(0.55, 0.48, 0.25, 0.55 * ua))
	# 찢어진 구멍
	for k in 2:
		var hp := c.lerp(pts[4 + k * 8], 0.7)
		draw_colored_polygon(PackedVector2Array([hp + Vector2(-2.5, -1), hp + Vector2(2.0, -2.0), hp + Vector2(1.0, 2.0)]), Color(0.01, 0.03, 0.03, ua))
	for i in range(0, 17, 2):  # 살대
		draw_line(c, pts[i], Color(0.0, 0.03, 0.03, ua), 0.8)
		draw_line(pts[i], pts[i] + (pts[i] - c).normalized() * 2.5, Color(0.0, 0.03, 0.03, ua), 1.0)
	draw_line(c + Vector2(0, -s * 0.2).rotated(rot), c + Vector2(0, s * 1.2).rotated(rot), Color(0.03, 0.03, 0.03, ua), 1.4)


func draw_glow(ci: CanvasItem) -> void:
	# 세로 칼날 빛
	var pq := t / 0.5
	if pq < 1.0:
		var pa := 1.0 - pq
		var h := 120.0 * Fx.ease_out(minf(1.0, pq * 4.0))
		var x := -16.0
		var pts := PackedVector2Array([Vector2(x, 0), Vector2(x - 4, -h * 0.5), Vector2(x - 2, -h)])
		Fx.ribbon(ci, pts, PackedFloat32Array([2.0, 12.0 * pa, 3.0]), PackedColorArray([Color(TEAL, pa), Color(TEAL, pa), Color(TEAL, 0.0)]))
		Fx.ribbon(ci, pts, PackedFloat32Array([1.0, 5.0 * pa, 1.0]), PackedColorArray([Color(1, 1, 1, pa), Color(1, 1, 1, pa), Color(1, 1, 1, 0.0)]))
		Fx.glow(ci, Vector2(x - 3, -h * 0.55), 26.0, Color(TEAL, 0.5 * pa))
	# 바닥 초록 타원 고리들
	for rg: Array in _rings:
		var rq := (t - float(rg[2])) / 0.9
		if rq <= 0.0 or rq >= 1.0:
			continue
		var g := Fx.ease_out(minf(1.0, rq * 2.5))
		var ra := 1.0 - rq
		var gc: Vector2 = rg[0]
		Fx.ring(ci, gc, float(rg[1]) * g, 1.6, Color(GREEN, 0.85 * ra), 0.38)
		Fx.ring(ci, gc, float(rg[1]) * g * 0.7, 1.0, Color(TEAL_HI, 0.5 * ra), 0.38)
	# 거품 꽃 윤곽 + 훑는 빛 띠
	var bq := (t - T_BUBBLE) / 0.65
	if bq > 0.0 and bq < 1.0:
		var reveal := Fx.ease_out(minf(1.0, bq * 3.0))
		var ba := 1.0 - clampf((bq - 0.55) / 0.45, 0.0, 1.0)
		for b: Array in _bubbles:
			if float(b[0]) > reveal:
				continue
			var p := _bubble_arc(float(b[0])) + Vector2(0, float(b[1])) - Vector2(0, 8.0 * bq)
			var rr := float(b[2]) * (0.6 + 0.4 * reveal) * (1.0 - 0.4 * maxf(0.0, bq - 0.6))
			var hx := _hex(p, rr, float(b[3]) + bq)
			hx.append(hx[0])
			ci.draw_polyline(hx, Color(TEAL_HI, 0.95 * ba), 1.2)
			Fx.glow(ci, p, rr * 1.8, Color(TEAL, 0.25 * ba))
		var band := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 18:
			var f := float(i) / 17.0 * reveal
			band.append(_bubble_arc(f) + Vector2(0, -2))
			ws.append(5.0 * sin(float(i) / 17.0 * PI) * ba + 0.3)
			cs.append(Color(1, 1, 1, 0.55 * ba))
		Fx.ribbon(ci, band, ws, cs)
	# 빗줄기
	for d: Array in _rain:
		var dq := (t - float(d[2])) / 0.26
		if dq > 0.0 and dq < 1.0:
			var end := Vector2(float(d[0]), float(d[1]))
			var top := end + Vector2(-6.0, -140.0)
			var head := top.lerp(end, dq)
			Fx.streak(ci, head - Vector2(-0.6, float(d[3])), head, 1.2, Color(TEAL_HI, 0.75))
	# 맞은 적: 주황 베기 자국 + 불똥
	for h: Array in _hits:
		var hq := (t - float(h[1])) / 0.35
		if hq <= 0.0 or hq >= 1.0:
			continue
		var hp: Vector2 = h[0]
		var p := hp + Vector2(0, -10)
		var ha := 1.0 - hq
		var reach := Fx.ease_out(minf(1.0, hq * 4.0))
		for k in 3:
			var y := (k - 1) * 4.0
			Fx.streak(ci, p + Vector2(-22.0, y - 3.0), p + Vector2(-22.0 + 44.0 * reach, y + 3.0), 2.2 * ha, Color(1.0, 0.45, 0.15, ha))
			Fx.streak(ci, p + Vector2(-22.0, y - 3.0), p + Vector2(-22.0 + 44.0 * reach, y + 3.0), 0.8 * ha, Color(1, 0.9, 0.6, ha))
		for k in 5:
			var sp := p + Vector2.from_angle(k * 1.3 + float(h[1]) * 10.0) * 14.0 * hq
			ci.draw_rect(Rect2(sp, Vector2(1.5, 1.5)), Color(1.0, 0.6, 0.2, ha))
		Fx.glow(ci, p, 12.0, Color(1.0, 0.5, 0.15, 0.5 * ha))
	# 비 갠 뒤 햇빛: 렌즈 고리 + 금빛 빛망울
	var sq := _env(T_SUN, life - 0.4, 0.3, 0.4)
	if sq > 0.0:
		var sc := Vector2(radius * 0.35, -80.0)
		Fx.glow(ci, sc, 46.0, Color(SUN, 0.28 * sq))
		Fx.ring(ci, sc, 34.0, 1.2, Color(SUN, 0.45 * sq))
		Fx.ring(ci, sc + Vector2(14, 18), 20.0, 0.8, Color(SUN, 0.3 * sq))
		for bk: Array in _bokeh:
			var bp: Vector2 = bk[0]
			bp += Vector2(0, -6.0 * (t - T_SUN))
			var flick := 0.7 + 0.3 * sin(t * 4.0 + float(bk[2]))
			Fx.glow(ci, bp, float(bk[1]), Color(SUN, 0.55 * sq * flick))
	var wet := _env(0.9, 2.1, 0.3, 0.4)
	if wet > 0.0:
		Fx.glow(ci, Vector2(0, -2), radius * 0.7, Color(TEAL, 0.1 * wet))
		# 젖은 바닥의 반짝임 (짧은 가로 반사)
		for i in 10:
			var gx := sin(i * 7.3) * radius * 0.8
			var gy := cos(i * 3.1) * radius * 0.35
			var tw := 0.5 + 0.5 * sin(t * 5.0 + i * 1.7)
			Fx.streak(ci, Vector2(gx - 6.0, gy), Vector2(gx + 6.0, gy), 1.0, Color(TEAL_HI, 0.35 * wet * tw))
