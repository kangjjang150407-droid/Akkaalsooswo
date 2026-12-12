class_name Enemy
extends CharacterBody2D
## 스테이지 1 공용 적. EnemyDB 정의(key)에 따라 외형·수치·공격 방식이 달라진다.
## 상태: 대기 → 추적 → 공격 예고(빨갛게 깜빡임) → 공격(돌진형은 ATTACK 동안 돌진) → 회복.
## 애니메이션: idle / walk / windup / attack / hurt.

signal died(enemy: Enemy)
signal summoned(minion: Enemy)

const DETECT_RANGE := 150.0
const LOSE_RANGE := 260.0
const LUNGE_SPEED := 250.0
const LUNGE_TIME := 0.3
const EXTRA_DAMAGE_MULT := 1.5  ## G사 패잔병 추가 피해 배율 (임시값)
const G_BUFF_STEP := 0.05       ## 노쇠한 G사 부장: 적중마다 G사 아군 받는 피해 -5%
const G_BUFF_MAX_STACK := 5     ## 최대 중첩 (임시 상한: -25%)

enum State { IDLE, CHASE, WINDUP, ATTACK, RECOVER, TRANSFORM, DEAD }

var key := "backstreet_rat"
var def: Dictionary = {}
var display_name := ""
var risk := ""
var radius := 6.0
var max_hp := 34
var hp := 34
var state := State.IDLE
var rng := RandomNumberGenerator.new()
var g_buff_stacks := 0
var master: Enemy = null       ## 종말 토우 → 자신을 만든 종말 달력
var minions: Array[Enemy] = []
var transformed := false
var always_aggro := false

var _t := 0.0
var _knock := Vector2.ZERO
var _last_floor := Vector2.INF  ## 마지막으로 바닥 위에 있던 위치
var _flash := 0.0
var _wander := Vector2.ZERO
var _wander_t := 0.0
var _hurt_t := 0.0
var _attack_anim_t := 0.0
var _spawn_cd := 0.0
var _lunge_dir := Vector2.RIGHT
var _lunge_hit := false
var _ebony_next := "pierce"
var _sprite: AnimatedSprite2D
var _shadow: Sprite2D
var _shape: CollisionShape2D
var _alert: Label


static func create(enemy_key: String, seed_value: int = 0) -> Enemy:
	var e := Enemy.new()
	e.key = enemy_key
	e.rng.seed = seed_value if seed_value != 0 else randi()
	e._apply_def()
	return e


func _apply_def() -> void:
	def = EnemyDB.get_def(key)
	display_name = def["name"]
	risk = def.get("risk", "")
	radius = def["radius"]
	max_hp = def["hp"]
	hp = max_hp
	always_aggro = def.get("boss", false)


func faction() -> String:
	return def.get("faction", "")


func is_boss() -> bool:
	return def.get("boss", false)


func _ready() -> void:
	if def.is_empty():
		_apply_def()
	add_to_group("enemies")
	if is_boss():
		add_to_group("bosses")
	collision_layer = 4
	collision_mask = 1 | 4
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	_shape = CollisionShape2D.new()
	var circle := CircleShape2D.new()
	_shape.shape = circle
	add_child(_shape)

	_shadow = Sprite2D.new()
	add_child(_shadow)

	_sprite = AnimatedSprite2D.new()
	add_child(_sprite)

	_alert = Label.new()
	_alert.text = "!"
	_alert.label_settings = UiTheme.label_settings(11, Color("#ff5a4a"))
	_alert.visible = false
	add_child(_alert)
	_apply_visual()
	_sprite.play("idle")
	_sprite.frame = rng.randi_range(0, 1)  # 여럿이 같은 박자로 숨쉬지 않게


