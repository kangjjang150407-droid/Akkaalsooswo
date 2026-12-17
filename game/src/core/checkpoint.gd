class_name Checkpoint
extends RefCounted
## 체크포인트: 스테이지를 시작할 때마다 그 스테이지 번호와 가방(시작 시점)을 저장한다.
## 쓰러지거나 앱을 껐다 켜도 마지막 체크포인트 스테이지부터 다시 시작한다. 체력은 가득 찬 상태로 시작.
## 저장 위치: user://checkpoint.json

const PATH := "user://checkpoint.json"

static var stage_index := -1
static var inventory_data: Dictionary = {}
## 지금까지 깬 큰 스테이지 번호 (예: "1" = 스테이지 1). 하나마다 단테 최대 체력 +50 (사용자 지정). 다시 깨도 한 번만.
static var cleared: Array = []
## 모든 컨텐츠에서 종말 달력을 처치한 총합 (불타는 운명 획득 조건 40). 처음부터 다시 해도 지워지지 않는다.
const RECORD_PATH := "user://records.json"
static var doom_kills := 0
static var _records_loaded := false


static func has() -> bool:
	return stage_index >= 0


static func save(index: int, inventory: Inventory) -> void:
	stage_index = index
	inventory_data = inventory.to_dict()
	_write()


static func _write() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"version": 2, "stage_index": stage_index, "inventory": inventory_data, "cleared": cleared}))


## 큰 스테이지를 깼다고 기록한다. 처음 깬 것이면 true (최대 체력을 올린다).
static func mark_cleared(chapter: String) -> bool:
	if cleared.has(chapter):
		return false
	cleared.append(chapter)
	if stage_index >= 0:
		_write()
	return true


## 파일에서 읽는다. 없거나 깨졌으면 체크포인트 없음.
static func load_file() -> bool:
	stage_index = -1
	inventory_data = {}
	cleared = []
	if not FileAccess.file_exists(PATH):
		return false
	var data: Variant = UpdateChecker.parse_json(FileAccess.get_file_as_string(PATH))
	if typeof(data) != TYPE_DICTIONARY or not (data as Dictionary).has("stage_index"):
		return false
	stage_index = int(data["stage_index"])
	inventory_data = data.get("inventory", {})
	if (data as Dictionary).has("cleared"):
		cleared = (data["cleared"] as Array).map(func(x: Variant) -> String: return str(x))
	else:  # 이전 버전 저장: 체크포인트가 있는 큰 스테이지보다 앞의 큰 스테이지는 깬 것으로 본다
		var stages: Array = preload("res://src/core/main.gd").STAGES
		var here := str(stages[clampi(stage_index, 0, stages.size() - 1)]["id"]).get_slice("-", 0)
		for i in mini(stage_index, stages.size()):
			var ch := str(stages[i]["id"]).get_slice("-", 0)
			if ch != here and not cleared.has(ch):
				cleared.append(ch)
	return true


static func clear() -> void:
	stage_index = -1
	inventory_data = {}
	cleared = []
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))


## 기록 파일(처치 총합)을 읽는다. 한 번만.
static func load_records() -> void:
	if _records_loaded:
		return
	_records_loaded = true
	doom_kills = 0
	if not FileAccess.file_exists(RECORD_PATH):
		return
	var data: Variant = UpdateChecker.parse_json(FileAccess.get_file_as_string(RECORD_PATH))
	if typeof(data) == TYPE_DICTIONARY:
		doom_kills = int((data as Dictionary).get("doom_kills", 0))


## 종말 달력 처치 +1 하고 저장. 새 총합을 돌려준다.
static func add_doom_kill() -> int:
	load_records()
	doom_kills += 1
	var f := FileAccess.open(RECORD_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"doom_kills": doom_kills}))
	return doom_kills
