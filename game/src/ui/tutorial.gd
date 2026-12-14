class_name Tutorial
extends RefCounted
## 파우스트가 설명하는 튜토리얼 페이지 (대사·구성 모두 게임 오리지널).
## 페이지마다 since = 그 기능이 들어간 버전 코드(UpdateChecker.VERSION).
## 처음 실행: 전부 보여 준다. 업데이트 뒤: 마지막으로 본 버전보다 새 페이지만 보여 준다.
## 규칙: 버전을 올릴 때마다 since == 새 VERSION 인 페이지를 꼭 하나 이상 추가한다 (테스트가 검사).

const SAVE_PATH := "user://tutorial.json"

static var auto_open := true  ## 테스트·스크린샷 스크립트는 false 로 둔다

const PAGES := [
	{"since": 1, "title": "인사", "text": "관리자 단테. 파우스트는 이번 안내를 맡았습니다.\n이 도시에서 살아남는 법을 순서대로 알려 드리겠습니다. 모두 기억하실 필요는 없습니다. 파우스트가 기억하니까요."},
	{"since": 1, "title": "이동", "text": "화면 왼쪽 아무 곳이나 눌러 끌면 조이스틱이 생깁니다.\n키보드라면 W A S D 또는 방향키입니다."},
	{"since": 1, "title": "공격", "text": "오른쪽 아래 공격 버튼(J / 스페이스)을 누르면 단테가 수감자를 불러 대신 싸웁니다.\n누를 때마다 다른 수감자가 나옵니다. 단테 혼자서는… 싸우지 않는 편이 낫습니다."},
	{"since": 1, "title": "회피", "text": "회피(K / Shift)는 짧게 미끄러지며 그 순간 피해를 받지 않습니다.\n적의 공격이 번쩍일 때 쓰는 것이 효율적입니다."},
	{"since": 1, "title": "가방과 퀵슬롯", "text": "가방(I / Tab)에서 주운 물건을 보고 장비를 장착합니다.\n아래쪽 퀵슬롯(1~4)에 회복 물품을 넣어 두면 전투 중에도 바로 씁니다."},
	{"since": 1, "title": "메피스토펠레스", "text": "스테이지를 마치면 버스 메피스토펠레스로 돌아옵니다. 여기서 체력이 회복되고 체크포인트가 저장됩니다.\n베르길리우스는 다음 목적지를, 카론에게 말을 걸면 출발합니다."},
	{"since": 4, "title": "상태이상", "text": "적은 화상·출혈·파열을 남깁니다. 머리 위 아이콘과 숫자로 남은 양을 확인하십시오.\n오래 두면 손해입니다. 회피로 더 쌓이지 않게 하는 것이 최선입니다."},
	{"since": 7, "title": "제작대", "text": "버스 안 제작대에서 모은 재료로 장비를 만들고 강화합니다.\n만든 장비는 가방에서 '장착'해야 효과가 납니다."},
	{"since": 7, "title": "거울 던전", "text": "카론에게 '거울 던전'을 고르면 따로 도는 던전에 들어갑니다.\n방마다 길을 고르고, 이기면 E.G.O 기프트를 얻습니다. 쓰러져도 버스로 돌아올 뿐입니다."},
	{"since": 7, "title": "흐트러짐", "text": "보스 아래 흐트러짐 막대가 다 차면 잠시 무너집니다.\n그동안 받는 피해가 커지니, 아껴 둔 E.G.O를 쓰기에 좋은 때입니다."},
	{"since": 8, "title": "E.G.O 오감도", "text": "이상의 E.G.O 오감도(E / L): 주변 적에게 둔화·약화·취약을 겁니다.\n직접 피해는 없습니다. 다른 E.G.O보다 먼저 쓰는 것을 파우스트는 권합니다."},
	{"since": 9, "title": "도상구축", "text": "버스의 도상구축 책상에서 카드 덱(20~30장)을 짭니다.\n전투 중 오른쪽 카드 세 장(Z X C)은 빛을 써서 씁니다. 빛은 시간이 지나거나 적을 맞히면 찹니다."},
	{"since": 9, "title": "그래픽 설정", "text": "기기가 버거워하면 일시정지 → '그래픽'을 낮음으로 바꾸십시오.\n조명과 파티클이 꺼지고 프레임이 안정됩니다."},
	{"since": 11, "title": "E.G.O 표상 방출기", "text": "파우스트의 E.G.O 표상 방출기(R / U): 주변 전체를 휩쓰는 광역 공격입니다.\n가까이 붙은 적일수록 더 아픕니다. …파우스트가 만든 것이니 당연합니다."},
	{"since": 12, "title": "E.G.O 라 샹그레 데 산초", "text": "돈키호테의 E.G.O 산초(T / O): 앞의 적 하나를 강하게 꿰뚫고, 준 피해의 절반만큼 체력을 회복합니다.\n체력이 낮을 때 보스에게 쓰면 효율적입니다."},
	{"since": 13, "title": "시계 되감기", "text": "단테의 시계 되감기(Q / P): 5초 전의 체력과 상태로 돌아가고 잠시 무적이 됩니다.\n횟수가 정해져 있습니다. 버튼 왼쪽 위 숫자를 확인하십시오."},
	{"since": 14, "title": "튜토리얼", "text": "이 안내는 업데이트마다 새 내용만 다시 보여 드립니다.\n전부 다시 보고 싶다면 일시정지 → '튜토리얼'을 누르십시오. 파우스트는 몇 번이든 설명합니다."},
	{"since": 15, "title": "파우스트의 모습", "text": "파우스트의 초상은 몇 번 바뀌었습니다.\n관리자 단테가 처음 모습이 낫다고 하셔서, 그 모습으로 돌아왔습니다. 파우스트는 그렇게 될 줄 알았습니다."},
	{"since": 16, "title": "인격 카드", "text": "스테이지 1을 클리어하면 그레고르·오티스·파우스트의, 스테이지 2를 클리어하면 홍루·싱클레어의 인격 카드를 얻습니다.\n손패에 ★가 붙은 카드입니다. 수감자가 그 인격의 옷차림으로 나와 특별한 효과를 냅니다."},
	{"since": 16, "title": "적의 출혈·파열·정신력", "text": "인격 카드는 적에게 출혈(공격할 때 피해)과 파열(맞을 때 추가 피해)을 남깁니다. 적 머리 위 숫자가 위력입니다.\n적도 맞을 때마다 정신력이 2씩 내려갑니다. 정신력이 낮은 적은 피냐타 파티의 크리티컬에 약합니다."},
	{"since": 16, "title": "단테의 흐트러짐", "text": "정신력 막대 아래 노란 막대가 흐트러짐입니다. 받은 피해만큼 차고, 가득 차면 2초 동안 움직일 수 없으며 받는 피해가 커집니다.\n시간이 지나면 조금씩 줄고, 싱클레어의 피냐타 파티로 회복할 수 있습니다."},
	{"since": 17, "title": "새 옷차림", "text": "인격 카드로 나오는 수감자들이 그 인격의 옷차림과 무기로 새로 그려졌습니다.\n홍루는 단검, 싱클레어는 마라카스, 그레고르는 벌레 팔, 파우스트는 붉은 칼을 듭니다. 오티스는… 호령합니다. 파우스트의 초상도 픽셀 그림으로 돌아왔습니다."},
	{"since": 18, "title": "E.G.O 삼라염상", "text": "료슈의 E.G.O 삼라염상(F / ;): 가장 가까운 적 하나를 불꽃으로 베어 큰 피해를 주고 화상을 남깁니다.\n화상은 1초마다 타오릅니다. 체력이 많은 적에게 먼저 걸어 두는 것이 효율적입니다."},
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
