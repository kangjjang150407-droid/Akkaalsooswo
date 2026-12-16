class_name OutisSunshowerVfx
extends FxNode
## 여우비 (오티스 E.G.O, 대상 1명) 연출. 사용자 제공 일러스트·스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  대상을 향해 비스듬한 청록·흰 찌르기 빛줄기 여러 가닥이 꿰뚫고, 엷은 청록 원판이 번진다
##  0.16  흰 겨냥 고리가 대상에 좁혀 들고 주황 불똥이 튄다. 짙은 청록 먹 초승달이 크게 휘감는다
##  0.36  하늘에서 우산 창이 내리꽂힌다: 흰 세로 빛줄기 다발 + 청록 물보라, 회청색 물 소용돌이 띠
##  0.46  뒤집힌 우산 살이 은빛 칼날 왕관처럼 위로 터지고, 바닥에 청록 마법진(겹 고리 + 물방울 무늬)
##  0.52  흰 섬광 기둥 (아랫단이 물방울처럼 흘러내림) + 바닥을 긋는 주황 불티
##  0.75~ 청록 물방울 덩어리가 흩날리고, 꽂힌 창과 빛나는 마법진이 남았다가 스러진다

const TEAL := Color(0.3, 0.95, 0.75)
const TEAL_HI := Color(0.82, 1.0, 0.94)
const INK := Color(0.07, 0.3, 0.24)
const SILVER := Color(0.85, 0.88, 0.86)
const T_RING := 0.16
const T_DROP := 0.36
const T_HIT := 0.46
const T_PILLAR := 0.52
var facing := Vector2.RIGHT
var _thrusts: Array = []  ## [수직 오프셋, 길이, 굵기, 지연]
var _blades: Array = []   ## 우산 살 칼날 [각도, 길이, 휨]
var _blobs: Array = []    ## [방향, 속도, 크기, 씨앗]
var _drips: Array = []    ## 섬광 기둥 아랫단 [x, 길이]
var _specks: Array = []   ## 마법진 물방울 무늬 [각도, 거리비, 크기]
var _lines: Array = []    ## 흰 세로 빛줄기 [x, 길이, 지연]
var _embers: Array = []   ## [방향, 속도]


static func spawn(parent: Node, at: Vector2, dir: Vector2 = Vector2.RIGHT) -> OutisSunshowerVfx:
	var v := OutisSunshowerVfx.new()
	v.life = 1.75
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 6:
		_thrusts.append([randf_range(-12.0, 12.0), randf_range(90.0, 160.0), randf_range(1.0, 3.0), randf() * 0.08])
	for i in 11:
		var f := float(i) / 10.0
		_blades.append([-PI * 0.5 + (f - 0.5) * 2.3 + randf_range(-0.05, 0.05), randf_range(18.0, 30.0) * (1.0 - absf(f - 0.5) * 0.6), randf_range(0.15, 0.35) * signf(f - 0.5 + 0.001)])
	for i in 9:
		_blobs.append([-PI * 0.5 + randf_range(-1.3, 1.3), randf_range(30.0, 62.0), randf_range(3.0, 6.0), randf() * 100.0])
	for i in 9:
		_drips.append([(i - 4) * 4.2 + randf_range(-1.0, 1.0), randf_range(6.0, 18.0)])
	for i in 40:
		_specks.append([randf() * TAU, sqrt(randf()), randf_range(0.6, 1.8)])
	for i in 9:
		_lines.append([randf_range(-14.0, 14.0), randf_range(60.0, 130.0), randf() * 0.06])
	for i in 8:
		_embers.append([randf_range(-0.4, 0.4) + (PI if i % 2 == 0 else 0.0), randf_range(30.0, 70.0)])


func _flip() -> float:
	return 1.0 if facing.x >= 0.0 else -1.0


