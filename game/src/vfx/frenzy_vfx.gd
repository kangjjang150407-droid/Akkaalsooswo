class_name FrenzyVfx
extends FxNode
## 난도질 연출 (콩콩이파 두목 홍루 인격 카드, 고퀄리티). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  비취색 잔상을 남기며 파고든다 (홍루 인격 도트 실루엣을 초록빛으로 겹침)
##  0.00  끝이 뾰족한 붉은 붓터치 베기가 앞으로 꽂힌다
##  0.28  낮게 긋는 붉은 초승달 베기 + 주황 불티 + 바닥 먹선
##  0.50  마무리: 붉은 각진 파편 대폭발 + 긴 가시 광선 + 별 섬광, 화면 굴절
##  0.62  얇은 붉은 고리 + 몸을 가로지르는 검은 칼자국 + 핏조각

const T_HIT1 := 0.08
const T_HIT2 := 0.28
const T_FIN := 0.5
var facing := Vector2.RIGHT
var _shards2: Array = []
var _rays: Array = []     ## [각도, 길이, 굵기]
var _cuts: Array = []     ## [각도, 길이]
var _fired := 0


static func spawn(parent: Node, at: Vector2, dir: Vector2, _tint: Color = Color("#ff3a3a")) -> FrenzyVfx:
	var v := FrenzyVfx.new()
	v.life = 1.0
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.z_index = 21
	for i in 18:
		v._shards2.append([Vector2.from_angle(randf() * TAU), randf_range(30, 80), randf_range(3.0, 7.0), randf() * TAU])
	for i in 6:
		v._rays.append([randf() * TAU, randf_range(38, 70), randf_range(1.5, 3.0)])
	for i in 5:
		v._cuts.append([randf() * TAU, randf_range(26, 40)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hl_kkk", "strike"), at, v.facing, Color(0.35, 0.85, 0.5, 0.55))
	return v


func _update(_delta: float) -> void:
	var fx := get_parent()
	var at := global_position
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
	if _fired == 1 and t >= T_HIT2:
		_fired = 2
		Sparks.burst(fx, at + Vector2(0, 6), Color(1.0, 0.45, 0.1), 14, 70.0, 200.0, 0.45, facing, 0.8, 1.2, Vector2(0, 80), 3.0)
	if _fired == 2 and t >= T_FIN:
		_fired = 3
		Sparks.burst(fx, at, Color(1.0, 0.15, 0.15), 22, 90.0, 280.0, 0.5, Vector2.ZERO, PI, 1.5, Vector2(0, 120), 3.5)
		Shockwave.spawn(fx, at, 52.0, 0.018, 0.4)
		Gfx.hit_stop(get_tree(), 0.07)


func _draw_base() -> void:
	# 바닥 먹선 (두 번째 베기부터)
	var ink := clampf((t - T_HIT2) / 0.06, 0.0, 1.0) * (1.0 - clampf((t - 0.7) / 0.3, 0.0, 1.0))
	if ink > 0.0:
		Fx.streak(self, Vector2(-34, 10) * Vector2(signf(facing.x) if facing.x != 0.0 else 1.0, 1), Vector2(30, 12) * Vector2(signf(facing.x) if facing.x != 0.0 else 1.0, 1), 3.0, Color(0.05, 0.03, 0.04, 0.8 * ink))
	# 마무리 뒤: 몸을 가로지르는 검은 칼자국
	var cf := clampf((t - T_FIN - 0.1) / 0.05, 0.0, 1.0) * (1.0 - clampf((t - 0.8) / 0.2, 0.0, 1.0))
	if cf > 0.0:
		for c: Array in _cuts:
			var d := Vector2.from_angle(float(c[0]))
			Fx.streak(self, -d * float(c[1]), d * float(c[1]), 1.6, Color(0.04, 0.02, 0.03, 0.9 * cf))


func draw_glow(ci: CanvasItem) -> void:
	var red := Color(1.0, 0.12, 0.12)
	var orange := Color(1.0, 0.55, 0.12)
	var side := facing.orthogonal()
	# 1) 붉은 붓터치 베기: 뒤에서 앞으로 꽂히는 뾰족한 띠
	var s1 := Fx.ease_out(t / 0.08, 2.0)
	var f1 := 1.0 - clampf((t - 0.1) / 0.18, 0.0, 1.0)
	if f1 > 0.0:
		var a := -facing * 44.0 + side * 2.0
		var b := a.lerp(facing * 6.0, s1)
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 11:
			var u := float(k) / 10.0
			pts.append(a.lerp(b, u) + side * sin(u * PI) * -3.0)
			ws.append(9.0 * pow(u, 1.6) * (1.0 - pow(u, 8.0)) + 0.5)
			cs.append(Color(red, f1 * (0.3 + 0.7 * u)))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.streak(ci, a.lerp(b, 0.4), b, 2.0, Color(1, 0.8, 0.75, f1))
	# 3) 낮게 긋는 붉은 초승달 베기
	var h2 := t - T_HIT2
	if h2 > 0.0 and h2 < 0.3:
		var p := h2 / 0.3
		var sw := Fx.ease_out(p * 2.5, 2.0)
		var fade := 1.0 - clampf((p - 0.35) / 0.65, 0.0, 1.0)
		var base := facing.angle()
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 17:
			var u := float(k) / 16.0
			var ang := base + lerpf(PI * 0.75, PI * 0.75 - PI * 1.1 * sw, u) * (1.0 if facing.x >= 0.0 else -1.0)
			pts.append(Vector2(cos(ang) * 30.0, sin(ang) * 10.0 + 6.0))
			ws.append(8.0 * pow(u, 0.9))
			cs.append(Color(red, fade * u))
		Fx.ribbon(ci, pts, ws, cs)
		Fx.glow(ci, pts[16], 10.0, Color(orange, fade))
	# 4) 마무리: 붉은 파편 대폭발 + 가시 광선 + 별 섬광
	var hf := t - T_FIN
	if hf > 0.0:
		var p := clampf(hf / 0.22, 0.0, 1.0)
		var e := Fx.ease_out(p, 3.0)
		var burst := 1.0 - p
		if burst > 0.0:
			Fx.glow(ci, Vector2.ZERO, 46.0 * (0.6 + 0.4 * e), Color(0.9, 0.05, 0.05, 0.75 * burst))
			Fx.glow(ci, Vector2.ZERO, 10.0, Color(1.0, 0.5, 0.45, 0.8 * burst))
			for r: Array in _rays:
				var d := Vector2.from_angle(float(r[0]))
				Fx.streak(ci, -d * float(r[1]) * 0.2, d * float(r[1]) * (0.5 + 0.5 * e), float(r[2]) * 1.6, Color(1.0, 0.25, 0.2, burst))
				Fx.streak(ci, Vector2.ZERO, d * float(r[1]) * (0.4 + 0.4 * e), float(r[2]) * 0.5, Color(1, 0.85, 0.8, burst))
			for sh: Array in _shards2:
				var pos := (sh[0] as Vector2) * float(sh[1]) * e * 0.45
				Fx.shard(ci, pos, (sh[0] as Vector2).rotated(float(sh[3]) * 0.3), float(sh[2]), Color(1.0, 0.15, 0.12, burst))
			# 별 섬광 (옆으로 살짝)
			var sp := side * -4.0 + facing * 20.0
			Fx.star(ci, sp, 22.0, Color(1.0, 0.5, 0.45, burst))
		# 5) 얇은 붉은 고리 + 핏조각
		var q := clampf((hf - 0.1) / 0.4, 0.0, 1.0)
		if q > 0.0 and q < 1.0:
			var qa := 1.0 - q
			Fx.ring(ci, Vector2.ZERO, 22.0 + 6.0 * q, 2.2, Color(1.0, 0.18, 0.18, qa), 1.0, 0.0, 48)
			Fx.glow(ci, Vector2.ZERO, 26.0, Color(red, 0.25 * qa))
			for i in 8:
				var sh: Array = _shards2[i]
				var pos := (sh[0] as Vector2) * (24.0 + 10.0 * q) + Vector2(0, 14.0 * q * q)
				Fx.shard(ci, pos, sh[0], 2.5, Color(0.75, 0.05, 0.08, qa))
