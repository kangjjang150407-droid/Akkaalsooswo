class_name IshmaelSuppressVfx
extends FxNode
## 제압 (LCCB 대리 이스마엘) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  남색 실루엣 잔상을 줄줄이 남기며 방패를 앞세워 돌진, 뒤로 흙먼지 구름이 뭉게뭉게
##  0.12  방패가 부딪친다: 화면이 붉게 번쩍, 분홍·붉은 타원 충격 + 흰 심 + 충격파 고리 + 분홍 가시, 화면 흔들림
##  0.16  남색 깃털 같은 휘두름 자국 세 겹이 앞으로 크게 휩쓸고, 주황 불티와 돌 조각이 앞으로 쏟아진다
##  0.55  권총 사격: 총구 불꽃 별 + 연기, 노란 총알 줄기 → 대상에서 주황 별 폭발·가시 불꽃 (튀는 불똥)
##  0.80  한 발 더
##  1.05  마지막 한 발: 화면이 노랗게 번쩍, 겹겹의 큰 노란 폭발 + 빛살 + 충격파 + 검은 연기, 돌 조각, 크게 흔들림
##  바닥에는 붉은 자국과 그을음이 남는다

const NAVY := Color(0.08, 0.16, 0.28)
const NAVY_HI := Color(0.25, 0.5, 0.75)
const PINK := Color(1.0, 0.3, 0.45)
const RED := Color(1.0, 0.15, 0.2)
const ORANGE := Color(1.0, 0.55, 0.12)
const YELLOW := Color(1.0, 0.86, 0.25)
const WHITE := Color(1.0, 0.97, 0.88)
const DUST := Color(0.42, 0.36, 0.28)
const SMOKE := Color(0.12, 0.1, 0.1)
const T_BASH := 0.12
const SHOTS := [0.55, 0.8, 1.05]
var facing := Vector2.RIGHT
var dash := 40.0
var _embers: Array = []  ## [y, 속도, 지연, 길이]
var _rocks: Array = []   ## [각도, 속도, 지연, 크기, 회전]
var _sparks: Array = []  ## [발사 번호, 각도, 속도, 길이]
var _rays: Array = []    ## [각도, 길이]
var _puffs: Array = []   ## [앞, 아래, 크기, 지연]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> IshmaelSuppressVfx:
	var v := IshmaelSuppressVfx.new()
	v.life = 2.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_is_lccb", "strike"), at + v.facing * dash_v, v.facing, Color(0.25, 0.45, 0.8, 0.75), 5, 9.0)
	return v


func _build() -> void:
	for i in 30:
		_embers.append([randf_range(-22.0, 10.0), randf_range(50.0, 150.0), T_BASH + randf() * 0.2, randf_range(3.0, 8.0)])
	for i in 18:  # 앞 8개: 방패 돌진, 나머지: 마지막 폭발
		_rocks.append([randf_range(-1.3, 0.5), randf_range(40.0, 120.0), T_BASH + 0.03 if i < 8 else float(SHOTS[2]), randf_range(1.5, 3.5), randf() * TAU])
	for s in SHOTS.size():
		for k in (8 if s < 2 else 16):
			_sparks.append([s, randf() * TAU, randf_range(30.0, 90.0) * (1.6 if s == 2 else 1.0), randf_range(2.0, 5.0)])
	for i in 22:
		_rays.append([TAU * i / 22.0 + randf_range(-0.1, 0.1), randf_range(40.0, 80.0)])
	for i in 8:
		_puffs.append([randf_range(-8.0, 14.0), randf_range(-14.0, 8.0), randf_range(8.0, 16.0), randf() * 0.15])


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash + 22.0, 0.0)


func _muzzle() -> Vector2:
	return _p(dash + 4.0, -2.0)


## 정해진 순간에 한 번: 화면 흔들림 + 조명 번쩍임
func _update(_delta: float) -> void:
	_once("bash", T_BASH, 3.0, _p(dash * 0.5, 0.0), PINK)
	_once("s0", SHOTS[0], 1.5, _target(), ORANGE)
	_once("s1", SHOTS[1], 1.5, _target(), ORANGE)
	_once("s2", SHOTS[2], 5.0, _target(), YELLOW)


func _once(key: String, at_t: float, shake: float, pos: Vector2, col: Color) -> void:
	if t < at_t or _fired.has(key):
		return
	_fired[key] = true
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", shake)
	Gfx.flash(get_parent(), global_position + pos, col, 1.6 if shake > 4.0 else 1.1, 1.6, 0.3)


