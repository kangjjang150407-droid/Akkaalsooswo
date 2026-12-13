class_name Checkpoint
extends RefCounted
## 체크포인트: 스테이지를 시작할 때마다 그 스테이지 번호와 가방(시작 시점)을 저장한다.
## 쓰러지거나 앱을 껐다 켜도 마지막 체크포인트 스테이지부터 다시 시작한다. 체력은 가득 찬 상태로 시작.
## 저장 위치: user://checkpoint.json

const PATH := "user://checkpoint.json"

static var stage_index := -1
static var inventory_data: Dictionary = {}


static func has() -> bool:
	return stage_index >= 0


static func save(index: int, inventory: Inventory) -> void:
	stage_index = index
	inventory_data = inventory.to_dict()
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"version": 1, "stage_index": index, "inventory": inventory_data}))


## 파일에서 읽는다. 없거나 깨졌으면 체크포인트 없음.
static func load_file() -> bool:
	stage_index = -1
	inventory_data = {}
	if not FileAccess.file_exists(PATH):
		return false
	var data: Variant = UpdateChecker.parse_json(FileAccess.get_file_as_string(PATH))
	if typeof(data) != TYPE_DICTIONARY or not (data as Dictionary).has("stage_index"):
		return false
	stage_index = int(data["stage_index"])
	inventory_data = data.get("inventory", {})
	return true


static func clear() -> void:
	stage_index = -1
	inventory_data = {}
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
