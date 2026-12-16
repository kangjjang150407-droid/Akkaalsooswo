# 게임 PV 편집 (v0.9.43). 장면은 game/tests/pv.gd 로 녹화한 c01.avi ~ c13.avi (작업 폴더).
# 그림·소리 모두 게임 안 코드로 만든 것만 쓴다 (원작 이미지·영상·음악 없음). 출력: pv.mp4
# 실행: python3 make_pv.py <작업 폴더> <Galmuri 글꼴 폴더> <bgm 폴더>
import subprocess, sys, os, json
from PIL import Image, ImageDraw, ImageFont

D, F, BGM = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1280, 720
RED = (200, 40, 36); GOLD = (242, 194, 48); WHITE = (236, 232, 224); DIM = (170, 166, 160); MIRROR = (159, 216, 224)
DISC = 'Project Moon 비공식 팬게임 · 비상업 · 원작사와 무관'


def font(sz, b=True):
    return ImageFont.truetype(os.path.join(F, 'Galmuri11-Bold.ttf' if b else 'Galmuri11.ttf'), sz)


def text(d, xy, s, f, fill, anchor='la', shadow=True):
    if shadow:
        d.text((xy[0] + 3, xy[1] + 3), s, font=f, fill=(0, 0, 0, 255), anchor=anchor)
    d.text(xy, s, font=f, fill=fill, anchor=anchor)


# (장면, 태그, 큰 글씨, 작은 글씨, 음악)
CLIPS = [
    ('c01', '1-1', '뒷골목', '기본 수감자 카드', 'city'),
    ('c02', '1-5', '황금빛의 사과', 'E.G.O 4번째 성냥불·이상', 'city'),
    ('c03', '2-2', '10구 뒷골목', '콩콩이파 두목 홍루 — 난도질', 'city'),
    ('c04', '2-8', '카지노 꼭대기층', '마리아치 보스 싱클레어 · G사 일등대리 그레고르', 'city'),
    ('c05', '2-12', '얼어붙은 곳', '료.고.파. 주방장 료슈 · 료.고.파. 조수 그레고르', 'city'),
    ('c06', '3-7', '칼프 마을', 'N사 중간망치 돈키호테 · N사 중간 망치 로쟈', 'city'),
    ('c07', '3-15', '최후의 전투', '쥐는 자 파우스트 · 쥐어들 자 싱클레어', 'boss'),
    ('c08', '4-1', 'K사 연구소', 'N사 큰 망치 뫼르소 · N사 작은 망치 히스클리프', 'boss'),
    ('c09', '4-11', '로보토미 코퍼레이션 지부', '장미스패너 공방 대표 로쟈 — 한탕 해볼까', 'boss'),
    ('c10', '4-16', '놋쇠 황소', 'E.G.O 4번째 성냥불·로쟈', 'boss'),
    ('c11', '4-18', '결투', 'E.G.O 여우비·오티스', 'boss'),
    ('c12', '4-21', '자아심도', 'E.G.O 여우비·이상', 'boss'),
    ('c13', 'NEW', '거울 상점', '광기로 인격과 E.G.O 를 산다 · 거울에 비친 단테', 'bus'),
]


def caption(path, tag, big, small, col=RED):
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for y in range(H - 200, H):
        a = int(170 * (y - (H - 200)) / 200)
        d.line((0, y, W, y), fill=(0, 0, 0, a))
    x, y = 56, H - 150
    tw = d.textlength(tag, font=font(26))
    d.rectangle((x, y, x + tw + 28, y + 42), fill=col + (255,))
    d.text((x + 14, y + 8), tag, font=font(26), fill=(10, 10, 12, 255) if col == MIRROR else WHITE + (255,))
    text(d, (x, y + 54), big, font(44), WHITE + (255,))
    if small:
        text(d, (x, y + 108), small, font(24, False), GOLD + (255,))
    img.save(path)


