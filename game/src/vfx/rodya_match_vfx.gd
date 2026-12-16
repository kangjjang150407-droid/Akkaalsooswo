class_name RodyaMatchVfx
extends FxNode
## 4번째 성냥불 (로쟈 E.G.O, 대상 1명) 연출. 사용자 제공 일러스트·스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  불붙은 도끼가 대상 뒤 위에서 앞으로 거대한 불꽃 초승달을 그리며 베어 내린다
##        (두꺼운 노랑→주황 띠 + 가장자리에서 찢겨 나가는 불꽃 조각)
##  0.20  대상을 가로지르는 가로 불길 띠가 한 번 더 휩쓴다
##  0.32  화면 전체가 주황으로 번쩍이고, 노란 빗금 빛줄기·금빛 파편이 비스듬히 지나간다
##  0.40  대상 위로 겹겹의 불꽃 아치(반원 고리)가 솟아 터지고, 불덩이 조각이 사방으로 튄다
##        → 조각은 노랑 → 주황 → 검붉은 숯으로 식어 간다. 발치엔 주황 불구름이 부풀어 오른다
##  0.80~ 그을음 연기가 옆으로 흘러가고, 바닥 균열이 용암처럼 빛나며, 불씨가 피어오르고
##        대상 발치에 불길이 남아 일렁이다 꺼진다

const ORANGE := Color(1.0, 0.45, 0.08)
const YELLOW := Color(1.0, 0.86, 0.3)
const WHITE_HOT := Color(1.0, 0.97, 0.75)
const EMBER := Color(0.55, 0.08, 0.03)
const T_BAND := 0.2
const T_FLASH := 0.32
const T_ARCH := 0.4
var facing := Vector2.RIGHT
var _chunks: Array = []   ## 아치 불덩이 [방향, 속도, 크기, 회전, 지연, 씨앗]
var _edge: Array = []     ## 초승달 가장자리 불꽃 [위치비, 바깥쪽 거리, 크기, 씨앗]
var _band: Array = []     ## 가로 불길 띠 조각 [x, y, 크기, 씨앗]
var _streaks: Array = []  ## 섬광 빗금 [x, y, 길이, 굵기]
var _shards: Array = []   ## 섬광 금빛 파편 [x, y, 크기, 각도]
var _smoke: Array = []    ## [x, y, 크기, 속도, 지연]
var _sparks: Array = []   ## 피어오르는 불씨 [x, 속도, 흔들림 위상, 지연, 수명]
var _cracks: Array = []   ## 바닥 균열 [점들]
var _flames: Array = []   ## 발치 불길 [x, 높이, 위상]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> RodyaMatchVfx:
	var v := RodyaMatchVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 60:
		var ang := -PI + randf() * PI * 1.15 - 0.08  # 주로 위쪽 반원
		_chunks.append([ang, randf_range(40.0, 120.0), randf_range(2.0, 4.5), randf_range(-6.0, 6.0), randf_range(0.0, 0.12), randf() * 100.0])
	for i in 22:
		_edge.append([randf(), randf_range(0.0, 10.0), randf_range(2.0, 5.0), randf() * 100.0])
	for i in 18:
		_band.append([randf_range(-70.0, 70.0), randf_range(-16.0, -4.0), randf_range(3.0, 7.0), randf() * 100.0])
	for i in 16:
		_streaks.append([randf_range(-330.0, 330.0), randf_range(-190.0, 190.0), randf_range(60.0, 170.0), randf_range(1.0, 3.5)])
	for i in 5:
		_shards.append([randf_range(-200.0, 200.0), randf_range(-120.0, 120.0), randf_range(10.0, 22.0), randf() * TAU])
	for i in 14:
		_smoke.append([randf_range(-30.0, 30.0), randf_range(-26.0, 0.0), randf_range(9.0, 18.0), randf_range(14.0, 34.0), randf_range(0.0, 0.25)])
	for i in 34:
		_sparks.append([randf_range(-45.0, 45.0), randf_range(25.0, 70.0), randf() * TAU, randf_range(0.0, 1.0), randf_range(0.5, 0.9)])
	for i in 7:
		var pts := PackedVector2Array()
		var ang := randf() * TAU
		var p := Vector2.ZERO
		pts.append(p)
		for k in 4:
			ang += randf_range(-0.6, 0.6)
			p += Vector2(cos(ang) * randf_range(7.0, 13.0), sin(ang) * randf_range(3.0, 6.0))
			pts.append(p)
		_cracks.append(pts)
	for i in 9:
		_flames.append([randf_range(-16.0, 16.0), randf_range(6.0, 13.0), randf() * TAU])


