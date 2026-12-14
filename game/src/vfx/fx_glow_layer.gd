class_name FxGlowLayer
extends Node2D
## FxNode 의 가산 혼합 층: 주인(host)의 draw_glow 로 빛을 그린다.

var host: FxNode


func _draw() -> void:
	if host and is_instance_valid(host):
		host.draw_glow(self)
