# 신규 인격 실루엣 이미지: IdentityArt 그림(idle)을 검은 실루엣 + 금빛 테두리로. 실행: python3 make_silhouette.py <출력.png> (cam_idle.png 가 현재 폴더에 있어야 함)
import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
F='/tmp/claude-0/s/462689606187/scratchpad/galmuri/package/dist/'
W,H=1280,720
art=Image.open('cam_idle.png').convert('RGBA')
S=8
art=art.resize((art.width*S,art.height*S),Image.NEAREST)
a=art.split()[3].point(lambda v:255 if v>0 else 0)
# 배경: 어두운 남색 → 아래쪽 은은한 금빛
bg=Image.new('RGB',(W,H))
d=ImageDraw.Draw(bg)
for y in range(H):
    t=y/H
    d.line((0,y,W,y),fill=(int(14+30*t*t),int(12+22*t*t),int(18+6*t)))
x0=(W-art.width)//2; y0=H-art.height-70
# 뒤쪽 금빛 후광
glow=Image.new('L',(W,H),0)
glow.paste(a,(x0,y0))
glow=glow.filter(ImageFilter.GaussianBlur(26))
gold=Image.new('RGB',(W,H),(240,180,40))
bg=Image.composite(gold,bg,glow.point(lambda v:int(v*0.55)))
# 테두리 빛 (가는 금색)
rim=Image.new('L',(W,H),0); rim.paste(a,(x0,y0))
rim=rim.filter(ImageFilter.MaxFilter(5))
bg=Image.composite(Image.new('RGB',(W,H),(255,214,90)),bg,rim.point(lambda v:int(v*0.9)))
# 실루엣 (검정)
sil=Image.new('L',(W,H),0); sil.paste(a,(x0,y0))
bg=Image.composite(Image.new('RGB',(W,H),(6,5,8)),bg,sil)
dd=ImageDraw.Draw(bg)
def t(xy,s,sz,col,b=True,anchor='ma'):
    f=ImageFont.truetype(F+('Galmuri11-Bold.ttf' if b else 'Galmuri11.ttf'),sz)
    dd.text((xy[0]+3,xy[1]+3),s,font=f,fill=(0,0,0),anchor=anchor)
    dd.text(xy,s,font=f,fill=col,anchor=anchor)
t((W//2,34),'신규 인격 카드',30,(236,232,224))
dd.rectangle((W//2-160,78,W//2+160,82),fill=(200,40,36))
t((W//2,H-58),'???',44,(255,214,90))
t((W-24,H-30),'Project Moon 비공식 팬게임 · 준비 중',18,(150,146,140),False,'ra')
bg.save(sys.argv[1])
