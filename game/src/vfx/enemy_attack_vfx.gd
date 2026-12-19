class_name EnemyAttackVfx
extends FxNode
## 적 공격 연출 (게임 오리지널 연출, 원작 영상 추출 아님). 무기 모양에 따라 5가지:
##  slash:  가벼운 칼 — 얇은 초승달 궤적 + 칼끝 반짝임
##  heavy:  큰 칼·도끼·낫 — 넓고 두꺼운 궤적 + 파편
##  blunt:  망치·곤봉·주먹·방패 — 내려찍는 호 + 충격 별 + 먼지 고리
##  thrust: 창·꼬치·단도 — 앞으로 뻗는 빛줄기
##  claw:   손톱·이빨 — 나란한 세 줄 할퀴기
##  gbrush: G사 패잔병 — 빛 없이 황토색 붓질로 크게 휘두른 뒤 가로로 찌르는 붓질 + 갈색 잔줄·핏방울 (사용자 제공 영상 흐름 참고)
##  redclaw: 종말 토우 — 빛 없이 붉은 갈퀴 줄 두 다발이 뒤에서 앞으로 모여 꽂힌 뒤 짧은 할퀸 자국만 남는다 (사용자 제공 영상 흐름 참고)
##  goldsmear: 황금빛의 사과 — 금빛 돌진 잔상 줄무늬 + 흩어지는 벌레 알갱이 + 바닥 핏줄 (사용자 제공 영상 흐름 참고)
##  maggot: 거짓 사과 — 섬유 고리가 열리고 구불구불한 섬유 다발 촉수가 뻗어 꽂힌다, 빛 없음 (사용자 제공 영상 흐름 참고)
##  rbthrust / rbspin / icecres / pinkswirl / dustdash / cyancres: 스테이지 2 적 7종 (사용자 제공 영상 흐름 참고, 코드로 새로 그림)
##  goldloop: 개화 동백 — 금빛 붓 고리 + 노란 빛줄기 찌르기 + 꽃잎·청백 반짝임 (사용자 제공 영상 흐름 참고)
##  smoke:  뒷골목 쥐 — 빛 없이 머리 위에서 앞으로 내리긋는 잿빛 붓질 초승달 (사용자 제공 영상 흐름 참고)
## 그 밖에 charge(예고 동안 무기 끝에 모이는 빛), 범위 공격 발동(ring/erupt/smash/line), 단테 적중 연출.

## 적 키 → [모양, 색]. 없으면 slash + 흰빛.
const STYLE := {
	"backstreet_rat": ["smoke", "#8a8a8e"], "head_rat": ["blunt", "#e8d0a0"],
	"g_remnant": ["gbrush", "#d8a468"], "g_remnant_keen": ["gbrush", "#e8b878"], "g_manager_old": ["blunt", "#f0a030"],
	"ebony_apple": ["claw", "#7ad86a"], "doom_calendar": ["blunt", "#ff8a3a"],
	"doom_clay": ["redclaw", "#d01414"], "golden_apple": ["goldsmear", "#ffd23a"], "false_apple": ["maggot", "#c8b080"],
	"kong_tough": ["slash", "#a8d8ff"], "kong_hater": ["heavy", "#ffe080"], "kong_boss": ["slash", "#80ff90"],
	"guard_stern": ["blunt", "#ffd8a0"], "guard_resolve": ["blunt", "#ff9a7a"], "guard_chief": ["blunt", "#ffffff"],
	"mariachi_joy": ["slash", "#40e8d0"], "mariachi_rhythm": ["thrust", "#f0e060"], "mariachi_aid": ["cyancres", "#40e8d0"],
	"iron_fit": ["dustdash", "#ff8a3a"], "iron_fat": ["blunt", "#ff8a3a"], "iron_boss": ["heavy", "#ffa040"],
	"slave": ["blunt", "#e0a060"], "stronger_now": ["rbthrust", "#ff2a3a"], "wanna_hit": ["rbspin", "#ff9a3a"],
	"pink_lure": ["pinkswirl", "#ff4ad8"], "pink_charm": ["claw", "#ff70c8"], "click_walk": ["rbspin", "#ff4ad8"],
	"frozen_slave": ["icecres", "#b8ecff"], "woken_neighbor": ["heavy", "#b8ecff"],
	"k_extract1": ["blunt", "#b8f03a"], "k_extract2": ["blunt", "#b8f03a"],
	"n_small_hammer": ["blunt", "#ff4a3a"], "n_mid_hammer": ["heavy", "#ff3a3a"], "guido": ["thrust", "#ff2a3a"],
	"kromer": ["thrust", "#f0d060"], "kromer2": ["claw", "#ff3a3a"],
	"four_beast": ["claw", "#ff3a3a"], "heretic_inquisitor": ["heavy", "#ff5a7a"], "writhing_beast": ["claw", "#9ae04a"],
	"pierre": ["slash", "#ff3a4a"], "jack": ["heavy", "#c81a24"], "k_drone": ["thrust", "#5aff3a"], "k_regen_drone": ["thrust", "#6aff3a"], "iron_machine": ["blunt", "#ffa83a"], "saw_machine": ["slash", "#e8c070"], "rose_spanner_vet": ["blunt", "#e8c84a"], "rose_spanner_shaky": ["slash", "#4ad8c0"], "nikolai": ["heavy", "#c8f04a"], "ego_slosh": ["heavy", "#3ae8a0"], "ego_hongjeok": ["blunt", "#f0a03a"], "ego_hongjeok_marir": ["blunt", "#f0a03a"], "t_collector3": ["heavy", "#ff9a2a"], "brazen_bull": ["heavy", "#ff6a2a"], "ego_fox_rain": ["foxrain", "#6ac8b8"], "bloom_camellia": ["bloomloop", "#ffc81a"], "gentleman_fairy": ["blunt", "#3ae8a0"], "no_one_cries": ["blunt", "#f0a03a"], "dongrang_twist": ["dgburst", "#c83a2a"], "withering_dongrang": ["heavy", "#a8783a"], "ricardo": ["heavy", "#c84aff"], "walking_pearl": ["pearl", "#7ae04a"], "contempt_spiral": ["spiral", "#ffc840"], "red_buddha": ["karma", "#ff2a3a"], "dansu_fish": ["fishbeam", "#ff2a3a"], "stray_fox": ["foxspin", "#5affc8"], "long_legs_fairy": ["llkick", "#e0282e"],
}

var style := "slash"
var color := Color.WHITE
var dir := Vector2.RIGHT
var reach := 24.0
var big := false
var _seed := 0.0


static func style_of(key: String) -> Array:
	return STYLE.get(key, ["slash", "#f0f0f0"])


