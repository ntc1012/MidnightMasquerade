"""Original short scores. Render with Python, NumPy and imageio-ffmpeg."""
from pathlib import Path
import numpy as np, subprocess, imageio_ffmpeg
root=Path(__file__).resolve().parents[1]/'sound'
sr=32000
rng=np.random.default_rng(550)
tau=2*np.pi
for j,(title,bpm) in enumerate([('looking-glass',84),('lampwalk',116),('last-bid',148)]):
 beat=60/bpm
 n=round(sr*beat*64)
 out=np.zeros((n,2))
 def put(pos,key,length,voice,vol,pan=0):
  idx=round(pos*beat*sr)%n
  t=np.arange(int(length*beat*sr))/sr
  u=t/(length*beat)
  f=440*2**((key-69)/12)
  p=tau*t*f
  if voice=='keys':
   s=(np.sin(p)+.43*np.sin(2.002*p)*np.exp(-4*t)+.18*np.sin(3.01*p)+.13*np.sin(4.01*p)*np.exp(-10*t))*np.exp(-3.7*u)
  elif voice=='bow':
   q=p+.33*np.sin(tau*5*t)
   s=sum(np.sin(k*q)/k for k in range(1,6))*np.sin(np.pi*u)**.78
  elif voice=='pluck':
   s=np.sin(p+1.5*np.sin(2*p)*np.exp(-13*t))*np.exp(-3*u)
  elif voice=='drum':
   s=np.sin(tau*(48*t+2.6*(1-np.exp(-41*t))))*np.exp(-14*t)
  else:
   noise=rng.normal(size=len(t))
   s=(noise-np.roll(noise,1)*.88)*np.exp(-6*u)*.44
   if voice=='snare':s+=np.sin(185*tau*t)*np.exp(-29*t)
  s*=np.minimum(1,t*280)*np.minimum(1,(1-u)*17)*vol
  z=np.column_stack((s*(1-pan),s*(1+pan)))
  end=min(n-idx,len(t));out[idx:idx+end]+=z[:end];out[:len(t)-end]+=z[end:]
 chords=[[50,57,65,69,76],[46,53,62,69,72],[43,50,58,65,69],[45,52,61,67,70],[41,48,57,64,69],[48,55,62,64,70],[46,53,62,65,69],[45,52,61,64,70]]
 for bar in range(16):
  pos=bar*4;c=chords[(bar+(4 if j==2 else 0))%8]
  for v in [1,2,3]:put(pos,c[v],4.34,'bow',.058+0.017*j,(v-2)*.46)
  for i in range(8):
   if j==0 and i in [3,6]:continue
   put(pos+i*.5,c[[0,1,2,3,4,3,2,1][i]]+(12 if i==2 and bar%2 else 0),1.9 if j==0 else .95,'keys' if j!=2 else 'pluck',.145 if i%2==0 else .078,.24*(-1)**i)
  for dt,o in [(0,0),(1.5,7),(2,0),(3.5,12)]:
   if j or dt==0:put(pos+dt,c[0]-12+o,1.7 if j==0 else .7,'pluck',.24)
  if j:
   for i in range(8):put(pos+i/2,0,.32,'hat',.06 if i%2 else .029,.3)
   for i in [1,3]:put(pos+i,0,.48,'snare',.155)
   for i in ([0,1.5,2.5] if j==1 else [0,.75,1.5,2,2.5,3.5]):put(pos+i,0,.62,'drum',.36)
  if bar%4!=3:
   for k,(dt,vi) in enumerate([(0,3),(1.5,4),(2.5,2),(3,3)]):
    put(pos+dt,c[vi]+(12 if bar%4==2 else 0),[1.6,1.15,.56,1.15][k],'keys' if j==0 else 'bow',.17,-.13)
  else:put(pos,c[2]+12,3.6,'bow',.18,.1)
 for delay,gain in [(.18,.13),(.41,.085),(.56,.045)]:out+=np.roll(out[:,::-1],round(delay*sr),axis=0)*gain
 out=np.tanh(out*1.35)
 subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),'-loglevel','error','-y','-f','f32le','-ar',str(sr),'-ac','2','-i','-','-c:a','libvorbis','-q:a','4',str(root/(title+'.ogg'))],input=out.astype('<f4').tobytes(),check=True)

