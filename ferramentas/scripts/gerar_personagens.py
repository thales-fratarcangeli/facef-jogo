"""Esculpe os seis personagens, cada um com suas roupas. Peças: 0 máscara 1 calça 2 tronco 3 botas 4 luvas 5 detalhe 6 cabeça 7 óculos 8 camisa"""
import numpy as np, pathlib, struct
from multiprocessing import Pool
from skimage.measure import marching_cubes
OSSOS=[("quadril",-1,(0,.98,0),(0,1.05,0),.11),("coluna",0,(0,1.10,-.005),(0,1.24,-.01),.12),("peito",1,(0,1.30,-.01),(0,1.44,-.015),.14),("pescoco",2,(0,1.52,-.015),(0,1.57,-.01),.055),("cabeca",3,(0,1.60,.0),(0,1.72,.0),.10),
 ("braco_e",2,(.185,1.445,-.02),(.255,1.165,-.035),.055),("antebraco_e",5,(.255,1.165,-.035),(.285,.925,.035),.042),("mao_e",6,(.285,.925,.035),(.290,.78,.06),.035),("braco_d",2,(-.185,1.445,-.02),(-.255,1.165,-.035),.055),("antebraco_d",8,(-.255,1.165,-.035),(-.285,.925,.035),.042),("mao_d",9,(-.285,.925,.035),(-.290,.78,.06),.035),
 ("coxa_e",0,(.085,.95,0),(.105,.54,.012),.085),("canela_e",11,(.105,.54,.012),(.115,.13,-.015),.06),("pe_e",12,(.115,.10,-.015),(.125,.03,.13),.05),("coxa_d",0,(-.085,.95,0),(-.105,.54,.012),.085),("canela_d",14,(-.105,.54,.012),(-.115,.13,-.015),.06),("pe_d",15,(-.115,.10,-.015),(-.125,.03,.13),.05)]