## 근접 공격을 휘두르는 순간 (맞든 안 맞든).
static func swing(parent: Node, key: String, pos: Vector2, d: Vector2, reach_v: float, boss: bool, style_override: String = "") -> EnemyAttackVfx:
	var st := style_of(key)
	var st0 := style_override if style_override != "" else str(st[0])
	if st0 == "foxrain" or st0 == "bloomloop":  # 동백: 전용 연출 (CamelliaAttackVfx)
		CamelliaAttackVfx.spawn(parent, pos, d, reach_v, st0 == "bloomloop")
		return null
	if st0 == "spiral":  # 경멸의 나선: 금빛 가지를 펼치고 광선 여러 줄 + 금빛 불덩이, 핏자국 (SpiralVfx)
		SpiralVfx.spawn(parent, "attack", pos, d, reach_v)
		return null
	if st0 == "llkick":  # 키다리 요정: 긴 다리를 앞으로 뻗는 초록 궤적 → 끝에서 피 터짐·흙먼지·돌 파편 (LongLegsVfx)
		LongLegsVfx.spawn(parent, "kick", pos + Vector2(0, -14), d, reach_v)
		return null
	if st0 == "foxspin":  # 떠돌이 여우: 몸을 말아 털이 소용돌이치는 바퀴처럼 굴러 들이받음 + 청록 베기선·파편 (FoxVfx)
		FoxVfx.spawn(parent, "spin", pos + d * reach_v * 0.6 + Vector2(0, -10), d)
		return null
	if st0 == "fishbeam":  # 단수어: 입 앞 가시 폭발 원 + 대상 쪽으로 굵은 피 광선 (DansuVfx)
		var sx := signf(d.x) if absf(d.x) > 0.01 else 1.0
		var mouth := pos + Vector2(sx * 28.0, -24)
		var aim := pos + d * reach_v + Vector2(0, -10)
		DansuVfx.spawn(parent, "beam", mouth, aim - mouth, (aim - mouth).length())
		return null
	if st0 == "pearl":  # 걷는 진주: 점액이 대상을 덮고 앞으로 분사, 웅덩이가 남는다 (PearlVfx)
		PearlVfx.spawn(parent, "attack", pos, d, reach_v)
		return null
	if st0 == "dgburst":  # 동랑 (뒤틀림): 물기 적중 — 검붉은 가시 폭발 (DongrangVfx)
		DongrangVfx.spawn(parent, "burst", pos + d * reach_v * 0.9 + Vector2(0, -12), d, 22.0)
		return null
	var v := _make(parent, st0, Color(st[1]), pos, d, reach_v, boss)
	v.life = {"slash": 0.34, "heavy": 0.45, "blunt": 0.45, "thrust": 0.32, "claw": 0.34, "nail": 0.7, "smoke": 0.45, "gbrush": 0.7, "redclaw": 0.65, "goldsmear": 0.6, "maggot": 0.9, "rbthrust": 0.45, "rbspin": 0.85, "icecres": 0.55, "pinkswirl": 0.5, "dustdash": 0.55, "cyancres": 0.75, "goldloop": 0.7}.get(v.style, 0.38)
	var tip := pos + d * reach_v * 0.9 + Vector2(0, -8)
	match v.style:
		"blunt":
			Sparks.burst(parent, tip + Vector2(0, 6), v.color, 16 if boss else 10, 50.0, 130.0, 0.3, Vector2.UP, 1.2, 1.4, Vector2(0, 260))
			Sparks.burst(parent, tip + Vector2(0, 8), Color(0.75, 0.7, 0.62, 0.7), 8, 20.0, 60.0, 0.45, Vector2.ZERO, PI, 2.2, Vector2(0, -20), 6.0)
			if Gfx.high:
				Shockwave.spawn(parent, tip + Vector2(0, 8), reach_v * (1.2 if boss else 0.8), 0.01, 0.3)
		"heavy":
			Sparks.burst(parent, tip, v.color, 16 if boss else 11, 80.0, 200.0, 0.3, d, 0.7, 1.4, Vector2(0, 120))
		"gbrush", "redclaw", "goldsmear", "maggot", "dustdash", "pinkswirl":
			pass
		"icecres":
			Sparks.burst(parent, tip, Color(0.75, 0.92, 1.0), 10, 50.0, 140.0, 0.3, d, 1.0, 1.3, Vector2(0, 120))  # 빛 불티 없음 (붓질·핏방울은 _draw_base 에서)
		"thrust", "nail":
			Sparks.burst(parent, tip + d * 6.0, v.color, 9, 80.0, 160.0, 0.2, d, 0.35, 1.2, Vector2.ZERO)
		_:
			Sparks.burst(parent, tip, v.color, 8, 60.0, 150.0, 0.2, d.rotated(0.9), 0.5, 1.1, Vector2(0, 80))
	return v


## 예고 동안 무기 끝에 모이는 빛 (보스·범위 공격은 더 크게).
static func charge(parent: Node, key: String, pos: Vector2, time: float, boss: bool) -> EnemyAttackVfx:
	var v := _make(parent, "charge", Color(style_of(key)[1]), pos, Vector2.RIGHT, 10.0, boss)
	v.life = maxf(0.15, time)
	return v


## 범위 공격 발동: ring(충격파) / erupt(솟구치는 덩굴) / smash(내려찍기) / line(꿰뚫기).
static func hazard(parent: Node, kind: String, pos: Vector2, col: Color, r: float, d: Vector2 = Vector2.RIGHT, length: float = 0.0) -> EnemyAttackVfx:
	var v := _make(parent, "hz_" + kind, col, pos, d, r, false)
	v.life = 0.55 if kind != "nail" else 0.9
	v.reach = r if not kind in ["line", "nail", "devour", "scan", "syringe"] else length
	if kind == "syringe":
		v.life = 0.5
	match kind:
		"ring":
			Sparks.burst(parent, pos, col, 16, 80.0, 180.0, 0.35, Vector2.ZERO, PI, 1.4, Vector2.ZERO, 3.0)
			if Gfx.high:
				Shockwave.spawn(parent, pos, r * 1.3, 0.016, 0.45)
		"erupt":
			Sparks.burst(parent, pos, col, 10, 60.0, 150.0, 0.4, Vector2.UP, 0.5, 1.5, Vector2(0, 200))
		"smash":
			Sparks.burst(parent, pos, col, 12, 60.0, 150.0, 0.35, Vector2.UP, 1.3, 1.5, Vector2(0, 280))
			Sparks.burst(parent, pos, Color(0.7, 0.62, 0.5, 0.7), 10, 20.0, 70.0, 0.5, Vector2.ZERO, PI, 2.4, Vector2(0, -20), 6.0)
			if Gfx.high:
				Shockwave.spawn(parent, pos, r * 1.4, 0.014, 0.35)
		"syringe":  # 주사가 꽂히며 초록 액체가 튄다
			Sparks.burst(parent, pos, col, 12, 50.0, 130.0, 0.4, Vector2.UP, 1.2, 1.4, Vector2(0, 240))
		"scan":
			Sparks.burst(parent, pos + d * length * 0.5, col, 10, 20.0, 60.0, 0.35, Vector2.ZERO, PI, 1.0, Vector2.ZERO)
		"line", "nail", "devour":
			Sparks.burst(parent, pos + d * length, col, 8, 60.0, 140.0, 0.3, d, 0.5, 1.3, Vector2.ZERO)
	return v


## 단테가 맞았을 때: 붉은 섬광 + 적 무기 색 파편 + (상태 효과가 붙으면) 그 색 고리.
static func hit_player(parent: Node, key: String, pos: Vector2, d: Vector2, boss: bool, status_col: Color = Color(0, 0, 0, 0)) -> void:
	var col := Color(style_of(key)[1])
	HitSpark.spawn(parent, pos, Color("#ff5a4a"), d, 1.5 if boss else 1.15)
	Sparks.burst(parent, pos, col, 8 if boss else 5, 60.0, 150.0, 0.25, d, 0.8, 1.3, Vector2(0, 140))
	var v := _make(parent, "hit", status_col if status_col.a > 0.0 else col, pos, d, 14.0 if boss else 10.0, boss)
	v.life = 0.4
	if boss and Gfx.high:
		Shockwave.spawn(parent, pos, 26.0, 0.012, 0.3)


static func _make(parent: Node, st: String, col: Color, pos: Vector2, d: Vector2, r: float, boss: bool) -> EnemyAttackVfx:
	var v := EnemyAttackVfx.new()
	v.style = st
	v.color = col
	v.dir = d.normalized() if d.length() > 0.01 else Vector2.RIGHT
	v.reach = r
	v.big = boss
	v.position = pos
	v.z_index = 20
	v._seed = randf() * TAU
	parent.add_child(v)
	return v


