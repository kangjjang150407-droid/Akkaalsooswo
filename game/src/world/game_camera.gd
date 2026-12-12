class_name GameCamera
extends Camera2D
## 단테를 따라가는 카메라. 화면 흔들림 지원.

var _shake := 0.0


func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = 8.0


func set_bounds(size: Vector2) -> void:
	limit_left = 0
	limit_top = 0
	limit_right = int(size.x)
	limit_bottom = int(size.y)


func shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func _process(delta: float) -> void:
	if _shake > 0.0:
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake
		_shake = maxf(0.0, _shake - 18.0 * delta)
	else:
		offset = Vector2.ZERO