func _flip() -> float:
	return 1.0 if facing.x >= 0.0 else -1.0


## 불규칙한 불꽃 조각 다각형
static func _blob(c: Vector2, r: float, seed_v: float, rot: float, n: int = 7) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := rot + TAU * i / n
		var rr := r * (0.55 + 0.45 * absf(sin(seed_v * 1.7 + i * 2.3)))
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	return pts


## 날아가는 방향으로 꼬리가 늘어진 불꽃 조각
static func _shard(c: Vector2, vel: Vector2, r: float, seed_v: float) -> PackedVector2Array:
	var d := vel.normalized() if vel.length() > 0.001 else Vector2.UP
	var o := d.orthogonal()
	var k := 0.7 + 0.3 * absf(sin(seed_v))
	return PackedVector2Array([c + d * r * 1.0, c + d * r * 0.3 + o * r * 0.85 * k, c - d * r * 0.5 + o * r * 0.6, c - d * r * (0.9 + 0.5 * k), c - d * r * 0.4 - o * r * 0.7, c + d * r * 0.2 - o * r * 0.8])


## 식어 가는 불 색 (0 = 백열 → 1 = 숯)
static func _heat(f: float) -> Color:
	if f < 0.25:
		return WHITE_HOT.lerp(YELLOW, f / 0.25)
	if f < 0.55:
		return YELLOW.lerp(ORANGE, (f - 0.25) / 0.3)
	if f < 0.8:
		return ORANGE.lerp(EMBER, (f - 0.55) / 0.25)
	return EMBER.lerp(Color(0.1, 0.03, 0.02), (f - 0.8) / 0.2)


## 초승달 궤적: 대상 뒤 위에서 앞 아래로
func _arc_pts(p: float, r: float, n: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var a0 := -PI * 0.98
	var a1 := lerpf(a0, PI * 0.28, Fx.ease_out(minf(1.0, p * 4.0)))
	var tail := lerpf(a0, a1, clampf((p - 0.12) * 1.8, 0.0, 0.92))
	for i in n:
		var ang := lerpf(tail, a1, float(i) / (n - 1))
		pts.append(Vector2(cos(ang) * r * _flip(), sin(ang) * r * 0.8 - 12.0))
	return pts


func _draw_base() -> void:
	# 바닥 그을음 + 균열 (어두운 바탕)
	if t > T_ARCH:
		var gq := clampf((t - T_ARCH) / 0.25, 0.0, 1.0) * (1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0))
		Fx.ellipse(self, Vector2(0, 2), 40.0, Color(0.06, 0.02, 0.01, 0.4 * gq), 0.38)
		Fx.ellipse(self, Vector2(0, 2), 24.0, Color(0.04, 0.01, 0.0, 0.35 * gq), 0.38)
		for c: PackedVector2Array in _cracks:
			draw_polyline(c, Color(0.05, 0.01, 0.0, 0.8 * gq), 1.6)
	# 섬광: 화면 전체 주황
	var fq := (t - T_FLASH) / 0.12
	if fq > -0.4 and fq < 1.0:
		var fa := 1.0 - clampf(fq, 0.0, 1.0)
		fa *= clampf((fq + 0.4) / 0.4, 0.0, 1.0)
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.95, 0.4, 0.06, 0.82 * fa))
		# 짙은 주황 얼룩
		for s: Array in _shards:
			draw_colored_polygon(_blob(Vector2(float(s[0]) * 0.8, float(s[1]) * 0.6), float(s[2]) * 4.0, float(s[3]) * 10.0, float(s[3])), Color(0.75, 0.22, 0.03, 0.6 * fa))
	# 불구름 (발치에서 부풀어 오르는 주황 연기 → 그을음)
	if t > T_ARCH:
		for s: Array in _smoke:
			var sq := clampf((t - T_ARCH - float(s[4])) / (life - T_ARCH - 0.3), 0.0, 1.0)
			if sq <= 0.0 or sq >= 1.0:
				continue
			var pos := Vector2(float(s[0]) * (1.0 + sq) + float(s[3]) * sq * _flip() * 1.4, float(s[1]) - 14.0 * sq)
			var col := Color(0.85, 0.35, 0.08).lerp(Color(0.18, 0.08, 0.05), clampf(sq * 1.6, 0.0, 1.0))
			col.a = 0.55 * (1.0 - sq) * clampf(sq * 8.0, 0.0, 1.0)
			draw_circle(pos, float(s[2]) * (0.6 + 0.8 * sq), col)
	# 식은 불덩이 조각 (숯·검붉은 조각은 보통 혼합)
	if t > T_ARCH:
		for c: Array in _chunks:
			var cq := (t - T_ARCH - float(c[4])) / 0.9
			if cq <= 0.4 or cq >= 1.0:
				continue
			var pos := _chunk_pos(c, cq)
			var col := _heat(cq)
			col.a = 1.0 - clampf((cq - 0.8) / 0.2, 0.0, 1.0)
			draw_colored_polygon(_shard(pos, _chunk_pos(c, cq + 0.02) - pos, float(c[2]) * (1.0 - cq * 0.3), float(c[5])), col)
	# 발치 불길
	if t > 0.6:
		var lq := clampf((t - 0.6) / (life - 0.6), 0.0, 1.0)
		for f: Array in _flames:
			var h := float(f[1]) * (1.0 - lq) * (0.75 + 0.35 * sin(t * 17.0 + float(f[2])))
			var x := float(f[0])
			var sway := sin(t * 9.0 + float(f[2])) * 2.0
			draw_colored_polygon(PackedVector2Array([Vector2(x - 3.0, 3), Vector2(x + 3.0, 3), Vector2(x + sway, 3 - h)]), Color(0.95, 0.35, 0.06, 0.9 * (1.0 - lq)))
			draw_colored_polygon(PackedVector2Array([Vector2(x - 1.5, 3), Vector2(x + 1.5, 3), Vector2(x + sway * 0.7, 3 - h * 0.6)]), Color(1.0, 0.85, 0.35, 0.9 * (1.0 - lq)))


