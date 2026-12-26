"""Armadura do reator: placas por cima do corpo, no mesmo esqueleto dos personagens. Peças: 0 vermelho 1 dourado 2 malha escura 3 luz"""
import numpy as np, struct, sys
from skimage.measure import marching_cubes
from scipy.ndimage import map_coordinates
from gerar_personagens import OSSOS, OUT, smin
H=.0056; lo=np.array([-.52,-.02,-.28]); hi=np.array([.52,1.90,.32]); X,Y,Z=np.meshgrid(*[np.arange(a,b,H,dtype=np.float32) for a,b in zip(lo,hi)],indexing="ij"); CORPO={}; BRACO={}; C=CORPO
def une(p,d): d=d.astype(np.float32); C[p]=d if p not in C else np.minimum(C[p],d)
def smax(a,b,k=.006): return -smin(-a,-b,k)
def tubo(a,b,ra,rb,e=(1,1,1),corta=True,ini=0.,fim=1.):
    """tronco de cone achatável; cortado reto nas pontas, como placa usinada"""
    a=np.array(a,float);b=np.array(b,float);e=np.array(e,float);ba=(b-a)/e;P=[(q-a[i])/e[i] for i,q in enumerate((X,Y,Z))];L=np.sqrt(ba@ba)
    s=(P[0]*ba[0]+P[1]*ba[1]+P[2]*ba[2])/(L*L); t=np.clip(s,0,1); d=(np.sqrt(sum((P[i]-t*ba[i])**2 for i in range(3)))-(ra+(rb-ra)*t))*min(e)
    return smax(d,np.maximum(ini-s,s-fim)*L*min(e)) if corta else d
def bola(c,r): q=np.sqrt(((X-c[0])/r[0])**2+((Y-c[1])/r[1])**2+((Z-c[2])/r[2])**2); return (q-1)*min(r)
def caixa(m,t,r=.008,giro=0.):
    x,y=X-m[0],Y-m[1]; c,s=np.cos(giro),np.sin(giro); q=[np.abs(v)-t[i]+r for i,v in enumerate((x*c+y*s,-x*s+y*c,Z-m[2]))]
    return np.sqrt(sum(np.maximum(v,0)**2 for v in q))+np.minimum(np.maximum(np.maximum(q[0],q[1]),q[2]),0)-r
def sulco(p,linha,l=.0045,f=.006): C[p]=np.maximum(C[p],-(np.maximum(np.abs(linha)-l,-(C[p]+f)))).astype(np.float32)  # risco entre as placas
# malha escura por baixo de tudo
une(2,smin(tubo((0,1.0,0),(0,1.28,-.01),.150,.165,(1.08,1,.84),False),tubo((-.10,1.38,-.015),(.10,1.38,-.015),.128,.128,(1,1,.95),False),.05)); une(2,tubo((0,1.46,-.02),(0,1.62,0),.068,.062,corta=False)); une(2,tubo((-.05,.99,0),(.05,.99,0),.122,.122,(1,1,.92),False))
for s in (1,-1):
    C=BRACO; une(2,tubo((.17*s,1.445,-.02),(.265*s,1.165,-.035),.072,.056,corta=False)); une(2,tubo((.265*s,1.165,-.035),(.296*s,.925,.035),.054,.042,corta=False)); C=CORPO; une(2,tubo((.088*s,.97,0),(.107*s,.54,.012),.108,.076,corta=False)); une(2,tubo((.107*s,.54,.012),(.116*s,.13,-.015),.074,.062,corta=False))
# peitoral em V, com encaixe do reator
pt=smin(tubo((-.095,1.385,-.005),(.095,1.385,-.005),.152,.152,(1,1,1.0),False),tubo((0,1.22,-.01),(0,1.36,-.01),.150,.182,(1.12,1,.92),False),.03)
pt=smax(smax(pt,1.225+.30*np.abs(X)-Y,.008),Y-1.515+.10*np.abs(X),.012); une(0,pt); une(0,smax(tubo((-.12,1.47,-.02),(.12,1.47,-.02),.074,.074,corta=False),.062-np.abs(X),.006))
rq=np.sqrt(X**2+(Y-1.345)**2); C[0]=np.maximum(C[0],-np.maximum(rq-.052,.085-Z)).astype(np.float32); une(1,np.maximum(np.abs(rq-.050)-.0075,np.abs(Z-.150)-.030)); une(3,np.maximum(rq-.040,np.abs(Z-.135)-.024)); une(2,np.maximum(np.maximum(np.abs(rq-.026)-.0025,np.abs(Z-.150)-.0145),-1))
for s in (1,-1): sulco(0,(np.abs(X)-.066-.55*np.maximum(1.345-Y,0)+.15*np.maximum(Y-1.40,0))+(Z<.02)*9)
sulco(0,Y-1.435+.25*np.abs(X)+(Z<.02)*9+(np.abs(X)<.066)*9); sulco(0,X+(Z>-.02)*9,.005)
# abdome segmentado: gomos vermelhos no meio, dourados do lado
for k in range(4):
    y=1.215-k*.058; g=smax(tubo((0,y-.4,0),(0,y+.4,0),.161-.004*k,.161-.004*k,(1.09,1,.86),False),np.abs(Y-y-.10*np.abs(X))-.0245,.006); une(0,smax(g,np.abs(X)-.066,.004)); une(1,smax(g+.004,.073-np.abs(X),.004))
