# 커뮤니티 배포용 홍보 이미지 합성 (게임 실제 화면 + 게임 내 도트 스프라이트 + 갈무리 폰트).
# 입력: tests/screenshot.gd 로 찍은 화면(… _clean 모드는 HUD·피해 숫자 없음), 스프라이트 덤프. 경로는 작업용 임시 폴더 기준.
from PIL import Image, ImageDraw, ImageFont, ImageEnhance
import os
P='/tmp/claude-0/s/462689606187/scratchpad/promo/'
F='/tmp/claude-0/s/462689606187/scratchpad/galmuri/package/dist/'
def font(sz, bold=True): return ImageFont.truetype(F+('Galmuri11-Bold.ttf' if bold else 'Galmuri11.ttf'), sz)
RED=(200,40,36); GOLD=(242,194,48); WHITE=(236,232,224); DIM=(170,166,160)
def raw(n): return Image.open(P+'raw/'+n+'.png').convert('RGB')
def text(d, xy, s, f, fill, anchor='la', shadow=True):
    if shadow: d.text((xy[0]+4, xy[1]+4), s, font=f, fill=(0,0,0), anchor=anchor)
    d.text(xy, s, font=f, fill=fill, anchor=anchor)
def zoom(img, cx, cy, w, h, k=2):
    x0=max(0,min(img.width-w,cx-w//2)); y0=max(0,min(img.height-h,cy-h//2))
    return img.crop((x0,y0,x0+w,y0+h)).resize((w*k,h*k), Image.NEAREST)
def hgrad(img, x0, x1, a0, a1, col=(10,8,10)):
    ov=Image.new('RGBA', img.size, col+(0,)); d=ImageDraw.Draw(ov)
    for x in range(img.width):
        t=0 if x<=x0 else 1 if x>=x1 else (x-x0)/(x1-x0)
        d.line([(x,0),(x,img.height)], fill=col+(int(a0+(a1-a0)*t),))
    return Image.alpha_composite(img.convert('RGBA'), ov)
def vgrad(img, y0, y1, a0, a1, col=(10,8,10)):
    ov=Image.new('RGBA', img.size, col+(0,)); d=ImageDraw.Draw(ov)
    for y in range(img.height):
        t=0 if y<=y0 else 1 if y>=y1 else (y-y0)/(y1-y0)
        d.line([(0,y),(img.width,y)], fill=col+(int(a0+(a1-a0)*t),))
    return Image.alpha_composite(img.convert('RGBA'), ov)
CAST=[('dante','단테'),('yi_sang','이상'),('faust','파우스트'),('don_quixote','돈키호테'),('ryoshu','료슈'),('meursault','뫼르소'),('hong_lu','홍루'),('heathcliff','히스클리프'),('ishmael','이스마엘'),('rodya','로쟈'),('sinclair','싱클레어'),('outis','오티스'),('gregor','그레고르')]
def sprite(k, pose=''):
    im=Image.open(P+'sprites/'+k+(('_'+pose) if pose else '')+'.png').convert('RGBA')
    return im.crop(im.getbbox())
def body_x(im, scale):
    xs=[]; px=im.load()
    for yy in range(int(im.height*0.2), int(im.height*0.6), scale):
        for xx in range(0, im.width, scale):
            if px[xx,yy][3]>128: xs.append(xx)
    xs.sort(); return xs[len(xs)//2] if xs else im.width//2
def lineup(canvas, y_base, scale, x0, x1, name_size=22, names=True, cast=None, gap=12):
    d=ImageDraw.Draw(canvas); f=font(name_size)
    sp=[(sprite(k),n) for k,n in (cast or CAST)]
    sp=[(im.resize((im.width*scale, im.height*scale), Image.NEAREST),n) for im,n in sp]
    info=[(im,n,body_x(im,scale),d.textlength(n,font=f)) for im,n in sp]
    cs=[0.0]
    for i in range(1,len(info)):
        pim,pn,pb,pw=info[i-1]; im,n,b,w=info[i]
        need=max((pim.width-pb)+b+gap, (pw+w)/2+26)
        cs.append(cs[-1]+need)
    left=min(c-info[i][2] for i,c in enumerate(cs)); right=max(c+info[i][0].width-info[i][2] for i,c in enumerate(cs))
    off=x0+((x1-x0)-(right-left))/2-left
    for i,(im,n,b,w) in enumerate(info):
        cx=int(cs[i]+off)
        sh=Image.new('RGBA',(26*scale,14),(0,0,0,0)); ImageDraw.Draw(sh).ellipse((0,0,26*scale,14),fill=(0,0,0,150))
        canvas.alpha_composite(sh,(cx-sh.width//2, y_base-7))
        canvas.alpha_composite(im,(cx-b, y_base-im.height))
        if names: text(d,(cx, y_base+14), n, f, GOLD if n=='단테' else WHITE, anchor='ma')
    return (right-left)
DISCLAIMER='Project Moon 비공식 팬게임 · 비상업 · 원작사와 무관'

# ── 1. 대표 이미지 1920x1080
bg=zoom(raw('heohwan_clean'), 470, 495, 960, 540)
bg=ImageEnhance.Brightness(bg).enhance(0.75)
img=hgrad(bg, 700, 1250, 0, 235)
img=vgrad(img, 620, 860, 0, 245)
img=vgrad(img, 0, 110, 200, 0)
d=ImageDraw.Draw(img)
text(d,(1860,120),'PM City Survival',font(110),WHITE,anchor='ra')
d.rectangle((1860-620,250,1860,258),fill=RED)
text(d,(1860,285),'단테와 수감자들의 도시 생존 액션',font(44),GOLD,anchor='ra')
feats=['수감자를 불러 싸우는 실시간 전투','E.G.O 6종 · 최대 3개 장착','인격 카드 도상구축 · 거울 던전','안드로이드 / 윈도우 · 무료']
for i,s in enumerate(feats): text(d,(1860,380+i*60),s+'  ◆',font(33,False),WHITE,anchor='ra')
print('key lineup width', lineup(img, 1000, 4, 20, 1900, 22, gap=6))
text(d,(40,40),DISCLAIMER+'  ·  v0.9.9',font(22,False),DIM)
img.convert('RGB').save(P+'out/01_대표이미지_1920x1080.png')

# ── 2. 정사각 썸네일 1080x1080
sq=Image.new('RGBA',(1080,1080),(14,12,16,255))
b2=zoom(raw('emitter_clean'), 375, 465, 540, 540)
b2=ImageEnhance.Brightness(b2).enhance(0.55).convert('RGBA')
sq.alpha_composite(b2); sq=vgrad(sq,430,700,60,235)
d=ImageDraw.Draw(sq)
text(d,(540,90),'PM City',font(132),WHITE,anchor='ma'); text(d,(540,230),'Survival',font(132),WHITE,anchor='ma')
d.rectangle((300,385,780,393),fill=RED)
text(d,(540,415),'단테와 수감자들의 도시 생존 액션',font(33),GOLD,anchor='ma')
# 두 줄 라인업
print('sq1', lineup(sq, 800, 4, 20, 1060, 20, cast=CAST[:7], gap=6))
print('sq2', lineup(sq, 990, 4, 20, 1060, 20, cast=CAST[7:], gap=4))
d=ImageDraw.Draw(sq)
text(d,(540,1068),DISCLAIMER,font(22,False),DIM,anchor='ms')
sq.convert('RGB').save(P+'out/02_썸네일_1080x1080.png')

# ── 3~8. 기능 소개 스크린샷 (전체 화면 + 아래 설명 띠)
shots=[('heohwan_clean',(470,495),'E.G.O','홍루의 E.G.O 허환경 — 둘레의 적을 크게 베고 침잠을 건다'),
 ('chains_clean',(560,495),'E.G.O','뫼르소의 E.G.O 타인의 사슬 — 적과 함께 단테도 묶인다'),
 ('samra_clean',(520,480),'E.G.O','료슈의 E.G.O 삼라염상 — 베고 불태운다'),
 ('identity_fight_clean',(620,480),'전투','단테의 공격은 수감자를 부른다 — 카드 3장으로 인격의 기술을 쓴다'),
 ('stagger_clean',(500,500),'보스','보스의 흐트러짐을 노려라'),
 ('identity_deck',None,'도상구축','인격 카드를 모아 덱을 짠다 — 출혈 · 파열 · 화상 · 침잠'),
 ('dungeon_map',None,'거울 던전','방을 골라 내려가며 E.G.O 기프트를 모은다'),
 ('busview',None,'메피스토펠레스','버스에서 쉬고, 장비를 만들고, 다음 목적지로'),
 ('ego_bag',None,'장착','E.G.O 는 최대 3개 — 가방에서 골라 장착')]
for i,(n,ctr,tag,cap) in enumerate(shots):
    im=raw(n)
    if ctr: im=zoom(im, ctr[0], ctr[1], 960, 540)
    im=vgrad(im.convert('RGBA'),900,990,0,230)
    d=ImageDraw.Draw(im)
    tw=d.textlength(tag,font=font(33))
    d.rectangle((40,975,40+tw+36,1035),fill=RED)
    d.text((58,988),tag,font=font(33),fill=WHITE)
    text(d,(40+tw+66,988),cap,font(33,False),WHITE)
    text(d,(1880,1062),'PM City Survival · 비공식 팬게임',font(22,False),DIM,anchor='rs',shadow=False)
    im.convert('RGB').save(P+'out/%02d_%s.png'%(i+3,tag.replace(' ','_')+('_'+n.split('_')[0] if tag=='E.G.O' else '')))

# ── 10. 콜라주 2x2
col=Image.new('RGB',(1920,1080),(14,12,16))
for i,n in enumerate(['03_E.G.O_heohwan','08_도상구축','09_거울_던전','10_메피스토펠레스']):
    col.paste(Image.open(P+'out/'+n+'.png').resize((950,534),Image.LANCZOS),((i%2)*970,(i//2)*546))
col.save(P+'out/12_콜라주.png')
print('ok')
