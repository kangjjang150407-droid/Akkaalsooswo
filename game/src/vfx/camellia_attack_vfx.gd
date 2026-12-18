class_name CamelliaAttackVfx
extends FxNode
## 동백 공격 연출 (사용자 제공 영상의 흐름을 참고해 새로 그림, 영상·이미지는 넣지 않음).
##  여우비 (1페이즈, bloom = false):
##   ① 접은 우산을 머리 위에서 내리그어 세로로 큰 청록 붓 초승달 (바깥은 짙은 갈색 붓 자국, 안은 흰 심)
##   ② 하늘에서 청록 빛기둥이 꽂히고, 청록 연기 뭉게구름·갈색 흙먼지가 양옆으로 퍼지며 가로 붓질과 물보라가 튐
##   ③ 바닥에 초록 마법진 (겹 고리·바큇살 눈금·돌아가는 무늬) 이 남았다가 흐려짐
##  동백 (2페이즈, bloom = true):
##   ① 머리 위에서 비스듬히 짙은 금빛 붓 초승달
##   ② 몸을 감싸는 기울어진 금빛 붓 고리 여러 겹 + 앞으로 길게 뻗는 노란 빛줄기 찌르기 + 청백 반짝임·노란 꽃잎
##   ③ 대각선으로 한 번 더 베는 노란 빛줄기와 금빛 초승달
##   ④ 바닥 붉은 핏줄 위로 노란 동백 꽃 무더기가 피어남

const TEAL := Color(0.45, 0.95, 0.82)
const TEAL_DK := Color(0.1, 0.32, 0.3)
const MUD := Color(0.36, 0.26, 0.16)
const RUNE := Color(0.25, 1.0, 0.5)
const GOLD := Color(1.0, 0.8, 0.12)
const GOLD_DK := Color(0.42, 0.28, 0.04)
const STAMEN := Color(0.08, 0.06, 0.05)

var bloom := false
var dir := Vector2.RIGHT
var reach := 32.0
var _s := 1.0  ## 바라보는 쪽 (1 오른쪽, -1 왼쪽)
var _puffs: Array = []   ## [x 비율, 크기, 지연]
var _splash: Array = []  ## [각도, 길이, 지연]
var _petals: Array = []  ## [각도, 속도, 크기, 회전]
var _sparkles: Array = []  ## [위치, 지연]
var _shook := [false, false, false]


static func spawn(parent: Node, at: Vector2, d: Vector2, reach_v: float, is_bloom: bool) -> CamelliaAttackVfx:
	var v := CamelliaAttackVfx.new()
	v.bloom = is_bloom
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v._s = 1.0 if v.dir.x >= 0.0 else -1.0
	v.reach = reach_v
	v.life = 1.15 if is_bloom else 1.5
	v.global_position = at
	v.z_index = 20
	for i in 12:
		v._puffs.append([randf_range(-1.0, 1.0), randf_range(6.0, 12.0), randf_range(0.0, 0.08)])
	for i in 22:
		v._splash.append([randf() * TAU, randf_range(18.0, 46.0), randf_range(0.0, 0.06)])
	for i in 26:
		v._petals.append([randf() * TAU, randf_range(30.0, 80.0), randf_range(1.4, 2.6), randf_range(-8.0, 8.0)])
	for i in 14:
		v._sparkles.append([Vector2(randf_range(-30.0, 40.0), randf_range(-36.0, 8.0)), randf_range(0.1, 0.5)])
	parent.add_child(v)
	var tip := at + v.dir * reach_v * 0.9 + Vector2(0, -12)
	if is_bloom:
		Gfx.flash(parent, tip, GOLD, 1.1, 1.6, 0.25)
		Sparks.burst(parent, tip, GOLD, 18, 70.0, 190.0, 0.45, v.dir, 0.9, 1.6, Vector2(0, 160))
		Sparks.burst(parent, at + Vector2(0, -14), Color(0.75, 0.9, 1.0), 12, 20.0, 70.0, 0.6, Vector2.ZERO, PI, 1.2, Vector2.ZERO, 2.0)
	else:
		Gfx.flash(parent, tip, TEAL, 1.0, 1.5, 0.22)
		Sparks.burst(parent, tip + Vector2(0, 10), TEAL, 14, 60.0, 170.0, 0.4, Vector2.DOWN.rotated(-0.5 * v._s), 0.8, 1.4, Vector2(0, 200))
	return v


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _hit_pt() -> Vector2:
	return dir * reach * 0.95


