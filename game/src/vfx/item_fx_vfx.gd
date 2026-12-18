class_name ItemFxVfx
extends FxNode
## 제작대 아이템 사용 연출 (모양·색은 게임 오리지널, 아이템 효과는 사용자 지정).
##  golden   : T사 골든타임 — 금빛 시계판이 펼쳐지고 바늘이 거꾸로 돌며 금빛 기둥·톱니 파편이 솟는다
##  ampoule  : K사 앰플 부활 — 초록 십자 고리가 몸을 조이고 초록 빛이 솟구친다
##  veil     : J사 장막 — 반투명 천 자락이 몸을 감싸며 빛 테두리만 남기고 흐려진다
##  pill     : H사 고급 환 — 풀어지는 붕대 띠 + 따뜻한 약초빛 회복
##  plant    : H사 고급 환 6번째 — 몸을 뚫고 굵은 식물 줄기가 자라나 덮는다 (어두운 줄기 + 옅은 테두리)
##  can_good : N사 경험 통조림 성공 — 뚜껑이 튀며 하늘색 정신력 조각이 몸으로 모인다
##  can_bad  : N사 경험 통조림 실패 — 탁한 보랏빛 연기가 터지고 정신력 조각이 흩어진다

const GOLD := Color(1.0, 0.82, 0.3)
const GREEN := Color(0.45, 1.0, 0.35)
const VEIL := Color(0.72, 0.8, 0.95)
const HERB := Color(0.95, 0.75, 0.45)
const STEM := Color(0.12, 0.2, 0.08)
const STEM_RIM := Color(0.55, 0.85, 0.35)
const SKY := Color(0.55, 0.85, 1.0)
const MURK := Color(0.45, 0.25, 0.5)

var kind := "golden"
var _bits: Array = []   ## 파편·조각: [각도, 거리, 크기, 속도]
var _stems: Array = []  ## plant: [기준 각도, 길이, 굵기, 휨, 지연]


static func spawn(parent: Node, at: Vector2, k: String) -> ItemFxVfx:
	var v := ItemFxVfx.new()
	v.kind = k
	v.global_position = at
	v.z_index = 24
	v.life = {"golden": 1.6, "ampoule": 1.2, "veil": 1.0, "pill": 1.1, "plant": 2.4, "can_good": 1.0, "can_bad": 1.0}.get(k, 1.0)
	for i in 36:
		v._bits.append([randf() * TAU, randf_range(14.0, 56.0), randf_range(1.0, 2.8), randf_range(0.6, 1.4)])
	if k == "plant":
		for i in 9:
			v._stems.append([-PI / 2 + randf_range(-1.6, 1.6), randf_range(28.0, 56.0), randf_range(6.0, 9.5), randf_range(-0.9, 0.9), randf_range(0.0, 0.5)])
	parent.add_child(v)
	var col: Color = {"golden": GOLD, "ampoule": GREEN, "veil": VEIL, "pill": HERB, "plant": STEM_RIM, "can_good": SKY, "can_bad": MURK}.get(k, GOLD)
	Gfx.flash(parent, at, col, 1.6 if k in ["golden", "ampoule", "plant"] else 1.0, 1.8, 0.3)
	if Gfx.high:
		Shockwave.spawn(parent, at, 70.0 if k in ["golden", "ampoule", "plant"] else 44.0, 0.016, 0.45)
		var dir := Vector2.DOWN if k == "can_bad" else Vector2.UP
		Sparks.burst(parent, at, col, 26 if k in ["golden", "ampoule", "plant"] else 16, 30.0, 110.0, 0.7, dir, 1.6, 1.6, Vector2(0, 60))
	return v


var _shook := false


func _update(_delta: float) -> void:
	if not _shook:
		_shook = true
		var cam := get_viewport().get_camera_2d() if get_viewport() else null
		if cam and cam.has_method("shake"):
			cam.call("shake", {"golden": 4.0, "ampoule": 4.0, "plant": 5.0, "can_bad": 2.0}.get(kind, 1.5))


func _a() -> float:
	return 1.0 - clampf((t - life * 0.7) / (life * 0.3), 0.0, 1.0)