func _draw_base() -> void:
	var p := clampf(t / life, 0.0, 1.0)
	var a := 1.0 - p
	match style:
		"heavy", "blunt":  # 어두운 궤적 테두리 (밝은 배경에서도 보이게)
			var k := 1.3 if big else 1.0
			var arc := _arc_pts(p, k)
			if arc.size() > 1:
				draw_polyline(arc, Color(0.05, 0.03, 0.03, 0.35 * a), (6.0 if style == "heavy" else 4.0) * k)
		"smoke":  # 잿빛 붓질 초승달: 등 뒤 위에서 앞 아래로 휘어 내려오며 여러 결로 번지고 금방 흩어진다
			var sweep := Fx.ease_out(minf(1.0, p * 3.0))
			var flip := 1.0 if dir.x >= 0.0 else -1.0
			var c := Vector2(reach * 0.25 * flip, -6.0)
			var r := reach * 0.8
			var a0 := -PI * 0.95
			var a1 := a0 + (PI * 1.15) * sweep
			for k in 5:
				var pts := PackedVector2Array()
				var rr := r + (k - 2) * 1.6
				for i in 16:
					var ang := lerpf(a0 + (a1 - a0) * 0.35 * p, a1, float(i) / 15.0)
					pts.append(c + Vector2(cos(ang) * rr * flip, sin(ang) * rr * 0.7))
				var shade := 0.42 + 0.14 * (k % 3) if k != 2 else 0.12
				draw_polyline(pts, Color(shade, shade, shade + 0.02, (0.85 - absf(k - 2) * 0.12) * a), 2.5 if k == 2 else 2.0)
			# 흩어지는 연기 부스러기
			for i in 5:
				var ang := a1 - i * 0.25
				var q := c + Vector2(cos(ang) * (r + 3.0 * p) * flip, sin(ang) * r * 0.7) + Vector2(0, -4.0 * p)
				draw_circle(q, 1.5 + 2.0 * p, Color(0.55, 0.55, 0.58, 0.45 * a))
		"gbrush":  # 황토 붓질: ① 등 뒤에서 위로 크게 휘두르는 타원 초승달 → ② 가로로 찌르는 뾰족한 붓질 → 갈색 잔줄 + 핏방울
			var flip := 1.0 if dir.x >= 0.0 else -1.0
			var lift := dir.y * reach * 0.35
			var tan_c := color
			var brown := Color(0.42, 0.28, 0.16)
			if p < 0.55:
				var q := p / 0.55
				var c := Vector2(reach * 0.3 * flip, -8.0 + lift)
				var rx := reach * 0.95
				var ry := reach * 0.45
				var head := lerpf(PI * 0.95, PI * 2.4, Fx.ease_out(minf(1.0, q * 1.25), 2.0))
				var tail := maxf(PI * 0.95, head - 3.2 + q * 1.2)
				var fade := 1.0 - maxf(0.0, q - 0.55) / 0.45
				var col := tan_c.lerp(brown, clampf((q - 0.45) * 2.0, 0.0, 1.0))
				var outer := PackedVector2Array()
				var inner := PackedVector2Array()
				var n := 18
				for i in n + 1:
					var f := float(i) / n
					var ang := lerpf(tail, head, f)
					var w := (0.6 + 5.4 * pow(f, 1.3)) * (1.0 - 0.6 * maxf(0.0, f - 0.9) / 0.1)
					var jag := sin(i * 2.3 + _seed) * 0.6
					outer.append(c + Vector2(cos(ang) * (rx + w + jag) * flip, sin(ang) * (ry + w * 0.5)))
					inner.append(c + Vector2(cos(ang) * (rx - w * 0.4) * flip, sin(ang) * (ry - w * 0.3)))
				inner.reverse()
				var poly := outer + inner
				if poly.size() >= 3 and Geometry2D.triangulate_polygon(poly).size() > 0:
					draw_colored_polygon(poly, Color(col, 0.92 * fade))
				# 마른 붓 결 (어두운 잔줄)
				for k in 2:
					var pts := PackedVector2Array()
					for i in 10:
						var ang := lerpf(tail + 0.3, head - 0.1, float(i) / 9.0)
						var rr := rx + 1.0 + k * 1.6
						pts.append(c + Vector2(cos(ang) * rr * flip, sin(ang) * (ry + 0.5 + k)))
					draw_polyline(pts, Color(brown.darkened(0.3), 0.55 * fade), 1.0)
			if p > 0.5:
				var s := (p - 0.5) / 0.5
				var y := -8.0 + lift
				var x0 := -reach * 0.35
				var ext := reach * 1.45 * Fx.ease_out(minf(1.0, s * 4.0))
				var body_a := clampf(1.0 - (s - 0.25) * 3.0, 0.0, 1.0)
				if body_a > 0.0:
					# 뾰족한 가로 붓질 (위로 솟은 가시 하나)
					var top := PackedVector2Array()
					var bot := PackedVector2Array()
					for i in 13:
						var f := float(i) / 12.0
						var x := x0 + (ext - x0) * f
						var th := 3.2 * sin(f * PI) + 0.4
						var spike := maxf(0.0, 1.0 - absf(f - 0.42) / 0.07) * 7.0
						top.append(Vector2(x * flip, y - th - spike + sin(i * 3.1 + _seed) * 0.5))
						bot.append(Vector2(x * flip, y + th * 0.8 + maxf(0.0, 1.0 - absf(f - 0.5) / 0.08) * 4.0))
					bot.reverse()
					var poly2 := top + bot
					if Geometry2D.triangulate_polygon(poly2).size() > 0:
						draw_colored_polygon(poly2, Color(tan_c, 0.95 * body_a))
				# 남는 갈색 잔줄
				var la := clampf(s * 3.0, 0.0, 1.0) * (1.0 - maxf(0.0, s - 0.6) / 0.4)
				for k in 4:
					var yy := y + (k - 1.5) * 1.8 + sin(k * 1.9 + _seed) * 0.6
					var xa := x0 * (0.6 + 0.2 * k)
					var xb := reach * (1.25 + 0.15 * (k % 2)) + 6.0 * s
					draw_line(Vector2(xa * flip, yy), Vector2(xb * flip, yy), Color(brown.lerp(tan_c, 0.3 * (k % 2)), 0.8 * la), 1.0 if k % 2 == 0 else 1.6)
				# 핏방울 (적중 지점 근처에서 튀어 떨어진다)
				if s > 0.2:
					var bs := (s - 0.2) / 0.8
					for i in 6:
						var ang := -0.9 + i * 0.4 + sin(i * 2.7 + _seed) * 0.2
						var sp := 6.0 + 4.0 * fmod(i * 1.37 + _seed, 1.0)
						var q2 := Vector2(reach * 0.95 * flip, y) + Vector2(cos(ang) * sp * bs * flip, sin(ang) * sp * bs + 10.0 * bs * bs)
						draw_circle(q2, 1.6 - bs * 0.8 + (0.8 if i == 0 else 0.0), Color(0.62, 0.06, 0.06, 0.9 * (1.0 - bs)))
		"redclaw":  # 붉은 갈퀴: 위·아래 두 다발(각 4줄)이 등 뒤에서 휘어 들어와 앞쪽 한 점으로 모인다 → 꼬리부터 거둬지고 할퀸 자국
			var flip := 1.0 if dir.x >= 0.0 else -1.0
			var lift := dir.y * reach * 0.35
			var tip := Vector2(reach * 1.05 * flip, -7.0 + lift)
			var red := color
			var head := Fx.ease_out(minf(1.0, p * 4.5))
			var tail := clampf((p - 0.22) / 0.38, 0.0, 1.0) * 0.97
			if tail < 0.96:
				for side in 2:
					var sy := -1.0 if side == 0 else 1.0
					for k in 4:
						var start := Vector2(-reach * (0.95 - k * 0.08) * flip, -7.0 + lift + sy * (9.0 + k * 3.0) - (5.0 if side == 0 else 0.0))
						var ctrl := Vector2(reach * 0.55 * flip, -7.0 + lift + sy * (13.0 + k * 2.0))
						var end := tip + Vector2(-k * 1.2 * flip, sy * k * 1.3)
						var n := 14
						var prev := Vector2.ZERO
						for i in n + 1:
							var u := lerpf(tail, head, float(i) / n)
							var q := start.lerp(ctrl, u).lerp(ctrl.lerp(end, u), u)
							if i > 0:
								var f := float(i) / n
								var w := (0.6 + (1.8 if side == 0 else 1.3) * sin(f * PI * 0.85)) * (1.0 - 0.15 * k)
								draw_line(prev, q, Color(red.darkened(0.15 * (k % 2)), 0.95), w)
							prev = q
			# 남는 할퀸 자국 (짧은 빗금 + 핏물)
			if p > 0.3:
				var m := (p - 0.3) / 0.7
				var ma := 1.0 - m
				for k in 4:
					var o := tip + Vector2((-3.0 + k * 2.2) * flip, -4.0 + k * 0.8)
					draw_line(o, o + Vector2(3.0 * flip, 10.0 - k * 0.5), Color(red, 0.95 * ma), 1.5)
				for i in 4:
					var dq := tip + Vector2((sin(i * 2.1 + _seed) * 4.0) * flip, 2.0 + i + 8.0 * m * m)
					draw_circle(dq, 0.9, Color(red.darkened(0.3), 0.8 * ma))
		"goldsmear":  # 황금빛의 사과: 금빛 돌진 잔상 줄무늬가 앞으로 길게 번지고, 벌레 알갱이가 흩어지며 바닥에 핏줄이 남는다
			var perp := dir.orthogonal()
			var o := Vector2(0, -8)
			var ext := reach * 1.6 * Fx.ease_out(minf(1.0, p * 3.0))
			var x0 := -reach * 0.5 + reach * 1.3 * clampf((p - 0.3) / 0.55, 0.0, 1.0)
			var sa := clampf(1.0 - (p - 0.45) / 0.5, 0.0, 1.0)
			if ext > x0 and sa > 0.0:
				for k in 7:
					var off := perp * ((k - 3) * 1.7 + sin(k * 2.3 + _seed) * 0.5)
					var l0 := x0 + absf(k - 3) * 2.5 + 3.0 * sin(k * 1.3 + _seed)
					var l1 := ext - absf(k - 3) * 3.0
					if l1 > l0:
						var cc := Color("#ffd23a").lerp(Color("#fff2a8"), float(k % 3) / 2.0)
						draw_line(o + off + dir * l0, o + off + dir * l1, Color(cc, 0.9 * sa), 2.0 if k % 2 == 0 else 1.4)
			# 바닥 핏줄
			var ba := minf(1.0, p * 4.0) * (1.0 - maxf(0.0, p - 0.6) / 0.4)
			var foot := Vector2(0, 3)
			draw_line(foot - dir * reach * 0.3, foot + dir * ext * 0.95, Color(0.55, 0.05, 0.05, 0.8 * ba), 1.2)
			for i in 3:
				draw_circle(foot + dir * ext * (0.3 + 0.25 * i) + perp * sin(i * 3.3 + _seed) * 1.5, 1.2, Color(0.5, 0.04, 0.04, 0.7 * ba))
			# 흩어지는 벌레 알갱이
			if p > 0.15:
				var m := (p - 0.15) / 0.85
				for i in 8:
					var ang := -PI * 0.5 + (i - 3.5) * 0.35 + sin(i * 1.9 + _seed) * 0.2
					var sp := 14.0 + 10.0 * fmod(i * 0.618 + _seed, 1.0)
					var v := (dir * 0.8 + Vector2.RIGHT.rotated(ang) * 0.6).normalized() if i % 2 == 0 else Vector2.RIGHT.rotated(ang)
					var q := o + dir * ext * 0.8 + v * sp * m + Vector2(0, 30.0 * m * m)
					draw_circle(q, 1.3, Color(0.36, 0.26, 0.16, 0.95 * (1.0 - m)))
					draw_circle(q + Vector2(-0.4, -0.4), 0.5, Color(0.6, 0.5, 0.36, 0.9 * (1.0 - m)))
		"maggot":  # 거짓 사과: 입 앞에 섬유 고리가 열리고, 섬유 다발 촉수가 구불구불 뻗어 꽂힌 뒤 끝에 납작한 고리 → 거둬지며 바닥에 핏줄
			var perp := dir.orthogonal()
			var o := Vector2(0, -6)
			var tan_c := color
			var dark := Color(0.32, 0.24, 0.15)
			var mouth := o + dir * 6.0
			if p < 0.4:
				var g := Fx.ease_out(minf(1.0, p * 5.0))
				var ra := 1.0 - maxf(0.0, p - 0.25) / 0.15
				for j in 3:
					Fx.ring(self, mouth, (5.0 + j * 4.0) * g, 1.6, Color(tan_c.lerp(dark, j * 0.35), 0.9 * ra), 0.3, dir.angle() + PI * 0.5, 28)
				for i in 10:
					var ang := TAU * i / 10.0 + _seed
					var rv := Vector2(cos(ang) * 0.3, sin(ang)).rotated(dir.angle())
					draw_line(mouth + rv * 3.0 * g, mouth + rv * 14.0 * g, Color(dark, 0.7 * ra), 1.0)
			var grow := Fx.ease_out(clampf((p - 0.1) * 4.0, 0.0, 1.0))
			var ext := reach * 2.0 * grow
			var x0 := 6.0 + reach * 1.9 * clampf((p - 0.6) / 0.35, 0.0, 1.0)
			if ext > x0 + 1.0:
				for k in 5:
					var pts := PackedVector2Array()
					for i in 17:
						var f := float(i) / 16.0
						var x := lerpf(x0, ext, f)
						var wv := sin(x * 0.22 + k * 0.9 + _seed) * (3.5 + k * 0.4) * sin(f * PI)
						pts.append(o + dir * x + perp * (wv + (k - 2) * 1.1))
					draw_polyline(pts, Color(tan_c.lerp(dark, float(k % 3) * 0.3), 0.95), 2.2 if k == 2 else 1.4)
				# 끝에서 튀는 섬유 조각
				for i in 6:
					var sp := dir * (ext + 2.0 + i * 1.5) + perp * sin(i * 2.7 + _seed) * 6.0
					draw_line(o + sp, o + sp + (dir + perp * sin(i * 1.3) * 0.8).normalized() * 4.0, Color(tan_c, 0.8), 1.0)
			# 대상 위 납작한 고리
			if p > 0.3 and p < 0.85:
				var tp := (p - 0.3) / 0.55
				var tip := o + dir * reach * 2.0 + Vector2(0, 6)
				for j in 3:
					Fx.ring(self, tip, (5.0 + j * 4.0) * Fx.ease_out(minf(1.0, tp * 3.0)), 1.6, Color(tan_c.lerp(dark, j * 0.35), 0.85 * (1.0 - tp)), 0.32, 0.0, 28)
			# 바닥 핏줄
			var ba := clampf((p - 0.2) * 4.0, 0.0, 1.0) * (1.0 - maxf(0.0, p - 0.75) / 0.25)
			draw_line(Vector2(0, 4), Vector2(0, 4) + dir * reach * 2.0 * grow, Color(0.55, 0.05, 0.05, 0.8 * ba), 1.3)
		"rbspin":  # 무지개 회전: 날아가는 너트·볼트 알갱이 + 바깥 검은 잔상 고리 + 바닥 핏줄
			var o := Vector2(0, -12)
			var rx := reach * 1.25 * Fx.ease_out(minf(1.0, p * 3.0))
			if p > 0.45:
				Fx.ring(self, o + Vector2(0, 2), rx * 1.08, 1.4, Color(0.05, 0.04, 0.05, 0.6 * a), 0.28, 0.0, 40)
			for i in 9:
				var ang := TAU * i / 9.0 + _seed
				var m := minf(1.0, p * 1.6)
				var q := o + Vector2(cos(ang) * (8.0 + rx * 0.9 * m), sin(ang) * 6.0 * m + 26.0 * m * m)
				draw_arc(q, 1.4, 0.0, TAU, 8, Color.from_hsv(fmod(i * 0.13 + _seed, 1.0), 0.6, 1.0, 0.9 * a), 1.0)
			draw_line(Vector2(-reach * 0.4, 4), Vector2(reach * 1.2, 4).rotated(0.0), Color(0.55, 0.05, 0.05, 0.7 * minf(1.0, p * 4.0) * a), 1.2)
		"icecres":  # 얼음 초승달: 커다란 옅은 푸른 초승달 몸 + 안쪽 결정 결
			var flip := 1.0 if dir.x >= 0.0 else -1.0
			var c := Vector2(reach * 0.15 * flip, -12.0 + dir.y * reach * 0.3)
			var R := reach * 1.15
			var sw := Fx.ease_out(minf(1.0, p * 4.0))
			var a0 := -PI * 0.85
			var a1 := lerpf(a0, PI * 0.38, sw)
			var thin := 1.0 - clampf((p - 0.45) / 0.4, 0.0, 1.0)
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			for i in 21:
				var f := float(i) / 20.0
				var ang := lerpf(a0, a1, f)
				var w := (2.0 + 8.0 * sin(f * PI)) * thin + 0.6
				outer.append(c + Vector2(cos(ang) * R * flip, sin(ang) * R))
				inner.append(c + Vector2(cos(ang) * (R - w) * flip, sin(ang) * (R - w)))
			inner.reverse()
			var poly := outer + inner
			if Geometry2D.triangulate_polygon(poly).size() > 0:
				draw_colored_polygon(poly, Color(0.55, 0.8, 0.95, 0.75 * a))
			for i in 7:
				var f := 0.15 + i * 0.11
				var ang := lerpf(a0, a1, f)
				var r0 := R - 2.0 - 5.0 * fmod(i * 0.37 + _seed, 1.0) * thin
				var q := c + Vector2(cos(ang) * r0 * flip, sin(ang) * r0)
				draw_line(q, q + Vector2(cos(ang + 1.6) * 3.0 * flip, sin(ang + 1.6) * 3.0), Color(0.2, 0.45, 0.75, 0.8 * a), 1.0)
		"pinkswirl":  # 분홍 소용돌이 베기: 검은 소용돌이 원반 + 흰 초승달 + 분홍 연기 + 돌 부스러기
			var c := Vector2(0, -8) + dir * reach * 0.55
			var g := Fx.ease_out(minf(1.0, p * 3.0))
			var rot := p * TAU * 1.5 + _seed
			for k in 3:
				var pts := PackedVector2Array()
				for i in 14:
					var f := float(i) / 13.0
					var ang := rot + k * TAU / 3.0 + f * 2.6
					pts.append(c + Vector2(cos(ang), sin(ang) * 0.6) * (3.0 + 9.0 * f) * g)
				draw_polyline(pts, Color(0.16, 0.11, 0.1, 0.85 * a), 2.2)
			var outer := PackedVector2Array()
			var inner := PackedVector2Array()
			for i in 13:
				var f := float(i) / 12.0
				var ang := rot * 1.3 + f * 2.4
				var w := 3.2 * sin(f * PI) + 0.3
				outer.append(c + Vector2(cos(ang), sin(ang) * 0.55) * 11.0 * g)
				inner.append(c + Vector2(cos(ang), sin(ang) * 0.55) * (11.0 - w) * g)
			inner.reverse()
			var cres := outer + inner
			if g > 0.2 and Geometry2D.triangulate_polygon(cres).size() > 0:
				draw_colored_polygon(cres, Color(0.95, 0.95, 0.95, 0.95 * a))
			for i in 7:
				var ang := TAU * i / 7.0 + _seed
				draw_circle(c + Vector2(cos(ang) * 12.0, sin(ang) * 7.0) * g, 1.0 + 1.2 * p, Color(0.95, 0.3, 0.85, 0.5 * a))
			for i in 4:
				var ang := -0.8 + i * 0.5
				var q := c + dir * 6.0 + Vector2(cos(ang), sin(ang)).rotated(dir.angle()) * 18.0 * p + Vector2(0, 14.0 * p * p)
				draw_circle(q, 1.3, Color(0.45, 0.4, 0.36, 0.9 * a))
		"dustdash":  # 흙먼지 돌진: 뒤에서 이어지는 갈색 속도선 + 바닥 흙먼지 + 주황 불티 + 돌 부스러기 + 핏줄 (빛 없음)
			var perp := dir.orthogonal()
			var la := 1.0 - maxf(0.0, p - 0.35) / 0.65
			for k in 8:
				var yy := -16.0 + k * 2.0 + sin(k * 2.1 + _seed)
				var x0 := -reach * (1.1 + 0.3 * fmod(k * 0.53 + _seed, 1.0)) + reach * 0.6 * p
				var x1 := reach * (0.4 + 0.2 * (k % 3))
				draw_line(Vector2(0, yy) + dir * x0, Vector2(0, yy) + dir * x1, Color(0.55, 0.48, 0.4, 0.7 * la), 1.0 if k % 2 else 1.6)
			for i in 6:
				var x := -reach * 1.0 + i * reach * 0.28
				var q := Vector2(0, 2) + dir * x + perp * sin(i * 1.7) * 1.5
				draw_circle(q, (1.5 + i * 0.35) * (0.6 + 0.6 * p), Color(0.6, 0.52, 0.42, 0.45 * la))
			for i in 4:
				draw_circle(Vector2(0, -8) + dir * reach * (0.1 + 0.15 * i) + Vector2(0, -3.0 * p * i), 0.8, Color(1.0, 0.55, 0.15, 0.9 * a))
			for i in 5:
				var ang := -1.2 + i * 0.45
				var q := Vector2(0, -6) + dir * reach + Vector2(cos(ang), sin(ang)).rotated(dir.angle()) * 22.0 * p + Vector2(0, 20.0 * p * p)
				draw_circle(q, 1.5, Color(0.45, 0.38, 0.3, 0.9 * a))
			draw_line(Vector2(0, 4), Vector2(0, 4) + dir * reach * 1.3, Color(0.55, 0.05, 0.05, 0.75 * minf(1.0, p * 4.0) * a), 1.2)
		"cyancres":  # 분홍 리본 휘두르기 → 청록 겹 초승달 (외곽 어두운 선)
			var flip := 1.0 if dir.x >= 0.0 else -1.0
			if p < 0.4:
				var q := p / 0.4
				var pts := PackedVector2Array()
				var h := lerpf(PI * 0.9, PI * 0.1, Fx.ease_out(q))
				for i in 12:
					var ang := lerpf(h + 1.6, h, float(i) / 11.0)
					pts.append(Vector2(cos(ang) * reach * 0.8 * flip, 2.0 + sin(ang) * 4.0))
				draw_polyline(pts, Color(0.85, 0.22, 0.42, 0.9 * (1.0 - q)), 2.2)
				for i in 4:
					draw_circle(Vector2((-4.0 + i * 3.0) * flip, -18.0 - i * 2.0 * q), 0.9, Color(1.0, 0.8, 0.2, 1.0 - q))
			if p > 0.3:
				var s2 := (p - 0.3) / 0.7
				var c := Vector2(reach * 0.75 * flip, -9.0 + dir.y * reach * 0.3)
				var arc := Fx.arc_points(c, 13.0, -PI * 0.55, PI * 0.55, 16)
				for i in arc.size():
					arc[i] = c + Vector2((arc[i].x - c.x) * flip, arc[i].y - c.y)
				draw_polyline(arc, Color(0.04, 0.1, 0.12, 0.6 * (1.0 - s2)), 1.0)
		"goldloop":  # 개화 동백: 몸을 감싸는 짙은 금빛 붓 고리 + 흩날리는 노란 꽃잎 + 바닥 핏줄
			var o := Vector2(0, -10)
			var sw := Fx.ease_out(minf(1.0, p * 2.5))
			var st := -PI * 0.6 + p * 1.2
			var pts := PackedVector2Array()
			for i in 25:
				var f := float(i) / 24.0
				var ang := st + f * PI * 1.8 * sw
				pts.append(o + Vector2(cos(ang) * 15.0, sin(ang) * 10.0).rotated(-0.35 * (1.0 if dir.x >= 0.0 else -1.0)))
			draw_polyline(pts, Color(0.5, 0.36, 0.06, 0.9 * a), 4.5)
			for i in 9:
				var ang := TAU * i / 9.0 + _seed
				var m := minf(1.0, p * 1.4)
				var q := o + Vector2(cos(ang), sin(ang) * 0.7) * (10.0 + 16.0 * m) + Vector2(0, 16.0 * m * m)
				draw_set_transform(q, ang + p * 6.0, Vector2(1.0, 0.55))
				draw_circle(Vector2.ZERO, 2.0, Color(1.0, 0.82, 0.1, 0.95 * a))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_line(Vector2(0, 4) - dir * reach * 0.3, Vector2(0, 4) + dir * reach * 1.3, Color(0.55, 0.05, 0.05, 0.7 * minf(1.0, p * 4.0) * a), 1.2)
		"nail", "hz_nail":  # 박힌 검은 못 (천천히 사라진다)
			var at := dir * reach * (0.9 if style == "nail" else 1.0) + (Vector2(0, -6) if style == "nail" else Vector2.ZERO)
			var shown := clampf((p - (0.25 if style == "nail" else 0.15)) * 6.0, 0.0, 1.0)
			if shown > 0.0:
				var ca := Color(0.06, 0.05, 0.05, minf(1.0, a * 2.0) * shown)
				draw_line(at - dir * 14.0, at + dir * 2.0, ca, 3.0)
				draw_line(at - dir * 14.0 + Vector2(-dir.y, dir.x) * 4.0, at - dir * 14.0 - Vector2(-dir.y, dir.x) * 4.0, ca, 3.0)
		"hz_devour":  # 뻗었다 오므라드는 붉은 손들
			var perp := Vector2(-dir.y, dir.x)
			var ext := sin(minf(1.0, p * 1.4) * PI) * reach
			for i in 3:
				var off := perp * (i - 1) * 6.0
				var tip := dir * ext + off * (1.0 + p)
				draw_line(off * 0.3, tip, Color(0.6, 0.06, 0.1, a), 3.0)
				for f in 3:
					draw_line(tip, tip + (dir.rotated(-0.7 + f * 0.7)) * 5.0, Color(0.75, 0.12, 0.14, a), 1.5)
		"hz_erupt":  # 솟구친 가시 덩굴
			for i in 6:
				var ang := TAU * i / 6.0 + _seed
				var base := Vector2.RIGHT.rotated(ang) * reach * 0.45
				var h := reach * 1.5 * Fx.ease_out(minf(1.0, p * 3.0)) * (1.0 - maxf(0.0, p - 0.6) * 2.0)
				draw_colored_polygon(PackedVector2Array([base + Vector2(-2.5, 0), base + Vector2(2.5, 0), base + Vector2(0.5, -h)]), Color(0.12, 0.1, 0.08, a))
		"hz_smash":  # 금 간 바닥
			for i in 5:
				var ang := TAU * i / 5.0 + _seed
				var q := Vector2.RIGHT.rotated(ang)
				var l := reach * (0.6 + 0.5 * sin(i * 1.7 + _seed))
				draw_line(q * 3.0, q * l * Fx.ease_out(minf(1.0, p * 4.0)), Color(0.1, 0.07, 0.05, 0.7 * a), 1.5)


