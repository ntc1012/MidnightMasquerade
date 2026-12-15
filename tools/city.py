from PIL import Image,ImageDraw,ImageColor
from pathlib import Path
import math,random
R=random.Random(232); ri=R.randint; pick=R.choice
root=Path(__file__).resolve().parents[1]/'art'
def start(w=1920,h=360):
 global im,d
 im=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(im)
def save(n):im.save(root/(n+'.png'))
def box(x,y,w,h,c): d.rectangle((x,y,x+w-1,y+h-1),'#'+c)
def ball(x,y,r,c): d.ellipse((x-r,y-r,x+r,y+r),'#'+c)
def path(c,*a): d.line(a,'#'+c)
def poly(c,*a):d.polygon(a,'#'+c)
def glow(x,y,r,col):
 layer=Image.new('RGBA',(2*r+1,)*2)
 brush=ImageDraw.Draw(layer)
 for j in range(r,0,-1):
  brush.ellipse((r-j,r-j,r+j,r+j),ImageColor.getrgb('#'+col)+(round(160*(1-j/r)**2),))
 im.alpha_composite(layer,(x-r,y-r))
start(820)
for y in range(360):
 a=(23,20,55);b=(246,105,100)
 d.line((0,y,820,y),tuple(int(u+(v-u)*min(1,y/240)**1.42) for u,v in zip(a,b)))
for _ in range(350):box(ri(0,820),ri(0,172),1,1,pick(['f4c4a8','ac7090','db909b']))
glow(437,122,119,'ff6348');ball(437,122,62,'ff9266');ball(437,120,60,'ffcb88')
for _ in range(96):
 x=ri(0,820);y=ri(38,194)
 box(x,y,ri(9,86),ri(1,3),'bb52784e')
for _ in range(42):
 x=ri(0,820);y=ri(103,186);w=ri(30,100)
 poly('8a4269',x-w,203,x,y,x+w,203)
save('dusk')
def roof(x,y,w,ink,edge):
 poly(ink,x-w,y-8,x-w+9,y-4,x-10,y-15,x,y-22,x+10,y-15,x+w-9,y-4,x+w,y-8,x+w-5,y+1,x,y-4,x-w+5,y+1)
 path(edge,x-w,y-8,x-w+9,y-4,x-10,y-15,x,y-22,x+10,y-15,x+w-9,y-4,x+w,y-8)
 for j in range(-w+9,w-8,5):
  b=y-13+int(abs(j)/w*11);path(edge,x+j,b,x+j+j//12,b+2)
def pagoda(x,y,n,w,ink,edge):
 box(x-1,y-44,2,40,ink)
 for i in range(3):box(x-4,y-27-4*i,9,1,edge)
 for i in range(n):
  a=w+i*4
  box(x-a//2,y-8,a,200,ink)
  for j in range(-a//2+2,a//2-1,5):box(x+j,y,3,6,pick([edge,'f88c62',ink]))
  roof(x,y,a,ink,edge);y+=20
start(1140)
for i in range(70):
 x=i*17;y=ri(141,213)
 box(x,y,ri(18,41),180,'613455')
 for j in range(15):box(x+ri(0,19),y+ri(2,95),2,3,pick(['b45267','d76868','84385b']))
for x,y in [(80,118),(312,101),(544,123),(779,111),(982,99)]:pagoda(x,y,5,24,'412748','984461')
for i in range(25):
 x=ri(0,1140);y=ri(85,151)
 box(x,y,2,195,'432345');box(x-8,y+6,19,2,'432345')
save('spires')
start(1472)
for x in range(0,1472,60):
 y=ri(167,215)
 box(x,y,61,160,'301f3d')
 for k in range(4):
  for j in range(9):
   box(x+4+j*6,y+k*21,4,11,pick(['49203e','9c4051','b44e52','382245']))
   box(x+4+j*6,y+k*21+3,4,1,'48243e')
 roof(x+30,y,47,'251a34','79334d')
for x in range(-10,1472,187):
 box(x,82,5,258,'201a31');box(x-12,89,30,4,'21182e')
 for t in [0,6,18]:
  for j in range(187):box(x+j,91+t+int((21+t)*math.sin(math.pi*j/187)),1,1,'21182e')
save('district')
start(1920)
def lantern(x,y,s):
 glow(x,y,s*5,'ff4422')
 box(x-1,y-s-22,2,22,'160f24')
 ball(x,y,s,'ae233a');box(x-s+1,y-s+2,s*2-1,2*s-3,'ff4839')
 box(x-s//2,y-s+2,s,2*s-3,'ffac52')
 for j in range(-s+3,s,4):box(x-s,y+j,2*s,1,'9f243877')
 for j in [-s,s]:box(x-s+1,y+j-1,2*s-1,2,'170f24')
 box(x-1,y+s+1,2,7,'eb3541')
for x in [10,231,505,721,993,1200,1460,1750,1900]:
 y=ri(155,190)
 box(x-66,y,132,146,'1b1429')
 for j in range(15):
  box(x-60+j*8,y+15,6,44,pick(['54233b','7d3042','4f2035']))
  box(x-60+j*8,y+37,7,2,'281329')
 for j in [-58,51]:
  box(x+j,y,8,140,'100e20');box(x+j,y,2,120,'632637')
 box(x-65,y+61,132,6,'45213a')
 roof(x,y,87,'141226','b63b4c')
 for j in range(8):
  a=x-50+j*13
  box(a,y+1,12,ri(14,24),pick(['8d243a','66203b']))
  box(a+5,y+6,2,8,'de6852')
 for j in [-61,59]:lantern(x+j,y+21,8)
 for j in range(7):
  a=x+ri(-43,45);ball(a,255,4,'110f20');box(a-5,260,11,32,'110f20')
for x in range(0,1920,320):
 for j in range(320):box(x+j,21+int(43*math.sin(math.pi*j/320)),2,2,'190e20')
 for j in range(26,320,53):lantern(x+j,48+int(43*math.sin(math.pi*j/320)),ri(5,9))
save('stalls')
start(256,32)
for i in range(8):
 x=i*32
 if i<4 or i>=6:
  box(x,0,32,12,'170f22');box(x,0,32,2,'ffab71');box(x,2,32,2,'aa3641');box(x+1,5,30,3,'5a2538')
  for j in [3,24]:box(x+j,5,3,2,'e8764c')
 if i<6:
  y=12 if i<4 else 0
  box(x,y,32,32-y,'100e21')
  for j in range(y,30,8):
   for k in [1,17]:
    box(x+k,j,15,7,pick(['21142b','281a33','19152b']))
    box(x+k,j,ri(4,15),1,'3b2035')
 else:
  poly('241527',x,11,x+31,11,x+28,15,x+20,15,x+16,24,x+12,15,x+4,15)
  box(x+14,13,4,4,'e94a43')
save('tiles')
