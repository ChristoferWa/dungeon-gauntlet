import numpy as np,subprocess
from scipy.signal import butter,sosfilt
R=24000
rng=np.random.default_rng(42)
def save(name,a):
 subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(R),'-ac','1','-i','-','-c:a','libvorbis','-q:a','3',name+'.ogg'],input=(a*.76/max(abs(a))).astype('f').tobytes(),check=True)
def add(a,start,w):
 k=int(start*R)%len(a); n=min(len(a)-k,len(w))
 a[k:k+n]+=w[:n]; a[:len(w)-n]+=w[n:]
def wave(d,f,kind):
 t=np.arange(int(R*d))/R
 x=2*np.pi*t*f
 if kind=='drum': return np.sin(x-10*np.exp(-25*t))*np.exp(-10*t)*np.minimum(1,t*500)
 if kind=='pad': return (np.sin(x+.18*np.sin(t*21))+.45*np.sin(x*1.004)+.21*np.sin(2*x))*np.sin(np.pi*t/d)**2
 if kind=='drop': x+=100*t*t
 return (np.sin(x)+.32*np.sin(x*(2.76 if kind=='bell' else 2))+.12*np.sin(4.12*x))*np.exp(-6*t/d)*np.minimum(1,t*110)*np.minimum(1,(d-t)*30)
def noise(d,lo,hi):
 t=np.arange(int(R*d))/R
 return sosfilt(butter(3,[lo,hi],fs=R,btype='band',output='sos'),rng.normal(size=len(t)))*np.sin(np.pi*t/d)**2
for i,name in enumerate('cave crypt forge frost abyss'.split()):
 b=[.75,1,.5,.875,.625][i]; root=[146.83,123.47,110,164.81,98][i]
 a=np.zeros(int(32*b*R)); env=a.copy()
 notes=[[0,7,14,15,12,7,3,10],[12,11,7,3,5,0,-1,7],[0,0,3,7,6,3,0,-2],[12,19,17,14,15,10,7,14],[0,1,7,6,13,12,6,1]][i]
 for j,v in enumerate([0,-4,3,-2]):
  f=root*2**(v/12)
  for ratio in [.5,1,1.498]:add(a,b*(8*j-2),wave(12*b,f*ratio,'pad')*.32)
  for k,p in enumerate(notes):
   if k in [1,5] and i!=2:continue
   at=(8*j+k)*b; tone=wave(b*[3,4,1,4,3][i],f*2**(p/12)*[2,2,1,2,2][i],['pluck','pad','bell','pad','bell'][i])
   for lag,gain in [(0,.45),(1.5,.12),(3,.055)]:add(a,at+b*lag,tone*gain)
   if k%4==0 or i==2 or (i==4 and k==3):add(a,at,wave(.5,54,'drum')*[.26,.15,.95,.1,.54][i])
  add(env,j*8*b,noise(12*b,[200,110,45,300,75][i],[650,450,210,1200,330][i]))
  if i in [1,4]:add(env,j*8*b,wave(6,root*(3+j%2),'pad')*.19)
 for k in range([13,4,230,18,24][i]):
  at=rng.random()*32*b
  if i==0:
   w=wave(.39,rng.uniform(650,1200),'drop')
   for j in range(4):add(env,at+.24*j,w*.38**(j+1))
  elif i==1 or (i==2 and k%55==0):add(env,at,wave(3 if i==1 else .8,root*rng.choice([2,3,4]),'bell')*.35)
  else:add(env,at,noise([0,0,.026,.057,1.3][i],1100,4400)*(.23 if i!=4 else .06))
 save(name,a);save(name+'_air',env)
 cue=np.zeros(R*3)
 for k,p in enumerate([0,7,notes[3]+12]):add(cue,k*.23,wave(2.4,root*2**(p/12),'bell')*.7)
 save(name+'_cue',cue)
boss=np.zeros(8*R)
for j in range(16):
 add(boss,j*.5,wave(.6,52 if j%4==0 else 78,'drum'))
 add(boss,j*.5+.25,noise(.13,450,3000)*.32)
 if j%4==2:add(boss,j*.5,noise(.32,150,1800))
save('siege',boss)
