class_name FaustChanceVfx
extends FxNode
## 기회 노리기 연출 (살아남은 로보토미 직원 파우스트 인격 카드, 고퀄리티). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  보랏빛 잔상 + 보라 연기, 붉게 빛나는 칼날 궤적
##  0.25  꿰뚫고 지나감: 넓은 붉은 가로 번짐 + 검은 속도선 + 핏조각
##  0.48  마무리: 아래에서 위로 크게 쓸어 올리는 분홍빛 붉은 초승달 + 주황 불티

const T_HIT1 := 0.06
const T_DASH := 0.25
const T_FIN := 0.48
const PINK := Color(1.0, 0.3, 0.38)
var facing := Vector2.RIGHT
var _flip := 1.0
var _smoke: Array = []
var _shards: Array = []
var _lines: Array = []
var _fired := 0


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> FaustChanceVfx:
	var v := FaustChanceVfx.new()
	v.life = 1.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 8:
		v._smoke.append([Vector2(randf_range(-50, -12) * v._flip, randf_range(-14, 4)), randf_range(5, 9), randf_range(0.0, 0.2)])
	for i in 12:
		v._shards.append([Vector2.from_angle(randf() * TAU), randf_range(10, 22), randf_range(3.0, 6.0)])
	for i in 10:
		v._lines.append([randf_range(-10, 8), randf_range(30, 60), randf_range(-10, 30)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_fa_lobotomy", "strike"), at, v.facing, Color(0.6, 0.45, 1.0, 0.5))
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
	if _fired == 1 and t >= T_DASH:
		_fired = 2
		Sparks.burst(fx, global_position + facing * 20.0, Color(1.0, 0.15, 0.2), 12, 80.0, 200.0, 0.4, facing, 0.5, 1.2, Vector2(0, 160), 3.0)
	if _fired == 2 and t >= T_FIN:
		_fired = 3
		Shockwave.spawn(fx, global_position, 46.0, 0.016, 0.4)
		Sparks.burst(fx, global_position, Color(1.0, 0.55, 0.2), 12, 60.0, 180.0, 0.45, Vector2.UP, 1.0, 1.1, Vector2(0, 90), 3.0)


func _draw_base() -> void:
	for sm: Array in _smoke:  # 보라 연기
		var p := clampf((t - float(sm[2])) / 0.7, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var r := float(sm[1]) * (0.7 + 0.8 * p)
		draw_texture_rect(Fx.glow_tex(), Rect2((sm[0] as Vector2) + Vector2(0, -5.0 * p) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(0.35, 0.25, 0.6, 0.5 * (1.0 - p)))
	var d := t - T_DASH  # 검은 속도선
	if d > 0.0 and d < 0.3:
		var a := 1.0 - d / 0.3
		for ln: Array in _lines:
			var x0 := float(ln[2]) * _flip
			Fx.streak(self, Vector2(x0 - float(ln[1]) * _flip, float(ln[0])), Vector2(x0, float(ln[0])), 1.4, Color(0.03, 0.02, 0.03, 0.85 * a))


func draw_glow(ci: CanvasItem) -> void:
	# 붉게 빛나는 칼날 궤적 (처음 0.2초)
	var bf := 1.0 - clampf(t / 0.2, 0.0, 1.0)
	if bf > 0.0:
		Fx.streak(ci, Vector2(-30 * _flip, -2), Vector2(6 * _flip, -6), 4.0, Color(PINK, bf))
		Fx.streak(ci, Vector2(-26 * _flip, -2), Vector2(4 * _flip, -6), 1.2, Color(1, 0.85, 0.85, bf))
	# 꿰뚫음: 넓은 붉은 가로 번짐
	var d := t - T_DASH
	if d > 0.0 and d < 0.3:
		var p := d / 0.3
		var k := Fx.ease_out(p * 2.0, 2.0)
		var a := 1.0 - p
		Fx.streak(ci, Vector2(-20 * _flip, -2), Vector2(lerpf(-20.0, 50.0, k) * _flip, -2), 16.0, Color(PINK, 0.7 * a))
		Fx.streak(ci, Vector2(-10 * _flip, -2), Vector2(lerpf(-10.0, 44.0, k) * _flip, -2), 4.0, Color(1, 0.8, 0.8, a))
	# 마무리: 아래에서 위로 쓸어 올리는 분홍빛 초승달
	var f := t - T_FIN
	if f > 0.0 and f < 0.45:
		var p := f / 0.45
		var sw := Fx.ease_out(p * 2.2, 2.0)
		var fade := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		var ws2 := PackedFloat32Array()
		var cs2 := PackedColorArray()
		for k in 21:
			var u := float(k) / 20.0 * sw
			var ang := PI * 0.85 - PI * 1.05 * u
			pts.append(Vector2(cos(ang) * 34.0 * _flip, sin(ang) * 14.0 + 2.0))
			var head := float(k) / 20.0
			ws.append(16.0 * pow(head, 0.7) * (1.0 - pow(head, 6.0)) + 1.0)
			cs.append(Color(PINK, fade * (0.3 + 0.7 * head)))
			ws2.append(3.0 * pow(head, 0.7))
			cs2.append(Color(1, 0.8, 0.82, fade * head))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.ribbon(ci, pts, ws2, cs2)
		Fx.glow(ci, pts[20], 12.0, Color(PINK, fade))
