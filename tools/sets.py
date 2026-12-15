"""Generate pixel scenery layers and stage props with the game's rendering primitives."""
from city import *
import city as c
def sky(a,b):
 start(820)
 for y in range(360):
  q=min(y/226,1)
  c.d.line((0,y,820,y),tuple(round(v*(1-q)+u*q) for v,u in zip(a,b)))
 for _ in range(460):
  x=ri(1,818);y=ri(1,185)
  box(x,y,1,1,pick(['fff4db','81abbf','a782a5']))
  if ri(0,19)==3:glow(x,y,7,'c5bafa')
def diamond(x,y,w,h,col):
 poly(col,x,y-h,x+w,y,x,y+h,x-w,y)
def frame(x,y,w,h,col):
 c.d.rectangle((x,y,x+w,y+h),outline='#'+col)
def arc(x,y,r,col,width=1):
 c.d.ellipse((x-r,y-r,x+r,y+r),outline='#'+col,width=width)
def bell(x,y,s):
 box(x-1,0,2,y,'0f142a');ball(x,y,s,'12132b')
 poly('111328',x-s,y,x+s,y,x+s,y+s,x+s+4,y+s+4,x-s-4,y+s+4,x-s,y+s)
 path('de9962',x-s,y-4,x-s+4,y-s,x+3,y-s)
 box(x-s,y+1,s*2,2,'915767')
 box(x-s-3,y+s+3,s*2+7,2,'f39f60')
 diamond(x,y+s+6,2,4,'ffc169');box(x,y+s+10,1,13,'ac3d44')
 glow(x,y+s+6,17,'ff913e')
sky((12,19,51),(64,159,175))
glow(401,119,125,'a9e4fa');ball(401,119,57,'bff4fc');ball(421,109,51,'4179a0')
for j in range(66):
 x=ri(-20,820);y=ri(80,215);w=ri(20,88)
 poly('4b82a0a8',x-w,y+4,x,y-2,x+w,y,x,y+4)
for j in range(26):
 x=ri(0,820);y=ri(136,208)
 poly('344d7b',x-100,231,x,y,x+100,231)
save('roofs0')
start(1140)
for x in range(0,1150,122):
 pagoda(x,ri(94,153),6,ri(14,24),'26315d','5382a4')
save('roofs1')
start(1472)
for x in range(0,1530,119):
 y=ri(156,227)
 box(x-47,y,93,162,'122240')
 for i in range(10):
  box(x-40+i*8,y,5,20,pick(['3b5071','2e3955','c07b42']))
  box(x-40+i*8,y+6,5,1,'12142a')
 roof(x,y,68,'141a33','578ba4')
 roof(x,y+38,82,'10172c','344d75')
save('roofs2')
start()
for x in range(0,2000,275):
 box(x,0,8,290,'181633');box(x+7,0,1,290,'564458')
 for j in range(275):
  y=17+int(48*math.sin(j*math.pi/275))
  box(x+j,y,1,2,'11132a')
  if j%23==9:
   poly(pick(['b04057','e49869','494775']),x+j,y+2,x+j+8,y+2,x+j+4,y+ri(11,24))
 bell(x+74,93,14);bell(x+198,ri(68,109),9)
 for j in range(16):box(x+18*j,260,3,30,'0a1224')
 box(x,263,275,4,'151426');box(x,262,275,1,'59768e')
save('roofs3')
sky((38,15,41),(223,81,52))
ball(343,154,81,'ff995b');glow(343,169,103,'ffa451')
for i in range(56):
 x=ri(0,820);y=ri(74,186)
 box(x,y,ri(5,15),190,'80304a')
 box(x-2,y,14,3,'672040')
 for k in range(5):ball(x+k*7,y-7-k*6,k*3+5,'6825417f')
save('canal0')
start(1140)
for x in range(0,1200,135):
 y=ri(114,179)
 for r in [49,44,18]:arc(x,y,r,'451c38',3)
 for j in range(12):
  ang=j*math.pi/6
  path('451c38',x,y,x+int(math.cos(ang)*48),y+int(math.sin(ang)*48))
 box(x-32,y+36,65,90,'351932')
box(0,207,1140,21,'421931')
save('canal1')
start(1472)
for x in range(0,1550,152):
 box(x,75,25,208,'2b1228');box(x+22,74,3,207,'ac422f')
 for i in range(5):box(x-4,100+i*34,33,6,'572138')
 for u in range(2):
  poly('27142b',x+26+57*u,211,x+37+57*u,180,x+60+57*u,180,x+74+57*u,211)
  box(x+42+57*u,185,14,41,'ff6c31')
  glow(x+49+57*u,197,42,'ff4b11')
box(0,219,1472,140,'271224')
for j in range(1450):
 x=ri(0,1472);y=ri(219,285)
 box(x,y,ri(1,20),1,pick(['551831','e35229','802634','ae3530']))
