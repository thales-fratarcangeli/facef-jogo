# Fábrica de gente: Blender + MPFB (MakeHuman) -> malha no esqueleto do jogo.
# blender --background --python fabrica.py -- <id> ...
import bpy, sys, json, os, numpy as np, math, pathlib, importlib
AQ=pathlib.Path(__file__).resolve().parent; D=AQ/"dados"; T=next((AQ/"perfil").glob("**/mpfb/data/targets"),AQ/"mpfb_zip/data/targets")
HS=importlib.import_module("bl_ext.user_default.mpfb.services.humanservice").HumanService; TS=importlib.import_module("bl_ext.user_default.mpfb.services.targetservice").TargetService
def R(a,c,o): return dict(asian=a,caucasian=c,african=o)
C="clothes/"; H="hair/"
# peças: (pasta, nome da superfície, opções). z0/z1: corta abaixo/acima (fração da altura); acima/abaixo: só os pedaços soltos dessa parte
G={
"talao":dict(alt=1.80,macro=dict(age=.52,muscle=.66,weight=.50,height=.6,race=R(0,1,0)),pele="young_caucasian_male2",alvos={"chin/chin-width-incr":.35,"nose/nose-hump-incr":.3,"head/head-square":.35,"cheek/*-cheek-bones-incr":.3},
  sobr="eyebrow006",pecas=[(C+"male_casualsuit05","jaqueta",dict(acima=.5)),(C+"male_casualsuit05","jeans",dict(abaixo=.5)),(C+"toigo_ankle_boots_male","bota",{}),(H+"short02","cabelo",dict(sob=1)),(C+"toigo_maga_hat","bone",{})]),
"liro":dict(alt=1.78,macro=dict(age=.55,muscle=.80,weight=.52,height=.55,race=R(.05,.62,.33)),pele="toigo_light_skin_male_bronze",alvos={"chin/chin-prominent-incr":.35,"head/head-rectangular":.3,"nose/nose-width2-incr":.3},
  sobr="eyebrow009",pecas=[(C+"elvs_male_shirt_untucked_bd1","farda",{}),(C+"cortu_cargo_pants","calca",{}),(C+"toigo_ankle_boots_male","bota",{}),(C+"mindfront_helmet_kz45","capacete",{})],colete=1),
"apu":dict(alt=1.72,macro=dict(age=.48,muscle=.55,weight=.55,height=.45,race=R(.25,.25,.5)),pele="young_african_male",alvos={"head/head-round":.4,"nose/nose-width3-incr":.35,"mouth/mouth-scale-horiz-incr":.3},
  sobr="eyebrow004",pecas=[(C+"toigo_basic_tucked_t-shirt","camisa",{}),(C+"punkduck_male_classic_jeans","shorts",dict(z0=.30)),(C+"shoes04","tenis",{}),(H+"short01","cabelo",dict(sob=1)),(C+"toigo_maga_hat","bone",{})]),
"china":dict(alt=1.73,macro=dict(age=.42,muscle=.45,weight=.45,height=.45,race=R(1,0,0)),pele="young_asian_male",alvos={"head/head-oval":.4},
  sobr="eyebrow001",pecas=[(C+"elvs_hooded_sweat_jacket1","moletom",{}),(C+"punkduck_male_classic_jeans","shorts",dict(z0=.30)),(C+"shoes05","tenis",{}),(H+"short01","cabelo",{})]),
"ceo":dict(alt=1.82,macro=dict(age=.62,muscle=.55,weight=.55,height=.6,race=R(0,1,0)),pele="middleage_caucasian_male",alvos={"chin/chin-cleft-incr":.5,"head/head-rectangular":.35,"nose/nose-scale-vert-incr":.25},
  sobr="eyebrow010",pecas=[(C+"toigo_male_suit_3","terno",{}),(C+"shoes03","sapato",{}),(H+"short02","cabelo",{})]),
"positanga":dict(alt=1.77,macro=dict(age=.5,muscle=.72,weight=.48,height=.55,race=R(0,1,0)),pele="young_caucasian_male",alvos={"head/head-triangular":.3,"nose/nose-scale-depth-incr":.3,"mouth/mouth-angles-up":.35},
  sobr="eyebrow003",pecas=[(C+"toigo_basic_tucked_t-shirt","camisa",{}),(C+"punkduck_male_classic_jeans","shorts",dict(z0=.375)),(C+"shoes05","tenis",{}),(H+"short04","cabelo",{})],faixa=1,volei=1),
"wilson":dict(alt=1.74,macro=dict(age=.72,muscle=.45,weight=.93,height=.45,race=R(0,.85,.15)),pele="jartur69_middleage_slavic_male_with_genitals_and_beard",alvos={"stomach/stomach-pregnant-incr":.55,"head/head-fat-incr":.5,"nose/nose-volume-incr":.5,"chin/chin-jaw-drop-incr":.2},
  sobr="eyebrow009",pecas=[(C+"elvs_male_shirt_untucked_bd1","camisa",{}),(C+"mindfront_male_trousers_2","calca",{}),(C+"shoes03","sapato",{}),(H+"short02","cabelo",dict(sob=1)),(C+"elvs_male_flat_cap1","bone",{})],bigode=1),
}
# caricatura do presidente, para o protesto do Apu
G["lula"]=dict(alt=1.68,macro=dict(age=.82,muscle=.42,weight=.80,height=.4,race=R(0,.85,.15)),pele="jartur69_old_slavic_male_with_genitals_and_beard",alvos={"stomach/stomach-pregnant-incr":.30,"head/head-round":.35,"head/head-fat-incr":.30,"nose/nose-volume-incr":.65,"nose/nose-width3-incr":.35},
  sobr="eyebrow009",pecas=[(C+"toigo_male_suit_3","terno",{}),(C+"shoes03","sapato",{}),(H+"short02","cabelo",{})],bigode=1)
