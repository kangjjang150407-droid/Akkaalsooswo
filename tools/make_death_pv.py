# 특수 사망 연출 PV 편집 (개화 → 만개, 씨앗 → 나무). 도서관 사망은 넣지 않음 (사용자 지정).
# 입력: game/tests/death_pv.gd 로 녹화한 bloom.avi, seed.avi (작업 폴더). 출력: death_pv.mp4
# 실행: python3 make_death_pv.py <작업 폴더> <Galmuri 글꼴 폴더> <bgm 폴더>
import subprocess, sys, os, json
from PIL import Image, ImageDraw, ImageFont

D, F, BGM = sys.argv[1], sys.argv[2], sys.argv[3]
W, H = 1280, 720
RED = (200, 40, 36); GOLD = (242, 194, 48); WHITE = (236, 232, 224); DIM = (170, 166, 160)
PETAL = (255, 204, 31); LEAF = (107, 158, 56)
DISC = 'Project Moon 비공식 팬게임 · 비상업 · 원작사와 무관'


def font(sz, b=True):
    return ImageFont.truetype(os.path.join(F, 'Galmuri11-Bold.ttf' if b else 'Galmuri11.ttf'), sz)


def text(d, xy, s, f, fill, anchor='la', shadow=True):
    if shadow:
        d.text((xy[0] + 3, xy[1] + 3), s, font=f, fill=(0, 0, 0, 255), anchor=anchor)
    d.text(xy, s, font=f, fill=fill, anchor=anchor)


