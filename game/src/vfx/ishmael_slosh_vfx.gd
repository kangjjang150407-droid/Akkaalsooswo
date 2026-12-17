class_name IshmaelSloshVfx
extends FxNode
## 부식성 점액 타격 (로보토미 E.G.O::출렁임 이스마엘) 연출. 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  어두운 실루엣 잔상을 남기며 달려들고, 치켜든 몽둥이에서 초록 점액이 뚝뚝 떨어진다
##  0.28  거대한 초록 점액 초승달로 내려친다: 화면이 초록으로 번쩍, 울퉁불퉁한 두꺼운 점액 호(밝은 테두리)
##        + 호를 따라 점액 방울 고리, 대상에서 주황 불똥·노란 별 + 진동 폭발의 노란 떨림 고리, 크게 흔들림
##  0.40  점액 물보라: 초록 덩어리와 거품 고리가 사방으로 튀었다가 떨어진다
##  0.55  바닥에 점액 웅덩이가 퍼지고 초록 점액 줄기 넷이 솟구쳤다가 무너진다
##  끝으로 점액 방울이 뚝뚝 떨어지고 웅덩이가 스며든다

const SLIME := Color(0.18, 0.82, 0.52)
const SLIME_DK := Color(0.06, 0.4, 0.26)
const SLIME_HI := Color(0.6, 1.0, 0.8)
const ORANGE := Color(1.0, 0.55, 0.12)
const YELLOW := Color(1.0, 0.86, 0.3)
const TREMOR := Color(0.91, 0.78, 0.29)
const T_SLAM := 0.28
const T_SPLASH := 0.4
const T_RISE := 0.55
var facing := Vector2.RIGHT
var dash := 34.0
var _blobs: Array = []    ## [각도, 속도, 크기, 지연]
var _bubbles: Array = []  ## [호 위치(0~1), 바깥 거리, 크기]
var _sparks: Array = []   ## [각도, 속도, 길이]
var _tendrils: Array = [] ## [앞 위치, 높이, 휨, 지연]
var _drips: Array = []    ## [앞 위치, 지연]
var _fired := {}


static func spawn(parent: Node, at: Vector2, dir: Vector2, dash_v: float) -> IshmaelSloshVfx:
	var v := IshmaelSloshVfx.new()
	v.life = 1.8
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.dash = dash_v
	v.z_index = 22
	v._build()
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_is_slosh", "ready"), at + v.facing * dash_v, v.facing, Color(0.1, 0.3, 0.25, 0.8), 4, 10.0)
	return v


func _build() -> void:
	for i in 26:
		_blobs.append([randf_range(-PI * 0.95, -PI * 0.05), randf_range(40.0, 110.0), randf_range(1.5, 4.0), randf() * 0.08])
	for i in 14:
		_bubbles.append([randf(), randf_range(-6.0, 10.0), randf_range(1.5, 3.5)])
	for i in 14:
		_sparks.append([randf() * TAU, randf_range(30.0, 90.0), randf_range(2.0, 6.0)])
	for i in 4:
		_tendrils.append([float(i) * 9.0 - 10.0, randf_range(18.0, 32.0), randf_range(-6.0, 6.0), float(i) * 0.04])
	for i in 8:
		_drips.append([randf_range(-20.0, 24.0), T_SPLASH + randf() * 0.8])


## 앞 방향 기준 좌표 (x: 앞, y: 아래)
func _p(x: float, y: float) -> Vector2:
	return facing * x + Vector2(-facing.y, facing.x) * y * (1.0 if facing.x >= 0.0 else -1.0) + Vector2(0, -10)


func _target() -> Vector2:
	return _p(dash + 14.0, 0.0)


func _ground() -> Vector2:
	return _target() + Vector2(0, 24)


func _update(_delta: float) -> void:
	if t >= T_SLAM and not _fired.has("slam"):
		_fired["slam"] = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 4.5)
		Gfx.flash(get_parent(), global_position + _target(), SLIME, 1.5, 1.8, 0.35)


