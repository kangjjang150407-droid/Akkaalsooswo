class_name EnemyArt2
extends RefCounted
## 스테이지 2 적 임시 픽셀 아트 (코드로 그림, 원작 이미지 추출 아님). 사용자 제공 일러스트를 참고했다. 6단계에서 교체.
## 사람형 적은 부위 설정(머리 모양·옷·무늬·무기)을 바꿔 가며 한 화가 함수(_person)로 그린다.
## 철공회 보스(상자 로봇)만 따로 그린다. 마리아치 보스 아이드는 참고 그림이 없어 임시 그림이다.

const W := 60
const H := 42
const OX := 22
const OY := 11




static func frames_for(key: String) -> SpriteFrames:
	if key == "iron_boss":
		return EnemyArt._custom(60, 56, _iron_boss, {"idle": ["rest0", "rest1"], "walk": ["rest0", "walk1"], "windup": ["raised"], "attack": ["swing", "swung"], "hurt": ["hurt"]})
	if not LOOKS.has(key):
		return null
	var look: Dictionary = LOOKS[key]
	var sf := EnemyArt._humanoid(W, H, _person.bind(look), OY + 20, Rect2i(OX + 2, OY + 20, 6, 11), Rect2i(OX + 8, OY + 20, 6, 11), OY + 9)
	if look.get("maraca", false):  # 마리아치: 마라카스를 찰칵찰칵 흔드는 예고 동작
		sf.remove_animation("windup")
		var texs: Array = []
		for pose: String in ["shake_up", "shake_down"]:
			texs.append(CharFrames._tex(EnemyArt._paint(W, H, _person.bind(look), pose)))
		CharFrames._add(sf, "windup", 12.0, true, texs)
	return sf


