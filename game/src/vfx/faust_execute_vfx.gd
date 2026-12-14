class_name FaustExecuteVfx
extends FxNode
## 처단 연출 (쥐는 자 파우스트 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  보랏빛 잔상을 끌며 돌진
##  0.15  주황 원형 베기 + 불티
##  0.38  검을 앞으로 내질러 멀리 뻗는 금빛 찌르기 광선, 끝에서 주황 별 폭발
##  0.70  흰 빛을 모았다가 꿰뚫고 지나가는 금빛 돌진 줄기 + 폭발 + 핏조각

const T_RING := 0.15
const T_BEAM := 0.38
const T_PIERCE := 0.70
const GOLD := Color(1.0, 0.82, 0.4)
const ORANGE := Color(1.0, 0.5, 0.15)
const VIOLET := Color(0.55, 0.45, 1.0)
const REACH := 70.0
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _rays: Array = []


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> FaustExecuteVfx:
	var v := FaustExecuteVfx.new()
	v.life = 1.25
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 10:
		v._rays.append([randf() * TAU, randf_range(10, 22)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_fa_grip", "strike"), at, v.facing, Color(VIOLET, 0.55))
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	if _fired == 0 and t >= T_RING:
		_fired = 1
		Sparks.burst(fx, global_position + Vector2(10 * _flip, 0), ORANGE, 12, 60.0, 160.0, 0.35, Vector2.UP, PI, 1.2, Vector2(0, 100), 3.0)
	if _fired == 1 and t >= T_BEAM + 0.08:
		_fired = 2
		var tip := global_position + Vector2(REACH * _flip, 0)
		Gfx.flash(fx, tip, ORANGE, 1.2, 1.0, 0.3)
		Sparks.burst(fx, tip, GOLD, 16, 80.0, 220.0, 0.4, Vector2.UP, PI, 1.3, Vector2(0, 120), 3.0)
	if _fired == 2 and t >= T_PIERCE + 0.12:
		_fired = 3
		var tip := global_position + Vector2(REACH * 0.8 * _flip, 0)
		Shockwave.spawn(fx, tip, 44.0, 0.016, 0.35)
		Sparks.burst(fx, tip, ORANGE, 14, 80.0, 200.0, 0.45, facing, 0.8, 1.2, Vector2(0, 140), 3.0)
		Sparks.burst(fx, tip, Color(0.75, 0.06, 0.08), 10, 50.0, 140.0, 0.45, facing, 1.0, 1.4, Vector2(0, 200), 2.5)


func _draw_base() -> void:
	# 주황 원형 베기
	var r := t - T_RING
	if r > 0.0 and r < 0.3:
		var p := r / 0.3
		var a0 := -PI * 0.5
		draw_arc(Vector2(10 * _flip, -2), 13.0, a0, a0 + TAU * Fx.ease_out(p * 1.6, 2.0), 32, Color(ORANGE, 1.0 - p), 3.0)
		draw_arc(Vector2(10 * _flip, -2), 16.0, a0, a0 + TAU * Fx.ease_out(p * 1.6, 2.0), 32, Color(1, 0.3, 0.1, 0.6 * (1.0 - p)), 1.5)


func draw_glow(ci: CanvasItem) -> void:
	# 돌진 보랏빛 꼬리
	var a := 1.0 - clampf(t / 0.25, 0.0, 1.0)
	if a > 0.0:
		Fx.streak(ci, Vector2(-36 * _flip, -2), Vector2(0, -2), 8.0, Color(VIOLET, 0.6 * a))
	# 금빛 찌르기 광선
	var b := t - T_BEAM
	if b > 0.0 and b < 0.3:
		var p := b / 0.3
		var k := Fx.ease_out(p * 3.0, 2.0)
		var fade := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
		Fx.streak(ci, Vector2(4 * _flip, -2), Vector2(REACH * k * _flip, -2), 3.0, Color(GOLD, fade))
		Fx.streak(ci, Vector2(4 * _flip, -2), Vector2(REACH * k * _flip, -2), 1.0, Color(1, 1, 0.9, fade))
		if p > 0.25:  # 끝의 별 폭발
			var q := (p - 0.25) / 0.75
			for ry: Array in _rays:
				var d := Vector2.from_angle(float(ry[0]))
				Fx.streak(ci, Vector2(REACH * _flip, -2), Vector2(REACH * _flip, -2) + d * float(ry[1]) * Fx.ease_out(q, 2.0), 2.0, Color(ORANGE, 1.0 - q))
			Fx.glow(ci, Vector2(REACH * _flip, -2), 14.0 * (1.0 - q * 0.5), Color(GOLD, 1.0 - q))
	# 흰 빛 모으기 → 꿰뚫는 금빛 돌진
	var c := t - (T_PIERCE - 0.15)
	if c > 0.0 and c < 0.15:
		Fx.glow(ci, Vector2(-6 * _flip, -4), 6.0 + 10.0 * (c / 0.15), Color(1, 1, 0.95, 0.9))
	var f := t - T_PIERCE
	if f > 0.0 and f < 0.4:
		var p := f / 0.4
		var k := Fx.ease_out(p * 2.5, 2.0)
		var fade := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
		Fx.streak(ci, Vector2(-30 * _flip, -2), Vector2(lerpf(-30.0, REACH * 0.9, k) * _flip, -2), 10.0, Color(GOLD, 0.75 * fade))
		Fx.streak(ci, Vector2(-20 * _flip, -2), Vector2(lerpf(-20.0, REACH * 0.85, k) * _flip, -2), 2.5, Color(1, 1, 0.9, fade))
		if p > 0.3:
			Fx.glow(ci, Vector2(REACH * 0.8 * _flip, -2), 16.0, Color(ORANGE, fade))
