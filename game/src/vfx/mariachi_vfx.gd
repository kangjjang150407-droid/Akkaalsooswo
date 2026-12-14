class_name MariachiVfx
extends FxNode
## 피냐타 연출 (마리아치 보스 싱클레어 인격 카드, 고퀄리티). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  푸른 연기와 푸른 잔상을 남기며 파고든다
##  0.06  첫 타: 주황빛 + 흰 별 섬광
##  0.30  청록 각진 파편이 터지며 사라졌다가(순간이동)
##  0.42  두 번째 타: 적을 감싸고 도는 청록 이중 고리 궤적(빛 구슬) + 흰 별 + 노란 각진 불꽃
##  0.70  손 주위를 도는 작은 청록 고리들이 남았다 사라진다

const T_HIT1 := 0.06
const T_BLINK := 0.3
const T_HIT2 := 0.42
const CYAN := Color(0.2, 0.9, 1.0)
const ORANGE := Color(1.0, 0.6, 0.2)
var facing := Vector2.RIGHT
var _smoke: Array = []   ## [위치, 크기, 지연]
var _blink: Array = []   ## [방향, 거리, 크기]
var _yellow: Array = []  ## [방향, 거리, 크기]
var _fired := 0


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> MariachiVfx:
	var v := MariachiVfx.new()
	v.life = 1.05
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 21
	for i in 9:
		v._smoke.append([-v.facing * randf_range(14, 48) + Vector2(randf_range(-3, 3), randf_range(-12, 4)), randf_range(6, 11), randf_range(0.0, 0.15)])
	for i in 16:
		v._blink.append([Vector2.from_angle(randf() * TAU), randf_range(6, 16), randf_range(3.0, 6.0)])
	for i in 10:
		v._yellow.append([Vector2.from_angle(randf() * TAU), randf_range(6, 20), randf_range(2.5, 5.0)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_si_mariachi", "strike"), at, v.facing, Color(0.4, 0.6, 1.0, 0.5))
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
		Shockwave.spawn(fx, global_position, 40.0, 0.012, 0.35)
	if _fired == 1 and t >= T_BLINK:
		_fired = 2
		Sparks.burst(fx, global_position + facing * 14.0, CYAN, 12, 40.0, 140.0, 0.4, Vector2.ZERO, PI, 1.1, Vector2.ZERO, 3.0)
	if _fired == 2 and t >= T_HIT2:
		_fired = 3
		Sparks.burst(fx, global_position, Color(1.0, 0.8, 0.25), 14, 80.0, 220.0, 0.4, -facing, 1.0, 1.3, Vector2(0, 120), 4.0)
		Sparks.burst(fx, global_position, CYAN, 12, 50.0, 140.0, 0.6, Vector2.ZERO, PI, 1.0, Vector2.ZERO, 2.0)


func _draw_base() -> void:
	for sm: Array in _smoke:  # 푸른 연기 (보통 혼합, 부드러운 덩어리)
		var p := clampf((t - float(sm[2])) / 0.7, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var r := float(sm[1]) * (0.6 + 0.8 * p)
		draw_texture_rect(Fx.glow_tex(), Rect2((sm[0] as Vector2) + Vector2(0, -6.0 * p) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(0.3, 0.4, 0.65, 0.45 * (1.0 - p)))


## 적을 감싸는 이중 고리 경로 (8자처럼 두 번 돈다). u: 0 → 1
func _loop(u: float) -> Vector2:
	var a := u * TAU * 2.0 + PI
	var r := 22.0 - 6.0 * u
	return Vector2(cos(a) * r * (1.0 if facing.x >= 0.0 else -1.0), sin(a) * r * 0.32 + 2.0 - 4.0 * u)


func draw_glow(ci: CanvasItem) -> void:
	# 첫 타: 주황 대광 + 흰 별 + 주황 고리
	var h1 := t - T_HIT1
	if h1 > 0.0 and h1 < 0.45:
		var p := h1 / 0.45
		var e := Fx.ease_out(p, 3.0)
		Fx.glow(ci, Vector2.ZERO, 40.0 * (1.0 - p * 0.4), Color(ORANGE, 0.6 * (1.0 - p)))
		Fx.star(ci, Vector2(-4, -2), 34.0 * (1.0 - p * 0.5), Color(1.0, 0.92, 0.8, 0.8 * (1.0 - clampf(p * 1.6, 0.0, 1.0))))
	# 순간이동: 청록 각진 파편 폭발
	var hb := t - T_BLINK
	if hb > 0.0 and hb < 0.3:
		var p := hb / 0.3
		var c := facing * 14.0 + Vector2(0, -4)
		Fx.glow(ci, c, 20.0 * (1.0 - p) + 4.0, Color(CYAN, 0.8 * (1.0 - p)))
		for b: Array in _blink:
			Fx.shard(ci, c + (b[0] as Vector2) * float(b[1]) * (0.6 + 0.8 * Fx.ease_out(p)), b[0], float(b[2]) * (1.0 - p * 0.6), Color(CYAN, 1.0 - p))
	# 두 번째 타: 청록 이중 고리 궤적 + 흰 별 + 노란 각진 불꽃
	var h2 := t - T_HIT2
	if h2 > 0.0:
		var draw_u := Fx.ease_out(h2 / 0.22, 2.0)
		var fade := 1.0 - clampf((h2 - 0.25) / 0.35, 0.0, 1.0)
		if fade > 0.0:
			var n := 40
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			var ws2 := PackedFloat32Array()
			var cs2 := PackedColorArray()
			var u0 := maxf(0.0, draw_u - 0.75)
			for k in n + 1:
				var u := lerpf(u0, draw_u, float(k) / n)
				pts.append(_loop(u))
				var head := float(k) / n
				ws.append(5.0 * pow(head, 0.6) + 0.4)
				cs.append(Color(CYAN, fade * (0.2 + 0.8 * head)))
				ws2.append(1.4 * pow(head, 0.6))
				cs2.append(Color(0.85, 1.0, 1.0, fade * head))
			Fx.ribbon(ci, pts, ws, cs)
			Fx.ribbon(ci, pts, ws2, cs2)
			for k in 6:  # 궤적을 따라 흩어진 빛 구슬
				var u := lerpf(u0, draw_u, float(k) / 6.0)
				Fx.glow(ci, _loop(u) + Vector2(sin(k * 3.1) * 4.0, cos(k * 2.3) * 3.0), 3.0, Color(CYAN, 0.9 * fade))
			Fx.glow(ci, pts[n], 9.0, Color(CYAN, fade))
		var sp := clampf(h2 / 0.25, 0.0, 1.0)
		if sp < 1.0:
			Fx.star(ci, Vector2(-facing.x * 4.0, -4), 26.0 * (1.0 - sp * 0.5), Color(1, 1, 1, 1.0 - sp))
			for y: Array in _yellow:
				Fx.shard(ci, -facing * 6.0 + (y[0] as Vector2) * float(y[1]) * (0.5 + Fx.ease_out(sp)), y[0], float(y[2]) * (1.0 - sp * 0.5), Color(1.0, 0.75, 0.2, 1.0 - sp))
		# 손 주위를 도는 작은 청록 고리
		var hr := clampf((h2 - 0.25) / 0.38, 0.0, 1.0)
		if hr > 0.0 and hr < 1.0:
			var hand := facing * 10.0 + Vector2(0, -8)
			for k in 3:
				var a := t * 9.0 + k * TAU / 3.0
				Fx.ring(ci, hand + Vector2(cos(a), sin(a) * 0.6) * 6.0, 3.5, 1.2, Color(CYAN, 0.9 * (1.0 - hr)), 1.0, 0.0, 16)
			Fx.glow(ci, hand, 7.0, Color(CYAN, 0.8 * (1.0 - hr)))
