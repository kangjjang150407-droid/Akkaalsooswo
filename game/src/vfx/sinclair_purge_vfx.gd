class_name SinclairPurgeVfx
extends FxNode
## 자멸적 정화 연출 (쥐어들 자 싱클레어 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  붉은 잔상을 끌며 돌진, 바닥을 긁는 불꽃 줄기
##  0.18  불꽃 베기: 낮게 휘어 감는 주황 불꽃 호 + 앞에서 터지는 불꽃
##  0.38  폭발: 주황·노랑 별 모양 폭발 + 핏빛 파편
##  0.55  큰 불꽃 초승달 휘두르기 + 붉은 피 꽃 폭발
##  0.80  마무리: 아래에서 위로 올려 베는 불꽃 초승달 + 회색 바람 고리 + 금빛 세로 섬광, 불티

const T_SLASH := 0.18
const T_BOOM := 0.38
const T_ARC := 0.55
const T_FIN := 0.80
const FIRE := Color(1.0, 0.5, 0.12)
const FIRE_HI := Color(1.0, 0.85, 0.45)
const BLOOD := Color(0.75, 0.06, 0.08)
var facing := Vector2.RIGHT
var _flip := 1.0
var _embers: Array = []
var _petals: Array = []
var _fired := 0


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> SinclairPurgeVfx:
	var v := SinclairPurgeVfx.new()
	v.life = 1.3
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 18:
		v._embers.append([Vector2(randf_range(-40, 40), randf_range(-30, 6)), Vector2(randf_range(-20, 20), randf_range(-60, -20)), randf_range(0.5, 1.1), randf_range(1.0, 2.2)])
	for i in 14:
		v._petals.append([Vector2.from_angle(randf() * TAU), randf_range(10, 26), randf_range(2.0, 4.5)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_si_grip", "strike"), at, v.facing, Color(1.0, 0.35, 0.35, 0.55))
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	var front := global_position + Vector2(facing.x * 26.0, 0)
	if _fired == 0 and t >= T_SLASH:
		_fired = 1
		Sparks.burst(fx, front, FIRE, 10, 60.0, 160.0, 0.35, facing, 0.6, 1.2, Vector2(0, 80), 3.0)
	if _fired == 1 and t >= T_BOOM:
		_fired = 2
		Gfx.flash(fx, front, FIRE, 1.2, 1.1, 0.3)
		Sparks.burst(fx, front, FIRE_HI, 16, 80.0, 220.0, 0.4, Vector2.UP, PI, 1.3, Vector2(0, 120), 3.0)
		Sparks.burst(fx, front, BLOOD, 10, 50.0, 140.0, 0.45, facing, 1.0, 1.4, Vector2(0, 200), 2.5)
	if _fired == 2 and t >= T_ARC:
		_fired = 3
		Shockwave.spawn(fx, front, 40.0, 0.014, 0.35)
	if _fired == 3 and t >= T_FIN:
		_fired = 4
		Shockwave.spawn(fx, global_position, 52.0, 0.018, 0.4)
		Sparks.burst(fx, global_position, FIRE, 16, 60.0, 200.0, 0.5, Vector2.UP, 0.9, 1.2, Vector2(0, 100), 3.0)


func _crescent(ci: CanvasItem, f: float, dur: float, a0: float, a1: float, rx: float, ry: float, off: Vector2, wmax: float, col: Color) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var sw := Fx.ease_out(p * 2.2, 2.0)
	var fade := 1.0 - clampf((p - 0.35) / 0.65, 0.0, 1.0)
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for k in 21:
		var u := float(k) / 20.0
		var ang := lerpf(a0, a1, u * sw)
		pts.append(off + Vector2(cos(ang) * rx * _flip, sin(ang) * ry))
		ws.append(wmax * pow(u, 0.7) * (1.0 - pow(u, 6.0)) + 1.0)
		cs.append(Color(col, fade * (0.3 + 0.7 * u)))
		ws2.append(wmax * 0.25 * pow(u, 0.7))
		cs2.append(Color(FIRE_HI, fade * u))
	Fx.ribbon(ci, pts, ws, cs)
	Fx.ribbon(ci, pts, ws2, cs2)
	Fx.glow(ci, pts[20], wmax * 0.8, Color(col, fade))


func _draw_base() -> void:
	# 피 꽃: 큰 초승달과 함께 앞에서 붉은 조각이 퍼진다
	var b := t - T_ARC
	if b > 0.0 and b < 0.45:
		var p := b / 0.45
		var c := Vector2(30.0 * _flip, -2)
		for pe: Array in _petals:
			var d: Vector2 = pe[0]
			var r := float(pe[1]) * Fx.ease_out(p, 2.0)
			draw_circle(c + d * r, float(pe[2]) * (1.0 - p * 0.6), Color(BLOOD, 0.9 * (1.0 - p)))
	# 회색 바람 고리 (마무리)
	var f := t - T_FIN
	if f > 0.0 and f < 0.4:
		var p := f / 0.4
		draw_arc(Vector2(10 * _flip, -6), 20.0 + 24.0 * p, -PI, PI * 0.2, 24, Color(0.75, 0.75, 0.78, 0.7 * (1.0 - p)), 3.0)


func draw_glow(ci: CanvasItem) -> void:
	# 돌진: 바닥을 긁는 불꽃 줄기
	var a := 1.0 - clampf(t / 0.3, 0.0, 1.0)
	if a > 0.0:
		Fx.streak(ci, Vector2(-40 * _flip, 6), Vector2(4 * _flip, 6), 6.0, Color(FIRE, 0.8 * a))
		Fx.streak(ci, Vector2(-30 * _flip, 6), Vector2(2 * _flip, 6), 1.5, Color(FIRE_HI, a))
	# 불꽃 베기: 낮게 휘어 감는 호
	_crescent(ci, t - T_SLASH, 0.3, PI * 0.9, PI * 0.1, 30.0, 10.0, Vector2(6 * _flip, 4), 10.0, FIRE)
	# 폭발 섬광
	var bm := t - T_BOOM
	if bm > 0.0 and bm < 0.25:
		var p := bm / 0.25
		Fx.glow(ci, Vector2(26 * _flip, -4), 10.0 + 18.0 * p, Color(FIRE_HI, 1.0 - p))
	# 큰 불꽃 초승달
	_crescent(ci, t - T_ARC, 0.4, PI * 1.05, -PI * 0.1, 40.0, 16.0, Vector2(4 * _flip, 0), 16.0, FIRE)
	# 마무리: 아래에서 위로 올려 베기 + 금빛 세로 섬광
	_crescent(ci, t - T_FIN, 0.45, PI * 0.6, -PI * 0.55, 26.0, 26.0, Vector2(8 * _flip, -8), 14.0, Color(1.0, 0.4, 0.1))
	var f := t - T_FIN
	if f > 0.05 and f < 0.35:
		var p := (f - 0.05) / 0.3
		Fx.streak(ci, Vector2(30 * _flip, 14), Vector2(38 * _flip, -40), 2.5, Color(FIRE_HI, 1.0 - p))
	# 불티
	for e: Array in _embers:
		var lt := t - 0.2
		if lt <= 0.0 or lt > float(e[2]):
			continue
		var p := lt / float(e[2])
		var pos: Vector2 = (e[0] as Vector2) * Vector2(_flip, 1) + (e[1] as Vector2) * lt
		Fx.glow(ci, pos, float(e[3]) * 2.0, Color(FIRE, 1.0 - p))
