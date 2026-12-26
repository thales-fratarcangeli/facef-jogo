# Falas dos personagens: Piper (vozes CC0) e Kokoro (Apache 2.0), sem internet. gerar_falas.py <pasta> [ids...]
import json,sys,os,re,numpy as np,soundfile as sf,wave,io
from scipy.signal import butter,sosfilt,resample_poly
D=os.path.dirname(os.path.abspath(__file__)); S=sys.argv[1]; F=json.load(open(D+"/falas.json")); so=sys.argv[2:] or list(F); SR=24000; R=np.random.default_rng(7)
# motor, voz, fator (menor = mais grave), velocidade
V={"talao":("p","faber",.97,1.0),"liro":("p","cadu",.88,1.0),"apu":("p","jeff",1.03,1.0),"china":("k","pm_alex",1.13,1.08),"ceo":("k","pm_alex",.95,1.0),"positanga":("p","cadu",1.07,.98),"wilson":("k","pm_santa",.86,.92),"soldado":("p","faber",.84,1.12),"facefinho":("p","jeff",1.38,.86),"facefao":("p","faber",.68,.95),"facef":("p","faber",.58,.92),"elias":("k","pm_santa",1.0,.96)}
from piper import PiperVoice,SynthesisConfig
from kokoro_onnx import Kokoro
pv={}; ko=None
def bp(x,a,b,o=2): return sosfilt(butter(o,[a,b],"band",fs=SR,output="sos"),x)
def fala(q,t):
    global ko; m,v,k,vel=V[q]
    if m=="p":
        if v not in pv: pv[v]=PiperVoice.load(f"{D}/modelos/pt_BR-{v}-medium.onnx")
        c=list(pv[v].synthesize(t,SynthesisConfig(length_scale=k/vel,noise_scale=.75,noise_w_scale=.9))); x=np.concatenate([a.audio_float_array for a in c]); r=c[0].sample_rate
    else:
        ko=ko or Kokoro(D+"/modelos/kokoro-v1.0.int8.onnx",D+"/modelos/voices-v1.0.bin"); x,r=ko.create(t,voice=v,speed=vel/k,lang="pt-br")
    n=int(round(len(x)*SR/(r*k))); x=np.interp(np.linspace(0,len(x)-1,n),np.arange(len(x)),x) # muda tom e timbre juntos
    a=np.abs(x)>.012*max(abs(x).max(),1e-6); i=np.flatnonzero(a); x=x[max(0,i[0]-700):i[-1]+2600]
    if q=="wilson": # rouquidão de fumante
        e=np.abs(sosfilt(butter(2,18,"low",fs=SR,output="sos"),np.abs(x))); x=x*(1+.22*np.sign(np.sin(2*np.pi*np.cumsum(38+9*R.standard_normal(len(x)))/SR)))+bp(R.standard_normal(len(x)),900,4200)*e*.55
    if q=="facefinho": x=x*(1+.15*np.sin(2*np.pi*31*np.arange(len(x))/SR))+.22*np.roll(x,260)
    if q in("facefao","facef"): x=np.tanh(x/abs(x).max()*1.8); y=np.concatenate([x,np.zeros(SR//2)]); x=y+sum(.25*.55**j*np.roll(y,int(SR*.047*(j+1))) for j in range(6))
    if q not in("facefao","facefinho","facef"): x=sosfilt(butter(2,85,"high",fs=SR,output="sos"),x); p=np.abs(x).max(); x=np.tanh(x/p*1.8)
    f=int(.012*SR); x[:f]*=np.linspace(0,1,f); x[-f:]*=np.linspace(1,0,f); return x/np.abs(x).max()*.9
os.makedirs(S,exist_ok=True)
for i in so: q,t=F[i][:2]; x=fala(q,t); sf.write(f"{S}/{i}.ogg",x.astype(np.float32),SR,format="OGG",subtype="VORBIS"); print(i,q,round(len(x)/SR,2))
