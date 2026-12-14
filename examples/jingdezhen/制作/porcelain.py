import numpy as np,wave
R=48000
x=np.zeros((int(R*19.5),2))
rng=np.random.default_rng(53)
pi=np.pi
def put(s,y,p=0):
 a=int(R*s);n=min(len(y),len(x)-a)
 x[a:a+n]+=y[:n,None]*np.sqrt([1-p,1+p])
def timeline(d):return np.arange(round(R*d))/R
def noise(t,n):
 return np.interp(t,np.arange(int(t[-1]*n)+2)/n,rng.standard_normal(int(t[-1]*n)+2))
def tone(s,m,d,v,kind='pluck',pan=0):
 t=timeline(d); f=440*2**((m-69)/12); q=2*pi*t*f
 ramp=np.clip((d-t)/min(.22,d/2),0,1)
 if kind=='pad':
  e=np.minimum(t/.58,1)*np.minimum((d-t)/.85,1)
  y=sum((np.sin(q*h*1.0021+r)+np.sin(q*h*.998+2*r))*.5/h**1.9 for h,r in enumerate([1.2,.41,2,1.8],1))*e*(1+.1*np.sin(t*6.))
 elif kind=='bell':
  y=sum(np.sin(q*m)*w*np.exp(-t*l) for m,w,l in [(1,.8,.97),(2.006,.3,1.6),(2.74,.14,2.1),(4.17,.09,3.6),(5.4,.06,5)])*(1-np.exp(-t*270))
 elif kind=='flute':
  p=q+.125*np.sin(t*31)-1.3*(1-np.exp(-t*48))
  y=(np.sin(p)+.17*np.sin(2*p)+.07*np.sin(3*p)+.03*noise(t,5400))*np.minimum(t/.16,1)*np.minimum((d-t)/.3,1)*(.92+.08*np.sin(t*24))
 else:
  y=sum(np.sin(h*q*(1+.000036*h*h)+.22*np.sin(t*12))*np.exp(-t*(1.9+.96*h))*np.sin(h*.67)/h**.75 for h in range(1,10))*(1-np.exp(-t*420))
 put(s,v*ramp*y,pan)
def drum(s,v,f=69):
 t=timeline(1.25)
 y=(np.sin(2*pi*(t*f+1.18*(1-np.exp(-t*47))))+.31*np.sin(t*2*pi*f*1.54)*np.exp(-t*8))*np.exp(-t*6.8)
 y+=noise(t,3400)*np.exp(-t*66)*.16
 put(s,y*v*(1-np.exp(-t*800)))
def rise(s,d,vol):
 t=timeline(d);p=t/d
 y=noise(t,2200)*.65+noise(t,660)*.75+noise(t,8900)*.12
 put(s,y*vol*np.sin(pi*p)**3,.18)
# Keyboard, dry near-field transients
for s in [.266,.766,3.677]+[.944+.04895*i for i in range(46)]:
 t=timeline(.087)
 click=s<.9 or s>3.6
 f=rng.uniform(840,1040)*(1.8 if click else 1)
 y=np.zeros(len(t))
 for pos in [0,.014 if click else .025]:
  dt=np.maximum(0,t-pos)
  y+=(np.sin(2*pi*f*dt)*.43+np.sin(2*pi*f*.39*dt)*.38+noise(t,13500)*.56+noise(t,2600)*.68)*np.exp(-dt*175)*(t>pos)*(1 if not pos else .39)
 put(s,y*(.208 if click else rng.uniform(.106,.167)),rng.uniform(-.25,.25))
for i in range(2):
 t=timeline(19.5);put(0,(noise(t,536)*.012+noise(t,2870)*.005)*(.65+.25*np.sin(t*1.3+i))*np.minimum(t*.3,1),(-1)**i*.75)
def china(s,m,v,pan):
 t=timeline(2.5);f=440*2**((m-69)/12)
 p=2*pi*t*f
 y=sum(np.sin(p*h)*level*np.exp(-t*d) for h,level,d in [(1,.83,2.32),(1.002,.29,2.71),(2.692,.38,3.31),(4.87,.27,7.62),(6.04,.16,12.7),(8.96,.055,15)])
 put(s,(y+.24*noise(t,12100)*np.exp(-t*206))*v*np.minimum(t*1430,1),pan)
