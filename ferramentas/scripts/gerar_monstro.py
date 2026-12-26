"""China possuído: Facef o infecta e ele vira um brutamontes de 4 braços. Peças: 0 gosma preta 2 dentes, garras e chifres 3 short rasgado 4 olhos 6 boca/língua"""
import sys, numpy as np, pathlib, struct, json
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.interpolate import CubicSpline
OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"; H=.0115
lo=np.array([-1.42,-.03,-.52]); hi=np.array([1.42,2.52,.62]); ex=[np.arange(a,b,H,dtype=np.float32) for a,b in zip(lo,hi)]; X,Y,Z=np.meshgrid(*ex,indexing="ij"); R=np.random.default_rng(11)
O=[("quadril",-1,(0,1.0,0)),("coluna",0,(0,1.18,-.02)),("peito",1,(0,1.45,-.05)),("pescoco",2,(0,1.86,.02)),("cabeca",3,(0,1.98,.10)),
 ("braco_e",2,(.54,1.76,-.04)),("antebraco_e",5,(.95,1.48,-.06)),("mao_e",6,(1.16,1.08,.06)),("braco_d",2,(-.54,1.76,-.04)),("antebraco_d",8,(-.95,1.48,-.06)),("mao_d",9,(-1.16,1.08,.06)),
 ("coxa_e",0,(.18,.98,0)),("canela_e",11,(.27,.54,.05)),("pe_e",12,(.29,.12,-.03)),("coxa_d",0,(-.18,.98,0)),("canela_d",14,(-.27,.54,.05)),("pe_d",15,(-.29,.12,-.03)),
 ("braco2_e",2,(.40,1.40,.02)),("antebraco2_e",17,(.72,1.10,.08)),("mao2_e",18,(.80,.78,.34)),("braco2_d",2,(-.40,1.40,.02)),("antebraco2_d",20,(-.72,1.10,.08)),("mao2_d",21,(-.80,.78,.34))]
N={o[0]:i for i,o in enumerate(O)}; P={}; B={}
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def add(p,d,k,o=None):
    d=d.astype(np.float32); P[p]=d if p not in P else smin(P[p],d,k)
    if o: B[o]=d if o not in B else np.minimum(B[o],d)
def caps(p,a,b,ra,rb,k=.02,e=(1,1,1),o=None):
    a=np.array(a,float);b=np.array(b,float);e=np.array(e,float);ba=(b-a)/e;q=[(v-a[i])/e[i] for i,v in enumerate((X,Y,Z))];t=np.clip((q[0]*ba[0]+q[1]*ba[1]+q[2]*ba[2])/max(float(ba@ba),1e-9),0,1)
    add(p,(np.sqrt(sum((q[i]-t*ba[i])**2 for i in range(3)))-(ra+(rb-ra)*t))*min(e),k,o)

def bola(p,c,r,k=.05,o=None):
    q=np.sqrt(((X-c[0])/r[0])**2+((Y-c[1])/r[1])**2+((Z-c[2])/r[2])**2); add(p,(q-1)*min(r),k,o)
