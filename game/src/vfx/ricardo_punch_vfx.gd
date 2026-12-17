class_name RicardoPunchVfx
extends FxNode
## 리카르도 일반 공격 연출. 사용자 제공 영상(Skill 3)의 흐름을 참고해 절차적으로 새로 그린 게임 오리지널 연출
## (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  사슬 감은 주먹을 내지르며 대상에서 흰·노란 폭발 + 주황 불티 + 흙먼지 (번쩍·흔들림)
##  0.10  위로 솟구치는 노란 빛줄기 다발
##  0.35  몸을 돌리며 보라 모피를 크게 휘두름 (검은 깃털 가장자리)
##  0.50  금빛 고리 + 노란 호를 그리며 앞으로 후려침
##  0.65  앞으로 뻗는 보라 빛줄기 + 흩어지는 보라 고리 파편, 바닥 피 자국

const WHITE := Color(1.0, 0.97, 0.85)
const YELLOW := Color(1.0, 0.85, 0.35)
const ORANGE := Color(1.0, 0.5, 0.12)
const PURPLE := Color(0.62, 0.25, 0.95)
const GOLD := Color(1.0, 0.78, 0.25)
const T_BOOM := 0.0
const T_RAYS := 0.1
const T_FUR := 0.35
const T_RING := 0.5
const T_BEAM := 0.65
var facing := Vector2.RIGHT
var reach := 34.0
var _embers: Array = []
var _dust: Array = []
var _rays: Array = []
var _bits: Array = []
var _blood: Array = []
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, hit_range: float) -> RicardoPunchVfx:
	var v := RicardoPunchVfx.new()
	v.life = 1.4
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.reach = hit_range
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 18:
		_embers.append([randf_range(-PI, 0.0), randf_range(30.0, 80.0), randf_range(2.0, 5.0)])
	for i in 7:
		_dust.append([randf_range(-1.0, 1.0), randf_range(10.0, 26.0), randf_range(6.0, 11.0)])
	for i in 9:
		_rays.append([randf_range(-8.0, 8.0), randf_range(30.0, 60.0), randf() * 0.08])
	for i in 9:
		_blood.append([randf_range(-4.0, 22.0), randf_range(-2.0, 2.0), randf_range(0.6, 1.6)])
	for i in 12:
		_bits.append([randf_range(-0.4, 0.4), randf_range(40.0, 90.0), randf_range(2.0, 4.0)])


func _hit() -> Vector2:
	return facing * reach * 0.8 + Vector2(0, -12)


func _update(_delta: float) -> void:
	if not _fired.has("boom"):
		_fired["boom"] = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 3.0)
		Gfx.flash(get_parent(), global_position + _hit(), YELLOW, 1.4, 1.6, 0.25)
	if t >= T_RING and not _fired.has("ring"):
		_fired["ring"] = true
		Gfx.flash(get_parent(), global_position + _hit(), PURPLE, 1.0, 1.3, 0.25)


func _draw_base() -> void:
	var hp := _hit()
	# 흙먼지
	for d: Array in _dust:
		var q := t / 0.9
		if q >= 1.0:
			continue
		var p := hp + Vector2(float(d[0]) * float(d[1]), 10.0 - 4.0 * q)
		draw_circle(p, float(d[2]) * (0.6 + q * 0.7), Color(0.5, 0.42, 0.3, 0.55 * (1.0 - q)))
	# 보라 모피 휘두르기 (검은 깃털 가장자리)
	var fq := (t - T_FUR) / 0.3
	if fq > 0.0 and fq < 1.0:
		var a := 1.0 - fq
		var sgn := 1.0 if facing.x >= 0.0 else -1.0
		var a0 := facing.angle() + PI * 0.9 * sgn
		var a1 := a0 - PI * 1.2 * Fx.ease_out(minf(1.0, fq * 3.0)) * sgn
		var pts := Fx.arc_points(Vector2(0, -14), 22.0, a0, a1, 16)
		for k in pts.size() - 1:
			var p := pts[k]
			var out := (p - Vector2(0, -14)).normalized()
			draw_colored_polygon(PackedVector2Array([p, pts[k + 1], p + out * (8.0 + 4.0 * (k % 2))]), Color(0.08, 0.04, 0.1, 0.85 * a))
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(7.0 * sin(PI * k / (pts.size() - 1.0)) + 0.5)
			cs.append(Color(0.35, 0.12, 0.5, 0.85 * a))
		Fx.ribbon(self, pts, ws, cs)
	# 바닥 피 자국 (맞은 자리 앞으로 튄 핏방울)
	var fade := 1.0 - clampf((t - 1.0) / 0.4, 0.0, 1.0)
	var bq := clampf(t / 0.25, 0.0, 1.0)
	for b: Array in _blood:
		var p := Vector2(hp.x, 1.0) + facing * float(b[0]) * bq + Vector2(0, float(b[1]))
		draw_circle(p, float(b[2]), Color(0.55, 0.04, 0.06, 0.85 * fade))


