# Pinta as texturas de cada personagem: python -I texturas.py <projeto> [ids]
import sys,json,pathlib,numpy as np
from PIL import Image,ImageFilter
from concurrent.futures import ThreadPoolExecutor
AQ=pathlib.Path(__file__).resolve().parent; DEST=pathlib.Path(sys.argv[1])/"assets/gente"; DEST.mkdir(exist_ok=True)
rng=np.random.default_rng(4)
# tinta: (cor, contraste) = troca a cor mantendo os vincos do tecido; mult: multiplica; camo
TOM={
"talao":{"jaqueta":dict(tinta=(.034,.030,.028),rug=.42,couro=1),"jeans":dict(mult=(.80,.86,1.0)),"bota":dict(tinta=(.07,.045,.03),rug=.5),"cabelo":dict(mult=(.8,.62,.5)),"bone":dict(liso=(.42,.022,.026)),"pele":dict(mult=(.93,.88,.84)),"olho":"brown_eye"},
"liro":{"farda":dict(camo=1),"calca":dict(camo=1),"bota":dict(tinta=(.055,.048,.040),rug=.6),"capacete":dict(tinta=(.13,.14,.085),rug=.75),"colete":dict(pano=(.105,.112,.070)),"bolsos":dict(pano=(.120,.126,.080)),"pele":dict(mult=(.72,.76,.82)),"olho":"brown_eye"},
"apu":{"camisa":dict(tinta=(.56,.018,.020)),"shorts":dict(tinta=(.040,.075,.21)),"tenis":{}, "cabelo":dict(mult=(.35,.33,.33)),"bone":dict(liso=(.030,.060,.19)),"pele":dict(mult=(1.35,1.30,1.22)),"olho":"brown_eye"},
"china":{"cordao":dict(pano=(.75,.74,.70)),"cordao2":dict(pano=(.75,.74,.70)),"moletom":dict(tinta=(.085,.085,.097)),"shorts":dict(tinta=(.80,.55,.035)),"tenis":{}, "cabelo":dict(tinta=(.018,.016,.018)),"pele":dict(mult=(.98,.94,.91)),"olho":"brown_eye"},
"ceo":{"terno":dict(terno=1),"sapato":dict(mult=(.5,.5,.5),rug=.22),"cabelo":dict(mult=(.55,.45,.38)),"pele":dict(mult=(.95,.90,.87)),"olho":"blue_eye"},
"positanga":{"camisa":dict(tinta=(.86,.60,.030)),"shorts":dict(tinta=(.030,.085,.40)),"joelheira":dict(pano=(.030,.030,.034)),"meiao":dict(pano=(.80,.80,.78)),"tenis":{}, "cabelo":dict(mult=(.75,.55,.40)),"faixa":dict(pano=(.030,.16,.50)),"pele":dict(mult=(.95,.88,.83)),"olho":"green_eye"},
"wilson":{"camisa":dict(tinta=(.22,.34,.50)),"calca":dict(tinta=(.055,.060,.085)),"sapato":dict(mult=(.6,.6,.6),rug=.35),"cabelo":dict(mult=(.55,.52,.50)),"bigode":dict(mult=(.55,.50,.46)),"bone":dict(tinta=(.060,.072,.115)),"pele":dict(mult=(.95,.83,.77)),"olho":"brown_eye"}}
TOM["lula"]={"terno":dict(terno=1),"sapato":dict(mult=(.5,.5,.5),rug=.25),"cabelo":dict(tinta=(.52,.51,.49)),"bigode":dict(tinta=(1.2,1.18,1.12)),"sobrancelha":dict(tinta=(.7,.69,.66)),"pele":dict(mult=(1.0,.86,.80)),"olho":"brown_eye"}
for i,(pl,ca,cb) in enumerate([((.93,.88,.84),(.7,.75,.9),(.7,.55,.45)),((1.3,1.25,1.2),(.5,.5,.55),(.4,.4,.4)),((.75,.78,.82),(.8,.75,.7),(.5,.4,.35)),((.95,.9,.87),(.6,.62,.7),(.8,.8,.8))]):
    TOM["povo%d"%(i+1)]={"camisa":dict(tinta=(.52,.016,.018)),"calca":dict(mult=ca),"tenis":{},"cabelo":dict(mult=cb),"pele":dict(mult=pl),"olho":"brown_eye"}
s2l=lambda x:np.where(x<=.04045,x/12.92,((x+.055)/1.055)**2.4); l2s=lambda x:np.where(x<=.0031308,x*12.92,1.055*np.clip(x,0,1)**(1/2.4)-.055)
def nuvem(n,k,sem):
    r=np.random.default_rng(sem); a=np.zeros((n,n),np.float32); p=1.0
    for o in range(4):
        q=r.random((k<<o,k<<o),dtype=np.float32); im=Image.fromarray(np.pad(q,2,mode="wrap")); c=n/(k<<o); im=im.resize((int(n+4*c),)*2,3); f=int(2*c); a+=np.asarray(im)[f:f+n,f:f+n]*p; p*=.5
    return (a-a.mean())/a.std()
