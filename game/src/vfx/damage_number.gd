class_name DamageNumber
extends Label
## 떠오르며 사라지는 피해 숫자.


static func spawn(parent: Node, pos: Vector2, text_value: String, tint: Color) -> DamageNumber:
	var d := DamageNumber.new()
	d.text = text_value
	d.label_settings = UiTheme.label_settings(11, tint)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.size = Vector2(40, 14)
	d.position = pos - Vector2(20, 24)
	d.z_index = 30
	parent.add_child(d)
	var tw := d.create_tween()
	tw.set_parallel(true)
	tw.tween_property(d, "position:y", d.position.y - 14, 0.5).set_ease(Tween.EASE_OUT)
	tw.tween_property(d, "modulate:a", 0.0, 0.5).set_delay(0.2)
	tw.chain().tween_callback(d.queue_free)
	return d
