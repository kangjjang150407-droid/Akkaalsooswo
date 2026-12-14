class_name BranchVfx
extends FxNode
## 지식나무의 가지 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 머리 위에서 먹빛 고리가 한 바퀴 휘돈다 (가지 도끼를 머리 위로 돌림)
##  0.10  대상 쪽으로 돌진하는 금빛 불티 + 날리는 녹색 잎
##  0.22  크고 검은 초승달 베기 (먹빛 띠, 회색 테) + 끝에 붉은 섬광 줄기
##  0.24  핏자국 덩이가 흩뿌려졌다 사라짐 (정신력 0 미만 추가 피해면 더 크고 붉게)

const T_SLASH := 0.22

var from_local := Vector2.ZERO  ## 단테 위치 (이 노드 = 대상 기준)
var crit := false
var _dir := Vector2.RIGHT
var _leaves: Array = []  ## [시작 위치 비율, 옆 오프셋, 회전, 크기]
var _blood: Array = []   ## [방향, 거리, 크기]
var _fired := false


static func spawn(parent: Node, from: Vector2, target: Vector2, big: bool = false) -> BranchVfx:
	var v := BranchVfx.new()
	v.life = 1.1
	v.global_position = target
	v.z_index = 7
	v.crit = big
	v.from_local = from - target
	v._dir = (-v.from_local).normalized() if v.from_local.length() > 0.01 else Vector2.RIGHT
	for i in 8:
		v._leaves.append([randf(), randf_range(-16, 16), randf() * TAU, randf_range(2.0, 3.2)])
	for i in (18 if big else 11):
		v._blood.append([v._dir.rotated(randf_range(-1.2, 1.2)), randf_range(10, 46), randf_range(1.5, 4.0)])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	if not _fired and t >= T_SLASH:
		_fired = true
		var fx := get_parent()
		Sparks.burst(fx, global_position, Color(1.0, 0.75, 0.3), 14, 60.0, 180.0, 0.45, _dir, 0.8, 1.2, Vector2(0, 60), 3.0)
		Sparks.burst(fx, global_position, Color(0.75, 0.06, 0.05), 16 if crit else 9, 40.0, 150.0, 0.6, _dir, 1.0, 1.6, Vector2(0, 140), 2.5)
		if crit:
			Shockwave.spawn(fx, global_position, 54.0, 0.016, 0.4)


## 초승달 베기 위의 점 (u: 0~1). 대상 위로 크게 휘는 호
func _slash_point(u: float) -> Vector2:
	var a := lerpf(-PI * 0.85, PI * 0.2, u)
	var ax := _dir
	var ay := _dir.orthogonal()
	var local := Vector2(cos(a) * 30.0, sin(a) * 16.0)
	return ax * local.x + ay * local.y * (1.0 if _dir.x >= 0.0 else -1.0)


func _draw_base() -> void:
	# 머리 위 먹빛 회전 고리 (단테 쪽)
	var sp := clampf(t / 0.2, 0.0, 1.0)
	var sf := 1.0 - clampf((t - 0.15) / 0.25, 0.0, 1.0)
	if sf > 0.0:
		var c := from_local + Vector2(0, -18)
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 21:
			var u := float(i) / 20.0
			var a := -PI * 0.5 + u * TAU * sp
			pts.append(c + Vector2(cos(a) * 22.0, sin(a) * 6.0))
			ws.append(4.0 * u + 0.5)
			cs.append(Color(0.2, 0.18, 0.15, 0.75 * sf * u))
		Fx.ribbon(self, pts, ws, cs)
	# 핏자국 덩이
	var k := t - T_SLASH
	if k > 0.0:
		var p := clampf(k / 0.7, 0.0, 1.0)
		var e := Fx.ease_out(clampf(k / 0.12, 0.0, 1.0), 3.0)
		var a := 1.0 - clampf((k - 0.4) / 0.45, 0.0, 1.0)
		for b: Array in _blood:
			var pos := (b[0] as Vector2) * float(b[1]) * e + Vector2(0, 6.0 * p)
			var sz := float(b[2]) * (1.3 if crit else 1.0)
			draw_circle(pos, sz, Color(0.55, 0.04, 0.04, 0.9 * a))
			draw_circle(pos + (b[0] as Vector2) * sz * 0.9, sz * 0.5, Color(0.55, 0.04, 0.04, 0.9 * a))
	# 검은 초승달 베기
	var s := Fx.ease_out(clampf((t - T_SLASH + 0.05) / 0.08, 0.0, 1.0), 2.0)
	var fa := 1.0 - clampf((t - T_SLASH - 0.15) / 0.5, 0.0, 1.0)
	if s > 0.0 and fa > 0.0:
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		var ws2 := PackedFloat32Array()
		var cs2 := PackedColorArray()
		for i in 25:
			var u := float(i) / 24.0
			pts.append(_slash_point(u * s))
			var w := sin(u * PI) * (13.0 if crit else 10.0) + 0.5
			ws.append(w)
			cs.append(Color(0.12, 0.1, 0.09, 0.92 * fa))
			ws2.append(w + 3.0)
			cs2.append(Color(0.78, 0.76, 0.7, 0.85 * fa))
		Fx.ribbon(self, pts, ws2, cs2)
		Fx.ribbon(self, pts, ws, cs)