for s,base,mods,d in [(3.36,36,[7,16,21],3.5),(6.69,33,[7,15,24],3.22),(9,29,[7,19,26],3.03),(11.40,31,[7,17,24],2.7),(13.10,33,[7,15,19],3.21),(15.47,29,[7,19,26],2.28),(16.8,36,[7,16,21],3.08)]:
 for j,k in enumerate([0]+mods):
  tone(s,k+base,d,.137 if j==0 else .076,'pad',[0.,-.41,.56,-.29][j])
for j,(s,m) in enumerate([(3.74,72),(4.14,76),(4.38,79),(4.65,81),(4.9,84),(5.18,88),(5.68,81),(6.49,76),(7.34,81),(8.93,76),(10.52,79),(11.55,84),(12.26,88),(13.05,79),(15.82,69),(16.48,76),(17.29,84),(17.35,76)]):
 china(s,m,.128 if j>6 else .093,(-1)**j*.31)
for s,m in [(3.73,48),(4.13,55),(4.65,64),(5.15,69),(5.68,72),(6.42,67),(7.35,69),(7.8,72),(8.27,76),(8.71,79),(9,81),(9.51,84),(10.0,81),(10.48,79),(10.73,76),(11.0,72),(11.51,74),(12,76),(12.26,79),(12.52,81),(12.77,84),(13.03,88),(13.55,81),(14.05,76),(14.55,72),(14.8,74),(15.04,76),(15.29,79),(15.54,81),(15.79,84),(16.04,88),(16.29,91),(16.55,88),(16.8,84),(17.28,79),(17.34,72),(17.42,67),(17.51,60)]:
 tone(s,m,1.87,.175,'pluck',rng.uniform(-.46,.46))
for s,m,d in [(5.18,67,1.23),(7.42,64,1.24),(8.58,67,.69),(9,69,1.13),(10,72,.91),(10.82,69,.84),(11.53,67,1.01),(12.48,64,.76),(13.15,60,1.15),(15.85,67,1.34),(17.26,64,1.73)]:tone(s,m,d,.094,'flute',-.21)
for s in [3.74,4.13,4.65,5.17,7.34,8.94,10.5,11.55,12.28,13.08,13.58,14.07,14.57,14.81,15.06,15.31,15.56,15.81,16.06,16.31,16.54,16.81,17.31]:
 strong=s in (3.74,5.17,7.34,8.94,11.55,13.08,15.81,17.31)
 drum(s,.393 if strong else .185,53 if strong else 86)
for s,d,v in [(3.28,.94,.017),(4.51,1.28,.042),(6.06,1.24,.018),(7.11,1.18,.032),(8.48,1.49,.027),(10.26,1.27,.027),(10.89,1.12,.055),(11.89,1.95,.038),(12.81,1.36,.067),(15.17,1.43,.055),(16.42,1.62,.028)]:
 rise(s,d,v)
# drop, spreading wash, moving water
for ss,p in [(7.324,0),(7.417,-.3),(7.545,.36),(8.983,.22)]:
 t=timeline(.288)
 put(ss,(.174 if p==0 else .079)*np.sin(2*pi*(492*t+2465*t*t))*np.minimum(t*1200,1)*np.exp(-t*22),p)
for s,d,v,p in [(7.34,.92,.057,0),(8.91,2.64,.028,-.56),(9.31,1.93,.027,.51),(10.46,.89,.037,-.61),(10.89,.78,.046,.67),(13.18,3.24,.06,.05)]:
 t=timeline(d);put(s,(noise(t,380)*.75+noise(t,6400)*.33)*v*np.minimum(1,t*8)*np.minimum(1,(d-t)*2.9),p)
for j in range(107):
 t=timeline(.073);put(13.23+2.87*rng.random(),rng.uniform(.021,.096)*noise(t,11600)*np.exp(-t*162),rng.uniform(-.62,.62))
dry=x.copy();dry[:int(3.7*R)]*=.18
for d in [.121,.186,.267,.344,.49,.625,.723,.876,1.09,1.25,1.44,1.71,2.14]:
 a=int(R*d);x[a:]+=dry[:-a,::-1]*.21*np.exp(-d*1.6)
x=np.tanh(x*1.45)*.92*np.minimum(1,(19.5-timeline(19.5))[:,None]/.8)
with wave.open('../创作资料/一滴青花_配乐与音效.wav','wb') as out:
 out.setparams((2,2,R,0,'NONE',''));out.writeframes((x*32766).astype('<i2').tobytes())