func _update(_delta: float) -> void:
	var par := get_parent()
	if par == null:
		return
	if not bloom:
		if t >= 0.3 and not _shook[0]:  # 빛기둥이 꽂힘
			_shook[0] = true
			var at := global_position + _hit_pt()
			Gfx.flash(par, at, TEAL, 1.5, 2.2, 0.3)
			_shake(4.0)
			if Gfx.high:
				Shockwave.spawn(par, at, 70.0, 0.02, 0.5)
			Sparks.burst(par, at, TEAL, 26, 80.0, 220.0, 0.5, Vector2.UP, 1.3, 1.6, Vector2(0, 260))
			Sparks.burst(par, at, Color(0.5, 0.4, 0.3, 0.8), 14, 20.0, 80.0, 0.7, Vector2.ZERO, PI, 2.6, Vector2(0, -10), 5.0)
	else:
		if t >= 0.18 and not _shook[0]:  # 찌르기
			_shook[0] = true
			_shake(2.5)
			if Gfx.high:
				Shockwave.spawn(par, global_position + dir * reach * 1.2 + Vector2(0, -10), 40.0, 0.012, 0.35)
		if t >= 0.48 and not _shook[1]:  # 대각선 베기
			_shook[1] = true
			_shake(3.0)
			Sparks.burst(par, global_position + _hit_pt() + Vector2(0, -6), GOLD, 16, 60.0, 180.0, 0.4, dir.rotated(0.6 * _s), 0.8, 1.5, Vector2(0, 200))
		if t >= 0.62 and not _shook[2]:  # 꽃이 핌
			_shook[2] = true
			Gfx.flash(par, global_position + _hit_pt(), GOLD, 0.9, 1.4, 0.3)


# ───────── 그리기 도우미 ─────────

## 붓 초승달: 바깥 짙은 붓 띠 (보통 혼합) — _draw_base 에서
func _brush_arc_base(c: Vector2, r: float, a0: float, a1: float, prog: float, w: float, col: Color, alpha: float, squash: float = 1.0, rot: float = 0.0) -> void:
	if prog <= 0.0 or alpha <= 0.0:
		return
	var n := 22
	for k in 3:  # 결 3 줄
		var pts := PackedVector2Array()
		var off := (k - 1) * w * 0.3
		for i in n + 1:
			var f := float(i) / n
			var ang := lerpf(a0, lerpf(a0, a1, prog), f)
			pts.append(c + Vector2(cos(ang) * (r + off), sin(ang) * (r + off) * squash).rotated(rot))
		var ww := w * (0.55 if k == 1 else 0.3)
		draw_polyline(pts, Color(col, alpha * (0.85 if k == 1 else 0.55)), ww)


## 붓 초승달의 빛 (가산) — 끝이 두껍고 꼬리가 가는 리본 + 흰 심
func _brush_arc_glow(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, prog: float, w: float, col: Color, alpha: float, squash: float = 1.0, rot: float = 0.0) -> void:
	if prog <= 0.0 or alpha <= 0.0:
		return
	var n := 24
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for i in n + 1:
		var f := float(i) / n
		var ang := lerpf(a0, lerpf(a0, a1, prog), f)
		pts.append(c + Vector2(cos(ang) * r, sin(ang) * r * squash).rotated(rot))
		ws.append(w * (0.2 + 0.8 * sin(f * PI * 0.92 + 0.1)) * alpha)
		cs.append(Color(col, alpha * (0.25 + 0.75 * f)))
	Fx.ribbon(ci, pts, ws, cs)
	var core := PackedFloat32Array()
	var cc := PackedColorArray()
	for i in n + 1:
		var f := float(i) / n
		core.append(w * 0.25 * f * alpha)
		cc.append(Color(1, 1, 1, alpha * f))
	Fx.ribbon(ci, pts, core, cc)