static func _blob(c: Vector2, r: float, seed_v: float, rot: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 8:
		var a := rot + TAU * i / 8.0
		pts.append(c + Vector2(cos(a), sin(a)) * r * (0.6 + 0.4 * absf(sin(seed_v + i * 1.9))))
	return pts


func _draw_base() -> void:
	# 짙은 청록 먹 초승달 (보통 혼합 — 어두운 붓질)
	var iq := (t - T_RING) / 0.3
	if iq > 0.0 and iq < 1.0:
		var ia := 1.0 - clampf((iq - 0.5) / 0.5, 0.0, 1.0)
		var sweep := Fx.ease_out(minf(1.0, iq * 2.2))
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 28:
			var f := float(i) / 27.0
			var ang := -PI * 0.6 + f * PI * 1.75 * sweep
			pts.append(Vector2(cos(ang) * 34.0 * _flip(), sin(ang) * 30.0 - 12.0))
			ws.append(13.0 * sin(f * PI * 0.95 + 0.05) * (0.8 + 0.2 * sin(f * 17.0)) + 0.5)
			cs.append(Color(INK, 0.9 * ia * (0.4 + 0.6 * f)))
		Fx.ribbon(self, pts, ws, cs)
	# 꽂힌 우산 창 (내려오는 중 + 꽂힌 뒤 남음)
	if t >= T_DROP - 0.1:
		var dq := clampf((t - (T_DROP - 0.1)) / 0.1, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 1.4) / 0.3, 0.0, 1.0)
		var tip := Vector2(0, lerpf(-150.0, 4.0, dq * dq))
		draw_line(tip + Vector2(0, -60), tip, Color(0.05, 0.05, 0.06, 0.95 * fade), 2.0)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 2), tip + Vector2(-2.2, -8), tip + Vector2(2.2, -8)]), Color(SILVER, fade))
		draw_line(tip + Vector2(0, -60), tip + Vector2(0, -52), Color(0.75, 0.7, 0.55, fade), 2.2)
	if t < T_HIT:
		return
	var h := t - T_HIT
	var ha := 1.0 - clampf(h / (life - T_HIT), 0.0, 1.0)
	# 바닥 젖은 웅덩이
	Fx.ellipse(self, Vector2(0, 3), 34.0 * Fx.ease_out(minf(1.0, h / 0.15)), Color(0.05, 0.2, 0.18, 0.5 * ha), 0.38)
	# 뒤집힌 우산 살: 은빛 칼날 왕관
	var sg := Fx.ease_out(minf(1.0, h / 0.09))
	var sa := 1.0 - clampf((h - 0.55) / 0.5, 0.0, 1.0)
	if sa > 0.0:
		for b: Array in _blades:
			var ang := float(b[0])
			var ln := float(b[1]) * sg * (0.55 + 0.45 * sa)
			var bend := float(b[2])
			var base_p := Vector2(0, 3)
			var mid := base_p + Vector2.from_angle(ang) * ln * 0.55 + Vector2.from_angle(ang).orthogonal() * bend * ln * 0.3
			var tipp := base_p + Vector2.from_angle(ang + bend) * ln
			var side := Vector2.from_angle(ang).orthogonal() * 2.6
			var poly := PackedVector2Array([base_p + side, mid + side * 0.8, tipp, mid - side * 0.6, base_p - side])
			draw_colored_polygon(poly, Color(SILVER, 0.95 * sa))
			draw_polyline(PackedVector2Array([base_p - side, mid - side * 0.6, tipp]), Color(0.12, 0.16, 0.16, 0.9 * sa), 1.0)
		# 우산 손잡이 둘레 검은 천
		draw_colored_polygon(PackedVector2Array([Vector2(-12, 4), Vector2(-4, -3), Vector2(0, 2), Vector2(4, -3), Vector2(12, 4), Vector2(0, 6)]), Color(0.04, 0.06, 0.07, 0.9 * sa))
	# 청록 물방울 덩어리 (채움)
	for b: Array in _blobs:
		var bq := clampf((h - 0.22) / 0.75, 0.0, 1.0)
		if bq <= 0.0 or bq >= 1.0:
			continue
		var p := Vector2(0, -10) + Vector2.from_angle(float(b[0])) * float(b[1]) * Fx.ease_out(bq) + Vector2(0, 10.0 * bq * bq)
		draw_colored_polygon(_blob(p, float(b[2]) * (1.0 - bq * 0.5), float(b[3]), bq * 2.0), Color(0.35, 0.85, 0.7, 0.8 * (1.0 - bq)))