def card(path, lines):
    img = Image.new('RGB', (W, H), (10, 8, 12))
    d = ImageDraw.Draw(img)
    for (s, sz, b, col, yy) in lines:
        if s == '|bar|':
            d.rectangle((W // 2 - 220, yy, W // 2 + 220, yy + 6), fill=RED)
            continue
        text(d, (W // 2, yy), s, font(sz, b), col, anchor='ma')
    img.save(path)


def run(args):
    subprocess.run(args, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def dur(p):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'json', p], capture_output=True, text=True).stdout
    return float(json.loads(out)['format']['duration'])


ENC = ['-c:v', 'libx264', '-crf', '19', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '30', '-c:a', 'aac', '-b:a', '160k', '-ar', '48000', '-ac', '2']
parts = []
INTRO = 3.2
card(f'{D}/intro.png', [('Project Moon 팬게임', 28, False, DIM, 240), ('PM City Survival', 80, True, WHITE, 290), ('|bar|', 0, 0, 0, 400), ('v0.9.43', 30, False, GOLD, 430)])
run(['ffmpeg', '-y', '-loop', '1', '-t', str(INTRO), '-i', f'{D}/intro.png', '-f', 'lavfi', '-t', str(INTRO), '-i', 'anullsrc=r=48000:cl=stereo',
     '-vf', 'fade=in:0:15,fade=out:st=2.7:d=0.5', *ENC, '-shortest', f'{D}/p_intro.mp4'])
parts.append(f'{D}/p_intro.mp4')

segs = []  # (음악, 시작, 끝)
t = INTRO
for (c, tag, big, small, music) in CLIPS:
    src = f'{D}/{c}.mkv'
    dd = dur(src)
    caption(f'{D}/cap_{c}.png', tag, big, small, MIRROR if c == 'c13' else RED)
    fo = max(0.0, dd - 0.3)
    co = max(0.0, dd - 0.6) if c != 'c13' else 3.0  # 거울 상점 창이 열리기 전에 글씨를 치운다
    run(['ffmpeg', '-y', '-i', src, '-loop', '1', '-i', f'{D}/cap_{c}.png',
         '-filter_complex', f'[1:v]format=rgba,fade=in:st=0.25:d=0.4:alpha=1,fade=out:st={co}:d=0.4:alpha=1[cap];[0:v][cap]overlay=0:0:shortest=1,fade=in:0:8,fade=out:st={fo}:d=0.3[v];[0:a]volume=0.55,afade=in:d=0.2,afade=out:st={fo}:d=0.3[a]',
         '-map', '[v]', '-map', '[a]', '-t', str(dd), *ENC, f'{D}/p_{c}.mp4'])
    parts.append(f'{D}/p_{c}.mp4')
    if segs and segs[-1][0] == music:
        segs[-1][2] = t + dd
    else:
        segs.append([music, t, t + dd])
    t += dd

OUTRO = 4.5
card(f'{D}/outro.png', [('PM City Survival', 64, True, WHITE, 220), ('|bar|', 0, 0, 0, 320), ('스테이지 1 ~ 4 · 거울 던전 · 거울 상점', 28, False, GOLD, 350), ('v0.9.43', 36, True, WHITE, 410), (DISC, 20, False, DIM, 640)])
run(['ffmpeg', '-y', '-loop', '1', '-t', str(OUTRO), '-i', f'{D}/outro.png', '-f', 'lavfi', '-t', str(OUTRO), '-i', 'anullsrc=r=48000:cl=stereo',
     '-vf', 'fade=in:0:15,fade=out:st=3.7:d=0.8', *ENC, '-shortest', f'{D}/p_outro.mp4'])
parts.append(f'{D}/p_outro.mp4')
segs[-1][2] = t + OUTRO
segs[0][1] = 0.0
total = t + OUTRO

with open(f'{D}/list.txt', 'w') as fl:
    for p in parts:
        fl.write(f"file '{p}'\n")
run(['ffmpeg', '-y', '-f', 'concat', '-safe', '0', '-i', f'{D}/list.txt', '-c', 'copy', f'{D}/joined.mp4'])

# 배경 음악 (게임에 이미 있는, 코드로 만든 곡): 구간마다 바꾸고 이음매는 짧게 겹친다
inputs = ['-i', f'{D}/joined.mp4']
fl = []
labels = []
for i, (m, a, b) in enumerate(segs):
    inputs += ['-stream_loop', '-1', '-i', f'{BGM}/{m}.ogg']
    ln = (b - a) + 0.6
    fade_out = 2.0 if i == len(segs) - 1 else 0.8
    fl.append(f'[{i + 1}:a]atrim=0:{ln},afade=in:d={1.2 if i == 0 else 0.4},afade=out:st={ln - fade_out}:d={fade_out},volume=0.8,adelay={int(a * 1000)}|{int(a * 1000)}[m{i}]')
    labels.append(f'[m{i}]')
fl.append(f'[0:a]{"".join(labels)}amix=inputs={len(segs) + 1}:duration=first:normalize=0,alimiter=limit=0.95[a]')
run(['ffmpeg', '-y', *inputs, '-filter_complex', ';'.join(fl), '-map', '0:v', '-map', '[a]', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', f'{D}/pv.mp4'])
print('ok', round(total, 2), 's', segs)