func _draw_base() -> void:
	# 화면 물들이기: 방패 충돌 때 붉게, 마지막 폭발 때 노랗게
	var hq := (t - T_BASH) / 0.2
	if hq > 0.0 and hq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.45, 0.04, 0.08, 0.35 * (1.0 - hq)))
	var yq := (t - float(SHOTS[2])) / 0.35
	if yq > 0.0 and yq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.5, 0.35, 0.05, 0.3 * (1.0 - yq)))
	# 뒤로 일어나는 흙먼지 구름 (뭉게뭉게)
	var dq := t / 0.8
	if dq < 1.0:
		var a := 1.0 - dq
		for k in 6:
			var ex := 1.0 + dq * 1.2
			Fx.ellipse(self, _p(-4.0 - k * 8.0 - 14.0 * dq, 9.0 - (k % 2) * 3.0), (5.0 + k * 1.8) * ex, Color(DUST, (0.5 - k * 0.05) * a), 0.6)
	# 바닥 붉은 자국 + 마지막 폭발 그을음
	if t > T_BASH:
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		var q := clampf((t - T_BASH) / 0.3, 0.0, 1.0)
		draw_line(_p(-6.0, 16.0), _p((dash + 34.0) * q, 16.0), Color(0.5, 0.05, 0.06, 0.8 * fade), 2.0)
		draw_line(_p(4.0, 18.0), _p((dash + 20.0) * q, 18.0), Color(0.5, 0.05, 0.06, 0.45 * fade), 1.0)
	if t > float(SHOTS[2]):
		var fade := 1.0 - clampf((t - 1.6) / 0.4, 0.0, 1.0)
		Fx.ellipse(self, _target() + Vector2(0, 26), 20.0, Color(SMOKE, 0.5 * fade), 0.25)
	# 남색 깃털 휘두름 세 겹
	for layer in 3:
		var sq := (t - T_BASH - 0.04 - layer * 0.05) / 0.55
		if sq <= 0.0 or sq >= 1.0:
			continue
		var a := 1.0 - sq
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var c := _p(dash * 0.6, 2.0 + layer * 3.0)
		var a0 := facing.angle() - PI * (0.65 - layer * 0.08) * sgn
		var pts := Fx.arc_points(c, 24.0 + layer * 7.0 + 8.0 * sq, a0, a0 + PI * (1.05 - layer * 0.1) * Fx.ease_out(minf(1.0, sq * 4.0)) * sgn, 22)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			var f := float(k) / (pts.size() - 1.0)
			ws.append((15.0 - layer * 3.0) * sin(PI * f) * (0.6 + 0.4 * f) + 1.0)
			cs.append(Color(NAVY.lerp(NAVY_HI, layer * 0.15), (0.9 - layer * 0.2) * a))
		Fx.ribbon(self, pts, ws, cs)
	# 검은 연기 (총구·마지막 폭발)
	for i in SHOTS.size():
		var mq := (t - float(SHOTS[i])) / 0.6
		if mq > 0.0 and mq < 1.0:
			Fx.ellipse(self, _muzzle() + Vector2(4.0 * mq, -8.0 * mq), 3.0 + 5.0 * mq, Color(SMOKE, 0.45 * (1.0 - mq)), 0.9)
	var bq := (t - float(SHOTS[2]) - 0.1) / 0.8
	if bq > 0.0 and bq < 1.0:
		for pf: Array in _puffs:
			var q := clampf(bq - float(pf[3]), 0.0, 1.0)
			Fx.ellipse(self, _target() + Vector2(float(pf[0]), float(pf[1]) - 14.0 * q), float(pf[2]) * (0.6 + q), Color(SMOKE, 0.55 * (1.0 - q)), 0.85)
	# 돌 조각 (회전하는 네모)
	for r: Array in _rocks:
		var rq := (t - float(r[2])) / 0.75
		if rq <= 0.0 or rq >= 1.0:
			continue
		var base := _p(dash * 0.5, 0.0) if float(r[2]) < 0.5 else _target()
		var dir := facing.rotated(float(r[0]) * (1.0 if facing.x >= 0.0 else -1.0))
		var p := base + dir * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 55.0 * rq * rq)
		var s := float(r[3])
		var rot := float(r[4]) + rq * 8.0
		var col := Color(0.36, 0.32, 0.3, 1.0 - rq * rq)
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), col)


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	var bp := _p(dash * 0.5, 0.0)
	# 남색 돌진 줄기
	var dq := t / 0.25
	if dq < 1.0:
		for k in 3:
			var o := float(k - 1) * 5.0
			Fx.streak(ci, _p(-12.0, o), _p(dash * Fx.ease_out(dq), o), (3.0 - k * 0.7) * (1.0 - dq), Color(NAVY_HI, 0.8 * (1.0 - dq)))
	# 방패 충돌: 분홍·붉은 타원 충격 + 흰 심 + 충격파 + 분홍 가시
	var bq := (t - T_BASH) / 0.32
	if bq > 0.0 and bq < 1.0:
		var a := 1.0 - bq
		var g := Fx.ease_out(minf(1.0, bq * 3.0))
		Fx.glow(ci, bp, 40.0 * (0.6 + g), Color(RED, 0.7 * a))
		Fx.ellipse(ci, bp, 16.0 + 10.0 * g, Color(PINK, 0.75 * a), 0.65)
		Fx.ellipse(ci, bp, 7.0 * (1.0 - bq), Color(WHITE, a), 0.8)
		Fx.ring(ci, bp, 12.0 + 36.0 * g, 3.0 * a + 0.5, Color(PINK, 0.8 * a), 0.75)
		for k in 10:
			var d := Vector2.RIGHT.rotated(TAU * k / 10.0 + 0.2)
			Fx.streak(ci, bp + d * 10.0 * g, bp + d * (24.0 + 10.0 * float(k % 3)) * g, 2.0 * a, Color(PINK, a))
	# 남색 휘두름의 밝은 테두리
	var sq := (t - T_BASH - 0.04) / 0.38
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var a0 := facing.angle() - PI * 0.65 * sgn
		var pts := Fx.arc_points(_p(dash * 0.6, 2.0), 26.0 + 8.0 * sq, a0, a0 + PI * 1.05 * Fx.ease_out(minf(1.0, sq * 3.0)) * sgn, 22)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(2.2 * a + 0.3)
			cs.append(Color(NAVY_HI.lightened(0.3), a))
		Fx.ribbon(ci, pts, ws, cs)
	# 앞으로 쏟아지는 주황 불티
	for e: Array in _embers:
		var eq := (t - float(e[2])) / 0.55
		if eq <= 0.0 or eq >= 1.0:
			continue
		var p := _p(dash * 0.4 + float(e[1]) * Fx.ease_out(eq), float(e[0]) + 12.0 * eq * eq)
		Fx.streak(ci, p, p - facing * float(e[3]), 1.5, Color(ORANGE.lerp(YELLOW, float(e[3]) / 8.0 * 0.4), 1.0 - eq))
	# 권총 사격
	for i in SHOTS.size():
		var st: float = SHOTS[i]
		var big := i == SHOTS.size() - 1
		var mq := (t - st) / 0.14
		if mq > 0.0 and mq < 1.0:  # 총구 불꽃 별 + 노란 총알 줄기
			var a := 1.0 - mq
			Fx.glow(ci, _muzzle(), 12.0, Color(ORANGE, a))
			Fx.star(ci, _muzzle(), 9.0 * a + 3.0, Color(YELLOW, a))
			var head := _muzzle().lerp(tg, minf(1.0, mq * 4.0))
			Fx.streak(ci, _muzzle(), head, 2.5 * a, Color(YELLOW, a))
			Fx.streak(ci, _muzzle(), head, 1.0 * a, Color(WHITE, a))
		var xq := (t - st - 0.04) / (0.7 if big else 0.32)
		if xq > 0.0 and xq < 1.0:  # 대상 폭발
			var a := 1.0 - xq
			var g := Fx.ease_out(minf(1.0, xq * 3.0))
			var r := (46.0 if big else 18.0) * g
			Fx.glow(ci, tg, r * 1.7, Color(ORANGE, 0.75 * a))
			Fx.glow(ci, tg, r * 1.0, Color(YELLOW, 0.95 * a))
			Fx.glow(ci, tg, r * 0.45, Color(WHITE, a))
			Fx.star(ci, tg, r * 1.1, Color(YELLOW, a))
			if big:
				Fx.ring(ci, tg, 20.0 + 70.0 * Fx.ease_out(xq), 4.0 * a + 0.5, Color(ORANGE, 0.8 * a))
				for ry: Array in _rays:
					var d := Vector2.RIGHT.rotated(float(ry[0]))
					Fx.streak(ci, tg + d * r * 0.4, tg + d * (r * 0.4 + float(ry[1]) * g), 2.2 * a, Color(YELLOW.lerp(ORANGE, float(ry[1]) / 80.0), a))
			else:
				for k in 7:
					var d := Vector2.RIGHT.rotated(TAU * k / 7.0 + float(i) * 0.4)
					Fx.streak(ci, tg + d * r * 0.5, tg + d * r * (1.3 + 0.3 * float(k % 2)), 1.6 * a, Color(ORANGE, a))
	# 튀는 불똥 (중력)
	for sp: Array in _sparks:
		var st: float = SHOTS[int(sp[0])]
		var q := (t - st - 0.04) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[1]))
		var p := tg + d * float(sp[2]) * Fx.ease_out(q) + Vector2(0, 30.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[3]), 1.3, Color(YELLOW.lerp(ORANGE, q), 1.0 - q))
