class_name SodaVfx
extends FxNode
## E.G.O 소다 (홍루) 연출. 사용자 제공 각성 영상의 흐름을 참고해 절차적으로 새로 그린 게임 오리지널 연출
## (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  화면이 보랏빛으로 물들고, 홍루의 실루엣이 초록·하늘·분홍·주황·노랑으로 색을 바꾸며 번갈아 나타난다
##  0.55  무지개 거품 고리가 몸을 감싸고 분홍 탄산 거품이 터진다 (회복)
##  0.80  짙은 초록 그물을 크게 휘둘러 대상에게 내리친다 (그물 속 주황 점)
##  1.00  대상에서 무지개 고리 + 분홍 거품 폭발 + 보라 액체가 튐 (치명타면 노란 별 폭발이 더 크게)
##  내내  보라 거품이 떠오른다

const PURPLE := Color(0.62, 0.3, 0.95)
const PINK := Color(1.0, 0.55, 0.9)
const NET := Color(0.16, 0.35, 0.24)
const ORANGE := Color(1.0, 0.55, 0.15)
const YELLOW := Color(1.0, 0.92, 0.3)
const WHITE := Color(1.0, 1.0, 1.0)
const RAINBOW := [Color(1.0, 0.3, 0.35), Color(1.0, 0.6, 0.15), Color(1.0, 0.95, 0.3), Color(0.35, 1.0, 0.5), Color(0.3, 0.85, 1.0), Color(0.4, 0.5, 1.0), Color(0.95, 0.4, 1.0)]
const SILHOUETTE := [Color(0.2, 0.75, 0.3), Color(0.35, 0.85, 1.0), Color(1.0, 0.25, 0.85), Color(1.0, 0.45, 0.2), Color(1.0, 0.8, 0.2), Color(0.3, 0.9, 0.6)]
const T_RING := 0.55
const T_SWING := 0.8
const T_HIT := 1.0
var facing := Vector2.RIGHT
var caster := Vector2.ZERO  ## 대상 기준 시전자 위치
var has_target := true
var crit := false  ## 치명타면 폭발을 더 크게 (dante 가 spawn 뒤 정함)
var _bubbles: Array = []  ## [가로, 세로 시작, 속도, 크기, 지연]
var _fizz: Array = []     ## [각도, 속도, 크기, 시작]
var _splash: Array = []   ## 보라 액체 [각도, 속도, 크기]
var _fired := {}
var _ghost_i := 0


static func spawn(parent: Node, from: Vector2, at: Vector2, dir: Vector2, target: bool) -> SodaVfx:
	var v := SodaVfx.new()
	v.life = 1.9
	v.global_position = at + Vector2(0, -6)
	v.caster = from - at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v.has_target = target
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 26:
		_bubbles.append([randf_range(-90.0, 90.0), randf_range(-10.0, 30.0), randf_range(20.0, 60.0), randf_range(1.5, 4.0), randf_range(0.0, 1.2)])
	for i in 50:
		_fizz.append([randf() * TAU, randf_range(20.0, 80.0), randf_range(1.0, 2.6), T_RING if i < 22 else T_HIT])
	for i in 14:
		_splash.append([-PI * 0.5 + randf_range(-1.4, 1.4), randf_range(30.0, 80.0), randf_range(3.0, 7.0)])


func _shake(v: float) -> void:
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if cam and cam.has_method("shake"):
		cam.call("shake", v)


func _update(_delta: float) -> void:
	# 색을 바꾸며 번갈아 나타나는 실루엣
	var due := int(t / 0.09)
	while _ghost_i <= due and _ghost_i < SILHOUETTE.size():
		var col: Color = SILHOUETTE[_ghost_i]
		var off := Vector2(randf_range(-14.0, 14.0), randf_range(-4.0, 4.0))
		Fx.ghosts(get_parent(), SinnerArt.strike_frames("hong_lu").get_frame_texture("strike", mini(_ghost_i, 3)), global_position + caster + off + facing * 16.0, facing, Color(col, 0.9), 1, 0.0)
		_ghost_i += 1
	if t >= T_RING and not _fired.has("ring"):
		_fired["ring"] = true
		_shake(2.0)
		Gfx.flash(get_parent(), global_position + caster, PINK, 1.2, 1.6, 0.25)
	if has_target and t >= T_HIT and not _fired.has("hit"):
		_fired["hit"] = true
		_shake(7.0 if crit else 4.0)
		Gfx.flash(get_parent(), global_position, YELLOW if crit else PURPLE, 2.4 if crit else 1.6, 2.6 if crit else 1.8, 0.35)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position, 64.0 if crit else 40.0, 0.03 if crit else 0.02, 0.4)


