"""Sintetiza todos os efeitos sonoros do jogo (originais, sem direitos de terceiros)."""
import numpy as np, wave, pathlib
from scipy.signal import butter, sosfilt, fftconvolve
SR=44100; OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/sons"; OUT.mkdir(parents=True,exist_ok=True)
R=np.random.default_rng(3)
def t(d): return np.arange(int(SR*d))/SR
def ru(d): return R.standard_normal(int(SR*d))
def bp(x,a,b,o=2): return sosfilt(butter(o,[a,b],"band",fs=SR,output="sos"),x)
def lp(x,a,o=2): return sosfilt(butter(o,a,"low",fs=SR,output="sos"),x)
def hp(x,a,o=2): return sosfilt(butter(o,a,"high",fs=SR,output="sos"),x)
def rev(x,d=1.6,mix=.3,corte=3500):
    ir=lp(ru(d)*np.exp(-t(d)*5.5/d),corte); ir/=np.sqrt((ir**2).sum()); y=fftconvolve(x,ir); y[:len(x)]+=x/mix*1.0; return y*mix
def salva(n,x,p=.9):
    x=x/np.abs(x).max()*p; k=min(300,len(x)//10); 
    with wave.open(str(OUT/(n+".wav")),"wb") as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((x*32767).astype("<i2").tobytes())
def fim(x,d=.05):
    k=int(SR*d); x[-k:]*=np.linspace(1,0,k); return x
def laco(x,d=1.5):
    k=int(SR*d); f=np.sin(np.linspace(0,np.pi/2,k)); y=x[:-k].copy(); y[:k]=y[:k]*f+x[-k:]*f[::-1]; return y
def poe(b,x,s):
    i=int(s*SR); m=min(len(x),len(b)-i); b[i:i+m]+=x[:m]
def clique(f,d=.05,m=5): 
    tt=t(d); y=sum(np.sin(2*np.pi*f*k*tt+k)*np.exp(-tt*(70+40*j)) for j,k in enumerate((1,1.51,2.27,3.3,4.6)[:m])); return y+ru(d)*np.exp(-tt*260)*1.5
# tiro
d=.7; tt=t(d); x=ru(d)*np.exp(-tt*55)*2.4+lp(ru(d),900)*np.exp(-tt*16)*3.5+np.sin(2*np.pi*(52*tt+70*(1-np.exp(-tt*28))/28))*np.exp(-tt*13)*1.6
salva("tiro",fim(rev(np.tanh(x*1.7),2.0,.35,4200),.3),.97)
salva("seco",clique(2100,.08))
x=np.zeros(int(SR*1.5)); poe(x,clique(1300,.09),.05); poe(x,bp(ru(.16),1500,6000)*np.hanning(int(SR*.16))*.5,.1); poe(x,clique(700,.12)*1.2,.72); poe(x,bp(ru(.08),2000,7000)*.4,1.05); poe(x,clique(1700,.1)*1.3,1.16); salva("recarga",x)
x=np.zeros(int(SR*.7)); [poe(x,np.sin(2*np.pi*f*t(.12))*np.exp(-t(.12)*35)*a,s) for f,a,s in((4300,1,0),(4700,.6,.11),(4100,.4,.19),(4900,.25,.25))]; salva("capsula",x,.5)
for i in range(4):
    x=lp(ru(.32),260+40*i)*np.exp(-t(.32)*26)*4; poe(x,bp(ru(.18),900,4200)*np.hanning(int(SR*.18))*.35,.03); salva(f"passo{i+1}",rev(x,.7,.4),.7)
# batimento
x=np.zeros(int(SR*1.0)); [poe(x,np.sin(2*np.pi*48*t(.22))*np.exp(-t(.22)*18)*a,s) for a,s in((1,0),(.7,.27))]; salva("coracao",lp(x,140))
# voz da criatura: pulso glótico instável + formantes
def voz(d,f0,cont,rouco,form):
    tt=t(d); j=lp(ru(d),14); j/=j.std(); f=f0*cont(tt/d)*(1+.10*j); fase=np.cumsum(f)/SR; g=(1-(fase%1))**3-.25
    am=1+.6*np.sin(2*np.pi*lp(ru(d),6)*30*tt/d); s=g*am+hp(ru(d),500)*rouco*(.4+(fase%1<.3)); y=sum(bp(s,a*.85,a*1.18)*g2 for a,g2 in form); return np.tanh(y/y.std()*.9)
F1=((420,1),(900,.8),(2300,.45),(3300,.2)); F2=((750,1),(1350,1),(2900,.7),(3900,.3))
def env(d,a,r): 
    e=np.ones(int(SR*d)); k=int(a*SR); q=int(r*SR); e[:k]=np.linspace(0,1,k)**1.5; e[-q:]=np.linspace(1,0,q)**1.5; return e
for i,(f,dd) in enumerate(((58,2.2),(47,2.8),(66,1.7))): salva(f"gemido{i+1}",rev(voz(dd,f,lambda u:1+.35*np.sin(np.pi*u),.5,F1)*env(dd,.4,.9),1.8,.45),.75)
salva("grito",rev(voz(1.7,190,lambda u:1+1.1*np.sin(np.pi*np.minimum(u*1.5,1)),1.1,F2)*env(1.7,.05,.6)+voz(1.7,83,lambda u:1+.4*u,.8,F1)*env(1.7,.05,.6)*.6,2.2,.45),.95)
for i in (1,2): salva(f"ferida{i}",rev(voz(.55,120+30*i,lambda u:1.4-.7*u,1,F2)*env(.55,.02,.3),1,.45),.85)
salva("morte",rev(voz(2.4,120,lambda u:1.3-1.0*u,.9,F1)*env(2.4,.04,1.6),2,.45),.9)
tt=t(.4); salva("ataque",bp(ru(.4),300,2500)*np.hanning(len(tt))**2,.7)
x=lp(ru(.35),500)*np.exp(-t(.35)*20)*4+bp(ru(.35),700,2600)*np.exp(-t(.35)*30); salva("carne",x,.85)
salva("dor",rev(voz(.5,135,lambda u:1.25-.4*u,.35,((620,1),(1150,.7),(2500,.3)))*env(.5,.02,.3),.6,.6),.7)
# porta, energia, coleta
d=1.9; tt=t(d); f=95+60*np.sin(tt*2.1)+25*np.sin(tt*7.3); ph=np.cumsum(f)/SR; x=(ph%1<.07).astype(float); x=sum(bp(x,a,a*1.12) for a in(480,930,1710,2600))*(.3+np.abs(np.sin(tt*3.1)))*env(d,.1,.4); poe(x,lp(ru(.4),200)*np.exp(-t(.4)*14)*.6,1.45); salva("porta",rev(x,1.6,.5),.8)
x=np.zeros(int(SR*.6)); poe(x,clique(420,.2),0); poe(x,clique(610,.2),.17); salva("trancada",rev(x,1,.5),.8)
x=np.zeros(int(SR*.35)); poe(x,clique(1100,.1),0); poe(x,bp(ru(.2),1200,5000)*np.hanning(int(SR*.2))*.5,.05); salva("coleta",x,.7)
salva("lanterna",clique(2600,.05),.5)
d=5; tt=t(d); f=np.minimum(8+tt*22,50); ph=np.cumsum(f)/SR; x=np.sin(2*np.pi*ph)+.6*np.sin(4*np.pi*ph)+.5*np.sin(12*np.pi*ph)+lp(ru(d),700)*(.8+.6*np.sin(2*np.pi*ph)); salva("gerador",rev(x*env(d,.3,.6),1.5,.6),.9)
# susto e tensão
d=3; tt=t(d); x=sum(np.sin(2*np.pi*f*(1+.012*np.sin(tt*q))*tt) for f,q in zip(R.uniform(480,2100,16),R.uniform(20,45,16)))*np.exp(-tt*1.6)+np.sin(2*np.pi*38*tt)*np.exp(-tt*2)*7; salva("susto",rev(x,2,.5),.95)
# laços de ambiente
d=17; tt=t(d); x=sum(np.sin(2*np.pi*f*tt+3*np.sin(tt*q))*(1+.6*np.sin(tt*q*1.7+f)) for f,q in((36.7,.21),(38.9,.17),(55,.13),(73.5,.3),(110.7,.11)))
x+=lp(ru(d),180)*9+bp(ru(d),350,520)*(1+np.sin(tt*.6))*.9
for s in(3.1,8.4,12.2): poe(x,rev(clique(R.uniform(160,320),.5),3,.6,1500)*1.4,s)
salva("ambiente",laco(x),.8)
d=9.5; tt=t(d); x=sum(np.sin(2*np.pi*f*tt+2*np.sin(tt*5.1))*(.6+.4*np.sin(2*np.pi*2.3*tt)) for f in(61,65,92,97.5,123))+bp(ru(d),1800,2600)*(.4+.4*np.sin(tt*1.3)); poe_k=[poe(x,lp(ru(.3),120)*np.exp(-t(.3)*13)*22,s) for s in np.arange(0,9,.5)]; salva("perseguicao",laco(x,1.5),.8)
d=3; tt=t(d); salva("zumbido",sum(np.sin(2*np.pi*120*k*tt)/k for k in(1,2,3,5,8))+hp(ru(d),4000)*.05,.5)
print("sons:",len(list(OUT.glob('*.wav'))))
# --- especiais ---
d=2.6; tt=t(d); x=ru(d)*np.exp(-tt*22)*2+lp(ru(d),420)*np.exp(-tt*3.2)*9+np.sin(2*np.pi*(30*tt+55*(1-np.exp(-tt*9))/9))*np.exp(-tt*2.6)*2.6+bp(ru(d),900,4000)*np.exp(-tt*5)*.6
salva("explosao",fim(rev(np.tanh(x*1.5),3,.4,2600),.6),.98)
d=.75; tt=t(d); ph=np.cumsum(90+1100*(tt/d)**2.2)/SR; salva("carga",(np.sin(2*np.pi*ph)+.5*np.sin(4*np.pi*ph+np.sin(tt*60))+hp(ru(d),3000)*.25*(tt/d))*(tt/d)**.8,.75)
d=1.5; tt=t(d); ph=np.cumsum(130-40*tt)/SR; x=np.tanh(3*np.sin(2*np.pi*ph+2.5*np.sin(2*np.pi*ph*2.01)))+lp(ru(d),2600)*1.6+np.sin(2*np.pi*45*tt)*1.5; salva("raio",rev(x*env(d,.02,.7),1.6,.45),.95)
d=.45; salva("arremesso",bp(ru(d),250,1500)*np.hanning(int(SR*d))**2,.6)
x=np.zeros(int(SR*.9)); [poe(x,sum(np.sin(2*np.pi*f*t(.6)+f)*np.exp(-t(.6)*q) for f,q in((412,6),(977,9),(1630,13),(2410,19))),s) for s in (0,)]; salva("lata",x+0,.7)
x=np.zeros(int(SR*.75)); poe(x,clique(900,.1),.0); poe(x,bp(ru(.12),1200,5000)*np.hanning(int(SR*.12))*.7,.06); poe(x,bp(ru(.12),1000,4500)*np.hanning(int(SR*.12))*.7,.28); poe(x,clique(620,.14)*1.3,.40); salva("ferrolho",x)
d=1.2; tt=t(d); x=ru(d)*np.exp(-tt*40)*2.6+lp(ru(d),750)*np.exp(-tt*8)*4.2+np.sin(2*np.pi*(42*tt+70*(1-np.exp(-tt*22))/22))*np.exp(-tt*8)*2; salva("tiro_fuzil",fim(rev(np.tanh(x*1.9),2.6,.4,3600),.4),.98)
salva("rugido",rev(voz(2.6,62,lambda u:1+.9*np.sin(np.pi*np.minimum(u*1.3,1)),1.0,F2)*env(2.6,.12,1.0)+voz(2.6,41,lambda u:1+.3*u,.8,F1)*env(2.6,.1,1.0),2.8,.5),.97)
print("especiais ok")

def canhao(d,grave,cauda,estalo):
    tt=t(d); sub=np.sin(2*np.pi*(grave*tt+120*(1-np.exp(-tt*17))/17))*np.exp(-tt*cauda)*3.4
    x=ru(d)*np.exp(-tt*38)*estalo+lp(ru(d),1100)*np.exp(-tt*9)*4.5+lp(ru(d),260)*np.exp(-tt*2.7)*11+sub; x=np.tanh(x*1.6)
    for k,a in ((.19,.42),(.41,.27),(.74,.16)): e=np.zeros(len(x)); q=int(k*SR); e[q:]=lp(x,900)[:-q]; x=x+e*a
    for _ in range(14): poe(x,clique(R.uniform(500,2400),.08)*R.uniform(.01,.05),R.uniform(.25,1.3))
    y=fim(rev(x,3.4,.42,2400),.8); return np.tanh(y/np.abs(y).max()*2.1)
salva("tiro",canhao(1.7,34,4.2,3.0),.99); salva("tiro_fuzil",canhao(2.3,27,2.9,4.0),.99)
for i in range(3):
    d=3.2; x=np.zeros(int(SR*d)); [poe(x,rev(lp(ru(.3),190+60*i)*np.exp(-t(.3)*18)*5,1.5,.6,900),s) for s in np.cumsum(R.uniform(.28,.6,2+i))]; salva(f"distante{i+1}",x,.7)
d=12; tt=t(d); x=bp(ru(d),180,700)*(.6+.5*np.sin(tt*.7)+.3*np.sin(tt*1.9))+bp(ru(d),620,690)*np.clip(np.sin(tt*.45),0,1)**2*2.2; salva("vento",laco(x),.6)
d=16; tt=t(d); x=sum(np.sin(2*np.pi*f*tt+1.5*np.sin(tt*q))*np.clip(np.sin(tt*.39+p),0,1) for f,q,p in ((55,.5,0),(65.4,.4,.3),(82.4,.7,1.1),(98,.6,2.0),(116.5,.45,2.6)))+np.sin(2*np.pi*27.5*tt)*.9; salva("musica",rev(np.tanh(x),3,.5,1800)[:int(SR*d)],.7)
print("canhao ok")

# --- invocações ---
x=np.zeros(int(SR*2.6)); [poe(x,sum(np.sin(2*np.pi*f*t(2.0)+f)*np.exp(-t(2.0)*q)*a for f,q,a in((740,2.2,1),(1480,3.5,.6),(2217,5,.5),(3120,8,.35))),s) for s in(0,.32,.64)]; salva("sino",x,.7)
salva("mugido",rev(voz(2.0,92,lambda u:1+.55*np.sin(np.pi*np.minimum(u*1.2,1)),.35,((330,1),(760,.8),(1900,.25)))*env(2.0,.18,.7),1.8,.5),.95)
salva("urso_voz",rev(voz(1.9,58,lambda u:1.3-.4*u,1.0,((480,1),(1050,.9),(2300,.4)))*env(1.9,.08,.8),1.8,.5),.95)
d=1.3; tt=t(d); salva("bode_voz",rev(voz(d,270,lambda u:1.1-.2*u,.4,((750,1),(1700,1),(2800,.5)))*(.55+.45*np.sign(np.sin(2*np.pi*9*tt)))*env(d,.04,.4),2.4,.5),.9)
d=1.6; tt=t(d); salva("livro",bp(ru(d),900,5000)*np.clip(np.sin(tt*24),0,1)**4*env(d,.05,.8)*.6+sum(np.sin(2*np.pi*f*tt)*(tt/d)**1.5 for f in(110,164.8,220,329.6,440))*.35*env(d,.1,.3),.8)
print("invocacoes ok")

x=np.zeros(int(SR*.4)); [poe(x,bp(ru(.05),900+300*k,5200)*np.exp(-t(.05)*60)*R.uniform(.5,1),s) for k,s in enumerate(np.sort(R.uniform(0,.26,7)))]; salva("mordida",x+lp(ru(.4),300)*np.hanning(len(x))*.5,.8)
d=.38; tt=t(d); ph=np.cumsum(190+260*np.abs(np.sin(tt*13)))/SR; salva("gole",np.sin(2*np.pi*ph)*np.abs(np.sin(tt*13))**2*env(d,.03,.1)+lp(ru(d),500)*.3,.8)

# --- bazuca: estampido seco, soco no peito, bola de fogo e trovão rolando ---
def bazuca(d,grave,cauda):
    tt=t(d); n=len(tt); ro=.6+.4*np.interp(tt,np.arange(0,d+.1,.07),R.uniform(0,1,len(np.arange(0,d+.1,.07))))
    x=hp(ru(d),1800)*np.exp(-tt*75)*7+bp(ru(d),300,2600)*np.exp(-tt*13)*7                       # estampido
    x+=np.sin(2*np.pi*(grave*tt+190*(1-np.exp(-tt*24))/24))*np.exp(-tt*cauda)*6                   # soco grave
    x+=np.sin(2*np.pi*(grave*2.6*tt+260*(1-np.exp(-tt*30))/30))*np.exp(-tt*cauda*1.7)*3.5          # corpo audível em caixa pequena
    x+=lp(ru(d),420)*np.exp(-tt*1.9)*ro*15+bp(ru(d),90,800)*np.exp(-tt*3.2)*ro*4                  # fogo e trovão
    x=np.tanh(x*1.5)
    for k,a in ((.13,.55),(.29,.42),(.52,.30),(.88,.20)): q=int(k*SR); e=np.zeros(n); e[q:]=lp(x,1100-700*k)[:-q]; x=x+e*a
    for _ in range(26): poe(x,clique(R.uniform(300,2600),.09)*R.uniform(.015,.07),R.uniform(.3,d-.4))  # reboco caindo
    y=fim(rev(x,4.2,.45,2200),1.1); return np.tanh(y/np.abs(y).max()*3.0)
salva("tiro",bazuca(2.5,38,3.0),.99); salva("tiro_fuzil",bazuca(3.2,30,2.1),.99); print("bazuca ok")

# --- metralhadora giratória: estampido curto e grosso, motor, eco final e recarga ---
d=.75; tt=t(d); x=hp(ru(d),2200)*np.exp(-tt*120)*7+bp(ru(d),350,3000)*np.exp(-tt*34)*7+np.sin(2*np.pi*(46*tt+210*(1-np.exp(-tt*34))/34))*np.exp(-tt*17)*6+np.sin(2*np.pi*(120*tt+260*(1-np.exp(-tt*40))/40))*np.exp(-tt*26)*3.5+lp(ru(d),500)*np.exp(-tt*9)*6
y=rev(np.tanh(x*1.7),1.0,.42,2600)[:int(SR*d)]; salva("tiro_metra",fim(np.tanh(y/np.abs(y).max()*2.8),.35),.98)
d=2.8; tt=t(d); x=lp(ru(d),520)*np.exp(-tt*1.7)*9+bp(ru(d),120,1100)*np.exp(-tt*3.4)*4; [poe(x,clique(R.uniform(2600,4600),.12,3)*R.uniform(.05,.2),s) for s in R.uniform(.05,1.1,16)]; salva("metra_fim",fim(rev(np.tanh(x*.6),3.6,.5,1900)[:int(SR*d)],.9),.9)
d=2.5; tt=t(d); x=sum(np.sin(2*np.pi*f*tt+.4*np.sin(2*np.pi*16*tt)+f)*a for f,a in((96,1),(192,.7),(384,.45),(768,.5),(1152,.28),(1540,.16)))+bp(ru(d),700,4200)*(.35+.3*np.sin(2*np.pi*48*tt)); salva("metra_motor",laco(np.tanh(x*.7),.5),.75)
x=np.zeros(int(SR*3.3)); poe(x,clique(520,.2)*1.6,.15); poe(x,bp(ru(.3),500,3500)*np.hanning(int(SR*.3))*.9,.35); poe(x,clique(380,.3)*2.2+lp(ru(.3),260)*np.exp(-t(.3)*20)*3,1.15)
[poe(x,clique(R.uniform(1800,3400),.06,3)*R.uniform(.3,.7),s) for s in np.arange(1.5,2.35,.055)]; poe(x,clique(700,.2)*1.8,2.5); poe(x,clique(1250,.15)*1.6,2.85); salva("metra_recarga",x,.9); print("metralhadora ok")
# motor do ônibus: ronco grave com batida dos cilindros e chiado de lataria
d=6; tt=t(d); fm=31*tt+.25*np.sin(2*np.pi*.5*tt); x=sum(np.sin(2*np.pi*k*fm+k*.7)*a for k,a in((1,.7),(2,1),(3,.55),(4,.6),(6,.35),(8,.22),(12,.12)))*(.75+.25*np.sin(2*np.pi*fm/2)); x=np.tanh(x*.9)+lp(ru(d),420)*.5+bp(ru(d),900,2600)*.10*(.6+.4*np.sin(2*np.pi*7*tt)); salva("motor",laco(x),.7)
# explosão que derruba a faculdade: estalo, pancada grave que desce, rugido longo e entulho caindo
d=7.5; tt=t(d); f=72*np.exp(-tt*.9)+19; x=np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-tt*.75)*1.5+lp(ru(d),170)*np.exp(-tt*.7)*3.2+lp(ru(d),900)*np.exp(-tt*1.7)*1.5+ru(d)*np.exp(-tt*16)*1.3
for k in range(70):
    s=.5+(k/70)**1.4*5.2+R.random()*.2; g=.55*np.exp(-(s-.5)*.38)*(.4+R.random()); dd=.10+.22*R.random(); q=t(dd); n=bp(ru(dd),120+500*R.random(),900+2200*R.random())*np.exp(-q*(16+20*R.random()))*g; i=int(s*SR); n=n[:max(0,len(x)-i)]; x[i:i+len(n)]+=n
