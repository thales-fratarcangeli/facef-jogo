"""Facef: um livro-mascote possuído. Peças: 0 pelo azul 1 membros pretos 2 osso 3 páginas 4 olhos 5 luvas 6 boca/língua 7 sobrancelhas"""
import sys, numpy as np, pathlib, struct, json
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.interpolate import CubicSpline
OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"; MINI="mini" in sys.argv; H=.0135 if MINI else .0078
lo=np.array([-.72,-.03,-.30]); hi=np.array([.72,2.16,.44]); ex=[np.arange(a,b,H,dtype=np.float32) for a,b in zip(lo,hi)]; X,Y,Z=np.meshgrid(*ex,indexing="ij"); R=np.random.default_rng(7)
O=[("quadril",-1,(0,.98,0)),("coluna",0,(0,1.10,-.01)),("peito",1,(0,1.30,-.03)),("pescoco",2,(0,1.50,-.01)),("cabeca",3,(0,1.62,.0)),
 ("braco_e",2,(.27,1.46,-.02)),("antebraco_e",5,(.39,1.17,-.03)),("mao_e",6,(.47,.86,.02)),("braco_d",2,(-.27,1.46,-.02)),("antebraco_d",8,(-.39,1.17,-.03)),("mao_d",9,(-.47,.86,.02)),
 ("coxa_e",0,(.10,.95,0)),("canela_e",11,(.125,.52,.02)),("pe_e",12,(.135,.09,-.02)),("coxa_d",0,(-.10,.95,0)),("canela_d",14,(-.125,.52,.02)),("pe_d",15,(-.135,.09,-.02))]
N={o[0]:i for i,o in enumerate(O)}; P={}; B={}
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def add(p,d,k,o=None):
    d=d.astype(np.float32); P[p]=d if p not in P else smin(P[p],d,k)
    if o: B[o]=d if o not in B else np.minimum(B[o],d)
def caps(p,a,b,ra,rb,k=.02,e=(1,1,1),o=None):
    a=np.array(a,float);b=np.array(b,float);e=np.array(e,float);ba=(b-a)/e;q=[(v-a[i])/e[i] for i,v in enumerate((X,Y,Z))];t=np.clip((q[0]*ba[0]+q[1]*ba[1]+q[2]*ba[2])/max(float(ba@ba),1e-9),0,1)
    add(p,(np.sqrt(sum((q[i]-t*ba[i])**2 for i in range(3)))-(ra+(rb-ra)*t))*min(e),k,o)
def caixa(m,t,r):
    q=[np.abs(v-m[i])-t[i]+r for i,v in enumerate((X-torto,Y,Z-curva))]; return np.sqrt(sum(np.maximum(v,0)**2 for v in q))+np.minimum(np.maximum(np.maximum(q[0],q[1]),q[2]),0)-r
