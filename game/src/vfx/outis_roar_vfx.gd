class_name OutisRoarVfx
extends FxNode
## 기합 연출 (G사 부장 오티스 인격 카드, 고퀄리티). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  푸른 유령 잔상
##  0.00  금빛 기운이 모이고 금빛 빛줄기가 안으로 빨려들며, 금빛 초승달이 주위를 돈다
##  0.25  금빛 소용돌이 원판 + 바깥의 뾰족한 금빛 불꽃잎 + 밝은 노란 고리 (화면 굴절)
##  0.45  어두운 연기 소용돌이 + 끊긴 먹색 고리 + 불티가 남았다 사라진다

const T_BLAST := 0.25
const GOLD := Color(1.0, 0.78, 0.25)
var radius := 46.0
var _rays: Array = []     ## [각도, 길이]
var _petals: Array = []   ## [각도, 길이, 굵기]
var _fired := 0


static func spawn(parent: Node, at: Vector2, r: float, dir: Vector2) -> OutisRoarVfx:
	var v := OutisRoarVfx.new()
	v.life = 1.15
	v.radius = r
	v.global_position = at
	v.z_index = 6
	for i in 14:
		v._rays.append([randf() * TAU, randf_range(0.7, 1.2)])
	for i in 40:
		v._petals.append([TAU * i / 40.0 + randf_range(-0.05, 0.05), randf_range(0.25, 0.5), randf_range(0.08, 0.16)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_ou_gcorp", "strike"), at, dir if dir.length() > 0.01 else Vector2.RIGHT, Color(0.5, 0.7, 1.0, 0.5))
	return v


func _update(_delta: float) -> void:
	if _fired == 0 and t >= T_BLAST:
		_fired = 1
		Shockwave.spawn(get_parent(), global_position, radius * 1.4, 0.02, 0.5)
		Sparks.burst(get_parent(), global_position, GOLD, 26, 90.0, 260.0, 0.55, Vector2.ZERO, PI, 1.4, Vector2(0, 40), 2.5)
	if _fired == 1 and t >= 0.5:
		_fired = 2
		Sparks.burst(get_parent(), global_position, Color(1.0, 0.5, 0.15), 14, 20.0, 80.0, 0.6, Vector2.UP, PI, 1.0, Vector2(0, -20), 1.5)


## 소용돌이 팔 (중심에서 바깥으로 감기는 나선 띠).
func _spiral(ci: CanvasItem, r: float, rot: float, col: Color, width: float) -> void:
	for arm in 3:
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 25:
			var u := float(k) / 24.0
			var a := rot + arm * TAU / 3.0 + u * 2.6
			pts.append(Vector2.from_angle(a) * r * u * Vector2(1.0, 0.85))
			ws.append(width * sin(u * PI) + 0.3)
			cs.append(Color(col, col.a * sin(u * PI)))
		Fx.ribbon(ci, pts, ws, cs)


func _draw_base() -> void:
	var d := t - 0.45  # 어두운 연기 소용돌이 + 끊긴 먹색 고리
	if d <= 0.0:
		return
	var p := clampf(d / 0.7, 0.0, 1.0)
	var a := sin(p * PI)
	var r := radius * (1.1 + 0.2 * p)
	draw_texture_rect(Fx.glow_tex(), Rect2(-Vector2(r, r), Vector2(r, r) * 2.0), false, Color(0.05, 0.04, 0.04, 0.55 * a))
	_spiral(self, r * 0.9, -t * 5.0, Color(0.03, 0.02, 0.02, 0.6 * a), 10.0)
	for k in 6:
		var a0 := k * TAU / 6.0 + 0.2 + t
		draw_arc(Vector2.ZERO, r, a0, a0 + 0.55, 10, Color(0.02, 0.02, 0.02, 0.9 * a), 2.0, true)


func draw_glow(ci: CanvasItem) -> void:
	var g := clampf(t / T_BLAST, 0.0, 1.0)
	var gf := 1.0 - clampf((t - T_BLAST) / 0.15, 0.0, 1.0)
	if gf > 0.0:
		Fx.glow(ci, Vector2(0, -6), 22.0 + 10.0 * g, Color(GOLD, 0.55 * gf))
		for r: Array in _rays:
			var d := Vector2.from_angle(float(r[0]))
			var outer := radius * float(r[1]) * (1.0 - g * 0.8)
			Fx.streak(ci, d * outer, d * (outer - 10.0), 1.6, Color(GOLD, gf * (0.4 + 0.6 * g)))
		for k in 2:
			var a0 := t * 14.0 + k * PI
			var pts := Fx.arc_points(Vector2(0, -6), 16.0, a0, a0 + 1.6, 14)
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			for i in 15:
				var u := float(i) / 14.0
				ws.append(2.4 * u)
				cs.append(Color(GOLD, gf * u))
			Fx.ribbon(ci, pts, ws, cs)
	var b := t - T_BLAST
	if b > 0.0 and b < 0.5:
		var p := b / 0.5
		var e := Fx.ease_out(p * 1.6, 3.0)
		var fade := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
		var r := radius * (0.4 + 0.75 * e)
		Fx.glow(ci, Vector2.ZERO, r * 1.1, Color(0.75, 0.55, 0.25, 0.7 * fade))
		_spiral(ci, r * 0.95, t * 7.0, Color(0.95, 0.75, 0.35, 0.8 * fade), 7.0)
		for pt: Array in _petals:
			var d := Vector2.from_angle(float(pt[0]) + t * 0.6)
			var l := r * float(pt[1]) * (0.7 + 0.3 * sin(t * 30.0 + float(pt[0]) * 7.0))
			var side := d.orthogonal() * r * float(pt[2]) * 0.5
			var base := d * r * 0.92
			Fx.tri(ci, base + side, base + d * l, base - side, Color(1.0, 0.75, 0.3, 0.9 * fade), Color(1.0, 0.9, 0.5, 0.0), Color(1.0, 0.75, 0.3, 0.9 * fade))
		Fx.ring(ci, Vector2.ZERO, r * 0.85, 3.5, Color(1.0, 0.95, 0.35, fade))
		Fx.ring(ci, Vector2.ZERO, r * 0.85, 9.0, Color(1.0, 0.85, 0.3, 0.35 * fade))