def camo(n):
    c=np.zeros((n,n,3),np.float32)+np.array([.155,.160,.088]); 
    for s,t,cor in((1,.35,(.070,.095,.048)),(2,.75,(.125,.082,.048)),(3,1.25,(.020,.022,.018))): c[nuvem(n,7,s)>t]=cor
    return c
def pano(n):
    y,x=np.mgrid[0:n,0:n]; return 1+.10*np.sin(x*math_tau/4)*np.sin(y*math_tau/4)+.07*nuvem(n,16,9)
math_tau=6.2831853
def fazer(id):
    inf=json.load(open(AQ/"saida"/(id+".json"))); mats={}
    for s in inf["sup"]:
        n=s["nome"]; t=TOM[id].get(n,{}); mt=s["mt"]; m={}
        if n=="olho": f=next(iter(AQ.glob("dados/eyes/materials/"+t+"*.png")),None) or pathlib.Path(mt["diffuseTexture"]); t={}
        else: f=pathlib.Path(mt["diffuseTexture"]) if "diffuseTexture" in mt else None
        lim=(1024 if n in("pele","camisa") else 512) if id.startswith("povo") else 2048 if n in("pele","terno","jaqueta","farda","camisa","moletom") else 1024
        if f and f.exists():
            im=Image.open(f).convert("RGBA"); im.thumbnail((lim,lim),Image.LANCZOS); a=np.asarray(im).astype(np.float32)/255; al=a[...,3]; c=s2l(a[...,:3])
        else: al=np.ones((512,512),np.float32); c=np.ones((512,512,3),np.float32)*.5
        L=c@np.array([.2126,.7152,.0722]); h=c.shape[0]
        def vinco(forca=1.0):
            md=np.median(L[al>.5]) if (al>.5).any() else .5; return np.clip((L+.01)/(md+.01),.25,2.2)**(.75*forca)
        if "tinta" in t: c=vinco()[...,None]*np.array(t["tinta"])
        if "liso" in t: # boné: pano liso com trama, sem nenhum texto
            q=pano(1024); c=q[...,None]*np.array(t["liso"]); al=np.ones(q.shape)
        if "pano" in t: q=pano(512); c=q[...,None]*np.array(t["pano"]); al=np.ones(q.shape)
        if "camo" in t: k=camo(1024); k=np.asarray(k)[np.arange(h)%1024][:,np.arange(c.shape[1])%1024]; c=k*np.clip(vinco(),.45,1.5)[...,None]
        if "terno" in t:
            sat=c.max(-1)-c.min(-1); verm=(c[...,0]>c[...,2]*1.6)&(sat>.03); claro=L>.35; k=np.array([.020,.020,.024])*vinco()[...,None]; c=np.where(verm[...,None],c*np.array([.55,.25,.30]),np.where(claro[...,None],c,k))
        if "mult" in t: c=c*np.array(t["mult"])
        if n in("sobrancelha","bigode","cilio"): al=np.clip(al*(2.2 if n!="cilio" else 1.8),0,1); c=c*.45
        rgb=(l2s(np.clip(c,0,1))*255).astype(np.uint8); tem=(al<.9).mean()>.02 and n in("cabelo","sobrancelha","cilio","bigode")
        if tem:
            o=Image.fromarray(np.dstack([rgb,(al*255).astype(np.uint8)]),"RGBA"); arq=f"{id}_{n}.png"; o.save(DEST/arq)
        else: arq=f"{id}_{n}.jpg"; Image.fromarray(rgb).save(DEST/arq,quality=91)
        m=dict(volei=int(id=="positanga" and n in("camisa","shorts")),cor=arq,alfa=int(tem),rug=t.get("rug",{"pele":.52,"olho":.08,"dente":.25,"cabelo":.5,"bigode":.6,"sobrancelha":.7}.get(n,.88)),couro=t.get("couro",0),pele=int(n=="pele"),olho=int(n=="olho"),estrela=int((id=="apu" or id.startswith("povo")) and n=="camisa"))
        nm=mt.get("normalmapTexture")
        if nm and pathlib.Path(nm).exists() and "liso" not in t: q=Image.open(nm).convert("RGB"); q.thumbnail((1024,1024),Image.LANCZOS); m["normal"]=f"{id}_{n}_n.png"; q.save(DEST/m["normal"])
        mats[n]=m
    json.dump(dict(boca=inf["boca"],ossos=inf["ossos"],mats=mats),open(DEST/(id+".json"),"w")); return id
ids=sys.argv[2:] or list(TOM)
with ThreadPoolExecutor(4) as e: print(list(e.map(fazer,ids)))