## 울퉁불퉁한 점액 호 (반지름이 들쭉날쭉)
func _slime_arc(ci: CanvasItem, c: Vector2, r: float, a0: float, a1: float, width: float, col: Color, wob: float) -> void:
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var n := 30
	for k in n + 1:
		var f := float(k) / n
		var ang := lerpf(a0, a1, f)
		var rr := r + sin(f * 23.0 + t * 9.0) * wob
		pts.append(c + Vector2.RIGHT.rotated(ang) * rr)
		ws.append(width * sin(PI * f) * (0.55 + 0.45 * f) + 1.0 + absf(sin(f * 17.0)) * wob * 0.6)
		cs.append(col)
	Fx.ribbon(ci, pts, ws, cs)


func _arc_angles() -> Array:
	var sgn := 1.0 if facing.x >= 0.0 else -1.0
	var a0 := facing.angle() - PI * 1.05 * sgn
	return [a0, a0 + PI * 1.25 * sgn]


func _draw_base() -> void:
	# 화면 초록 번쩍
	var gq := (t - T_SLAM) / 0.3
	if gq > 0.0 and gq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.04, 0.3, 0.18, 0.35 * (1.0 - gq)))
	# 치켜든 몽둥이에서 떨어지는 방울
	if t < T_SLAM:
		for k in 3:
			var q := fmod(t * 3.0 + k * 0.33, 1.0)
			var p := _p(4.0 + k * 3.0, -30.0 + 24.0 * q)
			draw_circle(p, 1.2, Color(SLIME, 1.0 - q))
	# 바닥 점액 웅덩이
	var pq := (t - T_SLAM) / 1.4
	if pq > 0.0 and pq < 1.0:
		var g := Fx.ease_out(minf(1.0, pq * 4.0))
		var a := 1.0 - clampf((pq - 0.6) / 0.4, 0.0, 1.0)
		Fx.ellipse(self, _ground(), 30.0 * g, Color(SLIME_DK, 0.75 * a), 0.22)
		Fx.ellipse(self, _ground() + Vector2(0, -1), 22.0 * g, Color(SLIME, 0.55 * a), 0.2)
		Fx.ring(self, _ground(), 30.0 * g, 1.2, Color(SLIME_HI, 0.6 * a), 0.22)
	# 점액 초승달 몸통 (어두운 층)
	var cq := (t - T_SLAM + 0.08) / 0.55
	if cq > 0.0 and cq < 1.0:
		var aa: Array = _arc_angles()
		var sweep := Fx.ease_out(minf(1.0, cq * 4.0))
		_slime_arc(self, _p(dash * 0.35, 2.0), 38.0 + 4.0 * cq, float(aa[0]), lerpf(float(aa[0]), float(aa[1]), sweep), 16.0, Color(SLIME_DK, 0.85 * (1.0 - cq)), 3.0)
	# 솟구치는 점액 줄기
	for td: Array in _tendrils:
		var q := (t - T_RISE - float(td[3])) / 0.7
		if q <= 0.0 or q >= 1.0:
			continue
		var h := float(td[1]) * sin(PI * minf(1.0, q * 1.4))
		var base := _ground() + facing * float(td[0])
		var pts := PackedVector2Array()
		var ws := PackedFloat32Array()
		var cs := PackedColorArray()
		for k in 9:
			var f := float(k) / 8.0
			pts.append(base + Vector2(float(td[2]) * f * f, -h * f))
			ws.append(5.0 * (1.0 - f) + 1.0)
			cs.append(Color(SLIME.lerp(SLIME_HI, f * 0.6), 0.95 * (1.0 - q * q)))
		Fx.ribbon(self, pts, ws, cs)
		draw_circle(pts[pts.size() - 1], 2.0, Color(SLIME_HI, 1.0 - q))
	# 점액 덩어리 (중력)
	for b: Array in _blobs:
		var q := (t - T_SPLASH - float(b[3])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(b[0]))
		var p := _target() + d * float(b[1]) * Fx.ease_out(q) + Vector2(0, 70.0 * q * q)
		draw_circle(p, float(b[2]) * (1.0 - q * 0.4), Color(SLIME, 1.0 - q * q))
		draw_circle(p + Vector2(-0.6, -0.6), float(b[2]) * 0.4, Color(SLIME_HI, 0.8 * (1.0 - q)))
	# 떨어지는 방울
	for dr: Array in _drips:
		var q := (t - float(dr[1])) / 0.4
		if q <= 0.0 or q >= 1.0:
			continue
		draw_circle(_target() + facing * float(dr[0]) + Vector2(0, -16.0 + 40.0 * q * q), 1.3, Color(SLIME, 1.0 - q))


