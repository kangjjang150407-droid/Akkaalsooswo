class_name HeathcliffCondemnVfx
extends FxNode
## 미약한 단죄 연출 (N사 작은 망치 히스클리프 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  불꽃처럼 일렁이는 주황 잔상을 끌며 돌진
##  0.14  첫 타: 세로로 내리긋는 주황 초승달 + 대상 위 주황 조준 고리(원 + 십자 선) + 불티
##  0.45~ 망치 세 번: 낮게 휘두르는 금빛 초승달 + 대상 앞에 비스듬히 선 회색 고리 +
##        금빛 가시 폭발 안에서 튀는 핏덩이

const T_HIT1 := 0.14
const T_SMASH := [0.45, 0.68, 0.9]
const FLAME := Color(1.0, 0.45, 0.15, 0.6)
const ORANGE := Color(1.0, 0.5, 0.15)
const GOLD := Color(1.0, 0.78, 0.35)
const GOLD_HI := Color(1.0, 0.95, 0.75)
const BLOOD := Color(0.62, 0.05, 0.06)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _spikes: Array = []
var _chunks: Array = []  ## 핏덩이: [방향, 속도, 크기]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> HeathcliffCondemnVfx:
	var v := HeathcliffCondemnVfx.new()
	v.life = 1.35
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 18:
		v._spikes.append([TAU * i / 18.0 + randf_range(-0.1, 0.1), randf_range(12, 22) if i % 2 == 0 else randf_range(6, 10)])
	for i in 10:
		v._chunks.append([Vector2.from_angle(randf() * TAU), randf_range(20, 45), randf_range(1.2, 2.4)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_hc_klein", "ready"), at, v.facing, FLAME, 4, 11.0)
	return v


func _hit_at() -> Vector2:
	return Vector2(24.0 * _flip, -4)


func _update(_delta: float) -> void:
	var fx := get_parent()
	var hit := global_position + _hit_at()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
		Sparks.burst(fx, hit, ORANGE, 12, 60.0, 160.0, 0.4, Vector2.UP, PI, 1.2, Vector2(0, 120), 3.0)
	for i in 3:
		if _fired == 1 + i and t >= float(T_SMASH[i]):
			_fired = 2 + i
			if i == 0:
				Fx.ghosts(fx, IdentityArt.pose_texture("id_hc_klein", "follow"), global_position, facing, FLAME, 3, 9.0)
			Gfx.flash(fx, hit, GOLD, 0.8, 0.7, 0.18)
			Sparks.burst(fx, hit, BLOOD, 8, 40.0, 120.0, 0.45, Vector2.UP, PI, 1.4, Vector2(0, 200), 2.5)


func _draw_base() -> void:
	var c := _hit_at()
	for i in 3:
		var f := t - float(T_SMASH[i])
		# 비스듬히 선 회색 고리
		HammerFx.tilted_ring(self, f, 0.4, c + Vector2(2 * _flip, 0), 12.0, 20.0, _flip, Color(0.74, 0.74, 0.78, 0.9))
		# 핏덩이: 폭발 안에서 사방으로 튀었다 떨어진다
		if f > 0.0 and f < 0.45:
			var p := f / 0.45
			for ch: Array in _chunks:
				var d: Vector2 = ch[0]
				var pos := c + d * float(ch[1]) * Fx.ease_out(p, 2.0) + Vector2(0, 30.0 * p * p)
				draw_circle(pos, float(ch[2]) * (1.0 - p * 0.5), Color(BLOOD, 1.0 - p))


func draw_glow(ci: CanvasItem) -> void:
	var c := _hit_at()
	# 돌진: 일렁이는 불꽃 꼬리
	var a0 := 1.0 - clampf(t / 0.22, 0.0, 1.0)
	if a0 > 0.0:
		for k in 3:
			var y := -10.0 + k * 7.0 + sin(t * 40.0 + k) * 1.5
			Fx.streak(ci, Vector2(-40 * _flip, y), Vector2(0, y), 4.0, Color(FLAME, 0.6 * a0))
	# 첫 타: 세로로 내리긋는 주황 초승달 + 조준 고리
	HammerFx.arc(ci, t - T_HIT1 + 0.06, 0.28, -PI * 0.55, PI * 0.45, 12.0, 22.0, Vector2(10 * _flip, -6), 6.0, ORANGE, GOLD_HI, _flip)
	HammerFx.target_ring(ci, t - T_HIT1, 0.45, c, 12.0, ORANGE)
	# 몸을 감싼 불꽃 기운 (첫 타 뒤 잠깐)
	var w := t - T_HIT1 - 0.15
	if w > 0.0 and w < 0.3:
		Fx.glow(ci, Vector2(-4 * _flip, -10), 12.0, Color(ORANGE, 0.35 * sin(w / 0.3 * PI)))
	# 망치 세 번: 낮은 금빛 초승달 + 금빛 가시 폭발
	for i in 3:
		var f := t - float(T_SMASH[i])
		HammerFx.arc(ci, f + 0.05, 0.3, PI * 0.9, PI * 0.05, 26.0, 12.0, Vector2(2 * _flip, 2), 7.0, GOLD, GOLD_HI, _flip)
		HammerFx.spike_burst(ci, f, 0.25, c, _spikes, GOLD, GOLD_HI)
