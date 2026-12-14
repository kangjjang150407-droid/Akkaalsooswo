class_name UpdateChecker
extends Node
## 업데이트 알림: 시작할 때 저장소의 apk/version.json 을 읽어,
## 지금 게임보다 새 버전이 있으면 신호를 보낸다. 링크는 기기에 맞는 것을 고른다
## (Windows → PC 다운로드, 안드로이드 → 모바일 APK, x86_64 안드로이드 → x86_64 APK).
## 새 버전을 낼 때: VERSION, export_presets.cfg 의 version/code, apk/version.json 을 같은 숫자로 올린다.
## 튜토리얼(src/ui/tutorial.gd)에도 since 가 새 VERSION 인 페이지를 추가한다 (테스트가 검사).

signal update_available(version_name: String, url: String)

const VERSION := 29
const VERSION_NAME := "0.9.19-prototype"
const VERSION_URL := "https://raw.githubusercontent.com/kangjjang150407-droid/Akkaalsooswo/claude/peaceful-hypatia-610f4i/apk/version.json"

var _http: HTTPRequest


func _ready() -> void:
	# 편집기·테스트 실행에서는 인터넷에 접속하지 않는다
	if OS.has_feature("editor"):
		return
	_http = HTTPRequest.new()
	_http.timeout = 10.0
	add_child(_http)
	_http.request_completed.connect(_on_completed)
	if _http.request(VERSION_URL) != OK:
		_http.queue_free()


func _on_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		return  # 오프라인 등: 조용히 넘어간다
	handle_response(body.get_string_from_utf8())


## version.json 내용을 받아 새 버전이면 update_available 을 보낸다. 보냈으면 true.
func handle_response(text: String, platform := "") -> bool:
	# 와이파이 로그인 화면 같은 잘못된 응답도 오류 로그 없이 넘긴다
	var j := JSON.new()
	if j.parse(text) != OK:
		return false
	var data: Variant = j.data
	if not data is Dictionary:
		return false
	if int(data.get("version", 0)) <= VERSION:
		return false
	var url := pick_url(data, platform if platform != "" else platform_key())
	if url == "":
		return false
	update_available.emit(str(data.get("name", "")), url)
	return true


## 오류 로그 없이 JSON 을 읽는다 (깨진 저장 파일·잘못된 응답이면 null).
static func parse_json(text: String) -> Variant:
	var j := JSON.new()
	return j.data if j.parse(text) == OK else null


static func pick_url(data: Dictionary, key: String) -> String:
	if key == "android_x86_64" and not data.has(key):
		key = "android"
	return str(data.get(key, ""))


static func platform_key() -> String:
	if OS.has_feature("android"):
		return "android_x86_64" if OS.has_feature("x86_64") else "android"
	if OS.has_feature("windows"):
		return "windows"
	return ""