func _flower(c: Vector2, r: float, a: float, seed_v: float) -> void:
	for i in 9:  # 검은 꽃술 선
		var ang := seed_v + i * 0.7
		draw_line(c, c + Vector2(cos(ang), sin(ang)) * (r + 2.0 + fmod(i * 1.7, 3.0)), Color(STAMEN, a), 0.8)
	for i in 6:  # 꽃잎 덩이
		var ang := seed_v * 1.3 + i * TAU / 6.0
		draw_circle(c + Vector2(cos(ang), sin(ang)) * r * 0.55, r * 0.55, Color(GOLD.darkened(0.15), a))
	draw_circle(c, r * 0.6, Color(GOLD, a))
	draw_circle(c, r * 0.22, Color(0.45, 0.25, 0.05, a))


# ───────── 보통 혼합 층 (어두운 붓 자국·연기·흙·꽃) ─────────

func _draw_base() -> void:
	if bloom:
		_bloom_base()
	else:
		_fox_base()


func _fox_base() -> void:
	# ① 세로 초승달의 갈색 붓 바깥 띠
	var c := Vector2(_s * 6.0, -16.0)
	var r := reach * 0.95
	var sq := clampf(t / 0.16, 0.0, 1.0)
	var aa := 1.0 - clampf((t - 0.2) / 0.2, 0.0, 1.0)
	var a0 := -PI * 0.5 - 0.5 * _s
	var a1 := PI * 0.5 + 0.1 * _s
	if _s < 0.0:
		a0 = -PI * 0.5 + 0.5
		a1 = -PI * 1.5 - 0.1
	_brush_arc_base(c, r + 3.0, a0, a1, Fx.ease_out(sq), 7.0, MUD, aa * 0.9)
	_brush_arc_base(c, r - 4.0, a0, a1, Fx.ease_out(sq), 4.0, TEAL_DK, aa * 0.7)
	# ② 연기·흙먼지 (빛기둥이 꽂힌 뒤)
	var hp := _hit_pt()
	var q := clampf((t - 0.3) / 0.8, 0.0, 1.0)
	if q > 0.0 and q < 1.0:
		for pf: Array in _puffs:
			var pq := clampf(q - float(pf[2]), 0.0, 1.0)
			var x := float(pf[0]) * 46.0 * Fx.ease_out(pq)
			var p := hp + Vector2(x, -4.0 - 6.0 * pq - absf(float(pf[0])) * 4.0)
			var rr := float(pf[1]) * (0.6 + 0.8 * pq)
			var edge := absf(float(pf[0])) > 0.7
			var col := MUD if edge else TEAL_DK
			draw_circle(p, rr, Color(col, 0.55 * (1.0 - pq)))
			draw_arc(p, rr, PI * 1.1, PI * 1.9, 10, Color(TEAL if not edge else Color(0.7, 0.55, 0.4), 0.5 * (1.0 - pq)), 1.0)
		# 갈라진 바닥 금
		for i in 8:
			var ang := i * TAU / 8.0 + 0.2
			var d2 := Vector2(cos(ang), sin(ang) * 0.4)
			var ln := 26.0 * Fx.ease_out(minf(1.0, q * 4.0))
			draw_line(hp + d2 * 4.0, hp + d2 * ln + Vector2(0, 0), Color(0.05, 0.08, 0.07, 0.7 * (1.0 - q)), 1.4)


