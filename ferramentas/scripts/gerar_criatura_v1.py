"""Esculpe o Facef, o demônio, com campos de distância e exporta malha com pesos de ossos."""
import numpy as np, pathlib, struct, json
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
OUT = pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"
import sys
MINI = "mini" in sys.argv   # versão leve para os minidemônios
H = 0.0135 if MINI else 0.0075
lo = np.array([-0.62,-0.03,-0.28]); hi = np.array([0.62,2.13,0.40])
eixos = [np.arange(lo[i],hi[i],H,dtype=np.float32) for i in range(3)]
X,Y,Z = np.meshgrid(*eixos,indexing="ij")
rng = np.random.default_rng(7)
# Frente = +Z. Ossos: nome, pai, posição da junta
OSSOS = [("quadril",-1,(0,.98,0)),("coluna",0,(0,1.10,-.01)),("peito",1,(0,1.30,-.03)),("pescoco",2,(0,1.53,-.01)),("cabeca",3,(0,1.62,.04)),
 ("braco_e",2,(.19,1.46,-.03)),("antebraco_e",5,(.29,1.17,-.03)),("mao_e",6,(.37,.86,.02)),
 ("braco_d",2,(-.19,1.46,-.03)),("antebraco_d",8,(-.29,1.17,-.03)),("mao_d",9,(-.37,.86,.02)),
 ("coxa_e",0,(.10,.95,0)),("canela_e",11,(.125,.52,.02)),("pe_e",12,(.135,.09,-.02)),
 ("coxa_d",0,(-.10,.95,0)),("canela_d",14,(-.125,.52,.02)),("pe_d",15,(-.135,.09,-.02))]
