class_name SancreVfx
extends FxNode
## 라 샹그레 데 산초 연출 (고퀄리티, 게임 오리지널): 붉은 랜스 빛줄기가 적을 꿰뚫고 끝에서 피빛 섬광이 터진다.
## 적에게서 빛나는 핏방울이 꼬리를 끌며 단테에게 되돌아와 스며들고(체력 회복), 단테 둘레가 붉게 빛난다.

var target := Vector2.ZERO  ## 지역 좌표의 적 위치
var _drops: Array = []


static func spawn(parent: Node, from: Vector2, to: Vector2) -> SancreVfx:
	var v := SancreVfx.new()
	v.life = 0.9
	v.global_position = from
	v.target = to - from
	v.z_index = 7
	for i in 12:
		v._drops.append([randf_range(-14, 14), randf_range(0.0, 0.25)])
	parent.add_child(v)
	var dir := v.target.normalized() if v.target.length() > 0.01 else Vector2.RIGHT
	Sparks.burst(parent, to, Color(1.0, 0.2, 0.3), 18, 80.0, 220.0, 0.45, dir, 0.9, 1.5, Vector2(0, 120), 3.5)
	Shockwave.spawn(parent, to, 36.0, 0.012, 0.35)
	return v


func _drop_pos(dr: Array, p: float, side: Vector2) -> Vector2:
	return target.lerp(Vector2.ZERO, p * p) + side * float(dr[0]) * sin(p * PI)


func draw_glow(ci: CanvasItem) -> void:
	var dir := target.normalized() if target.length() > 0.01 else Vector2.RIGHT
	var side := dir.orthogonal()
	var k := Fx.ease_out(t / 0.1, 2.0)
	var lf := 1.0 - clampf((t - 0.1) / 0.28, 0.0, 1.0)
	if lf > 0.0:
		var tip := target * k + dir * 14.0
		Fx.streak(ci, -dir * 8.0, tip, 16.0, Color(0.95, 0.1, 0.2, 0.75 * lf))
		Fx.streak(ci, Vector2.ZERO, tip, 4.0, Color(1.0, 0.9, 0.9, lf))
		Fx.glow(ci, tip, 16.0, Color(1.0, 0.3, 0.35, lf))
		if k >= 1.0:
			Fx.ring(ci, target, 10.0 + 22.0 * (1.0 - lf), 4.0 * lf + 1.0, Color(1.0, 0.25, 0.3, lf))
	for dr: Array in _drops:
		var p := clampf((t - 0.22 - float(dr[1])) / 0.42, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var pos := _drop_pos(dr, p, side)
		var prev := _drop_pos(dr, maxf(0.0, p - 0.12), side)
		Fx.streak(ci, prev, pos, 3.5, Color(1.0, 0.2, 0.3, 0.7))
		Fx.glow(ci, pos, 6.0 * (1.0 - p * 0.4), Color(1.0, 0.12, 0.22, 0.95))
	var heal := clampf((t - 0.5) / 0.15, 0.0, 1.0) * (1.0 - clampf((t - 0.65) / 0.25, 0.0, 1.0))
	Fx.glow(ci, Vector2(0, -2), 26.0, Color(1.0, 0.25, 0.35, 0.55 * heal))
