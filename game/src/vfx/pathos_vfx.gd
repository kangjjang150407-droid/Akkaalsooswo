class_name PathosVfx
extends FxNode
## 토 파토스 마토스 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  칼끝에서 사거리 끝까지 가는 검은 겨눔선이 그어진다
##  0.14  주황·노랑 불꽃 줄기가 직선으로 뿜어진다 (칼끝에 금빛 세로 고리 + 흙먼지)
##  0.18  청록 칼날 잔광 + 붉은 피 줄기
##  0.30  칼끝에서 주황 불티가 사방으로 터지고, 가는 주황 광선이 남았다 사그라든다

const T_FIRE := 0.14

var to_local_end := Vector2.ZERO
var _dir := Vector2.RIGHT
var _flames: Array = []  ## [옆 오프셋, 굵기, 길이 비율, 흔들림 위상]
var _embers: Array = []  ## [방향, 속도, 길이]
var _fired := false


static func spawn(parent: Node, from: Vector2, to: Vector2) -> PathosVfx:
	var v := PathosVfx.new()
	v.life = 1.05
	v.global_position = from
	v.z_index = 7
	v.to_local_end = to - from
	v._dir = v.to_local_end.normalized() if v.to_local_end.length() > 0.01 else Vector2.RIGHT
	for i in 9:
		v._flames.append([randf_range(-9, 9), randf_range(2.0, 5.0), randf_range(0.6, 1.0), randf() * TAU])
	for i in 26:
		v._embers.append([Vector2.from_angle(randf() * TAU), randf_range(30, 75), randf_range(4, 10)])
	parent.add_child(v)
	return v


func _update(_delta: float) -> void:
	if not _fired and t >= T_FIRE:
		_fired = true
		var fx := get_parent()
		Sparks.burst(fx, global_position + _dir * 10.0, Color(1.0, 0.6, 0.15), 26, 80.0, 260.0, 0.6, Vector2.ZERO, PI, 1.5, Vector2(0, 70), 2.5)
		Sparks.burst(fx, global_position + _dir * 10.0, Color(0.15, 0.1, 0.08), 8, 50.0, 140.0, 0.6, -_dir, 1.0, 2.0, Vector2(0, 160), 2.0)
		Shockwave.spawn(fx, global_position + _dir * 10.0, 50.0, 0.016, 0.4)


func _draw_base() -> void:
	# 검은 겨눔선
	var ap := clampf(t / 0.08, 0.0, 1.0)
	var af := 1.0 - clampf((t - T_FIRE) / 0.05, 0.0, 1.0)
	if af > 0.0:
		draw_line(Vector2.ZERO, to_local_end * ap, Color(0.08, 0.06, 0.06, 0.85 * af), 1.2, true)
	# 흙먼지 (발사 반동, 뒤쪽)
	var k := t - T_FIRE
	if k > 0.0 and k < 0.6:
		var p := k / 0.6
		for i in 5:
			var pos := -_dir * (8.0 + i * 6.0 * Fx.ease_out(p)) + Vector2(0, 10.0 - i * 1.5)
			draw_circle(pos, (4.0 + i) * (0.6 + 0.6 * p), Color(0.35, 0.28, 0.22, 0.4 * (1.0 - p)))


func draw_glow(ci: CanvasItem) -> void:
	var k := t - T_FIRE
	if k <= 0.0:
		Fx.glow(ci, Vector2.ZERO, 6.0 + 6.0 * ap_t(), Color(1.0, 0.7, 0.3, 0.6 * ap_t()))
		return
	var side := _dir.orthogonal()
	# 불꽃 줄기 (굵고 밝게 → 가늘게)
	var bp := clampf(k / 0.25, 0.0, 1.0)
	var bf := 1.0 - clampf((k - 0.12) / 0.3, 0.0, 1.0)
	if bf > 0.0:
		var reach := Fx.ease_out(clampf(k / 0.06, 0.0, 1.0), 2.0)
		Fx.streak(ci, Vector2.ZERO, to_local_end * reach, 22.0 * bf, Color(1.0, 0.45, 0.08, 0.55 * bf))
		for fl: Array in _flames:
			var off := side * float(fl[0]) * (1.0 - bp * 0.5) + side * sin(t * 30.0 + float(fl[3])) * 1.5
			Fx.streak(ci, off, to_local_end * reach * float(fl[2]) + off, float(fl[1]) * bf, Color(1.0, 0.72, 0.2, 0.85 * bf))
		Fx.streak(ci, Vector2.ZERO, to_local_end * reach, 4.0 * bf + 1.0, Color(1.0, 0.97, 0.8, bf))
	# 남는 가는 주황 광선
	var lf := 1.0 - clampf((k - 0.3) / 0.5, 0.0, 1.0)
	if lf > 0.0:
		Fx.streak(ci, Vector2.ZERO, to_local_end, 1.6, Color(1.0, 0.55, 0.2, 0.8 * lf))
	# 칼끝 금빛 세로 고리
	var rf := 1.0 - clampf(k / 0.6, 0.0, 1.0)
	if rf > 0.0:
		var rr := 12.0 + 6.0 * Fx.ease_out(1.0 - rf)
		Fx.ring(ci, _dir * 10.0, rr, 2.4 * rf + 0.6, Color(1.0, 0.82, 0.25, rf), 0.3, _dir.angle() + PI * 0.5, 36)
		Fx.glow(ci, _dir * 10.0, 22.0, Color(1.0, 0.6, 0.2, 0.8 * rf))
		Fx.star(ci, _dir * 10.0, 22.0 * rf + 4.0, Color(1.0, 0.92, 0.7, 0.8 * rf))
	# 청록 칼날 잔광 + 붉은 피 줄기 (사거리 중간쯤)
	var sf := 1.0 - clampf((k - 0.04) / 0.3, 0.0, 1.0)
	if k > 0.04 and sf > 0.0:
		var mid := to_local_end * 0.45
		Fx.streak(ci, mid - _dir * 26.0, mid + _dir * 30.0, 5.0 * sf, Color(0.3, 0.85, 0.75, 0.7 * sf))
		Fx.streak(ci, mid + side * 3.0, mid + _dir * 36.0 + side * 2.0, 3.0 * sf, Color(0.9, 0.1, 0.08, 0.8 * sf))
	# 불티 폭발
	var ep := clampf((k - 0.12) / 0.6, 0.0, 1.0)
	if ep > 0.0 and ep < 1.0:
		var e := Fx.ease_out(ep, 2.5)
		for em: Array in _embers:
			var d := em[0] as Vector2
			var pos := _dir * 10.0 + d * float(em[1]) * e + Vector2(0, 14.0 * ep * ep)
			Fx.streak(ci, pos - d * float(em[2]) * (1.0 - ep), pos, 1.6, Color(1.0, 0.62, 0.15, 1.0 - ep))


func ap_t() -> float:
	return clampf(t / T_FIRE, 0.0, 1.0)
