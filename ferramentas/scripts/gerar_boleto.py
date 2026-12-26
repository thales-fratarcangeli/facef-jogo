"""Boleto vencido do Facef (documento fictício, sem banco real)."""
import numpy as np, pathlib, subprocess
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import gaussian_filter
OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"; R=np.random.default_rng(4); W,H=1024,460
arq=subprocess.run(["fc-match","-f","%{file}","sans:bold"],capture_output=True,text=True).stdout
F=lambda t: ImageFont.truetype(arq,t)
i=Image.new("RGB",(W,H),(214,206,184)); d=ImageDraw.Draw(i); p=(28,26,24)
d.text((26,16),"BANCO DO INFERNO",font=F(36),fill=p); d.text((470,20),"| 666-6 |",font=F(32),fill=p); d.text((650,24),"66666.66666 66666.666666",font=F(20),fill=p); d.line((20,70,W-20,70),fill=p,width=4)
for y in (128,186,244,302): d.line((20,y,W-20,y),fill=p,width=2)
d.line((700,70,700,302),fill=p,width=2)
for x,y,a,b in ((28,74,"Beneficiário","FACEF"),(710,74,"Vencimento","ONTEM"),(28,132,"Pagador","VOCÊ"),(710,132,"Valor do documento","SUA ALMA"),(28,190,"Referente a","MENSALIDADE ATRASADA"),(710,190,"Multa e juros","ETERNOS"),(28,248,"Instruções","NÃO ACEITAMOS PARCELAMENTO"),(710,248,"Valor cobrado","TUDO")):
    d.text((x,y),a,font=F(13),fill=(80,74,66)); d.text((x,y+17),b,font=F(28),fill=p)
x=28
while x<720: w=int(R.integers(2,8)); d.rectangle((x,322,x+w,436),fill=p); x+=w+int(R.integers(2,8))
c=Image.new("RGBA",(520,150),(0,0,0,0)); q=ImageDraw.Draw(c); q.rectangle((6,6,513,143),outline=(170,16,12,225),width=10); q.text((38,28),"VENCIDO",font=F(92),fill=(170,16,12,225)); c=c.rotate(14,expand=True); i.paste(c,(440,150),c)
a=np.asarray(i,float); y,x=np.mgrid[0:H,0:W]; n=gaussian_filter(R.standard_normal((H,W)),24); n/=n.std(); b=np.minimum(np.minimum(x,W-x),np.minimum(y,H-y))+n*13
q=np.clip((b-10)/42,0,1)[...,None]; a=a*(.22+.78*q)*(1+n[...,None]*.05); al=np.clip((b-4)/3,0,1)*255
Image.fromarray(np.dstack([a.clip(0,255),al]).astype("uint8")).save(OUT/"boleto.png"); print("boleto ok")

# páginas do livro do Anti-FACEF: círculo com bode e escrita ilegível
P=512; Q=720; base=Image.new("RGB",(P,Q),(196,174,128)); luz=Image.new("L",(P,Q),0)
for im,c,lg in ((ImageDraw.Draw(base),(46,22,14),5),(ImageDraw.Draw(luz),255,6)):
    cx,cy=256,300
    for r in (190,172,96): im.ellipse((cx-r,cy-r,cx+r,cy+r),outline=c,width=lg)
    e=[(cx+172*np.sin(k*4*np.pi/5+np.pi),cy-172*np.cos(k*4*np.pi/5+np.pi)) for k in range(6)]; im.line(e,fill=c,width=lg)
    im.line([(cx-20,cy-20),(cx-70,cy-88),(cx-128,cy-70),(cx-118,cy-20)],fill=c,width=lg+3); im.line([(cx+20,cy-20),(cx+70,cy-88),(cx+128,cy-70),(cx+118,cy-20)],fill=c,width=lg+3); im.polygon([(cx-34,cy-24),(cx+34,cy-24),(cx+16,cy+56),(cx,cy+92),(cx-16,cy+56)],outline=c,width=lg)
    q=np.random.default_rng(9)
    for l in range(7):
        x=60
        while x<440: w=int(q.integers(8,46)); y=540+l*22; im.line((x,y+int(q.integers(-5,5)),x+w*.5,y+int(q.integers(-7,7)),x+w,y),fill=c if c!=255 else 110,width=3); x+=w+12
a=np.asarray(base,float); n=gaussian_filter(R.standard_normal((Q,P)),30); n/=n.std(); a*=(1+n*.09)[...,None]; Image.fromarray(a.clip(0,255).astype("uint8")).save(OUT/"pagina.png"); luz.save(OUT/"pagina_luz.png")