salva("mega",fim(rev(np.tanh(x*1.5),2.6,.35,2200)),.98)
d=5; tt=t(d); x=lp(ru(d),260)*.8+bp(ru(d),500,1800)*.16
for k in range(90): dd=.02+.03*R.random(); q=t(dd); n=bp(ru(dd),900,5200)*np.exp(-q*140)*(.3+R.random()); i=int(R.random()*(d-.1)*SR); x[i:i+len(n)]+=n
salva("fogo",laco(x),.6)
# helicóptero: pás batendo o ar, turbina e vento
d=6; tt=t(d); fp=11.5; ph=(fp*tt)%1; x=(np.exp(-ph*9)*np.sin(2*np.pi*58*tt)*1.6+np.exp(-ph*14)*lp(ru(d),900)*2.4)+lp(ru(d),240)*.9+sum(np.sin(2*np.pi*f*tt+f)*a for f,a in((740,.05),(1480,.04),(2230,.025)))+bp(ru(d),500,2400)*.10; salva("helicoptero",laco(np.tanh(x*1.1)),.8)
# foguete saindo do tubo: estouro, chiado que passa
d=1.8; tt=t(d); x=bp(ru(d),200,2200)*np.exp(-tt*9)*3+bp(ru(d),700,5200)*np.exp(-tt*2.1)*1.3+np.sin(2*np.pi*np.cumsum(90*np.exp(-tt*6)+34)/SR)*np.exp(-tt*5)*1.6; salva("foguete",fim(rev(np.tanh(x*1.4),1.2,.25,2600)),.95)
# moto: um cilindro só, estalando, com escapamento aberto
d=5; tt=t(d); fm=62*tt+.5*np.sin(2*np.pi*.6*tt); x=sum(np.sin(2*np.pi*k*fm+k*.9)*a for k,a in((1,1),(2,.85),(3,.7),(4,.42),(5,.40),(7,.25),(9,.17)))*(.55+.45*np.clip(np.sin(2*np.pi*fm/2),-.2,1)); x=np.tanh(x*1.2)+bp(ru(d),700,3400)*.22*(.5+.5*np.sin(2*np.pi*fm)); salva("moto",laco(x),.75)
# gosma: bolhas, estalos molhados e um sopro grave
d=3.2; tt=t(d); x=lp(ru(d),300)*.7*np.exp(-tt*.4)
for k in range(46): s=R.random()*2.9; dd=.05+.12*R.random(); q=t(dd); f0=160+520*R.random(); n=np.sin(2*np.pi*np.cumsum(f0*(1+2.2*q/dd))/SR)*np.sin(np.pi*q/dd)**2*(.3+R.random()*.7); i=int(s*SR); n=n[:max(0,len(x)-i)]; x[i:i+len(n)]+=n
for k in range(30): s=R.random()*2.9; dd=.03+.05*R.random(); q=t(dd); n=bp(ru(dd),600,3800)*np.exp(-q*60)*(.4+R.random()); i=int(s*SR); n=n[:max(0,len(x)-i)]; x[i:i+len(n)]+=n
salva("gosma",fim(rev(np.tanh(x*1.4),1.2,.2,2400)),.9)
# armadura fechando: motorzinhos subindo, travas metálicas cada vez mais rápidas e o baque final do elmo
d=4.6; tt=t(d); x=np.zeros(len(tt))
for k in range(34):
    s=.15+3.3*(k/34)**.72; q=t(.13+.10*R.random()); f0=R.uniform(260,620); n=np.sign(np.sin(2*np.pi*np.cumsum(f0*(1+1.6*q/q[-1]))/SR))*.10*np.hanning(len(q))+bp(ru(q[-1]+1/SR),1800,6000)[:len(q)]*np.hanning(len(q))*.12; poe(x,n,s); poe(x,clique(R.uniform(700,2600),.10,3)*R.uniform(.5,1.1),s+.11)
