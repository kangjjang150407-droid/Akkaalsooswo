class_name DqJudgeVfx
extends FxNode
## 광적인 심판 연출 (N사 중간망치 돈키호테 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  망토를 펄럭이며 붉은 잔상 여럿을 끌고 돌진
##  0.16  첫 타: 눈부신 금빛 들쭉날쭉 폭발(가시 별) + 사방 주황 속도선 → 대상 둘레 주황 이중 고리를
##        비스듬히 가르는 섬광, 위로 떠오르는 불티
##  0.50  망치를 뒤로 크게 돌리는 검은 먹 붓질 호, 붉은 잔상이 줄지어 남는다
##  0.78  웅크렸다가 마무리: 뒤에서 앞으로 쏟아지는 금빛 가로 속도선, 앞에 큰 붉은 폭발 구
##        (어두운 붉은 가시가 안에서 사방으로 + 흰 심) + 비스듬히 선 회색 고리가 휘감고,
##        아래에서 위로 크게 올려치는 크림빛 초승달, 핏조각·못 파편

const T_HIT1 := 0.16
const T_INK := 0.50
const T_FIN := 0.78
const GOLD := Color(1.0, 0.8, 0.3)
const GOLD_HI := Color(1.0, 0.96, 0.75)
const ORANGE := Color(1.0, 0.45, 0.1)
const RED := Color(0.95, 0.1, 0.06)
const RED_DK := Color(0.35, 0.02, 0.03)
const CREAM := Color(1.0, 0.9, 0.7)
const GHOST := Color(1.0, 0.32, 0.3, 0.6)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _spikes: Array = []    ## 첫 타 가시 별: [각도, 길이]
var _rays: Array = []      ## 첫 타 속도선: [각도, 길이, 지연]
var _embers: Array = []    ## 불티: [시작 위치, 속도, 수명, 크기]
var _thorns: Array = []    ## 폭발 구 안의 붉은 가시: [각도, 길이, 굵기]
var _speed: Array = []     ## 마무리 가로 속도선: [y, 길이, 지연]
var _nails: Array = []     ## 못 파편: [방향, 속도, 크기]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> DqJudgeVfx:
	var v := DqJudgeVfx.new()
	v.life = 1.6
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 16:
		v._spikes.append([TAU * i / 16.0 + randf_range(-0.12, 0.12), randf_range(14, 30) if i % 2 == 0 else randf_range(6, 12)])
	for i in 12:
		v._rays.append([randf() * TAU, randf_range(22, 44), randf_range(0.0, 0.06)])
	for i in 22:
		v._embers.append([Vector2(randf_range(-22, 22), randf_range(-18, 10)), Vector2(randf_range(-14, 14), randf_range(-55, -18)), randf_range(0.5, 1.0), randf_range(0.8, 1.8)])
	for i in 26:
		v._thorns.append([randf() * TAU, randf_range(10, 30), randf_range(1.0, 2.6)])
	for i in 12:
		v._speed.append([randf_range(-20, 8), randf_range(30, 70), randf_range(0.0, 0.1)])
	for i in 8:
		v._nails.append([Vector2.from_angle(randf_range(-PI * 0.85, PI * 0.1)), randf_range(60, 120), randf_range(3.0, 5.0)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_dq_mittel", "ready"), at, v.facing, GHOST, 4, 10.0)
	return v


func _hit_at() -> Vector2:
	return Vector2(26.0 * _flip, -4)


func _update(_delta: float) -> void:
	var fx := get_parent()
	var hit := global_position + _hit_at()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
		Gfx.flash(fx, hit, GOLD, 1.1, 0.8, 0.2)
		Sparks.burst(fx, hit, ORANGE, 18, 80.0, 240.0, 0.45, Vector2.UP, PI, 1.2, Vector2(0, 140), 3.0)
		Sparks.burst(fx, hit, GOLD_HI, 10, 120.0, 260.0, 0.25, facing, 0.5, 1.0, Vector2.ZERO, 2.0)
	if _fired == 1 and t >= T_INK:
		_fired = 2
		Fx.ghosts(fx, IdentityArt.pose_texture("id_dq_mittel", "follow"), global_position, facing, GHOST, 5, 9.0)
	if _fired == 2 and t >= T_FIN:
		_fired = 3
		Fx.ghosts(fx, IdentityArt.pose_texture("id_dq_mittel", "strike"), global_position, facing, Color(1.0, 0.85, 0.6, 0.5), 3, 12.0)
		Gfx.flash(fx, hit, RED, 1.3, 1.1, 0.35)
		Shockwave.spawn(fx, hit, 60.0, 0.024, 0.45)
		Sparks.burst(fx, hit, RED, 22, 80.0, 230.0, 0.55, Vector2.UP, PI, 1.4, Vector2(0, 160), 3.0)
		Sparks.burst(fx, hit, RED_DK.lightened(0.2), 12, 50.0, 150.0, 0.6, facing, 1.0, 1.6, Vector2(0, 220), 2.5)


## 크게 휘두르는 호 (리본): 중심 off, 반지름 rx·ry, a0 → a1
func _arc(ci: CanvasItem, f: float, dur: float, a0: float, a1: float, rx: float, ry: float, off: Vector2, wmax: float, col: Color, hot: Color) -> void:
	if f <= 0.0 or f >= dur:
		return
	var p := f / dur
	var sw := Fx.ease_out(p * 2.4, 2.0)
	var fade := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for k in 25:
		var u := float(k) / 24.0
		var ang := lerpf(a0, a1, u * sw)
		pts.append(off + Vector2(cos(ang) * rx * _flip, sin(ang) * ry))
		ws.append(wmax * pow(u, 0.8) * (1.0 - pow(u, 8.0)) + 0.8)
		cs.append(Color(col, col.a * fade * (0.2 + 0.8 * u)))
		ws2.append(wmax * 0.3 * pow(u, 0.8))
		cs2.append(Color(hot, hot.a * fade * u))
	Fx.ribbon(ci, pts, ws, cs)
	if hot.a > 0.0:
		Fx.ribbon(ci, pts, ws2, cs2)


func _draw_base() -> void:
	var c := _hit_at()
	# 첫 타 뒤: 대상 둘레 주황 이중 고리 (보통 혼합으로 또렷하게)
	var r1 := t - T_HIT1 - 0.06
	if r1 > 0.0 and r1 < 0.5:
		var p := r1 / 0.5
		var a := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
		Fx.ring(self, c, 15.0 + 3.0 * p, 1.6, Color(ORANGE, 0.9 * a))
		Fx.ring(self, c, 18.0 + 4.0 * p, 0.8, Color(1.0, 0.6, 0.25, 0.6 * a))
	# 검은 먹 붓질: 망치를 앞에서 머리 위를 지나 뒤 아래로 돌린다
	_arc(self, t - T_INK, 0.45, -PI * 0.1, -PI * 1.2, 26.0, 26.0, Vector2(-2 * _flip, -10), 10.0, Color(0.04, 0.02, 0.03, 1.0), Color(0, 0, 0, 0))
	_arc(self, t - T_INK - 0.03, 0.42, -PI * 0.1, -PI * 1.1, 22.0, 22.0, Vector2(-2 * _flip, -10), 4.0, Color(0.3, 0.04, 0.05, 0.9), Color(0, 0, 0, 0))
	# 마무리 폭발 구: 어두운 붉은 가시가 안에서 사방으로
	var b := t - T_FIN
	if b > 0.0 and b < 0.7:
		var p := b / 0.7
		var grow := Fx.ease_out(p * 2.0, 2.0)
		var a := 1.0 - clampf((p - 0.45) / 0.55, 0.0, 1.0)
		for th: Array in _thorns:
			var d := Vector2.from_angle(float(th[0]))
			var l := float(th[1]) * grow
			draw_line(c + d * l * 0.25, c + d * l, Color(RED_DK, 0.9 * a), float(th[2]))
		# 비스듬히 선 회색 고리 (돌면서 커진다)
		var rot := 1.25 * _flip
		Fx.ring(self, c, 20.0 + 10.0 * grow, 2.6, Color(0.72, 0.72, 0.76, 0.85 * a), 0.32, rot + p * 0.4 * _flip)
		Fx.ring(self, c, 22.0 + 10.0 * grow, 1.0, Color(0.9, 0.9, 0.95, 0.5 * a), 0.32, rot + p * 0.4 * _flip)
	# 크림빛 초승달 아래 가장자리 (어두운 테)
	_arc(self, t - T_FIN - 0.02, 0.42, PI * 0.95, PI * 0.05, 30.0, 16.0, Vector2(4 * _flip, 2), 8.0, Color(0.3, 0.1, 0.05, 0.6), Color(0, 0, 0, 0))
	# 못 파편: 회색 가시가 튀어 날아가며 떨어진다
	if b > 0.04 and b < 0.7:
		var bb := b - 0.04
		var p := bb / 0.66
		for n: Array in _nails:
			var d: Vector2 = (n[0] as Vector2) * Vector2(_flip, 1)
			var vel := d * float(n[1])
			var pos := c + vel * bb + Vector2(0, 170.0 * bb * bb)
			var tail := pos - (vel + Vector2(0, 340.0 * bb)).normalized() * float(n[2])
			draw_line(tail, pos, Color(0.8, 0.78, 0.82, 1.0 - p), 1.2)
			draw_rect(Rect2(tail - Vector2(1, 1), Vector2(2, 2)), Color(0.5, 0.48, 0.52, 1.0 - p))


func draw_glow(ci: CanvasItem) -> void:
	var c := _hit_at()
	# 돌진: 붉은 꼬리
	var a0 := 1.0 - clampf(t / 0.22, 0.0, 1.0)
	if a0 > 0.0:
		Fx.streak(ci, Vector2(-44 * _flip, 0), Vector2(4 * _flip, -2), 9.0, Color(RED, 0.45 * a0))
	# 첫 타: 망치 내리찍는 짧은 주황 호
	_arc(ci, t - T_HIT1 + 0.08, 0.22, -PI * 0.7, PI * 0.15, 22.0, 22.0, Vector2(6 * _flip, -6), 7.0, ORANGE, GOLD_HI)
	# 첫 타: 금빛 들쭉날쭉 가시 별 + 사방 속도선
	var h := t - T_HIT1
	if h > 0.0 and h < 0.22:
		var p := h / 0.22
		var k := Fx.ease_out(p * 2.5, 2.0)
		var a := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
		for sp: Array in _spikes:
			var d := Vector2.from_angle(float(sp[0]))
			var side := d.orthogonal() * 2.2
			var tip := c + d * float(sp[1]) * k
			Fx.tri(ci, c + side, c - side, tip, Color(GOLD_HI, a), Color(GOLD_HI, a), Color(GOLD, 0.0))
		Fx.glow(ci, c, 14.0 + 10.0 * k, Color(GOLD, a))
		Fx.glow(ci, c, 6.0 + 4.0 * k, Color(1, 1, 1, a))
	if h > 0.0 and h < 0.3:
		for ry: Array in _rays:
			var q := (h - float(ry[2])) / 0.24
			if q <= 0.0 or q >= 1.0:
				continue
			var d := Vector2.from_angle(float(ry[0]))
			var s0 := 8.0 + float(ry[1]) * Fx.ease_out(q, 2.0)
			Fx.streak(ci, c + d * s0 * 0.55, c + d * s0, 1.4, Color(ORANGE, 1.0 - q))
	# 고리를 비스듬히 가르는 섬광
	var sl := t - T_HIT1 - 0.08
	if sl > 0.0 and sl < 0.25:
		var p := sl / 0.25
		var d := Vector2(0.8 * _flip, -0.6).normalized()
		var len := 22.0 * Fx.ease_out(p * 2.0, 2.0)
		Fx.streak(ci, c - d * len, c + d * len, 2.2, Color(1.0, 0.7, 0.35, 1.0 - p))
	# 첫 타 고리의 빛 + 떠오르는 불티
	var r1 := t - T_HIT1 - 0.06
	if r1 > 0.0 and r1 < 0.5:
		var p := r1 / 0.5
		Fx.ring(ci, c, 15.0 + 3.0 * p, 3.0, Color(ORANGE, 0.5 * (1.0 - p)))
	for e: Array in _embers:
		var lt := t - T_HIT1
		if lt <= 0.0 or lt > float(e[2]):
			continue
		var q := lt / float(e[2])
		var pos: Vector2 = c + (e[0] as Vector2) * Vector2(_flip, 1) + (e[1] as Vector2) * lt
		Fx.glow(ci, pos, float(e[3]) * 2.0, Color(ORANGE, 1.0 - q))
	# 웅크림: 머리 둘레 붉은 기운
	var w := t - T_INK - 0.15
	if w > 0.0 and w < 0.3:
		Fx.glow(ci, Vector2(-2 * _flip, -22), 9.0, Color(RED, 0.45 * sin(w / 0.3 * PI)))
	# 마무리: 뒤에서 앞으로 쏟아지는 금빛 가로 속도선
	var b := t - T_FIN
	for s: Array in _speed:
		var q := (b + 0.06 - float(s[2])) / 0.3
		if q <= 0.0 or q >= 1.0:
			continue
		var x1 := lerpf(-30.0, 40.0, Fx.ease_out(q, 2.0)) * _flip
		var y := float(s[0])
		Fx.streak(ci, Vector2(x1 - float(s[1]) * _flip, y), Vector2(x1, y), 1.3, Color(GOLD_HI, 0.85 * (1.0 - q)))
	# 마무리: 큰 붉은 폭발 구 + 흰 심
	if b > 0.0 and b < 0.7:
		var p := b / 0.7
		var grow := Fx.ease_out(p * 2.0, 2.0)
		var a := 1.0 - clampf((p - 0.45) / 0.55, 0.0, 1.0)
		Fx.glow(ci, c, 16.0 + 22.0 * grow, Color(RED, 0.9 * a))
		Fx.glow(ci, c, 10.0 + 10.0 * grow, Color(1.0, 0.35, 0.15, 0.8 * a))
		var core := 1.0 - clampf(p / 0.35, 0.0, 1.0)
		Fx.glow(ci, c, 7.0, Color(1, 0.95, 0.8, core))
		Fx.streak(ci, c - Vector2(14, 0), c + Vector2(14, 0), 3.0, Color(1, 0.95, 0.8, core))
		var rot := 1.25 * _flip
		Fx.ring(ci, c, 20.0 + 10.0 * grow, 1.4, Color(1, 1, 1, 0.45 * a), 0.32, rot + p * 0.4 * _flip)
	# 마무리: 아래에서 위로 크게 올려치는 크림빛 초승달
	_arc(ci, t - T_FIN - 0.02, 0.42, PI * 0.95, PI * 0.05, 30.0, 16.0, Vector2(4 * _flip, 2), 7.0, CREAM, GOLD_HI)
