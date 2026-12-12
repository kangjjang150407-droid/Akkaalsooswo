class_name BackstreetThug
extends CharacterBody2D
## 뒷골목 불량배 — 게임 오리지널 일반 적 (도시 뒷골목 설정 안의 무명 조직원).
## 상태: 대기 → 추적 → 공격 예고(빨갛게 깜빡임) → 공격 → 회복.
## 애니메이션: idle / walk / windup(파이프 치켜듦) / attack(내리침) / hurt.

signal died(enemy: BackstreetThug)

const SPEED := 52.0
const DETECT_RANGE := 130.0
const LOSE_RANGE := 220.0
const ATTACK_RANGE := 17.0
const HIT_RANGE := 23.0
const WINDUP := 0.5
const RECOVER := 0.65
const DAMAGE := 8

## 전리품 표: 처치 시 굴린다. id, 최소, 최대, 확률
const DROP_TABLE := [
	["ahn", 5, 15, 1.0],
	["scrap_metal", 1, 3, 0.7],
	["cloth_scrap", 1, 2, 0.5],
	["bandage", 1, 1, 0.18],
	["rusty_knife", 1, 1, 0.05],
]

enum State { IDLE, CHASE, WINDUP, RECOVER, DEAD }

var radius := 6.0
var max_hp := 40
var hp := 40
var state := State.IDLE
var rng := RandomNumberGenerator.new()

var _t := 0.0
var _knock := Vector2.ZERO
var _flash := 0.0
var _wander := Vector2.ZERO
var _wander_t := 0.0
var _hurt_t := 0.0
var _attack_anim_t := 0.0
var _sprite: AnimatedSprite2D
var _alert: Label


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 1 | 4
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	shape.position = Vector2(0, -3)
	add_child(shape)

	var shadow := Sprite2D.new()
	var img := Image.create(12, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(1, 1, 10, 2), Color(0, 0, 0, 0.35))
	shadow.texture = ImageTexture.create_from_image(img)
	shadow.position = Vector2(0, -1)
	add_child(shadow)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = CharFrames.thug()
	_sprite.offset = Vector2(0, -12)
	_sprite.play("idle")
	_sprite.frame = rng.randi_range(0, 1)  # 여럿이 같은 박자로 숨쉬지 않게
	add_child(_sprite)

	_alert = Label.new()
	_alert.text = "!"
	_alert.label_settings = UiTheme.label_settings(11, Color("#ff5a4a"))
	_alert.position = Vector2(-3, -40)
	_alert.visible = false
	add_child(_alert)


func is_alive() -> bool:
	return state != State.DEAD


func _target() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	_flash = maxf(0.0, _flash - delta)
	_knock = _knock.move_toward(Vector2.ZERO, 700.0 * delta)
	var target := _target()
	var target_alive: bool = target != null and target.get("alive") == true
	var to := (target.global_position - global_position) if target else Vector2.ZERO
	var dist := to.length()

	match state:
		State.IDLE:
			_wander_t -= delta
			if _wander_t <= 0.0:
				_wander_t = rng.randf_range(0.8, 2.0)
				_wander = Vector2.RIGHT.rotated(rng.randf() * TAU) * (0.0 if rng.randf() < 0.4 else 0.4)
			velocity = _wander * SPEED + _knock
			if target_alive and dist < DETECT_RANGE:
				state = State.CHASE
		State.CHASE:
			if not target_alive or dist > LOSE_RANGE:
				state = State.IDLE
			elif dist <= ATTACK_RANGE:
				state = State.WINDUP
				_t = WINDUP
				_alert.visible = true
			velocity = (to.normalized() * SPEED if dist > 1.0 else Vector2.ZERO) + _knock
		State.WINDUP:
			velocity = _knock
			_t -= delta
			if _t <= 0.0:
				_alert.visible = false
				_attack_anim_t = 0.25
				if target_alive and dist <= HIT_RANGE:
					target.take_damage(DAMAGE, to.normalized())
				state = State.RECOVER
				_t = RECOVER
		State.RECOVER:
			velocity = _knock
			_t -= delta
			if _t <= 0.0:
				state = State.CHASE
	move_and_slide()
	_update_visual(to, delta)


func current_anim() -> String:
	return _sprite.animation


func _pick_anim() -> String:
	if _hurt_t > 0.0:
		return "hurt"
	match state:
		State.WINDUP:
			return "windup"
		State.RECOVER:
			return "attack" if _attack_anim_t > 0.0 else "idle"
	return "walk" if velocity.length() > 8.0 else "idle"


func _update_visual(to: Vector2, delta: float) -> void:
	_hurt_t = maxf(0.0, _hurt_t - delta)
	_attack_anim_t = maxf(0.0, _attack_anim_t - delta)
	var anim := _pick_anim()
	if _sprite.animation != anim:
		_sprite.play(anim)
	if absf(to.x) > 1.0 and state != State.RECOVER:
		_sprite.flip_h = to.x < 0.0
	if _flash > 0.0:
		_sprite.modulate = Color(3, 3, 3, 1)
	elif state == State.WINDUP:
		var blink := int(_t * 16.0) % 2 == 0
		_sprite.modulate = Color(1.6, 0.6, 0.6, 1) if blink else Color(1, 1, 1, 1)
	else:
		_sprite.modulate = Color(1, 1, 1, 1)


func take_hit(amount: int, dir: Vector2) -> void:
	if state == State.DEAD:
		return
	hp = maxi(0, hp - amount)
	_knock = dir * 150.0
	_flash = 0.08
	_hurt_t = 0.15
	var fx := get_parent()
	DamageNumber.spawn(fx, global_position + Vector2(0, -16), str(amount), Color("#ffe08a"))
	HitSpark.spawn(fx, global_position + Vector2(0, -10))
	if state == State.IDLE:
		state = State.CHASE
	if hp == 0:
		_die()


func roll_drops() -> Array:
	var out: Array = []
	for row: Array in DROP_TABLE:
		if rng.randf() <= float(row[3]):
			out.append([row[0], rng.randi_range(int(row[1]), int(row[2]))])
	return out


func _die() -> void:
	state = State.DEAD
	remove_from_group("enemies")
	collision_layer = 0
	collision_mask = 0
	_alert.visible = false
	var parent := get_parent()
	for drop: Array in roll_drops():
		LootDrop.spawn(parent, global_position, drop[0], drop[1], rng)
	died.emit(self)
	_sprite.play("hurt")
	# 뒤로 쓰러지며 사라진다
	var fall := -90.0 if not _sprite.flip_h else 90.0
	var tw := create_tween()
	tw.tween_property(_sprite, "rotation", deg_to_rad(fall), 0.22).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "position", Vector2(-6.0 if not _sprite.flip_h else 6.0, 4.0), 0.22)
	tw.tween_interval(0.15)
	tw.tween_property(_sprite, "modulate", Color(1, 1, 1, 0), 0.3)
	tw.tween_callback(queue_free)