func _apply_visual() -> void:
	var sf := EnemyArt.frames(def["art"])
	var size := EnemyArt.size_of(def["art"])
	_sprite.sprite_frames = sf
	_sprite.offset = Vector2(0, -size.y / 2.0)
	(_shape.shape as CircleShape2D).radius = maxf(4.0, radius - 1.0)
	_shape.position = Vector2(0, -3)
	var sw := int(radius * 2.0 + 2.0)
	var img := Image.create(sw, 5, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in sw:
		var k := absf((x + 0.5) / sw * 2.0 - 1.0)
		var hgt := 2 if k < 0.7 else 1
		img.fill_rect(Rect2i(x, 2 - hgt / 2, 1, hgt + 1), Color(0, 0, 0, 0.35))
	_shadow.texture = ImageTexture.create_from_image(img)
	_shadow.position = Vector2(0, -1)
	_alert.position = Vector2(-3, -size.y - 10)


func is_alive() -> bool:
	return state != State.DEAD


func _target() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _hazard_parent() -> Node:
	var layer := get_tree().get_first_node_in_group("hazard_layer")
	return layer if layer else get_parent()


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	_flash = maxf(0.0, _flash - delta)
	_spawn_cd = maxf(0.0, _spawn_cd - delta)
	_knock = _knock.move_toward(Vector2.ZERO, 700.0 * delta)
	var target := _target()
	var target_alive: bool = target != null and target.get("alive") == true
	var to := (target.global_position - global_position) if target else Vector2.ZERO
	var dist := to.length()
	var speed: float = def["speed"]
	var attack: String = def["attack"]

	match state:
		State.IDLE:
			_wander_t -= delta
			if _wander_t <= 0.0:
				_wander_t = rng.randf_range(0.8, 2.0)
				_wander = Vector2.RIGHT.rotated(rng.randf() * TAU) * (0.0 if rng.randf() < 0.4 else 0.4)
			velocity = _wander * speed + _knock
			if target_alive and attack != "none" and (always_aggro or dist < DETECT_RANGE):
				state = State.CHASE
		State.CHASE:
			if not target_alive or (not always_aggro and dist > LOSE_RANGE):
				state = State.IDLE
			elif dist <= float(def["range"]):
				_begin_windup(target, to)
			velocity = (to.normalized() * speed if dist > 1.0 else Vector2.ZERO) + _knock
		State.WINDUP:
			velocity = _knock
			_t -= delta
			if _t <= 0.0:
				_alert.visible = false
				_release_attack(target, target_alive, to, dist)
		State.ATTACK:  # 거짓 사과 돌진
			_t -= delta
			velocity = _lunge_dir * LUNGE_SPEED
			if not _lunge_hit and target_alive and dist <= float(def["hit_range"]):
				_lunge_hit = true
				deal_damage(target, def["damage"])
			if _t <= 0.0:
				state = State.RECOVER
				_t = def["recover"]
		State.RECOVER:
			velocity = _knock
			_t -= delta
			if _t <= 0.0:
				state = State.CHASE
		State.TRANSFORM:
			velocity = Vector2.ZERO
			_t -= delta
			if _t <= 0.0:
				_finish_transform()
	move_and_slide()
	_keep_on_floor()
	_update_visual(to, delta)


## 안전장치: 적이 서로 밀치거나 넉백·돌진으로 벽 속이나 맵 밖으로 빠지면
## 마지막으로 서 있던 바닥(없으면 가장 가까운 바닥)으로 되돌린다.
func _keep_on_floor() -> void:
	var m := get_tree().get_first_node_in_group("level_map") as BackstreetMap
	if m == null or m.floor_count() == 0:
		return
	if m.is_floor(m.cell_at(global_position)):
		_last_floor = global_position
		return
	global_position = _last_floor if _last_floor != Vector2.INF else m.nearest_floor_position(global_position)
	velocity = Vector2.ZERO
	_knock = Vector2.ZERO


func _begin_windup(target: Node2D, to: Vector2) -> void:
	state = State.WINDUP
	_t = def["windup"]
	_alert.visible = true
	if def["attack"] in ["shockwave", "ebony"]:
		GameAudio.play("warn", 0.0)
	match def["attack"]:
		"shockwave":  # 소리를 지르며 퍼지는 충격파: 예고 동안 바닥에 범위 표시
			var h := EnemyHazard.spawn(_hazard_parent(), self, "ring", global_position, def["damage"], _t)
			h.radius = def["hit_range"]
			h.color = Color("#d8d0ff")
		"ebony":
			if _ebony_next == "pierce":  # 덩굴 줄기로 한 명을 집요하게 꿰뚫는다
				var h := EnemyHazard.spawn(_hazard_parent(), self, "line", global_position + Vector2(0, -6), def["damage"], _t)
				h.dir = to.normalized() if to.length() > 1.0 else Vector2.RIGHT
				h.length = 150.0
				h.width = 10.0
				h.color = Color("#7ad86a")
				_ebony_next = "erupt"
			else:  # 바닥에서 덩굴 줄기가 솟아오른다
				var base := target.global_position if target else global_position
				var offs: Array[Vector2] = [Vector2.ZERO, Vector2(30, -14), Vector2(-28, 16), Vector2(6, 30)]
				for o: Vector2 in offs:
					var h := EnemyHazard.spawn(_hazard_parent(), self, "circle", base + o.rotated(rng.randf() * TAU) * (0.0 if o == Vector2.ZERO else 1.0), int(def["damage"]) - 3, _t + 0.15)
					h.radius = 15.0
					h.color = Color("#7ad86a")
				_ebony_next = "pierce"
		"lunge":
			_lunge_dir = to.normalized() if to.length() > 1.0 else Vector2.RIGHT


func _release_attack(target: Node2D, target_alive: bool, to: Vector2, dist: float) -> void:
	_attack_anim_t = 0.25
	match def["attack"]:
		"melee":
			if target_alive and dist <= float(def["hit_range"]):
				deal_damage(target, def["damage"])
		"lunge":
			state = State.ATTACK
			_t = LUNGE_TIME
			_lunge_hit = false
			_attack_anim_t = LUNGE_TIME
			return
		_:
			pass  # 범위 공격은 EnemyHazard 가 판정한다
	state = State.RECOVER
	_t = def["recover"]


## 단테에게 피해를 준다. 회피 무적이면 아무 효과도 없다.
func deal_damage(target: Node, base: int) -> bool:
	if not is_alive() or target == null:
		return false
	var dmg := base
	var extra := rng.randf() < float(def.get("extra_chance", 0.0))
	if extra:  # G사 패잔병: 일정 확률로 추가 피해
		dmg = int(round(base * EXTRA_DAMAGE_MULT))
	var hit: bool = target.take_damage(dmg, ((target as Node2D).global_position - global_position).normalized())
	if not hit:
		return false
	if extra:
		DamageNumber.spawn(get_parent(), (target as Node2D).global_position + Vector2(0, -34), "추가 피해", Color("#ff8a5a"))
	if def.has("inflict") and target.has_method("apply_status"):  # 적중 시 상태 효과 부여 (사용자 지정)
		var inf: Array = def["inflict"]
		target.apply_status(inf[0], int(inf[1]), int(inf[2]))
	if def.get("lifesteal", false):  # 황금빛의 사과/거짓 사과: 적중마다 체력 회복
		heal_self(dmg)
	if def.get("buff_allies", false):  # 노쇠한 G사 부장: G사 아군 받는 피해 감소
		for e: Node in get_tree().get_nodes_in_group("enemies"):
			if e is Enemy and (e as Enemy).faction() == "g_corp" and (e as Enemy).is_alive():
				(e as Enemy).add_g_buff()
	return true


func add_g_buff() -> void:
	if g_buff_stacks < G_BUFF_MAX_STACK:
		g_buff_stacks += 1


func heal_self(amount: int) -> void:
	if amount <= 0 or not is_alive():
		return
	hp = mini(max_hp, hp + amount)
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -26), "+%d" % amount, Color("#7bd88f"))


