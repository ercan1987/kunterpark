"""Erzeugt Musik und Geräusche (alles eigene Kompositionen). Aufruf: python3 tools/audio.py"""
import numpy as np, subprocess, os, wave
from scipy.signal import butter, sosfilt, fftconvolve
SR=44100; OUT='assets/audio/'; rng=np.random.default_rng(3)
N={'c':0,'d':2,'e':4,'f':5,'g':7,'a':9,'b':11}
def hz(n):
    if isinstance(n,(int,float)): return 440*2**((n-69)/12)
    s=N[n[0]]; i=1
    while i<len(n) and n[i] in '#-': s+=1 if n[i]=='#' else -1; i+=1
    return 440*2**((12*(int(n[i:])+1)+s-69)/12)
def env(n,a,r,d=None,s=1.):
    e=np.ones(n)*s; A=max(1,int(a*SR)); e[:A]=np.linspace(0,1,A)[:n]
    if d:
        t=np.arange(n)/SR; e=e*0+np.minimum(1,t/a)*(s+(1-s)*np.exp(-t/d))
    R=min(n,max(1,int(r*SR))); e[-R:]*=np.linspace(1,0,R); return e
def T(d): return np.arange(int(d*SR))/SR
def calliope(f,d,v=1):
    t=T(d+.06); vib=1+.004*np.sin(2*np.pi*5.6*t)*np.minimum(1,t/.25); ph=2*np.pi*f*np.cumsum(vib)/SR
    x=np.sin(ph)+.32*np.sin(2*ph)+.16*np.sin(3*ph)+.05*np.sin(5*ph)
    ch=sosfilt(butter(2,[f*1.5,min(f*5,16000)],'band',fs=SR,output='sos'),rng.normal(size=len(t)))*np.exp(-t/.03)*.35
    return (x*.5+ch)*env(len(t),.018,.06)*v
def glock(f,d,v=1):
    t=T(max(d,1.1)); x=sum(a*np.sin(2*np.pi*f*r*t)*np.exp(-t/q) for r,a,q in[(1,1,.5),(2.76,.35,.18),(5.4,.18,.08),(2,.2,.3)])
    return x*env(len(t),.002,.1)*v*.55
def pluck(f,d,v=1):
    t=T(d+.15); x=sum(np.sin(2*np.pi*f*k*t)*np.exp(-t*(3+k*2.2))/k for k in range(1,9)); return x*env(len(t),.004,.05)*v*.8
def tuba(f,d,v=1):
    t=T(d); x=sum(np.sin(2*np.pi*f*k*t+.2*k)*np.exp(-t*k*1.3)*a for k,a in[(1,1),(2,.6),(3,.35),(4,.18),(5,.08)]); return np.tanh(x*.9)*env(len(t),.02,.08)*v*.8
def accord(fs,d,v=1):
    t=T(d); x=0
    for f in fs:
        for det in(.997,1.003):
            ph=2*np.pi*f*det*t; x=x+sum(np.sin(ph*k)/k**1.25 for k in range(1,8))
    return x/len(fs)*env(len(t),.015,.05)*v*.3
def tick(v=1): t=T(.05); return sosfilt(butter(2,7000,'high',fs=SR,output='sos'),rng.normal(size=len(t)))*np.exp(-t/.012)*v
def wood(f=900,v=1): t=T(.09); return np.sin(2*np.pi*f*t)*np.exp(-t/.018)*v
def kick(v=1): t=T(.2); return np.sin(2*np.pi*(55*t+22*(1-np.exp(-t*30))/ 3))*np.exp(-t/.07)*v
def clap(v=1):
    t=T(.16); e=sum(np.where(t>o,np.exp(-(t-o)/.02),0) for o in(0,.012,.026)); return sosfilt(butter(2,[900,4500],'band',fs=SR,output='sos'),rng.normal(size=len(t)))*e*v*.6
