class_name Dante
extends CharacterBody2D
## 주인공 단테 (고정). 필드에는 단테 혼자 다닌다.
## 기본 공격: 마지막으로 부른 수감자가 잠깐 나타나 베는 연출 (설계서 4.2 '단테 단독 전투').
## 2단계에서는 이상 소환(임시 에셋)으로 기본 공격만 구현한다. 카드·되감기는 4단계.

signal hp_changed(hp: int, max_hp: int)
signal sp_changed(sp: int)
signal died
signal item_picked(id: String, count: int)
signal shake_requested(amount: float)

const SPEED := 90.0
const DODGE_SPEED := 250.0
const DODGE_TIME := 0.18
const DODGE_COOLDOWN := 0.6
const DODGE_INVULN := 0.26
const HURT_INVULN := 0.45
const ATTACK_COOLDOWN := 0.32
const ATTACK_RANGE := 26.0
const ATTACK_ARC_DEG := 75.0
const ATTACK_DAMAGE_MIN := 10
const ATTACK_DAMAGE_MAX := 14
const SP_MIN := -45
const SP_MAX := 45

## 기본 공격 때 번갈아 소환되는 수감자 (사용자 제공 일러스트 기반 임시 픽셀 아트).
## 카드 시스템(4단계) 전까지 기본 공격은 이 목록을 차례로 돈다.
const SUMMONS := ["yi_sang", "faust"]
const SUMMON_TINT := Color("#9fb4d8")  ## 소환 잔상 색 (단테의 빨간 코트와 구분되도록 푸른빛)

var max_hp := 100
var hp := 100
var sp := 0
var facing := Vector2.RIGHT
var external_move := Vector2.ZERO  ## 가상 조이스틱 입력
var inventory := Inventory.new(40)
var alive := true

var _attack_cd := 0.0
var _dodge_cd := 0.0
var _dodge_t := 0.0
var _dodge_dir := Vector2.RIGHT
var _invuln_t := 0.0
var _hurt_flash := 0.0
var _walk_t := 0.0
var _flame_t := 0.0
var _flame_frame := 0
var _rng := RandomNumberGenerator.new()
var _sprite: Sprite2D
var _summon: Sprite2D
var _shadow: Sprite2D
var _summon_index := 0


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	shape.position = Vector2(0, -3)
	add_child(shape)

	_shadow = Sprite2D.new()
	_shadow.texture = _shadow_tex()
	_shadow.position = Vector2(0, -1)
	add_child(_shadow)

	_summon = Sprite2D.new()
	_summon.texture = _summon_texture(SUMMONS[0])
	_summon.offset = Vector2(0, -16)
	_summon.modulate = Color(1, 1, 1, 0)
	add_child(_summon)

	_sprite = Sprite2D.new()
	_sprite.texture = PlaceholderArt.dante(0)
	_sprite.offset = Vector2(0, -16)
	add_child(_sprite)


func _shadow_tex() -> ImageTexture:
	var img := Image.create(12, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(2, 0, 8, 4), Color(0, 0, 0, 0.35))
	img.fill_rect(Rect2i(0, 1, 12, 2), Color(0, 0, 0, 0.35))
	return ImageTexture.create_from_image(img)


func get_move_input() -> Vector2:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if external_move.length() > v.length():
		v = external_move
	return v.limit_length(1.0)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_dodge_cd = maxf(0.0, _dodge_cd - delta)
	_invuln_t = maxf(0.0, _invuln_t - delta)
	_hurt_flash = maxf(0.0, _hurt_flash - delta)

	var input := get_move_input()
	if _dodge_t > 0.0:
		_dodge_t -= delta
		velocity = _dodge_dir * DODGE_SPEED
	else:
		velocity = input * SPEED
		if input.length() > 0.15:
			facing = input.normalized()
	move_and_slide()

	if Input.is_action_just_pressed("attack"):
		try_attack()
	if Input.is_action_just_pressed("dodge"):
		try_dodge()
	_update_visual(delta, input)


func _update_visual(delta: float, input: Vector2) -> void:
	# 머리 불꽃 흔들림
	_flame_t += delta
	if _flame_t >= 0.16:
		_flame_t = 0.0
		_flame_frame = 1 - _flame_frame
		_sprite.texture = PlaceholderArt.dante(_flame_frame)
	if absf(facing.x) > 0.1:
		_sprite.flip_h = facing.x < 0.0
	if input.length() > 0.15 and _dodge_t <= 0.0:
		_walk_t += delta
		_sprite.position.y = -absf(sin(_walk_t * 12.0))
	else:
		_sprite.position.y = 0.0
	var m := Color(1, 1, 1, 1)
	if _dodge_t > 0.0:
		m = Color(0.75, 0.85, 1.0, 0.55)
	elif _hurt_flash > 0.0:
		m = Color(1.0, 0.35, 0.35, 1)
	elif _invuln_t > 0.0 and int(_invuln_t * 20.0) % 2 == 0:
		m = Color(1, 1, 1, 0.6)
	_sprite.modulate = m


