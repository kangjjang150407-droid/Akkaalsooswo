class_name MeursaultPurgeVfx
extends FxNode
## 이단 말살 연출 (N사 큰 망치 뫼르소 인격 카드, 무기는 거대한 못). 사용자 제공 스킬 영상의 흐름을 참고해
## 절차적으로 새로 그린 게임 오리지널 연출 (영상·원작 이미지는 게임에 넣지 않음):
##  0.00  보랏빛 잔상을 끌며 돌진
##  0.14  첫 타: 대상 둘레 주황 고리 + 불티, 대상 쪽으로 짧은 주황 섬광
##  0.42  거대한 못을 앞으로 겨눈 채 다시 보랏빛 잔상 돌진
##  0.58  꿰뚫기 (두 번): 뒤에서 앞으로 길게 뻗는 금빛 빛줄기 다발 + 주황 불티, 대상 자리에 세로로 선 흰 고리,
##        바닥의 흙먼지 덩이, 아래에서 위로 올라가는 회색 초승달
##  1.00  마무리: 앞으로 크게 긋는 금빛 호

const T_HIT1 := 0.14
const T_DASH2 := 0.42
const T_PIERCE := [0.58, 0.8]
const T_FIN := 1.0
const VIOLET := Color(0.5, 0.45, 1.0, 0.55)
const GOLD := Color(1.0, 0.8, 0.35)
const GOLD_HI := Color(1.0, 0.96, 0.78)
const ORANGE := Color(1.0, 0.45, 0.1)
const GREY := Color(0.78, 0.78, 0.82, 0.9)
var facing := Vector2.RIGHT
var _flip := 1.0
var _fired := 0
var _beams: Array = []   ## [y, 길이, 지연]
var _embers: Array = []  ## [시작, 속도, 수명, 크기]


static func spawn(parent: Node, at: Vector2, dir: Vector2) -> MeursaultPurgeVfx:
	var v := MeursaultPurgeVfx.new()
	v.life = 1.45
	v.global_position = at
	v.facing = dir.normalized() if dir.length() > 0.01 else Vector2.RIGHT
	v._flip = 1.0 if v.facing.x >= 0.0 else -1.0
	v.z_index = 21
	for i in 14:
		v._beams.append([randf_range(-14, 6), randf_range(40, 90), randf_range(0.0, 0.07)])
	for i in 18:
		v._embers.append([Vector2(randf_range(-10, 30), randf_range(-14, 6)), Vector2(randf_range(10, 60), randf_range(-50, 10)), randf_range(0.3, 0.6), randf_range(0.8, 1.6)])
	parent.add_child(v)
	Fx.ghosts(parent, IdentityArt.pose_texture("id_me_gross", "ready"), at, v.facing, VIOLET, 4, 11.0)
	return v


func _hit_at() -> Vector2:
	return Vector2(30.0 * _flip, -4)


func _update(_delta: float) -> void:
	var fx := get_parent()
	var hit := global_position + _hit_at()
	if _fired == 0 and t >= T_HIT1:
		_fired = 1
		Sparks.burst(fx, hit, ORANGE, 14, 60.0, 170.0, 0.4, Vector2.UP, PI, 1.2, Vector2(0, 120), 3.0)
	if _fired == 1 and t >= T_DASH2:
		_fired = 2
		Fx.ghosts(fx, IdentityArt.pose_texture("id_me_gross", "strike"), global_position, facing, VIOLET, 4, 10.0)
	for i in 2:
		if _fired == 2 + i and t >= float(T_PIERCE[i]):
			_fired = 3 + i
			Gfx.flash(fx, hit, GOLD, 1.0, 0.8, 0.2)
			Shockwave.spawn(fx, hit, 40.0, 0.016, 0.3)
			Sparks.burst(fx, hit, ORANGE, 16, 100.0, 260.0, 0.4, facing, 0.6, 1.2, Vector2(0, 100), 2.5)
			Sparks.burst(fx, hit, Color(0.75, 0.06, 0.08), 8, 50.0, 140.0, 0.45, facing, 1.0, 1.4, Vector2(0, 200), 2.5)


