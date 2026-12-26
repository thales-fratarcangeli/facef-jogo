"""Touro (alta), urso (baixa) e bode Anti-FACEF: mesma ossatura, proporções diferentes. Frente = +Z."""
import numpy as np, pathlib, struct, json
from multiprocessing import Pool
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.interpolate import CubicSpline
OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"; H=.0125
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def faz(n):
    B={"touro":dict(om=(.19,1.02,.46),qu=(.18,.98,-.60),pe=(0,1.12,.72),ca=(0,1.10,1.02)),"urso":dict(om=(.22,.90,.42),qu=(.21,.84,-.55),pe=(0,.98,.62),ca=(0,1.02,.88)),"bode":dict(om=(.13,.84,.36),qu=(.13,.84,-.46),pe=(0,.98,.48),ca=(0,1.30,.66))}[n]
    ox,oy,oz=B["om"]; qx,qy,qz=B["qu"]
    O=[("raiz",-1,(0,qy,qz+.15)),("dorso",0,(0,oy,0)),("pescoco",1,B["pe"]),("cabeca",2,B["ca"]),("rabo",0,(0,qy+.08,qz-.20))]
    for s,l in ((1,"_e"),(-1,"_d")):
        i=len(O); O+=[("f"+l,1,(ox*s,oy,oz)),("ff"+l,i,(ox*s,oy*.52,oz+.03)),("t"+l,0,(qx*s,qy,qz)),("tt"+l,i+2,(qx*s,qy*.52,qz-.09))]
    lo=np.array([-.62,-.03,-1.12]); hi=np.array([.62,1.98,1.52]); X,Y,Z=np.meshgrid(*[np.arange(a,b,H,dtype=np.float32) for a,b in zip(lo,hi)],indexing="ij"); C={}; du=[None]; na=[None]
    def c(o,a,b,ra,rb,k=.06,e=(1,1,1),t=0):
        a=np.array(a,float);b=np.array(b,float);e=np.array(e,float);ba=(b-a)/e;P=[(q-a[i])/e[i] for i,q in enumerate((X,Y,Z))]; u=np.clip((P[0]*ba[0]+P[1]*ba[1]+P[2]*ba[2])/max(float(ba@ba),1e-9),0,1)
        d=((np.sqrt(sum((P[i]-u*ba[i])**2 for i in range(3)))-(ra+(rb-ra)*u))*min(e)).astype(np.float32)
        if t==1: du[0]=d if du[0] is None else np.minimum(du[0],d)
        if t==2: na[0]=d if na[0] is None else np.minimum(na[0],d)
        C[o]=d if o not in C else smin(C[o],d,k)
    def curva(o,p,r,s):
        q=CubicSpline(np.linspace(0,1,len(p)),np.array(p))(np.linspace(0,1,18)); q[:,0]*=s; [c(o,a,b,r*(1-i/18)**.8+.007,r*(1-(i+1)/18)**.8+.007,.01,t=1) for i,(a,b) in enumerate(zip(q,q[1:]))]
    if n=="touro":
        c("raiz",(0,1.0,-.62),(0,1.0,-.1),.27,.27,e=(1,1.08,1)); c("dorso",(0,1.0,-.1),(0,1.06,.45),.29,.33,.1,(1,1.1,1)); c("dorso",(0,1.32,.30),(0,1.36,.52),.13,.15,.12); c("pescoco",(0,1.14,.55),(0,1.13,.92),.27,.17,.1,(.85,1.1,1)); c("pescoco",(0,.90,.62),(0,.86,.86),.09,.06,.1,(.6,1,1))
        c("cabeca",(0,1.14,1.0),(0,1.10,1.12),.145,.125,.06,(1.05,1,1)); c("cabeca",(0,1.05,1.14),(0,.94,1.30),.105,.085,.05); c("cabeca",(-.035,.93,1.345),(.035,.93,1.345),.055,.055,.03,t=2); c("cabeca",(-.10,1.225,1.04),(.10,1.225,1.04),.055,.055,.04)
        for s in (1,-1): curva("cabeca",[(.11,1.235,1.03),(.27,1.27,1.05),(.38,1.36,1.12),(.40,1.50,1.17),(.36,1.60,1.17)],.052,s); c("cabeca",(.14*s,1.17,.98),(.27*s,1.13,.94),.035,.022,.02,(1,.7,1)); c("dorso",(.20*s,.98,.44),(.20*s,.80,.46),.15,.10,.08); c("raiz",(.18*s,1.0,-.60),(.18*s,.76,-.60),.17,.11,.08)
        c("rabo",(0,1.12,-.86),(0,.62,-.98),.026,.020,.03); c("rabo",(0,.60,-.98),(0,.46,-.98),.045,.018,.03); R=(.088,.056,.050,.056)
    elif n=="urso":
        c("raiz",(0,.90,-.56),(0,.92,-.1),.33,.33); c("dorso",(0,.92,-.1),(0,.96,.38),.33,.33,.1); c("dorso",(0,1.20,.30),(0,1.18,.44),.17,.17,.12); c("pescoco",(0,1.0,.45),(0,1.02,.82),.27,.20,.1)
        c("cabeca",(0,1.05,.88),(0,1.05,.98),.185,.165,.06,(1.05,.95,1)); c("cabeca",(0,.99,1.08),(0,.965,1.22),.092,.076,.05); c("cabeca",(-.012,.995,1.30),(.012,.995,1.30),.032,.032,.015,t=2); c("cabeca",(0,.90,1.04),(0,.89,1.18),.055,.045,.02)
        for s in (1,-1): c("cabeca",(.135*s,1.20,.88),(.150*s,1.235,.87),.052,.050,.02,(1,1,.6)); c("dorso",(.22*s,.88,.42),(.23*s,.68,.42),.17,.13,.09); c("raiz",(.22*s,.84,-.56),(.22*s,.62,-.56),.20,.14,.09); [c("cabeca",(x*s,.945,1.245-.02*j),(x*s,.905,1.25-.02*j),.009,.003,.003,t=1) for j,x in enumerate((.036,.052))]
        c("rabo",(0,.98,-.88),(0,.94,-.94),.07,.05,.04); R=(.125,.105,.100,.105)
    else:
        c("raiz",(0,.86,-.48),(0,.87,-.05),.185,.185,e=(1,1.12,1)); c("dorso",(0,.87,-.05),(0,.90,.32),.19,.20,.1,(1,1.15,1)); c("pescoco",(0,.98,.38),(0,1.26,.60),.15,.095,.09,(.85,1,1)); c("cabeca",(0,1.32,.64),(0,1.29,.72),.095,.085,.05); c("cabeca",(0,1.27,.75),(0,1.17,.92),.068,.048,.04); c("cabeca",(-.012,1.165,.945),(.012,1.165,.945),.032,.032,.02,t=2)
        c("cabeca",(0,1.12,.84),(0,.90,.86),.040,.010,.03)
        for s in (1,-1): curva("cabeca",[(.045,1.385,.62),(.085,1.55,.54),(.16,1.66,.40),(.27,1.66,.27),(.36,1.56,.22),(.40,1.45,.26)],.044,s); c("cabeca",(.09*s,1.31,.62),(.20*s,1.28,.58),.026,.012,.02); c("dorso",(.13*s,.84,.35),(.13*s,.68,.36),.10,.07,.06); c("raiz",(.13*s,.86,-.46),(.13*s,.66,-.47),.12,.075,.06)
        c("rabo",(0,.98,-.66),(0,1.06,-.76),.035,.02,.03); R=(.058,.038,.034,.038)
    for s,l in ((1,"_e"),(-1,"_d")):
        for a,b,(jx,jy,jz),dz in (("f"+l,"ff"+l,B["om"],.03),("t"+l,"tt"+l,B["qu"],-.09)):
            m=(jx*s,jy*.52,jz+dz); p=(jx*s,.12,jz+(.0 if dz>0 else -.05)); c(a,(jx*s,jy*.85,jz),m,R[0]*1.25,R[1]*1.1,.04); c(b,m,p,R[1],R[2],.03)
            if n=="urso": c(b,(jx*s,.065,p[2]+.02),(jx*s,.055,p[2]+.14),.095,.080,.04); [c(b,((jx+x)*s,.055,p[2]+.20),((jx+x)*s,.022,p[2]+.265),.013,.004,.006,t=1) for x in (-.05,-.017,.017,.05)]
            else: c(b,(jx*s,.095,p[2]+.012),(jx*s,.035,p[2]+.028),R[3],R[3]*1.18,.01,t=1); C[b]=np.maximum(C[b],-Y+.0)
    r=np.random.default_rng(3); ru=lambda q: (lambda g: g/g.std())(gaussian_filter(r.standard_normal(X.shape).astype(np.float32),q))
    pelo=ru((1.1,2.6,2.2)); t=None
    for d in C.values(): t=d.copy() if t is None else smin(t,d,.035)
    liso=np.minimum(du[0] if du[0] is not None else 9,na[0])<.02
    t=t+np.where(liso,0,pelo*{"touro":.0016,"urso":.0068,"bode":.0055}[n]+ru(7)*.004)
    v,f,nn,_=marching_cubes(t,0,spacing=(H,)*3); ix=v.T/H; v=v+lo; nn=-nn/np.maximum(np.linalg.norm(nn,axis=1,keepdims=True),1e-9)
    D=np.stack([map_coordinates(C[o[0]],ix,order=1) if o[0] in C else np.full(len(v),9.) for o in O],1); w=np.exp(-(D-D.min(1,keepdims=True))/.03)
    for i,o in enumerate(O):
        if o[0].endswith("_e"): w[v[:,0]<0,i]=0
        if o[0].endswith("_d"): w[v[:,0]>0,i]=0
    tp=np.argsort(-w,1)[:,:4]; tw=np.take_along_axis(w,tp,1); tw/=np.maximum(tw.sum(1,keepdims=True),1e-9)
    g=np.zeros(len(v),np.float32); g[map_coordinates(du[0],ix,order=1)<.010]=1; g[map_coordinates(na[0],ix,order=1)<.008]=2
    with open(OUT/(n+".bin"),"wb") as a:
        a.write(struct.pack("<II",len(v),len(f)))
        for arr,q in ((v,"<f4"),(nn,"<f4"),(g,"<f4"),(tp,"<i4"),(tw,"<f4"),(f,"<i4")): a.write(arr.astype(q).tobytes())
    json.dump([[o[0],o[1],list(o[2])] for o in O],open(OUT/(n+"_ossos.json"),"w")); return n,len(f)
if __name__=="__main__":
    with Pool(3) as p: print(p.map(faz,("touro","urso","bode")))
