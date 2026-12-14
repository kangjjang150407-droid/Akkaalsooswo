class_name SancreVfx
extends FxNode
## 라 샹그레 데 산초 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  단테 뒤로 검은 흙먼지가 뿜어지고, 노란 번개 테두리가 단테에서 적까지 휩쓸며 돌진한다
##  0.10  사슬 마디 같은 검붉은 랜스가 적을 꿰뚫는다 + 검은 집중선
##  0.16  검붉은 피 붓질 두 줄이 엇갈려 크게 휘고, 붉은 고리가 랜스를 감아 돈다
##  0.20  피가 튀고 색종이 조각이 흩날린다. 적에게서 핏빛 기운이 단테에게 돌아와 스며든다 (회복)

const T_HIT := 0.1

var target := Vector2.ZERO  ## 지역 좌표의 적 위치
var _dir := Vector2.RIGHT
var _bolt: Array = []      ## 번개 테두리 꺾임 [옆 오프셋]
var _focus: Array = []     ## 집중선 [각도, 안 반지름]
var _blood: Array = []     ## [방향, 거리, 크기]
var _confetti: Array = []  ## [방향, 속도, 색, 회전]
var _drops: Array = []     ## 되돌아오는 핏빛 [옆 오프셋, 지연]


static func spawn(parent: Node, from: Vector2, to: Vector2) -> SancreVfx:
	var v := SancreVfx.new()
	v.life = 1.15
	v.global_position = from
	v.target = to - from
	v.z_index = 7
	v._dir = v.target.normalized() if v.target.length() > 0.01 else Vector2.RIGHT
	for i in 9:
		v._bolt.append(randf_range(-8, 8))
	for i in 18:
		v._focus.append([TAU * i / 18.0 + randf_range(-0.08, 0.08), randf_range(26, 36)])
	for i in 16:
		v._blood.append([v._dir.rotated(randf_range(-1.4, 1.4)), randf_range(10, 44), randf_range(1.5, 4.0)])
	var cols := [Color(1.0, 0.3, 0.3), Color(0.35, 0.5, 1.0), Color(0.4, 0.9, 0.4), Color(1.0, 0.8, 0.2), Color(0.9, 0.5, 1.0)]
	for i in 16:
		v._confetti.append([Vector2.from_angle(randf() * TAU), randf_range(30, 80), cols[i % cols.size()], randf() * TAU])
	for i in 8:
		v._drops.append([randf_range(-12, 12), randf_range(0.0, 0.2)])
	parent.add_child(v)
	Sparks.burst(parent, to, Color(1.0, 0.2, 0.25), 18, 80.0, 220.0, 0.45, v._dir, 0.9, 1.5, Vector2(0, 120), 3.5)
	Shockwave.spawn(parent, to, 40.0, 0.014, 0.35)
	return v


