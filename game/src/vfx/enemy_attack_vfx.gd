class_name EnemyAttackVfx
extends FxNode
## 적 공격 연출 (게임 오리지널 연출, 원작 영상 추출 아님). 무기 모양에 따라 5가지:
##  slash:  가벼운 칼 — 얇은 초승달 궤적 + 칼끝 반짝임
##  heavy:  큰 칼·도끼·낫 — 넓고 두꺼운 궤적 + 파편
##  blunt:  망치·곤봉·주먹·방패 — 내려찍는 호 + 충격 별 + 먼지 고리
##  thrust: 창·꼬치·단도 — 앞으로 뻗는 빛줄기
##  claw:   손톱·이빨 — 나란한 세 줄 할퀴기
##  smoke:  뒷골목 쥐 — 빛 없이 머리 위에서 앞으로 내리긋는 잿빛 붓질 초승달 (사용자 제공 영상 흐름 참고)
## 그 밖에 charge(예고 동안 무기 끝에 모이는 빛), 범위 공격 발동(ring/erupt/smash/line), 단테 적중 연출.

## 적 키 → [모양, 색]. 없으면 slash + 흰빛.
const STYLE := {
	"backstreet_rat": ["smoke", "#8a8a8e"], "head_rat": ["blunt", "#e8d0a0"],
	"g_remnant": ["slash", "#c8e0b0"], "g_remnant_keen": ["slash", "#e0ffd0"], "g_manager_old": ["blunt", "#f0a030"],
	"ebony_apple": ["claw", "#7ad86a"], "doom_calendar": ["blunt", "#ff8a3a"],
	"doom_clay": ["blunt", "#e09050"], "golden_apple": ["claw", "#f0e060"], "false_apple": ["claw", "#f0e060"],
	"kong_tough": ["slash", "#a8d8ff"], "kong_hater": ["heavy", "#ffe080"], "kong_boss": ["slash", "#80ff90"],
	"guard_stern": ["blunt", "#ffd8a0"], "guard_resolve": ["blunt", "#ff9a7a"], "guard_chief": ["blunt", "#ffffff"],
	"mariachi_joy": ["slash", "#40e8d0"], "mariachi_rhythm": ["thrust", "#f0e060"], "mariachi_aid": ["heavy", "#40e8d0"],
	"iron_fit": ["thrust", "#ff8a3a"], "iron_fat": ["blunt", "#ff8a3a"], "iron_boss": ["heavy", "#ffa040"],
	"slave": ["blunt", "#e0a060"], "stronger_now": ["thrust", "#ffd84a"], "wanna_hit": ["blunt", "#ff5a5a"],
	"pink_lure": ["claw", "#ff70c8"], "pink_charm": ["claw", "#ff70c8"], "click_walk": ["claw", "#40e8e0"],
	"frozen_slave": ["heavy", "#b8ecff"], "woken_neighbor": ["heavy", "#b8ecff"],
	"k_extract1": ["blunt", "#b8f03a"], "k_extract2": ["blunt", "#b8f03a"],
	"n_small_hammer": ["blunt", "#ff4a3a"], "n_mid_hammer": ["heavy", "#ff3a3a"], "guido": ["thrust", "#ff2a3a"],
	"kromer": ["thrust", "#f0d060"], "kromer2": ["claw", "#ff3a3a"],
	"four_beast": ["claw", "#ff3a3a"], "heretic_inquisitor": ["heavy", "#ff5a7a"], "writhing_beast": ["claw", "#9ae04a"],
	"pierre": ["slash", "#ff3a4a"], "jack": ["heavy", "#c81a24"], "k_drone": ["thrust", "#5aff3a"], "k_regen_drone": ["thrust", "#6aff3a"], "iron_machine": ["blunt", "#ffa83a"], "saw_machine": ["slash", "#e8c070"], "rose_spanner_vet": ["blunt", "#e8c84a"], "rose_spanner_shaky": ["slash", "#4ad8c0"], "nikolai": ["heavy", "#c8f04a"], "ego_slosh": ["heavy", "#3ae8a0"], "ego_hongjeok": ["blunt", "#f0a03a"], "ego_hongjeok_marir": ["blunt", "#f0a03a"], "t_collector3": ["heavy", "#ff9a2a"], "brazen_bull": ["heavy", "#ff6a2a"], "ego_fox_rain": ["thrust", "#6ac8b8"], "bloom_camellia": ["slash", "#ffc81a"], "gentleman_fairy": ["blunt", "#3ae8a0"], "no_one_cries": ["blunt", "#f0a03a"], "dongrang_twist": ["heavy", "#c83a2a"], "withering_dongrang": ["heavy", "#a8783a"],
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
	var v := _make(parent, style_override if style_override != "" else str(st[0]), Color(st[1]), pos, d, reach_v, boss)
	v.life = {"slash": 0.34, "heavy": 0.45, "blunt": 0.45, "thrust": 0.32, "claw": 0.34, "nail": 0.7, "smoke": 0.45}.get(v.style, 0.38)
	var tip := pos + d * reach_v * 0.9 + Vector2(0, -8)
	match v.style:
		"blunt":
			Sparks.burst(parent, tip + Vector2(0, 6), v.color, 16 if boss else 10, 50.0, 130.0, 0.3, Vector2.UP, 1.2, 1.4, Vector2(0, 260))
			Sparks.burst(parent, tip + Vector2(0, 8), Color(0.75, 0.7, 0.62, 0.7), 8, 20.0, 60.0, 0.45, Vector2.ZERO, PI, 2.2, Vector2(0, -20), 6.0)
			if Gfx.high:
				Shockwave.spawn(parent, tip + Vector2(0, 8), reach_v * (1.2 if boss else 0.8), 0.01, 0.3)
		"heavy":
			Sparks.burst(parent, tip, v.color, 16 if boss else 11, 80.0, 200.0, 0.3, d, 0.7, 1.4, Vector2(0, 120))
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