## 받는 피해 배율: 단단한 껍질(흑단여왕의 사과), G사 부장의 피해 감소 중첩.
func damage_taken_mult() -> float:
	return float(def.get("defense", 1.0)) * (1.0 - G_BUFF_STEP * g_buff_stacks)


func current_anim() -> String:
	return _sprite.animation


func _pick_anim() -> String:
	if _hurt_t > 0.0 or state == State.TRANSFORM:
		return "hurt"
	match state:
		State.WINDUP:
			return "windup"
		State.ATTACK:
			return "attack"
		State.RECOVER:
			return "attack" if _attack_anim_t > 0.0 else "idle"
	return "walk" if velocity.length() > 8.0 else "idle"


func _update_visual(to: Vector2, delta: float) -> void:
	_hurt_t = maxf(0.0, _hurt_t - delta)
	_attack_anim_t = maxf(0.0, _attack_anim_t - delta)
	var anim := _pick_anim()
	if _sprite.animation != anim:
		_sprite.play(anim)
	if state == State.ATTACK:
		_sprite.flip_h = _lunge_dir.x < 0.0
	elif absf(to.x) > 1.0 and state != State.RECOVER and def["attack"] != "none":
		_sprite.flip_h = to.x < 0.0
	if _flash > 0.0:
		_sprite.modulate = Color(3, 3, 3, 1)
	elif state == State.TRANSFORM:
		var blink := int(_t * 20.0) % 2 == 0
		_sprite.modulate = Color(2.2, 1.9, 0.6, 1) if blink else Color(0.7, 0.9, 0.5, 1)
	elif state == State.WINDUP:
		var blink := int(_t * 16.0) % 2 == 0
		_sprite.modulate = Color(1.6, 0.6, 0.6, 1) if blink else Color(1, 1, 1, 1)
	else:
		_sprite.modulate = Color(1, 1, 1, 1)