## 외형 설정. 색은 사용자 제공 일러스트를 보고 고른 근사값.
const LOOKS := {
	"kong_tough": {  # 세보이고 싶었던 콩콩이파 조직원: 파란 꽃무늬 셔츠, 검은 바지, 콧수염, 체인 목걸이, 마체테
		"skin": "#c89a78", "hair": "#1a1414", "hair_style": "slick", "mustache": true, "chain": true,
		"shirt": "#2a5ab8", "pat": "#e8e0c8", "pants": "#1a1a1e", "shoes": "#101012", "weapon": "machete",
	},
	"kong_hater": {  # 콩을 싫어하는 콩콩이파 조직원: 풀어헤친 노란 잎무늬 셔츠, 문신한 배, 민머리, 큰 칼
		"skin": "#c08a68", "hair_style": "bald", "chain": true, "open": true, "tattoo": "#2a3a5a",
		"shirt": "#d8b030", "pat": "#4a7a2a", "pants": "#2a2a30", "shoes": "#101012", "weapon": "cleaver",
	},
	"kong_boss": {  # 콩콩이파 보스: 초록 꽃무늬 셔츠, 넘긴 머리, 귀걸이, 문신한 팔, 카람빗
		"skin": "#c89a78", "hair": "#141012", "hair_style": "slick", "earring": true, "bare_arms": true, "tattoo": "#2a3a5a",
		"shirt": "#2a8a4a", "pat": "#e0d070", "pants": "#1a1a1e", "shoes": "#2a1a12", "weapon": "karambit",
	},
	"mariachi_joy": {  # 신나하는 마리아치 조직원: 갈색 판초(청록·흰 지그재그, 술), 곱슬 긴 머리, 콧수염, 톱니 검은 칼 + 마라카스
		"skin": "#b07a58", "hair": "#141012", "hair_style": "curly_long", "mustache": true,
		"poncho": "#6a3a22", "pat": "#4ad0d0", "pat2": "#f0f0e8", "pants": "#22222a", "shoes": "#1a1210", "weapon": "serrated", "maraca": true,
	},
	"mariachi_rhythm": {  # 리듬을 타는 마리아치 조직원: 남색 판초(노랑·민트 무늬), 짧은 머리, 콧수염, 단도 + 마라카스
		"skin": "#b07a58", "hair": "#1a1412", "hair_style": "short", "mustache": true,
		"poncho": "#1e2a5a", "pat": "#e8c840", "pat2": "#7ad8b0", "pants": "#22222a", "shoes": "#1a1210", "weapon": "dagger", "maraca": true,
	},
	"mariachi_aid": {  # 마리아치 보스 아이드: 참고 그림 없음 → 마리아치 조직원 모습을 바탕으로 한 임시 그림
		"skin": "#b07a58", "hair": "#141012", "hair_style": "curly_long", "mustache": true,
		"poncho": "#7a1a1e", "pat": "#e0b030", "pat2": "#f0f0e8", "pants": "#18181e", "shoes": "#1a1210", "weapon": "serrated", "maraca": true,
	},
	"iron_fit": {  # 운동을 많이 한 철공회 조직원: 근육, 초록 용 문신, 끝이 붉은 땋은 머리, 흰 앞치마 띠, 회색 바지, 샌들, 식칼 + 긴 꼬치
		"skin": "#c89a78", "hair": "#141012", "hair_style": "braid", "muscle": true, "bare_arms": true, "tattoo": "#2a7a4a",
		"shirt": "", "apron": "#e8e4dc", "pants": "#6a6a70", "shoes": "sandal", "weapon": "skewer",
	},
	"iron_fat": {  # 밥을 많이 먹은 철공회 조직원: 뚱뚱함, 용 문신, 풀어헤친 검은 셔츠, 염주, 붉은 술 땋은 머리, 맨발, 붉은 손잡이 고기 망치
		"skin": "#c89a78", "hair": "#141012", "hair_style": "braid", "fat": true, "open": true, "tattoo": "#2a7a4a", "beads": true,
		"shirt": "#1a1a1e", "pants": "#3a3a40", "shoes": "bare", "weapon": "hammer",
	},
	"guard_stern": {  # 무뚝뚝한 카지노 경호원: 검은 중절모, 갈색 긴 코트, 벨트, 곤봉
		"skin": "#d8b49a", "hair_style": "fedora", "hat": "#141416", "coat": "#6a4a30", "belt": true,
		"pants": "#2a2a30", "shoes": "#101012", "weapon": "baton",
	},
	"guard_resolve": {  # 마음을 다잡는 카지노 경호원: 검은 중절모, 검붉은 코트, 밧줄 철퇴
		"skin": "#d8b49a", "hair_style": "fedora", "hat": "#141416", "coat": "#6a1e22", "belt": true,
		"pants": "#2a2a30", "shoes": "#101012", "weapon": "flail",
	},
	"guard_chief": {  # 카지노 경호원 대장: 회색 중절모, 회색 코트, 체크 목도리, 장갑, 곤봉
		"skin": "#d8b49a", "hair_style": "fedora", "hat": "#6a6a70", "coat": "#5a5a60", "scarf": "#8a3a2a", "gloves": true,
		"pants": "#2a2a30", "shoes": "#101012", "weapon": "baton",
	},
	"slave": {  # 노예: 마른 몸, 해진 옷, 눈을 가린 머리, 나무 지게, 긴 곡괭이
		"skin": "#a88a70", "hair": "#2a2420", "hair_style": "hair_over", "thin": true, "rags": true, "backpack": true,
		"shirt": "#5a5044", "pants": "#4a4238", "shoes": "bare", "weapon": "pickaxe",
	},
	"frozen_slave": {  # 얼어버린 노예: 푸른 얼음 결정 가시로 뒤덮임, 얼음 낫, 새 발톱 발
		"skin": "#8aa8c0", "hair": "#2a3a4a", "hair_style": "hair_over", "thin": true, "rags": true, "ice": true,
		"shirt": "#4a6a8a", "pants": "#3a5a7a", "shoes": "talon", "weapon": "scythe",
	},
	"woken_neighbor": {  # 깨어난 이웃: 수염, 초록 재킷, 도끼, 푸른 얼음 결정 다리와 발톱
		"skin": "#c89a78", "hair": "#4a3020", "hair_style": "short", "beard": "#4a3020",
		"shirt": "#3a6a3a", "pants": "ice", "shoes": "talon", "weapon": "axe",
	},
	"pink_lure": {  # 홀리는 분홍신: 웅크린 회색 형체, 분홍 붕대
		"skin": "#8a8a90", "hair_style": "bald", "hunch": true, "bandage": "#e878a8",
		"shirt": "#6a6a72", "pants": "#5a5a62", "shoes": "#e878a8", "weapon": "claw",
	},
	"pink_charm": {  # 매혹하는 분홍신: 웅크림, 검은 머리, 분홍 소용돌이 눈, 분홍 붕대
		"skin": "#b8a8a8", "hair": "#141014", "hair_style": "hair_over", "spiral_eyes": true, "hunch": true, "bandage": "#f088b8",
		"shirt": "#2a2228", "pants": "#2a2228", "shoes": "#f088b8", "weapon": "claw",
	},
	"click_walk": {  # 또각또각? 걸어!: 청록 로봇 머리, 분홍·노랑 붕대 몸
		"skin": "#d8c8b8", "hair_style": "robot", "head": "#3ab8b0", "bandage": "#e878a8", "bandage2": "#e8d040",
		"shirt": "#d8c8b8", "pants": "#c8b8a8", "shoes": "#3ab8b0", "weapon": "claw",
	},
	"stronger_now": {  # 나 세졌어! 진짜?: 초록·빨강 조각 이어 붙인 몸, 머리 위 붉은 하트 태엽, 긴 금빛 양날 창, 가방
		"skin": "#d8b49a", "hair_style": "key", "hair": "#3a2a1a", "patch": true, "backpack": true,
		"shirt": "#3a8a4a", "pat": "#c83a3a", "pants": "#c83a3a", "shoes": "#3a8a4a", "weapon": "spear",
	},
	"wanna_hit": {  # 너 맞아볼래? 매우?: 근육질 로봇, 청록 머리, 빨강·노랑·청록 몸, 피 묻음
		"skin": "#c83a2a", "hair_style": "robot", "head": "#3ab8b0", "muscle": true, "bare_arms": true, "blood": true,
		"shirt": "#e8c030", "pat": "#3ab8b0", "pants": "#c83a2a", "shoes": "#3ab8b0", "weapon": "fist",
	},
}