func draw_glow(ci: CanvasItem) -> void:
	# 돌진하는 금빛 불티 줄기 + 녹색 잎
	var dp := clampf((t - 0.08) / 0.16, 0.0, 1.0)
	var df := 1.0 - clampf((t - 0.25) / 0.35, 0.0, 1.0)
	if dp > 0.0 and df > 0.0:
		var side := _dir.orthogonal()
		for i in 5:
			var off := side * (float(i) - 2.0) * 5.0
			var a := from_local.lerp(Vector2.ZERO, dp * 0.6) + off
			var b := from_local.lerp(Vector2.ZERO, dp) + off
			Fx.streak(ci, a, b, 1.4, Color(1.0, 0.8, 0.35, 0.7 * df))
		for lf: Array in _leaves:
			var pos := from_local.lerp(Vector2.ZERO, float(lf[0]) * dp) + side * float(lf[1]) + Vector2(0, 10.0 * t)
			var rot := float(lf[2]) + t * 6.0
			var d := Vector2.from_angle(rot) * float(lf[3])
			Fx.tri(ci, pos - d, pos + d.orthogonal() * 0.5, pos + d, Color(0.4, 0.75, 0.35, df), Color(0.6, 0.9, 0.45, df), Color(0.4, 0.75, 0.35, df))
	var k := t - T_SLASH
	if k <= 0.0:
		return
	# 베기 바깥 테의 옅은 금빛 (어두운 바닥에서도 보이게)
	var gf := 1.0 - clampf((k - 0.1) / 0.45, 0.0, 1.0)
	if gf > 0.0:
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for i in 25:
			var u := float(i) / 24.0
			pts.append(_slash_point(u) * 1.12)
			ws.append(sin(u * PI) * 3.0 + 0.3)
			cs.append(Color(1.0, 0.85, 0.55, 0.55 * gf))
		Fx.ribbon(ci, pts, ws, cs)
	# 베기 끝의 붉은 섬광 줄기 + 적중 빛
	var f := 1.0 - clampf(k / 0.4, 0.0, 1.0)
	if f > 0.0:
		var end := _slash_point(1.0)
		var red := Color(1.0, 0.15, 0.1, 0.9 * f) if crit else Color(0.9, 0.2, 0.12, 0.6 * f)
		Fx.streak(ci, end - _dir * 6.0, end + _dir * (30.0 if crit else 20.0), 5.0 * f + 1.0, red)
		Fx.streak(ci, Vector2.ZERO - _dir * 4.0, _dir * 26.0, 2.5, Color(1.0, 0.65, 0.3, 0.8 * f))
		Fx.glow(ci, Vector2.ZERO, (28.0 if crit else 18.0), Color(0.9, 0.15, 0.1, 0.6 * f) if crit else Color(1.0, 0.6, 0.3, 0.45 * f))