def card(path, lines, bar=RED):
    img = Image.new('RGB', (W, H), (10, 8, 12))
    d = ImageDraw.Draw(img)
    for (s, sz, b, col, yy) in lines:
        if s == '|bar|':
            d.rectangle((W // 2 - 200, yy, W // 2 + 200, yy + 6), fill=bar)
            continue
        text(d, (W // 2, yy), s, font(sz, b), col, anchor='ma')
    img.save(path)


def caption(path, tag, col, big, small):
    img = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for y in range(H - 200, H):
        a = int(170 * (y - (H - 200)) / 200)
        d.line((0, y, W, y), fill=(0, 0, 0, a))
    x, y = 56, H - 150
    tw = d.textlength(tag, font=font(26))
    d.rectangle((x, y, x + tw + 28, y + 42), fill=col + (255,))
    d.text((x + 14, y + 8), tag, font=font(26), fill=(12, 10, 12, 255))
    text(d, (x, y + 54), big, font(44), WHITE + (255,))
    text(d, (x, y + 108), small, font(24, False), GOLD + (255,))
    img.save(path)


def run(args):
    subprocess.run(args, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def dur(p):
    out = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'json', p], capture_output=True, text=True).stdout
    return float(json.loads(out)['format']['duration'])


ENC = ['-c:v', 'libx264', '-crf', '19', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '30', '-c:a', 'aac', '-b:a', '160k', '-ar', '48000', '-ac', '2']


def still(png, out, t, fade_out=0.5):
    run(['ffmpeg', '-y', '-loop', '1', '-t', str(t), '-i', png, '-f', 'lavfi', '-t', str(t), '-i', 'anullsrc=r=48000:cl=stereo',
         '-vf', f'fade=in:0:12,fade=out:st={t - fade_out}:d={fade_out}', *ENC, '-shortest', out])


parts = []
t = 0.0
marks = {}

card(f'{D}/intro.png', [('PM City Survival', 30, True, DIM, 240), ('특수 사망 연출', 84, True, WHITE, 290), ('|bar|', 0, 0, 0, 400),
                         ('어떤 죽음은 꽃이 되고, 어떤 죽음은 나무가 된다', 28, False, GOLD, 430)])
still(f'{D}/intro.png', f'{D}/p_intro.mp4', 3.4)
parts.append(f'{D}/p_intro.mp4'); t += 3.4

# (장면, 제목 카드, 자막, 색)
SCENES = [
    ('bloom', ('만개', '개화 E.G.O::동백 · 4-18 알싸한 꽃향기'), ('개화', '개화 5 → 만개', '맞을 때마다 개화 +1 · 5가 되면 동백꽃이 몸을 뒤덮는다'), PETAL),
    ('seed', ('씨앗', '개화 E.G.O::마름 · 4-21 자아심도'), ('씨앗', '씨앗 5 → 나무', '맞을 때마다 씨앗 +1 · 5가 되면 몸에서 나무가 자라난다'), LEAF),
]
for (c, (title, sub), (tag, big, small), col) in SCENES:
    marks[c] = t
    card(f'{D}/t_{c}.png', [(title, 96, True, col, 270), ('|bar|', 0, 0, 0, 392), (sub, 28, False, WHITE, 422)], bar=col)
    still(f'{D}/t_{c}.png', f'{D}/p_t_{c}.mp4', 2.0, 0.4)
    parts.append(f'{D}/p_t_{c}.mp4'); t += 2.0
    src = f'{D}/{c}.avi'
    dd = dur(src)
    caption(f'{D}/cap_{c}.png', tag, col, big, small)
    fo = dd - 0.6
    # 자막은 마지막 일격(약 5.5초) 전에 걷어 사망 연출을 가리지 않는다
    run(['ffmpeg', '-y', '-i', src, '-loop', '1', '-i', f'{D}/cap_{c}.png',
         '-filter_complex', f'[1:v]format=rgba,fade=in:st=0.2:d=0.4:alpha=1,fade=out:st=4.4:d=0.5:alpha=1[cap];[0:v][cap]overlay=0:0:shortest=1,fade=in:0:8,fade=out:st={fo}:d=0.6[v];[0:a]volume=0.6,afade=in:d=0.2,afade=out:st={fo}:d=0.6[a]',
         '-map', '[v]', '-map', '[a]', '-t', str(dd), *ENC, f'{D}/p_{c}.mp4'])
    parts.append(f'{D}/p_{c}.mp4'); t += dd

card(f'{D}/outro.png', [('특수 사망 연출', 64, True, WHITE, 240), ('|bar|', 0, 0, 0, 330), ('만개 · 씨앗 — 스테이지 4에서', 28, False, GOLD, 360),
                         ('PM City Survival', 36, True, DIM, 430), (DISC, 20, False, DIM, 640)])
still(f'{D}/outro.png', f'{D}/p_outro.mp4', 4.0, 0.8)
parts.append(f'{D}/p_outro.mp4')
total = t + 4.0

with open(f'{D}/list.txt', 'w') as fl:
    for p in parts:
        fl.write(f"file '{p}'\n")
run(['ffmpeg', '-y', '-f', 'concat', '-safe', '0', '-i', f'{D}/list.txt', '-c', 'copy', f'{D}/joined.mp4'])

# 배경 음악: 처음 ~ 만개 장면 끝은 camellia (4-18 곡), 씨앗 장면부터 dongrang (4-21 곡). 게임에 이미 있는, 코드로 만든 음악.
s2 = marks['seed']
run(['ffmpeg', '-y', '-i', f'{D}/joined.mp4', '-stream_loop', '-1', '-i', f'{BGM}/camellia.ogg', '-stream_loop', '-1', '-i', f'{BGM}/dongrang.ogg',
     '-filter_complex',
     f'[1:a]atrim=0:{s2 + 0.5},afade=in:d=1.5,afade=out:st={s2 - 1.0}:d=1.4,volume=0.75[m1];'
     f'[2:a]atrim=0:{total - s2 + 0.5},afade=in:d=0.8,afade=out:st={total - s2 - 2.5}:d=2.5,volume=0.75,adelay={int(s2 * 1000)}|{int(s2 * 1000)}[m2];'
     f'[0:a][m1][m2]amix=inputs=3:duration=first:normalize=0,alimiter=limit=0.95[a]',
     '-map', '0:v', '-map', '[a]', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', f'{D}/death_pv.mp4'])
print('ok', round(total, 2), 's')