static func _c(look: Dictionary, k: String, def := "#000000") -> Color:
	return Color(str(look.get(k, def)))


## 사람형 화가. 오른쪽을 본다. 몸 기준점 (OX, OY), 키 30.
static func _person(img: Image, pose: String, look: Dictionary) -> void:
	var ox := OX
	var oy := OY
	var skin := _c(look, "skin")
	var fat: bool = look.get("fat", false)
	var muscle: bool = look.get("muscle", false)
	var thin: bool = look.get("thin", false)
	var hunch: bool = look.get("hunch", false)
	var tx0 := 0 if fat else (1 if muscle else (3 if thin else 2))
	var tx1 := 16 if fat else (15 if muscle else (13 if thin else 14))
	var shirt_s := str(look.get("shirt", ""))
	var shirt := Color(shirt_s) if shirt_s != "" else skin
	# 등의 지게 / 가방
	if look.get("backpack", false):
		if look.has("patch"):
			EnemyArt._r(img, ox - 3, oy + 10, 5, 9, Color("#6a4a2a"))
			EnemyArt._r(img, ox - 3, oy + 10, 5, 1, Color("#8a6a3a"))
		else:
			EnemyArt._r(img, ox - 2, oy + 2, 2, 22, Color("#7a5a34"))
			EnemyArt._r(img, ox + 0, oy + 2, 1, 22, Color("#5a4024"))
			for y in [4, 10, 16]:
				EnemyArt._r(img, ox - 3, oy + y, 4, 1, Color("#8a6a3a"))
	# 다리
	var pants_s := str(look.get("pants", "#222"))
	var pants := Color("#7ab8e0") if pants_s == "ice" else Color(pants_s)
	var lx := 4 if thin else 3
	var lw := 3 if thin else 4
	EnemyArt._r(img, ox + lx, oy + 20, lw, 8, pants)
	EnemyArt._r(img, ox + 9, oy + 20, lw, 8, pants.darkened(0.12))
	if pants_s == "ice":  # 얼음 결정 다리
		for q: Vector2i in [Vector2i(2, 22), Vector2i(7, 24), Vector2i(8, 21), Vector2i(13, 23)]:
			EnemyArt._p(img, ox + q.x, oy + q.y, Color("#d8f0ff"))
			EnemyArt._p(img, ox + q.x, oy + q.y - 1, Color("#a8d8f8"))
	_feet(img, ox, oy, str(look.get("shoes", "#111")), skin, lx, lw)
	# 몸통
	var ty0 := 9
	var ty1 := 21 if fat else 20
	if look.has("coat"):  # 긴 코트: 무릎까지
		var coat := _c(look, "coat")
		EnemyArt._r(img, ox + 2, oy + 9, 12, 16, coat)
		EnemyArt._r(img, ox + 2, oy + 9, 1, 16, coat.darkened(0.25))
		EnemyArt._r(img, ox + 8, oy + 10, 1, 15, coat.darkened(0.3))
		EnemyArt._r(img, ox + 6, oy + 9, 4, 3, coat.lightened(0.12))
		if look.get("belt", false):
			EnemyArt._r(img, ox + 2, oy + 17, 12, 1, Color("#141012"))
			EnemyArt._p(img, ox + 9, oy + 17, Color("#c8a040"))
		if look.has("scarf"):
			var sc := _c(look, "scarf")
			EnemyArt._r(img, ox + 4, oy + 9, 9, 2, sc)
			EnemyArt._r(img, ox + 10, oy + 11, 2, 5, sc)
			for k in 4:
				EnemyArt._p(img, ox + 5 + k * 2, oy + 9, Color("#e8d8b0"))
	elif look.has("poncho"):  # 판초: 어깨에서 넓게 퍼지고 지그재그 무늬, 아래 술
		var pc := _c(look, "poncho")
		for y in range(9, 22):
			var spread := (y - 9) / 3
			EnemyArt._r(img, ox + 2 - spread, oy + y, 12 + spread * 2, 1, pc)
		for row in [13, 17]:
			for x in range(-2, 18):
				var zy: int = row + (1 if (x / 2) % 2 == 0 else 0)
				EnemyArt._p(img, ox + x, oy + zy, _c(look, "pat") if row == 13 else _c(look, "pat2"))
		for x in range(-2, 18, 2):
			EnemyArt._p(img, ox + x, oy + 22, pc.darkened(0.2))
		EnemyArt._r(img, ox + 6, oy + 9, 4, 2, pc.darkened(0.3))
	else:
		EnemyArt._r(img, ox + tx0, oy + ty0, tx1 - tx0, ty1 - ty0, shirt)
		if fat:  # 불룩한 배
			EnemyArt._ellipse(img, ox + 9.5, oy + 16, 6.5, 5.0, skin)
		if look.get("open", false):
			EnemyArt._r(img, ox + 6, oy + 9, 5, ty1 - 9, skin)
			if look.has("tattoo"):
				var tt := _c(look, "tattoo")
				for k in 5:
					EnemyArt._p(img, ox + 7 + k % 3, oy + 12 + k * 2, tt)
					EnemyArt._p(img, ox + 8 + (k + 1) % 3, oy + 13 + k * 2, tt)
		if muscle and shirt_s == "":  # 맨 윗몸: 가슴·복근 그림자, 용 문신
			EnemyArt._r(img, ox + 4, oy + 12, 8, 1, skin.darkened(0.2))
			for k in 3:
				EnemyArt._r(img, ox + 6, oy + 14 + k * 2, 4, 1, skin.darkened(0.15))
			if look.has("tattoo"):
				var tt := _c(look, "tattoo")
				for k in 6:
					EnemyArt._p(img, ox + 2 + k, oy + 10 + int(abs(sin(k)) * 3), tt)
		if look.has("pat"):  # 꽃·잎 무늬
			var pt := _c(look, "pat")
			for q: Vector2i in [Vector2i(3, 11), Vector2i(12, 10), Vector2i(4, 16), Vector2i(11, 15), Vector2i(8, 18), Vector2i(13, 19), Vector2i(2, 19)]:
				if q.x >= tx0 and q.x < tx1 and not (look.get("open", false) and q.x >= 6 and q.x <= 10):
					EnemyArt._p(img, ox + q.x, oy + q.y, pt)
					EnemyArt._p(img, ox + q.x + 1, oy + q.y, pt.darkened(0.25))
		if look.get("patch", false):  # 이어 붙인 천 조각
			for q: Vector2i in [Vector2i(3, 10), Vector2i(9, 13), Vector2i(4, 16)]:
				EnemyArt._r(img, ox + q.x, oy + q.y, 4, 3, _c(look, "pat"))
				EnemyArt._p(img, ox + q.x, oy + q.y, Color("#e8e0c8"))
		if look.get("rags", false):  # 해진 밑단
			for x in range(tx0, tx1, 2):
				EnemyArt._p(img, ox + x, oy + ty1, shirt)
		if look.has("apron"):  # 흰 앞치마 띠
			var ap := _c(look, "apron")
			EnemyArt._r(img, ox + 2, oy + 18, 12, 2, ap)
			EnemyArt._r(img, ox + 3, oy + 20, 3, 4, ap)
		if look.get("beads", false):
			for k in 6:
				EnemyArt._p(img, ox + 6 + k, oy + 9 + absi(k - 2), Color("#8a4a22"))
	if look.has("bandage"):  # 붕대 감은 몸
		var bd := _c(look, "bandage")
		var bd2 := _c(look, "bandage2", str(look["bandage"]))
		for k in 5:
			var y := 10 + k * 3
			EnemyArt._r(img, ox + tx0, oy + y, tx1 - tx0, 1, bd if k % 2 == 0 else bd2)
		EnemyArt._r(img, ox + 4, oy + 22, 4, 1, bd)
		EnemyArt._r(img, ox + 9, oy + 25, 4, 1, bd2)
	if look.get("chain", false):
		for k in 7:
			EnemyArt._p(img, ox + 5 + k, oy + 10 + (1 if k > 0 and k < 6 else 0) + (1 if k == 3 else 0), Color("#d8c060") if k % 2 == 0 else Color("#a89040"))
	if look.get("ice", false):  # 얼음 결정 가시
		for q: Vector3i in [Vector3i(2, 9, 4), Vector3i(5, 8, 3), Vector3i(12, 9, 3), Vector3i(1, 14, 3), Vector3i(14, 15, 3), Vector3i(3, 20, 2)]:
			for t in q.z:
				EnemyArt._p(img, ox + q.x - t / 2, oy + q.y - t, Color("#a8e0ff"))
				EnemyArt._p(img, ox + q.x - t / 2 + 1, oy + q.y - t, Color("#e0f8ff") if t == q.z - 1 else Color("#6ab0e0"))
	if look.get("blood", false):
		for q: Vector2i in [Vector2i(5, 12), Vector2i(10, 16), Vector2i(12, 11), Vector2i(7, 19)]:
			EnemyArt._p(img, ox + q.x, oy + q.y, Color("#7a0a0a"))
			EnemyArt._p(img, ox + q.x, oy + q.y + 1, Color("#a01414"))
	# 뒤쪽 팔
	var sleeve := skin if look.get("bare_arms", false) or shirt_s == "" else (_c(look, "coat") if look.has("coat") else (_c(look, "poncho") if look.has("poncho") else shirt))
	var bx := tx0 - 2
	EnemyArt._r(img, ox + bx, oy + 10, 2, 8, sleeve)
	var back_hand := Vector2(ox + bx + 1, oy + 18)
	if look.get("maraca", false):  # 마라카스: 예고 때 위아래로 흔든다
		var my := 18
		match pose:
			"shake_up", "raised": my = 6
			"shake_down": my = 12
		EnemyArt._r(img, ox + bx, oy + 10, 2, 8, CLEAR)
		EnemyArt._arm(img, Vector2(ox + bx + 1, oy + 10), Vector2(ox + bx, oy + my), sleeve, skin)
		back_hand = Vector2(ox + bx, oy + my)
		var top := back_hand + Vector2(0, -4)
		EnemyArt._ln(img, back_hand, back_hand + Vector2(0, -2), Color("#5a3a1a"))
		EnemyArt._ellipse(img, top.x + 0.5, top.y, 2.0, 2.4, Color("#c83a2a"))
		EnemyArt._p(img, int(top.x), int(top.y) - 1, Color("#f0d060"))
		EnemyArt._p(img, int(top.x) - 1, int(top.y) + 1, Color("#3ab0a0"))
	elif look.get("gloves", false):
		EnemyArt._p(img, int(back_hand.x), int(back_hand.y), Color("#2a2a2e"))
	else:
		EnemyArt._p(img, int(back_hand.x), int(back_hand.y), skin)
	# 머리
	var hx := ox + (6 if hunch else 4)
	var hy := oy + (4 if hunch else 0)
	if hunch:  # 웅크린 등
		EnemyArt._r(img, ox + 3, oy + 7, 10, 3, shirt)
	_head(img, hx, hy, look, skin)
	# 앞쪽 팔과 무기
	var hand_tab := _hands(str(look.get("weapon", "")))
	var pose_k := pose
	if pose_k.begins_with("shake"):
		pose_k = "raised"
	var h: Array = EnemyArt._pose_hand(pose_k, hand_tab[0], hand_tab[1], hand_tab[2], hand_tab[3])
	var hand: Vector2 = h[0] + Vector2(ox, oy)
	var dir: Vector2 = (h[1] as Vector2).normalized()
	var shoulder := Vector2(ox + tx1 - 1, oy + 10)
	if muscle:
		EnemyArt._ellipse(img, shoulder.x, shoulder.y + 1, 2.5, 2.0, sleeve)
	EnemyArt._arm(img, shoulder, hand, sleeve, skin)
	if muscle or fat:
		EnemyArt._arm(img, shoulder + Vector2(0, 1), hand + Vector2(0, 1), sleeve, skin)
	if look.get("bare_arms", false) and look.has("tattoo"):
		var mid := shoulder.lerp(hand, 0.5)
		EnemyArt._p(img, int(mid.x), int(mid.y), _c(look, "tattoo"))
		EnemyArt._p(img, int(mid.x) + 1, int(mid.y) + 1, _c(look, "tattoo"))
	_weapon(img, str(look.get("weapon", "")), hand, dir)
	EnemyArt._p(img, int(round(hand.x)), int(round(hand.y)), Color("#2a2a2e") if look.get("gloves", false) else skin)