func _rainbow_ring(ci: CanvasItem, c: Vector2, r: float, w: float, a: float, rot: float) -> void:
	var n: int = RAINBOW.size()
	for k in n:
		var col: Color = RAINBOW[k]
		var a0 := rot + k * TAU / n
		var pts := Fx.arc_points(c, r, a0, a0 + TAU / n + 0.05, 6)
		for i in pts.size() - 1:
			Fx.streak(ci, pts[i], pts[i + 1], w, Color(col, a))


func _net_pos() -> Vector2:
	## 그물 머리 위치: 시전자 머리 위에서 큰 호를 그리며 대상 위로 내려온다
	var q := clampf((t - T_SWING) / (T_HIT - T_SWING), 0.0, 1.0)
	var top := caster + Vector2(-facing.x * 10.0, -50.0)
	var end := Vector2(0, -4)
	var mid := (top + end) * 0.5 + Vector2(0, -36)
	var e := Fx.ease_out(q, 2.0)
	return top.lerp(mid, e).lerp(mid.lerp(end, e), e)


func _draw_base() -> void:
	# 보랏빛 화면
	var vq := clampf(t / 0.3, 0.0, 1.0) * (1.0 - clampf((t - 1.25) / 0.5, 0.0, 1.0))
	if vq > 0.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.55, 0.3, 0.85, 0.28 * vq))
	# 짙은 초록 그물 (그물코 무늬, 일반 블렌드라 어두운 색이 보인다)
	var sq := (t - T_SWING) / (T_HIT + 0.25 - T_SWING)
	if sq > 0.0 and sq < 1.0:
		var a := 1.0 - maxf(0.0, sq - 0.7) / 0.3
		var c := _net_pos()
		var r := 14.0
		var hand := caster + Vector2(facing.x * 4.0, -12.0)
		draw_line(hand, c, Color(0.1, 0.2, 0.14, a), 1.5)
		Fx.ellipse(self, c, r, Color(NET, 0.85 * a), 0.8)
		for k in 5:
			var off := (k - 2) * 5.0
			draw_line(c + Vector2(off, -r * 0.75), c + Vector2(off * 0.8, r * 0.75), Color(0.45, 0.7, 0.5, 0.8 * a), 1.0)
			draw_line(c + Vector2(-r, off * 0.75), c + Vector2(r, off * 0.6), Color(0.45, 0.7, 0.5, 0.8 * a), 1.0)
		for k in 6:
			draw_circle(c + Vector2(cos(k * 1.7) * r * 0.55, sin(k * 2.3) * r * 0.45), 1.5, Color(ORANGE, a))
	# 보라 액체가 튐 (어두운 보라 방울 + 밝은 테두리)
	var hq := (t - T_HIT) / 0.8
	if has_target and hq > 0.0 and hq < 1.0:
		var a := 1.0 - hq
		for s: Array in _splash:
			var d := Vector2(cos(float(s[0])), sin(float(s[0])))
			var p := d * float(s[1]) * Fx.ease_out(hq) + Vector2(0, 80.0 * hq * hq)
			var r := float(s[2]) * (1.0 - hq * 0.5)
			draw_circle(p, r, Color(0.35, 0.08, 0.55, 0.9 * a))
			draw_arc(p, r, 0.0, TAU, 10, Color(0.85, 0.6, 1.0, a), 1.0)
		Fx.ellipse(self, Vector2(0, 12), 26.0 + 20.0 * hq, Color(0.4, 0.1, 0.6, 0.5 * a), 0.25)