poe(x,clique(320,.35,6)*2.6+lp(ru(.35),220)*np.exp(-t(.35)*16)*4,3.72); salva("armadura",fim(rev(np.tanh(x*1.2),1.1,.22,4200)[:len(tt)]),.92)
# raio do peito: tranco, coluna grave e chiado elétrico que some
d=3.4; tt=t(d); g=np.minimum(tt/.03,1)*np.where(tt<2.1,1,np.exp(-(tt-2.1)*4)); x=(sum(np.sin(2*np.pi*f*tt+1.5*np.sin(2*np.pi*(7+f*.01)*tt))*a for f,a in((55,1.6),(110,1.1),(221,.6),(447,.4),(893,.25)))+bp(ru(d),900,7000)*.55*(.7+.3*np.sin(2*np.pi*37*tt))+lp(ru(d),200)*2)*g+lp(ru(d),900)*np.exp(-tt*12)*6
salva("raio_peito",fim(rev(np.tanh(x*.9),1.8,.25,3000)),.97); print("armadura ok")
# protesto: muitas vozes gritando "fora, facef!" no mesmo compasso, com palmas, bumbo e apito
def coro(silabas,n,passo,gente=16):
    d=n*passo*len(silabas)+.6; b=np.zeros(int(SR*d)); F={"o":(480,860,2500),"a":(760,1250,2600),"e":(520,1850,2550)}
    for g in range(gente):
        f0=R.choice([R.uniform(105,160),R.uniform(190,260)]); at=R.uniform(-.03,.05)
        for k in range(n*len(silabas)):
            vg,forte=silabas[k%len(silabas)]; dd=passo*.86; q=t(dd); f=f0*(1+.10*forte-.12*q/dd)*(1+.006*np.sin(2*np.pi*5.5*q+g)); ph=np.cumsum(f)/SR; x=2*(ph%1)-1+.35*ru(dd)[:len(q)]
            y=sum(bp(x,max(80,h*.88),h*1.12)*a for h,a in zip(F[vg],(1,.75,.35))); e=np.minimum(q/.035,1)*np.minimum((dd-q)/.07,1); poe(b,y*e*(.6+.5*forte)*R.uniform(.6,1),max(0,k*passo+at+.05))
    return b
