"""Sons do jogo a partir de gravações reais CC0 (FSD50K/Freesound), em camadas.
uso: sons_reais.py <pasta dos clipes> <sons antigos> <saida>"""
import sys,pathlib,numpy as np
from scipy.io import wavfile
from scipy.signal import butter,sosfilt,resample_poly,fftconvolve
C,V,O=map(pathlib.Path,sys.argv[1:4]); SR=44100; R=np.random.default_rng(5); usados=set()
def _le(f):
    r,x=wavfile.read(f); x=x.astype(float)/32768; x=x if x.ndim==1 else x.mean(1)
    return x if r==SR else resample_poly(x,SR,r)
def n(x,p=.95): return x/max(abs(x).max(),1e-9)*p
def f(x,a=.005,b=.05):
    x=x.copy(); i=min(int(a*SR),len(x)//2); j=min(int(b*SR),len(x)//2); x[:i]*=np.linspace(0,1,i); x[len(x)-j:]*=np.linspace(1,0,j)**1.5; return x
def tom(x,k): return x if k==1 else np.interp(np.arange(0,len(x)-1,k),np.arange(len(x)),x)
def c(i,a=0,b=None,k=1.0,fi=.005,fo=.08): # clipe normalizado, trecho em segundos, k<1 = mais grave
    usados.add(i); x=_le(C/f"{i}.wav"); x=x[int(a*SR):int(b*SR) if b else None]; return n(f(tom(x,k),fi,fo),1)
def ja(x,l=.25,antes=.012): i=max(0,int(np.argmax(abs(x)>l*abs(x).max()))-int(antes*SR)); return f(x[i:],.003,.05) # começa no impacto
def v(nome): return n(_le(V/(nome+".wav")),1)
def pb(x,h): return sosfilt(butter(3,h,"low",fs=SR,output="sos"),x)
def pa(x,h): return sosfilt(butter(3,h,"high",fs=SR,output="sos"),x)
def sat(x,g): return np.tanh(n(x,1)*g)/np.tanh(g)
def eco(x,s=1.6,q=.3,h=3000): # sala grande
    m=int(s*SR); ir=pb(R.standard_normal(m),h)*np.exp(-np.arange(m)/m*6); ir/=np.sqrt((ir**2).sum()); y=fftconvolve(x,ir); y[:len(x)]+=0; z=np.zeros(len(y)); z[:len(x)]=x; return z+y*q
def mix(*p): # (som, ganho, atraso)
    L=max(len(x)+int(d*SR) for x,_,d in p); y=np.zeros(L)
    for x,g,d in p: i=int(d*SR); y[i:i+len(x)]+=x*g
    return y
def sub(d,f0,f1): t=np.arange(int(d*SR))/SR; return np.sin(2*np.pi*np.cumsum(np.geomspace(f0,f1,len(t)))/SR)*np.exp(-t*4/d)
def laco(x,d,x_=.35): # emenda sem estalo
    m=int(d*SR); k=int(x_*SR); y=x[:m].copy(); w=np.linspace(0,1,k); y[:k]=y[:k]*np.sqrt(w)+x[m:m+k]*np.sqrt(1-w); return y
def por(nome,x,p=.95,fim=.12,corta=None):
    if corta: x=x[:int(corta*SR)]
    if fim: x=f(x,.002,fim)
    wavfile.write(O/(nome+".wav"),SR,(np.clip(n(x,p),-1,1)*32767).astype(np.int16)); print(nome,round(len(x)/SR,2),"rms",round(float(np.sqrt((n(x,p)**2).mean())),3),end="; ")
# ---- Facef
r1=c(326743,.2,2.2,.74); r2=ja(c(326743,3.0,5.2,.74),.2); r3=c(326743,5.8,11.0,.78); leao=c(410343,1.3,5.6,.72); drag=c(320345,2.9,5.7,.80)
por("rugido",sat(eco(sat(mix((r3,1,0),(leao,.75,.05),(drag,.7,.1),(sub(2.5,62,34),.5,0)),1.8),1.8,.22),2.0),.98,.6,5.6)
por("grito",eco(sat(mix((c(433735,8.0,11.4,.78),.9,0),(drag,.8,0),(c(413826,.1,2.4,.62),.45,.05)),1.6),1.5,.2),.97,.5,4.0)
por("gemido1",eco(mix((c(377337,.6,5.2,.80),1,0),(c(389617,0,1.3,.6),.35,1)),1.2,.2),.8,.4,4.6)
por("gemido2",eco(mix((c(270383,.4,2.2,.62),1,0),(c(270383,3.4,4.9,.62),.9,2.6)),1.2,.2),.8,.4,4.8)
por("gemido3",eco(mix((c(69571,.8,2.8,.66),1,0),(c(426229,1.5,3.8,.8),.5,.6)),1.2,.2),.8,.4,3.8)
por("ataque",sat(mix((ja(c(326743,.2,1.1,.95),.2),1,0),(c(209627,.1,.8,.7),.4,0)),1.8),.95,.15,.9)
por("ferida1",eco(sat(r2,2),1,.15),.95,.3,1.8); por("ferida2",eco(sat(mix((ja(c(276577,0,1.15,.8),.2),1,0),(c(389708,1.2,2.6,.7),.4,0)),1.6),1,.15),.95,.3,1.8)
por("morte",eco(sat(mix((c(276577,1.2,5.3,.74),1,0),(r3,.55,0),(c(377337,0,5,.6),.3,1)),1.5),2,.25),.97,1.0,6.2)
for k,(x,d) in enumerate(((r3,0),(c(69571,8,13.5,.6),0),(c(433735,11.6,15.6,.55),0)),1): por(f"distante{k}",eco(f(pb(x,700),.5,.5),3.5,.9,700),.75,1.2,5.0)
por("susto",mix((v("susto"),.5,0),(c(255111,0,6),1,0),(sub(3,70,28),.6,0)),.97,.8)
por("mordida",mix((c(355052,.1,.7),.8,0),(c(361030,0,.5),.8,.05)),.9,.1,.6); por("carne",mix((c(361030,0,.6),1,0),(c(355052,.3,.6),.35,.01)),.9,.1,.45)
por("gosma",mix((c(382673,0,5,.6),1,0),(c(361030,0,.8,.5),.7,.3),(c(361030,0,.8,.6),.6,2.0)),.9,.4,4.4)
# ---- Boletinhos
por("mini_riso1",sat(c(202096,.35,2.0,1.35),1.6),.95); por("mini_riso2",sat(c(417826,.05,1.1,1.45),1.6),.95); por("mini_riso3",sat(mix((c(157291,.4,2.4,1.7),1,0),(c(217767,.0,1.0,1.1),.3,.2)),1.5),.95)
por("mini_nasce",mix((c(334201,.05,.5),.9,0),(c(181773,.4,1.1),.8,.15),(sat(c(320247,.2,.9,1.9),1.6),.9,.45)),.95)
por("mini_morre",mix((sat(c(320247,.2,.9,2.2),1.8),1,0),(c(181773,.7,1.1),.8,.1),(c(361030,0,.4,1.3),.5,.15)),.95)
por("mini_ataque",sat(mix((c(389708,1.2,2.4,1.5),1,0),(c(355052,.2,.5,1.3),.5,.25)),1.6),.95)
por("papel",mix((c(334201,.05,.6),.8,0),(c(181773,.45,1.05,1.2),.8,.1)),.9)
# ---- Portas e objetos
por("porta",eco(mix((c(128178,1.15,1.55),.55,0),(c(395655,.55,1.55,.85),.45,.10),(pb(c(416883,.25,.9,.8),2500),.9,.95),(c(400188,.1,.7,.7),.5,.95)),.9,.14),.85,.4,2.2)
por("trancada",eco(mix((c(164649,.05,.5),1,0),(c(164649,.05,.5,.92),.9,.28),(c(164649,.05,.5,1.05),.9,.52),(c(128178,1.15,1.55),.5,.75)),.7,.12),.9,.3)
por("lata",mix((c(346300,3.55,5.4),1,0),(v("lata"),.35,0)),.9,.4,1.8)
for k,a in enumerate((.80,1.50,2.23,2.98),1): x=c(353615,a,a+.62); y=np.argmax(abs(x)>.5); x=x[max(0,y-300):]; por(f"passo{k}",x,.8,.15,.5)
por("gole",c(418853,.05,.6),.8); por("gerador",f(mix((c(406110,.5,6.9),1,0)),.6,.3),.9,.4); por("sino",c(76405,0,4.3,.8),.8,1)
# ---- Motores
m0=c(119455,1,18); marcha=mix((tom(m0,1.55),1,0),(tom(m0,1.0),.55,0),(tom(m0,2.3),.35,0))[:int(5*SR)]
por("moto",laco(sat(pa(marcha,55),3.2),4.0),.95,0); por("moto_acelera",f(sat(pa(c(338121,.0,5.6),50),2.6),.02,1.2),.97,1.0)
bus=mix((c(94676,17,26),1,0),(pb(c(406110,1,6.8,.6),500),.5,0))[:int(6.5*SR)]; por("motor",laco(sat(bus,1.8),5.0),.85,0)
por("helicoptero",laco(sat(c(187678,.05,5.7),1.4),4.6),.95,0)
# ---- Fogo, vento, explosões
por("fogo",laco(sat(mix((c(370938,2,9),1,0),(c(234856,1,8),.4,0),(pb(R.standard_normal(7*SR),250),.05,0)),2.5),5.5),.7,0)
por("vento",laco(c(45642,.2,11),10.0,.7),.7,0); por("zumbido",laco(pa(c(434344,3,8),70),4.0),.5,0)
boom=mix((c(245372),1,0),(c(398283),.8,0),(c(435415),.8,.02),(sub(2.5,70,26),1.0,0)); por("explosao",sat(eco(sat(boom,2.4),2.5,.2,1800),2.2),.99,1.5,5.6)
por("mega",sat(eco(sat(mix((boom,1,0),(c(366086),.9,.05),(c(372086,0,None,.7),.8,.3),(c(255111,0,None,.8),.8,0),(sub(5,55,20),1,0)),2.6),4,.25,1400),2.6),.99,3,10.5)
por("foguete",sat(mix((c(249298,3.85,6.8),1,0),(c(162361),.9,0),(sub(1,90,35),.7,0)),1.8),.97,.8,3.0)
por("raio",sat(mix((v("raio"),.6,0),(c(396240,1.5,4.4),.6,0),(c(341612,.2,3.2),.5,0),(c(245372),.6,0)),1.6),.95,.6,3.1)
# ---- Armas: o canhão continua, agora com o estampido gravado por cima
# 253734 é espingarda: depois de 1,0 s vem o engatilhar, por isso o corte em .95
por("tiro",sat(mix((v("tiro"),.85,0),(c(253734,0,.95,.8,.001,.35),.8,0),(c(392229,0,None,.75,.001),.7,0)),2.6),.99,1); por("tiro_doze",sat(mix((v("tiro_fuzil"),.75,0),(c(253734,0,.95,.72,.001,.35),1.0,0),(c(392229,0,None,.6,.001),.6,0)),2.8),.99,1); por("bombeia",c(253734,.98,1.95,.95,.004,.15),.9)
g=c(239596,0,1.0); por("tiro_metra",sat(mix((v("tiro_metra"),.8,0),(g[:int(.19*SR)],.7,0),(c(399266,0,.6,.9,.001),.7,0)),2.6),.98,.1,.75)
por("soco",sat(mix((ja(c(209627,.05,.75),.5,.03),1,0),(ja(c(400188,.1,.6,.8)),.8,.03),(v("soco"),.5,.03)),2),.95,.1); por("soco_forte",mix((ja(c(210897,.1,.8,.9),.5,.03),.9,0),(c(435415),.8,.03),(v("soco_forte"),.6,.03)),.97,.4)
por("corte",mix((c(336983),1,0),(c(361030,0,.4),.5,.12)),.9); por("katana_saca",mix((c(336983,0,None,.8),.8,0),(c(326851,0,1.3),.8,.22)),.85,.4)
# ---- Bichos e gente
por("bode_voz",c(273911,.3,2.0,.9),.95); por("mugido",c(233129,.1,2.1,.72),.95,.4); por("urso_voz",eco(sat(mix((c(69571,8,10.5,.75),1,0),(leao,.8,.1)),1.6),1,.15),.95,.5,4)
por("dor",ja(c(399626,0,1.6),.15)[:int(.8*SR)],.85)
# Coro do protesto: as vozes do jogo, em várias alturas, sobre uma passeata de verdade
vz=[n(_le(p),1) for p in sorted(pathlib.Path(sys.argv[4]).glob("x_*.wav"))]; coro=np.zeros(int(8*SR))
for bat in range(4):
    for q in range(16): x=tom(vz[(q*5+bat)%len(vz)],R.uniform(.86,1.16)); i=int((bat*1.8+R.uniform(0,.10))*SR); x=x[:len(coro)-i]; coro[i:i+len(x)]+=x*R.uniform(.5,1)
por("protesto",sat(mix((eco(coro,1.2,.35),1,0),(c(155639,4,12),n(coro).std()*3,0)),1.8),.95,.5,7.6)
print("\nclipes:",*sorted(usados))
por("respira",laco(eco(mix((c(426229,.6,8.6,.72),1,0),(pb(c(377337,.6,9,.7),900),.6,.4)),1,.15),8.0),.8,0)
