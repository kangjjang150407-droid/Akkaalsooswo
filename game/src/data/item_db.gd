class_name ItemDB
extends RefCounted
## 아이템 데이터베이스. src/data/items.json 을 읽는다.

const DEFAULT_PATH := "res://src/data/items.json"

static var _items: Dictionary = {}


static func load_db(path: String = DEFAULT_PATH) -> void:
	_items.clear()
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY or not data.has("items"):
		push_error("ItemDB: %s 를 읽지 못했다" % path)
		return
	for item: Dictionary in data["items"]:
		_items[item["id"]] = item


static func is_loaded() -> bool:
	return not _items.is_empty()


static func has_item(id: String) -> bool:
	return _items.has(id)


static func get_item(id: String) -> Dictionary:
	return _items.get(id, {})


static func display_name(id: String) -> String:
	return str(get_item(id).get("name", id))


static func max_stack(id: String) -> int:
	return int(get_item(id).get("stack", 1))


static func item_type(id: String) -> String:
	return str(get_item(id).get("type", "material"))


static func all_ids() -> Array:
	return _items.keys()
