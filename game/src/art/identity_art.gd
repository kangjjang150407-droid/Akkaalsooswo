class_name IdentityArt
extends RefCounted
## 인격 카드용 수감자 픽셀 그림 (임시 픽셀 아트, 절차적으로 새로 그림).
## 사용자가 준 인격 일러스트를 참고해 옷차림·무기를 맞췄다. 원본 이미지는 게임에 넣지 않는다.
##   콩콩이파 두목 홍루: 높게 묶은 긴 검보라 머리, 눈웃음, 뺨의 핏자국, 하늘색 하와이안 셔츠(흰 백합·붉은 꽃·잎·물결 원),
##     반소매 아래 가시 문신 팔, 검은 바지 / 무기: 거꾸로 쥔 단검, 흩날리는 트럼프 카드
##   마리아치 보스 싱클레어: 붉은 끈 무늬의 큰 밀짚 솜브레로, 짧은 금발, 검은 긴소매 셔츠(주름), 브로치 달린 붉은 스카프,
##     짙은 녹색 바지 / 무기: 붉은 바탕에 노란 지그재그 마라카스 두 개
##   G사 일등대리 그레고르: 헝클어진 갈색 머리, 얼굴의 붕대·피, 짙은 남색 G사 제복과 가죽 끈, 끈 묶은 장화,
##     등의 반투명 날개 두 장(붉은 시맥) / 무기: 오른팔 자리의 거대한 낫 모양 벌레 팔(피에 젖은 적갈색)
##   G사 부장 오티스: 짙은 갈색 단발, 머리 위 나뭇가지 뿔, 가슴 주머니 달린 보랏빛 회색 군복, 사각 은색 버클 벨트,
##     어깨에 걸친 긴 코트, 붕대 감은 팔 / 무기 없음: 손을 들어 호령한다
##   쥐어들 자 싱클레어: 헝클어진 금발, 얼굴의 피, 피 묻은 흰 긴 코트(검은 안감), 붉은 밀랍 봉인과 늘어진 부적 띠,
##     검은 바지와 갈색 장화 / 무기: 끝에 창날이 달린 긴 자루의 검은 도끼창(초승달 도끼날, 피 묻음)
##   쥐는 자 파우스트: 흰 단발에 금빛 가닥, 피 범벅 얼굴, 금빛 망치 문장의 흰 가슴판, 노란 꼰 끈 허리띠, 판금 팔·다리,
##     바닥까지 끌리는 검은 망토, 붉은 봉인과 부적 띠 / 무기: 피 묻은 가늘고 긴 검
##   료.고.파. 주방장 료슈: 검은 단발, 붉은 눈, 얼굴의 피, 피 범벅 흰 이중 단추 요리사 옷(가슴 주머니·갈색 소매 테),
##     한쪽이 검은 흰 바지, 흰 신발, 등에 붕대 감은 대태도 / 무기: 피 묻은 셰프 나이프
##   료.고.파. 조수 그레고르: 헝클어진 갈색 머리, 안경, 담배, 수염 자국, 흰 터틀넥, 멜빵 달린 갈색 가죽 앞치마(바느질·주머니),
##     두꺼운 가죽 장갑, 검은 바지와 장화 / 무기: 피 묻은 큰 클리버
##   N사 중간망치 돈키호테: 헝클어진 금발(주황 얼룩), 호박색 눈, 웃는 입, 얼굴의 피, 창살 달린 투구 깃(턱 아래),
##     회갈색 판금 갑옷과 흰 망치·못 문장, 붉은 밀랍 봉인과 늘어진 흰 부적 띠, 검붉은 망토 안감, 판금 장화
##     / 무기: 어깨에 멘 긴 자루의 큰 망치(검붉은 상자 모양 머리, 쇠 띠, 피 묻음)
##   N사 큰 망치 뫼르소: 짧은 검은 머리에 이마를 덮은 은빛 투구 조각, 흉터 진 얼굴 오른쪽 아래의 초록빛 방독 마스크,
##     목을 감은 붉은 사슬 목도리, 은빛 판금 갑옷(팔짱 낀 건틀릿), 붉은 봉인·부적 띠, 바닥까지 퍼지는 검붉은 큰 망토
##     / 무기: 붉은 천을 감은 거대한 못 (서 있을 땐 끝을 바닥에 박아 세우고 못대가리를 짚는다, 공격 땐 창처럼 내지른다)
##   N사 작은 망치 히스클리프: 끝이 붉은 헝클어진 갈색 머리, 찡그린 얼굴, 흰 누빔 옷과 사슬 무늬 소매, 망치·못 문장의
##     흰 가슴판, 붉은 봉인과 부적 띠 하나, 피 묻은 흰 바지, 검은 장화 / 무기: 어깨에 멘 작은 망치(상자 머리, 쇠 띠), 왼손의 못
##   N사 중간 망치 로쟈: 허리까지 오는 붉은 기 도는 갈색 긴 머리, 졸린 푸른 눈, 목을 감은 누빔 천,
##     어깨·등에 못이 박힌 검회색 판금, 사슬 무늬 소매·다리, 무릎 보호대, 붉은 봉인과 부적 띠, 갈색 장화
##     / 무기: 오른손에 낮게 든 기계식 망치(길쭉한 상자 머리, 앞쪽 집게 모양 돌기, 피 묻음)
##   로보토미 E.G.O::여우비 히스클리프: 고깔 달린 해진 갈색 우비(밑단이 찢어짐), 그 아래 헝클어진 갈색 머리, 찡그린 얼굴,
##     왼뺨의 붉은 상처, 검은 셔츠와 흰 넥타이, 갈색 장화, 등 뒤에 펼친 찢어진 우산(검은 살, 청록·올리브 얼룩, 구멍)
##     / 무기: 창처럼 쥔 접은 우산(은빛·청록·올리브 얼룩, 검은 끝)
##   장미스패너 공방 대표 로쟈: 허리 아래까지 오는 밝은 갈색 웨이브 머리, 졸린 푸른 눈과 홍조, 연보라 셔츠와 가죽 끈,
##     어깨에 걸친 와인색 코트(분홍 안감, 장미 문양), 검붉은 바지와 검은 구두, 왼손의 휴대전화
##     / 무기: 갈색 천을 감은 긴 자루 끝의 U자 집게 스패너 (바깥쪽 톱니, 초록 빛)
##   개화 E.G.O::동백 이상: 한쪽 눈을 가린 검은 단발, 호박색 눈, 머리 오른쪽에 핀 노란 꽃송이,
##     흰 저고리와 긴 옷고름, 회색 두루마기, 흰 바지와 흰 행전·짚신 / 등 뒤로 날개처럼 뻗은 검은 나뭇가지(노란 꽃·금실),
##     오른손에 든 꽃가지, 왼손의 금빛 물건
##   장미스패너 공방 해결사 뫼르소: 뒤로 넘긴 검은 머리, 무표정, 검은 터틀넥, 분홍 테두리의 와인색 가죽 재킷과
##     갈색 끈, 와인색 바지, 흰 끈 운동화, 검은 장갑 / 무기: 긴 자루 끝의 큰 기계 망치(검은 상자 머리, 톱니 둘, 리벳), 붉은 손잡이, 늘어진 전선
##   남부 시 협회 5과 부장 돈키호테: 단발 금발, 호박색 눈, 붉은 줄무늬가 든 검은 전투복(짧은 소매 덧옷, 가죽 끈·버클 허리띠),
##     검은 바지, 갈색 끈 장화 / 무기: 붉은 무늬 검은 칼집의 긴 칼 (공격 땐 뽑아 찌른다)
##   살아남은 로보토미 직원 파우스트: 어깨 길이 은발, 뺨의 반창고, 붉은 테두리 남색 재킷(높은 깃·밝은 회색 앞판),
##     하늘색 벨트, 붉은 신발, 한 손은 주머니 / 무기: 붉게 빛나는 가는 칼

const POSES := ["ready", "strike", "follow", "idle"]
## 수감자 기본 몸놀림과 다른 인격 (큰 망치는 휘두른다)
const MOTION := {"id_dq_mittel": "swing", "id_hc_sunshower": "thrust", "id_ro_rose": "thrust", "id_ys_camellia": "swing", "id_me_rose": "swing", "id_dq_south": "thrust", "id_dq_w": "swing", "id_is_lccb": "thrust", "id_ro_lccb": "swing", "id_is_slosh": "swing", "id_is_reindeer": "thrust", "id_is_south": "thrust", "id_is_rio": "thrust", "id_ys_seven": "swing", "id_ys_w": "swing", "id_fa_w": "swing", "id_fa_seven": "thrust", "id_fa_zwei": "swing", "id_hl_kcorp": "swing", "id_hl_kurokumo": "swing", "id_hl_liu": "thrust", "id_hl_w": "thrust", "id_hl_dieci": "swing"}
## 수감자 기본 캔버스보다 넓게 그리는 인격 (긴 무기). 몸통 중심은 캔버스 가운데.
const CANVAS := {"id_me_gross": Vector2i(88, 48), "id_hc_sunshower": Vector2i(88, 58), "id_ro_rose": Vector2i(88, 62), "id_ys_camellia": Vector2i(96, 70), "id_me_rose": Vector2i(96, 66), "id_dq_south": Vector2i(88, 52), "id_dq_w": Vector2i(92, 56), "id_is_lccb": Vector2i(88, 60), "id_ro_lccb": Vector2i(92, 60), "id_is_slosh": Vector2i(96, 64), "id_is_reindeer": Vector2i(96, 66), "id_is_south": Vector2i(96, 60), "id_is_rio": Vector2i(88, 60), "id_ys_seven": Vector2i(96, 60), "id_ys_w": Vector2i(92, 60), "id_fa_w": Vector2i(96, 62), "id_fa_seven": Vector2i(96, 60), "id_fa_zwei": Vector2i(100, 64), "id_hl_kcorp": Vector2i(100, 64), "id_hl_kurokumo": Vector2i(100, 64), "id_hl_liu": Vector2i(88, 60), "id_hl_w": Vector2i(104, 64), "id_hl_dieci": Vector2i(92, 62)}


static func canvas_size(id: String) -> Vector2i:
	if CANVAS.has(id):
		return CANVAS[id]
	return SinnerArt.canvas_size(str(Cards.get_def(id).get("sinner", "yi_sang")))

static var _cache := {}


static func _px(img: Image, x: int, y: int, c: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		if c.a >= 1.0:
			img.set_pixel(x, y, c)
		else:
			img.set_pixel(x, y, img.get_pixel(x, y).blend(c))


static func _r(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for j in h:
		for i in w:
			_px(img, x + i, y + j, c)


static func _ln(img: Image, a: Vector2, b: Vector2, c: Color) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y)))
	for i in n + 1:
		var p := a.lerp(b, float(i) / maxf(1.0, n))
		_px(img, int(round(p.x)), int(round(p.y)), c)


static func pose_texture(id: String, pose: String) -> ImageTexture:
	var ck := id + ":" + pose
	if _cache.has(ck):
		return _cache[ck]
	var key := str(Cards.get_def(id).get("sinner", "yi_sang"))
	var cs := canvas_size(id)
	var img := Image.create(cs.x, cs.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ox := cs.x / 2 - 11 if CANVAS.has(id) else _ox(key)
	var oy := cs.y - 34  # 발이 캔버스 맨 아래
	match id:
		"id_hl_kkk":
			_hong_lu(img, ox, oy, pose)
		"id_si_mariachi":
			_sinclair(img, ox, oy, pose)
		"id_si_grip":
			_sinclair_grip(img, ox, oy, pose)
		"id_fa_grip":
			_faust_grip(img, ox, oy, pose)
		"id_gr_gcorp":
			_gregor(img, ox, oy, pose)
		"id_ou_gcorp":
			_outis(img, ox, oy, pose)
		"id_fa_lobotomy":
			_faust(img, ox, oy, pose)
		"id_ry_chef":
			_ryoshu_chef(img, ox, oy, pose)
		"id_dq_mittel":
			_dq_mittel(img, ox, oy, pose)
		"id_me_gross":
			_me_gross(img, ox, oy, pose)
		"id_hc_klein":
			_hc_klein(img, ox, oy, pose)
		"id_ro_mittel":
			_ro_mittel(img, ox, oy, pose)
		"id_hc_sunshower":
			_hc_sunshower(img, ox, oy, pose)
		"id_gr_souschef":
			_gregor_souschef(img, ox, oy, pose)
		"id_ro_rose":
			_ro_rose(img, ox, oy, pose)
		"id_ys_camellia":
			_ys_camellia(img, ox, oy, pose)
		"id_me_rose":
			_me_rose(img, ox, oy, pose)
		"id_dq_south":
			_dq_south(img, ox, oy, pose)
		"id_dq_w":
			_dq_w(img, ox, oy, pose)
		"id_is_lccb":
			_is_lccb(img, ox, oy, pose)
		"id_ro_lccb":
			_ro_lccb(img, ox, oy, pose)
		"id_is_slosh":
			_is_slosh(img, ox, oy, pose)
		"id_is_reindeer":
			_is_reindeer(img, ox, oy, pose)
		"id_is_south":
			_is_south(img, ox, oy, pose)
		"id_is_rio":
			_is_rio(img, ox, oy, pose)
		"id_ys_seven":
			_ys_seven(img, ox, oy, pose)
		"id_ys_w":
			_ys_w(img, ox, oy, pose)
		"id_fa_w":
			_fa_w(img, ox, oy, pose)
		"id_fa_seven":
			_fa_seven(img, ox, oy, pose)
		"id_fa_zwei":
			_fa_zwei(img, ox, oy, pose)
		"id_hl_kcorp":
			_hl_kcorp(img, ox, oy, pose)
		"id_hl_kurokumo":
			_hl_kurokumo(img, ox, oy, pose)
		"id_hl_liu":
			_hl_liu(img, ox, oy, pose)
		"id_hl_w":
			_hl_w(img, ox, oy, pose)
		"id_hl_dieci":
			_hl_dieci(img, ox, oy, pose)
	var tex := ImageTexture.create_from_image(img)
	_cache[ck] = tex
	return tex


static func _ox(key: String) -> int:
	match key:
		"hong_lu":
			return SinnerArt.HL_OX
		"sinclair":
			return SinnerArt.SC_OX
		"gregor":
			return SinnerArt.GR_OX
		"outis":
			return SinnerArt.OU_OX
		"faust":
			return SinnerArt.FA_OX
		"ryoshu":
			return SinnerArt.RY_OX
		"don_quixote":
			return SinnerArt.DQ_OX
		"heathcliff":
			return SinnerArt.HC_OX
		"rodya":
			return SinnerArt.RO_OX
	return 10


static func strike_frames(id: String) -> SpriteFrames:
	var ck := id + ":frames"
	if _cache.has(ck):
		return _cache[ck]
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	sf.add_animation("strike")
	sf.set_animation_loop("strike", false)
	sf.set_animation_speed("strike", 16.0)
	for pose: String in POSES:
		sf.add_frame("strike", pose_texture(id, pose))
	_cache[ck] = sf
	return sf


## 인격 카드 스킬 동작 SpriteFrames (수감자 몸놀림 종류를 따른다).
static func skill_frames(id: String) -> SpriteFrames:
	var sinner := str(Cards.get_def(id).get("sinner", ""))
	var motion := str(MOTION.get(id, CharFrames.SKILL_MOTION.get(sinner, "thrust")))
	return CharFrames.skill_frames("skill_" + id, motion, func(pose: String) -> Texture2D: return pose_texture(id, pose))


## 오른손 위치와 무기 방향: [hand, dir]
static func _hand(pose: String, cx: int, oy: int, table: Dictionary) -> Array:
	var t: Array = table.get(pose, table["idle"])
	return [Vector2(cx + t[0], oy + t[1]), Vector2(t[2], t[3]).normalized()]


## 어깨에서 손까지 팔 (윗팔 색, 아랫팔 색)
static func _arm(img: Image, shoulder: Vector2, hand: Vector2, upper: Color, lower: Color, lower_dk: Color) -> void:
	var elbow := shoulder.lerp(hand, 0.45) + Vector2(0, 1)
	_ln(img, shoulder, elbow, upper)
	_ln(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), upper.darkened(0.2))
	_ln(img, elbow, hand, lower)
	_ln(img, elbow + Vector2(0, 1), hand + Vector2(0, 1), lower_dk)


# ───────────────── 콩콩이파 두목 홍루 ─────────────────

const HL_HAIR := Color("#241a2c")
const HL_HAIR_HI := Color("#4a3858")
const HL_SKIN := Color("#f4e4da")
const HL_SKIN_DK := Color("#dcc4b8")
const HL_BLUE := Color("#58a6dc")
const HL_BLUE_DK := Color("#3a7eb6")
const HL_BLUE_HI := Color("#94d0f2")
const TATTOO := Color("#18141a")


