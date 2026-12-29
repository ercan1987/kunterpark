from PIL import Image, ImageDraw, ImageFont
import glob
B='/home/claude/kunterpark/assets/fonts/'
fb=[f for f in glob.glob(B+'*') if 'ilita' in f and not f.endswith('.import')]; fn=[f for f in glob.glob(B+'*') if 'unito' in f and not f.endswith('.import')]
print(fb,fn)
T=ImageFont.truetype(fb[0],64); S=ImageFont.truetype(fn[0],30)
I=[('theo','Theo','Der Fuchs von der Kasse',['Pfiffig, herzlich,','immer auf Zack.']),('flora','Flora','Die Flamingo-Direktorin',['Theatralisch, warm,','nennt alle „Schatz“.']),('oskar','Oskar','Die lebendige Drehorgel',['Alt, weise, verschroben,','bei Ideen glüht die Birne.'])]
o=Image.new('RGB',(1800,1500),'#fbf1dc'); d=ImageDraw.Draw(o)
def cut(n,box,size): return Image.open(f'/tmp/s/h3_{n}.png').convert('RGB').crop(box).resize(size,Image.LANCZOS)
def rnd(im,r):
    m=Image.new('L',im.size,0); ImageDraw.Draw(m).rounded_rectangle((0,0,im.width-1,im.height-1),r,fill=255); return m
import sys
BX=eval(sys.argv[1]); HB=eval(sys.argv[2])
for i,(k,n,u,t) in enumerate(I):
    x=30+i*590; d.rounded_rectangle((x,30,x+560,1470),34,fill='#fffaf0',outline='#c4322a',width=6)
    a=cut(k,BX,(520,620)); o.paste(a,(x+20,50),rnd(a,24))
    d.text((x+280,712),n,font=T,fill='#c4322a',anchor='mm'); d.text((x+280,768),u,font=S,fill='#3b1c33',anchor='mm')
    for j,l in enumerate(t): d.text((x+280,812+j*36),l,font=S,fill='#7a5c6e',anchor='mm')
    for j,(q,w) in enumerate([('_1','jubelt'),('_2','traurig'),('_3','erschrickt'),('_4','staunt')]):
        e=cut(k+q,HB,(252,252)); px=x+20+(j%2)*268; py=880+(j//2)*292; o.paste(e,(px,py),rnd(e,20)); d.text((px+126,py+270),w,font=ImageFont.truetype(fn[0],25),fill='#3b1c33',anchor='mm')
o.save('/tmp/s/Helfer Auswahl.png'); o.save('/tmp/s/a.jpg',quality=90)
