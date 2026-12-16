class_name MirrorShopPanel
extends Control
## 거울 상점 창: 광기로 인격 카드·E.G.O 를 산다. 열려 있는 동안 게임은 일시정지.
## 사용자 지정 기능: 버스 안 거울에서 연다. 가격은 사용자 지정, 창 구성은 게임 오리지널.

signal closed
signal bought(id: String)

const COL_MIRROR := Color("#9fd8e0")
var player: Dante
var _ahn: Label
var _msg: Label
var _rows := {}   ## id → [가격 Label, 사기 Button]
var _list: VBoxContainer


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
	panel.add_theme_stylebox_override("panel", UiTheme.panel_style(Color(0.05, 0.07, 0.09, 0.95), COL_MIRROR.darkened(0.3)))
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	panel.add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	var title := Label.new()
	title.text = "거울 상점"
	title.add_theme_color_override("font_color", COL_MIRROR)
	head.add_child(title)
	_ahn = Label.new()
	_ahn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ahn.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ahn.add_theme_color_override("font_color", UiTheme.COL_ACCENT)
	head.add_child(_ahn)
	head.add_child(_btn("닫기", 44, close))
	_msg = Label.new()
	_msg.add_theme_color_override("font_color", UiTheme.COL_DIM)
	vb.add_child(_msg)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(560, 250)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_list)
	_build()


## 판매 목록을 다시 만든다 (스테이지를 깨면 새 인격이 나온다)
func _build() -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_rows.clear()
	var rows := _list
	rows.add_child(_section("인격 카드  (3성 %d · 2성 %d)" % [MirrorShop.PRICE_3STAR, MirrorShop.PRICE_2STAR]))
	for id: String in MirrorShop.catalog():
		rows.add_child(_make_row(id))
	rows.add_child(_section("E.G.O  (%d)" % MirrorShop.PRICE_EGO))
	for id: String in MirrorShop.ego_catalog():
		rows.add_child(_make_row(id))


func _section(text_value: String) -> Label:
	var l := Label.new()
	l.text = "── " + text_value + " ──"
	l.add_theme_color_override("font_color", COL_MIRROR)
	return l


func _btn(text_value: String, w: float, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text_value
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 22)
	b.pressed.connect(cb)
	return b


func _make_row(id: String) -> Control:
	var card := Cards.is_identity(id)
	var d := Cards.get_def(id) if card else Ego.get_def(id)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var sw := ColorRect.new()
	sw.color = Cards.color_of(id) if card else Color("#8a2a3a")
	sw.custom_minimum_size = Vector2(8, 30)
	row.add_child(sw)
	var face := TextureRect.new()
	face.texture = DeckPanel._portrait(str(d["sinner"]), id if card else "")
	face.custom_minimum_size = Vector2(26, 30)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(face)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size = Vector2(380, 0)
	var name_l := Label.new()
	if card:
		name_l.text = "%s %s · %s [빛 %d]" % ["★".repeat(MirrorShop.stars_of(id)), Cards.sinner_of(id), Cards.name_of(id), int(d["cost"])]
	else:
		name_l.text = "E.G.O %s · %s" % [Ego.label_of(id), str(Cards.SINNER_NAMES.get(str(d["sinner"]), ""))]
	name_l.clip_text = true
	name_l.custom_minimum_size = Vector2(380, 0)
	name_l.add_theme_color_override("font_color", Color("#f2d060"))
	info.add_child(name_l)
	var desc := Label.new()
	desc.text = str(d["desc"]) if card else Ego.desc_of(id)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(380, 0)
	desc.add_theme_color_override("font_color", UiTheme.COL_DIM)
	info.add_child(desc)
	row.add_child(info)
	var price := Label.new()
	price.custom_minimum_size = Vector2(62, 0)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(price)
	var buy_b := _btn("사기", 44, func() -> void: buy(id))
	row.add_child(buy_b)
	_rows[id] = [price, buy_b]
	return row


func bind(p: Dante) -> void:
	player = p


func open() -> void:
	visible = true
	_build()
	_msg.text = "거울 너머의 인격과 E.G.O 를 광기로 삽니다. 인격은 카드 %d장을 얻습니다." % Cards.COPY_MAX
	_refresh()


func close() -> void:
	visible = false
	closed.emit()


## 사기. 성공하면 true.
func buy(id: String) -> bool:
	var err := MirrorShop.buy(player.inventory, id)
	if err != "":
		_msg.text = err
		_refresh()
		return false
	if Cards.is_identity(id):
		_msg.text = "%s 을(를) 얻었습니다. 도상구축에서 덱에 넣을 수 있습니다." % Cards.sinner_of(id)
	else:
		_msg.text = "E.G.O %s 을(를) 얻었습니다. 가방의 E.G.O 탭에서 장착할 수 있습니다." % Ego.label_of(id)
	GameAudio.play("ego")
	bought.emit(id)
	_refresh()
	return true


func _refresh() -> void:
	var inv := player.inventory
	_ahn.text = "광기 %s" % Inventory.short_num(inv.count_of("ahn"))
	for id: String in _rows:
		var arr: Array = _rows[id]
		var owned := MirrorShop.owns(inv, id)
		var pl := arr[0] as Label
		pl.text = "보유" if owned else "광기 %s" % Inventory.short_num(MirrorShop.price_of(id))
		pl.add_theme_color_override("font_color", UiTheme.COL_DIM if owned else (UiTheme.COL_ACCENT if inv.count_of("ahn") >= MirrorShop.price_of(id) else Color("#e07060")))
		(arr[1] as Button).disabled = MirrorShop.check(inv, id) != ""


func message() -> String:
	return _msg.text
