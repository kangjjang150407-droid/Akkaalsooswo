class_name DimensionRipperVfx
extends FxNode
## E.G.O 차원찢개 (홍루) 연출. 사용자 제공 각성 영상의 흐름을 참고해 절차적으로 새로 그린 게임 오리지널 연출
## (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  땅을 긁으며 끌려오는 보라 톱날 빛 (시전자 → 대상)
##  0.15  대상 앞에 검은 차원 틈이 찢어져 열린다: 분홍 테두리 + 파랑·분홍 전기가 둘레를 휘감음 (화면 보라)
##  0.42  톱날로 크게 올려 베어 세로로 솟는 보라 결정 베기 벽 (검고 들쭉날쭉한 테두리, 안에서 흰 빛이 일렁임)
##  0.95  검은 구체가 분홍 꼬리를 끌며 대각선으로 날아들어 벽을 꿰뚫는다
##  1.20  화면이 하얗게 번쩍 → 대각선 보라 빛줄기 + 붉은 번개 + 마지막 보라 결정 초승달, 결정 조각이 흩어짐

const VIOLET := Color(0.62, 0.3, 1.0)
const PINK := Color(1.0, 0.3, 0.9)
const BLUE := Color(0.3, 0.45, 1.0)
const RED := Color(1.0, 0.15, 0.2)
const WHITE := Color(1.0, 0.96, 1.0)
const T_RIFT := 0.15
const T_WALL := 0.42
const T_ORB := 0.95
const T_FLASH := 1.2
var facing := Vector2.RIGHT
var caster := Vector2.ZERO  ## 대상 기준 시전자 위치
var _wall_l: PackedVector2Array  ## 결정 벽 왼쪽 들쭉날쭉한 가장자리 (위→아래)
var _wall_r: PackedVector2Array
var _shards: Array = []  ## [각도, 속도, 크기, 회전, 시작]
var _sparks: Array = []  ## [각도, 속도, 길이, 시작]
var _bolt_seed := 0
var _fired := {}


static func spawn(parent: Node, from: Vector2, at: Vector2, dir: Vector2) -> DimensionRipperVfx:
	var v := DimensionRipperVfx.new()
	v.life = 2.0
	v.global_position = at + Vector2(0, -6)
	v.caster = from - at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	# 결정 벽: 아래에서 위로 휘며 솟는 낫 모양. 가장자리를 들쭉날쭉하게
	var n := 14
	for i in n + 1:
		var f := float(i) / n
		var y := lerpf(-70.0, 18.0, f)
		var bend := sin(f * PI * 0.9) * 16.0 - 8.0
		var w := 3.0 + 10.0 * sin(PI * minf(1.0, f * 1.15))
		_wall_l.append(Vector2(bend - w - randf_range(0.0, 4.0), y))
		_wall_r.append(Vector2(bend + w * 0.5 + randf_range(0.0, 4.0), y))
	for i in 20:
		_shards.append([randf() * TAU, randf_range(30.0, 100.0), randf_range(2.0, 4.5), randf_range(-10.0, 10.0), T_WALL if i < 8 else T_FLASH])
	for i in 50:
		var st := T_RIFT if i < 14 else (T_WALL if i < 28 else T_FLASH)
		_sparks.append([randf() * TAU, randf_range(30.0, 100.0), randf_range(2.0, 6.0), st])


func _fx(p: Vector2) -> Vector2:
	## 바라보는 방향에 맞게 가로를 뒤집는다
	return Vector2(p.x * (1.0 if facing.x >= 0.0 else -1.0), p.y)


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	_bolt_seed = int(t * 30.0)
	if t >= T_RIFT and not _fired.has("rift"):
		_fired["rift"] = true
		_shake(3.0)
		Gfx.flash(get_parent(), global_position, PINK, 1.4, 1.6, 0.25)
	if t >= T_WALL and not _fired.has("wall"):
		_fired["wall"] = true
		_shake(5.0)
		Gfx.flash(get_parent(), global_position + Vector2(0, -20), VIOLET, 1.8, 2.0, 0.3)
		Fx.ghosts(get_parent(), SinnerArt.strike_frames("hong_lu").get_frame_texture("strike", 0), global_position + caster * 0.4, facing, Color(0.6, 0.25, 1.0, 0.8), 3, 9.0)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position, 44.0, 0.02, 0.35)
	if t >= T_FLASH and not _fired.has("flash"):
		_fired["flash"] = true
		_shake(7.0)
		Gfx.flash(get_parent(), global_position, WHITE, 2.6, 2.8, 0.4)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position, 66.0, 0.03, 0.45)


func _bolt(ci: CanvasItem, a: Vector2, b: Vector2, jag: float, col: Color, alpha: float, salt: int, w: float = 2.4) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _bolt_seed * 811 + salt * 97
	var d := b - a
	var perp := Vector2(-d.y, d.x).normalized()
	var prev := a
	for i in range(1, 8):
		var p := b if i == 7 else a + d * (i / 7.0) + perp * rng.randf_range(-jag, jag)
		Fx.streak(ci, prev, p, w, Color(col, 0.65 * alpha))
		Fx.streak(ci, prev, p, 0.9, Color(WHITE, alpha))
		prev = p