func is_dodging() -> bool:
	return _dodge_t > 0.0


func attack_cooldown_ratio() -> float:
	return _attack_cd / ATTACK_COOLDOWN


func dodge_cooldown_ratio() -> float:
	return _dodge_cd / DODGE_COOLDOWN


## 기본 공격. 맞힌 적 수를 돌려준다. 쿨다운 중이면 -1.
func try_attack() -> int:
	if not alive or _attack_cd > 0.0 or _dodge_t > 0.0:
		return -1
	_attack_cd = ATTACK_COOLDOWN
	_play_summon_strike()
	var fx_parent := get_parent()
	SlashVfx.spawn(fx_parent, global_position + Vector2(0, -8) + facing * 8.0, facing, SUMMON_TINT.lightened(0.5))
	var hits := 0
	for e: Node in get_tree().get_nodes_in_group("enemies"):
		if not e.has_method("take_hit") or not e.is_alive():
			continue
		var to: Vector2 = (e as Node2D).global_position - global_position
		var dist := to.length()
		if dist > ATTACK_RANGE + e.radius:
			continue
		if dist > 6.0 and rad_to_deg(absf(facing.angle_to(to))) > ATTACK_ARC_DEG:
			continue
		var dmg := _rng.randi_range(ATTACK_DAMAGE_MIN, ATTACK_DAMAGE_MAX)
		e.take_hit(dmg, to.normalized() if dist > 0.01 else facing)
		hits += 1
	if hits > 0:
		shake_requested.emit(1.5)
	return hits


static func _summon_texture(key: String) -> ImageTexture:
	match key:
		"faust":
			return PlaceholderArt.faust()
		_:
			return PlaceholderArt.yi_sang()


## 이번 기본 공격을 맡을 수감자 키.
func current_summon() -> String:
	return SUMMONS[_summon_index]


func _play_summon_strike() -> void:
	# 수감자가 단테 옆에 잠깐 나타나 베고 사라진다 (임시 실루엣)
	_summon.position = facing * 15.0
	_summon.flip_h = facing.x < 0.0
	_summon.modulate = Color(0.85, 0.92, 1.15, 0.95)  # 소환 잔상: 살짝 푸른빛
	_summon.texture = _summon_texture(current_summon())
	_summon_index = (_summon_index + 1) % SUMMONS.size()
	var tw := create_tween()
	tw.tween_property(_summon, "position", facing * 21.0, 0.08)
	tw.tween_interval(0.08)
	tw.tween_property(_summon, "modulate:a", 0.0, 0.16)


func try_dodge() -> bool:
	if not alive or _dodge_cd > 0.0 or _dodge_t > 0.0:
		return false
	var dir := get_move_input()
	_dodge_dir = dir.normalized() if dir.length() > 0.15 else facing
	_dodge_t = DODGE_TIME
	_dodge_cd = DODGE_COOLDOWN
	_invuln_t = maxf(_invuln_t, DODGE_INVULN)
	return true


## 피해를 받으면 true. 회피 무적 중이면 false.
func take_damage(amount: int, _from_dir: Vector2 = Vector2.ZERO) -> bool:
	if not alive or _invuln_t > 0.0:
		return false
	hp = maxi(0, hp - amount)
	_invuln_t = HURT_INVULN
	_hurt_flash = 0.12
	set_sp(sp - 2)
	hp_changed.emit(hp, max_hp)
	shake_requested.emit(3.0)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -22), str(amount), Color("#ff6b6b"))
	if hp == 0:
		_die()
	return true


func heal(amount: int) -> void:
	if not alive:
		return
	hp = mini(max_hp, hp + amount)
	hp_changed.emit(hp, max_hp)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -22), "+%d" % amount, Color("#7bd88f"))


func set_sp(value: int) -> void:
	sp = clampi(value, SP_MIN, SP_MAX)
	sp_changed.emit(sp)


func on_enemy_killed() -> void:
	set_sp(sp + 3)


## 소모품 사용. 성공하면 true.
func use_item(id: String) -> bool:
	if not alive or inventory.count_of(id) <= 0:
		return false
	var item := ItemDB.get_item(id)
	if item.get("type", "") != "consumable":
		return false
	if item.has("heal"):
		if hp >= max_hp:
			return false
		heal(int(item["heal"]))
	inventory.remove(id, 1)
	return true


func pick_up(id: String, count: int) -> int:
	var left := inventory.add(id, count)
	if left < count:
		item_picked.emit(id, count - left)
	return left


func _die() -> void:
	alive = false
	velocity = Vector2.ZERO
	died.emit()
	var tw := create_tween()
	tw.tween_property(_sprite, "rotation", deg_to_rad(90.0 if not _sprite.flip_h else -90.0), 0.25)
	tw.parallel().tween_property(_sprite, "modulate", Color(0.6, 0.6, 0.6, 0.8), 0.25)
