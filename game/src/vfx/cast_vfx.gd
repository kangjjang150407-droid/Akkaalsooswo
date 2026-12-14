class_name CastVfx
extends FxNode
## 던져지는 것 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  손끝에 얼음빛 섬광 + 푸른 안개 + 얼음 조각이 흩어진다
##  0.06  얼음빛 도끼가 빙글빙글 돌며 직선으로 날아간다 (도끼 둘레 흰 회전 고리 + 흰 가로 속도선 + 푸른 안개 꼬리)
##  0.42  사거리 끝: 서리 구름 폭발 + 부채꼴로 뻗는 흰 가시 + 얼음 조각

const T_THROW := 0.06
const T_END := 0.42

var to_local_end := Vector2.ZERO  ## 도끼가 멈추는 곳 (이 노드 = 던진 곳 기준)
var _dir := Vector2.RIGHT
var _streaks: Array = []  ## [옆 오프셋, 길이, 지연]
var _crystals: Array = [] ## [방향, 속도, 크기, 회전]
var _spikes: Array = []   ## [각도, 길이]
var _fired := false


static func spawn(parent: Node, from: Vector2, to: Vector2) -> CastVfx:
	var v := CastVfx.new()
	v.life = 1.0
	v.global_position = from
	v.z_index = 7
	v.to_local_end = to - from
	v._dir = v.to_local_end.normalized() if v.to_local_end.length() > 0.01 else Vector2.RIGHT
	for i in 14:
		v._streaks.append([randf_range(-14, 14), randf_range(18, 46), randf_range(0.0, 0.25)])
	for i in 10:
		v._crystals.append([Vector2.from_angle(randf() * TAU), randf_range(25, 55), randf_range(2.5, 4.5), randf() * TAU])
	for i in 18:
		v._spikes.append([randf_range(-1.1, 1.1), randf_range(20, 40)])
	parent.add_child(v)
	Sparks.burst(parent, from, Color(0.6, 0.85, 1.0), 12, 40.0, 140.0, 0.5, v._dir, 1.0, 1.2, Vector2(0, 30), 3.0)
	return v


## 도끼 위치
func _axe() -> Vector2:
	var p := clampf((t - T_THROW) / (T_END - T_THROW), 0.0, 1.0)
	return to_local_end * Fx.ease_out(p, 1.4)


func _update(_delta: float) -> void:
	if not _fired and t >= T_END:
		_fired = true
		var fx := get_parent()
		var at := global_position + to_local_end
		Sparks.burst(fx, at, Color(0.75, 0.92, 1.0), 20, 60.0, 200.0, 0.55, -_dir, 1.6, 1.3, Vector2(0, 40), 3.0)
		Shockwave.spawn(fx, at, 46.0, 0.014, 0.4)


func _draw_base() -> void:
	# 처음 흩어지는 얼음 조각 (손끝) + 끝에서 흩어지는 얼음 조각
	for k in 2:
		var t0 := 0.0 if k == 0 else T_END
		var p := clampf((t - t0) / 0.5, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var c := Vector2.ZERO if k == 0 else to_local_end
		for cr: Array in _crystals:
			var dir := cr[0] as Vector2
			var pos := c + dir * float(cr[1]) * Fx.ease_out(p) * (0.6 if k == 0 else 1.0)
			Fx.shard(self, pos, dir.rotated(float(cr[3]) * p), float(cr[2]) * (1.0 - p * 0.5), Color(0.45, 0.75, 1.0, 0.9 * (1.0 - p)))
	# 날아가는 도끼 (빙글 돈다)
	if t >= T_THROW and t < T_END + 0.05:
		var at := _axe()
		var rot := (t - T_THROW) * 40.0
		var hand := Vector2.from_angle(rot)
		var side := hand.orthogonal()
		draw_line(at - hand * 9.0, at + hand * 7.0, Color(0.3, 0.26, 0.35), 2.0, true)
		draw_colored_polygon(PackedVector2Array([at + hand * 4.0 + side * 1.0, at + hand * 10.0 + side * 6.0, at + hand * 4.0 + side * 8.0]), Color(0.42, 0.62, 1.0))
		draw_line(at + hand * 10.0 + side * 6.0, at + hand * 4.0 + side * 8.0, Color(0.9, 0.97, 1.0), 1.0, true)


func draw_glow(ci: CanvasItem) -> void:
	# 손끝 섬광 + 푸른 안개
	var hf := 1.0 - clampf(t / 0.3, 0.0, 1.0)
	if hf > 0.0:
		Fx.glow(ci, Vector2.ZERO, 22.0, Color(0.5, 0.8, 1.0, 0.6 * hf))
		Fx.star(ci, Vector2.ZERO, 16.0 * hf + 4.0, Color(0.9, 0.97, 1.0, 0.8 * hf))
	# 날아가는 도끼: 안개 꼬리 + 흰 회전 고리 + 흰 가로 속도선
	var fly := t >= T_THROW and t < T_END + 0.12
	var trail_a := 1.0 - clampf((t - T_END) / 0.4, 0.0, 1.0)
	var at := _axe()
	if trail_a > 0.0 and t >= T_THROW:
		Fx.streak(ci, Vector2.ZERO, at, 14.0, Color(0.35, 0.55, 0.85, 0.35 * trail_a))
		Fx.streak(ci, at - _dir * minf(at.length(), 60.0), at, 4.0, Color(0.8, 0.93, 1.0, 0.6 * trail_a))
	if fly:
		var rot := (t - T_THROW) * 14.0
		Fx.ring(ci, at, 13.0, 2.2, Color(0.9, 0.97, 1.0, 0.9), 0.4, rot, 32)
		Fx.ring(ci, at, 16.0, 1.0, Color(0.6, 0.85, 1.0, 0.6), 0.35, -rot * 0.7, 32)
		Fx.glow(ci, at, 14.0, Color(0.55, 0.8, 1.0, 0.7))
		for s: Array in _streaks:
			var u := fposmod((t - float(s[2])) * 3.0, 1.0)
			var c := at - _dir * (u * 40.0) + _dir.orthogonal() * float(s[0])
			Fx.streak(ci, c - _dir * float(s[1]) * 0.5, c + _dir * float(s[1]) * 0.5, 1.4, Color(1, 1, 1, 0.7 * (1.0 - u)))
	# 끝: 서리 구름 폭발 + 부채꼴 흰 가시
	var k := t - T_END
	if k > 0.0:
		var p := clampf(k / 0.55, 0.0, 1.0)
		var e := Fx.ease_out(clampf(k / 0.15, 0.0, 1.0), 3.0)
		var a := 1.0 - p
		var c := to_local_end
		Fx.glow(ci, c, 40.0 * e + 6.0, Color(0.55, 0.8, 1.0, 0.8 * a))
		Fx.glow(ci, c, 18.0 * e + 4.0, Color(0.92, 0.98, 1.0, a))
		for sp: Array in _spikes:
			var ang := _dir.angle() + float(sp[0])
			var d := Vector2.from_angle(ang)
			Fx.streak(ci, c + d * 8.0, c + d * (8.0 + float(sp[1]) * e), 2.0, Color(0.88, 0.96, 1.0, a))
		for i in 6:
			var y := -14.0 + i * 5.6
			Fx.streak(ci, c - _dir * (30.0 + 8.0 * (i % 2)) + _dir.orthogonal() * y, c + _dir.orthogonal() * y, 2.2, Color(1, 1, 1, 0.7 * a))