## 무기별 손 위치·방향 [rest, raised, swing, swung] (몸 기준점 기준).
static func _hands(weapon: String) -> Array:
	match weapon:
		"pickaxe", "scythe", "axe", "hammer":  # 머리 위로 들었다가 내려찍기
			return [[Vector2(15, 17), Vector2(0.5, -1)], [Vector2(11, 3), Vector2(-0.5, -1)], [Vector2(17, 8), Vector2(1, 0.2)], [Vector2(16, 17), Vector2(0.6, 0.8)]]
		"spear":
			return [[Vector2(15, 15), Vector2(1, -0.25)], [Vector2(12, 9), Vector2(1, -0.6)], [Vector2(19, 13), Vector2(1, 0)], [Vector2(17, 15), Vector2(1, 0.15)]]
		"fist", "claw":
			return [[Vector2(15, 16), Vector2(1, 0.3)], [Vector2(13, 8), Vector2(-0.3, -1)], [Vector2(20, 12), Vector2(1, 0)], [Vector2(18, 15), Vector2(0.8, 0.6)]]
	return [[Vector2(15, 17), Vector2(0.9, 0.4)], [Vector2(12, 5), Vector2(-0.4, -1)], [Vector2(18, 12), Vector2(1, 0)], [Vector2(16, 18), Vector2(0.7, 0.75)]]