save('canal2')
start()
for x in range(0,1990,246):
 for i in range(20):
  frame(x+int(18*math.sin(i*.12)),i*7,3+(i%2)*3,8,'100e20')
 box(x+13,136,14,4,'fb6632')
 glow(x+20,137,33,'ff7b2a')
 box(x-22,275,246,13,'100e20')
 for i in range(11):
  box(x-22+24*i,ri(250,271),4,30,'141023')
save('canal3')
sky((14,8,40),(141,61,140))
for x in [112,397,682]:
 for r in range(34,120,12):arc(x,146,r,'a16aab')
 for i in range(24):
  a=i*math.pi/12
  path('9152a0',x,146,x+round(math.cos(a)*119),146+round(math.sin(a)*119))
 diamond(x,146,53,124,'794b91');diamond(x,146,49,113,'e9aad9');diamond(x,146,40,100,'341949');diamond(x,146,13,63,'f7cfeb')
 glow(x,146,95,'ef99d9')
save('court0')
start(1140)
for x in range(0,1230,165):
 poly('3e1d50',x-83,0,x+83,0,x+83,59,x+63,27,x,8,x-63,27,x-83,59)
 for j in range(9):
  xx=x+j*16;y=ri(170,231)
  diamond(xx,y,ri(7,23),ri(25,77),'542759')
  path('ba75a6',xx-4,y,xx,y-22,xx+6,y)
save('court1')
start(1472)
for x in range(0,1500,170):
 for y in [11,67,221]:
  box(x-20,y,40,9,'30142e')
  box(x-20,y,40,2,'aa628f')
 box(x-11,0,22,288,'24112f');box(x-10,0,2,288,'76456f')
 diamond(x,124,18,61,'180f2c');diamond(x,124,11,43,'884874');diamond(x,124,9,35,'321634')
 glow(x,125,31,'aa458c')
save('court2')
start()
for x in range(0,2000,213):
 for i in range(4):
  xx=x+i*39;y=ri(53,152)
  box(xx,0,1,y,'3b1c45')
  diamond(xx,y,6,18,'ffc9ae');diamond(xx,y,5,16,'753f73')
  glow(xx,y,22,'de71b4')
 for j in range(7):
  h=ri(6,51)
  poly('151128',x+j*31-16,288,x+j*31+6,288-h,x+j*31+21,288)
save('court3')
# Mirror Room and portraits for the two keepers.
start(640)
box(0,0,640,360,'100f22')
for x in range(0,640,48):
 box(x,0,44,288,'211631');frame(x+2,3,40,275,'56314a')
 for y in range(0,288,48):diamond(x+22,y,9,18,'301c3b')
for x,r in [(84,49),(544,53),(315,97)]:
 for i,col in enumerate(['120f1d','a76755','2b152c','ffbe7a','291936','54355c','34284c']):
  w=r-i*2
  ball(x,163,w,col);box(x-w,163,w*2+1,127,col)
 for j in range(24):
  xx=ri(-r+17,r-17)
  box(x+xx,ri(150,207),1,ri(4,69),'88658d')
 diamond(x,170,r//2,r-11,'655486');diamond(x,170,r//2-4,r-15,'201d3d')
 glow(x,174,r,'77dccc')
 arc(x,168,r//2,'dfa879',2)
 diamond(x,168,9,23,'fad69d')
for j in range(36):
 x=ri(0,639);y=ri(0,55)
 path('984457',x,0,x,y);diamond(x,y,2,6,'f2b267')
box(0,288,640,72,'140f24')
for j in range(7):box(0,288+j*j,640,1,'563049')
for x in range(-100,800,40):path('583244',x,288,x+(x-320)//3,359)
box(0,288,640,2,'cd895d')
for x in [165,451]:
 for j in [-1,0,1]:
  y=232+8*abs(j);box(x+j*11,y,6,54,'844755');diamond(x+3+j*11,y-4,2,5,'ffd497');glow(x+3+j*11,y-4,20,'f59063')
save('mirror')
start(128,80)
for x,coat,trim in [(32,'a63848','ffb573'),(96,'285269','8de2d3')]:
 ball(x,18,13,'191125');ball(x-6,9,8,'191125')
 poly(coat,x-12,30,x+10,30,x+21,71,x-19,71)
 poly('1e1729',x-13,34,x+3,43,x-8,69,x-16,69)
 box(x-14,47,30,5,trim)
 poly('f7b182',x-8,15,x+8,15,x+7,26,x,31,x-8,25)
 path('160e23',x-8,20,x+7,20)
 if x>50:
  poly('cfd7cd',x-8,22,x,26,x+7,22,x+1,43)
  poly('162036',x-22,16,x-3,2,x+22,16);box(x-21,15,44,2,trim)
 else:
  path(trim,x-14,10,x+13,4)
  ball(x-8,25,2,trim);ball(x+8,25,2,trim)
 for side in [-1,1]:
  box(x+side*15-4,36,8,22,coat);box(x+side*15-4,55,8,4,trim);box(x+side*7-5,71,11,5,'181222')
save('keepers')