CH={'C':'c3 e3 g3','G7':'b2 f3 g3','G':'b2 d3 g3','Dm':'d3 f3 a3','F':'c3 f3 a3','Am':'c3 e3 a3','C7':'c3 e3 b-3','D7':'c3 d3 f#3','Em':'b2 e3 g3','A7':'c#3 e3 g3','E7':'d3 e3 g#3','Bb':'d3 f3 b-3','D':'d3 f#3 a3','Bm':'d3 f#3 b3','A':'c#3 e3 a3'}
RT={'C':('c2','g2'),'G7':('g2','d2'),'G':('g2','d2'),'Dm':('d2','a2'),'F':('f2','c2'),'Am':('a2','e2'),'C7':('c2','g2'),'D7':('d2','a2'),'Em':('e2','b2'),'A7':('a2','e2'),'E7':('e2','b2'),'D':('d2','a2'),'Bm':('b2','f#2'),'A':('a2','e2')}
class Mix:
    def __init__(s,d): s.L=np.zeros(int((d+3)*SR)); s.R=s.L.copy(); s.d=d
    def add(s,t,x,pan=0.):
        i=int(t*SR); x=x[:len(s.L)-i]; s.L[i:i+len(x)]+=x*np.sqrt(.5*(1-pan)); s.R[i:i+len(x)]+=x*np.sqrt(.5*(1+pan))
    def out(s,name,g=.8,wet=.12):
        ir=rng.normal(size=(2,int(.9*SR)))*np.exp(-np.arange(int(.9*SR))/SR/.22); ir=sosfilt(butter(1,5000,fs=SR,output='sos'),ir); ir/=np.sqrt((ir**2).sum(1))[:,None]
        L=s.L+wet*fftconvolve(s.L,ir[0])[:len(s.L)]; R=s.R+wet*fftconvolve(s.R,ir[1])[:len(s.R)]
        n=int(s.d*SR); 
        for q in(L,R): q[:len(q)-n]+=q[n:]          # Ausklang an den Anfang: nahtlose Schleife
        y=np.stack([L[:n],R[:n]],1); y=np.tanh(y/np.abs(y).max()*1.5)/np.tanh(1.5)*g; save(name,y,True)
def save(name,y,ogg=False):
    p=f'{OUT}{name}.wav'; y=np.asarray(y); 
    with wave.open(p,'wb') as w: w.setnchannels(1 if y.ndim==1 else 2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(y,-1,1)*32000).astype('<i2').tobytes())
    if ogg: subprocess.run(['ffmpeg','-y','-loglevel','error','-i',p,'-c:a','libvorbis','-q:a','3',f'{OUT}{name}.ogg'],check=True); os.remove(p)
def parse(s):
    o=[]
    for w in s.split():
        n,d=w.split(':'); o.append((n,float(d)))
    return o
def waltz():
    q=60/164; bar=3*q
    A1='g4:1 c5:1 e5:1 g5:2 e5:1 f5:1 d5:1 b4:1 g4:3 a4:1 d5:1 f5:1 a5:2 f5:1 e5:1 g5:1 e5:1 c5:2 g4:1'
    A2='g4:1 c5:1 e5:1 g5:2 e5:1 f5:1 d5:1 b4:1 g4:3 a4:1 b4:1 c5:1 d5:1 f5:1 b4:1 c5:3 c5:1 r:2'
    B1='a5:2 f5:1 c5:2 f5:1 g5:1 e5:1 c5:1 g4:3 f5:2 d5:1 b4:2 d5:1 e5:1 f5:1 e5:1 c5:3'
    B2='a5:2 f5:1 c5:2 f5:1 g5:1 a5:1 g5:1 e5:3 d5:1 f#5:1 a5:1 c6:2 a5:1 b5:1 a5:1 f5:1 d5:1 b4:1 g4:1'
    cA1='C C G7 G7 Dm Dm C C'; cA2='C C G7 G7 F G7 C C'; cB1='F F C C G7 G7 C C7'; cB2='F F C C D7 D7 G7 G7'
    form=[(A1,cA1,0),(A2,cA2,0),(B1,cB1,1),(B2,cB2,1),(A1,cA1,2),(A2,cA2,2)]
    m=Mix(bar*48); t0=0
    for mel,ch,st in form:
        t=t0
        for n,d in parse(mel):
            if n!='r':
                f=hz(n); L=d*q*.9
                if st==1: m.add(t,glock(f*2,L,.34),.25); m.add(t,calliope(f,L,.2),-.2)
                else: m.add(t,calliope(f,L,.42),-.12)
                if st==2: m.add(t,glock(f*2,L,.24),.3)
                if st==2 and d>=2: m.add(t+q,glock(f*4,.3,.1),.4)
            t+=d*q
        for i,c in enumerate(ch.split()):
            b=t0+i*bar; m.add(b,tuba(hz(RT[c][i%2]),q*.95,.5)); m.add(b,kick(.32))
            for k in(1,2): m.add(b+k*q,accord([hz(x)*2 for x in CH[c].split()],q*.42,.3),.15); m.add(b+k*q,tick(.1),-.3)
            if st>0 and i%2: m.add(b+2*q,wood(1100,.12),.4)
        t0+=8*bar
    m.out('music_waltz',.72)
