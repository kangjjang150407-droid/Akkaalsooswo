class_name GregorRipVfx
extends FxNode
## 내장 피기 연출 (G사 일등대리 그레고르 인격 카드, 고퀄리티). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  붉은 날개 잔상 + 붉은 가로 속도선 다발로 덤벼든다
##  0.10  굵은 먹색 초승달 베기(흰 테)
##  0.30~ 내리꽂기 세 번: 수직 붉은 가시 광선 + 바닥 핏빛 웅덩이 + 주황 가로 섬광 + 먹색 초승달,
##        첫 번째에 초록 원형 섬광

const T_HIT1 := 0.1
const STABS := [0.3, 0.45, 0.6]
var facing := Vector2.RIGHT
var _speed: Array = []  ## [y, 길이, 지연]
var _green: Array = []  ## [방향, 길이]
var _fired := 0
var _flip := 1.0


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> GregorRipVfx:
	var v := GregorRipVfx.new()
	v.life = 1.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 14:
		v._speed.append([randf_range(-12, 8), randf_range(20, 46), randf_range(0.0, 0.06)])
	for i in 16:
		v._green.append([Vector2.from_angle(TAU * i / 16.0 + randf_range(-0.1, 0.1)), randf_range(10, 18)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_gr_gcorp", "strike"), at, v.facing, Color(1.0, 0.35, 0.3, 0.5))
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
		pass
	while _fired >= 1 and _fired - 1 < STABS.size() and t >= float(STABS[_fired - 1]):
		Sparks.burst(fx, global_position + Vector2(0, 10), Color(1.0, 0.2, 0.15), 10, 50.0, 160.0, 0.4, Vector2.UP, 0.9, 1.3, Vector2(0, 180), 3.0)
		if _fired == 1:
			Shockwave.spawn(fx, global_position, 40.0, 0.014, 0.35)
		_fired += 1


## 먹색 초승달 (보통 혼합): 굵은 어두운 띠
func _crescent(ci: CanvasItem, center: Vector2, r: float, a0: float, a1: float, width: float, col: Color) -> PackedVector2Array:
	var pts := Fx.arc_points(center, r, a0, a1, 20)
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for i in 21:
		var u := float(i) / 20.0
		ws.append(width * sin(u * PI))
		cs.append(Color(col, col.a * sin(u * PI)))
	Fx.ribbon(ci, pts, ws, cs)
	return pts


func _crescent_args(i: int) -> Array:  ## [중심, 반지름, 시작각, 끝각]
	if i == 0:
		return [Vector2(-6 * _flip, -4), 20.0, -PI * 0.55, PI * 0.45]
	var s := 1.0 if i % 2 == 1 else -1.0
	return [Vector2(4 * _flip * s, -2), 16.0 + i * 2.0, PI * (0.2 if s > 0 else 1.2), PI * (1.1 if s > 0 else 2.1)]


func _draw_base() -> void:
	var times := [T_HIT1] + STABS
	for i in times.size():
		var age := t - float(times[i])
		if age < 0.0 or age > 0.3:
			continue
		var fade := 1.0 - age / 0.3
		var ca := _crescent_args(i)
		var grow := Fx.ease_out(age / 0.06, 2.0)
		_crescent(self, ca[0], ca[1], ca[2], lerpf(ca[2], ca[3], grow), 9.0, Color(0.08, 0.05, 0.04, 0.9 * fade))


func draw_glow(ci: CanvasItem) -> void:
	var red := Color(1.0, 0.12, 0.1)
	# 붉은 가로 속도선 다발 (0 ~ 0.15)
	var sf := 1.0 - clampf((t - 0.08) / 0.12, 0.0, 1.0)
	if sf > 0.0:
		for sp: Array in _speed:
			var k := Fx.ease_out((t - float(sp[2])) / 0.08, 2.0)
			if k <= 0.0:
				continue
			var y := float(sp[0])
			var tail := Vector2(-40.0 * _flip, y)
			Fx.streak(ci, tail, tail.lerp(Vector2(4.0 * _flip, y * 0.5), k), 2.0, Color(red, 0.8 * sf))
	# 초승달의 흰 테 (가산)
	var times := [T_HIT1] + STABS
	for i in times.size():
		var age := t - float(times[i])
		if age < 0.0 or age > 0.3:
			continue
		var fade := 1.0 - age / 0.3
		var ca := _crescent_args(i)
		var grow := Fx.ease_out(age / 0.06, 2.0)
		_crescent(ci, ca[0], float(ca[1]) + 4.0, ca[2], lerpf(ca[2], ca[3], grow), 1.8, Color(1, 1, 1, 0.9 * fade))
	# 내리꽂기
	for i in STABS.size():
		var age := t - float(STABS[i])
		if age < 0.0 or age > 0.4:
			continue
		var p := age / 0.4
		var a := 1.0 - p
		var x := (2.0 - i * 3.0) * _flip
		var drop := Fx.ease_out(age / 0.05, 2.0)
		Fx.streak(ci, Vector2(x, -46), Vector2(x, lerpf(-46.0, 12.0, drop)), 5.0, Color(red, a))       # 수직 가시 광선
		Fx.streak(ci, Vector2(x, -40), Vector2(x, lerpf(-40.0, 10.0, drop)), 1.6, Color(1, 0.8, 0.75, a))
		draw_pool(ci, Vector2(x, 11), 16.0 + 6.0 * p, Color(1.0, 0.08, 0.08, 0.8 * a))                     # 핏빛 웅덩이
		Fx.streak(ci, Vector2(-24 * _flip, -6 + i * 2), Vector2(26 * _flip, -6 + i * 2), 2.2, Color(1.0, 0.6, 0.2, a * (1.0 - clampf(age / 0.12, 0.0, 1.0))))
		if i == 0 and p < 0.7:  # 초록 원형 섬광
			var q := p / 0.7
			Fx.glow(ci, Vector2(8 * _flip, -6), 20.0 * (1.0 - q * 0.4), Color(0.2, 0.9, 0.45, 0.6 * (1.0 - q)))
			for g: Array in _green:
				Fx.shard(ci, Vector2(8 * _flip, -6) + (g[0] as Vector2) * float(g[1]) * (0.6 + 0.5 * q), g[0], 3.0, Color(0.3, 1.0, 0.5, 0.8 * (1.0 - q)))


## 바닥의 납작한 빛 웅덩이.
func draw_pool(ci: CanvasItem, pos: Vector2, r: float, col: Color) -> void:
	ci.draw_set_transform(pos, 0.0, Vector2(1.0, 0.3))
	Fx.glow(ci, Vector2.ZERO, r, col)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
