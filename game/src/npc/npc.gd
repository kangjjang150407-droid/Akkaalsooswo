class_name Npc
extends StaticBody2D
## 말을 걸 수 있는 대상 (NPC, 필드에 도착한 버스). 단테가 가까이에서 공격 버튼을 누르면 interacted 가 나간다.
## 이름표를 머리 위에 띄운다.

signal interacted(npc: Npc)

var npc_id := ""
var display_name := ""
var prompt := "대화"  ## 공격 버튼에 대신 뜨는 글자
var interact_range := 30.0
var _visual: Node2D
var _label: Label
var _hint: Label


static func character(id: String, name_text: String) -> Npc:
	var n := Npc.new()
	n.npc_id = id
	n.display_name = name_text
	var s := AnimatedSprite2D.new()
	s.sprite_frames = NpcArt.frames(id)
	var h := s.sprite_frames.get_frame_texture("idle", 0).get_height()
	s.offset = Vector2(0, -h / 2.0)
	s.play("idle")
	n._visual = s
	n._setup(Vector2(12, 5), h)
	return n


## 말을 걸 수 있는 물건 (제작대 등).
static func object(id: String, name_text: String, tex: Texture2D, prompt_text: String) -> Npc:
	var n := Npc.new()
	n.npc_id = id
	n.display_name = name_text
	n.prompt = prompt_text
	var s := Sprite2D.new()
	s.texture = tex
	s.offset = Vector2(0, -tex.get_height() / 2.0)
	n._visual = s
	n._setup(Vector2(tex.get_width() - 4, 6), tex.get_height())
	return n


## 필드에 도착한 메피스토펠레스. 차체가 길어서 말 걸 수 있는 거리를 넓힌다.
static func bus() -> Npc:
	var n := Npc.new()
	n.npc_id = "mephistopheles"
	n.display_name = "메피스토펠레스"
	n.prompt = "탑승"
	n.interact_range = 64.0
	var s := Sprite2D.new()
	s.texture = NpcArt.bus()
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	n._visual = s
	n._setup(Vector2(104, 14), s.texture.get_height())
	return n


func _setup(body_size: Vector2, h: int) -> void:
	add_to_group("npcs")
	collision_layer = 1
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = body_size
	shape.shape = rect
	shape.position = Vector2(0, -body_size.y / 2.0)
	add_child(shape)
	add_child(_visual)
	_label = Label.new()
	_label.text = display_name
	_label.label_settings = UiTheme.label_settings(11, Color("#e8d8b0"))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(120, 14)
	_label.position = Vector2(-60, -h - 16)
	add_child(_label)
	_hint = Label.new()
	_hint.text = "▼"
	_hint.label_settings = UiTheme.label_settings(11, Color("#ffd860"))
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.size = Vector2(20, 14)
	_hint.position = Vector2(-10, -h - 28)
	_hint.visible = false
	add_child(_hint)


func in_range(p: Vector2) -> bool:
	return global_position.distance_to(p) <= interact_range


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	_hint.visible = player != null and in_range(player.global_position)
	if _hint.visible:
		_hint.position.y = -_visual_height() - 28 + sin(Time.get_ticks_msec() / 160.0) * 1.5


func _visual_height() -> float:
	if _visual is Sprite2D:
		return (_visual as Sprite2D).texture.get_height()
	return (_visual as AnimatedSprite2D).sprite_frames.get_frame_texture("idle", 0).get_height()


func interact() -> void:
	interacted.emit(self)