def march():
    q=60/118; bar=4*q
    A='d5:.5 e5:.5 g5:1 b4:1 d5:1 e5:.5 d5:.5 b4:1 g4:2 a4:.5 b4:.5 c5:1 e5:1 d5:.5 c5:.5 b4:1 d5:1 a4:2 d5:.5 e5:.5 g5:1 b4:1 d5:1 e5:.5 g5:.5 b5:1 a5:2 g5:.5 e5:.5 d5:1 b4:.5 c5:.5 a4:1 g4:1 b4:.5 d5:.5 g5:1 r:1'
    B='e5:1.5 f#5:.5 g5:1 e5:1 d5:1.5 e5:.5 d5:1 b4:1 c5:1 e5:1 a5:1 g5:1 f#5:1 e5:1 d5:2 e5:1.5 f#5:.5 g5:1 b5:1 a5:1.5 g5:.5 e5:1 d5:1 c5:.5 d5:.5 e5:.5 c5:.5 b4:.5 c5:.5 d5:.5 b4:.5 a4:1 c5:1 f#4:1 a4:1'
    cA='G G C D7 G Em D7 G'; cA='G G Am D7 G Em D7 G'; cB='Em G Am D7 Em D C D7'
    CH['C']='c3 e3 g3'
    m=Mix(bar*32); t0=0
    for mel,ch,st in[(A,cA,0),(A,cA,1),(B,cB,2),(A,cA,3)]:
        t=t0
        for n,d in parse(mel):
            if n!='r':
                f=hz(n); L=d*q*.8
                if st in(0,3): m.add(t,pluck(f,L,.5),-.15)
                if st in(1,3): m.add(t,calliope(f,L,.3),.12)
                if st==2: m.add(t,calliope(f,d*q*.95,.34),-.1); m.add(t,glock(f*2,L,.16),.3)
                if st==0: m.add(t,glock(f*2,L,.14),.3)
            t+=d*q
        for i,c in enumerate(ch.split()):
            b=t0+i*bar
            for k in range(4):
                if k%2==0: m.add(b+k*q,tuba(hz(RT[c][k//2]),q*.8,.5)); m.add(b+k*q,kick(.4))
                else: m.add(b+k*q,clap(.3 if st else .15),.1)
                m.add(b+(k+.5)*q,accord([hz(x)*2 for x in CH[c].split()],q*.3,.28),.2); m.add(b+(k+.5)*q,tick(.12),-.3)
                if st>=2: m.add(b+(k+.75)*q,wood(1300,.08),.45)
        t0+=8*bar
    m.out('music_march',.72)
def lullaby():
    q=60/84; bar=4*q
    ch='C Am F G C Em F G Am Em F C Dm G C G'.split(); mel='e5:2 g5:1 e5:1 c5:3 d5:1 a4:2 c5:2 b4:3 g4:1 e5:2 g5:1 c6:1 b5:2 g5:2 a5:1 g5:1 f5:1 e5:1 d5:4 c5:2 e5:1 a5:1 g5:3 e5:1 f5:2 a5:1 f5:1 e5:3 c5:1 d5:1 f5:1 a5:1 f5:1 d5:1 b4:1 g4:2 c5:4 r:4'
    m=Mix(bar*16); t=0
    for n,d in parse(mel):
        if n!='r': m.add(t,glock(hz(n),d*q,.42),.12); m.add(t,calliope(hz(n)/2,d*q*.95,.1),-.2)
        t+=d*q
    CH['G']='b2 d3 g3'
    for i,c in enumerate(ch):
        b=i*bar; m.add(b,tuba(hz(RT[c][0]),q*3.6,.22)); f=[hz(x)*2 for x in CH[c].split()]
        for k in range(8): m.add(b+k*q/2,pluck(f[[0,1,2,1][k%4]],q*.9,.2),.35*(-1)**k)
    m.out('music_night',.66,.3)
def sfx():
    t=T(.16); save('pop',np.sin(2*np.pi*(300*t+1800*t*t))*np.exp(-t/.05)*.7)
    t=T(.5); th=np.sin(2*np.pi*(95*t+20*(1-np.exp(-t*25))/8))*np.exp(-t/.08); save('place',(th*.8+sosfilt(butter(2,[300,2500],'band',fs=SR,output='sos'),rng.normal(size=len(t)))*np.exp(-t/.04)*.3)*.8)
    t=T(.06); save('click',np.sin(2*np.pi*720*t)*np.exp(-t/.014)*.5)
    x=np.zeros(int(.5*SR)); a=glock(1318,.3,.5)[:len(x)]; x[:len(a)]+=a; i=int(.07*SR); b=glock(1976,.4,.6)[:len(x)-i]; x[i:i+len(b)]+=b; save('coin',x*.7*np.linspace(1,0,len(x)))
    t=T(.3); save('error',(np.sin(2*np.pi*196*t)+.5*np.sin(2*np.pi*185*t))*env(len(t),.01,.15)*.35)
    def seq(ns,st,ins,tail=.8,v=.5):
        x=np.zeros(int((len(ns)*st+tail)*SR))
        for i,n in enumerate(ns):
            a=ins(hz(n),st*1.4,v); k=int(i*st*SR); a=a[:len(x)-k]; x[k:k+len(a)]+=a
        return x/np.abs(x).max()*.7
    save('fanfare',seq(['c5','e5','g5','c6','g5','c6','e6'],.11,lambda f,d,v:np.pad(calliope(f,d,v),(0,0)) ,1.0)); 
    save('star',seq(['g5','b5','d6','g6','b6'],.07,glock,1.0)); save('fixed',seq(['c6','e6','g6'],.08,glock,.6)); save('bell',seq(['g6','e6'],.16,glock,.7)*.7); save('ticket',seq(['e6'],.1,glock,.4)*.6)
    # Kinderjubel: mehrere gleitende Stimmen mit Formanten
    def voice(f0,f1,d,seed):
        r=np.random.default_rng(seed); t=T(d); f=f0+(f1-f0)*np.sin(np.pi*np.minimum(1,t/d)**.7); f=f*(1+.012*np.sin(2*np.pi*6*t+r.random()*6)); ph=2*np.pi*np.cumsum(f)/SR
        x=sum(np.sin(ph*k)/k**.9 for k in range(1,12))
        y=sum(sosfilt(butter(2,[c*.85,c*1.15],'band',fs=SR,output='sos'),x)*g for c,g in[(430,1),(2500,.8),(3400,.4)])
        return y*env(len(t),.06,.25)
    x=np.zeros(int(1.7*SR))
    for i in range(6):
        v=voice(480+i*45,820+i*60,1.1+.07*i,i); k=int(i*.045*SR); x[k:k+len(v)]+=v[:len(x)-k]
    x+=sosfilt(butter(2,[1500,5000],'band',fs=SR,output='sos'),rng.normal(size=len(x)))*.02*np.abs(x).max(); save('whee',x/np.abs(x).max()*.55)
    t=T(2.2); a=sum(np.sin(2*np.pi*f*k*t)/k for f in(146.8,185,220) for k in range(1,7))*env(len(t),.12,.5)*(1-.0*t); save('horn',np.tanh(a/np.abs(a).max()*1.6)*.45)
    t=T(.55); f=140+420*np.abs(np.sin(2*np.pi*4.2*t))*np.exp(-t*4); save('boing',np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/.18)*.6)
    t=T(.07); save('clack',(np.sin(2*np.pi*1500*t)+np.sin(2*np.pi*2300*t))*np.exp(-t/.008)*.35)
    t=T(.7); g=np.sin(2*np.pi*np.cumsum(500-420*t/.7)/SR); save('break',(g*.4+sosfilt(butter(2,1200,fs=SR,output='sos'),rng.normal(size=len(t)))*(np.sin(2*np.pi*14*t)>0)*.5)*env(len(t),.01,.2)*.8)
    t=T(.8); save('flush',sosfilt(butter(2,[300,1800],'band',fs=SR,output='sos'),rng.normal(size=len(t)))*np.sin(np.pi*t/.8)**.7*.5)
    t=T(.5); save('bubble',np.sin(2*np.pi*np.cumsum(260+220*np.sin(2*np.pi*9*t)+200*t)/SR)*env(len(t),.02,.15)*.4)
    t=T(.35); save('sweep',sosfilt(butter(2,[2500,8000],'band',fs=SR,output='sos'),rng.normal(size=len(t)))*np.sin(np.pi*t/.35)**2*.45)
    t=T(1.6); b=sosfilt(butter(2,400,fs=SR,output='sos'),rng.normal(size=len(t)))*np.exp(-t/.25); c=sosfilt(butter(2,5000,'high',fs=SR,output='sos'),rng.normal(size=len(t)))*(rng.random(len(t))>.985)*np.exp(-t/.5)*6; save('boom',np.tanh((b*2.5+c*.5))*.5)
    n=int(2*SR); r=sosfilt(butter(2,[70,420],'band',fs=SR,output='sos'),rng.normal(size=n+SR//2)); f=SR//2; r[:f]=r[:f]*np.linspace(0,1,f)+r[n:n+f]*np.linspace(1,0,f); tt=np.arange(n)/SR; r=r[:n]*(1+.35*np.sin(2*np.pi*11*tt)); save('rumble',r/np.abs(r).max()*.6)
    t=T(1.5); f=330+90*np.sin(np.pi*t/1.5)+10*np.sin(2*np.pi*6*t); ph=2*np.pi*np.cumsum(f)/SR; save('boo',(np.sin(ph)+.3*np.sin(2*ph)+.1*np.sin(3*ph))*env(len(t),.25,.5)*.4)
    n=int(2.5*SR); r=sosfilt(butter(1,[900,7000],'band',fs=SR,output='sos'),rng.normal(size=n+SR//2)); f=SR//2; r[:f]=r[:f]*np.linspace(0,1,f)+r[n:n+f]*np.linspace(1,0,f); save('rain',r[:n]/np.abs(r).max()*.6)
    # Stimmengewirr als Hintergrund
    n=int(8*SR); x=np.zeros(n)
    for i in range(110):
        rr=np.random.default_rng(100+i); v=voice(220+rr.random()*260,260+rr.random()*330,.16+rr.random()*.3,i); k=rr.integers(0,n); idx=(k+np.arange(len(v)))%n; x[idx]+=v*(.3+rr.random()*.7)
    x=sosfilt(butter(1,2200,fs=SR,output='sos'),x); save('crowd',x/np.abs(x).max()*.4,True)
os.makedirs(OUT,exist_ok=True); import sys
def splash():
    t=T(1.1); n=rng.normal(size=len(t))
    a=sosfilt(butter(2,[350,2600],'band',fs=SR,output='sos'),n)*np.minimum(1,t/.02)*np.exp(-t/.22)
    b=sosfilt(butter(2,[2500,8000],'band',fs=SR,output='sos'),n)*np.minimum(1,t/.06)*np.exp(-t/.34)*.5
    y=a+b
    for k in range(9):
        s0=int((.18+rng.random()*.6)*SR); u=T(.07); f=500+rng.random()*900
        d=np.sin(2*np.pi*(f*u+f*3*u*u))*np.exp(-u/.02)*.18; y[s0:s0+len(d)]+=d[:len(y)-s0]
    save("splash",y/np.abs(y).max()*.7)
splash()
if len(sys.argv)<2: waltz(); march(); lullaby()
sfx()