func _chunk_pos(c: Array, cq: float) -> Vector2:
	var dv := Vector2.from_angle(float(c[0]))
	var d := float(c[1]) * Fx.ease_out(cq, 2.5)
	return Vector2(dv.x * d * 1.15, dv.y * d * 0.75 - 16.0 + 30.0 * cq * cq)


func draw_glow(ci: CanvasItem) -> void:
	_glow_slash(ci)
	_glow_band(ci)
	_glow_flash(ci)
	_glow_arch(ci)
	_glow_after(ci)


## 불꽃 초승달 베기
func _glow_slash(ci: CanvasItem) -> void:
	var sa := 1.0 - clampf((t - 0.3) / 0.22, 0.0, 1.0)
	if sa <= 0.0:
		return
	var p := t / 0.55
	for layer in 4:
		var r := 46.0 - layer * 5.0
		var pts := _arc_pts(p, r, 26)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in pts.size():
			var f := float(i) / (pts.size() - 1)
			ws.append((24.0 - layer * 5.0) * sin(f * PI * 0.94 + 0.08) * sa + 0.5)
			var base := ORANGE.lerp(YELLOW, f * 0.7 + layer * 0.12)
			if layer == 3:
				base = WHITE_HOT
			cs.append(Color(base, sa * (0.45 + 0.55 * f)))
		Fx.ribbon(ci, pts, ws, cs)
	# 가장자리에서 찢겨 나가는 불꽃 조각
	var outer := _arc_pts(p, 54.0, 26)
	for e: Array in _edge:
		var idx := int(float(e[0]) * 25.0)
		var f := float(idx) / 25.0
		var drift := Vector2(outer[idx].x, outer[idx].y + 12.0).normalized() * (float(e[1]) + 18.0 * maxf(0.0, t - 0.15))
		var pos := outer[idx] + drift
		Fx.glow(ci, pos, float(e[2]) * 1.8, Color(ORANGE, 0.5 * sa * f))
		ci.draw_colored_polygon(_blob(pos, float(e[2]), float(e[3]), t * 4.0, 5), Color(YELLOW.lerp(ORANGE, f), sa * f))
	var tip := _arc_pts(p, 46.0, 26)
	Fx.glow(ci, tip[tip.size() - 1], 22.0, Color(YELLOW, 0.9 * sa))
	Fx.glow(ci, Vector2(0, -12), 34.0, Color(ORANGE, 0.35 * sa))


