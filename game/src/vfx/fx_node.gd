class_name FxNode
extends Node2D
## 고퀄리티 VFX 바탕: 선형 필터 + 가산(발광) 자식 층.
## 자식 클래스는 _draw_base (보통 혼합: 어두운 칼날·사슬 등) 와 draw_glow (가산: 빛) 를 채운다.

var t := 0.0
var life := 1.0
var _glow_layer: FxGlowLayer


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func _ready() -> void:
	_glow_layer = FxGlowLayer.new()
	_glow_layer.host = self
	_glow_layer.material = Fx.additive()
	add_child(_glow_layer)


func _process(delta: float) -> void:
	t += delta
	if t >= life:
		queue_free()
		return
	_update(delta)
	queue_redraw()
	if _glow_layer:
		_glow_layer.queue_redraw()


func _update(_delta: float) -> void:
	pass


func _draw() -> void:
	_draw_base()


func _draw_base() -> void:
	pass


func draw_glow(_ci: CanvasItem) -> void:
	pass
