class_name InputSetup
extends RefCounted
## 키보드 입력 액션 등록 (PC 테스트용). 모바일은 HUD의 터치 조작을 사용한다.

const BINDINGS := {
	"move_left": [KEY_A, KEY_LEFT],
	"move_right": [KEY_D, KEY_RIGHT],
	"move_up": [KEY_W, KEY_UP],
	"move_down": [KEY_S, KEY_DOWN],
	"attack": [KEY_J, KEY_SPACE],
	"dodge": [KEY_K, KEY_SHIFT],
	"ego_1": [KEY_E, KEY_L],
	"ego_2": [KEY_R, KEY_U],
	"ego_3": [KEY_T, KEY_O],
	"ego_4": [KEY_F, KEY_SEMICOLON],
	"rewind": [KEY_Q, KEY_P],
	"card_1": [KEY_Z],
	"card_2": [KEY_X],
	"card_3": [KEY_C],
	"inventory": [KEY_I, KEY_TAB],
	"quickslot_1": [KEY_1],
	"quickslot_2": [KEY_2],
	"quickslot_3": [KEY_3],
	"quickslot_4": [KEY_4],
}


static func ensure() -> void:
	for action: String in BINDINGS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in BINDINGS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
