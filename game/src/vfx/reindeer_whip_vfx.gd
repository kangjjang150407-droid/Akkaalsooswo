class_name ReindeerWhipVfx
extends FxNode
## 정신 채찍 (R사 제4무리 순록팀 이스마엘) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  주황 실루엣 잔상, 지팡이 끝에 주황 빛이 모이며 뿔이 빛난다
##  0.20  지팡이 끝에서 지직거리는 주황 번개 채찍이 대상에게 뻗는다 (자신을 칠 때는 자기 몸으로 휘어 돌아온다)
##  0.30 / 0.62 / 0.95  맞은 자리에 노란 빛 구슬이 맥박치듯 세 번 터진다: 화면 주황 번쩍,
##        큰 주황 빛 + 흰 심 + 별 + 사방으로 갈라지는 긴 주황 번개, 흔들림 (마지막이 가장 크다)
##  1.10  검은 연기가 피어오르며 사그라든다

const ORANGE := Color(1.0, 0.55, 0.12)
const AMBER := Color(1.0, 0.72, 0.25)
const YELLOW := Color(1.0, 0.9, 0.45)
const WHITE := Color(1.0, 0.98, 0.88)
const SMOKE := Color(0.1, 0.08, 0.08)
const PULSES := [0.3, 0.62, 0.95]
var facing := Vector2.RIGHT
var self_hit := false
var _puffs: Array = []   ## [x, y, 크기, 지연]
var _embers: Array = []  ## [박동 번호, 각도, 속도, 길이]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, self_hit_v: bool = false) -> ReindeerWhipVfx:
	var v := ReindeerWhipVfx.new()
	v.life = 1.8
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.self_hit = self_hit_v
	v.z_index = 22
	for i in 10:
		v._puffs.append([randf_range(-14.0, 14.0), randf_range(-12.0, 8.0), randf_range(7.0, 14.0), randf() * 0.2])
	for p in PULSES.size():
		for k in 10 + p * 4:
			v._embers.append([p, randf() * TAU, randf_range(30.0, 90.0) * (1.0 + 0.25 * p), randf_range(2.0, 6.0)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_is_reindeer", "strike"), at, v.facing, Color(1.0, 0.5, 0.15, 0.7), 3, 8.0)
	return v


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _tip() -> Vector2:
	return _p(30.0, -2.0)


## 구슬이 터지는 곳: 대상 쪽, 자신을 칠 때는 자기 몸
func _orb() -> Vector2:
	return _p(4.0, -4.0) if self_hit else _p(70.0, 0.0)


func _update(_delta: float) -> void:
	for i in PULSES.size():
		var key := "p%d" % i
		if t >= float(PULSES[i]) and not _fired.has(key):
			_fired[key] = true
			var cam := get_viewport().get_camera_2d() if get_viewport() else null
			if cam and cam.has_method("shake"):
				cam.call("shake", 2.0 + i * 1.5)
			Gfx.flash(get_parent(), global_position + _orb(), ORANGE, 1.2 + i * 0.3, 1.8, 0.3)


## 지직거리는 번개 (매 프레임 모양이 바뀐다), 가지 하나
func _bolt(ci: CanvasItem, a: Vector2, b: Vector2, jag: float, col: Color, w: float, branch: bool = true) -> void:
	var pts := PackedVector2Array([a])
	var n := 7
	var side := (b - a).orthogonal().normalized()
	for k in range(1, n):
		pts.append(a.lerp(b, float(k) / n) + side * randf_range(-jag, jag))
	pts.append(b)
	ci.draw_polyline(pts, Color(col, col.a * 0.5), w * 2.5)
	ci.draw_polyline(pts, col, w)
	ci.draw_polyline(pts, Color(WHITE, col.a * 0.8), maxf(0.6, w * 0.4))
	if branch:
		var i0 := randi_range(1, n - 2)
		var bd := (b - a).normalized().rotated(randf_range(-0.9, 0.9))
		_bolt(ci, pts[i0], pts[i0] + bd * (b - a).length() * 0.35, jag * 0.6, col, w * 0.6, false)


func _draw_base() -> void:
	# 주황 화면 번쩍 (박동마다)
	for i in PULSES.size():
		var q := (t - float(PULSES[i])) / 0.25
		if q > 0.0 and q < 1.0:
			draw_rect(Rect2(-420, -260, 840, 520), Color(0.5, 0.22, 0.02, (0.18 + i * 0.08) * (1.0 - q)))
	# 검은 연기
	var sq := (t - 1.05) / 0.7
	if sq > 0.0 and sq < 1.0:
		for pf: Array in _puffs:
			var q := clampf(sq - float(pf[3]), 0.0, 1.0)
			Fx.ellipse(self, _orb() + Vector2(float(pf[0]), float(pf[1]) - 16.0 * q), float(pf[2]) * (0.6 + q), Color(SMOKE, 0.5 * (1.0 - q)), 0.9)


func draw_glow(ci: CanvasItem) -> void:
	var orb := _orb()
	# 지팡이 끝에 모이는 빛
	var gq := t / 0.3
	if gq < 1.0:
		Fx.glow(ci, _tip(), 6.0 + 10.0 * gq, Color(ORANGE, 0.9 * gq))
		Fx.glow(ci, _tip(), 3.0 + 3.0 * gq, Color(YELLOW, gq))
		for k in 4:  # 빨려 드는 불티
			var d := Vector2.RIGHT.rotated(TAU * k / 4.0 + t * 6.0)
			var p := _tip() + d * 20.0 * (1.0 - gq)
			Fx.streak(ci, p, p + d * 4.0, 1.2, Color(AMBER, gq))
	# 번개 채찍 (지팡이 끝 → 구슬 자리, 자신을 칠 때는 휘어 돌아옴)
	var wq := (t - 0.2) / 0.95
	if wq > 0.0 and wq < 1.0:
		var a := 1.0 - wq * wq
		var head := _tip().lerp(orb, minf(1.0, wq * 8.0))
		if self_hit:
			var mid := _p(36.0, -24.0)
			_bolt(ci, _tip(), mid, 4.0, Color(ORANGE, a), 1.6)
			_bolt(ci, mid, head, 4.0, Color(ORANGE, a), 1.6)
		else:
			_bolt(ci, _tip(), head, 5.0, Color(ORANGE, a), 1.8)
			_bolt(ci, _tip(), head, 3.0, Color(AMBER, 0.7 * a), 1.0, false)
	# 맥박치는 빛 구슬 세 번
	for i in PULSES.size():
		var q := (t - float(PULSES[i])) / (0.45 + i * 0.1)
		if q <= 0.0 or q >= 1.0:
			continue
		var a := 1.0 - q
		var g := Fx.ease_out(minf(1.0, q * 4.0))
		var big := 1.0 + i * 0.35
		Fx.glow(ci, orb, 60.0 * big * (0.5 + 0.5 * g), Color(ORANGE, 0.55 * a))
		Fx.glow(ci, orb, 22.0 * big, Color(AMBER, 0.9 * a))
		Fx.glow(ci, orb, 9.0 * big, Color(WHITE, a))
		Fx.star(ci, orb, 20.0 * big * g, Color(YELLOW, a))
		Fx.ring(ci, orb, 12.0 + 40.0 * big * g, 2.0 * a, Color(ORANGE, 0.7 * a))
		for k in 5 + i * 2:  # 사방으로 갈라지는 긴 번개
			var d := Vector2.RIGHT.rotated(TAU * k / (5 + i * 2) + i * 0.7 + randf_range(-0.15, 0.15))
			_bolt(ci, orb + d * 8.0, orb + d * randf_range(40.0, 80.0) * big * g, 5.0, Color(ORANGE.lerp(YELLOW, 0.3), a), 1.3)
	# 튀는 불티 (중력)
	for e: Array in _embers:
		var q := (t - float(PULSES[int(e[0])])) / 0.55
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(e[1]))
		var p := orb + d * float(e[2]) * Fx.ease_out(q) + Vector2(0, 28.0 * q * q)
		Fx.streak(ci, p, p - d * float(e[3]), 1.3, Color(AMBER.lerp(ORANGE, q), 1.0 - q))
