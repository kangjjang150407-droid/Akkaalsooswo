class_name IdentitySelectPanel
extends Control
## 새 공격 방식의 도상구축 창: 덱 짜기 대신 인격 하나를 고른다 (사용자 지정, 아직 넣지 마 — 어디에도 연결 안 됨).
## 고를 수 있는 인격 = 기본 인격 12 + 얻은 인격. 각 줄에 스킬 1·2·3 설명을 보여 준다.
## 창 구성은 게임 오리지널.

signal closed

var player: Dante
var _title: Label
var _msg: Label
var _rows: VBoxContainer
var _buttons := {}   ## 인격(스킬 3 카드 id) → 고르기 Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	_title = Label.new()
	_title.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	var close_b := Button.new()
	close_b.text = "닫기"
	close_b.focus_mode = Control.FOCUS_NONE
	close_b.custom_minimum_size = Vector2(44, 22)
	close_b.pressed.connect(try_close)
	head.add_child(close_b)
	_msg = Label.new()
	_msg.add_theme_color_override("font_color", UiTheme.COL_DIM)
	vb.add_child(_msg)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(580, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	_rows = VBoxContainer.new()
	_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows.add_theme_constant_override("separation", 3)
	scroll.add_child(_rows)


func bind(p: Dante) -> void:
	player = p


func open() -> void:
	visible = true
	_msg.text = "인격 하나를 고르면 그 인격의 스킬 1·2·3 으로만 싸웁니다."
	_build()
	_refresh()


func _build() -> void:
	for c in _rows.get_children():
		c.queue_free()
	_buttons.clear()
	for sel: String in IdentityLoadout.options(player.inventory):
		_rows.add_child(_make_row(sel))


func _make_row(sel: String) -> Control:
	var ident := Cards.is_identity(sel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var sw := ColorRect.new()
	sw.color = Cards.color_of(sel)
	sw.custom_minimum_size = Vector2(8, 48)
	row.add_child(sw)
	var face := TextureRect.new()
	face.texture = DeckPanel._portrait(str(Cards.get_def(sel)["sinner"]), sel if ident else "")
	face.custom_minimum_size = Vector2(30, 40)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(face)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size = Vector2(440, 0)
	var name_l := Label.new()
	name_l.text = ("★ " if ident else "") + IdentityLoadout.label_of(sel)
	if ident:
		name_l.add_theme_color_override("font_color", Color("#f2d060"))
	info.add_child(name_l)
	var skills := IdentityLoadout.skills_of(sel)
	for i in 3:
		var sid: String = skills[i]
		var d := Cards.get_def(sid)
		var l := Label.new()
		var nm := str(d["name"]) if i == 2 else "스킬 %d" % (i + 1)
		l.text = "S%d ×%d [빛 %d] %s — %s" % [i + 1, int(IdentityLoadout.SKILL_COUNTS[i]), int(d["cost"]), nm, str(d["desc"])]
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(440, 0)
		l.add_theme_color_override("font_color", UiTheme.COL_DIM)
		info.add_child(l)
	row.add_child(info)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(56, 22)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: select(sel))
	row.add_child(b)
	_buttons[sel] = b
	return row


## 인격을 고른다. 고를 수 없는 인격이면 false.
func select(sel: String) -> bool:
	if not IdentityLoadout.options(player.inventory).has(sel):
		_msg.text = "아직 얻지 못한 인격입니다."
		return false
	player.inventory.selected_identity = sel
	_msg.text = "%s 을(를) 골랐습니다." % IdentityLoadout.label_of(sel)
	_refresh()
	return true


func try_close() -> bool:
	player.reset_cards()
	closed.emit()
	return true


func _refresh() -> void:
	var cur := IdentityLoadout.valid_selection(player.inventory)
	_title.text = "도상구축 — 인격 선택: %s" % IdentityLoadout.label_of(cur)
	for sel: String in _buttons:
		var b: Button = _buttons[sel]
		b.text = "선택됨" if sel == cur else "고르기"
		b.disabled = sel == cur


func message() -> String:
	return _msg.text