static func _feet(img: Image, ox: int, oy: int, shoes: String, skin: Color, lx: int, lw: int) -> void:
	for fx in [lx, 9]:
		match shoes:
			"bare":
				EnemyArt._r(img, ox + fx, oy + 28, lw + 1, 2, skin.darkened(0.1))
			"sandal":
				EnemyArt._r(img, ox + fx, oy + 28, lw + 1, 2, skin)
				EnemyArt._r(img, ox + fx, oy + 29, lw + 1, 1, Color("#5a3a22"))
			"talon":  # 새 발톱
				EnemyArt._r(img, ox + fx + 1, oy + 28, 2, 1, Color("#6ab0e0"))
				for k in 3:
					EnemyArt._p(img, ox + fx + k * 2 - 1, oy + 29, Color("#d8f0ff"))
					EnemyArt._p(img, ox + fx + k * 2 - 1, oy + 30, Color("#2a3a4a"))
			_:
				var c := Color(shoes)
				EnemyArt._r(img, ox + fx, oy + 28, lw + 1, 2, c)
				EnemyArt._r(img, ox + fx, oy + 28, lw + 1, 1, c.lightened(0.15))


static func _head(img: Image, hx: int, hy: int, look: Dictionary, skin: Color) -> void:
	var style := str(look.get("hair_style", "short"))
	var hair := _c(look, "hair", "#141012")
	if style == "curly_long":  # 등 뒤로 늘어진 곱슬 머리
		EnemyArt._r(img, hx - 2, hy, 8, 12, hair)
		for k in 5:
			EnemyArt._p(img, hx - 3, hy + 2 + k * 2, hair)
	if style == "robot":
		var hc := _c(look, "head")
		EnemyArt._r(img, hx - 1, hy, 10, 9, hc)
		EnemyArt._r(img, hx - 1, hy, 10, 1, hc.lightened(0.3))
		EnemyArt._r(img, hx - 1, hy + 8, 10, 1, hc.darkened(0.3))
		EnemyArt._r(img, hx + 3, hy + 3, 5, 2, Color("#101418"))
		EnemyArt._p(img, hx + 4, hy + 3, Color("#f0f0f0"))
		EnemyArt._p(img, hx + 7, hy + 3, Color("#f0f0f0"))
		EnemyArt._r(img, hx + 3, hy + 6, 4, 1, Color("#101418"))
		EnemyArt._r(img, hx + 3, hy + 9, 3, 1, hc.darkened(0.4))  # 목
		return
	# 얼굴
	EnemyArt._r(img, hx, hy + 1, 8, 8, skin)
	EnemyArt._r(img, hx, hy + 8, 8, 1, skin.darkened(0.15))
	EnemyArt._p(img, hx + 8, hy + 5, skin)  # 코
	if look.get("spiral_eyes", false):
		for e in [3, 6]:
			EnemyArt._p(img, hx + e, hy + 4, Color("#f078b0"))
			EnemyArt._p(img, hx + e + 1, hy + 4, Color("#f8c8e0"))
			EnemyArt._p(img, hx + e, hy + 5, Color("#c03880"))
	else:
		EnemyArt._p(img, hx + 4, hy + 4, Color("#141012"))
		EnemyArt._p(img, hx + 7, hy + 4, Color("#141012"))
	if look.get("mustache", false):
		EnemyArt._r(img, hx + 4, hy + 6, 5, 1, hair)
		EnemyArt._p(img, hx + 4, hy + 7, hair)
	if look.has("beard"):
		var bd := _c(look, "beard")
		EnemyArt._r(img, hx + 1, hy + 6, 7, 4, bd)
		EnemyArt._r(img, hx + 5, hy + 6, 2, 1, skin.darkened(0.3))
	match style:
		"slick":
			EnemyArt._r(img, hx, hy, 8, 2, hair)
			EnemyArt._r(img, hx, hy + 2, 3, 3, hair)
			EnemyArt._p(img, hx + 7, hy + 2, hair)
		"bald":
			EnemyArt._p(img, hx + 5, hy + 1, skin.lightened(0.3))
			EnemyArt._r(img, hx, hy + 3, 2, 3, skin.darkened(0.12))
		"short":
			EnemyArt._r(img, hx, hy, 8, 2, hair)
			EnemyArt._r(img, hx, hy + 2, 2, 3, hair)
		"curly_long":
			EnemyArt._r(img, hx, hy - 1, 8, 3, hair)
			for k in 4:
				EnemyArt._p(img, hx + k * 2, hy - 2, hair)
		"braid":
			EnemyArt._r(img, hx, hy, 8, 2, hair)
			EnemyArt._r(img, hx, hy + 2, 2, 3, hair)
			EnemyArt._ln(img, Vector2(hx - 1, hy + 3), Vector2(hx - 3, hy + 15), hair)
			EnemyArt._r(img, hx - 4, hy + 15, 2, 2, Color("#c8302a"))
		"hair_over":  # 눈을 덮은 머리
			EnemyArt._r(img, hx - 1, hy, 9, 5, hair)
			for k in 5:
				EnemyArt._r(img, hx - 1 + k * 2, hy + 5, 1, 2 + k % 2, hair)
			EnemyArt._r(img, hx - 2, hy + 2, 2, 8, hair)
		"fedora":  # 중절모
			var hat := _c(look, "hat")
			EnemyArt._r(img, hx - 2, hy + 1, 12, 1, hat)
			EnemyArt._r(img, hx, hy - 3, 8, 4, hat)
			EnemyArt._r(img, hx, hy - 1, 8, 1, Color("#2a1a1a") if hat.get_luminance() > 0.2 else Color("#5a2a2a"))
			EnemyArt._r(img, hx + 1, hy + 2, 6, 1, skin.darkened(0.3))  # 모자 그늘
		"key":  # 머리 위 붉은 하트 태엽
			EnemyArt._r(img, hx, hy, 8, 2, hair)
			EnemyArt._r(img, hx + 3, hy - 4, 1, 4, Color("#c8a040"))
			EnemyArt._ellipse(img, hx + 2.5, hy - 6, 1.6, 1.4, Color("#d83040"))
			EnemyArt._ellipse(img, hx + 5.0, hy - 6, 1.6, 1.4, Color("#d83040"))
			EnemyArt._p(img, hx + 3, hy - 4, Color("#d83040"))
	if look.get("earring", false):
		EnemyArt._p(img, hx + 1, hy + 6, Color("#e8c040"))