CAL=["elvs_jeans_straight_leg","punkduck_male_classic_jeans","elvs_male_trouser","mindfront_male_trousers_1"]
for i_,(ra,pe_,cb,sb) in enumerate([(R(0,1,0),"young_caucasian_male2","short02","eyebrow006"),(R(.1,.3,.6),"young_african_male","afro01","eyebrow004"),(R(.05,.75,.2),"toigo_light_skin_male_bronze","short04","eyebrow009"),(R(.4,.5,.1),"middleage_caucasian_male","short01","eyebrow010")]):
    G["povo%d"%(i_+1)]=dict(alt=1.70+.04*i_,macro=dict(age=.45+.09*i_,muscle=.5+.05*i_,weight=.45+.10*i_,height=.5,race=ra),pele=pe_,alvos={"head/head-round":.2*i_,"nose/nose-volume-incr":.15*i_},sobr=sb,leve=1,pecas=[(C+"toigo_basic_tucked_t-shirt","camisa",{}),(C+CAL[i_],"calca",{}),(C+["shoes05","shoes04","shoes03","shoes05"][i_],"tenis",{}),(H+cb,"cabelo",{})])
MAPA=[("quadril",["root","pelvis","spine05"]),("coluna",["spine04","spine03"]),("peito",["spine02","spine01","breast","clavicle","shoulder01"]),("pescoco",["neck"]),("palpebra",["orbicularis03"]),("olho",["eye"]),("mandibula",["jaw","oris05","oris06","oris07","tongue"]),
 ("braco",["upperarm"]),("antebraco",["lowerarm"]),("mao",["wrist","metacarpal","finger"]),("coxa",["upperleg"]),("canela",["lowerleg"]),("pe",["foot","toe"])]