func _bloom_base() -> void:
	var o := Vector2(0, -12)
	# 바닥 붉은 핏줄
	var la := minf(1.0, t * 5.0) * (1.0 - clampf((t - 0.8) / 0.35, 0.0, 1.0))
	draw_line(Vector2(-dir.x * reach * 0.8, 2), Vector2(dir.x * reach * 2.2, 2), Color(0.6, 0.04, 0.06, 0.75 * la), 1.6)
	draw_line(Vector2(-dir.x * reach * 0.5, 3), Vector2(dir.x * reach * 1.6, 3), Color(0.35, 0.02, 0.04, 0.6 * la), 1.0)
	# ① 머리 위 비스듬한 초승달 (짙은 금갈색 붓)
	var q1 := clampf(t / 0.14, 0.0, 1.0)
	var a1 := 1.0 - clampf((t - 0.14) / 0.2, 0.0, 1.0)
	_brush_arc_base(o + Vector2(-_s * 4.0, -4.0), 22.0, -PI * 0.5 - _s * 1.4, -PI * 0.5 + _s * 1.2, Fx.ease_out(q1), 7.0, GOLD_DK, a1)
	# ② 기울어진 고리의 짙은 바깥 그림자
	var q2 := clampf((t - 0.12) / 0.3, 0.0, 1.0)
	var a2 := 1.0 - clampf((t - 0.42) / 0.25, 0.0, 1.0)
	if q2 > 0.0:
		_brush_arc_base(o, 30.0, -PI * 0.2, PI * 1.75, Fx.ease_out(q2), 10.0, GOLD_DK, a2 * 0.85, 0.62, -0.3 * _s)
		_brush_arc_base(o, 23.0, PI * 0.3, PI * 2.1, Fx.ease_out(q2), 4.0, Color(0.15, 0.1, 0.04), a2 * 0.6, 0.62, -0.3 * _s)
	# ③ 대각선 초승달 그림자
	var q3 := clampf((t - 0.42) / 0.14, 0.0, 1.0)
	var a3 := 1.0 - clampf((t - 0.58) / 0.2, 0.0, 1.0)
	if q3 > 0.0:
		_brush_arc_base(o + dir * 10.0, 20.0, -PI * 0.5 + _s * 0.2, PI * 0.5 + _s * 0.3, Fx.ease_out(q3), 6.0, GOLD_DK, a3 * 0.8, 1.0, _s * 0.4)
	# ④ 바닥에 피는 꽃 무더기
	var q4 := clampf((t - 0.6) / 0.25, 0.0, 1.0)
	var a4 := 1.0 - clampf((t - 0.95) / 0.2, 0.0, 1.0)
	if q4 > 0.0:
		var hp := _hit_pt()
		var spots := [hp + Vector2(-8, 0), hp + Vector2(10 * _s, -4), hp + Vector2(2, 4), Vector2(-_s * 10.0, 2), hp + Vector2(22 * _s, 2)]
		for i in spots.size():
			var g := Fx.ease_out(clampf(q4 * 1.6 - i * 0.15, 0.0, 1.0))
			if g > 0.0:
				_flower(spots[i], (4.0 + (i % 2) * 1.5) * g, a4, i * 1.9)
	# 흩날리는 노란 꽃잎 (보통 혼합으로 또렷하게)
	var pq := clampf((t - 0.1) / 0.9, 0.0, 1.0)
	if pq > 0.0 and pq < 1.0:
		for pt: Array in _petals:
			var d2 := Vector2(cos(float(pt[0])), sin(float(pt[0])) * 0.7)
			var p := o + d2 * float(pt[1]) * Fx.ease_out(pq) * 0.6 + Vector2(0, 30.0 * pq * pq)
			draw_set_transform(p, float(pt[3]) * pq + float(pt[0]), Vector2(1.0, 0.55))
			draw_circle(Vector2.ZERO, float(pt[2]), Color(GOLD, 0.95 * (1.0 - pq)))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ───────── 가산 층 (빛) ─────────

func draw_glow(ci: CanvasItem) -> void:
	if bloom:
		_bloom_glow(ci)
	else:
		_fox_glow(ci)