from scipy.ndimage import gaussian_filter, map_coordinates
OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"; H=.0068
CFG={"talao":dict(l=1.0,g=.010,bone=1,ziper=1,gola=1),"liro":dict(l=1.06,g=.010,capacete=1,colete=1),"apu":dict(l=1.03,g=.010,bone=1,shorts=1),
 "china":dict(l=.98,g=.018,moletom=1,shorts=1,olhos=1,garrafa=1),"ceo":dict(l=1.0,g=.004,terno=1),"positanga":dict(l=1.08,g=.007,faixa=1,curta=1),
 "wilson":dict(l=1.04,g=.013,curta=1,bone=1,gola=1,barriga=1,bigode=1),
 "povo1":dict(l=1.0,g=.008,curta=1,leve=1),"povo2":dict(l=1.05,g=.010,curta=1,bone=1,leve=1),"povo3":dict(l=.96,g=.008,curta=1,faixa=1,leve=1)}
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1); return b*(1-h)+a*h-k*h*(1-h)
def faz(nome):
    c=CFG[nome]; H=.0125 if c.get("leve") else .0068; lo=np.array([-.50,-.02,-.26]); hi=np.array([.50,1.90,.30]); X,Y,Z=np.meshgrid(*[np.arange(a,b,H,dtype=np.float32) for a,b in zip(lo,hi)],indexing="ij"); C={}
    def add(p,d,k=.03): C[p]=d if p not in C else smin(C[p],d,k)
    def caps(p,a,b,ra,rb,k=.03,e=(1,1,1)):
        a=np.array(a,float);b=np.array(b,float);e=np.array(e,float);ba=(b-a)/e;P=[(q-a[i])/e[i] for i,q in enumerate((X,Y,Z))]
        t=np.clip((P[0]*ba[0]+P[1]*ba[1]+P[2]*ba[2])/max(float(ba@ba),1e-9),0,1); add(p,((np.sqrt(sum((P[i]-t*ba[i])**2 for i in range(3)))-(ra+(rb-ra)*t))*min(e)).astype(np.float32),k)
    def caixa(p,m,t,r=.008,k=.004):
        q=[np.abs(v-m[i])-t[i]+r for i,v in enumerate((X,Y,Z))]; add(p,(np.sqrt(sum(np.maximum(v,0)**2 for v in q))+np.minimum(np.maximum(np.maximum(q[0],q[1]),q[2]),0)-r).astype(np.float32),k)
    w=c["l"]; g=c["g"]
    # cabeça sob balaclava
    caps(0,(0,1.695,-.012),(0,1.68,.018),.093,.088,e=(.86,1.08,1)); caps(0,(0,1.615,.030),(0,1.605,.045),.058,.050); caps(0,(0,1.672,.096),(0,1.640,.112),.011,.016,.02); caps(0,(-.03,1.700,.088),(.03,1.700,.088),.014,.014,.02); caps(0,(0,1.47,-.02),(0,1.62,.0),.060,.056)
    for s in (1,-1): caps(0,(.082*s,1.655,-.005),(.084*s,1.685,-.012),.013,.016,.01)
    caps(0,(-.016,1.612,.092),(.016,1.612,.092),.0085,.0085,.006); caps(0,(-.014,1.601,.090),(.014,1.601,.090),.0095,.0095,.006); caps(0,(0,1.572,.072),(0,1.575,.078),.022,.022,.02)
    if not c.get("capuz") and not c.get("capacete"):   # cabelo
        fr=1.700+(.034 if c.get("moletom") else .055)*np.clip((Z+.02)/.08,0,1)-.085*np.clip((-Z-.02)/.06,0,1); ca=np.sqrt((X/.90)**2+((Y-1.690)/1.10)**2+((Z+.012)/1.03)**2)-(.103+.0035*np.sin(X*210+Z*90)*np.sin(Y*130)); add(9,np.maximum(ca,(fr-Y)).astype(np.float32))
    # cavidade dos olhos: o globo ocular é posto pelo jogo (olhos.gd)
    for s in (1,-1):
        cav=(np.sqrt(((X-.0350*s)/.0185)**2+((Y-1.6845)/.0108)**2+((Z-.103)/.0150)**2)-1)*.0108; h=np.clip(.5-.5*(C[0]+cav)/.004,0,1); C[0]=(C[0]*(1-h)-cav*h+.004*h*(1-h)).astype(np.float32)
    # tronco
    caps(2,(-.055*w,1.02,0),(.055*w,1.02,0),.108+g,.108+g,e=(1,1.1,.86)); caps(2,(0,1.10,0),(0,1.30,-.01),.128*w+g,.142*w+g,.06,(1.12,1,.80)); caps(2,(-.075*w,1.37,-.015),(.075*w,1.37,-.015),.118+g*.6,.118+g*.6,.05,(1,1,.92)); caps(2,(-.155*w,1.455,-.02),(.155*w,1.455,-.02),.058+g*.4,.058+g*.4,.05); caps(2,(-.06,1.49,-.02),(.06,1.49,-.02),.055,.055,.04)
    if c.get("curta"): caps(2,(0,1.0,0),(0,1.04,0),.12,.12)
    if c.get("barriga"): caps(2,(0,1.10,.050),(0,1.17,.045),.128,.120,.06,(1.12,1,.88)); caixa(5,(0,1.005,.02),(.150*w,.019,.128),.02); caixa(8,(.085,1.36,.122),(.030,.010,.012),.004)
    if c.get("bigode"):
        for s in (1,-1): caps(9,(.004*s,1.6215,.106),(.030*s,1.6135,.090),.0095,.0055,.004)
        for s in (1,-1): caps(9,(.083*s,1.690,.012),(.080*s,1.640,.016),.010,.007,.006)
    for s in (1,-1):
        o=(.185*w*s,1.445,-.02); co=(.255*w*s,1.165,-.035); pu=(.285*w*s,.925,.035)
        caps(2,o,co,.060+g*.6,.047+g*.7,.04)
        if c.get("curta"): caps(4,co,pu,.041,.030,.02)
        else: caps(2,co,pu,.046+g*.7,.036+g*.6,.03)
        m=(.292*w*s,.855,.055); caps(4,pu,m,.029,.036,.02,(.8,1,1.1)); caps(4,(.292*w*s,.915,.04),(.290*w*s,.935,.035),.038,.040,.01)
        for i in range(4): z=.028+i*.019; caps(4,(.294*w*s,.825,z),(.296*w*s,.775,z+.010),.0105,.0098,.008); caps(4,(.296*w*s,.775,z+.010),(.280*w*s,.742,z+.012),.0098,.008,.006)
        caps(4,(.283*w*s,.875,.080),(.270*w*s,.815,.100),.013,.010,.012)
        # pernas e botas
        caps(1,(.085*s,.98,0),(.105*s,.54,.012),.098+g*.4,.068+g*.5,.04); caps(1,(.105*s,.54,.012),(.115*s,.13,-.015),.066+g*.5,.056+g*.4,.03)
        caps(3,(.115*s,.22 if not c.get("shorts") else .12,-.015),(.117*s,.085,-.015),.059,.050,.02); caps(3,(.117*s,.052,-.045),(.128*s,.048,.135),.046,.042,.03,(1,1,1)); caixa(3,(.122*s,.012,.045),(.050,.014,.135),.012,.008)
    caps(1,(-.05,1.0,0),(.05,1.0,0),.105,.105,.04,(1,1,.88)); caixa(5,(0,1.015,0),(.148*w+g*.4,.021,.112+g*.5),.02) if c.get("ziper") else None
    if c.get("ziper"): caixa(5,(0,1.26,.112+g*.8),(.006,.20,.016),.003)
    if c.get("gola"): caps(2,(-.045,1.535,-.01),(.045,1.535,-.01),.058,.058,.02,(1,.8,1))
    if c.get("bone") or c.get("capacete"):
        r=.128 if c.get("capacete") else .106; cy=1.722 if c.get("capacete") else 1.700; d=np.sqrt((X/.90)**2+(Y-cy)**2+((Z+.008)/1.02)**2)-r; add(6,np.maximum(d,(cy-.004+.018*(Z>.0)*(not c.get("capacete"))-.25*(Z<0)*np.minimum(-Z,.12))-Y).astype(np.float32))
        if c.get("capacete"): caixa(6,(0,1.797,.118),(.022,.020,.014),.004); [caixa(6,(.112*s,1.757,.0),(.012,.014,.05),.004) for s in (1,-1)]; [caps(5,(.090*s,1.69,.02),(.035*s,1.585,.075),.006,.006,.004) for s in (1,-1)]
        else: v=np.abs(Y-(1.727-.30*np.maximum(Z-.10,0)-X**2*2.2))-.004; add(6,np.maximum(v,np.sqrt((X/.078)**2+((Z-.095)/.095)**2)*.08-.08).astype(np.float32),.006)
    if c.get("colete"):
        caps(5,(0,1.14,-.005),(0,1.34,-.012),.150,.160,.03,(1.10,1,.92)); C[5]=np.maximum(C[5],np.maximum(1.10-Y,Y-1.43)*.8+0) if False else C[5]
        caixa(5,(0,1.30,.150),(.115,.10,.022),.012); [caixa(5,(x,1.155,.158),(.036,.056,.028),.008) for x in (-.085,0,.085)]; [caixa(5,(.115*s,1.45,-.01),(.030,.040,.115),.02) for s in (1,-1)]; caixa(5,(.105,1.36,.165),(.025,.050,.018),.006)
        for s in (1,-1): caixa(5,(.118*s,.545,.075),(.050,.060,.022),.018)
        caixa(5,(-.175,.80,.0),(.030,.085,.050),.012)
    if c.get("faixas"): [caixa(5,(0,y,0),(.24,.018,.17),.01) for y in ()]; [caixa(8,(.085*s,1.29,.128),(.022,.165,.012),.006) for s in (1,-1)]; caixa(8,(0,1.13,0),(.158,.021,.122),.05)
    if c.get("capuz"):
        d=np.abs(np.sqrt((X/.92)**2+((Y-1.690)/1.1)**2+((Z+.018)/1.02)**2)-.122)-.009; ab=np.sqrt((X/.070)**2+((Y-1.672)/.092)**2)*.07-.07; add(6,np.maximum(d,np.where(Z>0,-ab,-1)).astype(np.float32)); caps(6,(-.07,1.53,-.035),(.07,1.53,-.035),.056,.056,.03)
        caixa(2,(0,1.14,.140),(.105,.060,.022),.018,.02); [caps(8,(.030*s,1.51,.085),(.034*s,1.33,.150),.0045,.0045,.002) for s in (1,-1)]
    if c.get("moletom"):
        caps(2,(-.055,1.535,-.075),(.055,1.535,-.075),.062,.062,.04); caps(2,(-.05,1.525,.0),(.05,1.525,.0),.066,.066,.03,(1,.7,1)); caixa(2,(0,1.14,.135),(.105,.060,.022),.018,.02); [caps(8,(.030*s,1.50,.080),(.034*s,1.33,.150),.0045,.0045,.002) for s in (1,-1)]
    if c.get("shorts"):   # corta a calça acima do joelho e mostra as pernas
        for s in (1,-1): caps(1,(.095*s,.86,0),(.112*s,.60,.008),.108,.104,.03); caps(0,(.100*s,.66,.008),(.105*s,.53,.016),.060,.050,.02); caps(0,(.105*s,.53,.012),(.112*s,.36,-.012),.046,.052,.02); caps(0,(.112*s,.36,-.012),(.115*s,.15,-.015),.050,.034,.02); caps(8,(.115*s,.24,-.015),(.116*s,.12,-.015),.046,.044,.01)
        C[1]=np.maximum(C[1],.575-Y+.004*np.sin(X*70)); C[3]=np.maximum(C[3],Y-.135)
    if c.get("garrafa"):
        gx=-.300; caps(10,(gx,.60,.070),(gx,.76,.070),.036,.036,.01); caps(10,(gx,.78,.070),(gx,.87,.070),.024,.013,.02); caps(10,(gx,.885,.070),(gx,.892,.070),.0155,.0155,.004)
    if c.get("terno"):
        ab=np.clip((1.50-Y)/.30,0,1)*0+np.clip((Y-1.20)/.30,0,1)*.068; frente=(Z>.05); C[2]=np.where(frente,np.maximum(C[2],(ab-np.abs(X))*.8),C[2]); caps(8,(0,1.16,.0),(0,1.40,-.008),.128,.130,.03,(1.05,1,.86)); caps(8,(-.035,1.525,-.01),(.035,1.525,-.01),.060,.060,.02,(1,.7,1))
        caps(5,(0,1.495,.085),(0,1.478,.100),.017,.014,.004); caps(5,(0,1.47,.108),(0,1.22,.122),.013,.026,.004,(1,1,.45))
        caps(2,(-.05*w,.93,0),(.05*w,.93,0),.118,.118,.05,(1,1.1,.92)); [caixa(2,(.052*s+.02*s*0,1.385,.108),(.020,.085,.012),.006,.012) for s in (1,-1)]
    if c.get("faixa"): d=np.abs(np.sqrt((X/.88)**2+(Y-1.735)**2*.0+((Z+.004)/1.02)**2)-.097)-.007; add(5,np.maximum(d,np.abs(Y-1.742)-.022).astype(np.float32)); [caps(5,(.012*s,1.735,-.105),(.035*s,1.60,-.150),.011,.013,.004,(1,1,.4)) for s in (1,-1)]
    barra=.86 if c.get("terno") else .955
    C[2]=np.maximum(C[2],barra-Y+.006*np.sin(X*30))
    # dobras de tecido
    rng=np.random.default_rng(abs(hash(nome))%9 if False else len(nome)); r=gaussian_filter(rng.standard_normal(X.shape).astype(np.float32),5); r/=r.std(); r2=gaussian_filter(rng.standard_normal(X.shape).astype(np.float32),2); r2/=r2.std()
    dob=np.sin(Y*62+np.sin(X*24+r)*1.9+np.sin(Z*27)*1.6)
    for p,a in ((1,.0017),(2,.0007 if c.get("terno") else .0017),(6,.0015 if c.get("capuz") else 0),(0,0)):
        if p in C: C[p]=C[p]-a*dob-a*.55*r
    ids=sorted(C); F=np.stack([C[i] for i in ids]); tot=F.min(0); v,f,n,_=marching_cubes(tot,0,spacing=(H,)*3); ix=v.T/H; D=np.stack([map_coordinates(F[i],ix,order=1) for i in range(len(ids))]); lab=D[:,f].mean(2).argmin(0)
    n=-n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); v=v+lo
    W=[]
    for o,_,p,q,r0 in OSSOS:
        p=np.array(p);q=np.array(q);b=q-p;t=np.clip((v-p)@b/(b@b),0,1);W.append(np.linalg.norm(v-p-t[:,None]*b,axis=1)-r0)
    W=np.stack(W,1); W=np.exp(-(W-W.min(1,keepdims=True))/.02)
    for i,o in enumerate(OSSOS):
        if o[0].endswith("_e"): W[v[:,0]<-.004,i]=0
        if o[0].endswith("_d"): W[v[:,0]>.004,i]=0
        if o[0] in ("cabeca","pescoco"): W[v[:,1]<1.48,i]=0
        if o[0] not in ("cabeca","pescoco"): W[v[:,1]>1.58,i]=0
    tp=np.argsort(-W,1)[:,:4]; tw=np.take_along_axis(W,tp,1); tw/=np.maximum(tw.sum(1,keepdims=True),1e-9)
    with open(OUT/(nome+".bin"),"wb") as a:
        us=[i for i in range(len(ids)) if (lab==i).any()]; a.write(struct.pack("<I",len(us)))
        for i in us:
            q=f[lab==i]; u,inv=np.unique(q,return_inverse=True); a.write(struct.pack("<III",ids[i],len(u),len(q))); a.write(v[u].astype("<f4").tobytes()); a.write(n[u].astype("<f4").tobytes()); a.write(tp[u].astype("<i4").tobytes()); a.write(tw[u].astype("<f4").tobytes()); a.write(inv.reshape(-1,3).astype("<i4").tobytes())
    return nome,len(f)
if __name__=="__main__":
    import json; json.dump([[o[0],o[1],list(o[2])] for o in OSSOS],open(OUT/"pessoa_ossos.json","w"))
    with Pool(3) as p: print(p.map(faz,[a for a in __import__("sys").argv[1:] if a in CFG] or CFG))
