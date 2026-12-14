class_name SuddenlyVfx
extends FxNode
## 어느날 갑자기 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 둘레로 검은 집중선이 모였다 흩어진다 + 붉은 기운
##  0.10  변해 버린 마디진 갈색 팔이 대상까지 길게 뻗는다 (거친 테두리, 마디마다 가시)
##        팔을 따라 붉은·녹색·흰 속도선이 휩쓸고 지나간다
##  0.18  대상에서 걸린 디버프 색으로 터짐 + 붉은 피 + 녹색 체액 방울
##  0.45  팔이 다시 오그라들며 사라진다

const T_HIT := 0.18

var from_local := Vector2.ZERO
var tint := Color(1, 0.3, 0.2)
var _dir := Vector2.RIGHT
var _lines: Array = []  ## 집중선 [각도, 안쪽 반지름]
var _speed: Array = []  ## 속도선 [옆 오프셋, 색 종류, 지연]
var _drops: Array = []  ## [방향, 속도, 크기, 녹색?]
var _fired := false


static func spawn(parent: Node, from: Vector2, target: Vector2, debuff_col: Color) -> SuddenlyVfx:
	var v := SuddenlyVfx.new()
	v.life = 1.0
	v.global_position = target
	v.z_index = 7
	v.tint = debuff_col
	v.from_local = from - target
	v._dir = (-v.from_local).normalized() if v.from_local.length() > 0.01 else Vector2.RIGHT
	for i in 16:
		v._lines.append([TAU * i / 16.0 + randf_range(-0.1, 0.1), randf_range(22, 34)])
	for i in 9:
		v._speed.append([randf_range(-14, 14), i % 3, randf_range(0.0, 0.08)])
	for i in 14:
		v._drops.append([v._dir.rotated(randf_range(-1.3, 1.3)), randf_range(30, 80), randf_range(1.5, 3.0), i % 3 == 0])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	if not _fired and t >= T_HIT:
		_fired = true
		var fx := get_parent()
		Sparks.burst(fx, global_position, tint, 22, 60.0, 220.0, 0.55, _dir, 1.2, 1.5, Vector2(0, 80), 3.0)
		Sparks.burst(fx, global_position, Color(0.85, 0.1, 0.08), 10, 40.0, 140.0, 0.55, _dir, 1.0, 1.5, Vector2(0, 140), 2.5)
		Shockwave.spawn(fx, global_position, 52.0, 0.016, 0.4)


## 팔이 뻗은 정도 (0~1)
func _reach() -> float:
	if t < 0.1:
		return 0.0
	if t < T_HIT:
		return Fx.ease_out((t - 0.1) / (T_HIT - 0.1), 2.0)
	if t < 0.45:
		return 1.0
	return 1.0 - clampf((t - 0.45) / 0.2, 0.0, 1.0)


func _draw_base() -> void:
	# 검은 집중선 (단테 둘레)
	var lf := 1.0 - clampf(t / 0.3, 0.0, 1.0)
	if lf > 0.0:
		var c := from_local
		for ln: Array in _lines:
			var d := Vector2.from_angle(float(ln[0]))
			var r0 := float(ln[1]) * (1.0 + (1.0 - lf) * 0.4)
			draw_line(c + d * r0, c + d * (r0 + 14.0), Color(0.05, 0.03, 0.03, 0.8 * lf), 1.2, true)
	# 마디진 팔
	var rc := _reach()
	if rc > 0.0:
		var start := from_local + _dir * 6.0
		var end := from_local.lerp(Vector2.ZERO, rc)
		var side := _dir.orthogonal()
		var seg := 9
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		var ws2 := PackedFloat32Array()
		var cs2 := PackedColorArray()
		for i in seg + 1:
			var u := float(i) / seg
			var wob := sin(u * 22.0 + t * 30.0) * 1.2
			pts.append(start.lerp(end, u) + side * wob)
			var w := lerpf(7.5, 5.0, u) + (1.5 if i % 2 == 0 else 0.0)
			ws.append(w)
			cs.append(Color(0.36, 0.22, 0.14, 0.95))
			ws2.append(w + 2.2)
			cs2.append(Color(0.06, 0.04, 0.03, 0.95))
		Fx.ribbon(self, pts, ws2, cs2)
		Fx.ribbon(self, pts, ws, cs)
		# 마디의 가시
		for i in range(1, seg):
			var p := pts[i]
			var sgn := 1.0 if i % 2 == 0 else -1.0
			draw_line(p + side * sgn * 3.0, p + side * sgn * 6.5 - _dir * 2.0, Color(0.12, 0.08, 0.06), 1.0, true)
		# 끝의 갈고리 손
		draw_line(end, end + _dir * 5.0 + side * 4.0, Color(0.2, 0.13, 0.08), 1.6, true)
		draw_line(end, end + _dir * 5.0 - side * 4.0, Color(0.2, 0.13, 0.08), 1.6, true)
	# 피 + 녹색 체액 방울
	var k := t - T_HIT
	if k > 0.0:
		var p := clampf(k / 0.6, 0.0, 1.0)
		for dr: Array in _drops:
			var pos := (dr[0] as Vector2) * float(dr[1]) * Fx.ease_out(p) + Vector2(0, 30.0 * p * p)
			var col := Color(0.35, 0.8, 0.3, 1.0 - p) if bool(dr[3]) else Color(0.6, 0.05, 0.04, 1.0 - p)
			draw_circle(pos, float(dr[2]) * (1.0 - p * 0.4), col)


func draw_glow(ci: CanvasItem) -> void:
	var lf := 1.0 - clampf(t / 0.3, 0.0, 1.0)
	if lf > 0.0:
		Fx.glow(ci, from_local, 26.0, Color(0.85, 0.12, 0.08, 0.5 * lf))
	# 팔을 따라 휩쓰는 속도선 (붉은·녹색·흰)
	var sp := clampf((t - 0.08) / 0.2, 0.0, 1.0)
	var sf := 1.0 - clampf((t - 0.22) / 0.3, 0.0, 1.0)
	if sp > 0.0 and sf > 0.0:
		var side := _dir.orthogonal()
		var cols := [Color(1.0, 0.25, 0.2), Color(0.45, 0.95, 0.5), Color(1.0, 0.95, 0.9)]
		for s: Array in _speed:
			var q := clampf(sp - float(s[2]), 0.0, 1.0)
			var off := side * float(s[0])
			var a := from_local.lerp(Vector2.ZERO, q * 0.5) + off
			var b := from_local.lerp(Vector2.ZERO, q) + off
			var c: Color = cols[int(s[1])]
			Fx.streak(ci, a, b, 2.2, Color(c, 0.75 * sf))
	# 적중: 디버프 색 터짐
	var k := t - T_HIT
	if k > 0.0:
		var f := 1.0 - clampf(k / 0.45, 0.0, 1.0)
		var e := Fx.ease_out(clampf(k / 0.12, 0.0, 1.0), 3.0)
		Fx.glow(ci, Vector2.ZERO, 30.0 * e + 6.0, Color(tint, 0.55 * f))
		Fx.glow(ci, Vector2.ZERO, 10.0, Color(1.0, 0.95, 0.85, 0.5 * f))
		Fx.star(ci, Vector2.ZERO, 20.0 * f + 4.0, Color(1.0, 0.9, 0.8, 0.45 * f))
		Fx.ring(ci, Vector2.ZERO, 10.0 + 18.0 * e, 2.0 * f + 0.5, Color(tint, f), 1.0, 0.0, 36)