# tronco: V enorme, peitoral, abdome em gomos, trapézio
bola(0,(0,1.02,0),(.235,.17,.19),.08,"quadril"); bola(0,(0,1.24,.0),(.235,.20,.18),.09,"coluna"); bola(0,(0,1.60,-.03),(.47,.30,.28),.10,"peito"); bola(0,(0,1.76,-.13),(.44,.20,.19),.10,"peito")
for s in (1,-1):
    e="_e" if s>0 else "_d"; m=lambda x,y,z:(x*s,y,z)
    bola(0,m(.19,1.64,.17),(.215,.145,.12),.035,"peito"); bola(0,m(.33,1.42,-.06),(.15,.24,.17),.06,"peito")
    for k in range(4): bola(0,m(.075,1.44-.105*k,.175-.012*k),(.070,.050,.045),.022,"coluna" if k else "peito")
    for k in range(3): bola(0,m(.23+.02*(2-k),1.42-.085*k,.115),(.075,.030,.05),.025,"coluna" if k else "peito")
    caps(0,m(.10,1.96,.0),m(.45,1.82,-.06),.105,.13,.07,o="peito")
    # braços de cima: deltoide, bíceps, tríceps, antebraço grosso
    bola(0,m(.58,1.77,-.04),(.205,.195,.20),.06,"braco"+e); caps(0,m(.60,1.74,-.04),m(.95,1.48,-.06),.150,.108,.05,o="braco"+e); bola(0,m(.78,1.63,.045),(.150,.105,.10),.045,"braco"+e); bola(0,m(.77,1.58,-.13),(.155,.10,.095),.045,"braco"+e)
    caps(0,m(.95,1.48,-.06),m(1.16,1.08,.06),.125,.075,.05,o="antebraco"+e); bola(0,m(1.03,1.37,.0),(.125,.165,.12),.05,"antebraco"+e); bola(2,m(.965,1.475,-.185),(.028,.030,.075),.01,"antebraco"+e)
    # braços de baixo, nascendo das costelas
    bola(0,m(.42,1.39,.03),(.150,.135,.14),.06,"braco2"+e); caps(0,m(.42,1.38,.03),m(.72,1.10,.08),.108,.080,.05,o="braco2"+e); bola(0,m(.575,1.265,.115),(.105,.080,.070),.04,"braco2"+e)
    caps(0,m(.72,1.10,.08),m(.80,.78,.34),.092,.055,.05,o="antebraco2"+e); bola(0,m(.75,1.02,.15),(.090,.110,.095),.04,"antebraco2"+e)
    for mao,p,d,t in (("mao"+e,(1.17,1.05,.07),(.04,-.115,.03),1.0),("mao2"+e,(.805,.755,.365),(.01,-.075,.075),.80)):
        c=[p[i]+d[i]*.45 for i in range(3)]; bola(0,m(*c),(.082*t,.090*t,.078*t),.03,mao)
        for f in range(4):
            z=(-.060+f*.040)*t; a=(p[0]+d[0]+.004*f,p[1]+d[1]*.85,p[2]+d[2]+z); b=(a[0]+.022*t,a[1]-.080*t,a[2]+.018*t); g=(b[0]-.030*t,b[1]-.070*t,b[2]+.030*t); u=(g[0]-.060*t,g[1]-.085*t,g[2]+.040*t)
            caps(0,m(*a),m(*b),.031*t,.027*t,.014,o=mao); caps(0,m(*b),m(*g),.027*t,.022*t,.010,o=mao); caps(2,m(*g),m(*u),.020*t,.002,.004,o=mao)
        a=(p[0]-.045*t,p[1]-.03*t,p[2]+.075*t); b=(a[0]-.050*t,a[1]-.065*t,a[2]+.050*t); caps(0,m(*a),m(*b),.034*t,.027*t,.02,o=mao); caps(2,m(*b),m(b[0]-.030*t,b[1]-.075*t,b[2]+.030*t),.022*t,.002,.004,o=mao)
    # pernas
    caps(0,m(.18,.98,.0),m(.27,.54,.05),.185,.112,.06,o="coxa"+e); bola(0,m(.25,.78,.085),(.130,.20,.105),.05,"coxa"+e); caps(0,m(.27,.54,.05),m(.29,.14,-.03),.110,.066,.04,o="canela"+e); bola(0,m(.285,.40,-.055),(.095,.145,.095),.04,"canela"+e); bola(0,m(.27,.55,.115),(.070,.075,.05),.03,"canela"+e)
    caps(0,m(.29,.09,-.06),m(.32,.062,.16),.080,.078,.04,o="pe"+e)
    for x in (-.055,.0,.055): caps(0,m(.32+x,.052,.18),m(.325+x*1.2,.045,.25),.034,.028,.015,o="pe"+e); caps(2,m(.325+x*1.2,.048,.25),m(.33+x*1.35,.014,.34),.022,.002,.004,o="pe"+e)
    caps(3,m(.12,1.02,.0),m(.24,.66,.045),.235,.185,.03,o="coxa"+e)
    # olhos rasgados e chifres do Facef
    caps(4,m(.040,2.060,.293),m(.125,2.150,.205),.024,.044,.01,(1,1,.75),o="cabeca"); caps(4,m(.110,2.120,.232),m(.165,2.215,.120),.030,.004,.015,(1,1,.8),o="cabeca")
    h=CubicSpline(np.linspace(0,1,4),np.array([(.10,2.19,.05),(.20,2.31,.02),(.245,2.41,.07),(.205,2.48,.15)]))(np.linspace(0,1,12)); h[:,0]*=s
    for i,(a,b) in enumerate(zip(h,h[1:])): caps(2,a,b,.042*(1-i/12)**.8+.004,.042*(1-(i+1)/12)**.8+.004,.006,o="cabeca")
