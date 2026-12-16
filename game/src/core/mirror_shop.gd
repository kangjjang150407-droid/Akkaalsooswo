class_name MirrorShop
extends RefCounted
## 거울 상점: 광기로 인격을 산다 (사용자 지정: 안 대신 광기). (사용자 지정 — 아직 게임에 연결하지 않음)
## 판매 목록·가격·한 번 사면 3장(덱 최대치)을 얻는 규칙은 게임 오리지널.
##  - 판매: 인격 카드 전부. 단 '아직 넣지 마'로 묶인 챕터(_hold)는 팔지 않는다
##  - 가격: 얻는 스테이지가 뒤일수록 비싸다
##  - 이미 가진 인격은 '보유'로 표시하고 다시 팔지 않는다

const PRICE_BY_CHAPTER := {"1": 300, "2": 400, "3": 500, "4": 600, "library1": 500, "mirror_4": 700}
const PRICE_DEFAULT := 500


## 상점에 나오는 인격 목록 (보유 여부와 무관, 순서는 Cards.IDENTITY_ORDER).
## shop_after 가 있는 인격 (예: 장미스패너 공방 대표 로쟈 — 스테이지 4 클리어 후) 은 그 큰 스테이지를 깬 뒤에만 나온다.
static func catalog(cleared_v: Variant = null) -> Array:
	var cleared: Array = Checkpoint.cleared if cleared_v == null else cleared_v
	return Cards.IDENTITY_ORDER.filter(func(id: String) -> bool:
		var d := Cards.get_def(id)
		if str(d["chapter"]).ends_with("_hold"):
			return false
		return not d.has("shop_after") or cleared.has(str(d["shop_after"])))


static func price_of(id: String) -> int:
	return int(PRICE_BY_CHAPTER.get(str(Cards.get_def(id).get("chapter", "")), PRICE_DEFAULT))


static func owns(inv: Inventory, id: String) -> bool:
	return int(inv.cards_owned.get(id, 0)) > 0


## 살 수 없으면 이유, 살 수 있으면 "".
static func check(inv: Inventory, id: String) -> String:
	if not catalog().has(id):
		if Cards.get_def(id).has("shop_after") and not Checkpoint.cleared.has(str(Cards.get_def(id)["shop_after"])):
			return "스테이지 %s 를 깬 뒤에 살 수 있습니다." % str(Cards.get_def(id)["shop_after"])
		return "팔지 않는 인격입니다."
	if owns(inv, id):
		return "이미 가진 인격입니다."
	if inv.count_of("ahn") < price_of(id):
		return "광기가 모자랍니다. (%d / %d)" % [inv.count_of("ahn"), price_of(id)]
	return ""


## 사기. 성공하면 "", 실패하면 이유.
static func buy(inv: Inventory, id: String) -> String:
	var err := check(inv, id)
	if err != "":
		return err
	inv.remove("ahn", price_of(id))
	inv.cards_owned[id] = Cards.COPY_MAX
	return ""