func draw_glow(ci: CanvasItem) -> void:
	var tg := _target()
	# 어두운 돌진 줄기
	var dq := t / 0.25
	if dq < 1.0:
		for k in 3:
			Fx.streak(ci, _p(-14.0, float(k - 1) * 5.0), _p(dash * Fx.ease_out(dq), float(k - 1) * 5.0), (2.6 - k * 0.6) * (1.0 - dq), Color(SLIME_DK, 0.7 * (1.0 - dq)))
	# 점액 초승달: 빛나는 몸 + 밝은 테두리 + 호를 따라 거품 고리
	var cq := (t - T_SLAM + 0.08) / 0.45
	if cq > 0.0 and cq < 1.0:
		var a := 1.0 - cq
		var aa: Array = _arc_angles()
		var sweep := Fx.ease_out(minf(1.0, cq * 4.0))
		var a1 := lerpf(float(aa[0]), float(aa[1]), sweep)
		var c := _p(dash * 0.35, 2.0)
		_slime_arc(ci, c, 38.0, float(aa[0]), a1, 9.0 * a, Color(SLIME, 0.85 * a), 2.0)
		_slime_arc(ci, c, 44.0, float(aa[0]), a1, 2.0 * a, Color(SLIME_HI, a), 1.0)
		for bb: Array in _bubbles:
			if float(bb[0]) > sweep:
				continue
			var ang := lerpf(float(aa[0]), float(aa[1]), float(bb[0]))
			var p := c + Vector2.RIGHT.rotated(ang) * (46.0 + float(bb[1]) + 8.0 * cq)
			Fx.ring(ci, p, float(bb[2]), 0.8, Color(SLIME_HI, a), 0.8, 0.0, 12)
	# 내려친 자리: 주황 불똥 + 노란 별 + 진동 폭발 떨림 고리 + 파열 빛
	var sq := (t - T_SLAM) / 0.45
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - sq
		var g := Fx.ease_out(minf(1.0, sq * 3.0))
		Fx.glow(ci, tg, 36.0 * g, Color(SLIME, 0.6 * a))
		Fx.glow(ci, tg, 16.0 * g, Color(ORANGE, 0.8 * a))
		Fx.star(ci, tg, 18.0 * g, Color(YELLOW, a))
		for k in 3:  # 진동 폭발: 노란 떨림 고리
			var r := 10.0 + 34.0 * Fx.ease_out(clampf(sq * 1.5 - k * 0.15, 0.0, 1.0))
			Fx.ring(ci, tg + Vector2(sin(t * 80.0 + k) * 1.5, 0), r, 1.6 * a, Color(TREMOR, 0.8 * a), 0.9)
		for k in 6:  # 파열: 청록 빛 조각
			var d := Vector2.RIGHT.rotated(TAU * k / 6.0 + 0.5)
			Fx.shard(ci, tg + d * 14.0 * g, d, 4.0 * a + 1.0, Color(0.3, 0.85, 0.75, a))
	for sp: Array in _sparks:
		var q := (t - T_SLAM) / 0.5
		if q <= 0.0 or q >= 1.0:
			continue
		var d := Vector2.RIGHT.rotated(float(sp[0]))
		var p := tg + d * float(sp[1]) * Fx.ease_out(q) + Vector2(0, 25.0 * q * q)
		Fx.streak(ci, p, p - d * float(sp[2]), 1.4, Color(ORANGE.lerp(YELLOW, q), 1.0 - q))
	# 점액 줄기 끝의 빛
	for td: Array in _tendrils:
		var q := (t - T_RISE - float(td[3])) / 0.7
		if q > 0.0 and q < 1.0:
			var h := float(td[1]) * sin(PI * minf(1.0, q * 1.4))
			Fx.glow(ci, _ground() + facing * float(td[0]) + Vector2(float(td[2]), -h), 6.0, Color(SLIME_HI, 0.6 * (1.0 - q)))
	# 웅덩이 빛
	var pq := (t - T_SLAM) / 1.2
	if pq > 0.0 and pq < 1.0:
		Fx.ellipse(ci, _ground(), 26.0, Color(SLIME, 0.25 * (1.0 - pq)), 0.22)
