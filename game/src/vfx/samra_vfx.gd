class_name SamraVfx
extends FxNode
## 삼라염상 연출 (고퀄리티, 게임 오리지널): 대상에게 불꽃 베기 두 줄기가 엇갈리며(심은 흰빛, 가장자리는 주황),
## 큰 화염 빛이 피어오르고, 발밑에서 그라데이션 불꽃 혀들이 솟았다 사그라들며 불티가 위로 날린다.
## 참고 일러스트(촛불 제단)의 분위기를 따른다.

var _tongues: Array = []  ## [x, 높이, 지연]


static func spawn(parent: Node, at: Vector2) -> SamraVfx:
	var v := SamraVfx.new()
	v.life = 1.0
	v.global_position = at
	v.z_index = 7
	for i in 12:
		v._tongues.append([randf_range(-18, 18), randf_range(14, 30), randf_range(0.0, 0.3)])
	parent.add_child(v)
	Sparks.burst(parent, at + Vector2(0, 6), Color(1.0, 0.55, 0.15), 26, 30.0, 120.0, 0.95, Vector2.UP, 0.7, 1.3, Vector2(0, -70), 1.5)
	Sparks.burst(parent, at, Color(1.0, 0.75, 0.3), 14, 120.0, 260.0, 0.35, Vector2.ZERO, PI, 1.4, Vector2(0, 160), 4.0)
	Shockwave.spawn(parent, at, 48.0, 0.014, 0.4)
	return v


func draw_glow(ci: CanvasItem) -> void:
	var all := 1.0 - clampf((t - 0.55) / 0.45, 0.0, 1.0)
	Fx.glow(ci, Vector2(0, 0), 40.0 * (0.6 + 0.4 * all), Color(1.0, 0.42, 0.1, 0.75 * all))
	# 엇갈린 불꽃 베기 (처음 0.35초)
	var s := Fx.ease_out(t / 0.09, 2.0)
	var fade := 1.0 - clampf((t - 0.12) / 0.25, 0.0, 1.0)
	if fade > 0.0:
		for k: float in [-1.0, 1.0]:
			var a := Vector2(-26, -18 * k)
			var b := Vector2(26, 18 * k)
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			var ws2 := PackedFloat32Array()
			var cs2 := PackedColorArray()
			for i in 13:
				var u := float(i) / 12.0
				pts.append(a.lerp(a.lerp(b, s), u) + Vector2(0, -sin(u * PI) * 4.0 * k))
				var w := sin(u * PI) * 12.0
				ws.append(w)
				cs.append(Color(1.0, 0.45, 0.1, 0.9 * fade))
				ws2.append(w * 0.3)
				cs2.append(Color(1.0, 0.95, 0.75, fade))
			Fx.ribbon(ci, pts, ws, cs)
			Fx.ribbon(ci, pts, ws2, cs2)
			Fx.glow(ci, a.lerp(b, s), 12.0, Color(1.0, 0.8, 0.4, fade))
	# 발밑에서 솟는 불꽃 혀 (아래 흰빛 → 주황 → 투명 끝)
	for tg: Array in _tongues:
		var p := clampf((t - float(tg[2])) / 0.6, 0.0, 1.0)
		if p <= 0.0 or p >= 1.0:
			continue
		var h := float(tg[1]) * sin(p * PI)
		if h < 0.5:
			continue
		var x := float(tg[0])
		var w := 5.0 * (1.0 - p * 0.5)
		var base := Vector2(x, 10)
		var tip := base + Vector2(sin(t * 18.0 + x) * 2.5, -h)
		var a := 1.0 - p * 0.6
		var hot := Color(1.0, 0.92, 0.65, a)
		var mid := Color(1.0, 0.45, 0.1, a * 0.85)
		var end := Color(1.0, 0.25, 0.05, 0.0)
		Fx.tri(ci, base + Vector2(-w, 0), tip, base, mid, end, hot)
		Fx.tri(ci, base, tip, base + Vector2(w, 0), hot, end, mid)