N = {o[0]:i for i,o in enumerate(OSSOS)}
campo = {}
def smin(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
chifre = [None]
def caps(osso,a,b,ra,rb,k=.025,esc=(1,1,1),osso_duro=False):
    a=np.array(a,np.float32); b=np.array(b,np.float32); e=np.array(esc,np.float32)
    ba=(b-a)/e; px,py,pz=[(q-a[i])/e[i] for i,q in enumerate((X,Y,Z))]
    t=np.clip((px*ba[0]+py*ba[1]+pz*ba[2])/max(float(ba@ba),1e-9),0,1)
    d=(np.sqrt((px-t*ba[0])**2+(py-t*ba[1])**2+(pz-t*ba[2])**2)-(ra+(rb-ra)*t))*min(esc)
    if osso_duro: chifre[0]=d if chifre[0] is None else np.minimum(chifre[0],d)
    campo[osso]=d if osso not in campo else smin(campo[osso],d,k)
# tronco emagrecido
caps("quadril",(-.075,.97,0),(.075,.97,0),.095,.095,esc=(1,1,.85))
caps("coluna",(0,1.02,0),(0,1.22,-.02),.092,.10,esc=(1.12,1,.8))
caps("peito",(0,1.24,-.03),(0,1.41,-.035),.118,.128,esc=(1.22,1,.85))
caps("peito",(-.17,1.46,-.035),(.17,1.46,-.035),.052,.052,.05)
for s in (1,-1):
    caps("peito",(.02*s,1.475,.055),(.17*s,1.485,.0),.013,.015,.018)      # clavícula
    caps("peito",(.09*s,1.42,-.11),(.10*s,1.29,-.12),.03,.012,.03)         # escápula
    for i in range(6):                                                     # costelas
        y=1.40-i*.031; r=.137-.005*abs(i-1)
        pts=[(s*r*np.sin(t)*1.06,y-.035*np.sin(t*.9),-.03+r*.80*np.cos(t)) for t in np.linspace(.22,2.3,7)]
        for p,q in zip(pts,pts[1:]): caps("peito",p,q,.0075,.0075,.012)
    b="_e" if s>0 else "_d"
    caps("braco"+b,(.19*s,1.46,-.03),(.29*s,1.17,-.03),.047,.031)
    caps("braco"+b,(.225*s,1.36,-.01),(.265*s,1.25,-.008),.028,.022)
    caps("antebraco"+b,(.29*s,1.17,-.03),(.37*s,.87,.02),.033,.021)
    caps("antebraco"+b,(.29*s,1.175,-.05),(.30*s,1.13,-.045),.02,.014)
    caps("mao"+b,(.372*s,.86,.02),(.388*s,.79,.035),.026,.030,esc=(.6,1,1.15))
    for f in range(4):                                                     # dedos longos com garra
        z0=.005+f*.021; c=(.392*s,.775,z0+.004); m=(.405*s,.715,z0+.012+f*.002); q=(.392*s,.665-.008*(f%2),z0+.022); g=(.372*s,.625-.01*(f%2),z0+.032)
        caps("mao"+b,c,m,.0095,.0085,.008); caps("mao"+b,m,q,.0095,.007,.006); caps("mao"+b,q,g,.007,.0025,.004)
    caps("mao"+b,(.375*s,.83,.045),(.36*s,.765,.085),.012,.008,.012); caps("mao"+b,(.36*s,.765,.085),(.35*s,.725,.095),.008,.003,.006)
    caps("coxa"+b,(.095*s,.95,0),(.125*s,.53,.02),.083,.053)
    caps("canela"+b,(.125*s,.53,.025),(.125*s,.49,.025),.052,.048)
    caps("canela"+b,(.127*s,.47,.0),(.135*s,.10,-.02),.052,.034)
    caps("pe"+b,(.135*s,.075,-.035),(.145*s,.035,.12),.043,.030); caps("pe"+b,(.145*s,.035,.12),(.147*s,.028,.17),.030,.02)
for i in range(11): caps("peito" if i>4 else "coluna",(0,1.04+i*.041,-.105-.03*np.sin(i/10*np.pi)),(0,1.05+i*.041,-.107-.03*np.sin(i/10*np.pi)),.013,.013,.02)
caps("pescoco",(0,1.49,-.03),(0,1.63,.015),.047,.043)
for s in (1,-1): caps("pescoco",(.012*s,1.49,.045),(.045*s,1.63,.01),.009,.010,.012)
caps("cabeca",(0,1.735,.005),(0,1.715,.045),.092,.083,esc=(.86,1.1,1)); caps("cabeca",(0,1.655,.055),(0,1.645,.085),.05,.04)
# --- traços demoníacos ---
for s in (1,-1):
    caps("cabeca",(.012*s,1.735,.112),(.066*s,1.762,.088),.017,.015,.015)                 # testa franzida
    caps("cabeca",(.060*s,1.690,.080),(.074*s,1.655,.040),.020,.016,.02)                  # maçãs do rosto
    h=[(.052*s,1.785,.045),(.105*s,1.850,.040),(.160*s,1.915,.000),(.182*s,1.985,-.045),(.165*s,2.050,-.060),(.130*s,2.095,-.040)]
    from scipy.interpolate import CubicSpline
    h=CubicSpline(np.linspace(0,1,len(h)),np.array(h))(np.linspace(0,1,16)); [caps("cabeca",p,q,.034*(1-i/16)**.8+.003,.034*(1-(i+1)/16)**.8+.003,.008,osso_duro=True) for i,(p,q) in enumerate(zip(h,h[1:]))]
    caps("cabeca",(.085*s,1.70,.0),(.150*s,1.745,-.045),.016,.004,.012)                   # orelhas
    for i,x in enumerate((.013,.030,.044)):                                               # presas
        z=.142-.012*i; L=(.026,.040,.022)[i]
        caps("cabeca",(x*s,1.672,z),(x*s,1.672-L,z+.004),.0062,.002,.002,osso_duro=True)
        caps("cabeca",(x*s*.92,1.606,z-.006),(x*s*.92,1.606+L*.72,z),.0058,.002,.002,osso_duro=True)
    for i in range(3): caps("peito",((.13+.035*i)*s,1.50-.012*i,-.05),((.155+.05*i)*s,1.575-.02*i,-.09),.018,.007,.012,osso_duro=True)
    caps("peito",(.075*s,1.375,.060),(.115*s,1.40,.045),.050,.045,.03)                    # peitoral
    b="_e" if s>0 else "_d"
    caps("braco"+b,(.20*s,1.45,-.03),(.235*s,1.36,-.03),.062,.050,.03); caps("antebraco"+b,(.30*s,1.14,-.03),(.33*s,1.03,-.015),.043,.034,.02)
    caps("antebraco"+b,(.295*s,1.17,-.06),(.300*s,1.19,-.135),.016,.003,.01,osso_duro=True)
    for f in range(4): z0=.005+f*.021; caps("mao"+b,(.380*s,.645,z0+.026),(.345*s,.575,z0+.052),.0088,.0015,.003,osso_duro=True)
caps("cabeca",(0,1.690,.080),(0,1.668,.128),.048,.036,.02,esc=(1.15,1,1))                 # focinho
caps("cabeca",(0,1.625,.055),(0,1.590,.112),.046,.034,.015,esc=(1.1,.8,1))                # mandíbula aberta
campo["cabeca"]=np.maximum(campo["cabeca"],-(np.sqrt((X/.048)**2+((Y-1.640)/.017)**2+((Z-.125)/.055)**2)-1)*.017)  # boca
for s in (1,-1): campo["cabeca"]=np.maximum(campo["cabeca"],-(np.sqrt(((X-.036*s)/.020)**2+((Y-1.722)/.011)**2+((Z-.108)/.03)**2)-1)*.011)
for s in (1,-1):
    for i,x in enumerate((.013,.030,.044)):
        z=.142-.012*i; L=(.026,.040,.022)[i]
        caps("cabeca",(x*s,1.672,z),(x*s,1.672-L,z+.004),.0062,.002,.002,osso_duro=True); caps("cabeca",(x*s*.92,1.606,z-.006),(x*s*.92,1.606+L*.72,z),.0058,.002,.002,osso_duro=True)
for i in range(9): y=1.10+i*.047; caps("peito" if i>4 else "coluna",(0,y,-.13),(0,y+.035,-.205-.02*np.sin(i/8*np.pi)),.015,.006,.01,osso_duro=True)
total=None
for d in campo.values(): total=d.copy() if total is None else smin(total,d,.028)
def ruido(sig,amp):
    r=gaussian_filter(rng.standard_normal(X.shape).astype(np.float32),sig); return r/r.std()*amp
rasgo=.70+.10*np.sin(X*47)+.06*np.sin(X*131+Z*60)
pano=np.clip((1.0-Y)/.02,0,1)*np.clip((Y-rasgo)/.02,0,1)*(np.abs(X)<.27)
dobra=np.sin(Y*75+np.sin(X*28)*2.2+np.sin(Z*33)*1.8)*.0035
total=total+ruido(2.2,.0011)+ruido(6,.0028)-pano*(.011+dobra)
v,f,n,_=marching_cubes(total,0,spacing=(H,)*3); 
v=v+lo; idx=(v-lo).T/H
nm=np.linalg.norm(n,axis=1,keepdims=True); n=n/np.maximum(nm,1e-9)
D=np.stack([map_coordinates(campo[o[0]],idx,order=1) if o[0] in campo else np.full(len(v),9.) for o in OSSOS],1)
w=np.exp(-(D-D.min(1,keepdims=True))/.016)
# impede que pernas ou mãos opostas/vizinhas se misturem
lado=v[:,0]
for o,i in N.items():
    if o.endswith("_e"): w[lado<-.01,i]=0
    if o.endswith("_d"): w[lado>.01,i]=0
    if o.startswith("mao"): w[v[:,1]>.93,i]=0
    if o in ("pescoco","peito","coluna") or o.startswith("braco"): w[v[:,1]>1.70,i]=0
    if o.startswith(("coxa","canela","pe","quadril")): w[np.abs(lado)>.27,i]=0
    if o.startswith(("mao","antebraco")): w[np.abs(lado)<.24,i]=0
top=np.argsort(-w,1)[:,:4]; tw=np.take_along_axis(w,top,1); tw/=np.maximum(tw.sum(1,keepdims=True),1e-9)
g=np.stack([map_coordinates(pano,idx,order=1)],1); duro=map_coordinates(chifre[0],idx,order=1)<.009; g=(g>.5).astype(np.float32); g[duro]=2.0
# teste de orientação das faces (normal geométrica x gradiente)
fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]]); s=np.mean(np.sum(fn*n[f[:,0]],1)>0); print("coerencia",s)
if s<.5: n=-n
cent=(v-np.array([0,v[:,1].mean(),0])); print("normal para fora:",np.mean(np.sum(n*cent*[1,0,1],1)>0))
OUT.mkdir(parents=True,exist_ok=True)
with open(OUT/("mini.bin" if MINI else "criatura.bin"),"wb") as a:
    a.write(struct.pack("<II",len(v),len(f)))
    for arr,t in ((v,"<f4"),(n,"<f4"),(g,"<f4"),(top,"<i4"),(tw,"<f4"),(f,"<i4")): a.write(arr.astype(t).tobytes())
json.dump([[o[0],o[1],list(o[2])] for o in OSSOS],open(OUT/"criatura_ossos.json","w"))
print("vertices",len(v),"faces",len(f))