## 가로로 휩쓰는 불길 띠
func _glow_band(ci: CanvasItem) -> void:
	var bq := (t - T_BAND) / 0.22
	if bq <= 0.0 or bq >= 1.0:
		return
	var ba := sin(bq * PI)
	var reach := Fx.ease_out(minf(1.0, bq * 2.5))
	var a := Vector2(-80.0 * _flip(), -10)
	var b := Vector2(80.0 * _flip() * (2.0 * reach - 1.0), -10)
	Fx.streak(ci, a, b, 14.0 * ba, Color(ORANGE, 0.8 * ba))
	Fx.streak(ci, a, b, 5.0 * ba, Color(WHITE_HOT, ba))
	for bd: Array in _band:
		var x := float(bd[0]) * _flip()
		if (x - a.x) * _flip() > 160.0 * reach:
			continue
		ci.draw_colored_polygon(_blob(Vector2(x, float(bd[1])), float(bd[2]) * ba, float(bd[3]), bq * 3.0), Color(YELLOW.lerp(ORANGE, absf(float(bd[1]) + 10.0) / 8.0), ba))


## 화면 섬광 + 빗금 빛줄기 + 금빛 파편
func _glow_flash(ci: CanvasItem) -> void:
	var fq := (t - T_FLASH) / 0.16
	if fq <= -0.3 or fq >= 1.0:
		return
	var fa := 1.0 - clampf(fq, 0.0, 1.0)
	var slide := Vector2(-0.45, 1.0).normalized()
	for s: Array in _streaks:
		var a := Vector2(float(s[0]), float(s[1])) + slide * 120.0 * fq
		Fx.streak(ci, a - slide * float(s[2]) * 0.5, a + slide * float(s[2]) * 0.5, float(s[3]), Color(1.0, 0.92, 0.4, fa))
	for s: Array in _shards:
		var c := Vector2(float(s[0]), float(s[1])) + slide * 60.0 * fq
		var sz := float(s[2])
		var rot := float(s[3]) + fq
		Fx.tri(ci, c + Vector2(0, -sz).rotated(rot), c + Vector2(sz * 0.4, sz * 0.6).rotated(rot), c + Vector2(-sz * 0.35, sz * 0.4).rotated(rot), Color(1.0, 0.95, 0.55, fa), Color(1.0, 0.7, 0.2, fa), Color(0.9, 0.5, 0.1, fa))
	Fx.glow(ci, Vector2(0, -12), 90.0, Color(1.0, 0.6, 0.15, 0.7 * fa))


