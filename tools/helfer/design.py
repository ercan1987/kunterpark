import torch, time, numpy as np, soundfile as sf, sys
from qwen_tts import Qwen3TTSModel
torch.set_num_threads(2)
T="Hallo, schön, dass du da bist! Ich bin Theo. Komm, ich zeig dir unseren Park. Das wird richtig schön, versprochen!"
base=" Natürlich gesprochenes, akzentfreies Hochdeutsch, klare Aussprache, wie in einem hochwertigen Kinderhörspiel. Sanft und vertrauenerweckend, niemals schrill, niemals laut, niemals unheimlich."
D={'A':"Junger Mann, etwa 25 Jahre alt, helle, warme Stimme. Er lächelt beim Sprechen, ist freundlich, neugierig und voller echter Freude."+base,
 'B':"Ein freundlicher Junge, etwa 12 Jahre alt, helle, klare, natürliche Kinderstimme, fröhlich und lieb."+base,
 'C':"Herzlicher Erzähler, etwa 40 Jahre alt, weiche, warme, samtige Männerstimme, gutmütig wie ein Lieblingsonkel, ruhig und liebevoll."+base,
 'D':"Junge Frau, die einen kleinen, pfiffigen Fuchs im Kinderhörspiel spricht: jungenhafte, weiche, warme Stimme, verspielt, herzlich, mit einem Lächeln."+base}
t=time.time(); m=Qwen3TTSModel.from_pretrained('Qwen3-TTS-12Hz-1.7B-VoiceDesign',device_map='cpu',dtype=torch.bfloat16); print('load',time.time()-t,flush=True)

for s_ in [int(q) for q in sys.argv[2].split(",")]:
  torch.manual_seed(s_)
  for k in sys.argv[1]:
    t=time.time(); n=str(s_); w,sr=m.generate_voice_design(text=T,instruct=D[k],language='German'); x=np.concatenate([w[0]]); sf.write(f'o/d_{k}{n}.wav',x,sr); print(k,round(len(x)/sr,1),'s Ton in',round(time.time()-t),'s',flush=True)
