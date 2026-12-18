class_name MirrorShop
extends RefCounted
## 거울 상점: 광기로 인격 카드·E.G.O 를 산다 (사용자 지정). 아직 게임에 연결하지 않음 (여는 곳 없음).
## 사용자 지정 가격: 3성 카드 1300 광기, 2성 카드 650 광기, E.G.O (기본 E.G.O 제외) 1300 광기.
##   3성: 쥐는 자 파우스트, 쥐어들 자 싱클레어, G사 그레고르, 콩콩이파 보스 홍루, 장미스패너 공방 대표 로쟈,
##        N사 큰 망치 뫼르소, 료.고.파. 주방장 료슈, 로보토미 E.G.O::여우비 히스클리프 / 2성: 기본 수감자를 뺀 나머지 인격 카드
## 게임 오리지널: 카드는 한 번 사면 3장(덱 최대치), 이미 가진 것은 '보유'로 표시하고 다시 팔지 않음,
##   '아직 넣지 마'로 묶인 카드(_hold)는 팔지 않음.

const PRICE_3STAR := 1300
const PRICE_2STAR := 650
const PRICE_EGO := 1300
const THREE_STAR := ["id_fa_grip", "id_si_grip", "id_gr_gcorp", "id_hl_kkk", "id_ro_rose", "id_me_gross", "id_ry_chef", "id_hc_sunshower", "id_ys_camellia", "id_dq_w", "id_is_reindeer", "id_is_rio", "id_ys_w", "id_fa_seven", "id_hl_kcorp", "id_hl_dieci"]


static func stars_of(id: String) -> int:
	return 3 if THREE_STAR.has(id) else 2


## 상점에 나오는 인격 목록 (보유 여부와 무관, 순서는 Cards.IDENTITY_ORDER).
## shop_after 가 있는 인격 (예: 장미스패너 공방 대표 로쟈 — 스테이지 4 클리어 후) 은 그 큰 스테이지를 깬 뒤에만 나온다.
static func catalog(cleared_v: Variant = null) -> Array:
	var cleared: Array = Checkpoint.cleared if cleared_v == null else cleared_v
	return Cards.IDENTITY_ORDER.filter(func(id: String) -> bool:
		var d := Cards.get_def(id)
		if str(d["chapter"]).ends_with("_hold"):
			return false
		return not d.has("shop_after") or cleared.has(str(d["shop_after"])))


## 상점에 나오는 E.G.O (처음부터 가지는 기본 E.G.O 제외, Ego.SLOTS 순서)
static func ego_catalog() -> Array:
	var base := Ego.starter_owned()
	return Ego.SLOTS.filter(func(id: String) -> bool: return not base.has(id))


static func price_of(id: String) -> int:
	if Cards.is_identity(id):
		return PRICE_3STAR if stars_of(id) == 3 else PRICE_2STAR
	return PRICE_EGO


static func owns(inv: Inventory, id: String) -> bool:
	if Cards.is_identity(id):
		return int(inv.cards_owned.get(id, 0)) > 0
	return inv.owns_ego(id)


## 살 수 없으면 이유, 살 수 있으면 "".
static func check(inv: Inventory, id: String) -> String:
	if Cards.is_identity(id):
		if not catalog().has(id):
			if Cards.get_def(id).has("shop_after") and not Checkpoint.cleared.has(str(Cards.get_def(id)["shop_after"])):
				return "스테이지 %s 를 깬 뒤에 살 수 있습니다." % str(Cards.get_def(id)["shop_after"])
			return "팔지 않는 인격입니다."
		if owns(inv, id):
			return "이미 가진 인격입니다."
	else:
		if not ego_catalog().has(id):
			return "팔지 않는 E.G.O 입니다."
		if owns(inv, id):
			return "이미 가진 E.G.O 입니다."
	if inv.count_of("ahn") < price_of(id):
		return "광기가 모자랍니다. (%d / %d)" % [inv.count_of("ahn"), price_of(id)]
	return ""


## 사기 (인격 카드 또는 E.G.O). 성공하면 "", 실패하면 이유.
static func buy(inv: Inventory, id: String) -> String:
	var err := check(inv, id)
	if err != "":
		return err
	inv.remove("ahn", price_of(id))
	if Cards.is_identity(id):
		inv.cards_owned[id] = Cards.COPY_MAX
	else:
		inv.grant_ego(id)
	return ""