static func _weapon(img: Image, weapon: String, hand: Vector2, dir: Vector2) -> void:
	var perp := Vector2(-dir.y, dir.x)
	var put := func(t: float, s: float, c: Color) -> void:
		var q := hand + dir * t + perp * s
		EnemyArt._p(img, int(round(q.x)), int(round(q.y)), c)
	match weapon:
		"machete":
			for t in range(-2, 3):
				put.call(t, 0, Color("#3a2418"))
			for t in range(3, 15):
				put.call(t, 0, Color("#c8ccd0"))
				put.call(t, -1, Color("#8a9096"))
				if t > 9:
					put.call(t, -2, Color("#8a9096"))
		"cleaver":
			for t in range(-2, 4):
				put.call(t, 0, Color("#3a2418"))
			for t in range(4, 13):
				for s in range(-3, 2):
					put.call(t, s, Color("#b8bcc2") if s > -3 else Color("#e0e4e8"))
		"karambit":
			for t in range(-1, 3):
				put.call(t, 0, Color("#1a1a1e"))
			for k in 7:
				var a := k * 0.35
				put.call(3 + sin(a) * 4.0, -1.0 + (1.0 - cos(a)) * 4.0, Color("#d0d4d8"))
		"dagger":
			for t in range(-1, 2):
				put.call(t, 0, Color("#3a2418"))
			put.call(2, -1, Color("#c8a040"))
			put.call(2, 1, Color("#c8a040"))
			for t in range(2, 9):
				put.call(t, 0, Color("#d8dce0"))
		"serrated":
			for t in range(-2, 3):
				put.call(t, 0, Color("#3a2418"))
			for t in range(3, 15):
				put.call(t, 0, Color("#1a1a20"))
				put.call(t, -1, Color("#2a2a32"))
				if t % 2 == 0:
					put.call(t, -2, Color("#2a2a32"))
		"skewer":  # 식칼 + 긴 꼬치
			for t in range(-6, 20):
				put.call(t, 0, Color("#a8acb2"))
			put.call(20, 0, Color("#e0e4e8"))
			for t in range(-2, 3):
				put.call(t, 1, Color("#3a2418"))
		"hammer":  # 붉은 손잡이 고기 망치
			for t in range(-2, 11):
				put.call(t, 0, Color("#a8261e"))
			for t in range(10, 14):
				for s in range(-3, 4):
					put.call(t, s, Color("#9aa0a8") if (t + s) % 2 == 0 else Color("#6a7078"))
		"baton":
			for t in range(-2, 12):
				put.call(t, 0, Color("#141416"))
				put.call(t, 1, Color("#2a2a2e"))
		"flail":  # 밧줄 철퇴
			for t in range(0, 9):
				put.call(t, sin(t * 0.8) * 1.2, Color("#a88a5a"))
			var b := hand + dir * 11.0
			EnemyArt._ellipse(img, b.x, b.y, 2.6, 2.6, Color("#3a3a40"))
			EnemyArt._p(img, int(b.x) - 1, int(b.y) - 1, Color("#8a8a92"))
		"pickaxe":
			for t in range(-3, 17):
				put.call(t, 0, Color("#7a5a34"))
			for s in range(-6, 7):
				put.call(16 - absf(s) * 0.35, s, Color("#8a9098") if absi(s) < 5 else Color("#c8ccd0"))
		"scythe":  # 얼음 낫
			for t in range(-3, 16):
				put.call(t, 0, Color("#6ab0e0"))
			for k in 9:
				put.call(15 - k * 0.3, -k - 1, Color("#d8f4ff") if k % 3 else Color("#a8e0ff"))
				put.call(16 - k * 0.3, -k - 1, Color("#6ab0e0"))
		"axe":
			for t in range(-2, 13):
				put.call(t, 0, Color("#6a4a2a"))
			for t in range(9, 14):
				for s in range(1, 5):
					put.call(t, s, Color("#b8bcc2") if s < 4 else Color("#e0e4e8"))
		"spear":  # 금빛 양날 창
			for t in range(-14, 17):
				put.call(t, 0, Color("#d8b030"))
			for k in 4:
				put.call(17 + k, 0, Color("#f0e080"))
				put.call(-15 - k, 0, Color("#f0e080"))
				put.call(17, -1 if k < 2 else 1, Color("#c89820"))
		"claw":  # 맨손 할퀴기
			for s in [-1, 0, 1]:
				put.call(2, s, Color("#2a2228"))
				put.call(3, s * 1.5, Color("#2a2228"))
		"fist":
			for t in range(0, 3):
				for s in range(-1, 2):
					put.call(t, s, Color("#3ab8b0"))


