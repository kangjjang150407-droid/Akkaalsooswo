class_name TutorialPanel
extends Control
## 튜토리얼 창: 왼쪽에 파우스트 초상(코드로 그린 그림), 오른쪽에 말풍선.
## 열려 있는 동안 게임은 일시정지. 닫으면 현재 버전을 '본 것'으로 저장한다. (게임 오리지널 UI)

signal closed

var pages: Array = []
var index := 0
var portrait: FaustPortrait
var _title: Label
var _text: Label
var _page: Label
var _prev: Button
var _next: Button
var _shown := 0.0   ## 글자가 한 자씩 나오는 연출


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	center.add_child(row)
	portrait = FaustPortrait.new()
	portrait.custom_minimum_size = Vector2(200, 260)
	portrait.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(portrait)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(340, 0)
	panel.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var who := Label.new()
	who.text = "파우스트"
	who.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	head.add_child(who)
	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_title.add_theme_color_override("font_color", UiTheme.COL_DIM)
	head.add_child(_title)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(320, 110)
	_text.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	vb.add_child(_text)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 6)
	vb.add_child(foot)
	foot.add_child(_btn("건너뛰기", 60, finish))
	_page = Label.new()
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_page.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page.add_theme_color_override("font_color", UiTheme.COL_DIM)
	foot.add_child(_page)
	_prev = _btn("이전", 48, prev_page)
	foot.add_child(_prev)
	_next = _btn("다음", 48, next_page)
	foot.add_child(_next)


func _btn(text_value: String, w: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text_value
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 22)
	b.pressed.connect(cb)
	return b


func open(p: Array) -> void:
	pages = p
	index = 0
	visible = true
	_refresh()


func _refresh() -> void:
	var pg: Dictionary = pages[index]
	_title.text = str(pg["title"])
	_text.text = str(pg["text"])
	_shown = 0.0
	_text.visible_characters = 0
	_page.text = "%d / %d" % [index + 1, pages.size()]
	_prev.disabled = index == 0
	_next.text = "닫기" if index == pages.size() - 1 else "다음"
	portrait.mouth_open = 1.0


func _process(delta: float) -> void:
	if not visible or pages.is_empty():
		return
	var total := _text.get_total_character_count()
	if _text.visible_characters >= 0 and _text.visible_characters < total:
		_shown += delta * 40.0
		_text.visible_characters = mini(int(_shown), total)
		portrait.mouth_open = 1.0 if int(_shown * 0.35) % 2 == 0 else 0.0
		if _text.visible_characters >= total:
			_text.visible_characters = -1
			portrait.mouth_open = 0.0


func next_page() -> void:
	if _text.visible_characters != -1:
		_text.visible_characters = -1  # 글자 연출 중이면 먼저 전부 보여 준다
		portrait.mouth_open = 0.0
		return
	if index >= pages.size() - 1:
		finish()
		return
	index += 1
	_refresh()


func prev_page() -> void:
	if index > 0:
		index -= 1
		_refresh()


func finish() -> void:
	visible = false
	Tutorial.save_seen(UpdateChecker.VERSION)
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("attack"):
		next_page()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		finish()
		get_viewport().set_input_as_handled()