P[3]=np.maximum(P[3],P[0]-.022); P[3]=np.maximum(P[3],np.maximum(Y-1.13,.63+.045*np.sin(np.arctan2(Z,np.abs(X)-.25)*7)+.02*np.sin(X*90)-Y))     # short colado na perna, barra rasgada
# cabeça: crânio, mandíbula escancarada
caps(0,(0,1.84,-.02),(0,1.98,.06),.155,.145,.07,o="pescoco"); bola(0,(0,2.08,.11),(.165,.175,.200),.05,"cabeca"); bola(0,(0,1.905,.185),(.140,.085,.150),.04,"cabeca")
yb=1.945+1.6*X**2; boca=np.maximum(np.sqrt((X/.150)**2+((Y-yb)/.072)**2)*.07-.07,.10-Z); P[0]=np.maximum(P[0],-boca)
bola(6,(0,1.95,.150),(.145,.085,.105),.01,"cabeca")
for i,x in enumerate(np.linspace(-.130,.130,14)):
    c=np.sqrt(max(0,1-(x/.150)**2)); y=1.945+1.6*x*x; z=.305-3.6*x*x; L=.040+.036*((i*5)%4)/3
    caps(2,(x,y+.074*c,z),(x*.97,y+.070*c-L*c-.012,z+.012),.0115,.0015,.002,o="cabeca"); caps(2,(x+.008,y-.074*c,z-.006),(x*.97+.008,y-.070*c+L*c*.9+.010,z+.006),.0110,.0015,.002,o="cabeca")
L=[(.0,1.915,.20),(.012,1.895,.33),(.030,1.84,.41),(.018,1.745,.435),(.045,1.66,.425),(.030,1.59,.465)]
for i,(a,b) in enumerate(zip(L,L[1:])): caps(6,a,b,.036-.0055*i,.031-.0055*i,.02,(1.25,1,1),o="cabeca")
ru=lambda q:(lambda g:g/g.std())(gaussian_filter(R.standard_normal(X.shape).astype(np.float32),q))
fib=ru((1.2,5.0,1.2)); P[0]=P[0]-fib*.0032-ru(8)*.0030; P[3]=P[3]-ru(3)*.003
ids=sorted(P); F=np.stack([P[i] for i in ids]); tot=F.min(0); v,f,n,_=marching_cubes(tot,0,spacing=(H,)*3); ix=v.T/H; v=v+lo; n=-n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
lab=np.array(ids)[np.stack([map_coordinates(q,ix,order=1) for q in F]).argmin(0)]
D=np.stack([map_coordinates(B[o[0]],ix,order=1) if o[0] in B else np.full(len(v),9.) for o in O],1); w=np.exp(-(D-D.min(1,keepdims=True))/.024)
for o,i in N.items():
    if o.endswith("_e"): w[v[:,0]<0,i]=0
    if o.endswith("_d"): w[v[:,0]>0,i]=0
tp=np.argsort(-w,1)[:,:4]; tw=np.take_along_axis(w,tp,1); tw/=np.maximum(tw.sum(1,keepdims=True),1e-9)
with open(OUT/"monstro.bin","wb") as a:
    a.write(struct.pack("<II",len(v),len(f)))
    for arr,q in ((v,"<f4"),(n,"<f4"),(lab.astype(np.float32)+10,"<f4"),(tp,"<i4"),(tw,"<f4"),(f,"<i4")): a.write(arr.astype(q).tobytes())
json.dump([[o[0],o[1],list(o[2])] for o in O],open(OUT/"monstro_ossos.json","w")); print("monstro",len(v),len(f))