# corpo de livro, magro, torto e curvado para a frente
torto=.035*np.sin((Y-1.0)*3.1); curva=.10*np.clip((Y-1.25)/.6,0,1)**2-.02; cint=.045*np.exp(-((Y-1.16)/.13)**2)
capa=np.minimum(caixa((0,1.43,.105),(.275,.50,.050),.045),caixa((0,1.43,-.105),(.275,.50,.050),.045)); lomb=caixa((.235,1.43,0),(.052,.50,.140),.05); capa=smin(capa,lomb,.05)+cint
capa=np.maximum(capa,-(np.sqrt((Y-1.115)**2+(np.abs(Z)-.17)**2)-.022))            # vinco da capa
add(0,capa,.03)
folha=np.abs(((Z-curva)*62)%1-.5); rasg=.035*np.abs(np.sin(Y*41+np.floor((Z-curva)*62)*2.4))*np.abs(np.sin(Y*13+np.floor((Z-curva)*62)*5.1))
pag=caixa((-.02,1.43,0),(.262,.462,.068),.006)-rasg*np.clip((-.15-X)/.08,0,1)+folha*.006+cint; add(3,pag,.004)
yb=1.345+2.0*(X-torto)**2                                                           # sorriso rasgado, curvado para cima
zf=.155+curva; boca=np.maximum(np.sqrt(((X-torto)/.215)**2+((Y-yb)/.082)**2)*.08-.08,np.abs(Z-zf)-.075); P[0]=np.maximum(P[0],-boca); P[3]=np.maximum(P[3],-boca)
fundo=np.maximum(np.sqrt(((X-torto)/.222)**2+((Y-yb)/.090)**2)*.08-.08,np.abs(Z-(zf-.082))-.012); add(6,fundo,.005)
def frente(x,y): return .155+.10*np.clip((y-1.25)/.6,0,1)**2-.02
def tx(y): return .035*np.sin((y-1.0)*3.1)
for i,x in enumerate(np.linspace(-.185,.185,12)):                                    # presas irregulares
    c=np.sqrt(max(0,1-(x/.215)**2)); y=1.345+2*x*x; z=frente(x,y)-.012; L=.052+.040*((i*7)%5)/4; u=x+tx(y)
    caps(2,(u,y+.082*c,z),(u+.004,y+.082*c-L*c-.012,z+.012),.0125,.0015,.002); caps(2,(u+.014,y-.082*c,z),(u+.012,y-.082*c+L*c*.8+.010,z+.010),.0115,.0015,.002)
L=[(.02,1.31,.10),(.03,1.275,.185),(.045,1.20,.215),(.030,1.11,.205),(.055,1.04,.225)]
for i,(a,b) in enumerate(zip(L,L[1:])): caps(6,a,b,.040-.007*i,.034-.007*i,.02,(1,1,.5))
for s,r in ((1,.092),(-1,.104)):                                                     # olhos esbugalhados e desiguais
    caps(4,(.088*s+tx(1.67),1.665,frente(0,1.67)+.006),(.088*s+tx(1.69),1.70,frente(0,1.70)+.002),r,r,.004,(.92,1.12,.62))
    x=lambda q:(q*s+tx(1.79)); z=frente(0,1.78)+.050
    for a,b in (((.018,1.752),(.075,1.790)),((.075,1.790),(.150,1.850)),((.150,1.850),(.205,1.872))): caps(7,(x(a[0]),a[1],z),(x(b[0]),b[1],z-.012),.027,.021,.02,(1,1,.8))
    h=CubicSpline(np.linspace(0,1,5),np.array([(.175,1.90,.05),(.235,1.985,.045),(.265,2.06,.075),(.240,2.125,.125),(.190,2.145,.165)]))(np.linspace(0,1,15)); h[:,0]*=s
    for i,(a,b) in enumerate(zip(h,h[1:])): caps(2,a,b,.040*(1-i/15)**.8+.004,.040*(1-(i+1)/15)**.8+.004,.006)
    e="_e" if s>0 else "_d"; m=lambda x,y,z:(x*s,y,z)                                   # braços finos demais, luvas com garras
    caps(1,m(.255,1.465,-.02),m(.39,1.17,-.03),.043,.029,.03,o="braco"+e); caps(1,m(.39,1.17,-.03),m(.465,.90,.015),.033,.022,.03,o="antebraco"+e); caps(1,m(.39,1.175,-.055),m(.395,1.15,-.05),.022,.018,.02,o="antebraco"+e)
    caps(5,m(.462,.905,.012),m(.468,.875,.018),.046,.042,.008,o="mao"+e); caps(5,m(.472,.85,.022),m(.486,.775,.036),.040,.046,.02,(.65,1,1.15),o="mao"+e)
    for f in range(4):
        z=-.012+f*.032; k=[m(.490,.765,z),m(.512,.690,z+.012),m(.498,.620,z+.030)]; caps(5,k[0],k[1],.0175,.0150,.010,o="mao"+e); caps(5,k[1],k[2],.0155,.0120,.006,o="mao"+e); caps(2,k[2],m(.462,.535-.012*(f%2),z+.056),.0115,.0015,.002,o="mao"+e)
    caps(5,m(.474,.835,.060),m(.452,.765,.108),.019,.014,.014,o="mao"+e); caps(2,m(.452,.765,.108),m(.432,.700,.128),.011,.0015,.002,o="mao"+e)
    caps(1,m(.10,.98,0),m(.125,.53,.02),.062,.040,.03,o="coxa"+e); caps(1,m(.125,.53,.02),m(.135,.12,-.02),.042,.027,.03,o="canela"+e); caps(1,m(.125,.53,.035),m(.125,.50,.035),.040,.036,.02,o="canela"+e)
    caps(5,m(.135,.075,-.045),m(.150,.058,.12),.056,.062,.03,o="pe"+e); caps(5,m(.135,.135,-.02),m(.135,.125,-.02),.043,.043,.01,o="pe"+e)
    for x in (-.034,.0,.034): caps(2,m(.150+x,.050,.165),m(.153+x*1.25,.018,.245),.015,.002,.002,o="pe"+e)