x=coro([("o",.4),("a",1),("a",.3),("e",1)],4,.30); 
for k in range(16):
    poe(x,np.sin(2*np.pi*np.cumsum(95*np.exp(-t(.3)*9)+42)/SR)*np.exp(-t(.3)*11)*7,k*.30+.05) if k%2==0 else None
    for j in range(5): poe(x,bp(ru(.05),900,3600)*np.exp(-t(.05)*90)*1.1,k*.30+.05+R.uniform(0,.03))
salva("protesto",fim(rev(np.tanh(x*.55),1.4,.22,3200)[:len(x)],.4),.92); print("protesto ok")
# katana: corte no ar e lâmina saindo da bainha
q=t(.42); v=np.exp(-((q-.11)/.055)**2); x=sum(bp(ru(.42)[:len(q)],a,b)*np.exp(-((q-c)/.05)**2)*g for a,b,c,g in ((500,1400,.09,.8),(1400,3600,.115,1),(3600,8000,.135,.6)))*v
x+=sum(np.sin(2*np.pi*f*q)*np.exp(-q*14)*np.minimum(q/.1,1) for f in (3150,4720,6890))*.05
salva("corte",fim(x,.08),.8)
q=t(.9); x=bp(ru(.9)[:len(q)],2500,9000)*np.minimum(q/.22,1)*np.where(q<.24,1,np.exp(-(q-.24)*26))*.5
x+=sum(np.sin(2*np.pi*f*q+R.uniform(0,6))*g for f,g in ((2310,1),(3725,.8),(5240,.6),(7480,.35)))*np.where(q<.2,q*1.2,np.exp(-(q-.2)*5.5)*.4)
salva("katana_saca",fim(x,.1),.75); print("katana ok")
# socos: seco de mão vazia e o de superforça; vento de quem voa; transformação do composto V
q=t(.38); x=lp(ru(.38),420)*np.exp(-q*30)*5+np.sin(2*np.pi*(62*q+55*(1-np.exp(-q*32))/32))*np.exp(-q*20)*1.7+bp(ru(.38),900,3800)*np.exp(-q*75)*1.6
salva("soco",fim(np.tanh(x*1.4),.08),.92)
q=t(1.5); x=lp(ru(1.5),300)*np.exp(-q*7)*5+np.sin(2*np.pi*(36*q+80*(1-np.exp(-q*20))/20))*np.exp(-q*5)*2.6+bp(ru(1.5),700,5000)*np.exp(-q*40)*2.4+bp(ru(1.5),200,900)*np.exp(-q*4)*.9
salva("soco_forte",fim(rev(np.tanh(x*1.5),1.6,.3,3600)[:len(q)],.3),.97)
q=t(5.5); x=bp(ru(5.5),140,900)*(1+.35*np.sin(2*np.pi*.5*q))+bp(ru(5.5),900,3200)*.35*(1+.5*np.sin(2*np.pi*.9*q+1)); salva("voo",laco(x,1.5),.6)
q=t(2.6); f=60*2**(q/2.6*3.2); x=np.tanh(sum(np.sin(2*np.pi*np.cumsum(f*k)/SR)/k for k in (1,2,3,5))*1.5)*np.minimum(q/.8,1)*np.where(q<2.0,1,np.exp(-(q-2.0)*7))*.8+bp(ru(2.6),1200,7000)*(q/2.6)**2*np.where(q<2.0,1,np.exp(-(q-2.0)*9)); poe(x,np.sin(2*np.pi*42*t(.6))*np.exp(-t(.6)*6)*3,2.0)
salva("poder",fim(rev(x,1.4,.25,5000)[:len(q)],.3),.93); print("socos ok")
