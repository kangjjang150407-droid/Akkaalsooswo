class_name BackstreetAtmosphere
extends CanvasLayer
## 뒷골목 공기: 비, 흘러가는 안개, 가장자리 어둡게(비네트). 화면 공간에 그린다. HUD 보다 아래.
## 저사양을 위해 빗줄기 수를 낮게 잡고 draw_line 으로만 그린다. 임시 연출.
## 뒷골목이 아닌 테마는 비 대신 떠다니는 빛 입자(점액 포자·숲의 빛·붉은 재)를 그린다.

const RAIN_COUNT := 70
const FOG_COUNT := 5

var _drops: Array = []  ## [pos: Vector2, speed: float, len: float]
var _fog: Array = []  ## [pos: Vector2, vel: Vector2, scale: float]
var _rng := RandomNumberGenerator.new()
var _rain: Node2D
var theme := "backstreet"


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


func set_theme(t: String) -> void:
	theme = t
	var fog_col := Color(0.75, 0.82, 0.86, 0.10)
	match t:
		"facility": fog_col = Color(0.5, 0.8, 0.45, 0.07)
		"split": fog_col = Color(0.8, 0.4, 0.4, 0.07)
		"golden": fog_col = Color(0.85, 0.85, 0.45, 0.08)
		"bus": fog_col = Color(1.0, 0.85, 0.6, 0.05)
		_:
			if Stage2Art.has(t):
				fog_col = Stage2Art.fog_color(t)
	for f: Array in _fog:
		(f[0] as Sprite2D).modulate = fog_col
	if is_inside_tree():
		_reset_all()


func _mote_color(i: int) -> Color:
	match theme:
		"facility": return Color(0.55, 0.95, 0.45, 0.5)
		"split": return Color(0.45, 0.9, 0.6, 0.5) if i % 2 == 0 else Color(1.0, 0.35, 0.25, 0.55)
		"golden": return Color(0.95, 0.92, 0.45, 0.55)
		"bus": return Color(1.0, 0.9, 0.7, 0.35)  # 햇빛 속 먼지
		_:
			if Stage2Art.has(theme):
				return Stage2Art.mote_color(theme, i)
	return Color(0.72, 0.82, 0.92, 0.28)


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
	if theme == "frozen":  # 눈보라: 옆으로 세차게 날리는 눈
		var t := Time.get_ticks_msec() / 1000.0
		for i in _drops.size():
			var d: Array = _drops[i]
			d[0] += Vector2(-1.0 - 0.4 * sin(t * 1.3 + i), 0.55) * d[1] * 0.55 * delta
			if d[0].y > sz.y + 6.0 or d[0].x < -6.0:
				d[0] = Vector2(_rng.randf() * (sz.x + 120.0), -6.0) if _rng.randf() < 0.5 else Vector2(sz.x + 6.0, _rng.randf() * sz.y)
	elif theme != "backstreet":  # 천천히 떠오르며 흔들리는 입자
		var t := Time.get_ticks_msec() / 1000.0
		for i in _drops.size():
			var d: Array = _drops[i]
			d[0] += Vector2(sin(t * 0.8 + i) * 6.0, -d[1] * 0.06) * delta
			if d[0].y < -6.0:
				d[0] = Vector2(_rng.randf() * sz.x, sz.y + 4.0)
	else:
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
	if theme == "frozen":
		for i in _drops.size():
			var d: Array = _drops[i]
			_rain.draw_rect(Rect2(d[0], Vector2(2, 2) if i % 3 == 0 else Vector2(1, 1)), Color(0.95, 0.98, 1.0, 0.75 if i % 3 == 0 else 0.5))
		return
	if theme != "backstreet":
		for i in mini(_drops.size(), 40):
			var d: Array = _drops[i]
			var c := _mote_color(i)
			_rain.draw_rect(Rect2(d[0], Vector2(1, 1) * (2.0 if i % 5 == 0 else 1.0)), c)
		return
	var c := Color(0.72, 0.82, 0.92, 0.28)
	var dir := Vector2(-0.18, 1.0).normalized()
	for d: Array in _drops:
		_rain.draw_line(d[0], d[0] - dir * d[2], c, 1.0)