func _wall_alpha() -> float:
	var q := (t - T_WALL)
	if q <= 0.0:
		return 0.0
	return minf(1.0, q / 0.08) * (1.0 - clampf((t - T_FLASH) / 0.12, 0.0, 1.0))


func _wall_poly(grow: float, inset: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var shown := int(ceil((_wall_l.size() - 1) * grow))
	var start := _wall_l.size() - 1 - shown  # 아래에서 위로 솟는다
	for i in range(start, _wall_l.size()):
		var m := (_wall_l[i] + _wall_r[i]) * 0.5
		pts.append(_fx(_wall_l[i].lerp(m, inset)) + Vector2(_fx(Vector2(10, 0)).x, 0))
	for i in range(_wall_r.size() - 1, start - 1, -1):
		var m := (_wall_l[i] + _wall_r[i]) * 0.5
		pts.append(_fx(_wall_r[i].lerp(m, inset)) + Vector2(_fx(Vector2(10, 0)).x, 0))
	return pts


func _draw_base() -> void:
	# 화면 보라빛 (차원 틈이 열린 동안)
	var vq := clampf((t - T_RIFT) / 0.2, 0.0, 1.0) * (1.0 - clampf((t - T_FLASH - 0.3) / 0.4, 0.0, 1.0))
	if vq > 0.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.18, 0.05, 0.35, 0.3 * vq))
	# 검은 차원 틈 (납작한 검은 타원, 열렸다가 닫힘)
	var rq := (t - T_RIFT) / 0.9
	if rq > 0.0 and rq < 1.0:
		var open := sin(PI * minf(1.0, rq * 1.2)) if rq < 0.8 else (1.0 - rq) / 0.2 * 0.95
		var c := _fx(Vector2(-6, 8))
		Fx.ellipse(self, c, 34.0 * open, Color(0.03, 0.0, 0.07, 0.95), 0.32)
		Fx.ellipse(self, c, 22.0 * open, Color(0.0, 0.0, 0.0, 1.0), 0.3)
	# 결정 벽의 검고 들쭉날쭉한 테두리 (일반 블렌드)
	var wa := _wall_alpha()
	if wa > 0.0:
		var grow := Fx.ease_out(minf(1.0, (t - T_WALL) / 0.15))
		var poly := _wall_poly(grow, 0.0)
		if poly.size() >= 3:
			draw_colored_polygon(poly, Color(0.05, 0.0, 0.1, 0.9 * wa))
	# 화면 흰 번쩍
	var fq := (t - T_FLASH) / 0.3
	if fq > 0.0 and fq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(1.0, 0.92, 1.0, 0.6 * (1.0 - fq)))
	# 결정 조각 (검은 테두리)
	for s: Array in _shards:
		var q := (t - float(s[4])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var p := d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 70.0 * q * q) - Vector2(0, 20)
		var r := float(s[2])
		var rot := float(s[3]) * q
		var poly := PackedVector2Array([p + Vector2(0, -r * 1.6).rotated(rot), p + Vector2(r, 0).rotated(rot), p + Vector2(0, r * 1.6).rotated(rot), p + Vector2(-r, 0).rotated(rot)])
		draw_colored_polygon(poly, Color(0.08, 0.0, 0.15, 1.0 - q))