func draw_glow(ci: CanvasItem) -> void:
	var p := clampf(t / life, 0.0, 1.0)
	var a := 1.0 - p
	var k := 1.3 if big else 1.0
	match style:
		"slash", "heavy":
			var arc := _arc_pts(p, k)
			if arc.size() > 1:
				var n := arc.size()
				var widths := PackedFloat32Array()
				var cols := PackedColorArray()
				var w := (9.0 if style == "heavy" else 5.5) * k
				for i in n:
					var f := float(i) / (n - 1)
					widths.append(w * sin(f * PI) + 0.5)
					cols.append(Color(color, a * (0.3 + 0.7 * f)))
				Fx.ribbon(ci, arc, widths, cols)
				for i in n:
					cols[i] = Color(1, 1, 1, a * 0.9 * float(i) / (n - 1))
					widths[i] *= 0.4
				Fx.ribbon(ci, arc, widths, cols)
				Fx.glow(ci, arc[n - 1], 11.0 * k, Color(color, a))
				Fx.star(ci, arc[n - 1], 12.0 * k * a, Color(1, 1, 1, a))
		"blunt":
			var arc := _arc_pts(minf(1.0, p * 2.0), k)
			if arc.size() > 1:
				Fx.ribbon(ci, arc, _flat(arc.size(), 6.0 * k), _fade(arc.size(), color, a))
			var tip := dir * reach * 0.9 + Vector2(0, -2)
			var q := Fx.ease_out(p)
			Fx.glow(ci, tip, (16.0 + 14.0 * q) * k, Color(color, a * 0.9))
			Fx.glow(ci, tip, 8.0 * k, Color(1, 1, 1, a))
			Fx.ring(ci, tip + Vector2(0, 4), (8.0 + 30.0 * q) * k, 3.0 * a + 0.8, Color(color, a), 0.45)
			for i in 4:  # 충격 별
				var d := Vector2.RIGHT.rotated(_seed + i * PI / 2.0)
				Fx.streak(ci, tip, tip + d * (10.0 + 22.0 * q) * k, 3.0, Color(1, 1, 1, a * 0.9))
		"thrust", "nail":
			var q := Fx.ease_out(minf(1.0, p * (2.5 if style == "thrust" else 5.0)))
			var a0 := dir * reach * 0.2 + Vector2(0, -8)
			var a1 := a0 + dir * reach * 1.5 * q
			Fx.streak(ci, a0, a1, 7.0 * k * a, Color(color, a))
			Fx.streak(ci, a0, a1, 2.8 * k * a, Color(1, 1, 1, a))
			Fx.glow(ci, a1, 12.0 * k, Color(color, a))
			Fx.star(ci, a1, 12.0 * k * a, Color(1, 1, 1, a))
		"goldsmear":
			var ext := reach * 1.6 * Fx.ease_out(minf(1.0, p * 3.0))
			var x0 := -reach * 0.5 + reach * 1.3 * clampf((p - 0.3) / 0.55, 0.0, 1.0)
			var sa := clampf(1.0 - (p - 0.45) / 0.5, 0.0, 1.0)
			if ext > x0 and sa > 0.0:
				var c0 := Vector2(0, -8) + dir * x0
				var c1 := Vector2(0, -8) + dir * ext
				Fx.streak(ci, c0, c1, 14.0 * sa, Color(1.0, 0.82, 0.2, 0.55 * sa))
				Fx.glow(ci, c0.lerp(c1, 0.6), 18.0, Color(1.0, 0.8, 0.25, 0.5 * sa))
		"rbthrust":  # 붉은 빛줄기 찌르기 + 청록·자홍 번짐 + 끝에 세로 무지개 초승달
			var o := Vector2(0, -9)
			var ext := reach * 1.8 * Fx.ease_out(minf(1.0, p * 5.0))
			var b0 := o - dir * reach * 0.6
			var b1 := o + dir * ext
			Fx.streak(ci, b0, b1, 9.0 * a, Color(1.0, 0.12, 0.15, a))
			Fx.streak(ci, b0, b1, 2.4 * a, Color(1, 1, 1, a))
			var perp := dir.orthogonal()
			Fx.streak(ci, o + perp * 3.0, o + perp * 3.0 + dir * reach * 0.7, 4.0 * a, Color(0.2, 0.9, 1.0, 0.8 * a))
			Fx.streak(ci, o - perp * 2.0, o - perp * 2.0 + dir * reach * 0.6, 3.5 * a, Color(1.0, 0.2, 0.9, 0.8 * a))
			var tip := o + dir * reach * 1.05
			var cr := 11.0 * (0.6 + 0.4 * Fx.ease_out(minf(1.0, p * 3.0)))
			var pts := PackedVector2Array()
			var ws := PackedFloat32Array()
			var cs := PackedColorArray()
			for i in 15:
				var f := float(i) / 14.0
				var ang := dir.angle() + lerpf(-1.3, 1.3, f)
				pts.append(tip - dir * cr * 0.6 + Vector2.RIGHT.rotated(ang) * cr)
				ws.append(3.5 * sin(f * PI) * a + 0.4)
				cs.append(Color.from_hsv(f * 0.8, 0.9, 1.0, a))
			Fx.ribbon(ci, pts, ws, cs)
			Fx.glow(ci, tip, 12.0, Color(1.0, 0.3, 0.4, 0.7 * a))
		"rbspin":  # 무지개 회전 고리 여러 겹 + 주황 잔상 줄 + 머리 위 노란 고리
			var o := Vector2(0, -12)
			var rx := reach * 1.25 * Fx.ease_out(minf(1.0, p * 3.0))
			var phi := p * TAU * 2.2 + _seed
			for j in 3:
				var r := rx * (0.7 + 0.18 * j)
				var pts := PackedVector2Array()
				var ws := PackedFloat32Array()
				var cs := PackedColorArray()
				for i in 25:
					var f := float(i) / 24.0
					var ang := phi + j * 1.9 + f * 4.6
					pts.append(o + Vector2(cos(ang) * r, sin(ang) * r * 0.28 + (j - 1) * 2.0))
					ws.append((1.0 + 4.0 * f) * a)
					cs.append(Color.from_hsv(fmod(f * 0.9 + p + j * 0.3, 1.0), 0.9, 1.0, a * (0.3 + 0.7 * f)))
				Fx.ribbon(ci, pts, ws, cs)
			for kk in 5:
				var yy := o.y + (kk - 2) * 2.2
				Fx.streak(ci, Vector2(-rx * 0.8, yy), Vector2(rx * 0.8, yy), 2.5, Color(1.0, 0.55, 0.15, 0.45 * a))
			Fx.ring(ci, o + Vector2(0, -12), 6.0, 1.6, Color(1.0, 0.85, 0.2, a), 0.3)
			Fx.glow(ci, o, rx * 0.6, Color(1.0, 0.6, 0.8, 0.3 * a))
		"icecres":  # 초승달 바깥 흰 테두리 빛
			var flip := 1.0 if dir.x >= 0.0 else -1.0
			var c := Vector2(reach * 0.15 * flip, -12.0 + dir.y * reach * 0.3)
			var R := reach * 1.15
			var a1 := lerpf(-PI * 0.85, PI * 0.38, Fx.ease_out(minf(1.0, p * 4.0)))
			var pts := Fx.arc_points(c, R, -PI * 0.85, a1, 20)
			for i in pts.size():
				pts[i] = c + Vector2((pts[i].x - c.x) * flip, pts[i].y - c.y)
			if pts.size() > 1:
				Fx.ribbon(ci, pts, _flat(pts.size(), 3.5 * a), _fade(pts.size(), Color(0.85, 0.95, 1.0), a))
				Fx.glow(ci, pts[0], 10.0, Color(0.9, 0.97, 1.0, 0.8 * a))
		"pinkswirl":
			Fx.glow(ci, Vector2(0, -8) + dir * reach * 0.55, 14.0, Color(1.0, 0.3, 0.85, 0.4 * a))
		"cyancres":  # 청록 겹 초승달 빛
			if p > 0.3:
				var s2 := (p - 0.3) / 0.7
				var aa := 1.0 - s2
				var flip := 1.0 if dir.x >= 0.0 else -1.0
				var c := Vector2(reach * 0.75 * flip, -9.0 + dir.y * reach * 0.3)
				var g := Fx.ease_out(minf(1.0, s2 * 3.0))
				for j in 2:
					var r := (12.0 - j * 3.5) * (0.7 + 0.3 * g)
					var pts := Fx.arc_points(c - Vector2(j * 2.0 * flip, 0), r, -PI * 0.55 * g, PI * 0.55 * g, 16)
					for i in pts.size():
						pts[i] = c + Vector2((pts[i].x - c.x) * flip, pts[i].y - c.y)
					var ws := PackedFloat32Array()
					for i in pts.size():
						ws.append((4.5 - j * 1.5) * sin(float(i) / (pts.size() - 1) * PI) * aa + 0.4)
					Fx.ribbon(ci, pts, ws, _fade(pts.size(), Color(0.2, 0.95, 0.95), aa))
				Fx.glow(ci, c, 12.0, Color(0.2, 0.9, 0.95, 0.5 * aa))
				Fx.glow(ci, Vector2(-3.0 * flip, -20.0), 4.0, Color(0.3, 1.0, 1.0, 0.9 * aa))
		"goldloop":  # 금빛 고리 가장자리 빛 + 노란 빛줄기 찌르기 + 청백 반짝임
			var o := Vector2(0, -10)
			var sw := Fx.ease_out(minf(1.0, p * 2.5))
			var st := -PI * 0.6 + p * 1.2
			var pts := PackedVector2Array()
			for i in 25:
				var f := float(i) / 24.0
				var ang := st + f * PI * 1.8 * sw
				pts.append(o + Vector2(cos(ang) * 16.5, sin(ang) * 11.5).rotated(-0.35 * (1.0 if dir.x >= 0.0 else -1.0)))
			var ws := PackedFloat32Array()
			for i in 25:
				ws.append((1.0 + 4.0 * float(i) / 24.0) * a)
			Fx.ribbon(ci, pts, ws, _fade(25, Color(1.0, 0.8, 0.15), a))
			if p > 0.12 and p < 0.6:
				var bq := (p - 0.12) / 0.48
				var ba := 1.0 - bq
				var b1 := o + dir * reach * 1.7 * Fx.ease_out(minf(1.0, bq * 4.0))
				Fx.streak(ci, o - dir * reach * 0.5, b1, 6.0 * ba, Color(1.0, 0.85, 0.1, ba))
				Fx.streak(ci, o - dir * reach * 0.5, b1, 1.8 * ba, Color(1, 1, 1, ba))
			for i in 5:
				var q := o + Vector2(cos(i * 2.4 + _seed), sin(i * 1.7 + _seed)) * (12.0 + 8.0 * p)
				Fx.star(ci, q, 3.5 * a * (0.5 + 0.5 * sin(p * 20.0 + i)), Color(0.75, 0.95, 1.0, a))
			Fx.glow(ci, o, 16.0, Color(1.0, 0.75, 0.15, 0.35 * a))
		"claw":
			var perp := Vector2(-dir.y, dir.x)
			var q := Fx.ease_out(minf(1.0, p * 2.5))
			for i in 3:
				var off := perp * (i - 1) * 7.0 * k + Vector2(0, -8)
				var s0 := dir * reach * 0.3 + off - perp * 8.0
				var s1 := s0 + (dir * 0.5 + perp).normalized() * 28.0 * k * q
				Fx.streak(ci, s0, s1, 4.5 * k * a, Color(color, a))
				Fx.streak(ci, s0, s1, 1.6 * k * a, Color(1, 1, 1, a))
		"charge":  # 점점 모이는 빛 + 마지막에 번쩍
			var grow := p * p
			Fx.glow(ci, Vector2(0, -10), (3.0 + 7.0 * grow) * k, Color(color, 0.25 + 0.6 * grow))
			Fx.ring(ci, Vector2(0, -10), (16.0 - 12.0 * grow) * k, 1.0, Color(color, 0.5 * grow), 1.0)
			if p > 0.85:
				Fx.star(ci, Vector2(0, -10), 12.0 * k, Color(1, 1, 1, (p - 0.85) / 0.15))
		"hit":
			var q := Fx.ease_out(p)
			Fx.ring(ci, Vector2.ZERO, reach * (0.5 + 1.6 * q), 3.5 * a + 0.5, Color(color, a), 1.0)
			Fx.glow(ci, Vector2.ZERO, reach * (1.0 - 0.5 * p), Color(color, a * 0.5))
		"hz_ring":
			var q := Fx.ease_out(p)
			Fx.ring(ci, Vector2.ZERO, reach * (0.5 + 0.7 * q), 4.0 * a + 0.5, Color(color, a), 0.7)
			Fx.ring(ci, Vector2.ZERO, reach * (0.3 + 0.9 * q), 1.5 * a, Color(1, 1, 1, a * 0.7), 0.7)
			Fx.glow(ci, Vector2.ZERO, reach * 0.6, Color(color, a * 0.4))
		"hz_erupt", "hz_smash":
			Fx.glow(ci, Vector2.ZERO, reach * (1.2 - 0.4 * p), Color(color, a * 0.55))
			Fx.ring(ci, Vector2.ZERO, reach * (0.6 + 0.6 * Fx.ease_out(p)), 2.0 * a, Color(color, a), 0.6)
		"hz_nail":  # 날아가는 못: 빛줄기가 끝까지 빠르게 그어진다
			var q := Fx.ease_out(minf(1.0, p * 5.0))
			Fx.streak(ci, dir * reach * maxf(0.0, q - 0.45), dir * reach * q, 6.0 * a + 1.0, Color(color, a))
			Fx.streak(ci, dir * reach * maxf(0.0, q - 0.3), dir * reach * q, 2.0 * a + 0.5, Color(1, 1, 1, a))
			Fx.glow(ci, dir * reach * q, 12.0, Color(color, a * 0.8))
			Fx.star(ci, dir * reach * q, 10.0 * a, Color(1, 1, 1, a))
		"hz_devour":
			Fx.glow(ci, dir * reach * 0.5, reach * 0.5, Color(color, a * 0.25))
		"hz_syringe":  # 주사가 꽂힌 자리: 초록 액체가 번지는 고리 + 꽂힌 주사
			Fx.glow(ci, Vector2.ZERO, 16.0 * (1.0 - p * 0.4), Color(color, 0.6 * a))
			Fx.ring(ci, Vector2.ZERO, 6.0 + 12.0 * Fx.ease_out(p), 2.0 * a + 0.4, Color(color, a), 0.45)
			Fx.streak(ci, dir * 7.0, Vector2.ZERO, 2.5, Color("#d8f0e8", a))
		"hz_scan":  # 렌즈 스캔: 초록 빛 부채가 앞으로 뻗고, 가로 주사선이 끝까지 훑고 지나간다
			var perp := Vector2(-dir.y, dir.x)
			var q := Fx.ease_out(minf(1.0, p * 3.0))
			var far := dir * reach * q
			var hw := 9.0 + 4.0 * a
			Fx.tri(ci, Vector2.ZERO, far + perp * hw, far - perp * hw, Color(color, 0.55 * a), Color(color, 0.12 * a), Color(color, 0.12 * a))
			Fx.streak(ci, Vector2.ZERO, far, 1.5 + 1.5 * a, Color(1, 1, 1, a))
			for i in 5:  # 주사선
				var f := fmod(p * 2.2 + i / 5.0, 1.0) * q
				var w := hw * f
				Fx.streak(ci, dir * reach * f - perp * w, dir * reach * f + perp * w, 1.2, Color(color.lightened(0.4), a * 0.9))
			Fx.glow(ci, Vector2.ZERO, 10.0, Color(color, a))
			Fx.star(ci, Vector2.ZERO, 8.0 * a, Color(1, 1, 1, a))
		"hz_line":
			var perp := Vector2(-dir.y, dir.x)
			var w := 6.0 * a + 1.0
			Fx.streak(ci, Vector2.ZERO, dir * reach, w, Color(color, a))
			Fx.streak(ci, Vector2.ZERO, dir * reach, w * 0.35, Color(1, 1, 1, a))
			for i in 4:
				var f := (i + 0.5) / 4.0
				Fx.streak(ci, dir * reach * f, dir * reach * f + perp * (6.0 if i % 2 else -6.0) * a, 1.5, Color(color, a * 0.8))


