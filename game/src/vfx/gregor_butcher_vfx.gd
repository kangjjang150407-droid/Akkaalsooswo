class_name GregorButcherVfx
extends FxNode
## 재료 해체 연출 (료.고.파. 조수 그레고르 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음, 주황 고리는 넣지 않음):
##  0.00  보랏빛 잔상을 끌며 돌진 + 흙먼지
##  0.12  클리버 내려찍기: 위에서 아래로 떨어지는 검붉은 호 + 피 튐
##  0.34  옆으로 크게 베는 검붉은 호
##  0.56  마지막 내려찍기: 큰 검붉은 호 + 위로 솟는 피 분수 + 바닥 핏자국

const T1 := 0.12
const T2 := 0.34
const T3 := 0.56
const DARK := Color(0.55, 0.04, 0.06)
const RED := Color(0.9, 0.12, 0.12)
const VIOLET := Color(0.62, 0.45, 0.95)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> GregorButcherVfx:
	var v := GregorButcherVfx.new()
	v.life = 1.2
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_gr_souschef", "ready"), at, v.facing, Color(0.65, 0.5, 1.0, 0.55), 3, 12.0)
	Sparks.burst(parent, at + Vector2(-v.facing.x * 10.0, 10), Color(0.6, 0.48, 0.34, 0.8), 8, 20.0, 50.0, 0.5, -v.facing, 0.5, 2.4, Vector2(0, -20), 2.0)
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	var front := global_position + Vector2(facing.x * 24.0, 0)
	for k in 3:
		var tk: float = [T1, T2, T3][k]
		if _fired == k and t >= tk + 0.08:
			_fired = k + 1
			Sparks.burst(fx, front, RED, 8 + k * 6, 50.0, 140.0 + k * 40.0, 0.45, Vector2.UP if k == 2 else facing, 0.7 if k == 2 else 1.0, 1.4, Vector2(0, 260), 2.5)
			if k == 2:
				Gfx.flash(fx, front, DARK, 1.0, 1.0, 0.25)
				Shockwave.spawn(fx, front + Vector2(0, 6), 30.0, 0.012, 0.3)


func _chop(ci: CanvasItem, f: float, dur: float, a0: float, a1: float, r: float, off: Vector2, w: float) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var sw := Fx.ease_out(minf(1.0, p * 2.5), 2.0)
	var fade := 1.0 - clampf((p - 0.35) / 0.65, 0.0, 1.0)
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	for k in 17:
		var u := float(k) / 16.0
		var ang := lerpf(a0, a1, u * sw)
		pts.append(Vector2(off.x * _flip, off.y) + Vector2(cos(ang) * r * _flip, sin(ang) * r))
		ws.append(w * pow(u, 0.6) * (1.0 - pow(u, 5.0)) + 1.0)
		cs.append(Color(DARK if u < 0.7 else RED, fade * (0.3 + 0.7 * u)))
	Fx.ribbon(ci, pts, ws, cs)


func _draw_base() -> void:
	var f := t - T3 - 0.08
	if f > 0.0 and f < 0.6:  # 바닥에 번지는 핏자국
		var p := f / 0.6
		draw_set_transform(Vector2(26 * _flip, 12), 0.0, Vector2(1.0, 0.3))
		draw_circle(Vector2.ZERO, 6.0 + 16.0 * Fx.ease_out(p, 2.0), Color(DARK, 0.85 * (1.0 - p)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_glow(ci: CanvasItem) -> void:
	var a := 1.0 - clampf(t / 0.2, 0.0, 1.0)
	if a > 0.0:  # 보랏빛 돌진 자국
		Fx.streak(ci, Vector2(-44 * _flip, -6), Vector2(-6 * _flip, -6), 7.0, Color(VIOLET, 0.55 * a))
	_chop(ci, t - T1, 0.3, -PI * 0.55, PI * 0.35, 20.0, Vector2(8, -4), 9.0)
	_chop(ci, t - T2, 0.3, -PI * 0.15, PI * 0.15, 32.0, Vector2(0, -8), 8.0)
	_chop(ci, t - T3, 0.4, -PI * 0.6, PI * 0.45, 24.0, Vector2(10, -6), 12.0)
	var f := t - T3 - 0.08
	if f > 0.0 and f < 0.4:  # 위로 솟는 피 분수
		var p := f / 0.4
		for i in 4:
			var x := (20.0 + i * 4.0) * _flip
			Fx.streak(ci, Vector2(x, 4), Vector2(x + (i - 1.5) * 3.0 * _flip, 4 - 40.0 * Fx.ease_out(p, 2.0)), 2.0, Color(RED, 1.0 - p))
