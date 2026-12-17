class_name DqRipSpaceVfx
extends FxNode
## Rip Space (W사 3등급 정리요원 돈키호테) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  파란 실루엣 잔상을 줄줄이 남기며 대상에게 돌진
##  0.22~0.62  주황·붉은 굵은 가로 베기 3연타 (돌조각·불티가 앞으로 튐), 바닥에 붉은 자국이 길게
##  0.80  화면이 검붉게 물들며 뒤에서 앞으로 퍼지는 붉은 부채꼴 폭발 + 노란 심 + 분홍 가시 폭발 + 굵은 파란 번개
##  1.00  대상 둘레에 파란 조준 고리 + 작은 파란·붉은 번개
##  1.15  화면이 보랏빛으로 가라앉고, 붓질 결의 보라·분홍·하늘색 공간 균열 고리가 휘돌며 처음 자리로 되감기듯 줄어든다

const BLUE := Color(0.25, 0.6, 1.0)
const CYAN := Color(0.6, 0.92, 1.0)
const ORANGE := Color(1.0, 0.55, 0.15)
const YELLOW := Color(1.0, 0.85, 0.35)
const RED := Color(1.0, 0.16, 0.2)
const PINK := Color(1.0, 0.45, 0.75)
const MAGENTA := Color(0.95, 0.25, 0.9)
const PURPLE := Color(0.6, 0.25, 1.0)
const BLOOD := Color(0.55, 0.06, 0.08)
const T_SLASH := [0.22, 0.42, 0.62]
const T_BIG := 0.8
const T_RING := 1.0
const T_RIP := 1.15
var facing := Vector2.RIGHT
var dash := 64.0
var _rocks: Array = []   ## [방향, 속도, 지연, 크기]
var _embers: Array = []  ## [지연, 속도, 세로, 길이]
var _bolts: Array = []   ## [시각, 점들, 색]
var _spikes: Array = []  ## [각도, 길이]
var _brush: Array = []   ## [반지름 비율, 폭, 색, 위상]


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> DqRipSpaceVfx:
	var v := DqRipSpaceVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_dq_w", "strike"), at + v.facing * dash_v, v.facing, Color(0.3, 0.6, 1.0, 0.7), 5, 12.0)
	return v


func _build() -> void:
	for i in 22:
		_rocks.append([Vector2.from_angle(randf_range(-PI * 0.95, 0.1)), randf_range(40.0, 110.0), float(T_SLASH[i % 3]) + randf() * 0.06, randf_range(1.5, 3.0)])
	for i in 26:
		_embers.append([float(T_SLASH[i % 3]) + randf() * 0.1, randf_range(80.0, 170.0), randf_range(-22.0, 8.0), randf_range(4.0, 10.0)])
	for i in 7:
		var tb := (T_BIG + randf() * 0.08) if i < 4 else (T_RING + randf() * 0.15)
		var p := Vector2(randf_range(-26.0, 26.0), randf_range(-40.0, -14.0))
		var pts := PackedVector2Array([p])
		for k in 5:
			p += Vector2(randf_range(-7.0, 7.0), randf_range(5.0, 9.0))
			pts.append(p)
		_bolts.append([tb, pts, BLUE if i % 3 != 2 else RED])
	for i in 18:
		var side := 0.0 if i % 2 == 0 else PI
		_spikes.append([side + randf_range(-0.55, 0.55), randf_range(26.0, 70.0)])
	var cols := [PURPLE, MAGENTA, PINK, MAGENTA, PURPLE, CYAN]
	for i in 16:
		_brush.append([randf_range(0.72, 1.28), randf_range(1.2, 3.2), cols[i % cols.size()], randf_range(-0.35, 0.35)])


## 대상 위치 (돌진 끝 근처)
func _target() -> Vector2:
	return facing * dash * 0.75 + Vector2(0, -10)


