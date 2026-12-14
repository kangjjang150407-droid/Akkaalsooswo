# v0.9.18 업데이트 홍보 이미지 (스테이지 3). 입력: tests/screenshot.gd 의 stageN_clean 화면, 적 그림 덤프(sp/). 작업용 임시 폴더에서 실행.
from PIL import Image, ImageDraw, ImageFont
F='/tmp/claude-0/s/462689606187/scratchpad/galmuri/package/dist/'
def font(sz,b=True): return ImageFont.truetype(F+('Galmuri11-Bold.ttf' if b else 'Galmuri11.ttf'),sz)
RED=(200,40,36); GOLD=(242,194,48); WHITE=(236,232,224); DIM=(170,166,160); BG=(14,12,16)
def text(d,xy,s,f,fill,anchor='la',shadow=True):
    if shadow: d.text((xy[0]+3,xy[1]+3),s,font=f,fill=(0,0,0),anchor=anchor)
    d.text(xy,s,font=f,fill=fill,anchor=anchor)
DISC='Project Moon 비공식 팬게임 · 비상업 · 원작사와 무관'
W,H=1920,1740
img=Image.new('RGB',(W,H),BG); d=ImageDraw.Draw(img)
text(d,(60,48),'PM City Survival',font(46),DIM)
text(d,(60,104),'v0.9.18 업데이트 — 스테이지 3 개방',font(66),WHITE)
d.rectangle((60,196,900,204),fill=RED)
text(d,(60,226),'3-1 ~ 3-15 · 새 배경 6종 · 새 적 10종',font(34),GOLD)
text(d,(1860,232),'K사 검문소에서 최후의 전투까지',font(28,False),DIM,anchor='ra')
# (파일, 자를 영역(1280x720 기준), 스테이지, 이름, 적)
P=[('stage17_clean',(60,150,700,510),'3-1 ~ 3-3','K사 검문소','K사 1·2등급 적출직'),
   ('stage20_clean',(140,110,780,470),'3-4 ~ 3-6','칼프 마을로 가는 길','N사 작은망치'),
   ('stage23_clean',(110,140,750,500),'3-7 ~ 3-10','칼프 마을','N사 작은망치 · 중간망치'),
   ('stage27_clean',(60,140,700,500),'3-11','칼프 마을','N사 큰 망치 귀도'),
   ('stage30_clean',(140,800-720+80,780,520),'3-12 ~ 3-14','지하','네 발 짐승 · 꿈틀거리는 짐승 · 이단 심문관'),
   ('stage31_clean',(180,260,820,620),'3-15','최후의 전투','N사 쥐는 자 크로머'),]
pw,ph=580,326; gx=(W-3*pw)//4; y0=300
for i,(f,box,sid,nm,en) in enumerate(P):
    x=gx+(i%3)*(pw+gx); y=y0+(i//3)*(ph+150)
    im=Image.open(f+'.png').convert('RGB').crop(box).resize((pw,ph),Image.LANCZOS)
    img.paste(im,(x,y))
    d.rectangle((x,y,x+pw-1,y+ph-1),outline=(90,80,80),width=3)
    tw=d.textlength(sid,font=font(26)); d.rectangle((x,y,x+tw+28,y+44),fill=RED); d.text((x+14,y+8),sid,font=font(26),fill=WHITE)
    text(d,(x,y+ph+14),nm,font(36),WHITE)
    text(d,(x,y+ph+60),en,font(24,False),GOLD)
# 새 적 라인업
ly=y0+2*(ph+150)+20
text(d,(60,ly),'새 적',font(40),WHITE); d.rectangle((60,ly+54,260,ly+60),fill=RED)
E=[('k_extract1','K사 1등급\n적출직'),('k_extract2','K사 2등급\n적출직'),('n_small_hammer','작은망치'),('n_mid_hammer','중간망치'),('guido','귀도'),
   ('four_beast','네 발 짐승'),('writhing_beast','꿈틀거리는 짐승'),('heretic_inquisitor','이단 심문관'),('kromer','크로머'),('kromer2','온전한 인간을\n꿈꾸는 크로머')]
sc=3; base=ly+310
sp=[]
for k,n in E:
    s=Image.open('sp/'+k+'_rest0.png').convert('RGBA'); s=s.crop(s.getbbox()); s=s.resize((s.width*sc,s.height*sc),Image.NEAREST); sp.append((s,n))
total=sum(s.width for s,_ in sp); gap=(W-120-total)/(len(sp)-1)
x=60
for s,n in sp:
    img.paste(s,(int(x),base-s.height),s)
    cx=int(x+s.width/2)
    for j,l in enumerate(n.split('\n')):
        text(d,(cx,base+14+j*28),l,font(22),GOLD if '크로머' in n else WHITE,anchor='ma')
    x+=s.width+gap
text(d,(60,H-22),DISC,font(22,False),DIM,shadow=False,anchor='ls')
text(d,(W-60,H-22),'안드로이드 / 윈도우 · 무료 · 모든 그림은 코드로 그린 픽셀 아트',font(22,False),DIM,anchor='rs',shadow=False)
img.save('15_업데이트_v0.9.18_스테이지3.png'); print(img.size)