func draw_glow(ci: CanvasItem) -> void:
	var hp := _hit()
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	# 흰·노란 폭발
	var bq := t / 0.4
	if bq < 1.0:
		var a := 1.0 - bq
		var g := Fx.ease_out(minf(1.0, bq * 3.0))
		Fx.glow(ci, hp, 40.0 * g, Color(YELLOW, 0.7 * a))
		Fx.glow(ci, hp, 20.0 * g, Color(WHITE, a))
		Fx.star(ci, hp, 22.0 * g, Color(WHITE, a))
	for e: Array in _embers:
		var q := t / 0.6
		if q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(e[0]))
		var p := hp + d * float(e[1]) * Fx.ease_out(q) + Vector2(0, 30.0 * q * q)
		Fx.streak(ci, p, p - d * float(e[2]), 1.4, Color(ORANGE, 1.0 - q))
	# 위로 솟구치는 노란 빛줄기
	for r: Array in _rays:
		var q := (t - T_RAYS - float(r[2])) / 0.3
		if q <= 0.0 or q >= 1.0:
			continue
		var base := hp + Vector2(float(r[0]), 8.0)
		Fx.streak(ci, base, base + Vector2(float(r[0]) * 0.3, -float(r[1]) * Fx.ease_out(q)), 2.0 * (1.0 - q), Color(YELLOW, 1.0 - q))
	# 금빛 고리 + 노란 호
	var rq := (t - T_RING) / 0.3
	if rq > 0.0 and rq < 1.0:
		var a := 1.0 - rq
		Fx.ring(ci, hp + facing * 4.0, 8.0 + rq * 6.0, 2.0 * a, Color(GOLD, a))
		var a0 := facing.angle() + PI * 0.7 * sgn
		var a1 := a0 - PI * 0.9 * Fx.ease_out(minf(1.0, rq * 4.0)) * sgn
		var pts := Fx.arc_points(Vector2(0, -12), reach * 0.75, a0, a1, 18)
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in pts.size():
			ws.append(5.0 * a * sin(PI * k / (pts.size() - 1.0)) + 0.4)
			cs.append(Color(YELLOW.lerp(PURPLE, float(k) / pts.size() * 0.6), a))
		Fx.ribbon(ci, pts, ws, cs)
	# 앞으로 뻗는 보라 빛줄기 + 보라 고리 파편
	var pq := (t - T_BEAM) / 0.35
	if pq > 0.0 and pq < 1.0:
		var a := 1.0 - pq
		var len_v := (reach + 40.0) * Fx.ease_out(minf(1.0, pq * 4.0))
		for k in 3:
			var y := -16.0 + k * 3.0
			Fx.streak(ci, Vector2(0, y), facing * len_v + Vector2(0, y - 2.0), (3.0 - k * 0.7) * a, Color(PURPLE.lerp(Color.WHITE, k * 0.2), a))
		Fx.ring(ci, hp + facing * 10.0, 10.0 + pq * 14.0, 1.5 * a, Color(PURPLE, a), 0.6)
		for b: Array in _bits:
			var d := facing.rotated(float(b[0]))
			var p := hp + d * float(b[1]) * pq
			ci.draw_rect(Rect2(p, Vector2(float(b[2]), 1.5)), Color(PURPLE, a))
