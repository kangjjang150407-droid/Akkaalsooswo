class_name SamraVfx
extends FxNode
## 삼라염상 연출 (고퀄리티, 게임 오리지널, 사용자 제공 영상은 참고만):
##  0.00  대상 둘레로 크고 빛나는 초승달 베기가 휘돈다 (흰·노랑 테, 주황 불꽃 몸통)
##  0.16  붉은 초승달 두 번째 베기 + 검은 먹 파편이 대각으로 튄다 + 불티
##  0.28  대상을 대각으로 가르는 노란 빛줄기
##  0.32  노란 불꽃 폭발 덩이가 뭉게뭉게 피어오르다 사그라든다

var _flip := 1.0
var _puffs: Array = []   ## [위치, 크기, 지연]
var _bits: Array = []    ## 먹 파편 [방향, 거리, 크기]
var _embers: Array = []  ## [x, 속도, 위상]


static func spawn(parent: Node, at: Vector2) -> SamraVfx:
	var v := SamraVfx.new()
	v.life = 1.1
	v.global_position = at
	v.z_index = 7
	for i in 9:
		v._puffs.append([Vector2(randf_range(-14, 14), randf_range(-26, 4)), randf_range(6, 11), randf_range(0.0, 0.15)])
	for i in 14:
		v._bits.append([Vector2(1, -0.6).normalized().rotated(randf_range(-0.6, 0.6)) * (1.0 if i % 2 == 0 else -1.0), randf_range(18, 46), randf_range(2.0, 4.5)])
	for i in 16:
		v._embers.append([randf_range(-26, 26), randf_range(20, 60), randf() * TAU])
	parent.add_child(v)
	Sparks.burst(parent, at, Color(1.0, 0.6, 0.15), 22, 60.0, 220.0, 0.6, Vector2.ZERO, PI, 1.3, Vector2(0, 60), 2.5)
	Shockwave.spawn(parent, at, 48.0, 0.014, 0.4)
	return v


## 초승달 호 위의 점
func _arc(c: Vector2, rx: float, ry: float, a0: float, a1: float, u: float) -> Vector2:
	var a := lerpf(a0, a1, u)
	return c + Vector2(cos(a) * rx, sin(a) * ry)


func _crescent(ci: CanvasItem, c: Vector2, rx: float, ry: float, a0: float, a1: float, prog: float, w: float, body: Color, rim: Color) -> void:
	var pts := PackedVector2Array()
	var ws := PackedFloat32Array()
	var cs := PackedColorArray()
	var ws2 := PackedFloat32Array()
	var cs2 := PackedColorArray()
	for i in 21:
		var u := float(i) / 20.0
		pts.append(_arc(c, rx, ry, a0, a1, u * prog))
		var ww := sin(u * PI) * w + 0.5
		ws.append(ww)
		cs.append(Color(body, body.a * (0.3 + 0.7 * u)))
		ws2.append(ww * 0.3)
		cs2.append(rim)
	Fx.ribbon(ci, pts, ws, cs)
	Fx.ribbon(ci, pts, ws2, cs2)


func _draw_base() -> void:
	# 검은 먹 파편 (대각으로 튐)
	var k := t - 0.16
	if k > 0.0:
		var p := clampf(k / 0.55, 0.0, 1.0)
		for b: Array in _bits:
			var d: Vector2 = b[0]
			var pos := d * float(b[1]) * Fx.ease_out(p) + Vector2(0, 14.0 * p * p)
			Fx.shard(self, pos, d, float(b[2]) * (1.0 - p * 0.5), Color(0.06, 0.03, 0.02, 0.95 * (1.0 - p)))


func draw_glow(ci: CanvasItem) -> void:
	var all := 1.0 - clampf((t - 0.6) / 0.5, 0.0, 1.0)
	Fx.glow(ci, Vector2(0, -6), 46.0, Color(1.0, 0.3, 0.06, 0.45 * all))
	# 1) 빛나는 큰 초승달 베기
	var s1 := Fx.ease_out(t / 0.12, 2.0)
	var f1 := 1.0 - clampf((t - 0.14) / 0.3, 0.0, 1.0)
	if f1 > 0.0:
		_crescent(ci, Vector2(4, -6), 34.0, 26.0, PI * 0.6, PI * 1.7, s1, 10.0, Color(1.0, 0.55, 0.1, 0.9 * f1), Color(1.0, 0.97, 0.8, f1))
	# 2) 붉은 초승달 두 번째 베기
	var s2 := Fx.ease_out(clampf((t - 0.16) / 0.1, 0.0, 1.0), 2.0)
	var f2 := 1.0 - clampf((t - 0.3) / 0.3, 0.0, 1.0)
	if s2 > 0.0 and f2 > 0.0:
		_crescent(ci, Vector2(-2, -8), 22.0, 30.0, -PI * 0.4, PI * 0.7, s2, 8.0, Color(1.0, 0.12, 0.06, 0.9 * f2), Color(1.0, 0.6, 0.4, 0.8 * f2))
	# 3) 대각 노란 빛줄기
	var lk := t - 0.28
	if lk > 0.0:
		var lf := 1.0 - clampf(lk / 0.35, 0.0, 1.0)
		var d := Vector2(1, 0.75).normalized()
		Fx.streak(ci, -d * 50.0 - Vector2(0, 8), d * 50.0 - Vector2(0, 8), 7.0 * lf + 1.0, Color(1.0, 0.75, 0.2, 0.8 * lf))
		Fx.streak(ci, -d * 40.0 - Vector2(0, 8), d * 40.0 - Vector2(0, 8), 2.0, Color(1.0, 1.0, 0.85, lf))
	# 4) 노란 불꽃 폭발 덩이
	var pk := t - 0.32
	if pk > 0.0:
		for pf: Array in _puffs:
			var p := clampf((pk - float(pf[2])) / 0.6, 0.0, 1.0)
			if p <= 0.0 or p >= 1.0:
				continue
			var pos: Vector2 = pf[0] + Vector2(0, -12.0 * p)
			var sz := float(pf[1]) * Fx.ease_out(clampf(p * 3.0, 0.0, 1.0))
			Fx.glow(ci, pos, sz * 1.8, Color(1.0, 0.55, 0.1, 0.7 * (1.0 - p)))
			Fx.glow(ci, pos, sz, Color(1.0, 0.92, 0.35, 0.9 * (1.0 - p)))
	# 불티
	for em: Array in _embers:
		var p := fposmod(t * 0.9 + float(em[2]) / TAU, 1.0)
		var pos := Vector2(float(em[0]) + sin(t * 4.0 + float(em[2])) * 3.0, 6.0 - float(em[1]) * p)
		Fx.glow(ci, pos, 1.6, Color(1.0, 0.6, 0.2, (1.0 - p) * all))