func _draw_base() -> void:
	var c := _hit_at()
	# 바닥 흙먼지 (꿰뚫을 때마다 발밑과 대상 앞에)
	for i in 2:
		var f := t - float(T_PIERCE[i])
		HammerFx.dust(self, f, 0.5, Vector2(-6 * _flip, 10), 5.0)
		HammerFx.dust(self, f - 0.04, 0.5, Vector2(12 * _flip, 10), 6.0)
		HammerFx.dust(self, f - 0.08, 0.5, c + Vector2(4 * _flip, 14), 5.5)
	# 회색 초승달 (아래에서 위로)
	for i in 2:
		HammerFx.arc(self, t - float(T_PIERCE[i]) - 0.03, 0.35, PI * 0.7, -PI * 0.35, 22.0, 24.0, Vector2(4 * _flip, -6), 5.0, GREY, Color(0, 0, 0, 0), _flip)


func draw_glow(ci: CanvasItem) -> void:
	var c := _hit_at()
	# 돌진 보랏빛 꼬리
	var a0 := 1.0 - clampf(t / 0.22, 0.0, 1.0)
	if a0 > 0.0:
		Fx.streak(ci, Vector2(-44 * _flip, 0), Vector2(2 * _flip, 0), 8.0, Color(VIOLET, 0.5 * a0))
	# 첫 타: 주황 고리 + 짧은 섬광
	var h := t - T_HIT1
	if h > 0.0 and h < 0.45:
		var p := h / 0.45
		var a := 1.0 - clampf((p - 0.4) / 0.6, 0.0, 1.0)
		Fx.ring(ci, c, 13.0 + 3.0 * p, 2.0, Color(ORANGE, a))
		Fx.ring(ci, c, 16.0 + 4.0 * p, 0.8, Color(1.0, 0.7, 0.3, 0.6 * a))
		if p < 0.4:
			Fx.streak(ci, Vector2(4 * _flip, -4), c, 2.0, Color(GOLD_HI, 1.0 - p / 0.4))
	# 두 번째 돌진 꼬리
	var d2 := t - T_DASH2
	if d2 > 0.0 and d2 < 0.2:
		Fx.streak(ci, Vector2(-40 * _flip, -2), Vector2(0, -2), 7.0, Color(VIOLET, 0.5 * (1.0 - d2 / 0.2)))
	# 꿰뚫기: 금빛 빛줄기 다발 + 세로로 선 흰 고리 + 불티
	for i in 2:
		var f := t - float(T_PIERCE[i])
		for b: Array in _beams:
			var q := (f - float(b[2])) / 0.28
			if q <= 0.0 or q >= 1.0:
				continue
			var y := float(b[0]) + (2.0 if i == 1 else 0.0)
			var x1 := lerpf(0.0, 64.0, Fx.ease_out(q * 1.4, 2.0)) * _flip
			Fx.streak(ci, Vector2(x1 - float(b[1]) * _flip, y), Vector2(x1, y), 1.5, Color(GOLD_HI, 0.9 * (1.0 - q)))
		if f > 0.0 and f < 0.2:
			var p := f / 0.2
			Fx.streak(ci, Vector2(-10 * _flip, -4), c + Vector2(24 * _flip, 0), 4.0, Color(GOLD, 1.0 - p))
			Fx.glow(ci, c, 12.0, Color(GOLD, 1.0 - p))
		HammerFx.tilted_ring(ci, f, 0.4, c, 10.0, 18.0, _flip, Color(1, 1, 1, 0.8))
		for e: Array in _embers:
			if f <= 0.0 or f > float(e[2]):
				continue
			var q := f / float(e[2])
			var pos: Vector2 = c + (e[0] as Vector2) * Vector2(_flip, 1) + (e[1] as Vector2) * Vector2(_flip, 1) * f
			Fx.glow(ci, pos, float(e[3]) * 2.0, Color(ORANGE, 1.0 - q))
	# 마무리: 앞으로 크게 긋는 금빛 호
	HammerFx.arc(ci, t - T_FIN, 0.4, -PI * 0.6, PI * 0.4, 28.0, 22.0, Vector2(6 * _flip, -4), 7.0, GOLD, GOLD_HI, _flip)