## 불꽃 아치 + 불덩이 조각
func _glow_arch(ci: CanvasItem) -> void:
	if t <= T_ARCH:
		return
	var aq := clampf((t - T_ARCH) / 0.75, 0.0, 1.0)
	var aa := 1.0 - aq
	var grow := Fx.ease_out(minf(1.0, aq * 3.0))
	# 겹겹의 불꽃 아치 (두꺼운 노랑 심 + 주황 테두리 + 바깥으로 넘실대는 불꽃 혀)
	for j in 3:
		var r := (26.0 + j * 13.0) * (0.45 + 0.55 * grow)
		var spin := (j % 2 * 2 - 1) * aq * 0.35
		var span := PI * (1.0 + 0.1 * j)
		var pts := PackedVector2Array()
		for i in 26:
			var f := float(i) / 25.0
			var ang := -PI * 0.5 - span * 0.5 + span * f + spin
			pts.append(Vector2(cos(ang) * r * 1.25, sin(ang) * r * 1.05 - 8.0))
		for pass_i in 3:
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			for i in pts.size():
				var f := float(i) / (pts.size() - 1)
				var wob := 0.7 + 0.3 * sin(f * 11.0 + j * 2.0 + t * 14.0)
				var wbase := (18.0 - j * 3.0) * sin(f * PI) * wob * (0.35 + 0.65 * aa)
				var col := ORANGE.lerp(Color(0.9, 0.2, 0.04), clampf(aq * 1.2, 0.0, 1.0))
				if pass_i == 1:
					col = YELLOW.lerp(ORANGE, clampf(aq * 1.3, 0.0, 1.0))
				elif pass_i == 2:
					col = WHITE_HOT.lerp(YELLOW, clampf(aq * 2.0, 0.0, 1.0))
				ws.append(wbase * (1.0 - pass_i * 0.32) + 0.3)
				cs.append(Color(col, aa * (0.75 + pass_i * 0.1)))
			Fx.ribbon(ci, pts, ws, cs)
		# 불꽃 혀
		for i in range(2, 24, 3):
			var f := float(i) / 25.0
			var outward := (pts[i] - Vector2(0, -8.0)).normalized()
			var h := (7.0 + 5.0 * sin(i * 3.1 + j + t * 18.0)) * sin(f * PI) * aa
			var base_p := pts[i] + outward * (8.0 - j * 1.5) * aa
			var side := outward.orthogonal() * 3.0
			ci.draw_colored_polygon(PackedVector2Array([base_p + side, base_p - side, base_p + outward * h + side * 0.6 * sin(t * 9.0 + i)]), Color(ORANGE.lerp(YELLOW, 0.4), 0.85 * aa))
	# 튀는 불덩이 (뜨거울 때만 발광)
	for c: Array in _chunks:
		var cq := (t - T_ARCH - float(c[4])) / 0.9
		if cq <= 0.0 or cq >= 0.6:
			continue
		var pos := _chunk_pos(c, cq)
		var col := _heat(cq * 0.8 + 0.15)
		col.a = 1.0 - clampf((cq - 0.4) / 0.2, 0.0, 1.0)
		ci.draw_colored_polygon(_shard(pos, _chunk_pos(c, cq + 0.02) - pos, float(c[2]) * (1.0 - cq * 0.3), float(c[5])), col)
		if cq < 0.25:
			Fx.glow(ci, pos, float(c[2]) * 2.5, Color(ORANGE, 0.5 * (1.0 - cq * 4.0)))
	# 중심 폭발 빛
	Fx.glow(ci, Vector2(0, -14), 60.0 * (0.6 + 0.4 * grow), Color(1.0, 0.55, 0.12, 0.75 * aa * aa))
	Fx.glow(ci, Vector2(0, -12), 22.0, Color(WHITE_HOT, 0.9 * maxf(0.0, 1.0 - aq * 4.0)))


## 잔불: 빛나는 균열, 불씨, 발치 불빛
func _glow_after(ci: CanvasItem) -> void:
	if t <= T_ARCH + 0.1:
		return
	var q := clampf((t - T_ARCH - 0.1) / (life - T_ARCH - 0.1), 0.0, 1.0)
	var ca := clampf(q * 5.0, 0.0, 1.0) * (1.0 - q)
	for c: PackedVector2Array in _cracks:
		var cs := PackedColorArray()
		var ws := PackedFloat32Array()
		for i in c.size():
			var f := float(i) / (c.size() - 1)
			ws.append(1.8 * (1.0 - f * 0.6))
			cs.append(Color(ORANGE.lerp(Color(1.0, 0.2, 0.05), f), ca * (1.0 - f * 0.5) * (0.8 + 0.2 * sin(t * 13.0 + i))))
		Fx.ribbon(ci, c, ws, cs)
	Fx.glow(ci, Vector2(0, 0), 30.0, Color(1.0, 0.4, 0.08, 0.45 * ca))
	for s: Array in _sparks:
		var sq := (t - T_ARCH - float(s[3])) / float(s[4])
		if sq <= 0.0 or sq >= 1.0:
			continue
		var pos := Vector2(float(s[0]) + sin(t * 6.0 + float(s[2])) * 3.0, -float(s[1]) * sq - 4.0)
		var sa := sin(sq * PI) * (0.6 + 0.4 * sin(t * 30.0 + float(s[2])))
		ci.draw_rect(Rect2(pos - Vector2(0.75, 0.75), Vector2(1.5, 1.5)), Color(1.0, 0.75, 0.3, sa))
		Fx.glow(ci, pos, 3.5, Color(1.0, 0.45, 0.1, 0.5 * sa))
