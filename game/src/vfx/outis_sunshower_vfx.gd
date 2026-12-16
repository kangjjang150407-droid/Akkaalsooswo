class_name OutisSunshowerVfx
extends FxNode
## 여우비 (오티스 E.G.O, 대상 1명) 연출. 사용자 제공 일러스트·스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  대상 위에 흰 겨냥 고리가 좁혀 든다
##  0.22  하늘에서 검은 우산 창이 곧게 내리꽂힌다
##  0.30  바닥에 청록 마법진(겹 고리 + 방사선)이 번지고, 회백색 우산 살이 가시처럼 위로 튀어 오른다
##  0.40  청록 거품 덩어리가 터져 오르고, 청록 물결 띠가 둘레를 휩쓴다

const TEAL := Color(0.35, 0.95, 0.75)
const TEAL_HI := Color(0.8, 1.0, 0.92)
const T_DROP := 0.22
const T_HIT := 0.3
var _spikes: Array = []  ## [각도, 길이]
var _blobs: Array = []   ## [방향, 속도, 크기]


static func spawn(parent: Node, at: Vector2) -> OutisSunshowerVfx:
	var v := OutisSunshowerVfx.new()
	v.life = 1.3
	v.global_position = at
	v.z_index = 22
	for i in 9:
		v._spikes.append([-PI * 0.5 + (i - 4) * 0.22 + randf_range(-0.06, 0.06), randf_range(14.0, 26.0)])
	for i in 7:
		v._blobs.append([-PI * 0.5 + randf_range(-1.2, 1.2), randf_range(30.0, 55.0), randf_range(3.0, 5.5)])
	parent.add_child(v)
	return v


func _draw_base() -> void:
	# 겨냥 고리
	if t < T_HIT:
		var q := t / T_HIT
		draw_arc(Vector2(0, -10), lerpf(30.0, 9.0, Fx.ease_out(q)), 0.0, TAU, 32, Color(1, 1, 1, 0.8 * (1.0 - q * 0.5)), 1.2)
	# 내리꽂히는 우산 창 (꽂힌 뒤 잠시 남는다)
	if t >= T_DROP - 0.08:
		var dq := clampf((t - (T_DROP - 0.08)) / 0.08, 0.0, 1.0)
		var fade := 1.0 - clampf((t - 0.85) / 0.3, 0.0, 1.0)
		var tip := Vector2(0, lerpf(-110.0, 2.0, dq))
		draw_line(tip + Vector2(2, -46), tip, Color(0.06, 0.06, 0.07, 0.95 * fade), 2.0)
		draw_line(tip + Vector2(1.5, -46), tip + Vector2(1.5, -40), Color(0.8, 0.8, 0.75, fade), 2.0)
	if t < T_HIT:
		return
	var h := t - T_HIT
	var ha := 1.0 - clampf(h / (life - T_HIT), 0.0, 1.0)
	# 우산 살 가시
	var sg := Fx.ease_out(minf(1.0, h / 0.1))
	var sa := 1.0 - clampf((h - 0.35) / 0.3, 0.0, 1.0)
	for s: Array in _spikes:
		var dirv := Vector2.from_angle(float(s[0]))
		var tipp := Vector2(0, 2) + dirv * float(s[1]) * sg
		var side := dirv.orthogonal() * 1.6
		draw_colored_polygon(PackedVector2Array([Vector2(0, 2) + side, Vector2(0, 2) - side, tipp]), Color(0.86, 0.88, 0.86, 0.95 * sa))
		draw_line(Vector2(0, 2), tipp, Color(0.25, 0.3, 0.3, 0.8 * sa), 0.8)
	# 거품 덩어리
	for b: Array in _blobs:
		var bq := clampf((h - 0.08) / 0.6, 0.0, 1.0)
		if bq <= 0.0 or bq >= 1.0:
			continue
		var p := Vector2(0, -6) + Vector2.from_angle(float(b[0])) * float(b[1]) * Fx.ease_out(bq)
		var rr := float(b[2]) * (0.7 + 0.5 * bq)
		for k in 4:
			draw_circle(p + Vector2.from_angle(k * PI * 0.5 + bq * 2.0) * rr * 0.55, rr * 0.6, Color(TEAL, 0.55 * (1.0 - bq)))
	# 물결 띠
	var wq := clampf((h - 0.05) / 0.5, 0.0, 1.0)
	if wq > 0.0 and wq < 1.0:
		Fx.ring(self, Vector2(0, 2), 10.0 + 34.0 * Fx.ease_out(wq), 3.0 * (1.0 - wq) + 0.5, Color(0.6, 0.85, 0.8, 0.6 * (1.0 - wq)), 0.4, 0.0, 40)
	draw_circle(Vector2(0, 3), 2.0, Color(0.02, 0.05, 0.05, 0.6 * ha))


func draw_glow(ci: CanvasItem) -> void:
	if t < T_HIT:
		Fx.glow(ci, Vector2(0, -10), 8.0, Color(1, 1, 1, 0.4 * t / T_HIT))
		return
	var h := t - T_HIT
	var ha := 1.0 - clampf(h / (life - T_HIT), 0.0, 1.0)
	var g := Fx.ease_out(minf(1.0, h / 0.15))
	# 바닥 마법진: 겹 고리 + 방사선
	Fx.ring(ci, Vector2(0, 2), 26.0 * g, 1.6, Color(TEAL, ha), 0.4)
	Fx.ring(ci, Vector2(0, 2), 17.0 * g, 1.2, Color(TEAL_HI, ha), 0.4)
	for i in 12:
		var ang := TAU * i / 12.0 + h * 0.8
		var a0 := Vector2(cos(ang) * 6.0, sin(ang) * 2.4) * g
		var a1 := Vector2(cos(ang) * 24.0, sin(ang) * 9.6) * g
		Fx.streak(ci, Vector2(0, 2) + a0, Vector2(0, 2) + a1, 1.4, Color(TEAL, 0.7 * ha))
	Fx.glow(ci, Vector2(0, 0), 22.0, Color(TEAL, 0.55 * ha))
	if h < 0.12:
		Fx.glow(ci, Vector2(0, -4), 18.0, Color(1, 1, 1, 1.0 - h / 0.12))
