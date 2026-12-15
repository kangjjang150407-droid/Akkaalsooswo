class_name RodyaJudgeVfx
extends FxNode
## 철의 단죄 연출 (N사 중간 망치 로쟈 인격 카드). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  분홍빛 붉은 잔상 여럿을 끌며 돌진
##  0.12  첫 타: 비스듬히 긋는 금빛 섬광 → 대상 위 금빛 원 + 들쭉날쭉 금빛 폭발, 불티
##  0.42  망치를 뒤로 돌리는 검은 호 → 위에서 아래로 비스듬히 내리긋는 굵은 흰 빛 일격 + 주황 폭발, 검붉은 핏방울
##  0.72  바닥 찍기: 대상 자리에서 위로 솟는 금빛 세로 빛기둥 + 붉은 기둥 잔광
##  0.92  마무리: 머리 위에서 앞으로 크게 내려찍는 금빛 초승달 + 회색 고리 호 + 금빛 가시 폭발, 검붉은 파편

const T_HIT1 := 0.12
const T_SLASH := 0.42
const T_PILLAR := 0.72
const T_FIN := 0.92
const GHOST := Color(1.0, 0.4, 0.4, 0.55)
const GOLD := Color(1.0, 0.78, 0.3)
const GOLD_HI := Color(1.0, 0.95, 0.75)
const ORANGE := Color(1.0, 0.5, 0.12)
const BLOOD := Color(0.4, 0.04, 0.05)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _spikes: Array = []
var _spikes2: Array = []
var _drops: Array = []   ## 핏방울: [방향, 속도, 크기]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> RodyaJudgeVfx:
	var v := RodyaJudgeVfx.new()
	v.life = 1.5
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 16:
		v._spikes.append([TAU * i / 16.0 + randf_range(-0.15, 0.15), randf_range(12, 26) if i % 2 == 0 else randf_range(5, 10)])
	for i in 20:
		v._spikes2.append([TAU * i / 20.0 + randf_range(-0.1, 0.1), randf_range(14, 30) if i % 2 == 0 else randf_range(6, 12)])
	for i in 14:
		v._drops.append([Vector2.from_angle(randf_range(-PI * 0.95, -PI * 0.05)), randf_range(40, 90), randf_range(1.0, 2.2)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_ro_mittel", "follow"), at, v.facing, GHOST, 5, 10.0)
	return v


func _hit_at() -> Vector2:
	return Vector2(26.0 * _flip, -4)


func _update(_delta: float) -> void:
	var fx := get_parent()
	var hit := global_position + _hit_at()
	if _fired == 0 and t >= T_HIT1 + 0.06:
		_fired = 1
		Gfx.flash(fx, hit, GOLD, 1.0, 0.8, 0.2)
		Sparks.burst(fx, hit, ORANGE, 14, 70.0, 200.0, 0.4, Vector2.UP, PI, 1.2, Vector2(0, 120), 3.0)
	if _fired == 1 and t >= T_SLASH + 0.08:
		_fired = 2
		Sparks.burst(fx, hit, ORANGE, 12, 80.0, 220.0, 0.35, facing, 0.7, 1.2, Vector2(0, 100), 2.5)
		Sparks.burst(fx, hit, BLOOD.lightened(0.15), 10, 50.0, 150.0, 0.5, Vector2.UP, 1.2, 1.4, Vector2(0, 220), 2.5)
	if _fired == 2 and t >= T_PILLAR:
		_fired = 3
		Fx.ghosts(fx, IdentityArt.pose_texture("id_ro_mittel", "strike"), global_position, facing, GHOST, 3, 9.0)
		Shockwave.spawn(fx, hit + Vector2(0, 8), 36.0, 0.016, 0.3)
	if _fired == 3 and t >= T_FIN + 0.06:
		_fired = 4
		Gfx.flash(fx, hit, GOLD, 1.3, 1.0, 0.3)
		Shockwave.spawn(fx, hit, 52.0, 0.02, 0.4)
		Sparks.burst(fx, hit, GOLD, 18, 80.0, 230.0, 0.45, Vector2.UP, PI, 1.3, Vector2(0, 140), 3.0)
		Sparks.burst(fx, hit, BLOOD.lightened(0.2), 12, 60.0, 170.0, 0.6, Vector2.UP, PI, 1.6, Vector2(0, 220), 2.5)


func _draw_base() -> void:
	var c := _hit_at()
	# 검은 호: 망치를 뒤로 돌린다 (일격 전, 마무리 전)
	HammerFx.arc(self, t - T_SLASH + 0.12, 0.3, -PI * 0.1, -PI * 1.1, 20.0, 20.0, Vector2(-2 * _flip, -10), 5.0, Color(0.05, 0.03, 0.04, 0.95), Color(0, 0, 0, 0), _flip)
	HammerFx.arc(self, t - T_FIN + 0.12, 0.3, -PI * 0.1, -PI * 1.1, 22.0, 22.0, Vector2(-2 * _flip, -10), 5.0, Color(0.05, 0.03, 0.04, 0.95), Color(0, 0, 0, 0), _flip)
	# 검붉은 핏방울: 일격 뒤 위로 튀었다 떨어진다
	var f := t - T_SLASH - 0.08
	if f > 0.0 and f < 0.55:
		var p := f / 0.55
		for dr: Array in _drops:
			var d: Vector2 = (dr[0] as Vector2) * Vector2(_flip, 1)
			var pos := c + d * float(dr[1]) * f + Vector2(0, 200.0 * f * f)
			draw_circle(pos, float(dr[2]), Color(BLOOD, 1.0 - p))
	# 마무리 회색 고리 호 (초승달 바깥)
	HammerFx.arc(self, t - T_FIN, 0.4, -PI * 0.85, PI * 0.2, 30.0, 26.0, Vector2(2 * _flip, -6), 3.0, Color(0.74, 0.74, 0.78, 0.85), Color(0, 0, 0, 0), _flip)


func draw_glow(ci: CanvasItem) -> void:
	var c := _hit_at()
	# 돌진 꼬리
	var a0 := 1.0 - clampf(t / 0.2, 0.0, 1.0)
	if a0 > 0.0:
		Fx.streak(ci, Vector2(-44 * _flip, -2), Vector2(2 * _flip, -2), 8.0, Color(1.0, 0.35, 0.35, 0.45 * a0))
	# 첫 타: 비스듬한 금빛 섬광 → 금빛 원 + 들쭉날쭉 폭발
	var h := t - T_HIT1
	if h > 0.0 and h < 0.12:
		var p := h / 0.12
		var d := Vector2(0.75 * _flip, 0.65).normalized()
		Fx.streak(ci, c - d * 20.0, c - d * 20.0 + d * 40.0 * Fx.ease_out(p * 2.0, 2.0), 2.5, Color(GOLD_HI, 1.0 - p * 0.5))
	HammerFx.spike_burst(ci, h - 0.06, 0.26, c, _spikes, GOLD, GOLD_HI)
	if h > 0.06 and h < 0.5:
		var p := (h - 0.06) / 0.44
		var a := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
		Fx.ring(ci, c, 14.0 + 2.0 * p, 2.0, Color(ORANGE, a))
	# 비스듬히 내리긋는 굵은 흰 빛 일격
	var s := t - T_SLASH
	if s > 0.0 and s < 0.3:
		var p := s / 0.3
		var a := 1.0 - clampf((p - 0.3) / 0.7, 0.0, 1.0)
		var d := Vector2(0.9 * _flip, 0.42).normalized()
		var from := c - d * 34.0
		var to := from + d * 72.0 * Fx.ease_out(p * 2.5, 2.0)
		Fx.streak(ci, from, to, 12.0, Color(GOLD, 0.7 * a))
		Fx.streak(ci, from, to, 4.5, Color(1, 1, 0.95, a))
		Fx.glow(ci, c + d * 6.0, 16.0 * a, Color(ORANGE, a))
		Fx.glow(ci, c + d * 6.0, 7.0 * a, Color(1, 1, 0.9, a))
	# 바닥 찍기: 위로 솟는 금빛 세로 빛기둥
	var pl := t - T_PILLAR
	if pl > 0.0 and pl < 0.35:
		var p := pl / 0.35
		var a := 1.0 - p
		var top := -52.0 * Fx.ease_out(p * 3.0, 2.0)
		Fx.streak(ci, c + Vector2(0, 12), c + Vector2(0, 12 + top), 11.0, Color(1.0, 0.3, 0.2, 0.6 * a))
		Fx.streak(ci, c + Vector2(0, 12), c + Vector2(0, 12 + top), 4.0, Color(GOLD_HI, a))
		Fx.glow(ci, c + Vector2(0, 10), 14.0, Color(GOLD, a))
		Fx.star(ci, c + Vector2(0, 10), 16.0 * a, Color(GOLD_HI, a))
	# 마무리: 금빛 초승달 + 금빛 가시 폭발
	HammerFx.arc(ci, t - T_FIN, 0.4, -PI * 0.85, PI * 0.2, 26.0, 22.0, Vector2(2 * _flip, -6), 9.0, GOLD, GOLD_HI, _flip)
	HammerFx.spike_burst(ci, t - T_FIN - 0.06, 0.3, c, _spikes2, GOLD, GOLD_HI)
