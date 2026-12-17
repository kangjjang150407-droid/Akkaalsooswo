class_name RicardoBurstVfx
extends FxNode
## 리카르도 강력한 공격 연출. 사용자 제공 영상(Skill 8)의 흐름을 참고해 절차적으로 새로 그린 게임 오리지널 연출
## (영상·원작 이미지는 게임에 넣지 않음):
##  예고 (delay 초): 웅크린 리카르도 몸에 보라 기운이 모이고 둘레로 보라 빛살이 빨려 들며 분홍 번개가 튄다. 바닥에 공격 범위 보라 원
##  발동: 앞쪽 땅을 내리치며 화면이 보랏빛으로 물들고 큰 흰·노란 폭발 + 노란 바닥 충격 고리 + 흙먼지 (크게 흔들림)
##  +0.20  범위 곳곳에서 보라 불꽃 기둥이 솟는다 (각진 불꽃, 검보라 속)
##  +0.45  위에서 분홍 번개가 내리꽂힌다, 돌 조각

const PURPLE := Color(0.65, 0.2, 1.0)
const MAGENTA := Color(1.0, 0.25, 0.9)
const PINK := Color(1.0, 0.4, 0.6)
const WHITE := Color(1.0, 0.97, 0.85)
const YELLOW := Color(1.0, 0.85, 0.35)
var radius := 70.0
var delay := 0.45
var caster := Vector2.ZERO  ## 폭발 중심에서 본 리카르도 위치 (기운은 리카르도 몸에 모인다)
var _pull: Array = []    ## 빨려 드는 빛살 [각도, 거리]
var _pillars: Array = [] ## 불꽃 기둥 [위치, 높이, 지연]
var _rocks: Array = []
var _dust: Array = []
var _bolt := PackedVector2Array()
var _fired := {}


static func spawn(parent: Node, at: Vector2, r: float, d: float, caster_off: Vector2 = Vector2.ZERO) -> RicardoBurstVfx:
	var v := RicardoBurstVfx.new()
	v.caster = caster_off
	v.radius = r
	v.delay = d
	v.life = d + 1.5
	v.global_position = at
	v.z_index = 22
	v._build()
	parent.add_child(v)
	return v


func _build() -> void:
	for i in 12:
		_pull.append([randf() * TAU, randf_range(30.0, 60.0)])
	for i in 9:
		var a := randf() * TAU
		var rr := sqrt(randf()) * radius * 0.85
		_pillars.append([Vector2(cos(a) * rr, sin(a) * rr * 0.45), randf_range(26.0, 50.0), randf() * 0.25])
	for i in 14:
		_rocks.append([randf_range(-PI * 0.9, -PI * 0.1), randf_range(50.0, 120.0), randf_range(1.5, 3.2), randf() * TAU])
	for i in 10:
		_dust.append([randf() * TAU, randf_range(20.0, radius), randf_range(7.0, 12.0)])
	var p := Vector2(randf_range(-20, 20), -160)
	_bolt.append(p)
	for k in 8:
		p += Vector2(randf_range(-10, 10), 20)
		_bolt.append(p)


func _update(_delta: float) -> void:
	if t >= delay and not _fired.has("boom"):
		_fired["boom"] = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", 6.0)
		Gfx.flash(get_parent(), global_position + Vector2(0, -12), YELLOW, 2.0, 2.4, 0.4)
		if Gfx.high:
			Shockwave.spawn(get_parent(), global_position, radius, 0.02, 0.45)
	if t >= delay + 0.45 and not _fired.has("bolt"):
		_fired["bolt"] = true
		Gfx.flash(get_parent(), global_position + Vector2(0, -20), MAGENTA, 1.4, 1.6, 0.3)


func _draw_base() -> void:
	var q := t - delay
	# 예고 범위 (바닥 보라 원)
	if q < 0.0:
		var a := t / maxf(0.01, delay)
		Fx.ellipse(self, Vector2.ZERO, radius, Color(0.4, 0.1, 0.6, 0.18 + 0.12 * a), 0.45)
	# 보랏빛 화면
	var sq := q / 0.9
	if sq > 0.0 and sq < 1.0:
		draw_rect(Rect2(-420, -260, 840, 520), Color(0.3, 0.05, 0.4, 0.45 * sin(PI * sq)))
	# 흙먼지
	for d: Array in _dust:
		var dq := q / 1.0
		if dq <= 0.0 or dq >= 1.0:
			continue
		var dir := Vector2.RIGHT.rotated(float(d[0]))
		var p := Vector2(dir.x * float(d[1]), dir.y * float(d[1]) * 0.45) * (0.6 + dq * 0.5) + Vector2(0, -4.0 * dq)
		draw_circle(p, float(d[2]) * (0.6 + dq * 0.6), Color(0.5, 0.42, 0.3, 0.5 * (1.0 - dq)))
	# 보라 불꽃 기둥의 검보라 속
	for pl: Array in _pillars:
		var pq := (q - 0.2 - float(pl[2])) / 0.7
		if pq <= 0.0 or pq >= 1.0:
			continue
		var base: Vector2 = pl[0]
		var h := float(pl[1]) * Fx.ease_out(minf(1.0, pq * 4.0)) * (1.0 - pq * 0.3)
		var tl := base.x / maxf(1.0, radius) * h * 0.6  # 가운데서 바깥으로 부채꼴로 기운다
		draw_colored_polygon(PackedVector2Array([base + Vector2(-7, 0), base + Vector2(-4 + tl * 0.6, -h * 0.6), base + Vector2(-1 + tl, -h), base + Vector2(3 + tl * 0.7, -h * 0.7), base + Vector2(7, 0)]), Color(0.12, 0.02, 0.2, 0.85 * (1.0 - pq)))
	# 돌 조각
	for r: Array in _rocks:
		var rq := q / 0.9
		if rq <= 0.0 or rq >= 1.0:
			continue
		var dir := Vector2.RIGHT.rotated(float(r[0]))
		var p := Vector2(0, -8) + dir * float(r[1]) * Fx.ease_out(rq) + Vector2(0, 80.0 * rq * rq)
		var s := float(r[2])
		var rot := float(r[3]) + rq * 9.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(s, 0).rotated(rot), p + Vector2(0, s * 0.8).rotated(rot), p + Vector2(-s, 0).rotated(rot), p + Vector2(0, -s * 0.7).rotated(rot)]), Color(0.42, 0.36, 0.3, 1.0 - rq * rq))


