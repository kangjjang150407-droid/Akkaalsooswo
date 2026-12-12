class_name LootDrop
extends Node2D
## 바닥에 떨어진 전리품. 잠시 튀어나갔다가 단테가 가까이 오면 끌려와 주워진다.

const MAGNET_RANGE := 34.0
const PICK_RANGE := 7.0
const MAGNET_SPEED := 150.0

var item_id := ""
var count := 1
var _vel := Vector2.ZERO
var _settle := 0.3
var _t := 0.0
var _retry := 0.0
var _sprite: Sprite2D


static func spawn(parent: Node, pos: Vector2, id: String, amount: int, rng: RandomNumberGenerator) -> LootDrop:
	var d := LootDrop.new()
	d.item_id = id
	d.count = amount
	d.position = pos
	d._vel = Vector2.RIGHT.rotated(rng.randf() * TAU) * rng.randf_range(40.0, 80.0)
	d._t = rng.randf() * TAU
	parent.add_child(d)
	return d


func _ready() -> void:
	add_to_group("loot")
	_sprite = Sprite2D.new()
	_sprite.texture = PlaceholderArt.item_icon(item_id)
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	_t += delta
	_retry = maxf(0.0, _retry - delta)
	if _settle > 0.0:
		position += _vel * delta
		_vel *= 0.86
		_settle -= delta
	_sprite.position.y = -5.0 - sin(_t * 4.0) * 1.5
	if _settle > 0.0 or _retry > 0.0:
		return
	var p := get_tree().get_first_node_in_group("player") as Dante
	if p == null or not p.alive:
		return
	var d := p.global_position - global_position
	var dist := d.length()
	if dist <= PICK_RANGE:
		var left := p.pick_up(item_id, count)
		if left == 0:
			queue_free()
		else:
			count = left
			_retry = 1.0  # 가방이 가득 참: 잠시 뒤 다시 시도
	elif dist <= MAGNET_RANGE:
		global_position += d.normalized() * minf(dist, MAGNET_SPEED * delta)