func _fox_glow(ci: CanvasItem) -> void:
	# ① 세로 청록 초승달
	var c := Vector2(_s * 6.0, -16.0)
	var r := reach * 0.95
	var sq := clampf(t / 0.16, 0.0, 1.0)
	var aa := 1.0 - clampf((t - 0.2) / 0.2, 0.0, 1.0)
	var a0 := -PI * 0.5 - 0.5 * _s
	var a1 := PI * 0.5 + 0.1 * _s
	if _s < 0.0:
		a0 = -PI * 0.5 + 0.5
		a1 = -PI * 1.5 - 0.1
	_brush_arc_glow(ci, c, r, a0, a1, Fx.ease_out(sq), 9.0, TEAL, aa)
	if aa > 0.0:
		for i in 6:  # 초승달 끝에서 튀는 가는 빗금
			var ang := lerpf(a0, a1, Fx.ease_out(sq)) + i * 0.08 * _s
			var p := c + Vector2(cos(ang), sin(ang)) * (r + 4.0 + i * 3.0)
			Fx.streak(ci, p, p + Vector2(cos(ang + PI * 0.5 * _s), sin(ang + PI * 0.5 * _s)) * 8.0, 0.8 * aa, Color(TEAL, aa))
	var hp := _hit_pt()
	# ② 하늘에서 꽂히는 청록 빛기둥
	var bq := clampf((t - 0.26) / 0.34, 0.0, 1.0)
	if bq > 0.0 and bq < 1.0:
		var fall := Fx.ease_out(minf(1.0, bq * 6.0))
		var ba := 1.0 - bq
		var top := hp + Vector2(0, -150.0)
		var bot := top.lerp(hp, fall)
		Fx.streak(ci, top, bot, 16.0 * ba, Color(TEAL, 0.6 * ba))
		Fx.streak(ci, top, bot, 6.0 * ba, Color(0.85, 1.0, 0.95, ba))
		Fx.glow(ci, hp, 30.0 * ba + 10.0, Color(TEAL, 0.8 * ba))
		# 가로로 길게 그어지는 반투명 청록 붓질
		for k in 4:
			var y := -6.0 - k * 7.0
			var w := (50.0 + k * 10.0) * Fx.ease_out(minf(1.0, bq * 3.0))
			Fx.streak(ci, hp + Vector2(-w, y + k), hp + Vector2(w, y - k), (4.0 - k * 0.6) * ba, Color(TEAL.lightened(0.2), 0.35 * ba))
	# 물보라 (납작하게 퍼지는 청록 빗금)
	var spq := clampf((t - 0.3) / 0.45, 0.0, 1.0)
	if spq > 0.0 and spq < 1.0:
		for s: Array in _splash:
			var sq2 := clampf(spq - float(s[2]), 0.0, 1.0)
			var d2 := Vector2(cos(float(s[0])), sin(float(s[0])) * 0.35)
			var p0 := hp + d2 * float(s[1]) * Fx.ease_out(sq2) * 0.5
			var p1 := hp + d2 * float(s[1]) * Fx.ease_out(sq2)
			Fx.streak(ci, p0, p1, 1.6 * (1.0 - sq2), Color(TEAL, 1.0 - sq2))
		# 청록 연기의 밝은 속
		for pf: Array in _puffs:
			var pq := clampf(spq - float(pf[2]), 0.0, 1.0)
			if absf(float(pf[0])) < 0.75:
				var x := float(pf[0]) * 46.0 * Fx.ease_out(pq)
				Fx.glow(ci, hp + Vector2(x, -4.0 - 6.0 * pq), float(pf[1]) * (0.8 + 0.6 * pq), Color(TEAL, 0.45 * (1.0 - pq)))
	# ③ 바닥 초록 마법진
	var mq := clampf((t - 0.34) / 0.2, 0.0, 1.0)
	var ma := 1.0 - clampf((t - 0.9) / 0.6, 0.0, 1.0)
	if mq > 0.0 and ma > 0.0:
		var g := Fx.ease_out(mq)
		var R := 40.0 * g
		Fx.ellipse(ci, hp, R, Color(RUNE, 0.12 * ma), 0.38)
		Fx.ring(ci, hp, R, 1.8 * ma, Color(RUNE, 0.9 * ma), 0.38)
		Fx.ring(ci, hp, R * 0.72, 1.2 * ma, Color(RUNE, 0.75 * ma), 0.38)
		Fx.ring(ci, hp, R * 0.3, 1.0 * ma, Color(RUNE.lightened(0.4), 0.8 * ma), 0.38)
		var spin := t * 1.6
		for i in 16:  # 바큇살 눈금
			var ang := spin + i * TAU / 16.0
			var u := Vector2(cos(ang), sin(ang) * 0.38)
			var len_k := 0.12 if i % 2 == 0 else 0.06
			Fx.streak(ci, hp + u * R * 0.74, hp + u * R * (0.74 + len_k + 0.1), 0.9 * ma, Color(RUNE, 0.85 * ma))
		for i in 8:  # 바깥 고리 사이 무늬 (돌아감)
			var ang := -spin * 0.7 + i * TAU / 8.0
			var p := hp + Vector2(cos(ang) * R * 0.86, sin(ang) * R * 0.86 * 0.38)
			Fx.star(ci, p, 2.2 * ma, Color(RUNE.lightened(0.3), ma))
		for i in 6:  # 안쪽 가는 바큇살
			var ang := spin * 1.5 + i * TAU / 6.0
			Fx.streak(ci, hp, hp + Vector2(cos(ang), sin(ang) * 0.38) * R * 0.7, 0.6 * ma, Color(RUNE, 0.5 * ma))
		Fx.glow(ci, hp, R * 0.8, Color(RUNE, 0.25 * ma))


