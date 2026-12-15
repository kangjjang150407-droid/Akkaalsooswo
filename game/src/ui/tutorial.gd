class_name Tutorial
extends RefCounted
## 파우스트가 설명하는 튜토리얼 페이지 (대사·구성 모두 게임 오리지널).
## 페이지마다 since = 그 기능이 들어간 버전 코드(UpdateChecker.VERSION).
## 처음 실행: 전부 보여 준다. 업데이트 뒤: 마지막으로 본 버전보다 새 페이지만 보여 준다.
## 규칙: 버전을 올릴 때마다 since == 새 VERSION 인 페이지를 꼭 하나 이상 추가한다 (테스트가 검사).

const SAVE_PATH := "user://tutorial.json"

static var auto_open := true  ## 테스트·스크린샷 스크립트는 false 로 둔다

const PAGES := [
	{"since": 1, "title": "조작", "text": "이동: 화면 왼쪽을 끌기 (W A S D)\n공격: 공격 버튼 (J / 스페이스) — 수감자가 대신 싸웁니다\n회피: 회피 버튼 (K / Shift) — 그 순간 피해를 받지 않습니다"},
	{"since": 9, "title": "카드와 E.G.O", "text": "카드 (Z X C): 빛을 써서 씁니다. 덱은 버스의 도상구축 책상에서 짭니다.\nE.G.O (E R T): 가방의 E.G.O 탭에서 3개까지 장착합니다."},
	{"since": 7, "title": "가방과 제작", "text": "가방 (I / Tab)에서 장비를 장착하고, 퀵슬롯 (1~4)에 회복 물품을 넣습니다.\n버스의 제작대에서 재료로 장비를 만들고 강화합니다."},
	{"since": 16, "title": "상태 효과", "text": "화상·출혈·파열·침잠·진동은 머리 위 숫자만큼 해를 끼칩니다.\n오래 두면 손해입니다. 더 쌓이지 않게 피하십시오."},
	{"since": 16, "title": "흐트러짐과 시계", "text": "노란 흐트러짐 막대가 차면 잠시 움직일 수 없습니다. 보스도 마찬가지입니다.\n시계 되감기 (Q / P): 5초 전으로 돌아갑니다. 횟수가 정해져 있습니다."},
	{"since": 29, "title": "버스와 성장", "text": "스테이지를 마치면 버스 메피스토펠레스가 옵니다. 체력이 회복되고 체크포인트가 저장됩니다.\n큰 스테이지를 깨면 최대 체력 +50, 인격 카드·E.G.O를 얻습니다."},
	{"since": 7, "title": "거울 던전", "text": "카론에게 '거울 던전'을 고르면 따로 도는 던전에 들어갑니다.\n이기면 E.G.O 기프트를 얻고, 도서관에서 쓰러지면 노란 빛 조각이 되어 흩어지고, 버스로 돌아옵니다."},
	{"since": 28, "title": "스테이지 3 주의", "text": "N사의 공격은 출혈을 쌓고, 출혈이 많을수록 더 아프게 맞습니다.\n크로머의 '섭취'는 즉사입니다 — 회피하십시오. 이단 심문관은 맞은 기술을 따라 해 반격합니다."},
	{"since": 14, "title": "설정", "text": "기기가 버거우면 일시정지 → 그래픽 '낮음'.\n이 안내는 일시정지 → '튜토리얼'에서 다시 볼 수 있습니다."},
	{"since": 35, "title": "안내 정리", "text": "안내를 짧게 줄였습니다. 필요한 것만 남겼습니다. 파우스트는 그쪽이 낫다고 판단했습니다."},
	{"since": 36, "title": "발작 경고 · 출혈", "text": "게임을 켤 때 광과민성 발작 경고가 먼저 나옵니다. 섬광이 많으니 몸이 이상하면 바로 멈추십시오.\n단테의 출혈은 이제 99까지 쌓입니다. 오래 맞으면 그만큼 위험합니다."},
	{"since": 37, "title": "도서관", "text": "도서관은 스테이지와 따로입니다. 버스에서 카론에게 '도서관'을 고르면 도서관 창이 열립니다.\n첫 층은 기술과학의 층. 요리사 피에르와 잭이 기다립니다. 도서관에서 쓰러지면 노란 빛 조각이 되어 흩어지고, 버스로 돌아옵니다."},
	{"since": 38, "title": "도서관의 소리", "text": "도서관에서 누군가 쓰러지면 책 펼치는 소리가 납니다."},
]


## seen_version 이후에 추가된 페이지들. seen_version <= 0 이면 전부.
static func pages_since(seen_version: int) -> Array:
	var out: Array = []
	for p: Dictionary in PAGES:
		if seen_version <= 0 or int(p["since"]) > seen_version:
			out.append(p)
	return out


static func latest_since() -> int:
	var m := 0
	for p: Dictionary in PAGES:
		m = maxi(m, int(p["since"]))
	return m


static func load_seen() -> int:
	if not FileAccess.file_exists(SAVE_PATH):
		return 0
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var d: Variant = UpdateChecker.parse_json(f.get_as_text()) if f else null
	return int((d as Dictionary).get("seen", 0)) if d is Dictionary else 0


static func save_seen(v: int) -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"seen": v}))


## 이번 실행에서 보여 줄 페이지 (없으면 빈 배열).
static func pending() -> Array:
	return pages_since(load_seen())