func draw_glow(ci: CanvasItem) -> void:
	# 땅을 긁으며 끌려오는 톱날 빛
	var dq := t / 0.25
	if dq < 1.4:
		var a := clampf(1.4 - dq, 0.0, 1.0)
		var tip := caster.lerp(Vector2(0, 8), minf(1.0, dq)) + Vector2(0, 8)
		Fx.streak(ci, caster + Vector2(0, 10), tip, 6.0 * a, Color(VIOLET, 0.6 * a))
		Fx.streak(ci, caster + Vector2(0, 10), tip, 2.0 * a, Color(PINK, a))
		for k in 4:
			Fx.streak(ci, tip, tip + Vector2(randf_range(-8, 8), randf_range(-10, -2)), 1.0, Color(PINK, a))
	# 차원 틈 테두리 + 둘레를 휘감는 파랑·분홍 전기
	var rq := (t - T_RIFT) / 0.9
	if rq > 0.0 and rq < 1.0:
		var open := sin(PI * minf(1.0, rq * 1.2)) if rq < 0.8 else (1.0 - rq) / 0.2 * 0.95
		var c := _fx(Vector2(-6, 8))
		Fx.ring(ci, c, 34.0 * open, 3.0, Color(PINK, 0.95), 0.32)
		Fx.ring(ci, c, 37.0 * open, 1.5, Color(VIOLET, 0.8), 0.32)
		for k in 5:
			var a0 := t * 6.0 + k * TAU / 5.0
			var p0 := c + Vector2(cos(a0) * 40.0, sin(a0) * 13.0) * open
			var p1 := c + Vector2(cos(a0 + 0.9) * 52.0, sin(a0 + 0.9) * 17.0) * open
			_bolt(ci, p0, p1, 4.0, BLUE if k % 2 == 0 else PINK, open, k)
	# 보라 결정 벽 (안에서 일렁이는 흰 빛)
	var wa := _wall_alpha()
	if wa > 0.0:
		var grow := Fx.ease_out(minf(1.0, (t - T_WALL) / 0.15))
		var inner := _wall_poly(grow, 0.3)
		if inner.size() >= 3:
			ci.draw_colored_polygon(inner, Color(VIOLET, 0.85 * wa))
		var core := _wall_poly(grow, 0.7)
		if core.size() >= 3:
			ci.draw_colored_polygon(core, Color(PINK.lerp(WHITE, 0.3), 0.7 * wa))
		for k in 6:  # 일렁이는 흰 빛 조각
			var f := fmod(t * 1.5 + k * 0.17, 1.0)
			var i := int(f * (_wall_l.size() - 1))
			var m := _fx((_wall_l[i] + _wall_r[i]) * 0.5) + Vector2(_fx(Vector2(10, 0)).x, 0)
			Fx.glow(ci, m, 5.0, Color(WHITE, 0.8 * wa))
		Fx.glow(ci, _fx(Vector2(8, -20)), 40.0 * grow, Color(VIOLET, 0.35 * wa))
	# 검은 구체 + 분홍 꼬리 (대각선으로 날아듦)
	var oq := (t - T_ORB) / 0.25
	if oq > 0.0 and oq < 1.3:
		var a := clampf(1.3 - oq, 0.0, 1.0)
		var from := _fx(Vector2(-90, 50))
		var to := _fx(Vector2(10, -24))
		var p := from.lerp(to, Fx.ease_out(minf(1.0, oq)))
		Fx.streak(ci, from, p, 10.0 * a, Color(PINK, 0.5 * a))
		Fx.streak(ci, from.lerp(p, 0.4), p, 3.0 * a, Color(WHITE, a))
		for k in 5:
			var off := Vector2(0, (k - 2) * 3.0)
			Fx.streak(ci, from.lerp(p, 0.2 + k * 0.1) + off, p + off, 1.0, Color(BLUE.lerp(PINK, k / 4.0), a))
		Fx.glow(ci, p, 14.0, Color(PINK, a))
		ci.draw_circle(p, 6.0, Color(0.05, 0.0, 0.1, a))
		Fx.ring(ci, p, 7.0, 1.5, Color(PINK, a), 1.0)
	# 번쩍임 뒤: 대각선 보라 빛줄기 + 붉은 번개 + 마지막 결정 초승달
	var zq := (t - T_FLASH) / 0.65
	if zq > 0.0 and zq < 1.0:
		var a := 1.0 - zq
		var g := Fx.ease_out(minf(1.0, zq * 4.0))
		var p0 := _fx(Vector2(-60, 70))
		var p1 := _fx(Vector2(60, -90))
		Fx.streak(ci, p0, p0.lerp(p1, g), 9.0 * a, Color(VIOLET, 0.7 * a))
		Fx.streak(ci, p0, p0.lerp(p1, g), 2.5 * a, Color(WHITE, a))
		_bolt(ci, _fx(Vector2(-90, -10)), _fx(Vector2(40, -30)), 10.0, RED, a, 40, 3.5)
		_bolt(ci, _fx(Vector2(-70, 10)), _fx(Vector2(10, -6)), 7.0, RED, a * 0.8, 41)
		var pts := Fx.arc_points(_fx(Vector2(-20, -10)), 46.0, -1.3, -1.3 + 1.9 * g, 20)
		if facing.x < 0.0:
			pts = Fx.arc_points(_fx(Vector2(-20, -10)), 46.0, PI + 1.3, PI + 1.3 - 1.9 * g, 20)
		var widths := PackedFloat32Array()
		var cols := PackedColorArray()
		for i in pts.size():
			var f := float(i) / maxf(1.0, pts.size() - 1)
			widths.append(9.0 * sin(PI * f) * a + 0.5)
			cols.append(Color(PINK.lerp(VIOLET, f), a))
		Fx.ribbon(ci, pts, widths, cols)
		Fx.glow(ci, Vector2.ZERO, 50.0 * g, Color(VIOLET, 0.5 * a))
	# 결정 조각의 빛 + 불티
	for s: Array in _shards:
		var q := (t - float(s[4])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var p := d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 70.0 * q * q) - Vector2(0, 20)
		Fx.glow(ci, p, float(s[2]) * 1.3, Color(VIOLET.lerp(PINK, 0.5), 0.8 * (1.0 - q)))
	for s: Array in _sparks:
		var q := (t - float(s[3])) / 0.6
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(s[0]))
		var p := d * float(s[1]) * Fx.ease_out(q) + Vector2(0, 40.0 * q * q)
		var col := BLUE if float(s[3]) == T_RIFT else (VIOLET if float(s[3]) == T_WALL else PINK)
		Fx.streak(ci, p, p - d * float(s[2]), 1.3, Color(col.lerp(WHITE, 0.4 * (1.0 - q)), 1.0 - q))