func _bloom_glow(ci: CanvasItem) -> void:
	var o := Vector2(0, -12)
	# ① 머리 위 비스듬한 금빛 초승달
	var q1 := clampf(t / 0.14, 0.0, 1.0)
	var a1 := 1.0 - clampf((t - 0.14) / 0.2, 0.0, 1.0)
	_brush_arc_glow(ci, o + Vector2(-_s * 4.0, -4.0), 20.0, -PI * 0.5 - _s * 1.4, -PI * 0.5 + _s * 1.2, Fx.ease_out(q1), 8.0, GOLD, a1)
	# ② 몸을 감싸는 기울어진 금빛 고리 + 노란 빛줄기 찌르기
	var q2 := clampf((t - 0.12) / 0.3, 0.0, 1.0)
	var a2 := 1.0 - clampf((t - 0.42) / 0.25, 0.0, 1.0)
	if q2 > 0.0 and a2 > 0.0:
		_brush_arc_glow(ci, o, 28.0, -PI * 0.2, PI * 1.75, Fx.ease_out(q2), 13.0, GOLD, a2, 0.62, -0.3 * _s)
		_brush_arc_glow(ci, o, 21.0, PI * 0.3, PI * 2.1, Fx.ease_out(q2), 5.0, GOLD.lightened(0.3), a2 * 0.8, 0.62, -0.3 * _s)
		var bq := clampf((t - 0.16) / 0.3, 0.0, 1.0)
		if bq > 0.0 and bq < 1.0:
			var ba := 1.0 - bq
			var reach_b := reach * 2.4 * Fx.ease_out(minf(1.0, bq * 5.0))
			var a := o - dir * reach * 0.6
			var b := o + dir * reach_b
			Fx.streak(ci, a, b, 9.0 * ba, Color(GOLD, 0.7 * ba))
			Fx.streak(ci, a, b, 2.5 * ba, Color(1, 1, 0.9, ba))
			Fx.glow(ci, b, 10.0 * ba, Color(1, 0.95, 0.5, ba))
	# ③ 대각선 베기: 노란 빛줄기 + 금빛 초승달
	var q3 := clampf((t - 0.42) / 0.14, 0.0, 1.0)
	var a3 := 1.0 - clampf((t - 0.58) / 0.2, 0.0, 1.0)
	if q3 > 0.0 and a3 > 0.0:
		_brush_arc_glow(ci, o + dir * 10.0, 18.0, -PI * 0.5 + _s * 0.2, PI * 0.5 + _s * 0.3, Fx.ease_out(q3), 8.0, GOLD, a3, 1.0, _s * 0.4)
		var dd := Vector2(dir.x, 0.0).normalized().rotated(0.55 * _s)
		var b0 := o - dd * reach * 1.4
		var b1 := o + dd * reach * 1.6 * Fx.ease_out(q3)
		Fx.streak(ci, b0, b1, 7.0 * a3, Color(GOLD, 0.75 * a3))
		Fx.streak(ci, b0, b1, 2.0 * a3, Color(1, 1, 0.9, a3))
	# 청백 반짝임
	for sp: Array in _sparkles:
		var sq := clampf((t - float(sp[1])) / 0.35, 0.0, 1.0)
		if sq > 0.0 and sq < 1.0:
			var tw := sin(sq * PI)
			var p: Vector2 = sp[0]
			Fx.star(ci, Vector2(p.x * _s, p.y), 2.4 * tw, Color(0.7, 0.9, 1.0, tw))
	# ④ 핀 꽃의 빛
	var q4 := clampf((t - 0.6) / 0.25, 0.0, 1.0)
	var a4 := 1.0 - clampf((t - 0.95) / 0.2, 0.0, 1.0)
	if q4 > 0.0 and a4 > 0.0:
		Fx.glow(ci, _hit_pt(), 26.0 * Fx.ease_out(q4), Color(GOLD, 0.45 * a4))
		Fx.ring(ci, _hit_pt() + Vector2(0, 2), 30.0 * Fx.ease_out(q4), 1.4 * a4, Color(GOLD, a4), 0.4)