ORD=["quadril","coluna","peito","pescoco","cabeca","braco_e","antebraco_e","mao_e","braco_d","antebraco_d","mao_d","coxa_e","canela_e","pe_e","coxa_d","canela_d","pe_d","mandibula","palpebra_e","palpebra_d","olho_e","olho_d"]
PAI=[-1,0,1,2,3,2,5,6,2,8,9,0,11,12,0,14,15,4,4,4,4,4]
CAB=["root","spine04","spine02","neck01","head","upperarm01.L","lowerarm01.L","wrist.L","upperarm01.R","lowerarm01.R","wrist.R","upperleg01.L","lowerleg01.L","foot.L","upperleg01.R","lowerleg01.R","foot.R","jaw","orbicularis03.L","orbicularis03.R","eye.L","eye.R"]
def alvo_osso(n):
    s="_e" if n.endswith(".L") else "_d" if n.endswith(".R") else ""
    for g,l in MAPA:
        if any(n.startswith(x) for x in l): return ORD.index(g+s if g+s in ORD else g)
    return 4
def V(p): p=np.asarray(p,float); return np.stack([p[...,0],p[...,2],-p[...,1]],-1)
def rot(a,b):
    a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a@b; K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
def eixo(u,t):
    u=u/np.linalg.norm(u); K=np.array([[0,-u[2],u[1]],[u[2],0,-u[0]],[-u[1],u[0],0]]); return np.eye(3)+math.sin(t)*K+(1-math.cos(t))*K@K
def mhmat(p):
    r={}
    if not p: return r
    p=pathlib.Path(p)
    for l in p.read_text(errors="ignore").splitlines():
        q=l.split(None,1)
        if len(q)==2 and q[0] in("diffuseTexture","normalmapTexture","diffuseColor","transparent"): r[q[0]]=str(p.parent/q[1].strip()) if "Texture" in q[0] else q[1].strip()
    return r