func _jag(ci: CanvasItem, pts: PackedVector2Array, col: Color, w: float) -> void:
	var j := PackedVector2Array()
	for p: Vector2 in pts:
		j.append(p + Vector2(randf_range(-1.5, 1.5), randf_range(-1.5, 1.5)))
	ci.draw_polyline(j, col, w + 1.5, true)
	ci.draw_polyline(j, Color(1.0, 0.9, 1.0, col.a), w * 0.5, true)


func draw_glow(ci: CanvasItem) -> void:
	var q := t - delay
	var chest := caster + Vector2(0, -18)
	# 예고: 보라 기운이 모이고 빛살이 빨려 듦, 분홍 번개가 튐
	if q < 0.0:
		var a := t / maxf(0.01, delay)
		Fx.glow(ci, chest, 14.0 + 26.0 * a, Color(PURPLE, 0.5 + 0.4 * a))
		Fx.ring(ci, chest, 16.0 + 8.0 * a, 2.0, Color(PURPLE.lightened(0.3), 0.35 * a))
		Fx.ring(ci, chest, 14.0 - 6.0 * a, 1.5, Color(MAGENTA, a))
		for p: Array in _pull:
			var d := Vector2.RIGHT.rotated(float(p[0]))
			var dist := float(p[1]) * (1.0 - a)
			Fx.streak(ci, chest + d * (dist + 8.0), chest + d * dist, 1.5, Color(PURPLE, a))
		if randf() < 0.5:
			var b := PackedVector2Array([chest])
			var dir := Vector2.RIGHT.rotated(randf() * TAU)
			for k in 4:
				b.append(b[k] + dir * 8.0 + Vector2(randf_range(-4, 4), randf_range(-4, 4)))
			_jag(ci, b, Color(PINK, 0.8), 1.0)
		Fx.ring(ci, Vector2.ZERO, radius, 1.5, Color(PURPLE, 0.4 + 0.4 * a), 0.45)
		return
	# 큰 흰·노란 폭발 + 노란 바닥 충격 고리
	var bq := q / 0.5
	if bq < 1.0:
		var a := 1.0 - bq
		var g := Fx.ease_out(minf(1.0, bq * 3.0))
		Fx.glow(ci, Vector2(0, -12), 70.0 * g, Color(YELLOW, 0.6 * a))
		Fx.glow(ci, Vector2(0, -12), 34.0 * g, Color(WHITE, a))
		Fx.ellipse(ci, Vector2(0, 0), radius * 1.25 * g, Color(YELLOW, 0.55 * a), 0.22)
		Fx.ellipse(ci, Vector2(0, -1), radius * 0.8 * g, Color(WHITE, 0.7 * a), 0.2)
		Fx.ring(ci, Vector2(0, 2), radius * g, 4.0 * a, Color(YELLOW, a), 0.45)
		Fx.ring(ci, Vector2(0, 2), radius * 0.7 * g, 2.0 * a, Color(WHITE, a), 0.45)
		for k in 12:
			var d := Vector2.RIGHT.rotated(-PI * k / 11.0)
			Fx.streak(ci, Vector2(0, -12) + d * 10.0 * g, Vector2(0, -12) + d * (20.0 + 50.0 * g), 2.0 * a, Color(YELLOW, a))
	# 보라 불꽃 기둥 (각진 불꽃 테두리)
	for pl: Array in _pillars:
		var pq := (q - 0.2 - float(pl[2])) / 0.7
		if pq <= 0.0 or pq >= 1.0:
			continue
		var a := 1.0 - pq
		var base: Vector2 = pl[0]
		var h := float(pl[1]) * Fx.ease_out(minf(1.0, pq * 4.0)) * (1.0 - pq * 0.3)
		var tl := base.x / maxf(1.0, radius) * h * 0.6
		var pts := PackedVector2Array([base + Vector2(-7, 0), base + Vector2(-4 + tl * 0.6, -h * 0.6), base + Vector2(-1 + tl, -h), base + Vector2(3 + tl * 0.7, -h * 0.7), base + Vector2(7, 0)])
		ci.draw_line(base + Vector2(-1, 0), base + Vector2(-1 + tl, -h), Color(PURPLE.lightened(0.4), 0.7 * a), 1.0)
		ci.draw_polyline(pts, Color(MAGENTA, a), 2.0, true)
		Fx.glow(ci, base + Vector2(tl * 0.5, -h * 0.5), 12.0, Color(PURPLE, 0.6 * a))
		for k in 3:
			var fq := randf()
			var fp := base + Vector2(randf_range(-6, 6) + tl * fq, -h * fq)
			ci.draw_rect(Rect2(fp, Vector2(2, 3)), Color(MAGENTA, a))
	# 위에서 내리꽂히는 분홍 번개
	var lq := (q - 0.45) / 0.5
	if lq > 0.0 and lq < 1.0:
		var a := 1.0 - lq
		_jag(ci, _bolt, Color(PINK, a), 2.5)
		Fx.glow(ci, _bolt[_bolt.size() - 1], 20.0, Color(MAGENTA, 0.6 * a))