static func _hong_lu(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 높게 묶은 긴 머리: 정수리 뒤에서 등 뒤로 길게 흘러내린다
	var tail := [Vector2(ox + 7, oy + 0), Vector2(ox + 5, oy + 2), Vector2(ox + 3, oy + 5), Vector2(ox + 2, oy + 9), Vector2(ox + 2, oy + 14), Vector2(ox + 3, oy + 19), Vector2(ox + 5, oy + 22)]
	for i in tail.size() - 1:
		_ln(img, tail[i], tail[i + 1], HL_HAIR)
		_ln(img, tail[i] + Vector2(1, 0), tail[i + 1] + Vector2(1, 0), HL_HAIR)
		_ln(img, tail[i] + Vector2(-1, 1), tail[i + 1] + Vector2(-1, 1), HL_HAIR.darkened(0.3))
	_px(img, ox + 3, oy + 8, HL_HAIR_HI)
	_px(img, ox + 3, oy + 13, HL_HAIR_HI)
	_r(img, ox + 7, oy + 0, 2, 1, Color("#c8c8d0"))  # 머리끈
	# 신발·바지
	_r(img, ox + 6, oy + 31, 4, 3, Color("#101012"))
	_r(img, ox + 12, oy + 31, 4, 3, Color("#101012"))
	_r(img, ox + 7, oy + 21, 8, 10, Color("#18181c"))
	_r(img, ox + 10, oy + 24, 2, 7, Color(0, 0, 0, 0))
	img.set_pixel(ox + 10, oy + 24, Color(0, 0, 0, 0))
	for y in range(oy + 24, oy + 31):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	_r(img, ox + 8, oy + 22, 1, 8, Color("#2a2a32"))
	# 헐렁한 하와이안 셔츠 (바지 위로 내어 입음), 반소매
	_r(img, ox + 5, oy + 10, 12, 12, HL_BLUE)
	_r(img, ox + 5, oy + 10, 1, 12, HL_BLUE_DK)
	_r(img, ox + 16, oy + 10, 1, 12, HL_BLUE_DK)
	_r(img, ox + 5, oy + 21, 12, 1, HL_BLUE_DK)
	_r(img, ox + 3, oy + 10, 2, 5, HL_BLUE)  # 왼쪽 반소매
	_px(img, ox + 3, oy + 14, HL_BLUE_DK)
	_px(img, ox + 4, oy + 14, HL_BLUE_DK)
	# 물결 원 무늬
	for p: Vector2i in [Vector2i(6, 13), Vector2i(7, 12), Vector2i(14, 16), Vector2i(15, 17), Vector2i(8, 20), Vector2i(12, 11), Vector2i(13, 20)]:
		_px(img, ox + p.x, oy + p.y, HL_BLUE_HI)
	# 흰 백합과 붉은 꽃 + 잎
	for f: Array in [[8, 13, true], [13, 14, false], [10, 18, true], [6, 18, false], [15, 19, true], [4, 12, true]]:
		var fx := ox + int(f[0])
		var fy := oy + int(f[1])
		var petal := Color("#f6f2ea") if f[2] else Color("#e04a5a")
		_px(img, fx, fy, Color("#e8c040") if f[2] else Color("#f6f2ea"))
		_px(img, fx - 1, fy, petal)
		_px(img, fx + 1, fy, petal)
		_px(img, fx, fy - 1, petal)
		_px(img, fx, fy + 1, petal)
		_px(img, fx + 1, fy + 1, Color("#3c8a4c"))
	# 열린 깃 (V)
	_r(img, ox + 10, oy + 10, 2, 2, HL_SKIN)
	_px(img, ox + 9, oy + 10, HL_BLUE_HI)
	_px(img, ox + 12, oy + 10, HL_BLUE_HI)
	# 왼팔: 문신 아랫팔
	_r(img, ox + 3, oy + 15, 2, 5, HL_SKIN)
	_px(img, ox + 3, oy + 16, TATTOO)
	_px(img, ox + 4, oy + 17, TATTOO)
	_px(img, ox + 3, oy + 18, TATTOO)
	_r(img, ox + 3, oy + 20, 2, 1, HL_SKIN_DK)
	# 목·얼굴: 눈웃음, 뺨의 핏자국
	_r(img, ox + 10, oy + 9, 2, 1, HL_SKIN_DK)
	_r(img, ox + 8, oy + 3, 6, 6, HL_SKIN)
	_r(img, ox + 8, oy + 8, 6, 1, HL_SKIN_DK)
	# 감은 눈웃음 (∩ 모양), 작은 미소, 뺨의 핏자국 한 줄
	for ex: int in [9, 12]:
		_px(img, ox + ex - 1, oy + 6, Color("#3a2a3a"))
		_px(img, ox + ex, oy + 5, Color("#3a2a3a"))
		_px(img, ox + ex + 1, oy + 6, Color("#3a2a3a"))
	_px(img, ox + 10, oy + 7, Color("#b86a6a"))
	_px(img, ox + 11, oy + 7, Color("#b86a6a"))
	_px(img, ox + 13, oy + 7, Color("#b02a2a"))
	_px(img, ox + 13, oy + 8, Color("#8a1e1e"))
	# 앞머리·옆머리
	_r(img, ox + 7, oy + 0, 8, 3, HL_HAIR)
	_r(img, ox + 7, oy + 3, 1, 6, HL_HAIR)
	_r(img, ox + 14, oy + 3, 1, 4, HL_HAIR)
	_px(img, ox + 9, oy + 3, HL_HAIR)
	_px(img, ox + 12, oy + 3, HL_HAIR)
	_px(img, ox + 13, oy + 3, HL_HAIR)
	_px(img, ox + 10, oy + 1, HL_HAIR_HI)
	_px(img, ox + 12, oy + 0, HL_HAIR_HI)
	# 오른팔 + 거꾸로 쥔 단검
	var hd := _hand(pose, cx, oy, {"idle": [6, 19, 0.2, 1.0], "ready": [5, 2, -0.3, -1.0], "strike": [10, 11, 1.0, 0.25], "follow": [8, 17, 0.9, 0.9]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	var shoulder := Vector2(cx + 5, oy + 11)
	var elbow := shoulder.lerp(hand, 0.4)
	_ln(img, shoulder, elbow, HL_BLUE)
	_ln(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), HL_BLUE_DK)
	_ln(img, elbow, hand, HL_SKIN)
	_ln(img, elbow + Vector2(0, 1), hand + Vector2(0, 1), HL_SKIN_DK)
	var mid := elbow.lerp(hand, 0.5)
	_px(img, int(mid.x), int(mid.y), TATTOO)
	_dagger(img, hand, dir)
	if pose == "strike":  # 흩날리는 트럼프 카드
		for c: Vector2i in [Vector2i(cx + 16, oy + 4), Vector2i(cx + 19, oy + 14), Vector2i(cx + 3, oy - 3)]:
			_r(img, c.x, c.y, 3, 4, Color("#f4f0ea"))
			_px(img, c.x + 1, c.y + 1, Color("#d02a3a"))
			_px(img, c.x + 1, c.y + 2, Color("#d02a3a"))
			_r(img, c.x, c.y + 4, 3, 1, Color("#b8b4ae"))


static func _dagger(img: Image, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 2.0, hand, Color("#3a2420"))  # 자루
	_px(img, int(round(hand.x + perp.x)), int(round(hand.y + perp.y)), Color("#8a8e96"))  # 코등이
	_px(img, int(round(hand.x - perp.x)), int(round(hand.y - perp.y)), Color("#8a8e96"))
	for i in range(1, 7):
		var p := hand + dir * i
		_px(img, int(round(p.x)), int(round(p.y)), Color("#e4e8ee") if i < 6 else Color("#ffffff"))
		var q := p + perp * 0.8
		if i < 5:
			_px(img, int(round(q.x)), int(round(q.y)), Color("#8a8e98"))


# ───────────────── 마리아치 보스 싱클레어 ─────────────────

const SI_HAIR := Color("#d8b048")
const SI_HAIR_DK := Color("#a88030")
const SI_SKIN := Color("#f0dcc8")
const SI_SKIN_DK := Color("#d8bea8")
const SI_SHIRT := Color("#1c1a1e")
const SI_SHIRT_HI := Color("#36323c")
const STRAW := Color("#d8a038")
const STRAW_HI := Color("#f0c460")
const STRAW_DK := Color("#a87420")


static func _sinclair(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 신발·짙은 녹색 바지
	_r(img, ox + 6, oy + 31, 4, 3, Color("#16120e"))
	_r(img, ox + 12, oy + 31, 4, 3, Color("#16120e"))
	_r(img, ox + 7, oy + 19, 8, 12, Color("#2c3a32"))
	for y in range(oy + 22, oy + 31):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	_r(img, ox + 8, oy + 21, 1, 9, Color("#44564a"))
	_r(img, ox + 13, oy + 21, 1, 9, Color("#44564a"))
	# 검은 긴소매 셔츠 (앞 주름선)
	_r(img, ox + 6, oy + 10, 10, 9, SI_SHIRT)
	_r(img, ox + 6, oy + 10, 1, 9, SI_SHIRT_HI)
	for x: int in [8, 13]:
		_r(img, ox + x, oy + 13, 1, 5, Color("#2c2a32"))
	_r(img, ox + 6, oy + 18, 10, 1, Color("#0e0e10"))  # 벨트
	_px(img, ox + 11, oy + 18, Color("#b8bcc2"))
	# 붉은 스카프 (넓게 시작해 가운데로 모이는 삼각형) + 브로치
	_r(img, ox + 8, oy + 10, 6, 1, Color("#c8302a"))
	_r(img, ox + 9, oy + 11, 4, 1, Color("#c8302a"))
	_r(img, ox + 10, oy + 12, 3, 1, Color("#a82420"))
	_r(img, ox + 10, oy + 13, 2, 1, Color("#a82420"))
	_px(img, ox + 11, oy + 14, Color("#8a1c18"))
	_px(img, ox + 10, oy + 10, Color("#e0b040"))
	_px(img, ox + 11, oy + 10, Color("#c02028"))
	# 왼팔: 검은 소매 + 손에 마라카스 하나
	_r(img, ox + 4, oy + 11, 2, 8, SI_SHIRT)
	_r(img, ox + 4, oy + 11, 1, 8, SI_SHIRT_HI)
	_r(img, ox + 4, oy + 19, 2, 1, SI_SKIN)
	_maraca(img, Vector2(ox + 4, oy + 20), Vector2(-0.2, 1))
	# 얼굴: 반쯤 감은 노란 눈
	_r(img, ox + 10, oy + 9, 2, 1, SI_SKIN_DK)
	_r(img, ox + 8, oy + 3, 6, 6, SI_SKIN)
	_r(img, ox + 8, oy + 8, 6, 1, SI_SKIN_DK)
	_px(img, ox + 9, oy + 5, Color("#4a3a20"))
	_px(img, ox + 12, oy + 5, Color("#4a3a20"))
	_px(img, ox + 9, oy + 6, Color("#c8a028"))
	_px(img, ox + 12, oy + 6, Color("#c8a028"))
	_r(img, ox + 10, oy + 7, 2, 1, SI_SKIN_DK)
	# 짧은 금발 (모자 아래로 옆머리)
	_r(img, ox + 7, oy + 2, 8, 2, SI_HAIR)
	_r(img, ox + 7, oy + 4, 1, 4, SI_HAIR)
	_r(img, ox + 14, oy + 4, 1, 4, SI_HAIR_DK)
	_px(img, ox + 8, oy + 4, SI_HAIR)
	_px(img, ox + 13, oy + 4, SI_HAIR_DK)
	# 큰 밀짚 솜브레로: 높은 머리 + 넓게 처진 챙, 검은 띠와 붉은 끈 무늬
	_r(img, ox + 7, oy - 4, 8, 5, STRAW)
	_r(img, ox + 8, oy - 5, 6, 1, STRAW)
	_r(img, ox + 7, oy - 4, 1, 5, STRAW_DK)
	_r(img, ox + 9, oy - 4, 3, 1, STRAW_HI)
	_r(img, ox + 7, oy - 1, 8, 2, Color("#2a2018"))
	_px(img, ox + 9, oy - 1, Color("#d8a040"))
	_px(img, ox + 12, oy, Color("#d8a040"))
	for x in range(ox - 4, ox + 26):
		var edge := x == ox - 4 or x == ox + 25
		_px(img, x, oy + 1 + (1 if edge else 0), STRAW if (x % 3) else STRAW_HI)
		_px(img, x, oy + 2 + (1 if edge else 0), STRAW_DK)
	for x in range(ox - 3, ox + 25, 2):
		_px(img, x, oy + 2, Color("#c8482a"))  # 붉은 끈 무늬
	# 오른팔 + 마라카스
	var hd := _hand(pose, cx, oy, {"idle": [6, 18, 0.25, -1.0], "ready": [5, 2, -0.2, -1.0], "strike": [10, 11, 1.0, -0.3], "follow": [9, 15, 1.0, 0.5]})
	var hand: Vector2 = hd[0]
	_arm(img, Vector2(cx + 5, oy + 11), hand, SI_SHIRT, SI_SHIRT, SI_SHIRT_HI)
	_px(img, int(hand.x), int(hand.y), SI_SKIN)
	_maraca(img, hand, hd[1])


## 마라카스: 짙은 자루 + 붉은 둥근 머리, 노란 지그재그 띠
static func _maraca(img: Image, hand: Vector2, dir: Vector2) -> void:
	_ln(img, hand, hand + dir * 2.0, Color("#4a2a18"))
	var c := hand + dir * 4.5
	for y in range(-2, 3):
		for x in range(-2, 3):
			if x * x + y * y > 5:
				continue
			var col := Color("#c83a2a")
			if y == 0:
				col = Color("#f0c040") if (x + 2) % 2 == 0 else Color("#e07a2a")
			elif y > 0:
				col = Color("#8a2018")
			_px(img, int(round(c.x)) + x, int(round(c.y)) + y, col)
	_px(img, int(round(c.x)) - 1, int(round(c.y)) - 1, Color("#f08070"))


# ───────────────── G사 일등대리 그레고르 ─────────────────

const GR_HAIR := Color("#5a3826")
const GR_HAIR_HI := Color("#7a5236")
const GR_SKIN := Color("#e2c0a4")
const GR_UNI := Color("#262c3a")
const GR_UNI_HI := Color("#3a4256")
const GR_STRAP := Color("#5a4030")
const CLAW := Color("#5a1c14")
const CLAW_HI := Color("#9a3424")
const CLAW_EDGE := Color("#d0583e")


static func _gregor(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 등의 반투명 날개 두 장 (위로 긴 것, 아래로 짧은 것), 붉은 시맥과 핏자국
	_wing(img, Vector2(ox + 5, oy + 12), Vector2(-1.0, -0.7), 15.0, 4.5)
	_wing(img, Vector2(ox + 5, oy + 15), Vector2(-1.0, 0.45), 12.0, 3.5)
	# 끈 묶은 장화 + 바지
	_r(img, ox + 6, oy + 26, 4, 8, Color("#18181c"))
	_r(img, ox + 12, oy + 26, 4, 8, Color("#18181c"))
	for y in range(oy + 27, oy + 32, 2):
		_px(img, ox + 7, y, Color("#d8d4cc"))
		_px(img, ox + 8, y + 1, Color("#d8d4cc"))
		_px(img, ox + 13, y, Color("#d8d4cc"))
		_px(img, ox + 14, y + 1, Color("#d8d4cc"))
	_r(img, ox + 7, oy + 19, 8, 7, Color("#22262e"))
	for y in range(oy + 21, oy + 26):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	# 남색 제복: 높은 깃, 단추, 엇갈린 가죽 끈과 허리띠
	_r(img, ox + 5, oy + 10, 12, 10, GR_UNI)
	_r(img, ox + 5, oy + 10, 1, 10, GR_UNI_HI)
	_r(img, ox + 9, oy + 9, 4, 2, GR_UNI_HI)
	for y: int in [12, 15]:
		_px(img, ox + 11, oy + y, Color("#8a8e96"))
	_ln(img, Vector2(ox + 6, oy + 10), Vector2(ox + 15, oy + 18), GR_STRAP)
	_r(img, ox + 5, oy + 18, 12, 1, GR_STRAP)
	_px(img, ox + 10, oy + 18, Color("#a8acb2"))
	for p: Vector2i in [Vector2i(8, 13), Vector2i(13, 11), Vector2i(7, 17), Vector2i(14, 15)]:
		_px(img, ox + p.x, oy + p.y, Color("#6a1418"))  # 핏자국
	# 왼팔
	_r(img, ox + 3, oy + 11, 2, 8, GR_UNI)
	_r(img, ox + 3, oy + 19, 2, 1, GR_SKIN)
	# 얼굴: 붕대(이마·한쪽 눈), 피, 수염 자국
	_r(img, ox + 10, oy + 8, 2, 1, Color("#c8a488"))
	_r(img, ox + 8, oy + 3, 6, 6, GR_SKIN)
	_r(img, ox + 8, oy + 7, 6, 2, Color("#c8a488"))
	_px(img, ox + 9, oy + 5, Color("#3a2a20"))
	_r(img, ox + 11, oy + 3, 3, 3, Color("#e8e4dc"))  # 붕대
	_px(img, ox + 12, oy + 4, Color("#a82020"))
	_px(img, ox + 13, oy + 5, Color("#8a1818"))
	_px(img, ox + 9, oy + 7, Color("#8a1818"))
	_px(img, ox + 9, oy + 8, Color("#6a1418"))
	# 헝클어진 갈색 머리
	_r(img, ox + 7, oy + 0, 8, 3, GR_HAIR)
	_r(img, ox + 7, oy + 3, 1, 4, GR_HAIR)
	_px(img, ox + 6, oy + 1, GR_HAIR)
	_px(img, ox + 15, oy + 2, GR_HAIR)
	_px(img, ox + 8, oy + 3, GR_HAIR)
	_px(img, ox + 10, oy + 3, GR_HAIR)
	_px(img, ox + 9, oy + 0, GR_HAIR_HI)
	_px(img, ox + 12, oy + 1, GR_HAIR_HI)
	_px(img, ox + 14, oy + 0, GR_HAIR)
	# 오른팔 = 거대한 낫 모양 벌레 팔
	var hd := _hand(pose, cx, oy, {"idle": [6, 16, 0.35, 1.0], "ready": [5, 4, 0.1, -1.0], "strike": [9, 11, 1.0, 0.35], "follow": [8, 15, 0.7, 1.0]})
	var hand: Vector2 = hd[0]
	var shoulder := Vector2(cx + 5, oy + 11)
	_ln(img, shoulder, hand, CLAW)
	_ln(img, shoulder + Vector2(0, 1), hand + Vector2(0, 1), CLAW_HI)
	_px(img, int(shoulder.lerp(hand, 0.5).x), int(shoulder.lerp(hand, 0.5).y) - 1, Color("#2a0c08"))  # 마디
	_sickle(img, hand, hd[1], 17.0)


static func _wing(img: Image, root: Vector2, dir: Vector2, length: float, width: float) -> void:
	dir = dir.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var t := 0.0
	while t <= length:
		var k := t / length
		var half := width * sin(PI * clampf(k * 0.95 + 0.05, 0.0, 1.0)) * (1.0 - k * 0.3)
		var s := -half
		while s <= half:
			var p := root + dir * t + perp * s
			var edge := absf(s) > half - 0.6
			var vein := edge or absf(s) < 0.3 or (int(round(t * 2.0)) % 9 == 0 and absf(s) < half * 0.7)
			var col := Color(0.38, 0.12, 0.14, 0.95) if edge else (Color(0.62, 0.22, 0.26, 0.7) if vein else Color(0.97, 0.9, 0.92, 0.55))
			_px(img, int(round(p.x)), int(round(p.y)), col)
			s += 0.5
		t += 0.5
	for f: float in [0.35, 0.7]:  # 핏자국
		var q := root + dir * length * f + perp * 1.5
		_px(img, int(round(q.x)), int(round(q.y)), Color("#a82424"))


## 낫 모양 벌레 팔: 손목에서 dir 쪽으로 뻗으며 바깥으로 휘는 초승달 날
static func _sickle(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var t := 0.0
	while t <= length:
		var k := t / length
		var bend := perp * (5.0 * sin(PI * k * 0.9))  # 바깥으로 휨
		var c := hand + dir * t + bend
		var thick := 2.6 * (1.0 - k) + 0.4
		var s := -thick
		while s <= thick:
			var p := c + perp * s
			var col := CLAW
			if s > thick - 0.8:
				col = CLAW_EDGE  # 날
			elif s > 0.0:
				col = CLAW_HI
			_px(img, int(round(p.x)), int(round(p.y)), col)
			s += 0.5
		t += 0.4
	# 끝 갈고리
	var tip := hand + dir * length + perp * (5.0 * sin(PI * 0.9))
	_px(img, int(round(tip.x - perp.x)), int(round(tip.y - perp.y)), CLAW_EDGE)
	_px(img, int(round(tip.x - perp.x * 2.0)), int(round(tip.y - perp.y * 2.0)), CLAW_HI)


# ───────────────── G사 부장 오티스 ─────────────────

const OU_SKIN := Color("#9a6646")
const OU_SKIN_DK := Color("#7a4e34")
const OU_HAIR := Color("#3a2418")
const OU_HAIR_HI := Color("#5a3a26")
const OU_UNI := Color("#4c4458")
const OU_UNI_HI := Color("#645c74")
const OU_UNI_DK := Color("#383244")
const ANTLER := Color("#6a4630")
const ANTLER_HI := Color("#8a6040")


static func _outis(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 어깨에 걸친 긴 코트 (등 뒤로 무릎까지, 끝이 해짐)
	for y in range(oy + 10, oy + 28):
		var w := 3 + (y - oy - 10) / 4
		_r(img, ox + 5 - w, y, w, 1, Color("#2e2a38"))
		if y > oy + 25 and y % 2 == 0:
			_px(img, ox + 5 - w, y, Color(0, 0, 0, 0))
	_r(img, ox + 17, oy + 10, 2, 16, Color("#2e2a38"))
	# 군화·바지
	_r(img, ox + 6, oy + 28, 4, 6, Color("#18161c"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#18161c"))
	_r(img, ox + 7, oy + 19, 8, 9, Color("#2e2a36"))
	for y in range(oy + 22, oy + 28):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	# 보랏빛 회색 군복: 깃, 가슴 주머니 둘(덮개·단추), 가운데 단추, 견장
	_r(img, ox + 5, oy + 10, 12, 9, OU_UNI)
	_r(img, ox + 5, oy + 10, 1, 9, OU_UNI_HI)
	_r(img, ox + 16, oy + 10, 1, 9, OU_UNI_DK)
	_r(img, ox + 9, oy + 9, 4, 2, OU_UNI_HI)
	_px(img, ox + 10, oy + 10, OU_UNI_DK)
	_px(img, ox + 11, oy + 11, OU_UNI_DK)
	for px0: int in [6, 12]:
		_r(img, ox + px0, oy + 12, 3, 1, OU_UNI_DK)
		_r(img, ox + px0, oy + 13, 3, 2, OU_UNI_HI)
		_px(img, ox + px0 + 1, oy + 12, Color("#a8a4b0"))
	for y: int in [13, 16]:
		_px(img, ox + 10, oy + y, Color("#a8a4b0"))
	_r(img, ox + 5, oy + 10, 2, 1, OU_UNI_HI)
	# 벨트 + 큰 사각 은색 버클
	_r(img, ox + 5, oy + 18, 12, 2, Color("#121014"))
	_r(img, ox + 9, oy + 17, 4, 4, Color("#c8ccd4"))
	_r(img, ox + 10, oy + 18, 2, 2, Color("#121014"))
	# 왼팔
	_r(img, ox + 3, oy + 11, 2, 8, OU_UNI)
	_r(img, ox + 3, oy + 19, 2, 1, OU_SKIN)
	# 얼굴: 호박색 눈, 차분한 입
	_r(img, ox + 10, oy + 9, 2, 1, OU_SKIN_DK)
	_r(img, ox + 8, oy + 3, 6, 6, OU_SKIN)
	_r(img, ox + 8, oy + 8, 6, 1, OU_SKIN_DK)
	_px(img, ox + 9, oy + 5, Color("#e0a040"))
	_px(img, ox + 12, oy + 5, Color("#e0a040"))
	_px(img, ox + 9, oy + 4, Color("#2a1a10"))
	_px(img, ox + 12, oy + 4, Color("#2a1a10"))
	_r(img, ox + 10, oy + 7, 2, 1, Color("#5a3424"))
	# 짙은 갈색 단발 (턱선)
	_r(img, ox + 7, oy + 1, 8, 2, OU_HAIR)
	_r(img, ox + 7, oy + 3, 1, 6, OU_HAIR)
	_r(img, ox + 14, oy + 3, 1, 6, OU_HAIR)
	_px(img, ox + 8, oy + 3, OU_HAIR)
	_px(img, ox + 13, oy + 3, OU_HAIR)
	_px(img, ox + 9, oy + 1, OU_HAIR_HI)
	_px(img, ox + 12, oy + 2, OU_HAIR_HI)
	# 머리 위 나뭇가지 뿔 (양쪽으로 갈라진다)
	for side: int in [-1, 1]:
		var base := Vector2(cx + side * 3, oy + 1)
		var top := base + Vector2(side * 5, -9)
		_ln(img, base, top, ANTLER)
		_ln(img, base + Vector2(side, 0), top + Vector2(side, 1), ANTLER.darkened(0.25))
		var b1 := base.lerp(top, 0.4)
		_ln(img, b1, b1 + Vector2(side * 4, -1), ANTLER_HI)
		var b2 := base.lerp(top, 0.75)
		_ln(img, b2, b2 + Vector2(-side * 2, -3), ANTLER_HI)
		_ln(img, top, top + Vector2(side * 2, -1), ANTLER_HI)
	# 오른팔: 붕대 감은 팔, 손을 펼쳐 들어 호령한다 (무기 없음)
	var hd := _hand(pose, cx, oy, {"idle": [7, 18, 0, 1], "ready": [8, 7, 0, 1], "strike": [10, -2, 0, 1], "follow": [11, 8, 0, 1]})
	var hand: Vector2 = hd[0]
	var shoulder := Vector2(cx + 5, oy + 11)
	var elbow := shoulder.lerp(hand, 0.5)
	_ln(img, shoulder, elbow, OU_UNI)
	_ln(img, shoulder + Vector2(0, 1), elbow + Vector2(0, 1), OU_UNI_DK)
	_ln(img, elbow, hand, Color("#d8d0c0"))  # 붕대
	_ln(img, elbow + Vector2(0, 1), hand + Vector2(0, 1), Color("#b8b0a0"))
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, OU_SKIN)  # 펼친 손바닥
	_px(img, int(hand.x) - 1, int(hand.y) - 2, OU_SKIN)
	_px(img, int(hand.x) + 1, int(hand.y) - 2, OU_SKIN_DK)


# ───────────────── 살아남은 로보토미 직원 파우스트 ─────────────────

const FA_HAIR := Color("#eceef2")
const FA_HAIR_SH := Color("#c4c8d0")
const FA_SKIN := Color("#f4e8e0")
const FA_SKIN_DK := Color("#dccac0")
const FA_JACKET := Color("#1c2440")
const FA_JACKET_HI := Color("#2e3c64")
const FA_TRIM := Color("#d0406a")
const FA_INNER := Color("#c8ccd6")


static func _faust(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 붉은 신발 + 남색 바지
	_r(img, ox + 6, oy + 31, 4, 3, Color("#b02030"))
	_r(img, ox + 12, oy + 31, 4, 3, Color("#b02030"))
	_px(img, ox + 6, oy + 33, Color("#6a1018"))
	_px(img, ox + 12, oy + 33, Color("#6a1018"))
	_r(img, ox + 7, oy + 20, 8, 11, Color("#18203a"))
	for y in range(oy + 23, oy + 31):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	_r(img, ox + 8, oy + 22, 1, 8, Color("#283458"))
	# 재킷: 높은 깃, 붉은 테두리, 밝은 회색 앞판, 허리 아래까지
	_r(img, ox + 5, oy + 10, 12, 11, FA_JACKET)
	_r(img, ox + 5, oy + 10, 1, 11, FA_JACKET_HI)
	_r(img, ox + 7, oy + 15, 3, 5, FA_INNER)  # 앞판
	_r(img, ox + 12, oy + 15, 3, 5, FA_INNER)
	_r(img, ox + 7, oy + 19, 3, 1, Color("#a8acb8"))
	_r(img, ox + 12, oy + 19, 3, 1, Color("#a8acb8"))
	_r(img, ox + 10, oy + 10, 2, 10, FA_JACKET_HI)  # 지퍼 선
	_r(img, ox + 8, oy + 8, 6, 2, FA_JACKET)  # 높은 깃
	_r(img, ox + 8, oy + 8, 1, 3, FA_TRIM)
	_r(img, ox + 13, oy + 8, 1, 3, FA_TRIM)
	_ln(img, Vector2(ox + 9, oy + 11), Vector2(ox + 9, oy + 20), FA_TRIM)
	_ln(img, Vector2(ox + 12, oy + 11), Vector2(ox + 12, oy + 20), FA_TRIM)
	_r(img, ox + 5, oy + 20, 12, 1, FA_TRIM)
	_r(img, ox + 7, oy + 19, 8, 1, Color("#5a8ac8"))  # 하늘색 벨트
	_px(img, ox + 11, oy + 19, Color("#d8e0ec"))
	# 왼팔: 주머니에 손을 넣는다
	_r(img, ox + 3, oy + 11, 2, 6, FA_JACKET)
	_r(img, ox + 3, oy + 11, 1, 6, FA_JACKET_HI)
	_r(img, ox + 4, oy + 17, 3, 1, FA_JACKET)
	_px(img, ox + 6, oy + 16, FA_TRIM)
	# 얼굴: 반쯤 감은 회청색 눈, 뺨의 반창고
	_r(img, ox + 8, oy + 3, 6, 5, FA_SKIN)
	_r(img, ox + 8, oy + 7, 6, 1, FA_SKIN_DK)
	_px(img, ox + 9, oy + 5, Color("#5a6a7a"))
	_px(img, ox + 12, oy + 5, Color("#5a6a7a"))
	_px(img, ox + 9, oy + 4, Color("#9a9ea8"))
	_px(img, ox + 12, oy + 4, Color("#9a9ea8"))
	_r(img, ox + 12, oy + 6, 2, 1, Color("#e8dcd0"))  # 반창고
	_px(img, ox + 13, oy + 6, Color("#c04050"))
	_px(img, ox + 10, oy + 7, Color("#c8a49c"))
	# 어깨 길이 은발
	_r(img, ox + 7, oy + 0, 8, 3, FA_HAIR)
	_r(img, ox + 6, oy + 2, 2, 9, FA_HAIR)
	_r(img, ox + 14, oy + 2, 2, 9, FA_HAIR)
	_r(img, ox + 6, oy + 9, 1, 2, FA_HAIR_SH)
	_r(img, ox + 15, oy + 9, 1, 2, FA_HAIR_SH)
	_px(img, ox + 8, oy + 3, FA_HAIR)
	_px(img, ox + 9, oy + 3, FA_HAIR)
	_px(img, ox + 12, oy + 3, FA_HAIR_SH)
	_px(img, ox + 10, oy + 1, Color("#ffffff"))
	# 오른팔 + 붉게 빛나는 가는 칼
	var hd := _hand(pose, cx, oy, {"idle": [6, 18, 0.6, 1.0], "ready": [4, 5, -0.5, -1.0], "strike": [10, 12, 1.0, 0.0], "follow": [9, 16, 1.0, 0.5]})
	var hand: Vector2 = hd[0]
	_arm(img, Vector2(cx + 5, oy + 11), hand, FA_JACKET, FA_JACKET, FA_JACKET_HI)
	_px(img, int(hand.x), int(hand.y), FA_SKIN)
	_red_blade(img, hand, hd[1], 20.0)


static func _red_blade(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 2.0, hand, Color("#2a2028"))  # 자루
	_px(img, int(round(hand.x + perp.x)), int(round(hand.y + perp.y)), Color("#4a3a44"))
	_px(img, int(round(hand.x - perp.x)), int(round(hand.y - perp.y)), Color("#4a3a44"))
	var t := 1.0
	while t <= length:
		var p := hand + dir * t
		for s: float in [-1.5, 1.5]:  # 빛 번짐
			var g := p + perp * s
			_px(img, int(round(g.x)), int(round(g.y)), Color(1.0, 0.25, 0.32, 0.4))
		var e := p + perp * 0.7
		_px(img, int(round(e.x)), int(round(e.y)), Color("#ff3a4a"))
		_px(img, int(round(p.x)), int(round(p.y)), Color("#ffc8cc") if t < length - 1.0 else Color("#ff6a78"))
		t += 0.5


# ───────────────── 쥐어들 자 싱클레어 ─────────────────

const SG_COAT := Color("#e8e0d0")
const SG_COAT_DK := Color("#b8ac98")
const SG_BLOOD := Color("#8a1418")
const SG_BLADE := Color("#1a1618")


static func _sinclair_grip(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 갈색 장화 + 검은 바지
	_r(img, ox + 6, oy + 28, 4, 6, Color("#5a2a1a"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#5a2a1a"))
	_r(img, ox + 6, oy + 33, 4, 1, Color("#2a120a"))
	_r(img, ox + 12, oy + 33, 4, 1, Color("#2a120a"))
	_r(img, ox + 7, oy + 19, 8, 9, Color("#16141a"))
	for y in range(oy + 22, oy + 28):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	# 흰 긴 코트: 어깨에서 무릎 아래까지, 앞이 갈라져 검은 안감이 보인다
	_r(img, ox + 4, oy + 10, 14, 10, SG_COAT)
	_r(img, ox + 4, oy + 20, 4, 10, SG_COAT)
	_r(img, ox + 14, oy + 20, 4, 10, SG_COAT)
	_r(img, ox + 4, oy + 10, 1, 20, SG_COAT_DK)
	_r(img, ox + 17, oy + 10, 1, 20, SG_COAT_DK)
	_r(img, ox + 8, oy + 12, 6, 7, Color("#f4ecd8"))  # 셔츠 앞판
	_r(img, ox + 10, oy + 12, 2, 6, Color("#d8b048"))  # 노란 넥타이
	_r(img, ox + 7, oy + 18, 8, 1, Color("#141216"))  # 벨트
	_px(img, ox + 11, oy + 18, Color("#c8c8cc"))
	_r(img, ox + 7, oy + 20, 1, 9, Color("#24202a"))  # 안감
	_r(img, ox + 14, oy + 20, 1, 9, Color("#24202a"))
	for p: Array in [[5, 13], [6, 22], [15, 24], [16, 14], [9, 15], [5, 27], [13, 11]]:  # 피 얼룩
		_px(img, ox + p[0], oy + p[1], SG_BLOOD)
		_px(img, ox + p[0] + 1, oy + p[1], Color(SG_BLOOD, 0.6))
	# 붉은 밀랍 봉인 + 늘어진 부적 띠
	for sp: Array in [[8, 11, 5], [14, 11, 6], [5, 15, 7], [16, 17, 5]]:
		_r(img, ox + sp[0], oy + sp[1] + 2, 1, sp[2], Color("#d8c8b8"))
		_px(img, ox + sp[0], oy + sp[1] + 3, SG_BLOOD)
		_r(img, ox + sp[0] - 1, oy + sp[1], 3, 2, Color("#b82028"))
		_px(img, ox + sp[0], oy + sp[1], Color("#e04a40"))
	# 왼팔 (흰 소매)
	_r(img, ox + 3, oy + 11, 2, 8, SG_COAT)
	_r(img, ox + 3, oy + 19, 2, 1, SI_SKIN)
	# 얼굴: 피곤한 눈, 이마·뺨의 피
	_r(img, ox + 10, oy + 9, 2, 1, SI_SKIN_DK)
	_r(img, ox + 8, oy + 3, 6, 6, SI_SKIN)
	_r(img, ox + 8, oy + 8, 6, 1, SI_SKIN_DK)
	_r(img, ox + 9, oy + 5, 1, 1, Color("#3a3028"))
	_r(img, ox + 12, oy + 5, 1, 1, Color("#3a3028"))
	_px(img, ox + 9, oy + 6, Color("#8a8070"))
	_px(img, ox + 12, oy + 6, Color("#8a8070"))
	_r(img, ox + 9, oy + 4, 1, 4, Color(SG_BLOOD, 0.85))  # 얼굴을 타고 흐르는 피
	_px(img, ox + 13, oy + 7, SG_BLOOD)
	# 헝클어진 금발 (뻗친 끝)
	_r(img, ox + 7, oy + 1, 8, 3, SI_HAIR)
	_r(img, ox + 7, oy + 4, 1, 4, SI_HAIR)
	_r(img, ox + 14, oy + 4, 1, 4, SI_HAIR_DK)
	for p: Array in [[6, 2], [15, 2], [8, 0], [12, 0], [6, 5], [15, 6]]:
		_px(img, ox + p[0], oy + p[1], SI_HAIR if p[0] < 11 else SI_HAIR_DK)
	_px(img, ox + 10, oy + 1, Color(SG_BLOOD, 0.8))
	# 오른팔 + 긴 도끼창
	var hd := _hand(pose, cx, oy, {"idle": [6, 17, 1.0, -0.15], "ready": [4, 6, -0.6, -1.0], "strike": [10, 12, 1.0, 0.1], "follow": [8, 16, 1.0, 0.6]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	_arm(img, Vector2(cx + 6, oy + 11), hand, SG_COAT, SG_COAT, SG_COAT_DK)
	_px(img, int(hand.x), int(hand.y), SI_SKIN)
	_halberd(img, hand, dir)


## 도끼창: 뒤로 긴 검은 자루, 앞쪽 끝에 초승달 도끼날과 창날
static func _halberd(img: Image, hand: Vector2, dir: Vector2) -> void:
	var tail := hand - dir * 12.0
	var head := hand + dir * 12.0
	_ln(img, tail, head, SG_BLADE)
	_ln(img, tail - dir * 2.0, tail, Color("#4a4448"))  # 뒤 창끝
	_ln(img, head, head + dir * 4.0, Color("#6a6468"))  # 앞 창날
	var nrm := Vector2(-dir.y, dir.x)
	if nrm.y < 0:
		nrm = -nrm
	for k in range(-2, 4):  # 아래로 처진 초승달 도끼날
		var base := head - dir * (k + 2)
		var len := 6 - absi(k - 1)
		for t in len:
			_px(img, int(round(base.x + nrm.x * t)), int(round(base.y + nrm.y * t)), SG_BLADE if t < len - 1 else Color("#5a5458"))
	_px(img, int(round(head.x + nrm.x * 4)), int(round(head.y + nrm.y * 4)), SG_BLOOD)
	_px(img, int(round(head.x - dir.x + nrm.x * 5)), int(round(head.y - dir.y + nrm.y * 5)), SG_BLOOD)


# ───────────────── 쥐는 자 파우스트 ─────────────────

const FG_PLATE := Color("#d8d8dc")
const FG_PLATE_DK := Color("#9a9aa2")
const FG_CLOAK := Color("#141216")


static func _faust_grip(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 바닥까지 끌리는 검은 망토 (뒤)
	for y in range(oy + 10, oy + 34):
		var f := float(y - oy - 10) / 24.0
		var half := int(7 + f * 5)
		_r(img, cx - half, y, half * 2, 1, FG_CLOAK)
	_r(img, cx - 12, oy + 31, 6, 2, Color("#5a1418"))  # 망토 끝의 피
	# 판금 다리 + 붉은 장화
	_r(img, ox + 7, oy + 21, 3, 9, FG_PLATE)
	_r(img, ox + 12, oy + 21, 3, 9, FG_PLATE)
	_r(img, ox + 7, oy + 24, 3, 1, FG_PLATE_DK)
	_r(img, ox + 12, oy + 24, 3, 1, FG_PLATE_DK)
	_r(img, ox + 6, oy + 30, 4, 4, Color("#7a1a1e"))
	_r(img, ox + 12, oy + 30, 4, 4, Color("#7a1a1e"))
	# 몸통: 흰 가슴판(금빛 망치 문장) + 노란 꼰 끈 허리띠
	_r(img, ox + 7, oy + 10, 8, 10, Color("#f0ece4"))
	_r(img, ox + 8, oy + 11, 4, 6, Color("#f4f0e0"))
	_r(img, ox + 8, oy + 11, 4, 1, Color("#d8b048"))
	_r(img, ox + 8, oy + 11, 1, 6, Color("#d8b048"))
	_r(img, ox + 11, oy + 11, 1, 6, Color("#d8b048"))
	_px(img, ox + 9, oy + 13, Color("#b8902a"))
	_px(img, ox + 10, oy + 14, Color("#b8902a"))
	_r(img, ox + 12, oy + 11, 2, 3, Color("#2a2228"))  # 검은 리본 타이
	_r(img, ox + 7, oy + 19, 8, 2, Color("#d8b048"))
	for x in range(ox + 7, ox + 15, 2):
		_px(img, x, oy + 20, Color("#a8802a"))
	for p: Array in [[8, 16], [13, 15], [10, 18], [14, 12]]:  # 피
		_px(img, ox + p[0], oy + p[1], Color("#8a1418"))
	# 붉은 봉인 + 늘어진 부적 띠
	for sp: Array in [[7, 10, 6], [14, 10, 6], [8, 22, 5], [13, 23, 5]]:
		_r(img, ox + sp[0], oy + sp[1] + 2, 1, sp[2], Color("#d8c8b8"))
		_px(img, ox + sp[0], oy + sp[1] + 4, Color("#8a1418"))
		_r(img, ox + sp[0] - 1, oy + sp[1], 3, 2, Color("#b82028"))
	# 왼팔: 핏자국 소매, 손으로 얼굴을 짚는다
	_r(img, ox + 15, oy + 10, 2, 5, Color("#f0ece4"))
	_r(img, ox + 14, oy + 6, 2, 4, Color("#f0ece4"))
	_px(img, ox + 15, oy + 11, Color("#8a1418"))
	_r(img, ox + 13, oy + 6, 2, 2, FA_SKIN)
	_px(img, ox + 13, oy + 7, Color("#8a1418"))
	# 얼굴: 웃는 입, 푸른 눈, 피 범벅
	_r(img, ox + 8, oy + 3, 6, 5, FA_SKIN)
	_r(img, ox + 8, oy + 7, 6, 1, FA_SKIN_DK)
	_px(img, ox + 9, oy + 5, Color("#6a9ac8"))
	_px(img, ox + 12, oy + 5, Color("#6a9ac8"))
	_r(img, ox + 10, oy + 7, 2, 1, Color("#a03038"))
	_r(img, ox + 8, oy + 4, 1, 3, Color(0.55, 0.08, 0.1, 0.85))
	_px(img, ox + 13, oy + 3, Color("#8a1418"))
	# 흰 단발 + 금빛 가닥 + 피
	_r(img, ox + 7, oy + 0, 8, 3, FA_HAIR)
	_r(img, ox + 6, oy + 2, 2, 7, FA_HAIR)
	_r(img, ox + 14, oy + 2, 2, 5, FA_HAIR)
	_r(img, ox + 9, oy + 1, 1, 3, Color("#e0b048"))
	_r(img, ox + 13, oy + 1, 1, 3, Color("#e0b048"))
	_px(img, ox + 7, oy + 1, Color("#a01c20"))
	_px(img, ox + 6, oy + 5, Color("#a01c20"))
	_px(img, ox + 11, oy + 0, Color("#a01c20"))
	# 오른팔(판금) + 가늘고 긴 검
	var hd := _hand(pose, cx, oy, {"idle": [-3, 18, -0.6, 1.0], "ready": [-4, 10, -1.0, 0.2], "strike": [10, 12, 1.0, 0.0], "follow": [9, 15, 1.0, 0.4]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	_arm(img, Vector2(ox + 6, oy + 11), hand, FG_PLATE, FG_PLATE_DK, FG_PLATE_DK)
	_px(img, int(hand.x), int(hand.y), Color("#3a3438"))
	_ln(img, hand - dir * 2.0, hand, Color("#2a2028"))
	_ln(img, hand + dir, hand + dir * 24.0, Color("#3a383c"))
	_ln(img, hand + dir * 2.0, hand + dir * 22.0, Color("#6a686e"))
	for k in [6, 11, 15, 19]:  # 칼날의 피
		var p: Vector2 = hand + dir * float(k)
		_px(img, int(round(p.x)), int(round(p.y)), Color("#9a1a20"))


# ───────────────── 료.고.파. 주방장 료슈 / 조수 그레고르 (도서관 보상 미리보기) ─────────────────

const CH_COAT := Color("#eeeae4")
const CH_COAT_DK := Color("#bab4ac")
const CH_BLOOD := Color("#b0141c")
const CH_BLOOD_DK := Color("#6a0a10")
const RY_HAIR := Color("#141218")
const RY_HAIR_HI := Color("#2e2a36")
const RY_SKIN := Color("#f2dccc")


## 흰 옷 위의 큰 핏자국 (원 덩이 + 흘러내림)
static func _blood_blot(img: Image, x: int, y: int, w: int, h: int) -> void:
	_r(img, x, y, w, h, CH_BLOOD)
	_px(img, x + w, y + 1, CH_BLOOD)
	_px(img, x - 1, y + h - 1, CH_BLOOD_DK)
	_r(img, x + w / 2, y + h, 1, 2, CH_BLOOD_DK)


## 셰프 나이프: 검은 손잡이 + 넓적한 날 (끝이 뾰족), 날에 피
static func _chef_knife(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	if perp.y > 0:
		perp = -perp
	_ln(img, hand - dir * 3.0, hand, Color("#1a1618"))
	var t := 0.0
	while t <= length:
		var k := t / length
		var wdt := 2.6 * (1.0 - pow(k, 3.0))
		var s := 0.0
		while s <= wdt:
			var p := hand + dir * t + perp * s
			var col := Color("#d8dce2") if s < wdt - 0.7 else Color("#ffffff")
			if s < 0.6:
				col = Color("#9aa0a8")
			if k > 0.45 and int(t * 2.0 + s * 3.0) % 4 == 0:
				col = CH_BLOOD
			_px(img, int(round(p.x)), int(round(p.y)), col)
			s += 0.5
		t += 0.5


static func _ryoshu_chef(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 등에 멘 붕대 감은 대태도 (칼집, 비스듬히)
	for i in 22:
		var p := Vector2(ox + 3, oy + 31).lerp(Vector2(ox + 17, oy + 4), float(i) / 21.0)
		_px(img, int(p.x), int(p.y), Color("#1a1618") if i % 3 != 0 else Color("#d8d0c4"))
		_px(img, int(p.x) + 1, int(p.y), Color("#2a2428") if i % 3 != 1 else CH_BLOOD)
	_r(img, ox + 16, oy + 3, 3, 2, CH_BLOOD)  # 칼자루 끝의 붉은 끈
	# 흰 신발 + 바지 (한쪽 다리는 검다)
	_r(img, ox + 6, oy + 31, 4, 3, Color("#e8e4dc"))
	_r(img, ox + 12, oy + 31, 4, 3, Color("#e8e4dc"))
	_r(img, ox + 6, oy + 33, 4, 1, Color("#8a7a5a"))
	_r(img, ox + 12, oy + 33, 4, 1, Color("#8a7a5a"))
	_r(img, ox + 7, oy + 21, 3, 10, CH_COAT)
	_r(img, ox + 12, oy + 21, 3, 10, Color("#16141a"))
	_r(img, ox + 7, oy + 24, 1, 3, CH_BLOOD)
	_r(img, ox + 8, oy + 28, 2, 1, CH_BLOOD_DK)
	# 이중 단추 흰 요리사 옷 (엉덩이까지), 가슴 주머니, 갈색 밑단 테
	_r(img, ox + 5, oy + 10, 12, 12, CH_COAT)
	_r(img, ox + 16, oy + 10, 1, 12, CH_COAT_DK)
	_r(img, ox + 5, oy + 21, 12, 1, Color("#8a6a3a"))
	_r(img, ox + 6, oy + 12, 3, 2, CH_COAT_DK)  # 가슴 주머니
	for y: int in [13, 16, 19]:
		_px(img, ox + 10, oy + y, Color("#6a6460"))
		_px(img, ox + 13, oy + y, Color("#6a6460"))
	_r(img, ox + 8, oy + 9, 6, 2, CH_COAT)  # 높은 깃
	_blood_blot(img, ox + 6, oy + 15, 3, 2)
	_px(img, ox + 12, oy + 11, CH_BLOOD)
	_blood_blot(img, ox + 14, oy + 17, 2, 3)
	# 왼팔 (흰 소매, 갈색 소매 테)
	_r(img, ox + 3, oy + 11, 2, 8, CH_COAT)
	_r(img, ox + 3, oy + 17, 2, 1, Color("#8a6a3a"))
	_px(img, ox + 3, oy + 13, CH_BLOOD)
	_r(img, ox + 3, oy + 19, 2, 1, RY_SKIN)
	# 얼굴: 붉은 눈, 웃는 입, 뺨의 피
	_r(img, ox + 8, oy + 3, 6, 6, RY_SKIN)
	_px(img, ox + 9, oy + 5, Color("#c01818"))
	_px(img, ox + 12, oy + 5, Color("#c01818"))
	_r(img, ox + 10, oy + 7, 2, 1, Color("#7a3a3a"))
	_r(img, ox + 8, oy + 6, 1, 3, CH_BLOOD)  # 얼굴의 피
	_px(img, ox + 9, oy + 7, CH_BLOOD_DK)
	# 검은 단발 (앞머리 + 턱선까지)
	_r(img, ox + 7, oy + 0, 8, 3, RY_HAIR)
	_r(img, ox + 7, oy + 3, 1, 6, RY_HAIR)
	_r(img, ox + 14, oy + 3, 1, 6, RY_HAIR)
	_px(img, ox + 9, oy + 3, RY_HAIR)
	_px(img, ox + 12, oy + 3, RY_HAIR)
	_px(img, ox + 10, oy + 1, RY_HAIR_HI)
	_px(img, ox + 13, oy + 0, RY_HAIR_HI)
	_px(img, ox + 6, oy + 2, RY_HAIR)
	# 오른팔 + 셰프 나이프
	var hd := _hand(pose, cx, oy, {"idle": [6, 15, 1.0, -0.6], "ready": [3, 6, -0.4, -1.0], "strike": [10, 12, 1.0, 0.05], "follow": [8, 17, 1.0, 0.55]})
	var hand: Vector2 = hd[0]
	_arm(img, Vector2(cx + 5, oy + 11), hand, CH_COAT, CH_COAT, CH_COAT_DK)
	_chef_knife(img, hand + (hd[1] as Vector2) * 1.0, hd[1], 10.0)
	_px(img, int(hand.x), int(hand.y), RY_SKIN)


## 큰 클리버: 짧은 검은 손잡이 + 넓은 네모 날 (피 묻음)
static func _cleaver(img: Image, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	if perp.y < 0:
		perp = -perp  # 날은 아래쪽으로
	_ln(img, hand - dir * 3.0, hand, Color("#1a1618"))
	for t in range(0, 11):
		for s in range(0, 7):
			var p := hand + dir * (t + 1.0) + perp * (s - 1.0)
			var col := Color("#9a9ea4")
			if s == 6:
				col = Color("#e0e2e6")
			elif s == 0:
				col = Color("#5a5e64")
			if t > 6 and s > 2 and (t + s) % 3 == 0:
				col = CH_BLOOD
			_px(img, int(round(p.x)), int(round(p.y)), col)


static func _gregor_souschef(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var apron := Color("#5e4a3c")
	var apron_dk := Color("#3e3028")
	var glove := Color("#4a3426")
	# 검은 장화 + 검은 바지
	_r(img, ox + 6, oy + 27, 4, 7, Color("#1e1c1e"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#1e1c1e"))
	_r(img, ox + 6, oy + 27, 4, 1, Color("#3a3638"))
	_r(img, ox + 12, oy + 27, 4, 1, Color("#3a3638"))
	_r(img, ox + 7, oy + 21, 8, 6, Color("#2a282c"))
	for y in range(oy + 23, oy + 27):
		img.set_pixel(ox + 10, y, Color(0, 0, 0, 0))
		img.set_pixel(ox + 11, y, Color(0, 0, 0, 0))
	# 흰 터틀넥 셔츠 (팔·어깨)
	_r(img, ox + 5, oy + 10, 12, 10, CH_COAT)
	_r(img, ox + 9, oy + 8, 4, 2, CH_COAT)
	# 갈색 가죽 앞치마 (가슴 ~ 무릎), 멜빵, 점선 바느질, 주머니, 피
	_r(img, ox + 7, oy + 12, 8, 14, apron)
	_r(img, ox + 14, oy + 12, 1, 14, apron_dk)
	_px(img, ox + 6, oy + 10, apron_dk)
	_px(img, ox + 7, oy + 11, apron_dk)
	_px(img, ox + 15, oy + 10, apron_dk)
	_px(img, ox + 14, oy + 11, apron_dk)
	for y in range(oy + 13, oy + 25, 2):
		_px(img, ox + 7, y, Color("#b8ac98"))
		_px(img, ox + 14, y, Color("#b8ac98"))
	_r(img, ox + 9, oy + 19, 4, 1, Color("#b8ac98"))
	_r(img, ox + 9, oy + 22, 4, 1, apron_dk)
	for p: Array in [[8, 14], [11, 16], [12, 13], [9, 21], [13, 24], [8, 25]]:
		_px(img, ox + p[0], oy + p[1], CH_BLOOD_DK)
	_r(img, ox + 10, oy + 16, 1, 3, CH_BLOOD)
	# 왼팔: 두꺼운 가죽 장갑 (허리에)
	_r(img, ox + 3, oy + 11, 2, 5, CH_COAT)
	_r(img, ox + 2, oy + 16, 4, 4, glove)
	_px(img, ox + 3, oy + 17, CH_BLOOD_DK)
	# 얼굴: 안경, 수염 자국, 담배
	_r(img, ox + 8, oy + 3, 6, 6, GR_SKIN)
	_r(img, ox + 8, oy + 7, 6, 2, Color("#c8a488"))
	_r(img, ox + 9, oy + 5, 2, 1, Color("#8a8e96"))  # 안경테
	_r(img, ox + 12, oy + 5, 2, 1, Color("#8a8e96"))
	_px(img, ox + 11, oy + 5, Color("#5a5e66"))
	_px(img, ox + 10, oy + 5, Color("#3a2a20"))
	_px(img, ox + 13, oy + 5, Color("#3a2a20"))
	_r(img, ox + 13, oy + 8, 3, 1, Color("#f0ece4"))  # 담배
	_px(img, ox + 16, oy + 8, Color("#ff8a3a"))
	_px(img, ox + 9, oy + 7, CH_BLOOD)
	# 헝클어진 갈색 머리 (뒤로 짧게 묶음)
	_r(img, ox + 7, oy + 0, 8, 3, GR_HAIR)
	_r(img, ox + 7, oy + 3, 1, 4, GR_HAIR)
	_r(img, ox + 5, oy + 4, 2, 4, GR_HAIR)
	_px(img, ox + 6, oy + 1, GR_HAIR)
	_px(img, ox + 15, oy + 2, GR_HAIR)
	_px(img, ox + 9, oy + 3, GR_HAIR)
	_px(img, ox + 13, oy + 3, GR_HAIR)
	_px(img, ox + 10, oy + 0, GR_HAIR_HI)
	_px(img, ox + 12, oy + 1, CH_BLOOD_DK)
	# 오른팔 (흰 소매 + 가죽 장갑) + 클리버
	var hd := _hand(pose, cx, oy, {"idle": [4, 18, 0.7, 0.9], "ready": [4, 3, 0.2, -1.0], "strike": [10, 13, 1.0, 0.5], "follow": [8, 18, 0.5, 1.0]})
	var hand: Vector2 = hd[0]
	_arm(img, Vector2(cx + 5, oy + 11), hand, CH_COAT, glove, glove.darkened(0.3))
	_cleaver(img, hand, hd[1])
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, glove)


# ───────────────── N사 중간망치 돈키호테 ─────────────────

const MH_PLATE := Color("#8a8070")
const MH_PLATE_DK := Color("#5a5248")
const MH_PLATE_HI := Color("#b0a898")
const MH_CAPE := Color("#4a1014")
const MH_CAPE_DK := Color("#2a080a")
const MH_SEAL := Color("#b82028")
const MH_TAG := Color("#ddd0c0")
const MH_HAIR := Color("#f0c440")
const MH_HAIR_DK := Color("#d0882a")
const MH_SKIN := Color("#f2dcc8")
const MH_BLOOD := Color("#8a1418")


## 큰 망치: 긴 검은 자루 + 검붉은 상자 머리(쇠 띠 두 줄, 피 얼룩)
static func _big_hammer(img: Image, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 4.0, hand + dir * 20.0, Color("#241e22"))
	_ln(img, hand - dir * 4.0 + perp * 0.6, hand + dir * 20.0 + perp * 0.6, Color("#3a3236"))
	_px(img, int(round((hand - dir * 5.0).x)), int(round((hand - dir * 5.0).y)), Color("#6a6468"))  # 자루 끝 쇠
	var c := hand + dir * 24.0
	var u := -4.0
	while u <= 4.0:
		var v := -6.5
		while v <= 6.5:
			var p := c + dir * u + perp * v
			var col := Color("#3a1a1c")
			if absf(v) > 5.9 or absf(u) > 3.5:
				col = Color("#1a0c0e")
			elif absf(v - 2.5) < 0.5 or absf(v + 2.5) < 0.5:
				col = Color("#6a6468")  # 쇠 띠
			elif int(absf(u * 3.0 + v * 5.0)) % 7 == 0:
				col = Color("#8a1418")
			_px(img, int(round(p.x)), int(round(p.y)), col)
			v += 0.5
		u += 0.5


static func _dq_mittel(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 11, -0.75, -1.0], "ready": [3, 4, -0.45, -1.0], "strike": [8, 14, 1.0, 0.55], "follow": [9, 13, 1.0, 0.1]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	var behind := pose == "idle" or pose == "ready"
	if behind:  # 어깨 너머로 멘 망치는 몸 뒤에
		_big_hammer(img, hand, dir)
	# 검붉은 망토 (뒤, 무릎 아래까지)
	for y in range(oy + 9, oy + 31):
		var f := float(y - oy - 9) / 22.0
		var half := int(6 + f * 4)
		_r(img, cx - half - 1, y, half * 2, 1, MH_CAPE if (y + int(f * 3.0)) % 5 != 0 else MH_CAPE_DK)
	# 판금 다리 + 장화
	_r(img, ox + 7, oy + 21, 3, 9, MH_PLATE)
	_r(img, ox + 12, oy + 21, 3, 9, MH_PLATE)
	_r(img, ox + 7, oy + 25, 3, 1, MH_PLATE_DK)
	_r(img, ox + 12, oy + 25, 3, 1, MH_PLATE_DK)
	_r(img, ox + 6, oy + 30, 4, 4, MH_PLATE_DK)
	_r(img, ox + 12, oy + 30, 5, 4, MH_PLATE_DK)
	_r(img, ox + 6, oy + 30, 4, 1, MH_PLATE_HI)
	_r(img, ox + 12, oy + 30, 5, 1, MH_PLATE_HI)
	# 몸통: 회갈색 판금 + 흰 망치·못 문장
	_r(img, ox + 6, oy + 9, 10, 12, MH_PLATE)
	_r(img, ox + 6, oy + 9, 1, 12, MH_PLATE_DK)
	_r(img, ox + 15, oy + 9, 1, 12, MH_PLATE_DK)
	_r(img, ox + 6, oy + 15, 10, 1, MH_PLATE_DK)
	_r(img, ox + 9, oy + 10, 4, 1, Color("#e8e4dc"))
	_r(img, ox + 10, oy + 10, 1, 6, Color("#e8e4dc"))
	_r(img, ox + 9, oy + 13, 3, 1, Color("#e8e4dc"))
	_r(img, ox + 6, oy + 19, 10, 2, MH_PLATE_DK)  # 허리
	# 붉은 밀랍 봉인 + 늘어진 흰 부적 띠 (어깨·가슴·허리)
	for sp: Array in [[6, 9, 6], [9, 16, 7], [13, 15, 6], [15, 9, 5], [8, 22, 6]]:
		_r(img, ox + sp[0], oy + sp[1] + 2, 1, sp[2], MH_TAG)
		_px(img, ox + sp[0], oy + sp[1] + 4, MH_BLOOD)
		_r(img, ox + sp[0] - 1, oy + sp[1], 3, 2, MH_SEAL)
		_px(img, ox + sp[0], oy + sp[1], Color("#e04048"))
	for p: Array in [[7, 12], [14, 18], [12, 11], [8, 26]]:  # 피
		_px(img, ox + p[0], oy + p[1], MH_BLOOD)
	# 왼팔 (판금, 옆구리)
	_r(img, ox + 4, oy + 10, 2, 8, MH_PLATE)
	_r(img, ox + 4, oy + 17, 2, 2, MH_PLATE_DK)
	# 창살 달린 투구 깃 (턱 아래)
	_r(img, ox + 7, oy + 7, 8, 3, Color("#9a9aa0"))
	for x in range(ox + 8, ox + 15, 2):
		_px(img, x, oy + 8, Color("#1a1618"))
	# 얼굴: 호박색 눈, 웃는 입, 피
	_r(img, ox + 8, oy + 2, 6, 5, MH_SKIN)
	_px(img, ox + 9, oy + 4, Color("#c08a28"))
	_px(img, ox + 12, oy + 4, Color("#c08a28"))
	_px(img, ox + 9, oy + 3, Color("#2a2028"))
	_px(img, ox + 12, oy + 3, Color("#2a2028"))
	_r(img, ox + 10, oy + 6, 2, 1, Color("#a03038"))
	_px(img, ox + 8, oy + 5, Color(0.6, 0.1, 0.1, 0.85))
	_px(img, ox + 13, oy + 6, Color(0.6, 0.1, 0.1, 0.85))
	# 헝클어진 금발 (주황 얼룩)
	_r(img, ox + 7, oy - 1, 8, 3, MH_HAIR)
	_r(img, ox + 6, oy + 1, 2, 6, MH_HAIR)
	_r(img, ox + 14, oy + 1, 2, 5, MH_HAIR)
	_px(img, ox + 8, oy + 2, MH_HAIR)
	_px(img, ox + 11, oy + 2, MH_HAIR)
	_px(img, ox + 5, oy + 3, MH_HAIR)
	_px(img, ox + 16, oy + 2, MH_HAIR)
	for p: Array in [[9, -1], [13, 0], [6, 4], [15, 3], [11, 0]]:
		_px(img, ox + p[0], oy + p[1], MH_HAIR_DK)
	_px(img, ox + 7, oy + 0, Color("#a01c20"))
	# 오른팔 (판금) + 망치
	_arm(img, Vector2(ox + 15, oy + 10), hand, MH_PLATE, MH_PLATE_HI, MH_PLATE_DK)
	if not behind:
		_big_hammer(img, hand, dir)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, MH_PLATE_DK)  # 건틀릿


# ───────────────── N사 큰 망치 뫼르소 ─────────────────

const GH_PLATE := Color("#c8c8cc")
const GH_PLATE_DK := Color("#7a7a84")
const GH_CAPE := Color("#9a1a1e")
const GH_CAPE_DK := Color("#4a0a0c")
const GH_INNER := Color("#141012")
const GH_MAIL := Color("#8a2a28")
const GH_SKIN := Color("#d8b0a0")
const GH_GREEN := Color("#5af060")


## 거대한 못: 손 쪽 끝에 넓적한 못대가리, 붉은 천을 감은 굵은 쇠 몸대, 반대쪽 끝은 뾰족하게 좁아진다
static func _giant_nail(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	# 못대가리 (손 뒤쪽, 몸대에 직각인 넓은 판)
	var hc := hand - dir * 4.0
	var v := -4.5
	while v <= 4.5:
		for u: float in [-1.0, -0.5, 0.0, 0.5]:
			var p := hc + dir * u + perp * v
			_px(img, int(round(p.x)), int(round(p.y)), Color("#2a2a30") if absf(v) > 3.8 or u < -0.6 else Color("#7a7a84"))
		v += 0.5
	# 몸대: 굵기 3 → 끝으로 갈수록 좁아짐, 가운데 붉은 천 감김
	var t := -3.0
	while t <= length:
		var k := clampf((t - length * 0.7) / (length * 0.3), 0.0, 1.0)
		var half := 1.5 * (1.0 - k) + 0.2
		var w := -half
		while w <= half:
			var p := hand + dir * t + perp * w
			var col := Color("#4a4a52")
			if w > half - 0.6:
				col = Color("#9a9aa4")
			elif w < -half + 0.6:
				col = Color("#1e1c22")
			if t > length * 0.15 and t < length * 0.6 and int(t) % 3 != 2:
				col = Color("#b01c24") if w > -half + 0.6 else Color("#5a0c10")
			_px(img, int(round(p.x)), int(round(p.y)), col)
			w += 0.5
		t += 0.5
	var tip := hand + dir * (length + 1.0)
	_px(img, int(round(tip.x)), int(round(tip.y)), Color("#c8c8d0"))


static func _me_gross(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	# 손 위치·망치 방향·자루 길이
	var tbl := {"idle": [0, 14, 0.0, 1.0, 18.0], "ready": [-6, 11, -1.0, 0.15, 24.0], "strike": [9, 12, 1.0, 0.0, 30.0], "follow": [8, 14, 1.0, 0.3, 28.0]}
	var row: Array = tbl.get(pose, tbl["idle"])
	var hand := Vector2(cx + int(row[0]), oy + int(row[1]))
	var dir := Vector2(float(row[2]), float(row[3])).normalized()
	var length := float(row[4])
	# 바닥까지 퍼지는 큰 망토 (붉은 겉, 검은 안)
	for y in range(oy + 8, oy + 34):
		var f := float(y - oy - 8) / 26.0
		var half := int(8 + f * 5 + (3.0 if y > oy + 30 else 0.0))
		_r(img, cx - half, y, half * 2 + 1, 1, GH_CAPE if (y % 6) != 0 else GH_CAPE_DK)
		_r(img, cx - half + 3, y, half * 2 - 5, 1, GH_INNER)
	if pose == "ready":
		_giant_nail(img, hand, dir, length)
	# 판금 다리 (망토 안)
	_r(img, ox + 7, oy + 21, 3, 11, GH_PLATE)
	_r(img, ox + 12, oy + 21, 3, 11, GH_PLATE)
	_r(img, ox + 7, oy + 26, 3, 1, GH_PLATE_DK)
	_r(img, ox + 12, oy + 26, 3, 1, GH_PLATE_DK)
	_r(img, ox + 6, oy + 31, 4, 3, GH_PLATE_DK)
	_r(img, ox + 12, oy + 31, 4, 3, GH_PLATE_DK)
	_px(img, ox + 8, oy + 28, GH_CAPE)
	_px(img, ox + 13, oy + 29, GH_CAPE)
	# 몸통: 은빛 판금, 어깨 갑옷, 붉은 봉인·부적 띠
	_r(img, ox + 5, oy + 10, 12, 11, GH_PLATE)
	_r(img, ox + 5, oy + 10, 12, 1, Color("#e8e8ec"))
	_r(img, ox + 10, oy + 11, 2, 10, GH_PLATE_DK)
	_r(img, ox + 3, oy + 9, 4, 4, GH_PLATE)
	_r(img, ox + 15, oy + 9, 4, 4, GH_PLATE)
	_r(img, ox + 3, oy + 12, 4, 1, GH_PLATE_DK)
	_r(img, ox + 15, oy + 12, 4, 1, GH_PLATE_DK)
	for sp: Array in [[2, 13, 6], [19, 13, 6], [7, 21, 5], [14, 22, 5]]:
		_r(img, ox + sp[0], oy + sp[1] + 2, 1, sp[2], Color("#ddd0c0"))
		_px(img, ox + sp[0], oy + sp[1] + 4, Color("#8a1418"))
		_r(img, ox + sp[0] - 1, oy + sp[1], 3, 2, Color("#b82028"))
	# 붉은 사슬 목도리
	_r(img, ox + 6, oy + 7, 10, 3, GH_MAIL)
	for x in range(ox + 6, ox + 16, 2):
		_px(img, x, oy + 8, Color("#5a1418"))
	_r(img, ox + 10, oy + 10, 2, 3, GH_MAIL)
	# 얼굴: 흉터, 오른쪽 아래 초록빛 방독 마스크
	_r(img, ox + 8, oy + 2, 6, 5, GH_SKIN)
	_px(img, ox + 9, oy + 4, Color("#2a2028"))
	_px(img, ox + 9, oy + 3, Color("#a06a60"))
	_px(img, ox + 11, oy + 2, Color("#a06a60"))
	_r(img, ox + 11, oy + 4, 3, 3, Color("#3a3a40"))
	_px(img, ox + 12, oy + 5, GH_GREEN)
	_px(img, ox + 11, oy + 4, GH_GREEN)
	_px(img, ox + 13, oy + 6, Color("#2ab040"))
	# 짧은 검은 머리 + 이마를 덮은 은빛 투구 조각
	_r(img, ox + 7, oy - 1, 8, 3, Color("#1a1618"))
	_r(img, ox + 7, oy + 1, 1, 5, Color("#1a1618"))
	_r(img, ox + 14, oy + 1, 1, 4, Color("#1a1618"))
	_r(img, ox + 10, oy - 1, 4, 3, GH_PLATE)
	_px(img, ox + 11, oy, Color("#8a1418"))
	# 팔·건틀릿 + 망치
	if pose == "idle":  # 팔짱 끼고 거꾸로 세운 거대한 못의 대가리를 짚는다 (끝은 바닥에)
		_giant_nail(img, hand, dir, length)
		_r(img, ox + 5, oy + 13, 12, 3, GH_PLATE)
		_r(img, ox + 5, oy + 15, 12, 1, GH_PLATE_DK)
		_r(img, ox + 9, oy + 12, 4, 2, Color("#e8e8ec"))
	else:
		_arm(img, Vector2(ox + 16, oy + 11), hand, GH_PLATE, GH_PLATE, GH_PLATE_DK)
		_arm(img, Vector2(ox + 6, oy + 11), hand - dir * 4.0, GH_PLATE, GH_PLATE, GH_PLATE_DK)
		if pose != "ready":
			_giant_nail(img, hand, dir, length)
		_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 2, GH_PLATE_DK)


# ───────────────── N사 작은 망치 히스클리프 ─────────────────

const KH_WHITE := Color("#e4e0d8")
const KH_WHITE_DK := Color("#a8a49c")
const KH_MAIL := Color("#8a8a90")
const KH_HAIR := Color("#5a3420")
const KH_HAIR_RED := Color("#a02a20")
const KH_SKIN := Color("#ecd2c0")
const KH_BLOOD := Color("#8a2418")


## 작은 망치: 검은 자루 + 피 묻은 상자 머리(쇠 띠)
static func _small_hammer(img: Image, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 3.0, hand + dir * 14.0, Color("#241e22"))
	var c := hand + dir * 17.0
	var u := -3.0
	while u <= 3.0:
		var v := -4.5
		while v <= 4.5:
			var p := c + dir * u + perp * v
			var col := Color("#4a2a26")
			if absf(v) > 3.9 or absf(u) > 2.5:
				col = Color("#1a1012")
			elif absf(v - 1.5) < 0.5:
				col = Color("#6a6468")
			elif int(absf(u * 3.0 + v * 4.0)) % 5 == 0:
				col = KH_BLOOD
			_px(img, int(round(p.x)), int(round(p.y)), col)
			v += 0.5
		u += 0.5


static func _hc_klein(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [5, 9, -0.8, -0.7], "ready": [2, 3, -0.5, -1.0], "strike": [8, 14, 1.0, 0.6], "follow": [9, 13, 1.0, 0.15]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	var behind := pose == "idle" or pose == "ready"
	if behind:
		_small_hammer(img, hand, dir)
	# 검은 장화 + 피 묻은 흰 바지
	_r(img, ox + 6, oy + 28, 4, 6, Color("#2a2426"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#2a2426"))
	_r(img, ox + 6, oy + 29, 4, 1, Color("#4a4044"))
	_r(img, ox + 12, oy + 30, 4, 1, Color("#4a4044"))
	_r(img, ox + 7, oy + 20, 3, 8, KH_WHITE)
	_r(img, ox + 12, oy + 20, 3, 8, KH_WHITE)
	_r(img, ox + 9, oy + 20, 1, 8, KH_WHITE_DK)
	for p: Array in [[7, 23], [13, 25], [8, 26], [14, 21]]:
		_px(img, ox + p[0], oy + p[1], KH_BLOOD)
	# 몸통: 흰 누빔 옷 + 흰 가슴판(망치·못 문장) + 허리띠
	_r(img, ox + 5, oy + 9, 12, 12, KH_WHITE)
	_r(img, ox + 6, oy + 10, 10, 8, Color("#d0ccc2"))
	_r(img, ox + 6, oy + 10, 10, 1, KH_WHITE_DK)
	_ln(img, Vector2(ox + 9, oy + 12), Vector2(ox + 13, oy + 16), Color("#3a3438"))
	_ln(img, Vector2(ox + 13, oy + 12), Vector2(ox + 9, oy + 16), Color("#3a3438"))
	_r(img, ox + 12, oy + 11, 3, 1, Color("#3a3438"))
	_r(img, ox + 5, oy + 18, 12, 2, Color("#3a3438"))
	_px(img, ox + 9, oy + 19, Color("#8a8a90"))
	# 붉은 봉인 + 부적 띠 (가슴 왼쪽)
	_r(img, ox + 7, oy + 11, 1, 7, Color("#ddd0c0"))
	_r(img, ox + 6, oy + 10, 3, 2, Color("#b82028"))
	_px(img, ox + 7, oy + 14, KH_BLOOD)
	_px(img, ox + 11, oy + 17, KH_BLOOD)
	_px(img, ox + 15, oy + 13, KH_BLOOD)
	# 사슬 무늬 소매 (왼팔) + 왼손의 못
	_r(img, ox + 3, oy + 10, 2, 8, KH_MAIL)
	for y in range(oy + 10, oy + 18, 2):
		_px(img, ox + 3, y, Color("#c8c8cc"))
	_r(img, ox + 3, oy + 18, 2, 2, KH_WHITE)
	_ln(img, Vector2(ox + 4, oy + 19), Vector2(ox - 3, oy + 15), Color("#2a2628"))
	_px(img, ox - 4, oy + 15, Color("#8a8a90"))
	# 목깃 + 얼굴 (찡그림)
	_r(img, ox + 7, oy + 7, 8, 2, KH_WHITE)
	_r(img, ox + 8, oy + 2, 6, 5, KH_SKIN)
	_r(img, ox + 9, oy + 4, 1, 1, Color("#2a2028"))
	_r(img, ox + 12, oy + 4, 1, 1, Color("#2a2028"))
	_px(img, ox + 9, oy + 3, Color("#3a2418"))
	_px(img, ox + 12, oy + 3, Color("#3a2418"))
	_px(img, ox + 11, oy + 6, Color("#8a5a50"))
	_px(img, ox + 13, oy + 5, Color(0.6, 0.12, 0.1, 0.8))
	# 헝클어진 갈색 머리 (끝이 붉다)
	_r(img, ox + 7, oy - 1, 8, 3, KH_HAIR)
	_r(img, ox + 6, oy + 1, 2, 5, KH_HAIR)
	_r(img, ox + 14, oy + 1, 2, 5, KH_HAIR)
	_r(img, ox + 9, oy + 1, 3, 1, KH_HAIR)
	for p: Array in [[6, 5], [7, 6], [14, 5], [15, 4], [10, 2]]:
		_px(img, ox + p[0], oy + p[1], KH_HAIR_RED)
	_px(img, ox + 8, oy - 1, Color("#7a4a30"))
	# 오른팔(사슬 소매) + 망치
	_arm(img, Vector2(ox + 16, oy + 10), hand, KH_MAIL, KH_WHITE, KH_WHITE_DK)
	if not behind:
		_small_hammer(img, hand, dir)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, KH_WHITE)


# ───────────────── N사 중간 망치 로쟈 ─────────────────

const RM_PLATE := Color("#5a5458")
const RM_PLATE_HI := Color("#8a8288")
const RM_MAIL := Color("#c8c0b8")
const RM_HAIR := Color("#8a5a3a")
const RM_HAIR_RED := Color("#9a2a22")
const RM_SKIN := Color("#f2dcd0")


## 기계식 망치: 검은 자루 + 길쭉한 상자 머리(앞쪽에 집게 모양 돌기)
static func _mech_hammer(img: Image, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 3.0, hand + dir * 12.0, Color("#241e22"))
	var c := hand + dir * 17.0
	var u := -5.0
	while u <= 5.0:
		var v := -3.5
		while v <= 3.5:
			var p := c + dir * u + perp * v
			var col := Color("#3a2224")
			if absf(v) > 2.9 or absf(u) > 4.5:
				col = Color("#140c0e")
			elif absf(u) < 0.6 or absf(u - 3.0) < 0.5:
				col = Color("#6a6468")
			elif int(absf(u * 3.0 + v * 4.0)) % 4 == 0:
				col = Color("#8a1418")
			_px(img, int(round(p.x)), int(round(p.y)), col)
			v += 0.5
		u += 0.5
	# 머리 끝의 집게 돌기 (자루와 같은 방향으로 두 갈래)
	for side: float in [-2.5, 2.5]:
		_ln(img, c + dir * 5.0 + perp * side, c + dir * 8.0 + perp * side, Color("#1a1416"))
	_ln(img, c + dir * 8.0 + perp * 2.5, c + dir * 8.0 + perp * 0.5, Color("#1a1416"))


static func _ro_mittel(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 19, 0.6, 1.0], "ready": [2, 4, -0.5, -1.0], "strike": [8, 14, 1.0, 0.6], "follow": [9, 13, 1.0, 0.1]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	if pose == "ready":
		_mech_hammer(img, hand, dir)
	# 긴 머리 (뒤, 허리까지)
	_r(img, ox + 5, oy + 2, 12, 16, RM_HAIR)
	for y in range(oy + 8, oy + 18, 3):
		_px(img, ox + 5, y, RM_HAIR_RED)
		_px(img, ox + 16, y + 1, RM_HAIR_RED)
	# 장화 + 사슬 무늬 다리 + 무릎 보호대
	_r(img, ox + 6, oy + 29, 4, 5, Color("#5a3a2a"))
	_r(img, ox + 12, oy + 29, 4, 5, Color("#5a3a2a"))
	_r(img, ox + 6, oy + 31, 4, 1, Color("#3a2418"))
	_r(img, ox + 12, oy + 31, 4, 1, Color("#3a2418"))
	_r(img, ox + 7, oy + 20, 3, 9, RM_MAIL)
	_r(img, ox + 12, oy + 20, 3, 9, RM_MAIL)
	for y in range(oy + 20, oy + 29, 2):
		_px(img, ox + 8, y, Color("#6a6260"))
		_px(img, ox + 13, y + 1, Color("#6a6260"))
	_r(img, ox + 7, oy + 23, 3, 3, RM_PLATE)
	_r(img, ox + 12, oy + 23, 3, 3, RM_PLATE)
	_px(img, ox + 8, oy + 24, RM_PLATE_HI)
	_px(img, ox + 13, oy + 24, RM_PLATE_HI)
	# 몸통: 검회색 판금 + 어깨에 박힌 못
	_r(img, ox + 5, oy + 9, 12, 11, RM_PLATE)
	_r(img, ox + 6, oy + 10, 10, 1, RM_PLATE_HI)
	_r(img, ox + 6, oy + 18, 10, 2, Color("#3a3438"))
	_r(img, ox + 3, oy + 8, 4, 4, RM_PLATE)
	_r(img, ox + 15, oy + 8, 4, 4, RM_PLATE)
	for nl: Array in [[3, 7], [18, 7], [2, 13], [19, 14]]:  # 못: 머리 + 몸대
		_r(img, ox + nl[0] - 1, oy + nl[1] - 2, 3, 1, Color("#2a2628"))
		_r(img, ox + nl[0], oy + nl[1] - 1, 1, 4, Color("#4a4448"))
	# 붉은 봉인 + 부적 띠
	for sp: Array in [[8, 11, 7], [13, 10, 6], [11, 17, 6]]:
		_r(img, ox + sp[0], oy + sp[1] + 2, 1, sp[2], Color("#ddd0c0"))
		_px(img, ox + sp[0], oy + sp[1] + 4, Color("#8a1418"))
		_r(img, ox + sp[0] - 1, oy + sp[1], 3, 2, Color("#b82028"))
	# 왼팔 (사슬 소매)
	_r(img, ox + 3, oy + 12, 2, 7, RM_MAIL)
	_r(img, ox + 3, oy + 19, 2, 2, RM_PLATE)
	# 목 누빔 천 + 얼굴 (졸린 푸른 눈)
	_r(img, ox + 7, oy + 7, 8, 2, Color("#d8d0c4"))
	_r(img, ox + 8, oy + 2, 6, 5, RM_SKIN)
	_r(img, ox + 9, oy + 4, 1, 1, Color("#4a7ac8"))
	_r(img, ox + 12, oy + 4, 1, 1, Color("#4a7ac8"))
	_r(img, ox + 9, oy + 3, 1, 1, Color("#6a4a3a"))
	_r(img, ox + 12, oy + 3, 1, 1, Color("#6a4a3a"))
	_px(img, ox + 10, oy + 6, Color(0.6, 0.15, 0.15, 0.7))
	# 앞머리 (가운데 가르마) + 얼굴 옆으로 흘러내리는 머리
	_r(img, ox + 7, oy - 1, 8, 3, RM_HAIR)
	_px(img, ox + 11, oy, Color("#6a3a24"))
	_r(img, ox + 6, oy + 1, 2, 12, RM_HAIR)
	_r(img, ox + 14, oy + 1, 2, 9, RM_HAIR)
	_px(img, ox + 6, oy + 11, RM_HAIR_RED)
	_px(img, ox + 7, oy + 9, RM_HAIR_RED)
	# 오른팔 (판금) + 망치
	_arm(img, Vector2(ox + 16, oy + 10), hand, RM_PLATE, RM_MAIL, RM_PLATE)
	if pose != "ready":
		_mech_hammer(img, hand, dir)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, RM_PLATE_HI)


# ───────────────── 로보토미 E.G.O::여우비 히스클리프 ─────────────────

const SS_COAT := Color("#7a5a36")
const SS_COAT_HI := Color("#94704a")
const SS_COAT_DK := Color("#4a3420")
const SS_TEAL := Color("#2a5654")
const SS_OLIVE := Color("#7a6e3a")
const SS_RIB := Color("#141618")
const SS_HAIR := Color("#4a2c1c")
const SS_SKIN := Color("#e6ccbc")


## 등 뒤에 펼친 찢어진 우산: 반타원 덮개(청록·올리브 얼룩), 검은 살, 아래 가장자리의 찢긴 자국과 구멍
static func _open_umbrella(img: Image, c: Vector2, rx: float, ry: float) -> void:
	for yy in range(int(c.y - ry), int(c.y) + 1):
		for xx in range(int(c.x - rx), int(c.x + rx) + 1):
			var dx := (xx - c.x) / rx
			var dy := (yy - c.y) / ry
			var r2 := dx * dx + dy * dy
			if r2 > 1.0:
				continue
			# 아래쪽 가장자리: 살 사이가 찢겨 들쭉날쭉
			var ang := atan2(-(yy - c.y), xx - c.x)
			var tear := absf(sin(ang * 4.0))
			if dy > -0.28 and tear > 0.55 and int(xx * 7 + yy * 3) % 3 != 0:
				continue
			var col := SS_TEAL
			var n := int(absf(xx * 13 + yy * 7 + (xx * yy) % 5)) % 9
			if n < 3:
				col = SS_OLIVE
			elif n == 4:
				col = SS_TEAL.darkened(0.35)
			if r2 > 0.82:
				col = SS_RIB
			# 구멍
			if (xx * 5 + yy * 11) % 23 == 0 and r2 < 0.7:
				continue
			_px(img, xx, yy, col)
	# 살 (가운데에서 퍼짐)
	for k in 7:
		var a := PI * (0.08 + 0.84 * k / 6.0)
		_ln(img, c, c + Vector2(cos(a) * rx, -sin(a) * ry), SS_RIB)
	_px(img, int(c.x), int(c.y - ry) - 1, SS_RIB)


## 창처럼 쥔 접은 우산: 손잡이(손 뒤) → 접힌 덮개(굵다가 가늘어짐, 은빛·청록·올리브) → 검은 끝
static func _umbrella_spear(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 5.0, hand + dir * 3.0, SS_RIB)
	var t := 3.0
	while t <= length:
		var k := (t - 3.0) / (length - 3.0)
		var half := 2.6 * (1.0 - k) + 0.3
		var w := -half
		while w <= half:
			var p := hand + dir * t + perp * w
			var col := Color("#b8c0c0")
			var n := int(absf(t * 1.7 + w * 3.0)) % 7
			if n < 2:
				col = SS_TEAL
			elif n == 3:
				col = SS_OLIVE
			if w > half - 0.6:
				col = Color("#e4ecea")
			elif w < -half + 0.6:
				col = SS_RIB
			_px(img, int(round(p.x)), int(round(p.y)), col)
			w += 0.5
		t += 0.5
	_ln(img, hand + dir * length, hand + dir * (length + 6.0), SS_RIB)


static func _hc_sunshower(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [7, 18, 1.0, -0.5], "ready": [2, 14, 1.0, -0.15], "strike": [10, 13, 1.0, 0.0], "follow": [8, 11, 0.6, -1.0]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 등 뒤 펼친 우산 (공격 땐 조금 기울어 따라온다)
	var uc := Vector2(cx - 1, oy + 10) if pose != "strike" else Vector2(cx - 5, oy + 11)
	_open_umbrella(img, uc, 19.0, 15.0)
	# 갈색 장화
	_r(img, ox + 6, oy + 28, 4, 6, Color("#5a3a22"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#5a3a22"))
	_r(img, ox + 6, oy + 33, 5, 1, Color("#2a1a10"))
	_r(img, ox + 12, oy + 33, 5, 1, Color("#2a1a10"))
	# 해진 우비: 어깨에서 무릎까지 넓게 퍼지고 밑단이 찢어짐
	for y in range(oy + 8, oy + 29):
		var t := float(y - oy - 8) / 20.0
		var half := int(round(5.0 + t * 4.0))
		for x in range(cx - half, cx + half + 1):
			if y > oy + 25 and (x * 3 + y) % 4 == 0:
				continue
			var col := SS_COAT
			var hsh := (x * 73 + y * 151 + x * y * 7) % 17
			if x == cx - half or hsh == 0 or (x == cx - 1 and y > oy + 12):
				col = SS_COAT_DK
			elif x == cx + half or hsh == 5:
				col = SS_COAT_HI
			_px(img, x, y, col)
	# 찢긴 밑단 자락
	for p: Array in [[-8, 29], [-5, 30], [-1, 29], [4, 30], [8, 29]]:
		_px(img, cx + p[0], oy + p[1], SS_COAT_DK)
	# 빗물 자국 (흰 물결 선)
	for p: Array in [[-4, 17], [-3, 18], [3, 22], [4, 21], [-6, 24]]:
		_px(img, cx + p[0], oy + p[1], Color(0.92, 0.94, 0.9, 0.7))
	# 고깔 (머리를 감싸고 뒤로)
	_r(img, ox + 5, oy - 2, 12, 10, SS_COAT)
	_r(img, ox + 4, oy, 1, 8, SS_COAT_DK)
	_r(img, ox + 17, oy, 1, 8, SS_COAT_DK)
	_r(img, ox + 6, oy - 3, 10, 1, SS_COAT_DK)
	_r(img, ox + 7, oy + 1, 8, 7, SS_COAT_DK)
	_px(img, ox + 14, oy - 1, Color("#2a1a10"))
	# 얼굴 (찡그림) + 왼뺨 상처
	_r(img, ox + 8, oy + 2, 6, 5, SS_SKIN)
	_r(img, ox + 7, oy + 1, 8, 2, SS_HAIR)
	_px(img, ox + 7, oy + 3, SS_HAIR)
	_px(img, ox + 8, oy + 3, SS_HAIR)
	_px(img, ox + 12, oy + 3, SS_HAIR)
	_px(img, ox + 9, oy + 4, Color("#2a2028"))
	_px(img, ox + 12, oy + 4, Color("#2a2028"))
	_px(img, ox + 11, oy + 6, Color("#8a5a50"))
	_px(img, ox + 8, oy + 5, Color("#b02a22"))
	_px(img, ox + 9, oy + 6, Color("#b02a22"))
	# 검은 셔츠 깃 + 흰 넥타이
	_r(img, ox + 9, oy + 7, 4, 3, Color("#1a1618"))
	_r(img, ox + 10, oy + 8, 2, 3, Color("#d8dcd8"))
	# 팔 (우비 소매) + 우산 창
	_arm(img, Vector2(ox + 15, oy + 10), hand, SS_COAT, SS_COAT, SS_COAT_DK)
	_umbrella_spear(img, hand, dir, 30.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, SS_SKIN)



# ───────────────── 장미스패너 공방 대표 로쟈 ─────────────────

const RS_HAIR := Color("#9a7a4a")
const RS_HAIR_DK := Color("#6a5232")
const RS_SHIRT := Color("#b8a8c0")
const RS_SHIRT_DK := Color("#8a7a94")
const RS_COAT := Color("#6a1830")
const RS_COAT_IN := Color("#c02a5a")
const RS_PANTS := Color("#3a2224")
const RS_METAL := Color("#4a4440")
const RS_METAL_DK := Color("#1e1a18")
const RS_GRIP := Color("#7a3a22")


## 장미스패너: 갈색 천을 감은 긴 자루 + 끝의 U자 집게 (톱니 바깥 날, 가운데 초록 빛)
static func _rose_spanner(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var t := -6.0
	while t <= length:
		var p := hand + dir * t
		var band := int(absf(t)) % 4 == 0
		_px(img, int(round(p.x)), int(round(p.y)), Color("#4a2014") if band else RS_GRIP)
		_px(img, int(round(p.x + perp.x * 0.8)), int(round(p.y + perp.y * 0.8)), Color("#5a2a18"))
		t += 0.5
	var c := hand + dir * (length + 3.0)
	# 집게 몸통 (사각) + 초록 빛
	var u := -3.0
	while u <= 3.0:
		var v := -3.0
		while v <= 3.0:
			var q := c + dir * u + perp * v
			_px(img, int(round(q.x)), int(round(q.y)), RS_METAL_DK if absf(v) > 2.5 or absf(u) > 2.5 else RS_METAL)
			v += 0.5
		u += 0.5
	_px(img, int(round(c.x)), int(round(c.y)), Color("#c8f040"))
	# 두 갈래 집게 + 바깥쪽 톱니
	for side: float in [-1.0, 1.0]:
		var k := 0.0
		while k <= 8.0:
			var q := c + dir * (3.0 + k) + perp * side * (2.6 + k * 0.25)
			_px(img, int(round(q.x)), int(round(q.y)), RS_METAL)
			_px(img, int(round(q.x - perp.x * side)), int(round(q.y - perp.y * side)), RS_METAL_DK)
			if int(k * 2.0) % 3 == 0:  # 톱니
				var tq := q + perp * side * 1.5
				_px(img, int(round(tq.x)), int(round(tq.y)), RS_METAL_DK)
			k += 0.5


static func _ro_rose(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [7, 17, 0.15, -1.0], "ready": [3, 13, 1.0, -0.6], "strike": [11, 13, 1.0, -0.05], "follow": [9, 11, 1.0, -0.8]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 긴 웨이브 머리 (뒤, 허리 아래까지)
	for y in range(oy + 2, oy + 22):
		var wv := int(round(sin(y * 0.8) * 1.0))
		_r(img, ox + 4 + wv, y, 14, 1, RS_HAIR if y % 3 != 0 else RS_HAIR_DK)
	# 어깨에 걸친 와인색 코트 (분홍 안감, 무릎까지)
	for y in range(oy + 8, oy + 28):
		var half := 7 + (y - oy - 8) / 5
		_px(img, cx - half, y, RS_COAT)
		_px(img, cx - half + 1, y, RS_COAT_IN if y > oy + 12 else RS_COAT)
		_px(img, cx + half, y, RS_COAT)
		_px(img, cx + half - 1, y, RS_COAT_IN if y > oy + 12 else RS_COAT)
	_r(img, cx - 8, oy + 8, 17, 2, RS_COAT)
	# 장미 문양 (코트 아랫자락)
	_px(img, cx + 7, oy + 24, Color("#e0402a"))
	_px(img, cx + 8, oy + 24, Color("#e0402a"))
	_px(img, cx + 7, oy + 25, Color("#a02018"))
	# 바지 + 검은 구두
	_r(img, ox + 7, oy + 19, 3, 11, RS_PANTS)
	_r(img, ox + 12, oy + 19, 3, 11, RS_PANTS)
	_r(img, ox + 6, oy + 30, 4, 4, Color("#141014"))
	_r(img, ox + 12, oy + 30, 4, 4, Color("#141014"))
	_px(img, ox + 6, oy + 30, Color("#7a1a1a"))
	# 연보라 셔츠 + 가죽 끈 + 허리띠
	_r(img, ox + 6, oy + 8, 10, 11, RS_SHIRT)
	for y in range(oy + 10, oy + 18, 3):
		_px(img, ox + 8, y, RS_SHIRT_DK)
		_px(img, ox + 13, y + 1, RS_SHIRT_DK)
	_ln(img, Vector2(ox + 7, oy + 8), Vector2(ox + 14, oy + 17), Color("#4a2a1a"))
	_r(img, ox + 6, oy + 18, 10, 1, Color("#3a2018"))
	_px(img, ox + 10, oy + 18, Color("#d8a060"))
	# 왼팔: 휴대전화를 든 손
	_r(img, ox + 4, oy + 9, 2, 6, RS_SHIRT)
	_r(img, ox + 4, oy + 6, 2, 3, Color("#a03040"))
	_px(img, ox + 5, oy + 9, Color("#f2dcd0"))
	# 얼굴 (졸린 푸른 눈, 뺨 홍조)
	_r(img, ox + 8, oy + 2, 6, 5, RM_SKIN)
	_px(img, ox + 9, oy + 4, Color("#4a7ac8"))
	_px(img, ox + 12, oy + 4, Color("#4a7ac8"))
	_r(img, ox + 9, oy + 3, 1, 1, Color("#6a4a3a"))
	_r(img, ox + 12, oy + 3, 1, 1, Color("#6a4a3a"))
	_px(img, ox + 8, oy + 5, Color(0.9, 0.5, 0.5, 0.6))
	_px(img, ox + 13, oy + 5, Color(0.9, 0.5, 0.5, 0.6))
	# 앞머리 (가운데 가르마) + 양옆으로 흘러내리는 머리
	_r(img, ox + 7, oy - 1, 8, 3, RS_HAIR)
	_px(img, ox + 11, oy, RS_HAIR_DK)
	_r(img, ox + 6, oy + 1, 2, 14, RS_HAIR)
	_r(img, ox + 14, oy + 1, 2, 12, RS_HAIR)
	_px(img, ox + 6, oy + 9, RS_HAIR_DK)
	# 오른팔 + 장미스패너
	_arm(img, Vector2(ox + 15, oy + 10), hand, RS_SHIRT, RS_SHIRT, RS_SHIRT_DK)
	_rose_spanner(img, hand, dir, 24.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, RM_SKIN)



# ───────────────── 개화 E.G.O::동백 이상 ─────────────────

const CM_HAIR := Color("#141418")
const CM_HAIR_HI := Color("#2e2e38")
const CM_SKIN := Color("#f2e6dc")
const CM_WHITE := Color("#ecebe4")
const CM_WHITE_DK := Color("#bdbcb4")
const CM_ROBE := Color("#6a6c70")
const CM_ROBE_DK := Color("#3e4044")
const CM_BRANCH := Color("#121014")
const CM_FLOWER := Color("#ffd21e")
const CM_FLOWER_DK := Color("#e8a812")
const CM_FLOWER_HI := Color("#fff38a")


## 노란 꽃송이 (가운데 검은 점, 바깥 주황 그늘)
static func _cm_flower(img: Image, c: Vector2, r: float, seed_v: int) -> void:
	var ri := int(ceil(r))
	for y in range(-ri, ri + 1):
		for x in range(-ri, ri + 1):
			var d := Vector2(x, y).length()
			var h := (x * 37 + y * 91 + seed_v * 13) % 7
			if d > r + (0.6 if h < 3 else -0.2):
				continue
			var col := CM_FLOWER
			if d > r - 1.0 or h == 0:
				col = CM_FLOWER_DK
			elif h == 4 and d < r - 1.0:
				col = CM_FLOWER_HI
			_px(img, int(c.x) + x, int(c.y) + y, col)
	_px(img, int(c.x), int(c.y), CM_BRANCH)
	if r >= 2.5:
		_px(img, int(c.x) + 1, int(c.y) - 1, Color("#7a4a08"))


## 검은 나뭇가지: 굵기가 점점 줄고, 마디에 꽃·잔가지, 끝에 금실
static func _cm_branch(img: Image, p: Vector2, dir: Vector2, length: float, width: float, depth: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var pos := p
	var d := dir.normalized()
	var step := 0.5
	var t := 0.0
	while t < length:
		var w := lerpf(width, 0.6, t / length)
		var perp := Vector2(-d.y, d.x)
		var k := -w / 2.0
		while k <= w / 2.0:
			var q := pos + perp * k
			_px(img, int(round(q.x)), int(round(q.y)), CM_BRANCH)
			k += 0.5
		# 옹이
		if int(t * 2.0) % 11 == 5 and w > 1.4:
			_px(img, int(round(pos.x + perp.x * w)), int(round(pos.y + perp.y * w)), CM_BRANCH)
		d = d.rotated(rng.randf_range(-0.12, 0.12)).normalized()
		pos += d * step
		t += step
		if depth > 0 and int(t / step) % int(length / 2.2 / step + 1) == 0 and t < length * 0.8:
			var side := 1.0 if rng.randf() < 0.5 else -1.0
			_cm_branch(img, pos, d.rotated(side * rng.randf_range(0.5, 1.0)), length * rng.randf_range(0.35, 0.55), maxf(1.0, w * 0.6), depth - 1, rng.randi())
		if rng.randf() < 0.05 and t > length * 0.3:
			_cm_flower(img, pos + Vector2(rng.randf_range(-1, 1), rng.randf_range(-2, 0)), rng.randf_range(1.2, 2.2), rng.randi())
	# 끝: 꽃송이 무리 + 늘어진 금실
	_cm_flower(img, pos, 2.6 if depth > 0 else 1.8, seed_v)
	if depth > 0:
		_cm_flower(img, pos + Vector2(-2, 2), 1.8, seed_v + 1)
	if rng.randf() < 0.6:
		var g := pos
		for i in 6:
			g += Vector2(rng.randf_range(-0.6, 0.6), 1.0)
			_px(img, int(round(g.x)), int(round(g.y)), Color(0.95, 0.75, 0.2, 0.8))


static func _ys_camellia(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [8, 8, 0.4, -1.0], "ready": [4, 10, 1.0, -0.8], "strike": [12, 9, 1.0, -0.1], "follow": [10, 6, 0.8, -1.0]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 등 뒤로 날개처럼 뻗은 가지 (왼쪽 위·오른쪽 위·아래 양옆)
	var root := Vector2(cx, oy + 11)
	var spread := 1.0 if pose != "strike" else 1.12
	_cm_branch(img, root, Vector2(-1.0, -0.85), 40.0 * spread, 3.0, 2, 11)
	_cm_branch(img, root + Vector2(2, -1), Vector2(0.9, -1.1), 44.0 * spread, 3.0, 2, 23)
	_cm_branch(img, root + Vector2(-2, 3), Vector2(-1.0, -0.2), 30.0, 2.4, 1, 37)
	_cm_branch(img, root + Vector2(2, 4), Vector2(1.0, 0.1), 28.0, 2.4, 1, 41)
	_cm_branch(img, root + Vector2(-1, 9), Vector2(-1.0, 0.6), 20.0, 2.0, 1, 53)
	_cm_branch(img, root + Vector2(1, 9), Vector2(1.0, 0.7), 18.0, 2.0, 0, 59)
	# 짚신 + 흰 행전
	_r(img, ox + 6, oy + 27, 4, 5, CM_WHITE)
	_r(img, ox + 12, oy + 27, 4, 5, CM_WHITE)
	for y in [oy + 28, oy + 30]:
		_r(img, ox + 6, y, 4, 1, CM_WHITE_DK)
		_r(img, ox + 12, y, 4, 1, CM_WHITE_DK)
	_r(img, ox + 5, oy + 32, 6, 2, Color("#7a5a32"))
	_r(img, ox + 11, oy + 32, 6, 2, Color("#7a5a32"))
	_r(img, ox + 5, oy + 33, 6, 1, Color("#3a2616"))
	_r(img, ox + 11, oy + 33, 6, 1, Color("#3a2616"))
	# 흰 바지 (넉넉하게)
	_r(img, ox + 6, oy + 18, 10, 9, CM_WHITE)
	_r(img, ox + 10, oy + 20, 2, 7, CM_WHITE_DK)
	# 회색 두루마기: 어깨에서 정강이까지, 소매가 넓다
	for y in range(oy + 8, oy + 30):
		var half := 6 + (y - oy - 8) / 5
		for x in range(cx - half, cx - 2):
			_px(img, x, y, CM_ROBE_DK if x == cx - half or (x + y) % 9 == 0 else CM_ROBE)
		for x in range(cx + 3, cx + half + 1):
			_px(img, x, y, CM_ROBE_DK if x == cx + half or (x * 2 + y) % 11 == 0 else CM_ROBE)
	_r(img, cx - 10, oy + 10, 3, 8, CM_ROBE)  # 넓은 왼소매
	_r(img, cx - 10, oy + 17, 3, 1, CM_ROBE_DK)
	# 흰 저고리 + 긴 옷고름
	_r(img, ox + 8, oy + 8, 7, 11, CM_WHITE)
	_ln(img, Vector2(ox + 8, oy + 8), Vector2(ox + 12, oy + 13), CM_WHITE_DK)
	_ln(img, Vector2(ox + 14, oy + 8), Vector2(ox + 12, oy + 13), CM_WHITE_DK)
	_r(img, ox + 11, oy + 13, 2, 2, CM_WHITE_DK)
	_ln(img, Vector2(ox + 11, oy + 15), Vector2(ox + 10, oy + 22), CM_WHITE)
	_ln(img, Vector2(ox + 12, oy + 15), Vector2(ox + 13, oy + 21), CM_WHITE_DK)
	# 왼손의 금빛 물건 (허리 옆)
	_r(img, ox + 3, oy + 17, 3, 6, Color("#e0b020"))
	_r(img, ox + 3, oy + 17, 1, 6, Color("#9a6a10"))
	_px(img, ox + 4, oy + 16, CM_SKIN)
	# 얼굴 + 호박색 눈 (왼눈은 머리에 가림)
	_r(img, ox + 8, oy + 2, 6, 5, CM_SKIN)
	_px(img, ox + 12, oy + 4, Color("#d89a20"))
	_px(img, ox + 12, oy + 3, Color("#3a2a20"))
	_px(img, ox + 11, oy + 6, Color("#c8a898"))
	# 검은 단발: 왼쪽으로 내려와 한쪽 눈을 덮는다
	_r(img, ox + 7, oy - 2, 9, 4, CM_HAIR)
	_r(img, ox + 6, oy, 2, 7, CM_HAIR)
	_r(img, ox + 8, oy + 2, 3, 3, CM_HAIR)
	_r(img, ox + 15, oy, 1, 6, CM_HAIR)
	_px(img, ox + 9, oy - 1, CM_HAIR_HI)
	_px(img, ox + 12, oy - 1, CM_HAIR_HI)
	# 머리 오른쪽에 핀 노란 꽃송이
	_cm_flower(img, Vector2(ox + 17, oy - 2), 3.0, 71)
	_cm_flower(img, Vector2(ox + 14, oy - 5), 2.2, 72)
	_cm_flower(img, Vector2(ox + 18, oy + 2), 1.8, 73)
	# 오른팔(넓은 소매) + 손에 든 꽃가지
	_arm(img, Vector2(ox + 15, oy + 10), hand, CM_ROBE, CM_WHITE, CM_WHITE_DK)
	_cm_branch(img, hand, dir, 14.0, 1.6, 1, 97)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, CM_SKIN)



# ───────────────── 장미스패너 공방 해결사 뫼르소 ─────────────────

const MR_HAIR := Color("#16141a")
const MR_SKIN := Color("#f0dcd0")
const MR_JACKET := Color("#5a2434")
const MR_JACKET_DK := Color("#3a1622")
const MR_PIPE := Color("#e0a0b8")
const MR_INNER := Color("#141216")
const MR_METAL := Color("#2a2628")
const MR_METAL_HI := Color("#5a5450")
const MR_GEAR := Color("#a08860")


## 기계 망치: 긴 자루(붉은 손잡이·전선) + 끝의 검은 상자 머리 (톱니 둘, 리벳)
static func _gear_hammer(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var t := -10.0
	while t <= length:
		var p := hand + dir * t
		var col := MR_METAL
		if t > -8.0 and t < -1.0:
			col = Color("#a03a2a") if int(absf(t) * 2.0) % 3 != 0 else Color("#6a2018")
		_px(img, int(round(p.x)), int(round(p.y)), col)
		t += 0.5
	# 늘어진 전선 (손잡이 끝에서 아래로)
	var tail := hand - dir * 10.0
	for i in 8:
		_px(img, int(round(tail.x + sin(i * 0.8) * 1.0)), int(round(tail.y + i)), Color("#1a1618"))
	# 상자 머리 (자루에 가로로)
	var c := hand + dir * (length + 1.0)
	var u := -9.0
	while u <= 9.0:
		var v := -5.0
		while v <= 5.0:
			var q := c + perp * u + dir * v
			var edge := absf(u) > 8.0 or absf(v) > 4.0
			_px(img, int(round(q.x)), int(round(q.y)), MR_INNER if edge else MR_METAL)
			v += 0.5
		u += 0.5
	# 리벳·톱니
	for k: float in [-8.0, 8.0]:
		var r := c + perp * k + dir * 3.5
		_px(img, int(round(r.x)), int(round(r.y)), MR_METAL_HI)
	for gp: Array in [[-4.0, 2.4], [4.0, 3.0]]:
		var g := c + perp * float(gp[0])
		var rr := float(gp[1])
		for a in 12:
			var dv := Vector2.from_angle(TAU * a / 12.0)
			var q := g + dv * (rr + (0.8 if a % 2 == 0 else 0.0))
			_px(img, int(round(q.x)), int(round(q.y)), MR_GEAR)
		_px(img, int(round(g.x)), int(round(g.y)), Color("#3a3028"))


static func _me_rose(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [8, 16, 0.25, -1.0], "ready": [2, 12, -0.5, -1.0], "strike": [11, 14, 1.0, 0.25], "follow": [10, 16, 1.0, 0.55]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 운동화 (흰 끈)
	_r(img, ox + 6, oy + 31, 5, 3, Color("#1a1a1c"))
	_r(img, ox + 12, oy + 31, 5, 3, Color("#1a1a1c"))
	_px(img, ox + 8, oy + 31, Color("#e8e8e8"))
	_px(img, ox + 14, oy + 31, Color("#e8e8e8"))
	_r(img, ox + 6, oy + 33, 5, 1, Color("#d8d8d8"))
	_r(img, ox + 12, oy + 33, 5, 1, Color("#d8d8d8"))
	# 와인색 바지
	_r(img, ox + 7, oy + 19, 4, 12, MR_JACKET_DK)
	_r(img, ox + 12, oy + 19, 4, 12, MR_JACKET)
	_r(img, ox + 11, oy + 20, 1, 10, MR_JACKET_DK)
	# 검은 터틀넥
	_r(img, ox + 8, oy + 7, 7, 13, MR_INNER)
	_r(img, ox + 9, oy + 6, 5, 2, MR_INNER)
	# 가죽 재킷 (열린 앞섶, 분홍 테두리, 엉덩이까지)
	for y in range(oy + 8, oy + 21):
		_r(img, ox + 5, y, 4, 1, MR_JACKET)
		_r(img, ox + 14, y, 4, 1, MR_JACKET)
		_px(img, ox + 8, y, MR_PIPE)
		_px(img, ox + 14, y, MR_PIPE)
	_r(img, ox + 5, oy + 20, 4, 1, MR_PIPE)
	_r(img, ox + 14, oy + 20, 4, 1, MR_PIPE)
	_ln(img, Vector2(ox + 6, oy + 9), Vector2(ox + 8, oy + 14), MR_PIPE)  # 깃
	_ln(img, Vector2(ox + 17, oy + 9), Vector2(ox + 15, oy + 14), MR_PIPE)
	_r(img, ox + 5, oy + 14, 3, 2, MR_JACKET_DK)  # 주머니
	_px(img, ox + 5, oy + 14, MR_PIPE)
	# 비스듬한 갈색 끈 + 버클
	_ln(img, Vector2(ox + 15, oy + 8), Vector2(ox + 8, oy + 18), Color("#7a5232"))
	_px(img, ox + 11, oy + 13, Color("#c8a060"))
	# 왼팔 (주머니에 넣은 손)
	_r(img, ox + 3, oy + 9, 3, 9, MR_JACKET)
	_r(img, ox + 3, oy + 17, 3, 2, MR_INNER)
	_px(img, ox + 3, oy + 9, MR_PIPE)
	# 얼굴 (무표정)
	_r(img, ox + 8, oy + 1, 7, 6, MR_SKIN)
	_r(img, ox + 9, oy + 3, 2, 1, Color("#2a2228"))
	_r(img, ox + 12, oy + 3, 2, 1, Color("#2a2228"))
	_px(img, ox + 11, oy + 5, Color("#c8a898"))
	_r(img, ox + 10, oy + 6, 3, 1, Color("#b89888"))
	# 뒤로 넘긴 검은 머리
	_r(img, ox + 7, oy - 3, 9, 4, MR_HAIR)
	_r(img, ox + 6, oy - 1, 2, 5, MR_HAIR)
	_r(img, ox + 15, oy, 1, 3, MR_HAIR)
	_px(img, ox + 9, oy - 2, Color("#3a3640"))
	_px(img, ox + 13, oy - 3, Color("#3a3640"))
	_px(img, ox + 8, oy + 1, MR_HAIR)
	# 오른팔 + 기계 망치 (검은 장갑)
	_arm(img, Vector2(ox + 16, oy + 9), hand, MR_JACKET, MR_JACKET, MR_JACKET_DK)
	_gear_hammer(img, hand, dir, 22.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 2, MR_INNER)



# ───────────────── 남부 시 협회 5과 부장 돈키호테 ─────────────────

const SC_HAIR := Color("#f0c040")
const SC_HAIR_DK := Color("#c8902a")
const SC_SUIT := Color("#18161c")
const SC_SUIT_HI := Color("#2e2a34")
const SC_RED := Color("#c02a2a")


## 긴 칼: 검은 칼날에 붉은 선 (칼집에 넣었을 때도 같은 모양)
static func _assoc_sword(img: Image, hand: Vector2, dir: Vector2, length: float, drawn: bool) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var t := -4.0
	while t <= length:
		var p := hand + dir * t
		var col := SC_SUIT if t < 0.0 else (Color("#3a3640") if drawn else SC_SUIT)
		_px(img, int(round(p.x)), int(round(p.y)), col)
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), Color("#0e0c10"))
		if t > 2.0 and int(t) % 5 < 2:
			_px(img, int(round(p.x)), int(round(p.y)), SC_RED)
		t += 0.5
	if drawn:  # 칼끝 빛
		var tip := hand + dir * length
		_px(img, int(round(tip.x)), int(round(tip.y)), Color("#e8e0e8"))


static func _dq_south(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [-6, 18, 0.55, -1.0], "ready": [3, 14, 1.0, -0.1], "strike": [13, 13, 1.0, 0.0], "follow": [11, 14, 1.0, 0.15]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	var drawn := pose != "idle"
	# 등에 멘 칼집 (평소엔 칼까지)
	if not drawn:
		_assoc_sword(img, Vector2(ox + 3, oy + 26), Vector2(0.55, -1.0).normalized(), 32.0, false)
	else:
		_ln(img, Vector2(ox + 4, oy + 24), Vector2(ox + 18, oy - 2), Color("#0e0c10"))
	# 장화 (왼쪽 갈색 끈 장화, 오른쪽 검은 장화)
	_r(img, ox + 6, oy + 28, 4, 6, Color("#7a5228"))
	_px(img, ox + 7, oy + 29, Color("#d8b070"))
	_px(img, ox + 8, oy + 31, Color("#d8b070"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#141216"))
	# 검은 바지
	_r(img, ox + 7, oy + 19, 3, 10, SC_SUIT)
	_r(img, ox + 12, oy + 19, 3, 10, SC_SUIT_HI)
	# 검은 전투복 + 붉은 줄무늬
	_r(img, ox + 6, oy + 7, 10, 13, SC_SUIT)
	_r(img, ox + 6, oy + 7, 10, 1, SC_RED)
	_r(img, ox + 4, oy + 8, 3, 4, SC_SUIT_HI)  # 짧은 소매 덧옷
	_r(img, ox + 15, oy + 8, 3, 4, SC_SUIT_HI)
	_r(img, ox + 4, oy + 11, 3, 1, SC_RED)
	_r(img, ox + 15, oy + 11, 3, 1, SC_RED)
	# 가죽 끈 (어깨에서 허리로) + 버클 허리띠
	_ln(img, Vector2(ox + 7, oy + 8), Vector2(ox + 14, oy + 17), Color("#3a3036"))
	_r(img, ox + 6, oy + 17, 10, 2, Color("#2a2428"))
	_px(img, ox + 9, oy + 17, Color("#b8b0a8"))
	_px(img, ox + 12, oy + 17, Color("#b8b0a8"))
	# 왼팔 (붉은 줄 소매)
	_r(img, ox + 4, oy + 12, 2, 7, SC_SUIT)
	_px(img, ox + 4, oy + 15, SC_RED)
	_px(img, ox + 5, oy + 19, RM_SKIN)
	# 얼굴 (호박색 눈)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 4, Color("#c88a20"))
	_px(img, ox + 12, oy + 4, Color("#c88a20"))
	_px(img, ox + 11, oy + 6, Color("#c8a090"))
	# 단발 금발 (앞머리가 눈썹까지, 귀 아래로)
	_r(img, ox + 6, oy - 3, 10, 5, SC_HAIR)
	_r(img, ox + 6, oy + 2, 2, 6, SC_HAIR)
	_r(img, ox + 14, oy + 2, 2, 6, SC_HAIR)
	_px(img, ox + 8, oy + 2, SC_HAIR)
	_px(img, ox + 11, oy + 2, SC_HAIR)
	_px(img, ox + 9, oy - 2, SC_HAIR_DK)
	_px(img, ox + 13, oy - 1, SC_HAIR_DK)
	_px(img, ox + 6, oy + 7, SC_HAIR_DK)
	# 오른팔 + 뽑은 칼
	_arm(img, Vector2(ox + 15, oy + 10), hand, SC_SUIT, SC_SUIT, SC_SUIT_HI)
	if drawn:
		_assoc_sword(img, hand, dir, 28.0, true)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, RM_SKIN)


# ───────────────── W사 3등급 정리요원 돈키호테 ─────────────────
# 사용자 제공 일러스트 참고: 파란 W 무늬 검은 모자, 단발 금발, 호박색 눈, 검은 정장·파란 넥타이·가슴 파란 무늬,
# 남색 바지, 갈색 장화, 양손에 파랗게 빛나는 톱니 날 검은 칼 두 자루. 픽셀은 새로 그림 (게임 오리지널)

const WD_CAP := Color("#16161c")
const WD_SUIT := Color("#1c1e26")
const WD_SUIT_HI := Color("#30343e")
const WD_NAVY := Color("#1e2a48")
const WD_BLUE := Color("#3aa8f0")
const WD_GLOW := Color("#9ae4ff")


## 파랗게 빛나는 톱니 날 칼 (손잡이 → 날 끝)
static func _w_blade(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 3.0, hand, Color("#0c0c10"))  # 손잡이
	_ln(img, hand + perp * 2.0, hand - perp * 2.0, Color("#2a2c34"))  # 날밑
	var t := 1.0
	while t <= length:
		var p := hand + dir * t
		var w := 1.0 + (1.0 if t > length * 0.45 and t < length * 0.9 else 0.0)
		_px(img, int(round(p.x)), int(round(p.y)), Color("#121318"))
		_px(img, int(round(p.x + perp.x * w)), int(round(p.y + perp.y * w)), WD_BLUE if int(t) % 4 != 0 else WD_GLOW)
		if int(t) % 4 == 0:  # 톱니
			_px(img, int(round(p.x - perp.x)), int(round(p.y - perp.y)), Color("#121318"))
		t += 0.5
	var tip := hand + dir * length
	_px(img, int(round(tip.x)), int(round(tip.y)), WD_GLOW)


static func _dq_w(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [5, 19, 0.7, 0.7], "ready": [15, 5, 0.35, -1.0], "strike": [12, 13, 1.0, 0.15], "follow": [9, 18, 0.8, 0.6]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	var back := Vector2(ox + 3, oy + 19)
	var bdir := Vector2(-0.75, 0.66).normalized() if pose == "idle" else Vector2(-1.0, 0.25).normalized()
	_w_blade(img, back, bdir, 22.0)  # 왼손 칼 (뒤쪽 아래로)
	# 갈색 장화
	_r(img, ox + 6, oy + 28, 4, 6, Color("#6a4a26"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#7a5630"))
	_px(img, ox + 7, oy + 30, Color("#a07848"))
	_px(img, ox + 13, oy + 30, Color("#a07848"))
	# 남색 바지
	_r(img, ox + 6, oy + 19, 4, 10, WD_NAVY)
	_r(img, ox + 12, oy + 19, 4, 10, WD_NAVY.lightened(0.08))
	# 검은 정장 + 파란 넥타이 + 가슴 파란 무늬
	_r(img, ox + 6, oy + 7, 10, 12, WD_SUIT)
	_r(img, ox + 10, oy + 7, 2, 6, WD_BLUE.darkened(0.25))
	_px(img, ox + 8, oy + 12, WD_BLUE)
	_px(img, ox + 13, oy + 12, WD_BLUE)
	_px(img, ox + 9, oy + 13, WD_BLUE)
	_px(img, ox + 12, oy + 13, WD_BLUE)
	_r(img, ox + 4, oy + 8, 3, 3, WD_SUIT_HI)  # 어깨 덧댐
	_r(img, ox + 15, oy + 8, 3, 3, WD_SUIT_HI)
	_r(img, ox + 6, oy + 17, 10, 2, Color("#0e0e12"))  # 허리띠
	_px(img, ox + 10, oy + 17, Color("#9aa0a8"))
	# 왼팔 (뒤로 칼을 쥔)
	_ln(img, Vector2(ox + 5, oy + 10), back, WD_SUIT)
	_r(img, int(back.x) - 1, int(back.y) - 1, 2, 2, Color("#2a2a30"))  # 장갑
	# 얼굴 (호박색 눈)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 4, Color("#c88a20"))
	_px(img, ox + 12, oy + 4, Color("#c88a20"))
	# 단발 금발 (모자 아래로)
	_r(img, ox + 6, oy + 0, 2, 7, SC_HAIR)
	_r(img, ox + 14, oy + 0, 2, 7, SC_HAIR)
	_r(img, ox + 8, oy + 1, 6, 2, SC_HAIR)
	_px(img, ox + 10, oy + 3, SC_HAIR)
	_px(img, ox + 6, oy + 6, SC_HAIR_DK)
	# 검은 모자 + 파란 무늬 + 챙
	_r(img, ox + 6, oy - 4, 10, 4, WD_CAP)
	_r(img, ox + 7, oy - 5, 8, 1, WD_CAP)
	_r(img, ox + 13, oy - 1, 5, 1, WD_CAP)
	_px(img, ox + 10, oy - 3, WD_BLUE)
	_px(img, ox + 11, oy - 2, WD_BLUE)
	_px(img, ox + 12, oy - 3, WD_BLUE)
	# 오른팔 + 오른손 칼
	_arm(img, Vector2(ox + 15, oy + 10), hand, WD_SUIT, WD_SUIT, WD_SUIT_HI)
	_w_blade(img, hand, dir, 24.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#2a2a30"))


# ───────────────── LCCB 대리 이스마엘 ─────────────────
# 사용자 제공 일러스트 참고: 허리 아래까지 내려오는 긴 주황 머리, 갈색 땋은 머리띠와 흰 리본, 노란 눈·주근깨,
# 남색 전술복(가슴 붉은 글자 띠·허리 장비 띠), 검은 장갑·끈 장화, 왼편의 큰 검은 진압 방패(회색 창), 오른손 권총.
# 픽셀은 새로 그림 (게임 오리지널)

const LC_HAIR := Color("#f07a1e")
const LC_HAIR_DK := Color("#b8500e")
const LC_HAIR_HI := Color("#ffaa48")
const LC_SUIT := Color("#232a34")
const LC_SUIT_HI := Color("#36404c")
const LC_RED := Color("#c82a32")
const LC_SHIELD := Color("#1a1d22")
const LC_SHIELD_HI := Color("#3a3f48")
const LC_GLASS := Color("#8a929c")


## 큰 검은 진압 방패 (육각형 테두리 + 회색 창). c = 방패 가운데, w·h = 크기
static func _riot_shield(img: Image, c: Vector2i, w: int, h: int) -> void:
	for y in h:
		var cut := maxi(0, 3 - mini(y, h - 1 - y))  # 위아래 모서리를 깎은 육각형
		_r(img, c.x - w / 2 + cut, c.y - h / 2 + y, w - cut * 2, 1, LC_SHIELD)
	_r(img, c.x - w / 2 + 3, c.y - h / 2, w - 6, 1, LC_SHIELD_HI)
	_r(img, c.x - w / 2 + 1, c.y - h / 2 + 3, 1, h - 6, LC_SHIELD_HI)
	_r(img, c.x - w / 2 + 3, c.y - h / 2 + 4, w - 6, h - 8, LC_GLASS.darkened(0.35))  # 창
	_r(img, c.x - w / 2 + 4, c.y - h / 2 + 5, w - 8, h - 10, LC_GLASS)
	_ln(img, Vector2(c.x - w / 2 + 5, c.y + h / 2 - 6), Vector2(c.x + w / 2 - 6, c.y - h / 2 + 5), Color("#c8ced6"))  # 창 반사


## 검은 권총 (손 → 총구 방향)
static func _pistol(img: Image, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	for t in 7:
		var p := hand + dir * float(t)
		_px(img, int(round(p.x)), int(round(p.y)), Color("#121418"))
		if t < 6:
			_px(img, int(round(p.x - perp.x)), int(round(p.y - perp.y)), Color("#2a2e36"))
	var g := hand + perp * 2.0  # 손잡이
	_ln(img, hand, g, Color("#121418"))


static func _is_lccb(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [9, 18, 0.3, 1.0], "ready": [12, 12, 1.0, 0.0], "strike": [16, 10, 1.0, -0.05], "follow": [14, 11, 1.0, -0.2]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 긴 주황 머리 (등 뒤로 허리 아래까지 물결)
	for y in 26:
		var wv := 1 if (y / 4) % 2 == 0 else 0
		_r(img, ox + 1 - wv - y / 9, oy + 2 + y, 7 + y / 9, 1, LC_HAIR if y % 5 != 3 else LC_HAIR_DK)
	_px(img, ox + 2, oy + 10, LC_HAIR_HI)
	_px(img, ox + 1, oy + 18, LC_HAIR_HI)
	# 방패: 평소엔 등 뒤 왼쪽, 공격 때는 몸 앞으로
	var sh := Vector2i(ox + 1, oy + 15) if pose == "idle" else Vector2i(ox + 19, oy + 16)
	if pose == "idle":
		_riot_shield(img, sh, 14, 20)
	# 검은 끈 장화
	_r(img, ox + 6, oy + 26, 4, 8, Color("#121216"))
	_r(img, ox + 12, oy + 26, 4, 8, Color("#16161a"))
	_px(img, ox + 7, oy + 28, Color("#3a3a40"))
	_px(img, ox + 8, oy + 30, Color("#3a3a40"))
	_px(img, ox + 13, oy + 28, Color("#3a3a40"))
	_px(img, ox + 14, oy + 30, Color("#3a3a40"))
	# 남색 바지
	_r(img, ox + 6, oy + 19, 4, 8, LC_SUIT)
	_r(img, ox + 12, oy + 19, 4, 8, LC_SUIT_HI)
	# 남색 전술복 + 가슴 붉은 글자 띠 + 무전기
	_r(img, ox + 6, oy + 7, 10, 12, LC_SUIT)
	_r(img, ox + 4, oy + 8, 3, 4, LC_SUIT_HI)  # 어깨 덧댐
	_r(img, ox + 15, oy + 8, 3, 4, LC_SUIT_HI)
	_px(img, ox + 5, oy + 9, Color("#5a4ad8"))  # 어깨 보라 표식
	_r(img, ox + 9, oy + 11, 6, 1, LC_RED)
	_r(img, ox + 9, oy + 13, 6, 1, LC_RED)
	_r(img, ox + 8, oy + 8, 1, 3, Color("#121418"))  # 무전기
	_px(img, ox + 11, oy + 8, Color("#3a4ad8"))  # 파란 넥타이
	# 허리 장비 띠
	_r(img, ox + 6, oy + 17, 10, 2, Color("#14161a"))
	_px(img, ox + 10, oy + 17, Color("#9aa0a8"))
	_px(img, ox + 7, oy + 18, Color("#2a2e36"))
	_px(img, ox + 14, oy + 18, Color("#2a2e36"))
	# 왼팔 (검은 장갑, 방패를 쥔)
	_r(img, ox + 4, oy + 12, 2, 6, LC_SUIT)
	_r(img, ox + 4, oy + 18, 2, 2, Color("#121216"))
	# 얼굴 (노란 눈, 주근깨)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 3, Color("#c8a020"))
	_px(img, ox + 12, oy + 3, Color("#c8a020"))
	_px(img, ox + 9, oy + 5, Color("#d89a7a"))
	_px(img, ox + 12, oy + 5, Color("#d89a7a"))
	# 앞머리·옆머리 + 갈색 머리띠 + 흰 리본
	_r(img, ox + 6, oy - 3, 10, 4, LC_HAIR)
	_r(img, ox + 6, oy + 1, 2, 8, LC_HAIR)
	_r(img, ox + 14, oy + 1, 2, 8, LC_HAIR)
	_px(img, ox + 10, oy + 1, LC_HAIR)
	_px(img, ox + 13, oy + 1, LC_HAIR_DK)
	_r(img, ox + 7, oy - 3, 8, 1, Color("#6a4a30"))
	_r(img, ox + 4, oy - 2, 3, 2, Color("#f4f0e0"))
	_px(img, ox + 5, oy, Color("#f4f0e0"))
	# 오른팔 + 권총
	_arm(img, Vector2(ox + 15, oy + 10), hand, LC_SUIT, LC_SUIT, LC_SUIT_HI)
	if pose != "idle":
		_pistol(img, hand, dir)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#121216"))
	if pose != "idle":  # 공격 때 방패를 몸 앞에 세운다
		_riot_shield(img, sh, 10, 18)


# ───────────────── LCCB 대리 로쟈 ─────────────────
# 사용자 제공 일러스트 참고: 허리까지 내려오는 긴 갈색 머리(가르마), 파란 눈, 이스마엘과 같은 남색 LCCB 전술복
# (가슴 붉은 글자 띠·허리 장비 띠·어깨 보라 표식), 검은 장갑·끈 장화, 검은 손잡이에 청록 관과 노란 마디·플러그 끝의 전기 진압봉.
# 픽셀은 새로 그림 (게임 오리지널)

const RL_HAIR := Color("#8a6038")
const RL_HAIR_DK := Color("#5e3e22")
const RL_HAIR_HI := Color("#b08250")


## 전기 진압봉 (손잡이 → 끝): 검은 손잡이, 청록 관 위 노란 마디 셋, 끝에 플러그 날
static func _baton(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 3.0, hand + dir * length * 0.35, Color("#121216"))
	_ln(img, hand - dir * 3.0 + perp, hand + dir * length * 0.35 + perp, Color("#24242a"))
	var t := length * 0.35
	while t <= length:
		var p := hand + dir * t
		var blk := int((t - length * 0.35) / (length * 0.65 / 3.0)) % 1 == 0 and fmod(t - length * 0.35, length * 0.65 / 3.0) < 2.5
		var c := Color("#e8c020") if blk else Color("#5ad8e8")
		_px(img, int(round(p.x)), int(round(p.y)), c)
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), Color("#1a1a1e") if blk else Color("#2a9ab0"))
		t += 0.5
	var tip := hand + dir * (length + 1.0)
	_px(img, int(round(tip.x + perp.x)), int(round(tip.y + perp.y)), Color("#c8c8cc"))
	_px(img, int(round(tip.x - perp.x)), int(round(tip.y - perp.y)), Color("#c8c8cc"))


static func _ro_lccb(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [4, 19, 0.8, 0.6], "ready": [14, 4, 0.3, -1.0], "strike": [13, 13, 1.0, 0.2], "follow": [10, 18, 0.8, 0.7]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 긴 갈색 머리 (등 뒤로 허리까지)
	for y in 22:
		var wv := 1 if (y / 4) % 2 == 0 else 0
		_r(img, ox + 3 - wv - y / 10, oy + 2 + y, 5 + y / 10, 1, RL_HAIR if y % 6 != 4 else RL_HAIR_DK)
		_r(img, ox + 15, oy + 2 + y, 2 + wv, 1, RL_HAIR if y % 6 != 1 else RL_HAIR_DK)
	_px(img, ox + 3, oy + 9, RL_HAIR_HI)
	# 검은 끈 장화
	_r(img, ox + 6, oy + 26, 4, 8, Color("#121216"))
	_r(img, ox + 12, oy + 26, 4, 8, Color("#16161a"))
	_px(img, ox + 7, oy + 28, Color("#3a3a40"))
	_px(img, ox + 8, oy + 30, Color("#3a3a40"))
	_px(img, ox + 13, oy + 28, Color("#3a3a40"))
	_px(img, ox + 14, oy + 30, Color("#3a3a40"))
	# 남색 바지
	_r(img, ox + 6, oy + 19, 4, 8, LC_SUIT)
	_r(img, ox + 12, oy + 19, 4, 8, LC_SUIT_HI)
	# 남색 전술복 + 가슴 붉은 글자 띠 + 무전기
	_r(img, ox + 6, oy + 7, 10, 12, LC_SUIT)
	_r(img, ox + 4, oy + 8, 3, 4, LC_SUIT_HI)
	_r(img, ox + 15, oy + 8, 3, 4, LC_SUIT_HI)
	_px(img, ox + 5, oy + 9, Color("#5a4ad8"))
	_r(img, ox + 9, oy + 11, 6, 1, LC_RED)
	_r(img, ox + 9, oy + 13, 6, 1, LC_RED)
	_r(img, ox + 8, oy + 8, 1, 3, Color("#121418"))
	_px(img, ox + 11, oy + 8, Color("#3a4ad8"))
	_r(img, ox + 6, oy + 17, 10, 2, Color("#14161a"))
	_px(img, ox + 10, oy + 17, Color("#9aa0a8"))
	# 왼팔 (검은 장갑)
	_r(img, ox + 4, oy + 12, 2, 6, LC_SUIT)
	_r(img, ox + 4, oy + 18, 2, 2, Color("#121216"))
	# 얼굴 (파란 눈, 옅은 미소)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 4, Color("#3a5ac8"))
	_px(img, ox + 12, oy + 4, Color("#3a5ac8"))
	_px(img, ox + 11, oy + 6, Color("#c88a8a"))
	# 가르마 앞머리 + 옆머리
	_r(img, ox + 6, oy - 3, 10, 4, RL_HAIR)
	_px(img, ox + 10, oy - 2, RL_HAIR_DK)
	_r(img, ox + 6, oy + 1, 2, 9, RL_HAIR)
	_r(img, ox + 14, oy + 1, 2, 9, RL_HAIR)
	_px(img, ox + 8, oy + 1, RL_HAIR)
	_px(img, ox + 13, oy + 1, RL_HAIR)
	_px(img, ox + 7, oy - 2, RL_HAIR_HI)
	# 오른팔 + 전기 진압봉
	_arm(img, Vector2(ox + 15, oy + 10), hand, LC_SUIT, LC_SUIT, LC_SUIT_HI)
	_baton(img, hand, dir, 24.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#121216"))


# ───────────────── 로보토미 E.G.O::출렁임 이스마엘 ─────────────────
# 사용자 제공 일러스트 참고: 위는 주황, 아래로 갈수록 초록 점액으로 물든 긴 머리, 갈색 머리띠와 흰 리본, 노란 눈,
# 붉은 넥타이, 점액이 흘러내리는 초록 몸 위의 회녹색 장갑판(가슴 상자·어깨·무릎), 어깨 뒤 하늘색 결정 날개,
# 초록 점액이 뚝뚝 떨어지는 긴 몽둥이. 픽셀은 새로 그림 (게임 오리지널)

const SL_SLIME := Color("#2ec888")
const SL_SLIME_DK := Color("#1a8a5a")
const SL_SLIME_HI := Color("#8affc8")
const SL_PLATE := Color("#9ab4aa")
const SL_PLATE_DK := Color("#647a72")


## 점액 몽둥이 (손잡이 → 끝): 검은 자루 + 굵어지는 초록 점액, 군데군데 방울
static func _slime_club(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 3.0, hand + dir * 6.0, Color("#141a18"))
	var t := 6.0
	while t <= length:
		var p := hand + dir * t
		var w := 1.0 + (t - 6.0) / length * 2.0
		for k in range(-int(w), int(w) + 1):
			var q := p + perp * float(k)
			_px(img, int(round(q.x)), int(round(q.y)), SL_SLIME if absi(k) < int(w) else SL_SLIME_DK)
		if int(t) % 5 == 0:
			_px(img, int(round(p.x - perp.x * w)), int(round(p.y - perp.y * w)), SL_SLIME_HI)
		t += 0.5
	var tip := hand + dir * length
	_r(img, int(tip.x) - 1, int(tip.y) - 1, 3, 3, SL_SLIME)
	_px(img, int(tip.x), int(tip.y) + 3, SL_SLIME)  # 떨어지는 방울


static func _is_slosh(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [7, 16, 0.55, -1.0], "ready": [12, 3, -0.2, -1.0], "strike": [14, 14, 1.0, 0.35], "follow": [10, 19, 0.75, 0.75]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 하늘색 결정 날개 (어깨 뒤)
	_ln(img, Vector2(ox + 2, oy + 7), Vector2(ox - 2, oy + 4), Color("#a8e8ff"))
	_ln(img, Vector2(ox + 2, oy + 8), Vector2(ox - 1, oy + 10), Color("#a8e8ff"))
	_px(img, ox - 1, oy + 5, Color("#e8faff"))
	# 긴 머리: 위는 주황, 아래는 초록 점액
	for y in 26:
		var wv := 1 if (y / 4) % 2 == 0 else 0
		var c := LC_HAIR if y < 9 else (SL_SLIME if y % 5 != 2 else SL_SLIME_DK)
		_r(img, ox + 2 - wv - y / 9, oy + 2 + y, 6 + y / 9, 1, c)
	_px(img, ox + 1, oy + 20, SL_SLIME_HI)
	_px(img, ox + 2, oy + 27, SL_SLIME)  # 떨어지는 점액
	# 점액 덮인 다리 + 무릎 판 + 검은 신
	_r(img, ox + 6, oy + 19, 4, 13, SL_SLIME)
	_r(img, ox + 12, oy + 19, 4, 13, SL_SLIME_DK)
	_r(img, ox + 6, oy + 23, 4, 3, SL_PLATE)
	_r(img, ox + 12, oy + 23, 4, 3, SL_PLATE_DK)
	_r(img, ox + 6, oy + 31, 4, 3, Color("#121414"))
	_r(img, ox + 12, oy + 31, 4, 3, Color("#121414"))
	# 점액 몸통 + 가슴 장갑 상자 + 허리 판
	_r(img, ox + 5, oy + 7, 12, 13, SL_SLIME)
	_r(img, ox + 7, oy + 9, 8, 7, SL_PLATE)
	_r(img, ox + 7, oy + 15, 8, 1, SL_PLATE_DK)
	_r(img, ox + 9, oy + 11, 4, 2, SL_PLATE_DK)
	_r(img, ox + 5, oy + 17, 12, 2, SL_PLATE_DK)
	_px(img, ox + 8, oy + 19, SL_SLIME_HI)  # 흘러내리는 점액
	_px(img, ox + 13, oy + 20, SL_SLIME)
	_r(img, ox + 3, oy + 7, 4, 3, SL_PLATE)  # 어깨 판
	_r(img, ox + 15, oy + 7, 4, 3, SL_PLATE)
	_px(img, ox + 11, oy + 7, Color("#f4f0e8"))  # 흰 깃 + 붉은 넥타이
	_px(img, ox + 11, oy + 8, Color("#c82a2a"))
	# 왼팔 (점액 소매)
	_r(img, ox + 3, oy + 10, 3, 8, SL_SLIME)
	_px(img, ox + 3, oy + 18, SL_SLIME_DK)
	_px(img, ox + 4, oy + 19, SL_SLIME)
	# 얼굴 (노란 눈)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 3, Color("#c8a020"))
	_px(img, ox + 12, oy + 3, Color("#c8a020"))
	_px(img, ox + 9, oy + 5, Color("#e8a8a0"))
	_px(img, ox + 12, oy + 5, Color("#e8a8a0"))
	# 앞머리·옆머리 (옆머리 끝이 초록) + 머리띠 + 흰 리본
	_r(img, ox + 6, oy - 3, 10, 4, LC_HAIR)
	_r(img, ox + 6, oy + 1, 2, 5, LC_HAIR)
	_r(img, ox + 14, oy + 1, 2, 5, LC_HAIR)
	_r(img, ox + 6, oy + 6, 2, 3, SL_SLIME)
	_r(img, ox + 14, oy + 6, 2, 3, SL_SLIME)
	_px(img, ox + 10, oy + 1, LC_HAIR)
	_r(img, ox + 7, oy - 3, 8, 1, Color("#6a4a30"))
	_r(img, ox + 4, oy - 2, 3, 2, Color("#f4f0e0"))
	_px(img, ox + 5, oy, Color("#f4f0e0"))
	# 오른팔 + 점액 몽둥이
	_arm(img, Vector2(ox + 16, oy + 10), hand, SL_SLIME, SL_SLIME, SL_SLIME_DK)
	_slime_club(img, hand, dir, 30.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, RM_SKIN)


# ───────────────── R사 제4무리 순록팀 이스마엘 ─────────────────
# 사용자 제공 일러스트 참고: 긴 주황 머리와 머리띠, 머리 위로 빛나는 주황 결정 뿔 한 쌍, 노란 눈,
# 주황 테두리의 검은 장갑복·장갑, 등의 큰 검은 배낭(주황으로 빛나는 칸), 검은 긴 자루 끝 주황으로 빛나는 망치 머리 지팡이.
# 픽셀은 새로 그림 (게임 오리지널)

const RD_ARMOR := Color("#1c1a1c")
const RD_ARMOR_HI := Color("#34302e")
const RD_TRIM := Color("#e07a1a")
const RD_GLOW := Color("#ffc040")


## 주황 빛 망치 지팡이 (손잡이 → 머리)
static func _reindeer_staff(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 8.0, hand + dir * length, Color("#141214"))
	_ln(img, hand - dir * 8.0 + perp, hand + dir * length + perp, Color("#2a2624"))
	var head := hand + dir * length
	for k in range(-3, 4):  # 망치 머리 (자루에 가로)
		for j in range(-1, 3):
			var p := head + perp * float(k) + dir * float(j)
			var c := RD_GLOW if absi(k) <= 1 and j >= 0 and j <= 1 else Color("#2a2624")
			_px(img, int(round(p.x)), int(round(p.y)), c)
	var tip := head + dir * 3.0
	_px(img, int(round(tip.x)), int(round(tip.y)), Color("#ffe8a0"))


static func _is_reindeer(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 19, 0.85, -0.55], "ready": [12, 11, 1.0, -0.25], "strike": [16, 10, 1.0, -0.05], "follow": [14, 12, 1.0, 0.1]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 등의 큰 검은 배낭 (주황 빛 칸)
	_r(img, ox - 1, oy + 3, 8, 18, RD_ARMOR)
	_r(img, ox - 1, oy + 3, 8, 1, RD_ARMOR_HI)
	_r(img, ox, oy + 6, 2, 10, RD_TRIM)
	_r(img, ox, oy + 8, 2, 5, RD_GLOW)
	# 긴 주황 머리 (배낭 앞으로 흘러내림)
	for y in 22:
		var wv := 1 if (y / 4) % 2 == 0 else 0
		_r(img, ox + 4 - wv, oy + 3 + y, 4 + wv, 1, LC_HAIR if y % 5 != 3 else LC_HAIR_DK)
	# 장갑 장화 (주황 테두리)
	_r(img, ox + 6, oy + 25, 4, 9, RD_ARMOR)
	_r(img, ox + 12, oy + 25, 4, 9, RD_ARMOR_HI)
	_r(img, ox + 6, oy + 25, 4, 1, RD_TRIM)
	_r(img, ox + 12, oy + 25, 4, 1, RD_TRIM)
	# 검은 다리
	_r(img, ox + 6, oy + 19, 4, 6, RD_ARMOR)
	_r(img, ox + 12, oy + 19, 4, 6, RD_ARMOR_HI)
	# 장갑 몸통 + 주황 테두리 + 허리띠
	_r(img, ox + 6, oy + 7, 10, 12, RD_ARMOR)
	_r(img, ox + 4, oy + 7, 3, 4, RD_ARMOR_HI)
	_r(img, ox + 15, oy + 7, 3, 4, RD_ARMOR_HI)
	_r(img, ox + 4, oy + 11, 3, 1, RD_TRIM)
	_r(img, ox + 15, oy + 11, 3, 1, RD_TRIM)
	_ln(img, Vector2(ox + 7, oy + 9), Vector2(ox + 10, oy + 12), RD_TRIM)
	_ln(img, Vector2(ox + 15, oy + 9), Vector2(ox + 12, oy + 12), RD_TRIM)
	_px(img, ox + 11, oy + 13, RD_GLOW)
	_r(img, ox + 6, oy + 17, 10, 2, Color("#0e0c0c"))
	_px(img, ox + 10, oy + 17, Color("#9aa0a8"))
	# 왼팔 (머리를 짚은 장갑 손)
	_ln(img, Vector2(ox + 5, oy + 9), Vector2(ox + 6, oy + 4), RD_ARMOR)
	_r(img, ox + 6, oy + 3, 2, 2, Color("#121010"))
	# 얼굴 (노란 눈, 찡그린)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 3, Color("#c8a020"))
	_px(img, ox + 12, oy + 3, Color("#c8a020"))
	_r(img, ox + 10, oy + 5, 2, 1, Color("#a86a60"))
	# 앞머리·옆머리 + 머리띠
	_r(img, ox + 6, oy - 3, 10, 4, LC_HAIR)
	_r(img, ox + 14, oy + 1, 2, 7, LC_HAIR)
	_px(img, ox + 9, oy + 1, LC_HAIR)
	_px(img, ox + 12, oy + 1, LC_HAIR_DK)
	_r(img, ox + 7, oy - 3, 8, 1, Color("#3a2a20"))
	# 빛나는 주황 결정 뿔 한 쌍 (가지 친)
	for side in [0, 1]:
		var bx := ox + 8 if side == 0 else ox + 14
		var sx := -1 if side == 0 else 1
		_ln(img, Vector2(bx, oy - 4), Vector2(bx + sx * 2, oy - 11), RD_GLOW)
		_ln(img, Vector2(bx + sx, oy - 4), Vector2(bx + sx * 3, oy - 11), RD_TRIM)
		_ln(img, Vector2(bx + sx * 1, oy - 8), Vector2(bx + sx * 4, oy - 9), RD_GLOW)
		_px(img, bx + sx * 2, oy - 12, Color("#ffe8a0"))
	# 오른팔 + 지팡이
	_arm(img, Vector2(ox + 15, oy + 10), hand, RD_ARMOR, RD_ARMOR, RD_ARMOR_HI)
	_reindeer_staff(img, hand, dir, 30.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#121010"))


# ───────────────── 남부 시 협회 5과 이스마엘 ─────────────────
# 사용자 제공 일러스트 참고: 흐트러진 아주 긴 주황 머리와 머리띠, 노란 눈, 뺨의 반창고·상처, 버클 끈이 달린 검은 민소매 옷,
# 상처·핏자국 난 맨팔, 붉은 줄 검은 팔토시·장갑, 검은 바지·장화, 낮게 든 긴 검은 칼. 픽셀은 새로 그림 (게임 오리지널)

static func _is_south(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [8, 18, 1.0, 0.45], "ready": [2, 15, -1.0, 0.25], "strike": [15, 12, 1.0, 0.0], "follow": [13, 15, 1.0, 0.3]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 아주 긴 흐트러진 주황 머리 (등 뒤로 넓게)
	for y in 28:
		var wv := (y / 3) % 3
		_r(img, ox + 1 - wv - y / 8, oy + 1 + y, 7 + y / 8, 1, LC_HAIR if y % 6 != 4 else LC_HAIR_DK)
		if y < 20:
			_r(img, ox + 15, oy + 2 + y, 2 + (y / 5) % 2, 1, LC_HAIR if y % 5 != 2 else LC_HAIR_DK)
	_px(img, ox - 3, oy + 26, LC_HAIR_HI)
	_px(img, ox + 1, oy + 12, LC_HAIR_HI)
	# 검은 장화·바지 (붉은 줄)
	_r(img, ox + 6, oy + 27, 4, 7, Color("#100e10"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#141214"))
	_r(img, ox + 6, oy + 31, 4, 1, Color("#8a1c20"))
	_r(img, ox + 6, oy + 19, 4, 9, Color("#18161a"))
	_r(img, ox + 12, oy + 19, 4, 9, Color("#201e22"))
	# 검은 민소매 옷 + 버클 끈 둘
	_r(img, ox + 6, oy + 7, 10, 12, Color("#16141a"))
	_r(img, ox + 6, oy + 11, 10, 1, Color("#2e2a30"))
	_r(img, ox + 6, oy + 14, 10, 1, Color("#2e2a30"))
	_px(img, ox + 12, oy + 11, Color("#b0a8a0"))
	_px(img, ox + 9, oy + 14, Color("#b0a8a0"))
	_r(img, ox + 6, oy + 17, 10, 2, Color("#0e0c0e"))
	_px(img, ox + 10, oy + 17, Color("#8a1c20"))
	# 왼팔: 맨살(상처·핏자국) + 붉은 줄 검은 팔토시
	_r(img, ox + 4, oy + 8, 2, 5, RM_SKIN)
	_px(img, ox + 4, oy + 9, Color("#a83030"))
	_px(img, ox + 5, oy + 11, Color("#c86a5a"))
	_r(img, ox + 4, oy + 13, 2, 5, Color("#141216"))
	_px(img, ox + 4, oy + 13, Color("#8a1c20"))
	# 얼굴 (노란 눈, 뺨 반창고와 상처)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 3, Color("#c8a020"))
	_px(img, ox + 12, oy + 3, Color("#c8a020"))
	_r(img, ox + 12, oy + 5, 2, 1, Color("#e8d0b0"))
	_px(img, ox + 9, oy + 5, Color("#b84a40"))
	# 앞머리·옆머리 + 머리띠
	_r(img, ox + 6, oy - 3, 10, 4, LC_HAIR)
	_r(img, ox + 6, oy + 1, 2, 9, LC_HAIR)
	_r(img, ox + 14, oy + 1, 2, 7, LC_HAIR)
	_px(img, ox + 9, oy + 1, LC_HAIR)
	_px(img, ox + 12, oy + 1, LC_HAIR_DK)
	_px(img, ox + 5, oy - 2, LC_HAIR)
	_px(img, ox + 16, oy - 1, LC_HAIR)
	_r(img, ox + 7, oy - 3, 8, 1, Color("#4a3428"))
	# 오른팔 (맨살 → 붉은 줄 팔토시) + 긴 검은 칼
	_arm(img, Vector2(ox + 15, oy + 9), hand, RM_SKIN, Color("#141216"), Color("#8a1c20"))
	_assoc_sword(img, hand, dir, 34.0, pose != "idle")
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#121014"))


# ───────────────── 남부 리우 협회 4과 이스마엘 ─────────────────
# 사용자 제공 일러스트 참고: 아주 긴 주황 머리, 갈색 머리띠와 흰 리본, 노란 눈, 금빛 수가 놓인 진홍 재킷,
# 검은 조끼·흰 셔츠·붉은 넥타이, 검은 바지, 금빛 구두 끝, 무기 없이 맨주먹 (권법). 픽셀은 새로 그림 (게임 오리지널)

const RIO_JACKET := Color("#7a1c22")
const RIO_JACKET_HI := Color("#a02a30")
const RIO_GOLD := Color("#d8a840")


static func _is_rio(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [5, 16, 0.0, 1.0], "ready": [8, 9, 1.0, 0.0], "strike": [17, 10, 1.0, 0.0], "follow": [14, 8, 1.0, -0.3]})
	var hand: Vector2 = hd[0]
	# 아주 긴 주황 머리 (등 뒤로 넓게)
	for y in 28:
		var wv := (y / 3) % 3
		_r(img, ox + 1 - wv - y / 8, oy + 1 + y, 7 + y / 8, 1, LC_HAIR if y % 6 != 4 else LC_HAIR_DK)
	_px(img, ox - 2, oy + 22, LC_HAIR_HI)
	# 검은 바지 + 금빛 구두 끝
	_r(img, ox + 6, oy + 19, 4, 13, Color("#141216"))
	_r(img, ox + 12, oy + 19, 4, 13, Color("#1c1a1e"))
	_r(img, ox + 6, oy + 32, 4, 2, Color("#0e0c0e"))
	_r(img, ox + 12, oy + 32, 4, 2, Color("#0e0c0e"))
	_px(img, ox + 9, oy + 33, RIO_GOLD)
	_px(img, ox + 15, oy + 33, RIO_GOLD)
	# 진홍 재킷 (앞이 열림) + 검은 조끼 + 흰 셔츠·붉은 넥타이 + 금빛 수
	_r(img, ox + 5, oy + 7, 12, 13, RIO_JACKET)
	_r(img, ox + 8, oy + 7, 6, 12, Color("#141216"))
	_r(img, ox + 10, oy + 7, 2, 3, Color("#f0ece4"))
	_r(img, ox + 10, oy + 8, 1, 4, Color("#c02a2a"))
	_px(img, ox + 9, oy + 13, Color("#5a5458"))
	_px(img, ox + 12, oy + 15, Color("#5a5458"))
	_r(img, ox + 5, oy + 18, 3, 1, RIO_GOLD)
	_r(img, ox + 14, oy + 18, 3, 1, RIO_GOLD)
	_px(img, ox + 6, oy + 16, RIO_GOLD)
	_px(img, ox + 15, oy + 16, RIO_GOLD)
	_r(img, ox + 4, oy + 7, 2, 3, RIO_JACKET_HI)  # 어깨
	_r(img, ox + 16, oy + 7, 2, 3, RIO_JACKET_HI)
	# 왼팔 (진홍 소매, 주먹)
	if pose == "idle":
		_r(img, ox + 4, oy + 10, 2, 7, RIO_JACKET)
	else:
		_ln(img, Vector2(ox + 5, oy + 10), Vector2(ox + 3, oy + 14), RIO_JACKET)
		_ln(img, Vector2(ox + 3, oy + 14), Vector2(ox + 6, oy + 11), RIO_JACKET_HI)
		_r(img, ox + 6, oy + 10, 2, 2, RM_SKIN)
	# 얼굴 (노란 눈)
	_r(img, ox + 8, oy + 1, 6, 6, RM_SKIN)
	_px(img, ox + 9, oy + 3, Color("#c8a020"))
	_px(img, ox + 12, oy + 3, Color("#c8a020"))
	_px(img, ox + 9, oy + 5, Color("#e8a8a0"))
	_px(img, ox + 12, oy + 5, Color("#e8a8a0"))
	# 앞머리·옆머리 + 머리띠 + 흰 리본 (긴 리본 끈)
	_r(img, ox + 6, oy - 3, 10, 4, LC_HAIR)
	_r(img, ox + 6, oy + 1, 2, 9, LC_HAIR)
	_r(img, ox + 14, oy + 1, 2, 8, LC_HAIR)
	_px(img, ox + 10, oy + 1, LC_HAIR)
	_r(img, ox + 7, oy - 3, 8, 1, Color("#6a4a30"))
	_r(img, ox + 4, oy - 2, 3, 2, Color("#f4f0e0"))
	_ln(img, Vector2(ox + 5, oy), Vector2(ox + 5, oy + 6), Color("#e8e4d4"))
	# 오른팔 (진홍 소매) + 주먹
	_arm(img, Vector2(ox + 16, oy + 10), hand, RIO_JACKET, RIO_JACKET, RIO_JACKET_HI)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 3, 3, RM_SKIN)
	_px(img, int(hand.x) - 1, int(hand.y) + 1, Color("#c8a090"))


# ───────────────── 남부 세븐 협회 6과 이상 ─────────────────
# 사용자 제공 일러스트 참고: 덥수룩한 검은 머리, 창백한 얼굴과 회색 눈, 진녹색 재킷, 갈색 조끼(단추), 흰 셔츠와 금빛 배지,
# 검은 허리띠·바지·장화, 금빛 날밑의 긴 은빛 장검, 허리에 찬 검은 칼집. 픽셀은 새로 그림 (게임 오리지널)

const SV_HAIR := Color("#141618")
const SV_HAIR_HI := Color("#2e3236")
const SV_SKIN := Color("#f2ece6")
const SV_JACKET := Color("#1e4a3c")
const SV_JACKET_HI := Color("#2e6452")
const SV_VEST := Color("#3a2a22")
const SV_GOLD := Color("#d8b048")


## 금빛 날밑의 은빛 장검 (손잡이 → 끝)
static func _seven_sword(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 4.0, hand, Color("#1a1a1e"))
	_ln(img, hand + perp * 3.0, hand - perp * 3.0, SV_GOLD)
	_px(img, int(round(hand.x + perp.x * 3.0)), int(round(hand.y + perp.y * 3.0)), Color("#fff0b0"))
	var t := 1.0
	while t <= length:
		var p := hand + dir * t
		_px(img, int(round(p.x)), int(round(p.y)), Color("#c8ccd4"))
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), Color("#8a8e98"))
		t += 0.5
	var tip := hand + dir * (length + 1.0)
	_px(img, int(round(tip.x)), int(round(tip.y)), Color("#f0f4ff"))


static func _ys_seven(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 18, 0.75, 0.66], "ready": [13, 4, 0.2, -1.0], "strike": [14, 13, 1.0, 0.15], "follow": [9, 18, 0.7, 0.72]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 허리의 검은 칼집 (뒤로 비스듬히)
	_ln(img, Vector2(ox + 15, oy + 17), Vector2(ox - 6, oy + 24), Color("#121214"))
	_ln(img, Vector2(ox + 15, oy + 18), Vector2(ox - 6, oy + 25), Color("#24242a"))
	_px(img, ox + 14, oy + 17, SV_GOLD)
	# 검은 장화·바지
	_r(img, ox + 6, oy + 27, 4, 7, Color("#0e0e10"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#141416"))
	_r(img, ox + 6, oy + 19, 4, 9, Color("#18181c"))
	_r(img, ox + 12, oy + 19, 4, 9, Color("#202024"))
	# 진녹색 재킷 + 갈색 조끼 + 흰 셔츠 + 금빛 배지
	_r(img, ox + 5, oy + 7, 12, 13, SV_JACKET)
	_r(img, ox + 8, oy + 7, 6, 11, SV_VEST)
	_r(img, ox + 10, oy + 7, 2, 3, Color("#f0ece4"))
	_px(img, ox + 10, oy + 12, Color("#1a1410"))
	_px(img, ox + 10, oy + 14, Color("#1a1410"))
	_px(img, ox + 13, oy + 9, SV_GOLD)
	_px(img, ox + 13, oy + 10, SV_GOLD)
	_r(img, ox + 6, oy + 17, 10, 2, Color("#0e0c0c"))
	_px(img, ox + 9, oy + 17, Color("#8a8e98"))
	_r(img, ox + 4, oy + 7, 2, 3, SV_JACKET_HI)
	_r(img, ox + 16, oy + 7, 2, 3, SV_JACKET_HI)
	_r(img, ox + 5, oy + 18, 2, 2, SV_JACKET)  # 재킷 자락
	_r(img, ox + 15, oy + 18, 2, 2, SV_JACKET)
	# 왼팔 (녹색 소매)
	_r(img, ox + 4, oy + 10, 2, 8, SV_JACKET)
	_px(img, ox + 4, oy + 18, SV_SKIN)
	# 얼굴 (창백, 회색 눈, 처진 눈매)
	_r(img, ox + 8, oy + 1, 6, 6, SV_SKIN)
	_r(img, ox + 9, oy + 4, 1, 1, Color("#6a6e78"))
	_r(img, ox + 12, oy + 4, 1, 1, Color("#6a6e78"))
	_px(img, ox + 9, oy + 3, Color("#3a3e46"))
	_px(img, ox + 12, oy + 3, Color("#3a3e46"))
	# 덥수룩한 검은 머리 (앞머리가 눈 위까지)
	_r(img, ox + 6, oy - 3, 10, 5, SV_HAIR)
	_r(img, ox + 6, oy + 2, 2, 5, SV_HAIR)
	_r(img, ox + 14, oy + 2, 2, 5, SV_HAIR)
	_px(img, ox + 9, oy + 2, SV_HAIR)
	_px(img, ox + 11, oy + 2, SV_HAIR)
	_px(img, ox + 13, oy + 2, SV_HAIR)
	_px(img, ox + 5, oy - 1, SV_HAIR)
	_px(img, ox + 16, oy, SV_HAIR)
	_px(img, ox + 8, oy - 2, SV_HAIR_HI)
	_px(img, ox + 12, oy - 3, SV_HAIR_HI)
	# 오른팔 (녹색 소매) + 장검
	_arm(img, Vector2(ox + 16, oy + 10), hand, SV_JACKET, SV_JACKET, SV_JACKET_HI)
	_seven_sword(img, hand, dir, 30.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, SV_SKIN)


# ───────── W사 3등급 정리 요원 이상 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
const YW_BLACK := Color("#121418")
const YW_BLACK_HI := Color("#262a32")
const YW_BLUE := Color("#2a6ae8")
const YW_GLOW := Color("#7ad8ff")
const YW_PANTS := Color("#1e3258")
const YW_PANTS_HI := Color("#2c4676")


## 파랗게 빛나는 굽은 칼 (칼등이 휘고 날 끝이 갈고리처럼 꺾임)
static func _yw_blade(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 3.0, hand, Color("#0a0a0c"))
	_ln(img, hand + perp * 2.0, hand - perp * 2.0, YW_BLACK_HI)
	var t := 1.0
	while t <= length:
		var bend := sin(t / length * PI) * 2.5
		var p := hand + dir * t + perp * bend
		_px(img, int(round(p.x)), int(round(p.y)), YW_BLACK)
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), YW_BLUE)
		if int(t) % 3 == 0:
			_px(img, int(round(p.x + perp.x * 2.0)), int(round(p.y + perp.y * 2.0)), YW_GLOW)
		t += 0.5
	var tip := hand + dir * (length + 1.0) + perp * 1.0
	_px(img, int(round(tip.x)), int(round(tip.y)), Color("#e8f8ff"))
	_px(img, int(round(tip.x + perp.x * 1.5)), int(round(tip.y + perp.y * 1.5)), YW_GLOW)


static func _ys_w(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [5, 18, 0.6, 0.8], "ready": [13, 4, 0.2, -1.0], "strike": [15, 12, 1.0, 0.1], "follow": [9, 18, 0.7, 0.72]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 허벅지의 검은 칼집
	_ln(img, Vector2(ox + 16, oy + 18), Vector2(ox + 18, oy + 27), Color("#0a0a0c"))
	# 검은 전투화 + 파란 바지 (가운데 줄)
	_r(img, ox + 6, oy + 27, 4, 7, Color("#0c0c0e"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#101012"))
	_r(img, ox + 6, oy + 19, 4, 9, YW_PANTS)
	_r(img, ox + 12, oy + 19, 4, 9, YW_PANTS_HI)
	_px(img, ox + 8, oy + 22, YW_BLACK)
	_px(img, ox + 14, oy + 22, YW_BLACK)
	# 검은 전술복 + 조끼 (파란 W 무늬·명찰) + 벨트
	_r(img, ox + 5, oy + 7, 12, 12, YW_BLACK)
	_r(img, ox + 7, oy + 8, 8, 9, YW_BLACK_HI)
	_px(img, ox + 9, oy + 11, YW_BLUE)
	_px(img, ox + 10, oy + 12, YW_BLUE)
	_px(img, ox + 11, oy + 11, YW_BLUE)
	_px(img, ox + 12, oy + 12, YW_BLUE)
	_px(img, ox + 13, oy + 11, YW_BLUE)
	_r(img, ox + 14, oy + 9, 2, 1, YW_GLOW)
	_r(img, ox + 10, oy + 7, 2, 2, Color("#e8ecf2"))  # 셔츠 깃
	_px(img, ox + 10, oy + 9, YW_BLUE)  # 넥타이
	_r(img, ox + 6, oy + 17, 10, 2, Color("#08080a"))
	_px(img, ox + 10, oy + 17, Color("#8a8e98"))
	_r(img, ox + 4, oy + 7, 2, 3, YW_BLACK_HI)  # 어깨 보호대
	_r(img, ox + 16, oy + 7, 2, 3, YW_BLACK_HI)
	# 왼팔 (검은 장갑)
	_r(img, ox + 4, oy + 10, 2, 8, YW_BLACK)
	_r(img, ox + 4, oy + 17, 2, 2, Color("#0a0a0c"))
	# 얼굴 (창백, 회색 눈)
	_r(img, ox + 8, oy + 1, 6, 6, SV_SKIN)
	_px(img, ox + 9, oy + 4, Color("#6a6e78"))
	_px(img, ox + 12, oy + 4, Color("#6a6e78"))
	# 검은 머리 (모자 밑으로 삐져나옴)
	_r(img, ox + 6, oy + 1, 2, 6, SV_HAIR)
	_r(img, ox + 14, oy + 1, 2, 6, SV_HAIR)
	_px(img, ox + 9, oy + 2, SV_HAIR)
	_px(img, ox + 12, oy + 2, SV_HAIR)
	# 검은 모자 + 파란 W 로고 + 챙
	_r(img, ox + 6, oy - 4, 10, 5, YW_BLACK)
	_r(img, ox + 7, oy - 4, 8, 1, YW_BLACK_HI)
	_r(img, ox + 13, oy, 5, 1, Color("#0a0a0c"))
	_px(img, ox + 9, oy - 2, YW_BLUE)
	_px(img, ox + 10, oy - 1, YW_GLOW)
	_px(img, ox + 11, oy - 2, YW_BLUE)
	_px(img, ox + 12, oy - 1, YW_GLOW)
	_px(img, ox + 13, oy - 2, YW_BLUE)
	# 오른팔 (검은 소매·장갑) + 굽은 칼
	_arm(img, Vector2(ox + 16, oy + 10), hand, YW_BLACK, YW_BLACK, YW_BLACK_HI)
	_yw_blade(img, hand, dir, 24.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#0a0a0c"))


# ───────── W사 2등급 정리 요원 파우스트 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
## 파란 날이 선 긴 검 (검은 몸체에 파랗게 빛나는 날 한쪽)
static func _fw_sword(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 5.0, hand, Color("#0a0a0c"))
	_ln(img, hand + perp * 2.0, hand - perp * 2.0, YW_BLACK_HI)
	var t := 1.0
	while t <= length:
		var p := hand + dir * t
		_px(img, int(round(p.x)), int(round(p.y)), YW_BLACK)
		_px(img, int(round(p.x - perp.x)), int(round(p.y - perp.y)), YW_BLACK_HI)
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), YW_BLUE if int(t) % 4 else YW_GLOW)
		t += 0.5
	var tip := hand + dir * (length + 1.0)
	_px(img, int(round(tip.x)), int(round(tip.y)), YW_GLOW)


static func _fa_w(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [5, 18, 0.35, 0.94], "ready": [13, 4, 0.2, -1.0], "strike": [15, 12, 1.0, 0.1], "follow": [9, 18, 0.7, 0.72]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 등에 멘 두 번째 긴 칼 (비스듬히)
	_ln(img, Vector2(ox + 18, oy + 2), Vector2(ox + 2, oy + 26), Color("#0c0c10"))
	_ln(img, Vector2(ox + 19, oy + 2), Vector2(ox + 3, oy + 26), YW_BLUE)
	_px(img, ox + 18, oy + 1, YW_GLOW)
	# 검은 장화 + 파란 바지 (무릎 덧댐)
	_r(img, ox + 6, oy + 27, 4, 7, Color("#0c0c0e"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#101012"))
	_r(img, ox + 6, oy + 19, 4, 9, YW_PANTS)
	_r(img, ox + 12, oy + 19, 4, 9, YW_PANTS_HI)
	_r(img, ox + 12, oy + 23, 3, 2, YW_BLACK)
	# 검은 전술 재킷 (파란 줄무늬) + 벨트
	_r(img, ox + 5, oy + 7, 12, 12, YW_BLACK)
	_r(img, ox + 7, oy + 8, 8, 9, YW_BLACK_HI)
	_ln(img, Vector2(ox + 8, oy + 9), Vector2(ox + 13, oy + 14), YW_BLUE)
	_px(img, ox + 12, oy + 10, YW_GLOW)
	_r(img, ox + 10, oy + 7, 2, 2, Color("#e8ecf2"))
	_r(img, ox + 6, oy + 17, 10, 2, Color("#08080a"))
	_px(img, ox + 10, oy + 17, Color("#8a8e98"))
	_r(img, ox + 4, oy + 7, 2, 3, YW_BLACK_HI)
	_r(img, ox + 16, oy + 7, 2, 4, YW_BLACK_HI)  # 오른쪽 어깨 보호대
	# 왼팔
	_r(img, ox + 4, oy + 10, 2, 8, YW_BLACK)
	_r(img, ox + 4, oy + 17, 2, 2, Color("#0a0a0c"))
	# 얼굴 (창백, 하늘빛 눈, 무표정)
	_r(img, ox + 8, oy + 1, 6, 6, FA_SKIN)
	_px(img, ox + 9, oy + 4, Color("#8ab8e0"))
	_px(img, ox + 12, oy + 4, Color("#8ab8e0"))
	# 은백색 단발 (모자 밑으로 양옆 길게)
	_r(img, ox + 6, oy + 1, 2, 7, FA_HAIR)
	_r(img, ox + 14, oy + 1, 2, 7, FA_HAIR)
	_px(img, ox + 6, oy + 7, FA_HAIR_SH)
	_px(img, ox + 15, oy + 7, FA_HAIR_SH)
	_r(img, ox + 8, oy + 1, 6, 1, FA_HAIR)
	_px(img, ox + 10, oy + 2, FA_HAIR_SH)
	# 검은 모자 + 파란 W 로고
	_r(img, ox + 6, oy - 4, 10, 5, YW_BLACK)
	_r(img, ox + 7, oy - 4, 8, 1, YW_BLACK_HI)
	_r(img, ox + 13, oy, 5, 1, Color("#0a0a0c"))
	_px(img, ox + 10, oy - 2, YW_BLUE)
	_px(img, ox + 11, oy - 1, YW_GLOW)
	_px(img, ox + 12, oy - 2, YW_BLUE)
	_px(img, ox + 13, oy - 1, YW_GLOW)
	# 오른팔 + 긴 검
	_arm(img, Vector2(ox + 16, oy + 10), hand, YW_BLACK, YW_BLACK, YW_BLACK_HI)
	_fw_sword(img, hand, dir, 28.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#0a0a0c"))


# ───────── 남부 세븐 협회 4과 파우스트 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
static func _fa_seven(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 18, 0.85, 0.5], "ready": [13, 4, 0.2, -1.0], "strike": [15, 12, 1.0, 0.1], "follow": [9, 18, 0.7, 0.72]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 검은 구두·바지
	_r(img, ox + 6, oy + 27, 4, 7, Color("#0e0e10"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#141416"))
	_r(img, ox + 6, oy + 19, 4, 9, Color("#18181c"))
	_r(img, ox + 12, oy + 19, 4, 9, Color("#202024"))
	# 진녹색 긴 코트 (자락이 무릎까지) + 검은 셔츠 + 노란 넥타이
	_r(img, ox + 5, oy + 7, 12, 15, SV_JACKET)
	_r(img, ox + 4, oy + 18, 2, 5, SV_JACKET)
	_r(img, ox + 16, oy + 18, 2, 5, SV_JACKET)
	_r(img, ox + 9, oy + 7, 4, 10, Color("#16161a"))
	_px(img, ox + 10, oy + 8, SV_GOLD)
	_px(img, ox + 10, oy + 9, SV_GOLD)
	_px(img, ox + 11, oy + 10, Color("#b89030"))
	_px(img, ox + 8, oy + 13, Color("#2a2a2e"))  # 단추
	_px(img, ox + 8, oy + 15, Color("#2a2a2e"))
	_r(img, ox + 4, oy + 7, 2, 3, SV_JACKET_HI)
	_r(img, ox + 16, oy + 7, 2, 3, SV_JACKET_HI)
	# 왼팔 (검은 장갑)
	_r(img, ox + 4, oy + 10, 2, 8, SV_JACKET)
	_r(img, ox + 4, oy + 17, 2, 2, Color("#0e0e10"))
	# 얼굴 + 동그란 안경
	_r(img, ox + 8, oy + 1, 6, 6, FA_SKIN)
	_px(img, ox + 9, oy + 4, Color("#8ab8e0"))
	_px(img, ox + 12, oy + 4, Color("#8ab8e0"))
	for gx: int in [9, 12]:
		_px(img, ox + gx - 1, oy + 4, Color("#3a3a40"))
		_px(img, ox + gx + 1, oy + 4, Color("#3a3a40"))
		_px(img, ox + gx, oy + 3, Color("#3a3a40"))
		_px(img, ox + gx, oy + 5, Color("#3a3a40"))
	_px(img, ox + 10, oy + 4, Color("#3a3a40"))
	_px(img, ox + 11, oy + 4, Color("#3a3a40"))
	# 은백색 머리 (덥수룩, 어깨 위까지)
	_r(img, ox + 6, oy - 3, 10, 5, FA_HAIR)
	_r(img, ox + 6, oy + 2, 2, 6, FA_HAIR)
	_r(img, ox + 14, oy + 2, 2, 6, FA_HAIR)
	_px(img, ox + 5, oy, FA_HAIR)
	_px(img, ox + 16, oy + 1, FA_HAIR)
	_px(img, ox + 9, oy + 2, FA_HAIR)
	_px(img, ox + 12, oy + 2, FA_HAIR_SH)
	_px(img, ox + 8, oy - 2, FA_HAIR_SH)
	_px(img, ox + 13, oy - 3, FA_HAIR_SH)
	# 오른팔 (녹색 소매·검은 장갑) + 금빛 날밑 장검
	_arm(img, Vector2(ox + 16, oy + 10), hand, SV_JACKET, SV_JACKET, SV_JACKET_HI)
	_seven_sword(img, hand, dir, 30.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#0e0e10"))


# ───────── 남부 츠바이 협회 4과 파우스트 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
const ZW_JACKET := Color("#22304a")
const ZW_JACKET_HI := Color("#34466a")


## 검은 양손 대검 (긴 날·십자 날밑·긴 손잡이)
static func _zw_sword(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 7.0, hand, Color("#1a1a1e"))
	_px(img, int(round(hand.x - dir.x * 8.0)), int(round(hand.y - dir.y * 8.0)), Color("#3a3a40"))
	_ln(img, hand + perp * 4.0, hand - perp * 4.0, Color("#2a2a30"))
	var t := 1.0
	while t <= length:
		var p := hand + dir * t
		_px(img, int(round(p.x)), int(round(p.y)), Color("#2a2c32"))
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), Color("#4a4e58"))
		_px(img, int(round(p.x - perp.x)), int(round(p.y - perp.y)), Color("#16161a"))
		t += 0.5
	var tip := hand + dir * (length + 1.0)
	_px(img, int(round(tip.x)), int(round(tip.y)), Color("#8a8e98"))


static func _fa_zwei(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [8, 12, 0.55, 0.84], "ready": [12, 3, -0.3, -0.95], "strike": [15, 12, 1.0, 0.15], "follow": [9, 18, 0.7, 0.72]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 검은 구두·바지
	_r(img, ox + 6, oy + 27, 4, 7, Color("#0e0e10"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#141416"))
	_r(img, ox + 6, oy + 19, 4, 9, Color("#16161a"))
	_r(img, ox + 12, oy + 19, 4, 9, Color("#1e1e22"))
	# 남색 재킷 + 검은 셔츠·넥타이 + 금빛 배지
	_r(img, ox + 5, oy + 7, 12, 13, ZW_JACKET)
	_r(img, ox + 9, oy + 7, 4, 9, Color("#121216"))
	_px(img, ox + 10, oy + 8, Color("#2a2a30"))
	_px(img, ox + 10, oy + 10, Color("#2a2a30"))
	_px(img, ox + 14, oy + 11, Color("#e8d070"))
	_px(img, ox + 14, oy + 12, Color("#e8d070"))
	_r(img, ox + 4, oy + 7, 2, 3, ZW_JACKET_HI)
	_r(img, ox + 16, oy + 7, 2, 3, ZW_JACKET_HI)
	_r(img, ox + 5, oy + 19, 2, 2, ZW_JACKET)
	_r(img, ox + 15, oy + 19, 2, 2, ZW_JACKET)
	# 왼팔 (검은 장갑)
	_r(img, ox + 4, oy + 10, 2, 8, ZW_JACKET)
	_r(img, ox + 4, oy + 17, 2, 2, Color("#0e0e10"))
	# 얼굴 (하늘빛 눈, 반쯤 감은 눈매)
	_r(img, ox + 8, oy + 1, 6, 6, FA_SKIN)
	_px(img, ox + 9, oy + 4, Color("#8ab8e0"))
	_px(img, ox + 12, oy + 4, Color("#8ab8e0"))
	_px(img, ox + 9, oy + 3, FA_HAIR_SH)
	_px(img, ox + 12, oy + 3, FA_HAIR_SH)
	# 은백색 단발 (턱까지, 덥수룩)
	_r(img, ox + 6, oy - 3, 10, 5, FA_HAIR)
	_r(img, ox + 6, oy + 2, 2, 6, FA_HAIR)
	_r(img, ox + 14, oy + 2, 2, 6, FA_HAIR)
	_px(img, ox + 5, oy, FA_HAIR)
	_px(img, ox + 16, oy, FA_HAIR)
	_px(img, ox + 10, oy + 2, FA_HAIR)
	_px(img, ox + 13, oy + 2, FA_HAIR_SH)
	_px(img, ox + 8, oy - 2, FA_HAIR_SH)
	# 오른팔 (남색 소매·검은 장갑) + 양손 대검
	_arm(img, Vector2(ox + 16, oy + 10), hand, ZW_JACKET, ZW_JACKET, ZW_JACKET_HI)
	_zw_sword(img, hand, dir, 32.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#0e0e10"))


# ───────── K사 3등급 적출직 홍루 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
## 높게 묶은 긴 검은 머리, 남색 강화복 위로 감긴 형광 초록 관, 가슴의 K 표시, 초록 빛 날이 달린 큰 사각 언월도
const KC_SUIT := Color("#1e2a3e")
const KC_SUIT_HI := Color("#34486a")
const KC_SUIT_DK := Color("#10161f")
const KC_GLOW := Color("#7aff3a")
const KC_GLOW_DK := Color("#3aa81e")


## 긴 자루 + 넓은 사각 날 (초록 빛 테두리, 가운데 긴 구멍)
static func _kc_glaive(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 8.0, hand + dir * length, Color("#141820"))
	_ln(img, hand - dir * 8.0 + perp, hand + dir * length + perp, Color("#2a3448"))
	for k in 3:  # 자루의 초록 띠
		var q := hand + dir * (length * (0.3 + k * 0.18))
		_px(img, int(round(q.x)), int(round(q.y)), KC_GLOW)
	var base := hand + dir * length
	for t in range(0, 14):
		for w in range(-1, 6):
			var q := base + dir * t + perp * w
			var c := KC_SUIT_DK
			if w == 5 or t == 13:
				c = KC_GLOW
			elif w == 4:
				c = KC_GLOW_DK
			elif w == 2 and t > 2 and t < 11:
				c = Color(0, 0, 0, 0)  # 날 가운데 긴 구멍
			elif w == -1:
				c = Color("#2a3448")
			if c.a > 0.0:
				_px(img, int(round(q.x)), int(round(q.y)), c)


static func _hl_kcorp(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 18, 0.8, 0.6], "ready": [12, 4, -0.3, -1.0], "strike": [15, 12, 1.0, 0.15], "follow": [9, 18, 0.6, 0.8]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 긴 포니테일 (뒤로 허리까지)
	_r(img, ox + 3, oy - 3, 3, 4, HL_HAIR)
	_r(img, ox + 2, oy + 1, 3, 18, HL_HAIR)
	_r(img, ox + 1, oy + 10, 2, 9, HL_HAIR)
	_px(img, ox + 3, oy + 4, HL_HAIR_HI)
	_px(img, ox + 2, oy + 12, HL_HAIR_HI)
	_px(img, ox + 5, oy - 3, KC_GLOW_DK)  # 머리끈
	# 다리 (남색 강화복 + 초록 관)
	_r(img, ox + 6, oy + 19, 4, 15, KC_SUIT)
	_r(img, ox + 12, oy + 19, 4, 15, KC_SUIT_DK)
	_r(img, ox + 6, oy + 32, 4, 2, Color("#0c1016"))
	_r(img, ox + 12, oy + 32, 4, 2, Color("#0c1016"))
	for k in 4:
		_px(img, ox + 6 + (k % 2), oy + 22 + k * 2, KC_GLOW)
		_px(img, ox + 12, oy + 24 + k * 2, KC_GLOW_DK)
	# 몸통 (판갑 + K 표시)
	_r(img, ox + 5, oy + 7, 12, 13, KC_SUIT)
	_r(img, ox + 7, oy + 8, 8, 6, KC_SUIT_HI)
	_r(img, ox + 9, oy + 14, 4, 5, KC_SUIT_HI)
	_px(img, ox + 8, oy + 9, Color("#c8d0e0"))  # K
	_px(img, ox + 8, oy + 10, Color("#c8d0e0"))
	_px(img, ox + 8, oy + 11, Color("#c8d0e0"))
	_px(img, ox + 9, oy + 10, Color("#c8d0e0"))
	_px(img, ox + 10, oy + 9, Color("#c8d0e0"))
	_px(img, ox + 10, oy + 11, Color("#c8d0e0"))
	_px(img, ox + 12, oy + 12, KC_GLOW)
	_px(img, ox + 13, oy + 13, KC_GLOW_DK)
	# 어깨 판 + 고리 모양 초록 관
	_r(img, ox + 4, oy + 7, 3, 3, KC_SUIT_HI)
	_r(img, ox + 15, oy + 7, 3, 3, KC_SUIT_HI)
	_px(img, ox + 4, oy + 6, KC_GLOW)
	_px(img, ox + 5, oy + 6, KC_GLOW)
	_px(img, ox + 16, oy + 6, KC_GLOW)
	_px(img, ox + 17, oy + 6, KC_GLOW)
	_px(img, ox + 9, oy + 7, KC_GLOW)
	_px(img, ox + 12, oy + 7, KC_GLOW)
	# 왼팔 (관이 감긴 팔 + 장갑)
	_r(img, ox + 3, oy + 10, 2, 8, KC_SUIT)
	_px(img, ox + 3, oy + 12, KC_GLOW)
	_px(img, ox + 4, oy + 14, KC_GLOW)
	_px(img, ox + 3, oy + 16, KC_GLOW_DK)
	_r(img, ox + 3, oy + 18, 2, 2, KC_SUIT_DK)
	# 얼굴 (흰 피부, 반쯤 감은 눈) + 앞머리
	_r(img, ox + 8, oy + 1, 6, 6, HL_SKIN)
	_px(img, ox + 9, oy + 4, Color("#3a3a48"))
	_px(img, ox + 12, oy + 4, Color("#3a3a48"))
	_px(img, ox + 11, oy + 6, HL_SKIN_DK)
	_r(img, ox + 6, oy - 3, 10, 4, HL_HAIR)
	_r(img, ox + 6, oy + 1, 2, 7, HL_HAIR)
	_r(img, ox + 14, oy + 1, 2, 5, HL_HAIR)
	_px(img, ox + 10, oy + 1, HL_HAIR)
	_px(img, ox + 9, oy - 2, HL_HAIR_HI)
	_px(img, ox + 13, oy - 1, HL_HAIR_HI)
	# 오른팔 + 언월도
	_arm(img, Vector2(ox + 16, oy + 10), hand, KC_SUIT, KC_SUIT, KC_SUIT_DK)
	_kc_glaive(img, hand, dir, 26.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, KC_SUIT_DK)
	_px(img, int(hand.x), int(hand.y) - 2, KC_GLOW)


# ───────── 흑운회 와카슈 홍루 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
## 높게 묶은 긴 검은 머리(초록 머리끈), 흰 셔츠·검은 겉옷(어깨에 걸침)·검은 바지, 팔의 문신,
## 흑백 체크 손잡이의 검은 칼집과 흰 구름 무늬가 새겨진 검은 칼
const KK_COAT := Color("#16161c")
const KK_COAT_HI := Color("#2a2a34")
const KK_SHIRT := Color("#e8e8ec")
const KK_SHIRT_DK := Color("#b8b8c4")


## 검은 칼날 + 흰 구름 무늬 + 흑백 체크 손잡이
static func _kk_blade(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	for k in 6:  # 흑백 체크 손잡이
		var q := hand - dir * (k + 1)
		_px(img, int(round(q.x)), int(round(q.y)), Color("#f0f0f0") if k % 2 == 0 else Color("#101014"))
		_px(img, int(round(q.x + perp.x)), int(round(q.y + perp.y)), Color("#101014") if k % 2 == 0 else Color("#f0f0f0"))
	_ln(img, hand + perp * 2.0, hand - perp * 2.0, Color("#3a3a40"))  # 날밑
	var t := 1.0
	while t <= length:
		var p := hand + dir * t
		_px(img, int(round(p.x)), int(round(p.y)), Color("#121216"))
		_px(img, int(round(p.x + perp.x)), int(round(p.y + perp.y)), Color("#2a2a32"))
		if int(t) % 5 == 2:  # 구름 무늬
			_px(img, int(round(p.x)), int(round(p.y)), Color("#e8e8f0"))
		t += 1.0
	var tip := hand + dir * (length + 1.0)
	_px(img, int(round(tip.x)), int(round(tip.y)), Color("#c8c8d4"))


static func _hl_kurokumo(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 18, 0.7, 0.7], "ready": [13, 6, -0.6, -0.8], "strike": [15, 12, 1.0, 0.25], "follow": [9, 18, 0.5, 0.85]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 긴 포니테일 (등 뒤로 허리까지) + 초록 머리끈
	_r(img, ox + 3, oy - 4, 3, 5, HL_HAIR)
	_r(img, ox + 2, oy + 1, 4, 20, HL_HAIR)
	_r(img, ox + 1, oy + 12, 2, 10, HL_HAIR)
	_px(img, ox + 3, oy + 6, HL_HAIR_HI)
	_px(img, ox + 2, oy + 14, HL_HAIR_HI)
	_px(img, ox + 5, oy - 4, Color("#4a8a6a"))
	_px(img, ox + 4, oy - 2, Color("#4a8a6a"))
	_px(img, ox + 4, oy + 3, Color("#4a8a6a"))
	# 검은 바지 + 구두 (발목에 흰 매듭 무늬)
	_r(img, ox + 6, oy + 19, 4, 15, Color("#141418"))
	_r(img, ox + 12, oy + 19, 4, 15, Color("#1c1c22"))
	_r(img, ox + 6, oy + 33, 4, 1, Color("#08080a"))
	_r(img, ox + 12, oy + 33, 4, 1, Color("#08080a"))
	_px(img, ox + 13, oy + 31, Color("#d0d0d8"))
	# 검은 겉옷 (어깨에 걸쳐 허벅지까지)
	_r(img, ox + 4, oy + 7, 4, 15, KK_COAT)
	_r(img, ox + 14, oy + 7, 4, 15, KK_COAT)
	_r(img, ox + 4, oy + 7, 1, 13, KK_COAT_HI)
	# 흰 셔츠 (앞섶을 풀어 헤침) + 검은 허리띠, 흑백 체크 칼집 손잡이가 허리에
	_r(img, ox + 7, oy + 7, 8, 12, KK_SHIRT)
	_r(img, ox + 13, oy + 7, 2, 12, KK_SHIRT_DK)
	_px(img, ox + 10, oy + 8, HL_SKIN)
	_px(img, ox + 11, oy + 9, HL_SKIN)
	_px(img, ox + 10, oy + 10, HL_SKIN_DK)
	_r(img, ox + 6, oy + 18, 10, 2, Color("#101014"))
	_px(img, ox + 10, oy + 18, Color("#8a8a94"))
	# 왼팔 (걷어붙인 소매 + 문신)
	_r(img, ox + 3, oy + 10, 2, 4, KK_SHIRT)
	_r(img, ox + 3, oy + 14, 2, 5, HL_SKIN)
	_px(img, ox + 3, oy + 15, Color("#2a2a34"))
	_px(img, ox + 4, oy + 17, Color("#2a2a34"))
	# 얼굴 (흰 피부, 졸린 눈) + 앞머리
	_r(img, ox + 8, oy + 1, 6, 6, HL_SKIN)
	_px(img, ox + 9, oy + 4, Color("#4a3a3a"))
	_px(img, ox + 12, oy + 4, Color("#4a3a3a"))
	_px(img, ox + 9, oy + 3, HL_HAIR)
	_px(img, ox + 12, oy + 3, HL_HAIR)
	_r(img, ox + 6, oy - 3, 10, 4, HL_HAIR)
	_r(img, ox + 6, oy + 1, 2, 8, HL_HAIR)
	_r(img, ox + 14, oy + 1, 2, 7, HL_HAIR)
	_px(img, ox + 11, oy + 1, HL_HAIR)
	_px(img, ox + 9, oy - 2, HL_HAIR_HI)
	_px(img, ox + 13, oy - 1, HL_HAIR_HI)
	# 오른팔 (흰 소매 → 문신 있는 팔) + 칼
	_arm(img, Vector2(ox + 16, oy + 10), hand, KK_SHIRT, HL_SKIN, HL_SKIN_DK)
	var mid := Vector2(ox + 16, oy + 10).lerp(hand, 0.7)
	_px(img, int(mid.x), int(mid.y), Color("#2a2a34"))
	_kk_blade(img, hand, dir, 24.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, HL_SKIN)


# ───────── 남부 리우 협회 5과 홍루 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
## 높게 묶은 긴 검은 머리, 흰 셔츠·붉은 넥타이·검은 조끼(금빛 문양)·검은 정장 바지·검은 장갑·장화,
## 오른손에 낀 붉은 갈색 장식 건틀릿
const LU_SUIT := Color("#16161c")
const LU_SUIT_HI := Color("#2a2a34")
const LU_GOLD := Color("#c8a040")
const LU_GAUNT := Color("#8a3a2a")
const LU_GAUNT_HI := Color("#c86a4a")


static func _hl_liu(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 17, 0.6, 0.8], "ready": [3, 11, -1.0, 0.0], "strike": [17, 11, 1.0, 0.0], "follow": [14, 4, 0.5, -0.9]})
	var hand: Vector2 = hd[0]
	# 긴 포니테일
	_r(img, ox + 3, oy - 4, 3, 5, HL_HAIR)
	_r(img, ox + 2, oy + 1, 4, 20, HL_HAIR)
	_r(img, ox + 1, oy + 10, 2, 11, HL_HAIR)
	_px(img, ox + 3, oy + 6, HL_HAIR_HI)
	_px(img, ox + 2, oy + 15, HL_HAIR_HI)
	_px(img, ox + 5, oy - 4, Color("#4a8a6a"))
	# 검은 정장 바지 + 장화
	_r(img, ox + 6, oy + 19, 4, 15, LU_SUIT)
	_r(img, ox + 12, oy + 19, 4, 15, LU_SUIT_HI)
	_r(img, ox + 6, oy + 28, 4, 6, Color("#0c0c10"))
	_r(img, ox + 12, oy + 28, 4, 6, Color("#101016"))
	_px(img, ox + 7, oy + 33, Color("#6a5a3a"))
	_px(img, ox + 13, oy + 33, Color("#6a5a3a"))
	# 흰 셔츠 + 붉은 넥타이 + 검은 조끼(금빛 문양)
	_r(img, ox + 5, oy + 7, 12, 12, Color("#e8e8ec"))
	_r(img, ox + 6, oy + 9, 10, 10, LU_SUIT)
	_r(img, ox + 10, oy + 7, 2, 7, Color("#c8242a"))
	_px(img, ox + 10, oy + 14, Color("#8a1418"))
	_px(img, ox + 8, oy + 15, LU_GOLD)
	_px(img, ox + 9, oy + 16, LU_GOLD)
	_px(img, ox + 7, oy + 16, LU_GOLD)
	_px(img, ox + 8, oy + 17, LU_GOLD)
	_r(img, ox + 6, oy + 18, 10, 1, Color("#0c0c10"))
	# 왼팔 (흰 소매 + 검은 장갑)
	_r(img, ox + 3, oy + 9, 2, 7, Color("#e8e8ec"))
	_r(img, ox + 3, oy + 13, 2, 2, LU_SUIT)
	_r(img, ox + 3, oy + 16, 3, 3, Color("#0c0c10"))
	# 얼굴 (흰 피부, 졸린 눈) + 앞머리
	_r(img, ox + 8, oy + 1, 6, 6, HL_SKIN)
	_px(img, ox + 9, oy + 4, Color("#4a3a3a"))
	_px(img, ox + 12, oy + 4, Color("#4a3a3a"))
	_px(img, ox + 9, oy + 3, HL_HAIR)
	_px(img, ox + 12, oy + 3, HL_HAIR)
	_px(img, ox + 11, oy + 6, HL_SKIN_DK)
	_r(img, ox + 6, oy - 3, 10, 4, HL_HAIR)
	_r(img, ox + 6, oy + 1, 2, 8, HL_HAIR)
	_r(img, ox + 14, oy + 1, 2, 7, HL_HAIR)
	_px(img, ox + 11, oy + 1, HL_HAIR)
	_px(img, ox + 9, oy - 2, HL_HAIR_HI)
	# 오른팔 (흰 소매·검은 장갑) + 붉은 갈색 장식 건틀릿
	_arm(img, Vector2(ox + 16, oy + 10), hand, Color("#e8e8ec"), Color("#d8d8e0"), Color("#b8b8c4"))
	var hx := int(hand.x)
	var hy := int(hand.y)
	_r(img, hx - 2, hy - 2, 5, 5, LU_GAUNT)
	_r(img, hx - 2, hy - 2, 5, 1, LU_GAUNT_HI)
	_px(img, hx, hy, LU_GOLD)
	_px(img, hx + 2, hy + 1, Color("#5a2018"))
	_px(img, hx - 2, hy + 2, Color("#5a2018"))
	if pose == "strike" or pose == "follow":  # 주먹 끝 불씨
		_px(img, hx + 3, hy - 1, Color("#ffb040"))
		_px(img, hx + 4, hy, Color("#ff7a1a"))


# ───────── W사 2등급 정리 요원 홍루 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
## 파란 W 표시의 검은 모자, 긴 검은 머리, 검은 셔츠·넥타이, 파란 번개 무늬 전술 조끼, 남색 바지, 검은 장갑·장화,
## 끝에 푸른 빛 날이 달린 긴 창
const HW_NAVY := Color("#1e2c4a")
const HW_VEST := Color("#2a2e38")
const HW_BLUE := Color("#3a8aff")
const HW_BLUE_LT := Color("#8ac8ff")


## 긴 검은 자루 + 푸른 빛 테두리의 길고 좁은 날
static func _hw_spear(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	_ln(img, hand - dir * 10.0, hand + dir * length, Color("#16181e"))
	_ln(img, hand - dir * 10.0 + perp, hand + dir * length + perp, Color("#2a2e38"))
	for k in 3:
		var q := hand + dir * (length * (0.5 + k * 0.12))
		_px(img, int(round(q.x)), int(round(q.y)), HW_BLUE)
	var base := hand + dir * length
	for t in range(0, 14):
		var w := 2 if t < 11 else (1 if t < 13 else 0)
		for sv in range(-w, w + 1):
			var q := base + dir * t + perp * sv
			var c := Color("#20242e")
			if absi(sv) == w:
				c = HW_BLUE if t % 3 != 0 else HW_BLUE_LT
			_px(img, int(round(q.x)), int(round(q.y)), c)


static func _hl_w(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [6, 17, 0.75, 0.65], "ready": [4, 12, 1.0, -0.15], "strike": [17, 11, 1.0, 0.05], "follow": [12, 16, 0.85, 0.5]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 긴 머리 (등 뒤로)
	_r(img, ox + 3, oy + 1, 4, 20, HL_HAIR)
	_r(img, ox + 15, oy + 2, 2, 10, HL_HAIR)
	_px(img, ox + 4, oy + 8, HL_HAIR_HI)
	# 남색 바지 + 검은 장화
	_r(img, ox + 6, oy + 19, 4, 15, HW_NAVY)
	_r(img, ox + 12, oy + 19, 4, 15, HW_NAVY.darkened(0.2))
	_r(img, ox + 6, oy + 27, 4, 7, Color("#0e0e12"))
	_r(img, ox + 12, oy + 27, 4, 7, Color("#121218"))
	_r(img, ox + 6, oy + 18, 10, 2, Color("#101014"))
	_px(img, ox + 10, oy + 18, Color("#9a9aa4"))
	# 검은 셔츠 + 전술 조끼 (파란 번개 무늬)
	_r(img, ox + 5, oy + 7, 12, 12, Color("#141418"))
	_r(img, ox + 6, oy + 9, 10, 9, HW_VEST)
	_r(img, ox + 10, oy + 7, 2, 3, Color("#1a2a48"))
	for k in 5:
		_px(img, ox + 7 + k, oy + 12 + (k % 2), HW_BLUE)
	_px(img, ox + 9, oy + 14, HW_BLUE_LT)
	_r(img, ox + 6, oy + 9, 1, 9, Color("#3a3e4a"))
	# 왼팔 (모자 챙을 잡는 손: 검은 소매·장갑)
	_r(img, ox + 3, oy + 9, 2, 8, Color("#141418"))
	_r(img, ox + 3, oy + 16, 3, 3, Color("#0c0c10"))
	# 얼굴 + 앞머리 + 검은 모자 (파란 W 표시)
	_r(img, ox + 8, oy + 1, 6, 6, HL_SKIN)
	_px(img, ox + 9, oy + 4, Color("#4a3a3a"))
	_px(img, ox + 12, oy + 4, Color("#4a3a3a"))
	_px(img, ox + 11, oy + 6, HL_SKIN_DK)
	_r(img, ox + 6, oy + 1, 2, 8, HL_HAIR)
	_r(img, ox + 14, oy + 1, 2, 6, HL_HAIR)
	_r(img, ox + 6, oy - 3, 10, 4, Color("#16161c"))
	_r(img, ox + 9, oy + 0, 9, 1, Color("#101014"))  # 챙
	_px(img, ox + 9, oy - 2, HW_BLUE)
	_px(img, ox + 10, oy - 1, HW_BLUE)
	_px(img, ox + 11, oy - 2, HW_BLUE)
	_px(img, ox + 12, oy - 1, HW_BLUE)
	_px(img, ox + 13, oy - 2, HW_BLUE)
	# 오른팔 (검은 소매·장갑) + 창
	_arm(img, Vector2(ox + 16, oy + 10), hand, Color("#141418"), Color("#1a1a20"), Color("#0c0c10"))
	_hw_spear(img, hand, dir, 30.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, Color("#0c0c10"))


# ───────── 남부 디에치 협회 4과 홍루 (사용자 제공 일러스트 참고, 픽셀은 새로 그림) ─────────
## 높게 묶은 긴 검은 머리, 목까지 여민 긴 검은 수도복, 문양이 있는 노란 영대(목에서 앞으로 늘어뜨린 띠),
## 검은 바지·신발, 손에 든 금빛 큰 열쇠 지팡이
const HD_ROBE := Color("#1c1c1e")
const HD_ROBE_HI := Color("#34343a")
const HD_GOLD := Color("#e0b030")
const HD_GOLD_LT := Color("#f8e070")
const HD_GOLD_DK := Color("#9a7018")


## 금빛 열쇠 지팡이: 손잡이 쪽 둥근 고리(뒤), 긴 자루, 끝에 톱니 모양 열쇠 날
static func _hd_key(img: Image, hand: Vector2, dir: Vector2, length: float) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var back := hand - dir * 6.0
	_ln(img, back, hand + dir * length, HD_GOLD)
	_ln(img, back + perp, hand + dir * length + perp, HD_GOLD_DK)
	for a in 16:  # 고리
		var q := back - dir * 3.0 + Vector2.RIGHT.rotated(a * TAU / 16.0) * 3.0
		_px(img, int(round(q.x)), int(round(q.y)), HD_GOLD if a % 4 != 0 else HD_GOLD_LT)
	var tip := hand + dir * length
	for k in 3:  # 열쇠 날 톱니
		var q := tip - dir * (2.0 + k * 3.0)
		for w in range(1, 4 - (k % 2)):
			var r := q + perp * w
			_px(img, int(round(r.x)), int(round(r.y)), HD_GOLD if w < 3 else HD_GOLD_LT)
	_px(img, int(round(tip.x)), int(round(tip.y)), HD_GOLD_LT)
	var mid := hand + dir * (length * 0.55)
	_px(img, int(round(mid.x)), int(round(mid.y)), HD_GOLD_LT)


static func _hl_dieci(img: Image, ox: int, oy: int, pose: String) -> void:
	var cx := ox + 11
	var hd := _hand(pose, cx, oy, {"idle": [7, 12, 0.35, -0.95], "ready": [-2, 6, -0.6, -0.8], "strike": [15, 13, 1.0, 0.25], "follow": [10, 18, 0.7, 0.75]})
	var hand: Vector2 = hd[0]
	var dir: Vector2 = hd[1]
	# 높게 묶은 긴 머리 (정수리에서 등 뒤로)
	var tail := [Vector2(ox + 8, oy - 3), Vector2(ox + 5, oy - 1), Vector2(ox + 3, oy + 4), Vector2(ox + 2, oy + 10), Vector2(ox + 2, oy + 16), Vector2(ox + 3, oy + 22)]
	for i in tail.size() - 1:
		_ln(img, tail[i], tail[i + 1], HL_HAIR)
		_ln(img, tail[i] + Vector2(1, 0), tail[i + 1] + Vector2(1, 0), HL_HAIR)
	_px(img, ox + 4, oy + 6, HL_HAIR_HI)
	_r(img, ox + 7, oy - 4, 3, 2, Color("#3a3a44"))  # 머리끈
	# 바지·신발
	_r(img, ox + 7, oy + 28, 3, 6, Color("#141416"))
	_r(img, ox + 12, oy + 28, 3, 6, Color("#18181c"))
	_r(img, ox + 6, oy + 33, 4, 1, Color("#0a0a0c"))
	_r(img, ox + 12, oy + 33, 4, 1, Color("#0a0a0c"))
	# 긴 수도복 (아래로 퍼짐)
	for y in range(7, 30):
		var w := 5 + int(float(y - 7) * 0.22)
		_r(img, cx - w, oy + y, w * 2, 1, HD_ROBE)
		_px(img, cx - w, oy + y, HD_ROBE_HI)
	_r(img, cx, oy + 9, 1, 20, Color("#101012"))  # 여밈선
	for k in 3:
		_px(img, cx + 1, oy + 10 + k * 3, Color("#4a4a52"))  # 단추
	# 노란 영대 (목에서 양쪽 앞으로 늘어뜨린 띠, 문양)
	_r(img, cx - 4, oy + 8, 2, 14, HD_GOLD)
	_r(img, cx + 2, oy + 8, 2, 14, HD_GOLD)
	_px(img, cx - 4, oy + 8, HD_GOLD_LT)
	_px(img, cx + 3, oy + 8, HD_GOLD_LT)
	for k in 2:
		_px(img, cx - 4, oy + 14 + k * 4, HD_GOLD_DK)
		_px(img, cx + 3, oy + 14 + k * 4, HD_GOLD_DK)
	# 왼팔 (긴 소매)
	_r(img, ox + 4, oy + 9, 3, 10, HD_ROBE)
	_r(img, ox + 4, oy + 18, 3, 2, HL_SKIN_DK)
	# 얼굴 + 앞머리 + 높은 깃
	_r(img, ox + 8, oy + 0, 6, 6, HL_SKIN)
	_px(img, ox + 9, oy + 3, Color("#5a4a50"))
	_px(img, ox + 12, oy + 3, Color("#5a4a50"))
	_px(img, ox + 11, oy + 5, HL_SKIN_DK)
	_r(img, ox + 7, oy - 2, 8, 3, HL_HAIR)
	_r(img, ox + 6, oy - 1, 2, 9, HL_HAIR)
	_r(img, ox + 14, oy - 1, 2, 6, HL_HAIR)
	_px(img, ox + 10, oy - 1, HL_HAIR_HI)
	_r(img, ox + 8, oy + 6, 6, 2, HD_ROBE)
	# 오른팔 (검은 소매, 맨손) + 열쇠 지팡이
	_arm(img, Vector2(ox + 16, oy + 10), hand, HD_ROBE, HD_ROBE, Color("#101012"))
	_hd_key(img, hand, dir, 26.0)
	_r(img, int(hand.x) - 1, int(hand.y) - 1, 2, 2, HL_SKIN)