def acha(pasta,ext): l=sorted(pasta.glob("*"+ext)); assert l,(pasta,ext); return l[0]
def fazer(id):
    g=G[id]; bpy.ops.wm.read_homefile(use_empty=True) if False else None
    for o in list(bpy.data.objects): bpy.data.objects.remove(o,do_unlink=True)
    m=TS.get_default_macro_info_dict(); m.update(gender=1.0,proportions=.62); m.update(g["macro"]); b=HS.create_human(macro_detail_dict=m)
    for k,v in g["alvos"].items():
        for kk in ([k.replace("*",l) for l in "lr"] if "*" in k else [k]):
            f=T/(kk+".target.gz")
            if f.exists(): TS.load_target(b,str(f),weight=min(1.0,v*1.8),name=kk.split("/")[1])
            else: print("SEM ALVO",kk)
    a=HS.add_builtin_rig(b,"default"); lista=[(b,"pele",{},mhmat(acha(D/"skins"/g["pele"],".mhmat")))]
    def por(pasta,nome,op,tipo="Clothes",arq=None):
        f=arq or acha(D/pasta,".mhclo"); mt=[l.split(None,1)[1].strip() for l in f.read_text(errors="ignore").splitlines() if l.startswith("material")]
        c=next((x[0] for x in lista if x[0].get("arq")==str(f)),None)
        if c is None: c=HS.add_mhclo_asset(str(f),b,asset_type=tipo,subdiv_levels=0,material_type="NONE"); c["arq"]=str(f)
        lista.append((c,nome,op,mhmat(f.parent/mt[0]) if mt and (f.parent/mt[0]).exists() else mhmat(next(iter(sorted(f.parent.glob("*.mhmat"))),None))))
    por("eyes/high-poly","olho",{},"Eyes"); por("eyebrows/"+g["sobr"],"sobrancelha",{},"Eyebrows"); por("teeth/teeth_base","dente",{},"Teeth") if True else None; por("eyelashes/"+sorted(os.listdir(D/"eyelashes"))[0],"cilio",{},"Eyelashes")
    for p,n,op in g["pecas"]: por(p,n,op)
    # pose do jogo
    bs=a.data.bones; cab={x.name:V(a.matrix_world@x.head_local) for x in bs}; Rm={}; tr={}; al=[]
    def aplica(n,p): return Rm[n]@p+tr[n]
    def visita(x,Rp,tp):
        h=cab[x.name]; q=np.eye(3); n=x.name; lado=1 if n.endswith(".L") else -1
        def mira(prox,alvo): return rot(Rp@(cab[prox]-h),np.array(alvo,float))
        if n[:-2]=="upperarm01": q=mira("lowerarm01"+n[-2:],(.20*lado,-.97,-.02))
        elif n[:-2]=="lowerarm01": q=mira("wrist"+n[-2:],(.11*lado,-.98,.17))
        elif n[:-2]=="wrist": q=mira("finger3-1"+n[-2:],(.05*lado,-.99,.16))
        elif n[:-2]=="upperleg01": q=mira("lowerleg01"+n[-2:],(.035*lado,-1,.045))
        elif n[:-2]=="lowerleg01": q=mira("foot"+n[-2:],(.030*lado,-1,-.055))
        elif n[:-2]=="foot": q=np.linalg.inv(Rp)@eixo((0,1,0),math.radians(5)*lado) if False else np.linalg.inv(Rp)
        elif n.startswith("finger"):
            s=n[-2:]; d=int(n[6]); pn=np.cross(cab["finger2-1"+s]-cab["wrist"+s],cab["finger5-1"+s]-cab["wrist"+s])*-lado; pn/=np.linalg.norm(pn); fd=x.vector if False else V(x.tail_local)-V(x.head_local)
            ex=np.cross(fd,pn if d>1 else (cab["finger5-1"+s]-cab["finger1-1"+s])); q=eixo(Rp@ex,math.radians((15+3*d) if d>1 else 9))
        Rn=q@Rp; hp=Rp@h+tp; Rm[n]=Rn; tr[n]=hp-Rn@h
        for y in x.children: visita(y,Rn,tr[n])
    for x in bs:
        if x.parent is None: visita(x,np.eye(3),np.zeros(3))
    nomes=[x.name for x in bs]; MR=np.stack([Rm[n] for n in nomes]); MT=np.stack([tr[n] for n in nomes]); AL=np.array([alvo_osso(n) for n in nomes])
    curto=[o for o,n_,op_,_ in lista if "z0" in op_]
    if curto:
        for md in b.modifiers:
            if md.type=="MASK" and ("jean" in (md.vertex_group+md.name).lower()): md.show_viewport=False; print("   máscara solta",md.name,md.vertex_group)
        print("   máscaras",[(x.name,x.vertex_group) for x in b.modifiers if x.type=="MASK"])
    dg=bpy.context.evaluated_depsgraph_get(); dg.update(); sup=[]; cache={}
    for o,nome,op,mt in lista:
        e=o.evaluated_get(dg); me=e.to_mesh(); nv=len(me.vertices); me.calc_loop_triangles(); co=np.empty(nv*3); me.vertices.foreach_get("co",co); P=V(co.reshape(-1,3)@np.array(o.matrix_world.to_3x3()).T+np.array(o.matrix_world.translation))
        ix={vg.index:nomes.index(vg.name) for vg in o.vertex_groups if vg.name in nomes}; W=np.zeros((nv,len(nomes)),np.float32)
        for v in me.vertices:
            for gr in v.groups:
                if gr.group in ix: W[v.index,ix[gr.group]]=gr.weight
        s=W.sum(1); W[s<1e-5,nomes.index("head")]=1; W/=W.sum(1,keepdims=True)
        Q=np.einsum("vb,bij,vj->vi",W,MR,P)+W@MT; Wg=np.zeros((nv,22),np.float32)
        for k in range(22): Wg[:,k]=W[:,AL==k].sum(1)
        t=np.empty(len(me.loop_triangles)*3,np.int32); me.loop_triangles.foreach_get("loops",t); lv=np.empty(len(me.loops),np.int32); me.loops.foreach_get("vertex_index",lv); uv=np.zeros(len(me.loops)*2,np.float32)
        if me.uv_layers: me.uv_layers[0].data.foreach_get("uv",uv)
        T3=lv[t].reshape(-1,3); U3=uv.reshape(-1,2)[t].reshape(-1,3,2)
        if nome=="olho":
            im=bpy.data.images.load(str(sorted((D/"eyes/materials").glob("brown_eye*.png"))[0]),check_existing=True); wI,hI=im.size; px=np.array(im.pixels[:]).reshape(hI,wI,im.channels); c_=U3.mean(1)%1; al_=px[(c_[:,1]*(hI-1)).astype(int),(c_[:,0]*(wI-1)).astype(int),-1]; f=al_>.5; print("   olho opaco",f.sum(),len(f)); T3=T3[f]; U3=U3[f]
        sup.append(dict(nome=nome,op=op,mt=mt,P=Q,W=Wg,T=T3,U=U3)); e.to_mesh_clear()
    for l_,sg in((".L",1),(".R",-1)): # confere: a ponta do dedo médio tem de ir para dentro (palma)
        k_=aplica("finger3-1"+l_,cab["finger3-1"+l_]); p_=aplica("finger3-3"+l_,cab["finger3-3"+l_]); print("   dobra para a palma",l_,"%.3f"%(-(p_-k_)[0]*sg),"OK" if -(p_-k_)[0]*sg>0 else "ERRADO")
    jo=np.stack([aplica(n,cab[n]) for n in CAB]); pele=sup[0]; usados=pele["P"][np.unique(pele["T"])]; topo=usados[:,1].max(); piso=min(s["P"][np.unique(s["T"]),1].min() for s in sup); esc=g["alt"]/(topo-piso)
    for s in sup: s["P"]=(s["P"]-[0,piso,0])*esc
    jo=(jo-[0,piso,0])*esc; A=g["alt"]; print(id,"juntas",dict(zip(ORD,jo.round(3).tolist())))
    def comp(s):
        n=len(s["P"]); pai=np.arange(n); E=np.concatenate([s["T"][:,[0,1]],s["T"][:,[1,2]]])
        while True:
            nv=pai.copy(); np.minimum.at(nv,E[:,0],pai[E[:,1]]); np.minimum.at(nv,E[:,1],nv[E[:,0]]); nv=nv[nv]
            if (nv==pai).all(): return pai
            pai=nv
    for s in sup:
        op=s["op"]; y=s["P"][:,1]/A; f=np.ones(len(s["T"]),bool)
        if "acima" in op or "abaixo" in op:
            c=comp(s); med={k:y[c==k].mean() for k in np.unique(c)}; mv=np.array([med[k] for k in c]); f=(mv>op["acima"])[s["T"][:,0]] if "acima" in op else (mv<=op["abaixo"])[s["T"][:,0]]
        if "z0" in op: # corta a calça na altura do joelho, com a barra reta
            f=(y[s["T"]]>op["z0"]).any(1); u=np.unique(s["T"][f]); b2=u[y[u]<op["z0"]]; s["P"][b2,1]=op["z0"]*A
            for l in(1,-1): # abre a perna do shorts
                k=u[(s["P"][u,0]*l>.0)&(y[u]<.44)]; c=s["P"][k].mean(0); m_=(1+.16*np.clip((.44-y[k])/.14,0,1))[:,None]; s["P"][k]=np.where([True,False,True],c+(s["P"][k]-c)*m_,s["P"][k])
        s["T"]=s["T"][f]; s["U"]=s["U"][f]
    if any("z0" in s["op"] for s in sup):
        zc=max(x["op"].get("z0",0) for x in sup)+.035; s=sup[0]; y=s["P"][:,1]/A; pr=s["W"][:,[0,1,11,12,14,15]].sum(1)>.6; f=~(((y>zc)&(y<.60)&pr)[s["T"]].all(1)); s["T"],s["U"]=s["T"][f],s["U"][f]
    for s in sup: # folga: a blusa cai por cima da calça sem ser atravessada
        if s["nome"] in("camisa","moletom","farda","jaqueta") and id not in("apu","positanga"): y=s["P"][:,1]/A; s["P"]=s["P"]+normais(s["P"],s["T"])*(.016*np.clip((.66-y)/.08,0,1)*(s["W"][:,[6,7,9,10]].sum(1)<.3))[:,None]
    por_n={s["nome"]:s for s in sup}
    leve=g.get("leve")
    for s in sup: # cabelo debaixo do boné: some o que passa da aba
        if s["op"].get("sob"):
            b_=por_n["bone"]; cp=b_["P"][np.unique(b_["T"])]; tr_=cp[cp[:,2]<jo[4][2]+.02][:,1].min()+.012; s["T"],s["U"]=(lambda f:(s["T"][f],s["U"][f]))((s["P"][s["T"]][:,:,1]<tr_+.012).all(1))
    def nova(nome,P,T,U,osso,mt={}): W=np.zeros((len(P),22),np.float32); W[:,osso]=1; sup.append(dict(nome=nome,op={},mt=mt,P=np.array(P,float),W=W,T=np.array(T),U=np.array(U,float)))
    if g.get("faixa"):
        ca=np.concatenate([s["P"][np.unique(s["T"])] for s in sup if s["nome"] in("pele","cabelo")]); ol=por_n["olho"]["P"][np.unique(por_n["olho"]["T"])]; y0=ol[:,1].max()+.040; cz=jo[4][2]+.03; N=64; P=[];T_=[];U=[]
        for r,dy in enumerate([0,.004,.034,.038]):
            for k in range(N):
                an=k*math.tau/N; d=np.array([math.sin(an),math.cos(an)]); yy=y0+dy+.010*(1-math.cos(an))*-.5; f=ca[abs(ca[:,1]-yy)<.012]; q=f[:,[0,2]]-[0,cz]; z=q@d; z=z[abs(q@np.array([d[1],-d[0]]))<.02]; P.append([0,yy,0,z.max()+(.0032 if r in(1,2) else -.001)])
        P=np.array(P); rr=P[:,3].reshape(4,N); rr=sum(np.roll(rr,j,1) for j in(-1,0,1))/3; P=np.stack([np.sin(np.tile(np.arange(N),4)*math.tau/N)*rr.ravel(),P[:,1],cz+np.cos(np.tile(np.arange(N),4)*math.tau/N)*rr.ravel()],1)
        for r in range(3):
            for k in range(N): a0=r*N+k; a1=r*N+(k+1)%N; T_+=[[a0,a1,a1+N],[a0,a1+N,a0+N]]; q=lambda i,j:[(k+i)/N*6,(r+j)/3]; U+=[[q(0,0),q(1,0),q(1,1)],[q(0,0),q(1,1),q(0,1)]]
        nova("faixa",P,T_,U,4)
    if g.get("volei"): # joelheiras e meião: a própria perna, engrossada
        s=pele; n=normais(s["P"],s["T"]); y=s["P"][:,1]; pj=s["W"][:,[11,12,14,15]].sum(1)>.7; jy=jo[12][1]
        for nome_,y0_,y1_,gr in(("joelheira",jy-.065,jy+.085,.014),("meiao",.10,jy-.10,.0045)):
            ok=(y>y0_-.012)&(y<y1_+.012)&pj; f=ok[s["T"]].all(1); T_=s["T"][f]; k=np.clip(np.minimum(y-y0_+.012,y1_+.012-y)/.024,0,1)**.5; fr_=np.clip(n[:,2],0,1)*(nome_=="joelheira"); P=s["P"]+n*(gr*k+.006*fr_*k)[:,None]; P[ok,1]=np.clip(P[ok,1],y0_-.004,y1_+.004)
            an=np.arctan2(P[:,0]-np.sign(P[:,0])*jo[12][0],P[:,2]); U=np.stack([an/3.1416,(P[:,1])*4],1)[T_]; sup.append(dict(nome=nome_,op={},mt={},P=P,W=s["W"],T=T_,U=U))
    if g.get("bigode"): # a sobrancelha, virada bigode
        s=por_n["sobrancelha"]; u=np.unique(s["T"]); m_=-np.ones(len(s["P"]),int); m_[u]=range(len(u)); P=s["P"][u].copy(); pe=pele["P"][np.unique(pele["T"])]; 
        dt=por_n["dente"]["P"][np.unique(por_n["dente"]["T"])]; my=dt[:,1].mean()+.018
        for l in(1,-1):
            k=P[:,0]*l>0; c=P[k].mean(0); d=(P[k]-c)*[.95,1.7,1]; x=d[:,0]+l*.021; yy=d[:,1]-np.abs(x)*.38+my; z=[]
            for xi,yi in zip(x,yy): q=(pe[:,0]-xi)**2+(pe[:,1]-yi)**2+(pe[:,2]<jo[4][2]+.03)*9; i4=np.argsort(q)[:4]; z.append(pe[i4,2].max()+.0050)
            P[k]=np.stack([x,yy,z],1)
        nova("bigode",P,m_[s["T"]],s["U"],4,s["mt"])
    if g.get("colete"): # colete tático: o torso da farda, engrossado, com bolsos
        s=por_n["farda"]; y=s["P"][:,1]/A; ok=(y>.60)&(y<.815)&(abs(s["P"][:,0])<.165)&(s["W"][:,[5,6,7,8,9,10]].sum(1)<.25); f=ok[s["T"]].all(1); T_=s["T"][f]; n=normais(s["P"],s["T"]); P=s["P"]+n*.022; W=s["W"].copy()
        E=np.concatenate([T_[:,[0,1]],T_[:,[1,2]],T_[:,[2,0]]]); ch={(a_,b_) for a_,b_ in E.tolist()}; bd=[(a_,b_) for a_,b_ in ch if (b_,a_) not in ch]; nv=len(P); P2=np.concatenate([P,s["P"]+n*.002]); T_=T_.tolist(); U=(P[np.array(T_)][:,:,[0,1]]*3).tolist()
        for a_,b_ in bd: T_+=[[b_,a_,a_+nv],[b_,a_+nv,b_+nv]]; U+=[[[0,0],[.1,0],[.1,.1]],[[0,0],[.1,.1],[0,.1]]]
        sup.append(dict(nome="colete",op={},mt={},P=P2,W=np.concatenate([W,W]),T=np.array(T_),U=np.array(U)))
        fr=P[np.unique(s["T"][f])]; B=[];TB=[];UB=[]
        def bolso(cx,cy,w,h,e,frente=1):
            q=fr[(abs(fr[:,0]-cx)<w*.6)&(abs(fr[:,1]-cy)<h*.6)&(fr[:,2]*frente>jo[2][2]*frente)]; z=(q[:,2]*frente).max()*frente if len(q) else .15*frente; i0=len(B); M=5
            for lado_ in range(2):
                for j in range(M):
                    for i in range(M):
                        u_,v_=i/(M-1)*2-1,j/(M-1)*2-1; r=max(abs(u_),abs(v_)); k=1-.10*(r**6 if lado_ else 0); B.append([cx+u_*w/2*k,cy+v_*h/2*k,z+frente*((e*(1-.25*r**4)) if lado_ else -.02)])
            F=lambda l,i,j:i0+l*M*M+j*M+i
            def quad(a_,b_,c_,d_): 
                tt=[[a_,b_,c_],[a_,c_,d_]]; 
                for t_ in tt: t_=t_ if frente>0 else t_[::-1]; TB.append(t_); UB.append([[B[i][0]*3,B[i][1]*3] for i in t_])
            for j in range(M-1):
                for i in range(M-1): quad(F(1,i,j),F(1,i+1,j),F(1,i+1,j+1),F(1,i,j+1))
            for i in range(M-1): quad(F(0,i,0),F(0,i+1,0),F(1,i+1,0),F(1,i,0)); quad(F(1,i,M-1),F(1,i+1,M-1),F(0,i+1,M-1),F(0,i,M-1)); quad(F(0,0,i),F(1,0,i),F(1,0,i+1),F(0,0,i+1)); quad(F(1,M-1,i),F(0,M-1,i),F(0,M-1,i+1),F(1,M-1,i+1))
        for x_ in(-.095,0,.095): bolso(x_,.655*A,.080,.135,.035)
        bolso(-.075,.752*A,.085,.075,.018); bolso(.075,.752*A,.085,.060,.018); bolso(0,.70*A,.24,.24,.07,-1)
        nova("bolsos",B,TB,UB,2)
    if id=="china": # cordões brancos do capuz
        fr=por_n["moletom"]["P"][np.unique(por_n["moletom"]["T"])]
        for l in(1,-1):
            P=[];T_=[];U=[]; M=14; K=7; yy0=jo[3][1]-.045
            for i in range(M):
                yy=yy0-i*.017; xx=l*(.052+.006*math.sin(i*.6)); q=fr[(abs(fr[:,0]-xx)<.025)&(abs(fr[:,1]-yy)<.02)]; zz=(q[:,2].max() if len(q) else .1)+.004; rr=.0034 if i<M-2 else .0052
                for k in range(K): an=k*math.tau/K; P.append([xx+math.cos(an)*rr,yy,zz+math.sin(an)*rr])
            for i in range(M-1):
                for k in range(K): a0=i*K+k; a1=i*K+(k+1)%K; T_+=[[a0,a1,a1+K],[a0,a1+K,a0+K]]; U+=[[[0,0],[1,0],[1,1]],[[0,0],[1,1],[0,1]]]
            nova("cordao" if l>0 else "cordao2",P,T_,U,2)
    # grava
    ar=open(AQ/"saida"/(id+".bin"),"wb"); dn=por_n["dente"]["P"][np.unique(por_n["dente"]["T"])]; labio=pele["P"][np.unique(pele["T"])]; labio=labio[(abs(labio[:,0]-.018)<.008)&(abs(labio[:,1]-dn[:,1].mean())<.012)][:,2].max(); inf=dict(boca=[.018,float(dn[:,1].mean()-jo[4][1]),float(labio-jo[4][2])],ossos=[[ORD[i],PAI[i],jo[i].round(5).tolist()] for i in range(22)],sup=[])
    for s in sup:
        if leve and s["nome"] in("dente","cilio"): continue
        if len(s["T"])==0: print("VAZIO",s["nome"]); continue
        n=normais(s["P"],s["T"]); ch=np.concatenate([s["T"].reshape(-1,1).astype(np.float64),s["U"].reshape(-1,2).round(5)],1); un,inv=np.unique(ch,axis=0,return_inverse=True); v=un[:,0].astype(int); w=s["W"][v]; o4=np.argsort(-w,1)[:,:4]; w4=np.take_along_axis(w,o4,1); w4/=w4.sum(1,keepdims=True)
        F=inv.reshape(-1,3)[:,[0,2,1]] # Godot: frente no sentido horário
        for x,t in((s["P"][v],"f4"),(n[v],"f4"),(un[:,1:]*[1,-1]+[0,1],"f4"),(o4,"i4"),(w4,"f4"),(F,"i4")): ar.write(np.ascontiguousarray(x).astype(t).tobytes())
        inf["sup"].append(dict(nome=s["nome"],nv=len(v),nt=len(F),mt=s["mt"])); print("  ",s["nome"],len(v),len(F),s["mt"].get("diffuseTexture","-").split("/")[-1],"n" if "normalmapTexture" in s["mt"] else "")
    json.dump(inf,open(AQ/"saida"/(id+".json"),"w"))
def normais(P,T):
    n=np.zeros_like(P); f=np.cross(P[T[:,1]]-P[T[:,0]],P[T[:,2]]-P[T[:,0]])
    for k in range(3): np.add.at(n,T[:,k],f)
    return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
for i in sys.argv[sys.argv.index("--")+1:]:
    try: fazer(i)
    except Exception: import traceback; traceback.print_exc()
