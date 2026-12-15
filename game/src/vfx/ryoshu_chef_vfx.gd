class_name RyoshuChefVfx
extends FxNode
## 무엇이든 요리할 수 있지 연출 (료.고.파. 주방장 료슈 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  붉은 잔상을 끌며 낮게 돌진, 바닥에 핏자국 줄
##  0.16  짧게 엇갈리는 붉은 칼선 두 줄 (X) + 피 튐
##  0.40  마무리: 앞으로 길게 뻗는 붉은 일섬 (흰 심) + 흙먼지 + 피 웅덩이

const T_X := 0.16
const T_FIN := 0.40
const RED := Color(0.95, 0.12, 0.12)
const RED_HI := Color(1.0, 0.6, 0.55)
const BLOOD := Color(0.6, 0.03, 0.05)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _drops: Array = []


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> RyoshuChefVfx:
	var v := RyoshuChefVfx.new()
	v.life = 1.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 10:
		v._drops.append([Vector2(randf_range(10, 46), randf_range(8, 14)), randf_range(1.5, 3.5)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_ry_chef", "strike"), at, v.facing, Color(1.0, 0.3, 0.25, 0.6), 4, 10.0)
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	var front := global_position + Vector2(facing.x * 24.0, 0)
	if _fired == 0 and t >= T_X:
		_fired = 1
		Sparks.burst(fx, front, RED, 12, 50.0, 150.0, 0.4, facing, 0.9, 1.4, Vector2(0, 220), 3.0)
	if _fired == 1 and t >= T_FIN:
		_fired = 2
		Gfx.flash(fx, front, RED, 1.1, 1.0, 0.25)
		Sparks.burst(fx, front + Vector2(0, 8), Color(0.55, 0.42, 0.32, 0.8), 10, 20.0, 60.0, 0.5, -facing, 0.6, 2.2, Vector2(0, -20), 2.0)
		Sparks.burst(fx, front, BLOOD, 14, 60.0, 180.0, 0.5, facing, 0.6, 1.6, Vector2(0, 260), 2.5)


func _draw_base() -> void:
	# 바닥의 핏자국 (돌진 길 + 마무리 뒤 웅덩이)
	var a := 1.0 - clampf((t - 0.5) / 0.5, 0.0, 1.0)
	if a <= 0.0:
		return
	var k := clampf(t / 0.2, 0.0, 1.0)
	draw_line(Vector2(-34 * _flip, 12), Vector2(lerpf(-34, 8, k) * _flip, 12), Color(BLOOD, 0.8 * a), 2.0)
	if t > T_FIN:
		for d: Array in _drops:
			var p: Vector2 = d[0]
			draw_circle(Vector2(p.x * _flip, p.y), float(d[1]), Color(BLOOD, 0.85 * a))


func _cut(ci: CanvasItem, f: float, dur: float, a: Vector2, b: Vector2, w: float) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var grow := Fx.ease_out(minf(1.0, p * 3.0), 2.0)
	var fade := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
	var aa := Vector2(a.x * _flip, a.y)
	var bb := aa.lerp(Vector2(b.x * _flip, b.y), grow)
	Fx.streak(ci, aa, bb, w, Color(RED, fade))
	Fx.streak(ci, aa, bb, w * 0.3, Color(RED_HI, fade))


func draw_glow(ci: CanvasItem) -> void:
	# 돌진: 붉은 속도선
	var a := 1.0 - clampf(t / 0.25, 0.0, 1.0)
	if a > 0.0:
		for i in 3:
			var y := -14.0 + i * 8.0
			Fx.streak(ci, Vector2(-46 * _flip, y), Vector2(-4 * _flip, y + 2), 1.5, Color(RED, 0.7 * a))
	# 엇갈리는 칼선 X
	_cut(ci, t - T_X, 0.3, Vector2(8, -26), Vector2(42, 4), 5.0)
	_cut(ci, t - T_X - 0.07, 0.3, Vector2(8, 2), Vector2(44, -24), 5.0)
	# 마무리 긴 일섬
	_cut(ci, t - T_FIN, 0.4, Vector2(-10, -6), Vector2(70, -14), 8.0)
	var f := t - T_FIN
	if f > 0.0 and f < 0.25:
		Fx.glow(ci, Vector2(64 * _flip, -14), 10.0 * (1.0 - f / 0.25) + 4.0, Color(RED_HI, 1.0 - f / 0.25))