const CLEAR := Color(0, 0, 0, 0)


# ───────────────────────── 철공회 보스 ─────────────────────────

## 철공회 보스: 녹슨 상자 로봇, 위장 무늬 판, 빛나는 가는 틈, 검은 연기를 뿜는 굴뚝 두 개, 삽 팔 + 집게 팔, 두 다리.
static func _iron_boss(img: Image, pose: String) -> void:
	var ox := 14
	var oy := 14
	var rust := Color("#8a4a26")
	var dk := Color("#4a2a18")
	# 다리
	var lift := 1 if pose == "walk1" else 0
	EnemyArt._r(img, ox + 6, oy + 30, 4, 10 - lift, Color("#3a3a3e"))
	EnemyArt._r(img, ox + 22, oy + 30, 4, 10, Color("#34343a"))
	EnemyArt._r(img, ox + 4, oy + 39 - lift, 8, 3, dk)
	EnemyArt._r(img, ox + 20, oy + 39, 8, 3, dk)
	# 몸통 상자
	EnemyArt._r(img, ox, oy + 4, 32, 27, rust)
	EnemyArt._r(img, ox, oy + 4, 32, 1, rust.lightened(0.2))
	EnemyArt._r(img, ox, oy + 30, 32, 1, dk)
	for q: Vector4i in [Vector4i(2, 8, 7, 5), Vector4i(20, 20, 9, 6), Vector4i(4, 22, 6, 5), Vector4i(23, 7, 6, 4)]:
		EnemyArt._r(img, ox + q.x, oy + q.y, q.z, q.w, Color("#4a5a3a"))
		EnemyArt._r(img, ox + q.x + 1, oy + q.y + 1, q.z - 3, q.w - 2, Color("#6a6a4a"))
	for y in [6, 29]:
		for x in range(2, 31, 5):
			EnemyArt._p(img, ox + x, oy + y, Color("#c8a070"))
	# 빛나는 틈
	EnemyArt._r(img, ox + 8, oy + 14, 16, 3, Color("#1a0e08"))
	EnemyArt._r(img, ox + 9, oy + 15, 14, 1, Color("#f0a040"))
	# 굴뚝과 연기
	for cx in [6, 22]:
		EnemyArt._r(img, ox + cx, oy - 4, 4, 9, Color("#3a3a3e"))
		EnemyArt._r(img, ox + cx - 1, oy - 5, 6, 2, Color("#2a2a2e"))
	var puff := 1 if pose == "rest1" or pose == "raised" else 0
	for k in 3:
		for cx in [8, 24]:
			EnemyArt._ellipse(img, ox + cx + k * 2 - 1 + puff, oy - 8 - k * 3 - puff, 2.4 + k * 0.6, 2.0 + k * 0.4, Color(0.08, 0.08, 0.1, 0.9 - k * 0.2))
	# 집게 팔 (뒤)
	EnemyArt._r(img, ox - 5, oy + 12, 5, 3, Color("#3a3a3e"))
	EnemyArt._ln(img, Vector2(ox - 6, oy + 15), Vector2(ox - 8, oy + 21), Color("#5a5a60"), 2)
	EnemyArt._ln(img, Vector2(ox - 3, oy + 15), Vector2(ox - 3, oy + 21), Color("#5a5a60"), 2)
	# 삽 팔 (앞)
	var tab := {"raised": [Vector2(36, 2), Vector2(0.3, -1)], "swing": [Vector2(40, 18), Vector2(1, 0.3)], "swung": [Vector2(38, 30), Vector2(0.4, 1)]}
	var h: Array = tab.get(pose, [Vector2(37, 22), Vector2(0.3, 1)])
	var sh := Vector2(ox + 31, oy + 12)
	var hand: Vector2 = h[0] + Vector2(ox - 6, oy - 4)
	var dir: Vector2 = (h[1] as Vector2).normalized()
	EnemyArt._ln(img, sh, hand, Color("#3a3a3e"), 2)
	EnemyArt._ln(img, sh + Vector2(0, 2), hand + Vector2(0, 2), Color("#2a2a2e"))
	var perp := Vector2(-dir.y, dir.x)
	for t in range(0, 6):
		for s in range(-3, 4):
			var q := hand + dir * (t + 1) + perp * s
			EnemyArt._p(img, int(round(q.x)), int(round(q.y)), Color("#7a7a80") if absi(s) < 3 else Color("#5a5a60"))