caps(1,(-.06,1.0,0),(.06,1.0,0),.072,.072,.04,o="quadril")
ru=lambda q:(lambda g:g/g.std())(gaussian_filter(R.standard_normal(X.shape).astype(np.float32),q))
pl=ru((1.0,2.4,1.0)); pg=ru(7); P[0]=P[0]-pl*.0042-pg*.0035; P[7]=P[7]-pl*.003; P[5]=P[5]-pg*.0022; P[1]=P[1]-pg*.0018
ids=sorted(P); F=np.stack([P[i] for i in ids]); tot=F.min(0); v,f,n,_=marching_cubes(tot,0,spacing=(H,)*3); ix=v.T/H; v=v+lo; n=-n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
lab=np.array(ids)[np.stack([map_coordinates(q,ix,order=1) for q in F]).argmin(0)]
D=np.stack([map_coordinates(B[o[0]],ix,order=1) if o[0] in B else np.full(len(v),9.) for o in O],1); w=np.exp(-(D-D.min(1,keepdims=True))/.016)
for o,i in N.items():
    if o.endswith("_e"): w[v[:,0]<0,i]=0
    if o.endswith("_d"): w[v[:,0]>0,i]=0
# o livro inteiro dobra suavemente entre coluna, peito, pescoço e cabeça
corpo=np.isin(lab,(0,3,4,6,7))|((lab==2)&(D.min(1)>.03)); nos=[("quadril",.93),("coluna",1.06),("peito",1.30),("pescoco",1.50),("cabeca",1.64)]; y=v[corpo,1]; wc=np.zeros((corpo.sum(),len(O)))
for i,(o,c) in enumerate(nos): a=nos[i-1][1] if i else c-1; b=nos[i+1][1] if i<4 else c+9; wc[:,N[o]]=np.clip(np.where(y<c,(y-a)/(c-a) if i else 1,(b-y)/(b-c) if i<4 else 1),0,1)
w[corpo]=wc; tp=np.argsort(-w,1)[:,:4]; tw=np.take_along_axis(w,tp,1); tw/=np.maximum(tw.sum(1,keepdims=True),1e-9)
with open(OUT/("mini.bin" if MINI else "criatura.bin"),"wb") as a:
    a.write(struct.pack("<II",len(v),len(f)))
    for arr,q in ((v,"<f4"),(n,"<f4"),(lab.astype(np.float32)+10,"<f4"),(tp,"<i4"),(tw,"<f4"),(f,"<i4")): a.write(arr.astype(q).tobytes())
json.dump([[o[0],o[1],list(o[2])] for o in O],open(OUT/"criatura_ossos.json","w")); print("facef",len(v),len(f))
