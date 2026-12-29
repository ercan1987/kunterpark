import sys, numpy as np, sherpa_onnx, pyworld as pw, subprocess, difflib, re, glob, os
R='/home/claude/snd/tts'; OUT='/home/claude/snd/helfer'
src=open('/home/claude/kunterpark/tools/bommel.py').read()
def model(d):
    on=glob.glob(d+'/*.onnx')[0]
    return sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(vits=sherpa_onnx.OfflineTtsVitsModelConfig(model=on,tokens=d+'/tokens.txt',data_dir=d+'/espeak-ng-data',noise_scale=.72,noise_scale_w=.9),num_threads=4)))
def creature(x,sr,pitch,wide,size,bend=0,wob=0):
    f,t=pw.harvest(x,sr,f0_floor=60,f0_ceil=480,frame_period=5); f=pw.stonemask(x,f,t,sr); sp=pw.cheaptrick(x,f,t,sr); ap=pw.d4c(x,f,t,sr); v=f>0
    lf=np.log(np.where(v,f,np.nan)); med=np.nanmedian(lf); pitch=pitch/np.exp(med); lf=np.where(np.abs(lf-med)>np.log(1.75),med+np.sign(lf-med)*np.log(1.75),lf)
    i=np.arange(len(f)); g=np.interp(i,i[v],lf[v]); w=np.hanning(9); g=np.convolve(np.pad(g,4,'edge'),w/w.sum(),'valid'); n=i/len(f)
    g=med+(g-med)*wide+np.log(pitch)+bend*(n-.5)+wob*np.sin(i*.005*2*np.pi*5.6); g=np.where(v,np.clip(np.exp(g),60,800),0)
    k=sp.shape[1]; q=np.arange(k)/size; s2=np.stack([np.interp(q,np.arange(k),r) for r in sp]); a2=np.stack([np.interp(q,np.arange(k),r) for r in ap])
    return pw.synthesize(g.astype(float),s2.copy(order='C'),a2.copy(order='C'),sr,5), float(np.exp(med)*pitch)
m=re.search(r"def hear\(.*?(?=\n    def |\n\n)",src,re.S)
print(m.group(0)[:900] if m else 'hear?'); print(re.findall(r"SID ?=.*",src)); print(re.findall(r".*norm ?=.*|.*def norm.*",src))
from scipy.signal import butter, sosfilt
H=R+'/sherpa-onnx-whisper-base'
RR=sherpa_onnx.OfflineRecognizer.from_whisper(encoder=H+'/base-encoder.int8.onnx',decoder=H+'/base-decoder.int8.onnx',tokens=H+'/base-tokens.txt',language='de',num_threads=4)
norm=lambda s: re.sub(r'[^a-zäöüß0-9 ]','',s.lower()).strip()
def hear(x,sr):
    q=RR.create_stream(); q.accept_waveform(sr,np.pad(x,4000).astype(np.float32)); RR.decode_stream(q); return q.result.text
E_=glob.glob(R+'/e/vits*')[0]; V=R+'/v/vits-piper-de_DE-'
SID=dict(amused=0,angry=1,disgusted=2,drunk=3,neutral=4,sleepy=5,surprised=6,whisper=7)
def tin(y,sr):      # Blech: enges Band, kurzer Nachklang im Kasten, ganz leichtes Zittern
    b=sosfilt(butter(2,[260,5200],'band',fs=sr,output='sos'),y); o=b.copy()
    for ms,g in ((3.1,.42),(5.3,-.30),(8.9,.20),(13.7,.13)):
        d=int(sr*ms/1000); o[d:]+=g*b[:-d]
    return (.45*y+.8*o)*(1+.07*np.sin(np.arange(len(y))/sr*2*np.pi*27))
WHO={
 'theo': dict(model=E_, pitch=238., wide=1.55, size=1.11, speed=1.02, lines=[
   ('amused','Hereinspaziert! Ich bin Theo, und ich kenne hier jede Schraube!'),
   ('surprised','Oh nein, das Riesenrad steht still! Schnell, wir brauchen einen Mechaniker!'),
   ('amused','Hundert Gäste an einem Tag! Du bist ja richtig gut!'),
   ('neutral','Schade. Der kleine Ben ist traurig nach Hause gegangen.')]),
 'flora': dict(model=V+'kerstin-low', pitch=212., wide=1.75, size=1.05, speed=1.0, lines=[
   (None,'Willkommen, mein Schatz! Ich bin Flora, und das hier ist unsere große Bühne!'),
   (None,'Du meine Güte, das Riesenrad steht still! Schnell, wir brauchen einen Mechaniker!'),
   (None,'Hundert Gäste an einem Tag! Bravo, das ist ja wunderbar!'),
   ('sad','Ach je. Der kleine Ben ist traurig nach Hause gegangen.')]),
 'oskar': dict(model=E_, pitch=128., wide=1.45, size=.95, speed=.93, fx=tin, lines=[
   ('amused','Guten Tag! Oskar mein Name. Ich drehe hier seit hundert Jahren die Orgel!'),
   ('surprised','Potzblitz, das Riesenrad steht still! Schnell, wir brauchen einen Mechaniker!'),
   ('amused','Hundert Gäste an einem Tag! Da glüht mir ja die Birne!'),
   ('neutral','Schade. Der kleine Ben ist traurig nach Hause gegangen.')])}
for who,c in WHO.items():
    if len(sys.argv)>1 and who not in sys.argv[1:]: continue
    T=model(c['model']); parts=[]
    for m,s in c['lines']:
        sad=m in('neutral','sad'); best=None
        for n in range(5):
            a=T.generate(s,sid=SID.get(m,0) if m and c['model']==E_ else 0,speed=c['speed']*(.9 if sad else 1)); x=np.array(a.samples,float); sr=a.sample_rate
            y,f0=creature(x,sr,c['pitch']*(.94 if sad else 1),1.1 if sad else c['wide'],c['size'],-.25 if sad else .08)
            if 'fx' in c: y=c['fx'](y,sr)
            ok=difflib.SequenceMatcher(None,norm(s),norm(hear(y/np.abs(y).max()*.8,sr))).ratio()
            if best is None or ok>best[0]: best=(ok,y,f0)
        ok,y,f0=best; e=np.abs(y); on=np.nonzero(e>.02*e.max())[0]; y=y[max(0,on[0]-400):on[-1]+1500]; y=y/np.sqrt(np.mean(y**2))*.12; y=np.tanh(y*1.1)/1.1; y[-600:]*=np.linspace(1,0,600)
        parts+= [y,np.zeros(int(sr*.55))]; print(who,round(ok,2),round(f0),'Hz',round(len(y)/sr,1),'s',s,flush=True)
    z=np.concatenate(parts)
    subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(sr),'-ac','1','-i','-','-af','highpass=f=90,treble=g=2:f=5000','-b:a','128k',f'{OUT}/Stimme {who.capitalize()}.mp3'],input=z.astype('<f4').tobytes(),check=True)