func take_hit(amount: int, dir: Vector2) -> void:
	if state == State.DEAD or state == State.TRANSFORM:
		return
	var dmg := maxi(1, int(round(amount * damage_taken_mult())))
	hp = maxi(0, hp - dmg)
	_knock = dir * 150.0 * (1.0 - float(def.get("knock_resist", 0.0)))
	_flash = 0.08
	_hurt_t = 0.15 * (1.0 - float(def.get("knock_resist", 0.0)) * 0.7)
	var fx := get_parent()
	DamageNumber.spawn(fx, global_position + Vector2(0, -16), str(dmg), Color("#ffe08a") if dmg >= amount else Color("#b8c0c8"))
	HitSpark.spawn(fx, global_position + Vector2(0, -10))
	GameAudio.play("hit")
	if state == State.IDLE and def["attack"] != "none":
		state = State.CHASE
	if hp == 0:
		if def.has("transform_into") and not transformed:
			_begin_transform()
		else:
			_die()
		return
	if def.has("spawns"):
		_try_spawn_minion()


# ───────────────── 종말 달력: 종말 토우 생성 ─────────────────

func alive_minions() -> int:
	var n := 0
	for m: Enemy in minions:
		if is_instance_valid(m) and m.is_alive():
			n += 1
	return n


func _try_spawn_minion() -> void:
	if _spawn_cd > 0.0 or alive_minions() >= int(def["spawn_max"]):
		return
	_spawn_cd = def["spawn_cd"]
	var m := Enemy.create(def["spawns"], rng.randi())
	m.master = self
	m.always_aggro = true
	m.position = position + Vector2.RIGHT.rotated(rng.randf() * TAU) * (radius + 12.0)
	minions.append(m)
	get_parent().add_child(m)
	m.state = State.CHASE
	HitSpark.spawn(get_parent(), m.global_position + Vector2(0, -8))
	summoned.emit(m)


# ───────────────── 황금빛의 사과 → 거짓 사과 ─────────────────

func _begin_transform() -> void:
	state = State.TRANSFORM
	_t = 0.6
	GameAudio.play("transform", 0.0)
	_alert.visible = false
	hp = 1


func _finish_transform() -> void:
	transformed = true
	key = def["transform_into"]
	var keep_boss := is_boss()
	def = EnemyDB.get_def(key)
	display_name = def["name"]
	risk = def.get("risk", risk)
	radius = def["radius"]
	max_hp = def["hp"]
	hp = max_hp
	if keep_boss and not is_in_group("bosses"):
		add_to_group("bosses")
	_apply_visual()
	DamageNumber.spawn(get_parent(), global_position + Vector2(0, -30), display_name + "!", Color("#e8d060"))
	# 쓰러뜨렸다고 생각할 즈음 기습: 예고를 짧게 하고 바로 돌진
	var target := _target()
	var to := (target.global_position - global_position) if target else Vector2.RIGHT
	_begin_windup(target, to)
	_t = 0.25


func _die(silent: bool = false) -> void:
	state = State.DEAD
	remove_from_group("enemies")
	remove_from_group("bosses")
	collision_layer = 0
	collision_mask = 0
	_alert.visible = false
	var parent := get_parent()
	if not silent:
		GameAudio.play("boss_die" if is_boss() else "enemy_die")
	if not silent and not def.get("no_drop", false):
		var table: Array = EnemyDB.DROP_BOSS if is_boss() else EnemyDB.DROP_COMMON
		for row: Array in table:
			if rng.randf() <= float(row[3]):
				LootDrop.spawn(parent, global_position, row[0], rng.randi_range(int(row[1]), int(row[2])), rng)
	# 종말 달력이 죽으면 종말 토우도 함께 죽는다
	for m: Enemy in minions:
		if is_instance_valid(m) and m.is_alive():
			m._die(true)
	died.emit(self)
	_sprite.play("hurt")
	var fall := -90.0 if not _sprite.flip_h else 90.0
	var tw := create_tween()
	tw.tween_property(_sprite, "rotation", deg_to_rad(fall), 0.22).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "position", Vector2(-6.0 if not _sprite.flip_h else 6.0, 4.0), 0.22)
	tw.tween_interval(0.15)
	tw.tween_property(_sprite, "modulate", Color(1, 1, 1, 0), 0.3)
	tw.tween_callback(queue_free)