q=smax(tubo((-.055,.985,0),(.055,.985,0),.138,.138,(1,1.0,.93),False),Y-1.005+.25*np.abs(X),.008); q=smax(q,.875+.9*np.maximum(np.abs(X)-.02,0)-Y,.006); une(0,q); une(1,caixa((0,1.005,.118),(.036,.020,.022),.006))
for s in (1,-1):
    m=lambda x,y,z:(x*s,y,z)
    C=BRACO
    # ombro redondo com aba, bíceps dourado, manopla
    o=bola(m(.215,1.452,-.02),(.104,.100,.108)); o=smax(o,1.392-.35*(X*s-.21)-Y,.006); une(0,o); C[0]=C[0]; une(1,smax(np.abs(bola(m(.217,1.440,-.02),(.100,.098,.104)))-.004,np.maximum(1.372-.35*(X*s-.21)-Y,Y-1.405+.35*(X*s-.21)),.003))
    une(1,tubo(m(.212,1.375,-.024),m(.262,1.180,-.034),.079,.068,ini=.10,fim=.86)); une(0,bola(m(.268,1.163,-.062),(.040,.044,.040)))
    une(0,tubo(m(.268,1.145,-.030),m(.298,.930,.033),.071,.055,(1,1,1.06),ini=.06,fim=.97)); une(0,smax(tubo(m(.300,1.12,-.02),m(.330,.95,.030),.046,.032,(.8,1,1.15),False),.0-(X*s-.27),.006)); une(1,tubo(m(.292,.965,.022),m(.299,.920,.036),.0585,.054,(1,1,1.05)))
    # mãos, com luz na palma
    mm=(.300,.855,.055); une(0,tubo(m(.298,.925,.035),m(*mm),.041,.043,(.82,1,1.1),False)); une(3,np.maximum(np.sqrt((Y-.852)**2+(Z-.058)**2)-.017,np.abs(X*s-.262)-.008))
    for i in range(4):
        z=.026+i*.0205; une(0,tubo(m(.302,.832,z),m(.304,.780,z+.010),.0140,.0132,corta=False)); une(2,tubo(m(.304,.783,z+.010),m(.288,.744,z+.012),.0118,.0095,corta=False)); une(1,caixa(m(.309,.822,z+.002),(.010,.012,.008),.003))
    une(0,tubo(m(.288,.880,.082),m(.273,.812,.102),.0165,.0125,corta=False))
    C=CORPO
    # coxa dourada com placa vermelha, joelho, canela e bota
    une(1,tubo(m(.094,.935,.0),m(.106,.580,.010),.122,.092,ini=.10,fim=.93)); l=smax(tubo(m(.094,.935,.0),m(.106,.580,.010),.130,.100,ini=.16,fim=.80),.028-(X*s-.105)-.9*np.maximum(-Z,0),.006); une(0,l)
    une(0,bola(m(.107,.545,.045),(.062,.070,.066))); une(1,np.maximum(np.abs(np.sqrt((Y-.545)**2+(Z-.015)**2)-.028)-.008,np.abs(X*s-.180)-.010)); une(2,np.maximum(np.sqrt((Y-.545)**2+(Z-.015)**2)-.022,np.abs(X*s-.176)-.012))
    une(0,tubo(m(.108,.495,.006),m(.116,.115,-.015),.092,.074,(1,1,1.10),ini=.02,fim=.98)); une(0,smax(tubo(m(.109,.50,.050),m(.116,.17,.030),.060,.044,(.8,1,1.1),False),.035-Z,.006)); une(1,caixa(m(.110,.33,-.095),(.026,.095,.014),.006)); une(3,caixa(m(.110,.33,-.108),(.010,.060,.006),.003))
    une(0,smax(tubo(m(.117,.062,-.048),m(.130,.052,.130),.062,.055,(1,1,1),False),.012-Y,.004)); une(1,smax(tubo(m(.127,.050,.105),m(.131,.044,.150),.0600,.050,corta=False),np.maximum(.012-Y,.100-Z),.004)); une(2,np.maximum(caixa(m(.124,.010,.045),(.058,.014,.145),.010),-9))
    sulco(0,Y-.36-.4*np.abs(X*s-.11)+(np.abs(X*s-.11)>.2)*9+(Y>.5)*9); sulco(0,Y-1.045+.5*np.abs(Z)+(np.abs(X)<.2)*9)