## 휘두른 궤적: 몸 앞 반원을 p 만큼 그린다 (blunt 는 위에서 아래로).
func _arc_pts(p: float, k: float) -> PackedVector2Array:
	var r := reach * 1.05 * k
	var c := Vector2(0, -8)
	var base := dir.angle()
	var a0 := base - 1.5
	var a1 := base + 1.3
	if style == "blunt":
		var down := 1.0 if dir.x >= 0.0 else -1.0
		a0 = base - 1.6 * down
		a1 = base + 0.5 * down
	var head := Fx.ease_out(minf(1.0, p * 2.2))
	var tail := Fx.ease_out(maxf(0.0, p * 1.6 - 0.4))
	var pts := PackedVector2Array()
	var segs := 10
	for i in segs + 1:
		var f := lerpf(tail, head, float(i) / segs)
		pts.append(c + Vector2.from_angle(lerpf(a0, a1, f)) * r)
	return pts


static func _flat(n: int, w: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in n:
		out.append(w * sin(float(i) / maxf(1.0, n - 1) * PI) + 0.5)
	return out


static func _fade(n: int, col: Color, a: float) -> PackedColorArray:
	var out := PackedColorArray()
	for i in n:
		out.append(Color(col, a * (0.3 + 0.7 * float(i) / maxf(1.0, n - 1))))
	return out
