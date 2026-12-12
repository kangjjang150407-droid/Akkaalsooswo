class_name BackstreetAtmosphere
extends CanvasLayer
## 뒷골목 공기: 비, 흘러가는 안개, 가장자리 어둡게(비네트). 화면 공간에 그린다. HUD 보다 아래.
## 저사양을 위해 빗줄기 수를 낮게 잡고 draw_line 으로만 그린다. 임시 연출.

const RAIN_COUNT := 70
const FOG_COUNT := 5

var _drops: Array = []  ## [pos: Vector2, speed: float, len: float]
var _fog: Array = []  ## [pos: Vector2, vel: Vector2, scale: float]
var _rng := RandomNumberGenerator.new()
var _rain: Node2D


func _ready() -> void:
	layer = 5
	_rng.randomize()
	var fog_layer := Node2D.new()
	add_child(fog_layer)
	for i in FOG_COUNT:
		var s := Sprite2D.new()
		s.texture = BackstreetArt.glow()
		s.modulate = Color(0.75, 0.82, 0.86, 0.10)
		fog_layer.add_child(s)
		_fog.append([s, Vector2(_rng.randf_range(-4, 4) + 6.0, _rng.randf_range(-1, 1))])
	_rain = Node2D.new()
	add_child(_rain)
	_rain.draw.connect(_draw_rain)
	var vig := TextureRect.new()
	vig.name = "Vignette"
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vig.stretch_mode = TextureRect.STRETCH_SCALE
	vig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var grad := Gradient.new()
	grad.set_color(0, Color(0, 0, 0, 0))
	grad.set_color(1, Color(0.02, 0.03, 0.05, 0.55))
	grad.add_point(0.55, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.05, 1.05)
	gt.width = 64
	gt.height = 64
	vig.texture = gt
	add_child(vig)
	_reset_all()


func _size() -> Vector2:
	return get_viewport().get_visible_rect().size


func _reset_all() -> void:
	var sz := _size()
	_drops.clear()
	for i in RAIN_COUNT:
		_drops.append([Vector2(_rng.randf() * sz.x, _rng.randf() * sz.y), _rng.randf_range(260, 360), _rng.randf_range(5, 9)])
	for f: Array in _fog:
		var s: Sprite2D = f[0]
		s.position = Vector2(_rng.randf() * sz.x, _rng.randf() * sz.y)
		s.scale = Vector2.ONE * _rng.randf_range(6.0, 10.0)


func _process(delta: float) -> void:
	var sz := _size()
	var wind := Vector2(-0.18, 1.0)
	for d: Array in _drops:
		d[0] += wind * d[1] * delta
		if d[0].y > sz.y + 10.0 or d[0].x < -10.0:
			d[0] = Vector2(_rng.randf() * (sz.x + 40.0), -10.0)
	for f: Array in _fog:
		var s: Sprite2D = f[0]
		s.position += f[1] * delta
		if s.position.x > sz.x + 200.0:
			s.position.x = -200.0
	_rain.queue_redraw()


func _draw_rain() -> void:
	var c := Color(0.72, 0.82, 0.92, 0.28)
	var dir := Vector2(-0.18, 1.0).normalized()
	for d: Array in _drops:
		_rain.draw_line(d[0], d[0] - dir * d[2], c, 1.0)