# elmo: casco vermelho, máscara dourada facetada, olhos em fenda
el=smin(bola((0,1.708,-.014),(.115,.126,.134)),tubo((0,1.640,.030),(0,1.615,.040),.083,.070,(1,1,1.05),False),.035); el=smax(el,1.548+.25*np.maximum(-Z,0)-Y,.008); une(0,el)
lat=np.where(Y>1.70,.074-.42*np.maximum(Y-1.735,0),.074-.42*np.maximum(1.66-Y,0)); mas=smax(el-.0075,np.maximum(np.abs(X)-lat,np.maximum(Y-1.788+.8*np.maximum(np.abs(X)-.03,0),1.570-Y)),.003); mas=np.maximum(mas,.02-Z)
bo=np.maximum(np.abs(X)-.030,np.abs(Y-1.612-.10*np.abs(X))-.0030)
ol=np.maximum(.04-Z,np.maximum(np.abs(Y-1.690-.20*(np.abs(X)-.036))-.0088-.05*(np.abs(X)-.036),np.maximum(.0135-np.abs(X),np.abs(X)-.060)))
mas=np.maximum(mas,-np.maximum(np.maximum(ol,bo*0+ol),-(el+.012))); mas=np.maximum(mas,-np.maximum(bo,-(el-.001))); une(1,mas); C[0]=np.maximum(C[0],-np.maximum(ol,-(el+.012))).astype(np.float32); une(3,np.maximum(ol-.001,np.abs(el+.004)-.004))
for s in (1,-1): une(0,np.maximum(np.sqrt((Y-1.680)**2+(Z+.010)**2)-.036,np.abs(X*s-.108)-.014)); une(1,np.maximum(np.abs(np.sqrt((Y-1.680)**2+(Z+.010)**2)-.024)-.005,np.abs(X*s-.112)-.013))
sulco(0,np.abs(X)-.030+(Y<1.77)*9+(Z<-.06)*9)
partes=[]
for grupo,campo in (("corpo",CORPO),("braco",BRACO)):
    ids=np.array(sorted(campo)); F=np.stack([campo[i] for i in ids]); v,f,n,_=marching_cubes(F.min(0),0,spacing=(H,)*3); ix=v.T/H; D=np.stack([map_coordinates(k,ix,order=1) for k in F]); lab=ids[D[:,f].mean(2).argmin(0)]; n=-n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); v=v+lo
    W=[]
    for o,_,p,q,r0 in OSSOS: p=np.array(p);q=np.array(q);b=q-p;t=np.clip((v-p)@b/(b@b),0,1);W.append(np.linalg.norm(v-p-t[:,None]*b,axis=1)-r0)
    W=np.stack(W,1)
    for i,o in enumerate(OSSOS):
        braco=o[0].split("_")[0] in ("braco","antebraco","mao")
        if braco!=(grupo=="braco"): W[:,i]=9
        if o[0].endswith("_e"): W[v[:,0]<-.004,i]=9
        if o[0].endswith("_d"): W[v[:,0]>.004,i]=9
        if o[0] in ("cabeca","pescoco"): W[v[:,1]<1.50,i]=9
        if o[0] in ("quadril","coluna","peito"): W[v[:,1]>1.565,i]=9
        if o[0]=="pescoco": W[v[:,1]>1.60,i]=9
    W=np.exp(-(W-W.min(1,keepdims=True))/.011); tp=np.argsort(-W,1)[:,:4]; tw=np.take_along_axis(W,tp,1); tw/=tw.sum(1,keepdims=True); partes.append((v,n,tp,tw,f,lab))
with open(OUT/"armadura.bin","wb") as a:
    us=sorted({int(i) for x in partes for i in np.unique(x[5])}); a.write(struct.pack("<I",len(us)))
    for i in us:
        L=[[],[],[],[],[]]; base=0
        for v,n,tp,tw,f,lab in partes:
            q=f[lab==i]
            if not len(q): continue
            u,inv=np.unique(q,return_inverse=True); [L[k].append(z[u]) for k,z in enumerate((v,n,tp,tw))]; L[4].append(inv.reshape(-1,3)+base); base+=len(u)
        L=[np.concatenate(z) for z in L]; a.write(struct.pack("<III",i,len(L[0]),len(L[4]))); [a.write(z.astype(t).tobytes()) for z,t in zip(L,("<f4","<f4","<i4","<f4","<i4"))]
print("armadura",sum(len(x[4]) for x in partes))
