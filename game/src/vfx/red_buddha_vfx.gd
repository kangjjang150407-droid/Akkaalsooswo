class_name RedBuddhaVfx
extends FxNode
## 나는 비워내느니 관련 연출 (사용자 제공 스킬 영상의 흐름을 참고해 새로 그림, 모양·색 세부는 게임 오리지널).
##  scope       : 예비 동작 — 노린 대상 위에 붉은 십자 조준선과 큰 붉은 원이 조여 든다 (대상을 따라감)
##  strike      : 적중 — 붉은 베기 한 줄, 큰 붉은 고리가 터지고 검붉은 불길 장막이 솟았다가 흩어진다
##  karma_death : 업보 108 — 붉은 고리가 안으로 조여 들고 몸에서 검붉은 연기가 터진다

const RED := Color(1.0, 0.1, 0.12)
const RED_HI := Color(1.0, 0.45, 0.4)
const RED_DK := Color(0.32, 0.02, 0.04)
const INK := Color(0.05, 0.02, 0.02)

var kind := "strike"
var follow: Node2D = null  ## scope: 따라갈 대상
var origin := Vector2.ZERO  ## scope: 석상의 눈 위치 (붉은 실선이 이어진다)
var _bits: Array = []
var _tongues: Array = []
var _hit_done := false


static func spawn(parent: Node, k: String, at: Vector2, tgt: Node2D = null, dur: float = 1.4) -> RedBuddhaVfx:
	var v := RedBuddhaVfx.new()
	v.kind = k
	v.follow = tgt
	v.origin = at
	v.global_position = tgt.global_position + Vector2(0, -10) if tgt != null else at
	v.z_index = 24
	v.life = {"scope": dur, "strike": 1.3, "karma_death": 1.2}.get(k, 1.0)
	for i in 34:
		v._bits.append([randf() * TAU, randf_range(14.0, 70.0), randf_range(1.0, 2.8), randf_range(0.6, 1.4)])
	for i in 14:
		v._tongues.append([randf_range(-46.0, 46.0), randf_range(30.0, 70.0), randf_range(6.0, 14.0), randf_range(0.0, 0.12)])
	parent.add_child(v)
	match k:
		"scope":
			Gfx.flash(parent, at, RED, 0.9, 1.0, 0.3)  # 석상의 눈이 번쩍
		"strike":
			Gfx.flash(parent, v.global_position, RED, 2.0, 2.4, 0.45)
			if Gfx.high:
				Shockwave.spawn(parent, v.global_position, 80.0, 0.024, 0.55)
				Sparks.burst(parent, v.global_position, RED, 36, 60.0, 200.0, 0.6, Vector2.ZERO, PI, 1.8, Vector2(0, 120))
				Sparks.burst(parent, v.global_position, RED_HI, 16, 80.0, 220.0, 0.4, Vector2.UP, 0.8, 1.4, Vector2(0, 200))
		"karma_death":
			Gfx.flash(parent, at, RED, 1.6, 2.0, 0.5)
			if Gfx.high:
				Shockwave.spawn(parent, at, 60.0, 0.02, 0.5)
				Sparks.burst(parent, at, RED_DK, 30, 30.0, 120.0, 0.8, Vector2.UP, PI, 2.0, Vector2(0, -40))
	return v


func _update(_delta: float) -> void:
	if kind == "scope" and follow != null and is_instance_valid(follow):
		global_position = follow.global_position + Vector2(0, -10)
	var cam := get_viewport().get_camera_2d() if get_viewport() else null
	if not _hit_done and kind == "strike":
		_hit_done = true
		if cam and cam.has_method("shake"):
			cam.call("shake", 6.0)
	elif not _hit_done and kind == "karma_death":
		_hit_done = true
		if cam and cam.has_method("shake"):
			cam.call("shake", 4.0)


func _fade() -> float:
	return 1.0 - clampf((t - life * 0.7) / (life * 0.3), 0.0, 1.0)


## 어두운 본체: 검붉은 불길 장막·연기·바닥 핏자국
func _draw_base() -> void:
	var a := _fade()
	match kind:
		"scope":  # 조준 원 안쪽을 살짝 어둡게
			var k := clampf(t / life, 0.0, 1.0)
			draw_circle(Vector2.ZERO, lerpf(70.0, 24.0, Fx.ease_out(k)), Color(RED_DK, 0.18 * a))
		"strike":
			var rise := Fx.ease_out(clampf((t - 0.08) / 0.3, 0.0, 1.0))
			var fall := clampf((t - 0.55) / 0.6, 0.0, 1.0)
			for tg: Array in _tongues:  # 솟아오르는 검붉은 불길 혀
				var x := float(tg[0])
				var h := float(tg[1]) * rise * (1.0 - fall * 0.7)
				var w := float(tg[2])
				var base := Vector2(x, 12.0)
				Fx.tri(self, base + Vector2(-w, 0), base + Vector2(w, 0), base + Vector2(x * 0.15, -h), Color(RED_DK, 0.85 * a), Color(RED_DK, 0.85 * a), Color(INK, 0.3 * a))
			Fx.ellipse(self, Vector2(0, 14), 40.0 * rise, Color(RED_DK, 0.8 * a), 0.3)
			for b: Array in _bits:  # 흩어지는 검붉은 파편
				var u := clampf((t - 0.1) * float(b[3]) * 1.4, 0.0, 1.0)
				var p := Vector2.from_angle(float(b[0])) * float(b[1]) * Fx.ease_out(u) + Vector2(0, 30.0 * u * u)
				draw_circle(p, float(b[2]) * (1.0 - u * 0.5), Color(INK, 0.8 * (1.0 - u)))
		"karma_death":
			for b: Array in _bits:  # 몸에서 피어오르는 검붉은 연기
				var u := clampf(t * float(b[3]), 0.0, 1.0)
				var p := Vector2.from_angle(float(b[0])) * float(b[1]) * 0.4 * Fx.ease_out(u) + Vector2(0, -40.0 * u)
				draw_circle(p, float(b[2]) * (1.0 + u * 2.0), Color(RED_DK, 0.7 * (1.0 - u)))