func draw_glow(ci: CanvasItem) -> void:
	# 떠오르는 보라 거품
	for b: Array in _bubbles:
		var q := (t - float(b[4])) / 0.8
		if q <= 0.0 or q >= 1.0:
			continue
		var p := caster * 0.5 + Vector2(float(b[0]), float(b[1]) - float(b[2]) * q)
		Fx.ring(ci, p, float(b[3]), 1.0, Color(PINK.lerp(PURPLE, fmod(float(b[0]), 1.0)), 0.8 * (1.0 - q)), 1.0)
	# 몸을 감싸는 무지개 거품 고리 + 분홍 탄산 (회복)
	var rq := (t - T_RING) / 0.5
	if rq > 0.0 and rq < 1.0:
		var a := 1.0 - rq
		var g := Fx.ease_out(minf(1.0, rq * 3.0))
		var c := caster + Vector2(0, -10)
		_rainbow_ring(ci, c, 26.0 * g, 2.5 * a, a, t * 4.0)
		Fx.glow(ci, c, 22.0 * g, Color(PINK, 0.4 * a))
		Fx.glow(ci, c, 8.0 * g, Color(WHITE, 0.8 * a))
	# 그물이 지나는 무지개 궤적
	var sq := (t - T_SWING) / (T_HIT - T_SWING)
	if sq > 0.0 and sq < 1.4:
		var a := clampf(1.4 - sq, 0.0, 1.0)
		var p := _net_pos()
		Fx.glow(ci, p, 16.0, Color(PURPLE, 0.5 * a))
		for k in 4:
			var col: Color = RAINBOW[(k * 2) % RAINBOW.size()]
			Fx.streak(ci, p + Vector2(0, k * 2.0 - 3.0), p + (caster * 0.25 + Vector2(-facing.x * 20.0, 10.0)) * 0.4 + Vector2(0, k * 2.0 - 3.0), 1.5, Color(col, 0.7 * a))
	# 대상: 무지개 고리 + 분홍 거품 폭발 (치명타면 노란 별 폭발)
	var hq := (t - T_HIT) / 0.6
	if has_target and hq > 0.0 and hq < 1.0:
		var a := 1.0 - hq
		var g := Fx.ease_out(minf(1.0, hq * 3.0))
		var big := 1.6 if crit else 1.0
		_rainbow_ring(ci, Vector2.ZERO, 30.0 * g * big, 3.0 * a, a, -t * 3.0)
		_rainbow_ring(ci, Vector2.ZERO, 18.0 * g * big, 1.5 * a, a, t * 5.0)
		Fx.glow(ci, Vector2.ZERO, 34.0 * g * big, Color(PINK, 0.6 * a))
		Fx.glow(ci, Vector2.ZERO, 14.0 * g * big, Color(WHITE, a))
		if crit:
			Fx.star(ci, Vector2.ZERO, 44.0 * g, Color(YELLOW, a))
			for k in 16:
				var d := Vector2.RIGHT.rotated(k * TAU / 16.0)
				Fx.streak(ci, d * 10.0 * g, d * 60.0 * g, 2.5 * a, Color(YELLOW.lerp(WHITE, float(k % 2)), a))
	# 분홍 탄산 거품 (회복 때 시전자, 타격 때 대상에서 튀어 오름)
	for f: Array in _fizz:
		var st := float(f[3])
		if st == T_HIT and not has_target:
			continue
		var q := (t - st) / 0.7
		if q <= 0.0 or q >= 1.0:
			continue
		var c := caster + Vector2(0, -10) if st == T_RING else Vector2.ZERO
		var d := Vector2.RIGHT.rotated(float(f[0]))
		var p := c + d * float(f[1]) * Fx.ease_out(q) + Vector2(0, -20.0 * q)
		var col: Color = PINK if int(float(f[0]) * 10.0) % 3 != 0 else RAINBOW[int(float(f[0]) * 7.0) % RAINBOW.size()]
		ci.draw_circle(p, float(f[2]) * (1.0 - q * 0.5), Color(col, 1.0 - q))