func draw_glow(ci: CanvasItem) -> void:
	# 비스듬한 찌르기 빛줄기
	var tq := t / 0.32
	if tq < 1.0:
		var dirv := Vector2(_flip(), -0.42).normalized()
		for th: Array in _thrusts:
			var q := clampf((t - float(th[3])) / 0.12, 0.0, 1.0)
			if q <= 0.0:
				continue
			var a := 1.0 - clampf((tq - 0.5) / 0.5, 0.0, 1.0)
			var off := dirv.orthogonal() * float(th[0])
			var start := Vector2(0, -12) - dirv * float(th[1]) * 0.7 + off
			var end := start + dirv * float(th[1]) * Fx.ease_out(q)
			Fx.streak(ci, start, end, float(th[2]) * 2.2, Color(TEAL, 0.8 * a))
			Fx.streak(ci, start, end, float(th[2]), Color(1, 1, 1, a))
		Fx.ellipse(ci, Vector2(-8.0 * _flip(), -16), 18.0 * Fx.ease_out(minf(1.0, tq * 2.0)), Color(TEAL, 0.25 * (1.0 - tq)), 1.3)
	# 먹 초승달 바깥 테두리 청록 빛
	var iq := (t - T_RING) / 0.3
	if iq > 0.0 and iq < 1.0:
		var ia := 1.0 - clampf((iq - 0.5) / 0.5, 0.0, 1.0)
		var sweep := Fx.ease_out(minf(1.0, iq * 2.2))
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 28:
			var f := float(i) / 27.0
			var ang := -PI * 0.6 + f * PI * 1.75 * sweep
			pts.append(Vector2(cos(ang) * 41.0 * _flip(), sin(ang) * 37.0 - 12.0))
			ws.append(2.0 * sin(f * PI) + 0.3)
			cs.append(Color(TEAL, 0.8 * ia * f))
		Fx.ribbon(ci, pts, ws, cs)
	# 겨냥 고리 + 주황 불똥
	var rq := (t - T_RING) / 0.22
	if rq > 0.0 and rq < 1.0:
		var r := lerpf(26.0, 10.0, Fx.ease_out(rq))
		Fx.ring(ci, Vector2(0, -12), r, 1.6, Color(1, 1, 1, 0.95 * (1.0 - rq * 0.4)))
		Fx.glow(ci, Vector2(0, -12), r * 1.3, Color(TEAL, 0.3 * (1.0 - rq)))
		for k in 4:
			var ep := Vector2(0, -12) + Vector2.from_angle(k * 1.7 + 0.4) * r * (1.0 + rq)
			Fx.streak(ci, ep, ep + Vector2(5.0, 1.0), 1.4, Color(1.0, 0.55, 0.15, 1.0 - rq))
	# 내리꽂힘: 흰 세로 빛줄기 다발 + 물보라 + 소용돌이 띠
	var dq := (t - T_DROP) / 0.4
	if dq > -0.1 and dq < 1.0:
		var da := 1.0 - clampf(dq, 0.0, 1.0)
		for ln: Array in _lines:
			var q := clampf((t - T_DROP + 0.08 - float(ln[2])) / 0.1, 0.0, 1.0)
			if q <= 0.0:
				continue
			var x := float(ln[0])
			Fx.streak(ci, Vector2(x, 2), Vector2(x, 2 - float(ln[1]) * Fx.ease_out(q)), 1.6, Color(1, 1, 1, 0.9 * da))
		if dq > 0.0:
			for j in 2:
				var pts := PackedVector2Array()
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				var rr := 22.0 + 16.0 * Fx.ease_out(dq) + j * 8.0
				for i in 26:
					var f := float(i) / 25.0
					var ang := f * PI * 1.6 + dq * 5.0 + j * PI
					pts.append(Vector2(cos(ang) * rr, sin(ang) * rr * 0.28 - 6.0 - j * 8.0))
					ws.append(4.0 * sin(f * PI) * da + 0.3)
					cs.append(Color(0.65, 0.85, 0.82, 0.6 * da * f))
				Fx.ribbon(ci, pts, ws, cs)
	if t < T_HIT:
		return
	var h := t - T_HIT
	var ha := 1.0 - clampf(h / (life - T_HIT), 0.0, 1.0)
	var g := Fx.ease_out(minf(1.0, h / 0.15))
	# 바닥 마법진: 겹 고리 + 물방울 무늬
	Fx.ring(ci, Vector2(0, 3), 38.0 * g, 1.4, Color(TEAL, 0.8 * ha), 0.36)
	Fx.ring(ci, Vector2(0, 3), 28.0 * g, 1.8, Color(TEAL, ha), 0.36)
	Fx.ring(ci, Vector2(0, 3), 16.0 * g, 1.0, Color(TEAL_HI, ha), 0.36)
	for s: Array in _specks:
		var d := float(s[1]) * 36.0 * g
		var p := Vector2(cos(float(s[0])) * d, sin(float(s[0])) * d * 0.36 + 3.0)
		var tw := 0.6 + 0.4 * sin(t * 9.0 + float(s[0]) * 5.0)
		ci.draw_rect(Rect2(p, Vector2(float(s[2]), float(s[2]) * 0.6)), Color(TEAL_HI, 0.9 * ha * tw))
	for i in 10:
		var ang := TAU * i / 10.0 + h * 0.6
		Fx.streak(ci, Vector2(cos(ang) * 5.0, sin(ang) * 1.8 + 3.0) * g, Vector2(cos(ang) * 30.0, sin(ang) * 10.8 + 3.0) * g, 1.2, Color(TEAL, 0.6 * ha))
	Fx.glow(ci, Vector2(0, 2), 26.0, Color(TEAL, 0.6 * ha))
	# 흰 섬광 기둥 (아랫단이 흘러내림)
	var pq := (t - T_PILLAR) / 0.28
	if pq > 0.0 and pq < 1.0:
		var pa := 1.0 - pq
		var w := 22.0 * (0.6 + 0.4 * Fx.ease_out(minf(1.0, pq * 4.0)))
		var top := -120.0
		var bot := -2.0
		ci.draw_rect(Rect2(-w, top, w * 2.0, bot - top), Color(1, 1, 1, 0.85 * pa))
		for dr: Array in _drips:
			var x := float(dr[0]) * w / 18.0
			var ln := float(dr[1]) * (0.5 + pq)
			ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 2.2, bot), Vector2(x + 2.2, bot), Vector2(x, bot + ln)]), Color(1, 1, 1, 0.85 * pa))
		Fx.ellipse(ci, Vector2(-w - 2, -40), 6.0, Color(TEAL, 0.6 * pa), 3.0)
		Fx.ellipse(ci, Vector2(w + 2, -50), 6.0, Color(TEAL, 0.6 * pa), 3.0)
		Fx.glow(ci, Vector2(0, -50), 70.0, Color(TEAL, 0.5 * pa))
		# 바닥 주황 불티
		var reach := Fx.ease_out(minf(1.0, pq * 3.0))
		Fx.streak(ci, Vector2(-40, 0), Vector2(-40 + 80 * reach, -2), 1.6 * pa + 0.3, Color(1.0, 0.5, 0.12, pa))
		Fx.streak(ci, Vector2(-30, -6), Vector2(-30 + 55 * reach, -5), 1.0 * pa + 0.2, Color(1.0, 0.7, 0.3, pa))
	# 튀는 주황 불똥
	var eq := (t - T_HIT) / 0.45
	if eq > 0.0 and eq < 1.0:
		for e: Array in _embers:
			var dv := Vector2.from_angle(float(e[0]))
			var p := Vector2(0, -4) + dv * float(e[1]) * Fx.ease_out(eq)
			Fx.streak(ci, p - dv * 4.0, p, 1.2, Color(1.0, 0.55, 0.15, 1.0 - eq))
	if h < 0.1:
		Fx.glow(ci, Vector2(0, -6), 34.0, Color(1, 1, 1, 1.0 - h / 0.1))
