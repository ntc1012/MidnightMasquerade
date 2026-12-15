from PIL import Image,ImageDraw
from pathlib import Path
import random,math,wave,numpy as np
root=Path(__file__).resolve().parents[1]
black='#110d21';bone='#ffeab4';red='#ed3042';gold='#ff9951';wine='#92243d';jade='#5bdfd8'
for kind in range(3):
 sheet=Image.new('RGBA',(768,384))
 for row in range(4):
  for i in range(8):
   t=i*math.pi/4;bob=round(math.sin(t)*2);s=round(math.cos(t)*6)
   pose=[0,-1,1,0][row]
   x=48+pose*6;y=34+bob+pose*3
   tile=Image.new('RGBA',(96,96));d=ImageDraw.Draw(tile)
   def poly(c,*a):d.polygon(a,c)
   def line(c,w,*a):d.line(a,c,w)
   def circ(x,y,r,c):d.ellipse((x-r,y-r,x+r,y+r),c)
   if kind==0:
    for j in [1,-1]:
     line(black,8,x+j*6,y+17,48+j*(10+s),77,54+j*(10+s),77)
     line(wine,3,x+j*6,y+14,48+j*(10+s),72)
    poly(black,x-16,y,x+12,y-1,x+18,y+36,x-25,y+31)
    poly('#482043',x-15,y+2,x+6,y+1,x+11,y+28,x-20,y+27)
    line(wine,6,x-17,y+15,x+11,y+13)
    line(gold,2,x-16,y+16,x+10,y+14)
    line(black,11,x-9,y+3,x-18,y+17,x-11,y+24)
    line(red,2,x-12,y+1,x-20,y+16,x-15,y+18)
    arm=x+18+pose*12
    line(black,10,x+8,y+4,arm,y+10);circ(arm,y+10,4,bone)
    circ(x+2,y-6,12,black)
    poly(bone,x-4,y-11,x+12,y-11,x+10,y+1,x+4,y+6,x,y+2)
    line(red,3,x+4,y-5,x+12,y-7)
    poly(black,x-25,y-7,x-6,y-24,x+7,y-23,x+24,y-10)
    line(gold,2,x-24,y-7,x+24,y-10)
    for j in range(-18,19,6):line(wine,1,x,y-22,x+j,y-11)
    line(red,2,x-18,y-5,x-19+s,y+12)
   if kind==1:
    y+=8
    for j in [-1,0,1]:
     line(red,3,x+j*6,y+12,x+j*9-s,y+25,x+j*11+s,y+32)
     line(gold,1,x+j*6,y+12,x+j*9-s,y+25)
    for r,c in [(19,black),(17,'#922141'),(14,red),(10,gold)]:circ(x,y,r,c)
    for j in [-12,-6,0,6,12]:line(wine,1,x-15,y+j,x+15,y+j)
    for j in [-17,16]:line(black,5,x-12,y+j,x+12,y+j)
    poly(black,x-12,y-6,x+13,y-6,x+8,y+7,x-7,y+7)
    circ(x+3,y,5,bone);line(black,2,x+3,y-4,x+3,y+4)
    for j in [-1,1]:line(gold,2,x+j*10,y-14,x+j*19,y-22+bob,x+j*17,y-11)
   if kind==2:
    y=47+bob
    for j in [-15,15]:
     circ(x+j,70,10,black);circ(x+j,70,7,wine)
     for k in range(4):line(gold,2,x+j,70,x+j+int(7*math.cos(t+k*1.57)),70+int(7*math.sin(t+k*1.57)))
    poly(black,x-29,y-23,x+22,y-25,x+29,61,x-24,62)
    for j in range(-21,24,6):line('#783047',4,x+j,y-14,x+j,57)
    for j in [-14,5]:line(gold,2,x-25,y+j,x+24,y+j)
    poly(red,x-33,y-15,x-13,y-31,x+12,y-31,x+30,y-15)
    line(bone,2,x-32,y-15,x+28,y-15)
    for j in [-1,1]:circ(x+10+j*7,y-3,5,black);circ(x+11+j*7,y-3,3,jade)
    line(bone,3,x+4,y+4,x+18,y+4)
   if row==1:
    line(gold,2,48,1,48,7);circ(48,10,1,bone)
   if row==3:
    light=Image.new('RGBA',tile.size,'#ffba9a');light.putalpha(tile.getchannel('A'));tile=Image.blend(tile,light,1-i/7)
   sheet.paste(tile,(96*i,row*96))
 sheet.save(root/f'art/foe{kind}.png')
rng=np.random.default_rng(46)
for name,dur,f0,f1,n,h in [('swing',.18,680,90,.88,0),('impact',.27,182,43,.46,1),('jump',.14,290,705,.1,0),('land',.14,100,47,.57,0),('dash',.26,620,80,.87,0),('warn',.39,790,794,.04,1.5),('hurt',.33,271,52,.33,0),('fall',.52,390,71,.42,.8),('swap',.24,510,1020,.18,1),('win',1.45,392,392,.01,1),('step',.075,142,49,.7,0),('bolt',.28,990,170,.22,1)]:
 sr=44100;t=np.arange(int(dur*sr))/sr;u=t/dur
 ph=2*np.pi*(t*f0+(f1-f0)*t*u/2)
 noise=rng.normal(size=len(t));z=np.convolve(noise,np.ones(9)/3,'same')
 tone=np.sin(ph)+h*.42*np.sin(2.003*ph)+.23*np.sin(1.51*ph)
 if name=='win':
  tone=0
  for i,f in enumerate([392,493.88,587,784]):
   tt=np.maximum(t-.135*i,0);tone=tone+np.sin(6.283*f*tt)*np.exp(-tt*3)
 sig=((1-n)*tone+n*z)*np.minimum(1,t*260)*np.exp(-u*4)*(1-u**6)
 if name in ('dash','swing'):sig*=u*9
 with wave.open(str(root/f'sound/{name}.wav'),'wb') as w:
  w.setparams((1,2,sr,0,'NONE','NONE'));w.writeframes((sig*24400/max(abs(sig))).astype('<i2').tobytes())