func _draw_base() -> void:
	# 화면 물들이기: 큰 베기 때 검붉게, 공간 균열 때 보랏빛
	var bq := (t - T_BIG) / 0.4
	if bq > 0.0 and bq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.35, 0.02, 0.05, 0.5 * (1.0 - bq)))
	var pq := (t - T_RIP) / 0.7
	if pq > 0.0 and pq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.12, 0.03, 0.2, 0.45 * sin(PI * pq)))
	# 바닥 붉은 자국 (돌진한 길, 굵게)
	if t > T_SLASH[0]:
		var q := clampf((t - float(T_SLASH[0])) / 0.3, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		var a := -facing * 10.0 + Vector2(0, 6)
		var b := facing * (dash + 50.0) * q + Vector2(0, 6)
		draw_line(a, b, Color(BLOOD, 0.9 * fade), 3.0)
		draw_line(a + Vector2(0, 3), a.lerp(b, 0.7) + Vector2(0, 3), Color(BLOOD, 0.55 * fade), 1.5)
		draw_line(a.lerp(b, 0.3) + Vector2(0, -2), b + Vector2(0, -2), Color(BLOOD, 0.4 * fade), 1.0)
	# 날아가는 돌조각
	for r: Array in _rocks:
		var rq := (t - float(r[2])) / 0.8
		if rq <= 0.0 or rq >= 1.0:
			continue
		var p := _target() + (r[0] as Vector2) * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 50.0 * rq * rq)
		draw_rect(Rect2(p, Vector2.ONE * float(r[3])), Color(0.4, 0.34, 0.3, 1.0 - rq))


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var side := Vector2(-facing.y, facing.x)
	# 파란 돌진 자국
	var dq := t / 0.28
	if dq < 1.0:
		var a := 1.0 - dq
		for k in 3:
			var o := side * (k - 1) * 5.0
			Fx.streak(ci, o - facing * 10.0, facing * dash * Fx.ease_out(dq) + o, (3.0 - k * 0.6) * a, Color(BLUE, 0.85 * a))
	# 주황·붉은 굵은 가로 베기 3연타
	for i in T_SLASH.size():
		var sq := (t - float(T_SLASH[i])) / 0.24
		if sq <= 0.0 or sq >= 1.0:
			continue
		var a := 1.0 - sq
		var off := side * float(i - 1) * 4.0
		var half := 62.0 * Fx.ease_out(minf(1.0, sq * 3.5))
		var col := ORANGE if i != 1 else RED
		Fx.glow(ci, tg, 30.0, Color(col, 0.6 * a))
		Fx.streak(ci, tg - facing * half + off, tg + facing * half * 1.3 + off, 10.0 * a, Color(col, a))
		Fx.streak(ci, tg - facing * half * 0.8 + off, tg + facing * half * 1.1 + off, 3.0 * a, Color(YELLOW, a))
		Fx.streak(ci, tg - facing * half * 0.6 + off + side * 3.0, tg + facing * half * 0.9 + off + side * 3.0, 1.2 * a, Color(BLUE, a))
	# 앞으로 튀는 불티
	for e: Array in _embers:
		var eq := (t - float(e[0])) / 0.55
		if eq <= 0.0 or eq >= 1.0:
			continue
		var p := tg + facing * float(e[1]) * Fx.ease_out(eq) + Vector2(0, float(e[2]) + 10.0 * eq)
		Fx.streak(ci, p, p - facing * float(e[3]), 1.8, Color(ORANGE, 1.0 - eq))
	# 큰 베기: 뒤에서 앞으로 퍼지는 붉은 부채꼴 + 노란 심 + 분홍 가시 폭발
	var bq := (t - T_BIG) / 0.34
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		var grow := Fx.ease_out(minf(1.0, bq * 4.0))
		var back := tg - facing * 70.0 * grow
		var front := tg + facing * 130.0 * grow
		Fx.glow(ci, tg, 80.0 * (1.0 - bq * 0.3), Color(RED, 0.7 * a))
		Fx.tri(ci, back, tg + side * 46.0 * grow, front, Color(RED, 0.0), Color(RED, 0.45 * a), Color(RED, 0.0))
		Fx.tri(ci, back, tg - side * 46.0 * grow, front, Color(RED, 0.0), Color(RED, 0.45 * a), Color(RED, 0.0))
		for s: Array in _spikes:
			var dirk := Vector2.from_angle(facing.angle() + float(s[0]))
			var len := float(s[1]) * grow
			var w := side * 3.0 if absf(dirk.x) > 0.5 else Vector2(3.0, 0)
			Fx.tri(ci, tg + w, tg - w, tg + dirk * len, Color(PINK, 0.9 * a), Color(PINK, 0.9 * a), Color(PINK, 0.0))
		Fx.streak(ci, back, front, 16.0 * a, Color(PINK, a))
		Fx.streak(ci, back, front, 6.0 * a, Color(YELLOW, a))
		Fx.streak(ci, tg - facing * 40.0, tg + facing * 90.0, 2.0 * a, Color(1, 1, 1, a))
		for k in 10:
			var dirk := Vector2.from_angle(TAU * k / 10.0 + 0.2)
			Fx.streak(ci, tg + dirk * 30.0 * grow, tg + dirk * (60.0 + 50.0 * bq), 1.0 * a, Color(CYAN, 0.8 * a))
	# 번개 (파랑, 가끔 붉게)
	for b: Array in _bolts:
		var lq := (t - float(b[0])) / 0.2
		if lq <= 0.0 or lq >= 1.0:
			continue
		var pts: PackedVector2Array = b[1]
		var la := 1.0 - lq
		for k in pts.size() - 1:
			Fx.streak(ci, tg + pts[k], tg + pts[k + 1], 3.2 * la, Color(b[2] as Color, la))
			Fx.streak(ci, tg + pts[k], tg + pts[k + 1], 1.0 * la, Color(1, 1, 1, la))
	# 파란 조준 고리
	var rq := (t - T_RING) / 0.3
	if rq > 0.0 and rq < 1.0:
		var a := sin(PI * rq)
		Fx.ring(ci, tg, 26.0 - 4.0 * rq, 1.6, Color(BLUE, 0.9 * a))
		Fx.ring(ci, tg, 30.0 - 4.0 * rq, 0.8, Color(CYAN, 0.5 * a))
		Fx.streak(ci, tg - facing * 60.0, tg + facing * 60.0, 1.2 * a, Color(BLUE, 0.7 * a))
	# 공간 균열: 붓질 결의 굵은 고리가 휘돌며 처음 자리로 되감기듯 줄어든다
	var cq := (t - T_RIP) / 0.8
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq * cq
		var rr := 52.0 * (1.0 - 0.6 * Fx.ease_out(cq, 2.0))
		var spin := -3.2 * Fx.ease_out(cq, 2.0) * (1.0 if facing.x >= 0.0 else -1.0)
		var c := tg.lerp(Vector2(0, -10), Fx.ease_out(cq, 2.0) * 0.85)
		var base := facing.angle() - PI * 0.2 + spin
		var span := PI * (1.6 - 0.6 * cq)
		Fx.glow(ci, c, rr * 1.4, Color(PURPLE, 0.45 * a))
		for B: Array in _brush:
			var r2 := rr * float(B[0])
			var b0 := base + float(B[3])
			var pts := Fx.arc_points(c, r2, b0, b0 + span, 26)
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			for k in pts.size():
				var u := k / (pts.size() - 1.0)
				ws.append(float(B[1]) * sin(PI * u) * a * (1.4 - 0.6 * cq) + 0.2)
				cs.append(Color(B[2] as Color, a * (0.3 + 0.7 * u)))
			Fx.ribbon(ci, pts, ws, cs)
		# 끝자락 흰 하늘빛
		var tip := Fx.arc_points(c, rr, base + span * 0.75, base + span, 10)
		var tw := PackedFloat32Array()
		var tc := PackedColorArray()
		for k in tip.size():
			tw.append(7.0 * a * (k / (tip.size() - 1.0)))
			tc.append(Color(0.85, 0.95, 1.0, a))
		Fx.ribbon(ci, tip, tw, tc)
		# 튀는 균열 조각
		for k in 14:
			var ang := base + span * (k / 13.0)
			var p := c + Vector2.from_angle(ang) * (rr + 8.0 + 22.0 * cq)
			Fx.streak(ci, p, p + Vector2.from_angle(ang + PI * 0.5) * 5.0, 1.4, Color(PINK if k % 2 == 0 else CYAN, a))
		if cq < 0.3:  # 가운데를 꿰뚫는 주황 선
			var oa := 1.0 - cq / 0.3
			Fx.streak(ci, c - facing * 90.0, c + facing * 110.0, 3.0 * oa, Color(ORANGE, oa))
			Fx.streak(ci, c - facing * 70.0, c + facing * 90.0, 1.0 * oa, Color(YELLOW, oa))