## 굵은 줄기 하나의 점들
func _stem_pts(s: Array, grow: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := 10
	for i in n + 1:
		var u := float(i) / n * grow
		var ang: float = s[0] + s[3] * u * u
		var p := Vector2(cos(ang), sin(ang) * 0.9) * float(s[1]) * u
		p.x += sin(u * 9.0 + float(s[3]) * 5.0) * 2.0 * u
		pts.append(p + Vector2(0, 4))
	return pts


func _draw_base() -> void:
	var a := _a()
	match kind:
		"plant":  # 어두운 줄기 본체 (밝은 테두리는 draw_glow)
			for s: Array in _stems:
				var grow := Fx.ease_out(clampf((t - float(s[4])) / 0.9, 0.0, 1.0), 2.0)
				if grow <= 0.0:
					continue
				var pts := _stem_pts(s, grow)
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in pts.size():
					ws.append(float(s[2]) * (1.0 - float(i) / pts.size() * 0.7))
					cs.append(Color(STEM, 0.96))
				Fx.ribbon(self, pts, ws, cs)
				# 가시·잎 돌기
				for i in range(3, pts.size(), 3):
					var d := (pts[i] - pts[i - 1]).normalized()
					draw_line(pts[i], pts[i] + d.rotated(1.2 if i % 2 == 0 else -1.2) * 7.0 * grow, Color(STEM, 0.9), 2.4)
			# 몸을 덮는 줄기 덩굴 매듭
			var cover := clampf((t - 0.6) / 0.8, 0.0, 1.0)
			for k in 5:
				var ang := k * TAU / 5.0 + 0.4
				Fx.ellipse(self, Vector2(cos(ang) * 5.0, sin(ang) * 7.0 - 2.0), 7.0 * cover, Color(STEM, 0.9), 0.8)
		"can_bad":  # 탁한 연기
			for k in 10:
				var ang := k * TAU / 10.0 + t
				var r := 8.0 + t * 30.0
				draw_circle(Vector2(cos(ang) * r, sin(ang) * r * 0.6 - t * 10.0), 6.0 + t * 6.0, Color(0.12, 0.06, 0.14, 0.5 * a))
		"veil":  # 천 자락 (어두운 반투명)
			var wrap := Fx.ease_out(clampf(t / 0.5, 0.0, 1.0))
			for k in 6:
				var ang := -PI / 2 + (k - 2.5) * 0.5 * wrap + t * 2.0
				var p0 := Vector2(cos(ang) * 4.0, -22.0)
				var p1 := Vector2(cos(ang) * 16.0 * wrap, 10.0 + sin(t * 6.0 + k) * 2.0)
				Fx.tri(self, p0, p1, p1 + Vector2(6, 0), Color(0.2, 0.24, 0.34, 0.45 * a), Color(0.25, 0.3, 0.42, 0.3 * a), Color(0.25, 0.3, 0.42, 0.2 * a))


func draw_glow(ci: CanvasItem) -> void:
	var a := _a()
	var g := Fx.ease_out(clampf(t / 0.25, 0.0, 1.0))
	match kind:
		"golden":
			Fx.glow(ci, Vector2.ZERO, 46.0 * g, Color(GOLD, 0.5 * a))
			Fx.ring(ci, Vector2.ZERO, 22.0 * g, 2.0, Color(GOLD, 0.9 * a))
			Fx.ring(ci, Vector2.ZERO, 26.0 * g, 1.0, Color(1, 0.95, 0.7, 0.6 * a))
			for i in 12:  # 시계 눈금
				var ang := i * TAU / 12.0
				Fx.streak(ci, Vector2.RIGHT.rotated(ang) * 18.0 * g, Vector2.RIGHT.rotated(ang) * 22.0 * g, 1.5, Color(GOLD, 0.9 * a))
			var back := -t * 9.0  # 거꾸로 도는 바늘
			Fx.streak(ci, Vector2.ZERO, Vector2.RIGHT.rotated(back) * 17.0 * g, 2.0, Color(1, 1, 0.85, a))
			Fx.streak(ci, Vector2.ZERO, Vector2.RIGHT.rotated(back * 0.25 - PI / 2) * 11.0 * g, 2.5, Color(1, 1, 0.85, a))
			Fx.streak(ci, Vector2(0, 14), Vector2(0, -70.0 * g), 10.0 * (1.0 - t / life), Color(GOLD, 0.5 * a))  # 금빛 기둥
			for b: Array in _bits:
				var r: float = float(b[1]) * Fx.ease_out(clampf(t * float(b[3]), 0.0, 1.0))
				Fx.star(ci, Vector2.RIGHT.rotated(float(b[0]) + t * 1.5) * r, float(b[2]) * 1.4, Color(GOLD, 0.8 * a))
		"ampoule":
			Fx.glow(ci, Vector2.ZERO, 40.0 * g, Color(GREEN, 0.5 * a))
			for k in 3:
				var rr := 26.0 - 7.0 * k - 8.0 * clampf(t / 0.5, 0.0, 1.0)
				Fx.ring(ci, Vector2(0, 2), maxf(4.0, rr), 2.0, Color(GREEN, 0.85 * a), 0.45)
			Fx.streak(ci, Vector2(0, -6), Vector2(0, -6) + Vector2(0, -14) * g, 3.0, Color(0.85, 1, 0.7, a))  # 십자
			Fx.streak(ci, Vector2(-7, -13) * g, Vector2(7, -13) * g, 3.0, Color(0.85, 1, 0.7, a))
			Fx.streak(ci, Vector2(0, 14), Vector2(0, -60.0 * g), 8.0 * (1.0 - t / life), Color(GREEN, 0.45 * a))
			for b: Array in _bits:
				var r: float = float(b[1]) * (1.0 - clampf(t * float(b[3]), 0.0, 1.0))  # 몸으로 모여듦
				Fx.glow(ci, Vector2.RIGHT.rotated(float(b[0])) * r + Vector2(0, -t * 20.0), float(b[2]) * 2.0, Color(GREEN, 0.8 * a))
		"veil":
			var fade := 1.0 - clampf(t / life, 0.0, 1.0)
			Fx.ring(ci, Vector2(0, -4), 20.0 + t * 10.0, 1.2, Color(VEIL, 0.7 * fade), 1.4)
			Fx.ring(ci, Vector2(0, -4), 14.0 + t * 24.0, 0.8, Color(1, 1, 1, 0.5 * fade), 1.4)
			for b: Array in _bits:
				var p := Vector2.RIGHT.rotated(float(b[0])) * float(b[1]) * 0.5 * (1.0 - t / life)
				Fx.glow(ci, p + Vector2(0, -t * 12.0), float(b[2]) * 1.5, Color(VEIL, 0.5 * fade))
		"pill":
			Fx.glow(ci, Vector2.ZERO, 34.0 * g, Color(HERB, 0.45 * a))
			for k in 3:  # 풀어지는 붕대 띠
				var pts := PackedVector2Array()
				for i in 14:
					var u := i / 13.0
					var ang := u * TAU * 1.2 + t * 5.0 + k * TAU / 3.0
					pts.append(Vector2(cos(ang) * (6.0 + u * 22.0 * g), sin(ang) * (3.0 + u * 10.0 * g) - u * 18.0 * g))
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in pts.size():
					ws.append(2.4)
					cs.append(Color(1, 0.95, 0.85, 0.8 * a * (1.0 - i / 14.0)))
				Fx.ribbon(ci, pts, ws, cs)
			for b: Array in _bits:
				var p := Vector2(cos(float(b[0])) * 14.0, 10.0 - fmod(t * 40.0 * float(b[3]) + float(b[1]), 50.0))
				Fx.glow(ci, p, float(b[2]) * 1.6, Color(0.7, 1, 0.5, 0.7 * a))
		"plant":
			for s: Array in _stems:  # 줄기의 옅은 빛 테두리 + 끝의 새순
				var grow := Fx.ease_out(clampf((t - float(s[4])) / 0.9, 0.0, 1.0), 2.0)
				if grow <= 0.0:
					continue
				var pts := _stem_pts(s, grow)
				for i in range(1, pts.size()):
					var off := (pts[i] - pts[i - 1]).normalized().orthogonal() * float(s[2]) * 0.4 * (1.0 - float(i) / pts.size() * 0.7)
					Fx.streak(ci, pts[i - 1] + off, pts[i] + off, 1.1, Color(STEM_RIM, 0.6 * a))
					Fx.streak(ci, pts[i - 1] - off, pts[i] - off, 0.7, Color(STEM_RIM, 0.3 * a))
				Fx.glow(ci, pts[pts.size() - 1], 4.0, Color(STEM_RIM, 0.9 * a))
			for b: Array in _bits:  # 흩날리는 꽃가루
				var p := Vector2.RIGHT.rotated(float(b[0])) * float(b[1]) * clampf(t * 0.6, 0.0, 1.0) + Vector2(0, -t * 8.0)
				Fx.glow(ci, p, float(b[2]), Color(0.85, 1, 0.55, 0.6 * a))
		"can_good":
			Fx.glow(ci, Vector2.ZERO, 30.0 * g, Color(SKY, 0.45 * a))
			Fx.ring(ci, Vector2.ZERO, 30.0 * (1.0 - g) + 6.0, 1.5, Color(SKY, 0.8 * a))
			Fx.streak(ci, Vector2(6, -10), Vector2(6, -10) + Vector2(12, -26) * g, 2.0, Color(1, 1, 1, 0.8 * a))  # 튀는 뚜껑 궤적
			for b: Array in _bits:
				var r: float = float(b[1]) * (1.0 - clampf(t * float(b[3]) * 1.4, 0.0, 1.0))
				Fx.shard(ci, Vector2.RIGHT.rotated(float(b[0])) * r, Vector2.RIGHT.rotated(float(b[0]) + PI), float(b[2]) * 1.6, Color(SKY, 0.85 * a))
		"can_bad":
			Fx.ring(ci, Vector2.ZERO, 8.0 + 34.0 * g, 1.2, Color(MURK, 0.7 * a))
			for b: Array in _bits:
				var r: float = float(b[1]) * Fx.ease_out(clampf(t * float(b[3]), 0.0, 1.0))
				Fx.shard(ci, Vector2.RIGHT.rotated(float(b[0])) * r + Vector2(0, t * 20.0), Vector2.RIGHT.rotated(float(b[0])), float(b[2]) * 1.4, Color(0.75, 0.5, 0.85, 0.7 * a))