func _draw_base() -> void:
	var side := _dir.orthogonal()
	# 검은 흙먼지 (돌진 반동, 단테 뒤쪽)
	var dp := clampf(t / 0.7, 0.0, 1.0)
	if dp < 1.0:
		for i in 6:
			var pos := -_dir * (6.0 + i * 7.0 * Fx.ease_out(dp)) + Vector2(0, 6.0 - i)
			draw_circle(pos, (5.0 + i * 0.8) * (0.6 + 0.6 * dp), Color(0.15, 0.13, 0.1, 0.45 * (1.0 - dp)))
	var k := t - T_HIT
	if k <= 0.0:
		return
	var f := 1.0 - clampf((k - 0.45) / 0.45, 0.0, 1.0)
	# 검은 집중선 (적 둘레)
	var ff := 1.0 - clampf(k / 0.35, 0.0, 1.0)
	if ff > 0.0:
		for fl: Array in _focus:
			var d := Vector2.from_angle(float(fl[0]))
			var r0 := float(fl[1])
			draw_line(target + d * r0, target + d * (r0 + 16.0), Color(0.05, 0.03, 0.03, 0.8 * ff), 1.2, true)
	# 사슬 마디 랜스 (검붉은 마름모가 이어진 창대)
	if f > 0.0:
		var tip := target + _dir * 14.0
		var n := int(tip.length() / 5.0)
		for i in n:
			var c := _dir * (i * 5.0 + 2.5)
			var col := Color(0.45, 0.06, 0.06, f) if i % 2 == 0 else Color(0.25, 0.04, 0.04, f)
			draw_colored_polygon(PackedVector2Array([c - _dir * 3.0, c + side * 1.8, c + _dir * 3.0, c - side * 1.8]), col)
		draw_colored_polygon(PackedVector2Array([tip + _dir * 6.0, tip + side * 2.6, tip - side * 2.6]), Color(0.75, 0.72, 0.7, f))
	# 엇갈린 피 붓질 두 줄 (크게 휘는 검붉은 띠)
	var sp := Fx.ease_out(clampf((k - 0.06) / 0.1, 0.0, 1.0), 2.0)
	var sf := 1.0 - clampf((k - 0.3) / 0.5, 0.0, 1.0)
	if sp > 0.0 and sf > 0.0:
		for s: float in [-1.0, 1.0]:
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			for i in 17:
				var u := float(i) / 16.0 * sp
				var along := lerpf(-40.0, 30.0, u)
				var off := s * (18.0 - u * 30.0) + sin(u * PI) * -10.0 * s
				pts.append(target + _dir * along + side * off)
				ws.append(sin(float(i) / 16.0 * PI) * 5.0 + 0.5)
				cs.append(Color(0.5, 0.03, 0.03, 0.9 * sf))
			Fx.ribbon(self, pts, ws, cs)
	# 피 튀김
	var bp := clampf((k - 0.06) / 0.6, 0.0, 1.0)
	if bp > 0.0 and bp < 1.0:
		for b: Array in _blood:
			var pos := target + (b[0] as Vector2) * float(b[1]) * Fx.ease_out(bp) + Vector2(0, 16.0 * bp * bp)
			draw_circle(pos, float(b[2]) * (1.0 - bp * 0.4), Color(0.55, 0.03, 0.03, 1.0 - bp))
	# 색종이 조각
	var cp := clampf(k / 0.9, 0.0, 1.0)
	if cp < 1.0:
		for c: Array in _confetti:
			var pos := target + (c[0] as Vector2) * float(c[1]) * Fx.ease_out(cp) + Vector2(0, 24.0 * cp * cp)
			var d := Vector2.from_angle(float(c[3]) + t * 9.0) * 1.6
			var col: Color = c[2]
			draw_line(pos - d, pos + d, Color(col, 1.0 - cp), 1.4)


func draw_glow(ci: CanvasItem) -> void:
	var side := _dir.orthogonal()
	# 노란 번개 테두리 (돌진)
	var bp := Fx.ease_out(clampf(t / T_HIT, 0.0, 1.0), 1.5)
	var bf := 1.0 - clampf((t - T_HIT) / 0.25, 0.0, 1.0)
	if bf > 0.0:
		var head := target * bp
		var prev := head + side * 14.0
		for i in _bolt.size():
			var u := float(i + 1) / _bolt.size()
			var p := head + side * lerpf(14.0, -14.0, u) - _dir * (6.0 * sin(u * PI)) + _dir * float(_bolt[i]) * 0.5
			Fx.streak(ci, prev, p, 3.0, Color(1.0, 0.95, 0.5, bf))
			prev = p
		Fx.streak(ci, Vector2.ZERO, head, 10.0, Color(1.0, 0.85, 0.3, 0.35 * bf))
	var k := t - T_HIT
	if k <= 0.0:
		return
	# 꿰뚫는 순간의 섬광
	var hf := 1.0 - clampf(k / 0.3, 0.0, 1.0)
	if hf > 0.0:
		Fx.glow(ci, target, 26.0, Color(1.0, 0.25, 0.2, 0.75 * hf))
		Fx.star(ci, target + _dir * 10.0, 22.0 * hf + 4.0, Color(1.0, 0.85, 0.6, 0.7 * hf))
		Fx.streak(ci, target - _dir * 20.0, target + _dir * 40.0, 4.0 * hf, Color(1.0, 0.4, 0.2, hf))
	# 랜스를 감아 도는 붉은 고리
	var rf := 1.0 - clampf((k - 0.06) / 0.5, 0.0, 1.0)
	if k > 0.06 and rf > 0.0:
		Fx.ring(ci, target - _dir * 8.0, 16.0 + 6.0 * (1.0 - rf), 1.6, Color(0.95, 0.12, 0.1, rf), 0.35, _dir.angle() + PI * 0.5, 36)
	# 적에게서 단테로 돌아오는 핏빛 (회복)
	for dr: Array in _drops:
		var p := clampf((k - 0.15 - float(dr[1])) / 0.4, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var pos := target.lerp(Vector2.ZERO, p * p) + side * float(dr[0]) * sin(p * PI)
		Fx.glow(ci, pos, 5.0, Color(1.0, 0.2, 0.3, 0.8 * (1.0 - p * 0.5)))
	var hp := clampf((k - 0.45) / 0.4, 0.0, 1.0)
	if hp > 0.0 and hp < 1.0:
		Fx.glow(ci, Vector2(0, 2), 22.0, Color(1.0, 0.3, 0.35, 0.5 * sin(hp * PI)))