func draw_glow(ci: CanvasItem) -> void:
	var a := _fade()
	match kind:
		"scope":
			var k := clampf(t / life, 0.0, 1.0)
			var r := lerpf(70.0, 24.0, Fx.ease_out(k))
			var pulse := 0.75 + 0.25 * sin(t * 18.0)
			ci.draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(RED, 0.9 * a * pulse), 3.0)  # 큰 붉은 원
			ci.draw_arc(Vector2.ZERO, r + 4.0, -0.4 + t, 0.9 + t, 16, Color(RED_HI, 0.6 * a), 1.5)
			ci.draw_arc(Vector2.ZERO, r + 4.0, PI - 0.4 + t, PI + 0.9 + t, 16, Color(RED_HI, 0.6 * a), 1.5)
			var cl := r + 26.0  # 십자 조준선 (가운데에 밝은 별)
			ci.draw_line(Vector2(-cl, 0), Vector2(cl, 0), Color(RED, 0.75 * a), 1.2)
			ci.draw_line(Vector2(0, -cl), Vector2(0, cl), Color(RED, 0.75 * a), 1.2)
			Fx.streak(ci, Vector2(-8, 0), Vector2(8, 0), 2.0, Color(RED_HI, a))
			Fx.streak(ci, Vector2(0, -8), Vector2(0, 8), 2.0, Color(RED_HI, a))
			var eye := origin - global_position  # 석상의 눈에서 대상까지 가는 붉은 실선
			ci.draw_line(eye, Vector2.ZERO, Color(RED, 0.25 * a * pulse), 1.0)
		"strike":
			var slash := clampf(t / 0.12, 0.0, 1.0) * (1.0 - clampf((t - 0.25) / 0.2, 0.0, 1.0))
			if slash > 0.0:  # 붉은 베기 한 줄
				Fx.streak(ci, Vector2(-60, 18) * slash, Vector2(60, -18) * slash, 3.0, Color(RED_HI, slash))
				Fx.streak(ci, Vector2(-70, 21) * slash, Vector2(70, -21) * slash, 1.2, Color(1, 0.9, 0.85, slash))
			var g := Fx.ease_out(clampf(t / 0.35, 0.0, 1.0))
			ci.draw_arc(Vector2.ZERO, 20.0 + 70.0 * g, 0.0, TAU, 56, Color(RED, 0.95 * a * (1.0 - g * 0.4)), 5.0 * (1.0 - g * 0.6))  # 터지는 큰 고리
			ci.draw_arc(Vector2.ZERO, 14.0 + 46.0 * g, 0.0, TAU, 40, Color(RED_HI, 0.6 * a), 2.0)
			var rise := Fx.ease_out(clampf((t - 0.08) / 0.3, 0.0, 1.0))
			for tg: Array in _tongues:  # 불길 혀의 밝은 테
				var x := float(tg[0])
				var h := float(tg[1]) * rise * (1.0 - clampf((t - 0.55) / 0.6, 0.0, 1.0) * 0.7)
				Fx.streak(ci, Vector2(x, 12.0), Vector2(x + x * 0.15, 12.0 - h), 1.4, Color(RED, 0.7 * a))
			Fx.glow(ci, Vector2.ZERO, 30.0 * (1.0 - g * 0.5), Color(RED, 0.6 * a))
		"karma_death":
			var g := Fx.ease_out(clampf(t / 0.5, 0.0, 1.0))
			ci.draw_arc(Vector2.ZERO, 60.0 * (1.0 - g) + 8.0, 0.0, TAU, 40, Color(RED, 0.9 * a), 3.0)  # 안으로 조여 드는 고리
			for k in 8:  # 108 염주알처럼 둘레를 도는 붉은 점
				var ang := TAU * k / 8.0 + t * 4.0
				Fx.glow(ci, Vector2.from_angle(ang) * (60.0 * (1.0 - g) + 8.0), 4.0, Color(RED_HI, a))
			Fx.glow(ci, Vector2.ZERO, 26.0 * g, Color(RED, 0.7 * a))
