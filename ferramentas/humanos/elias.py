# Elias, a coxinha bombada: corpo musculoso (MakeHuman, CC0) fundido numa coxinha.
# blender --background --python elias.py  -> saida/elias.bin + elias.json
import bpy, bmesh, sys, json, math, numpy as np, pathlib
from mathutils.kdtree import KDTree
AQ=pathlib.Path(__file__).resolve().parent
src=(AQ/"fabrica.py").read_text().rsplit("for i in sys.argv",1)[0]; a_="math.radians((15+3*d) if d>1 else 9)"; assert a_ in src; src=src.replace(a_,"math.radians(78 if d>1 else 38)") # punho fechado
ns={"__file__":str(AQ/"fabrica.py"),"__name__":"fab"}; exec(compile(src,"fabrica.py","exec"),ns)
ns["G"]["elias0"]=dict(alt=1.80,macro=dict(age=.5,muscle=1.0,weight=.62,height=.6,race=dict(asian=0,caucasian=1,african=0)),pele="young_caucasian_male2",alvos={},sobr="eyebrow006",pecas=[])
ns["fazer"]("elias0")
inf=json.load(open(AQ/"saida/elias0.json")); raw=(AQ/"saida/elias0.bin").read_bytes(); s=inf["sup"][0]; assert s["nome"]=="pele"
nv,nt=s["nv"],s["nt"]; o=0
def le(n,t,w):
    global o; a=np.frombuffer(raw,t,n*w,o).reshape(n,w); o+=n*w*4; return a.copy()
P=le(nv,"f4",3).astype(float); N=le(nv,"f4",3); U=le(nv,"f4",2); B=le(nv,"i4",4); W=le(nv,"f4",4); F=le(nt,"i4",3)
WG=np.zeros((nv,22)); [np.add.at(WG,(np.arange(nv),B[:,k]),W[:,k]) for k in range(4)]
J=np.array([x[2] for x in inf["ossos"]],float); O=ns["ORD"]; ix=O.index
# solda as costuras do mapa
_,pri,inv=np.unique(P.round(5),axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); P=P[pri]; WG=WG[pri]; F=inv[F]; F=F[(F[:,0]!=F[:,1])&(F[:,1]!=F[:,2])&(F[:,0]!=F[:,2])]
# membros engrossados em volta do osso
GR={"braco":2.35,"antebraco":2.15,"mao":1.65,"coxa":1.55,"canela":1.75,"pe":1.42}; FIM={"braco":"antebraco","antebraco":"mao","coxa":"canela","canela":"pe"}
Q=P*0; tot=np.zeros(len(P)); DX=.25
for i,n in enumerate(O):
    b=n[:-2] if n[-2:] in("_e","_d") else n; w=WG[:,i:i+1]
    if b in GR:
        a=J[i]; k=GR[b]
        if b in FIM: d=J[ix(FIM[b]+n[-2:])]-a
        elif b=="mao": d=a-J[ix("antebraco"+n[-2:])]
        else: d=np.array([0,1.,0])
        d=d/np.linalg.norm(d); v=P-a; al=(v@d)[:,None]*d; X=a+al*(1.12 if b=="mao" else 1)+(v-al)*k
        if b in("braco","antebraco","mao"): X=X+[DX*np.sign(a[0]),0,0]
        else: X=X+[.075*np.sign(a[0]),0,0]
    else: X=P.copy()
    Q+=X*w
for n in("braco","antebraco","mao"): 
    for l in("_e","_d"): J[ix(n+l),0]+=DX*np.sign(J[ix(n+l),0])
for n in("coxa","canela","pe"):
    for l in("_e","_d"): J[ix(n+l),0]+=.075*np.sign(J[ix(n+l),0])
memb=sum(WG[:,ix(n+l)] for n in GR for l in("_e","_d")); f=(memb[F]>.25).all(1)
def obj(nome,V,T): m=bpy.data.meshes.new(nome); m.from_pydata(V.tolist(),[],T.tolist()); m.update(); ob=bpy.data.objects.new(nome,m); bpy.context.collection.objects.link(ob); return ob
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob,do_unlink=True)
# coordenadas do jogo direto (y para cima)
bm=bmesh.new(); vs=[bm.verts.new(p) for p in Q]
for t in F[f]:
    try: bm.faces.new([vs[a] for a in t[::-1]])
    except ValueError: pass
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context="VERTS"); bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=0); bmesh.ops.triangulate(bm,faces=bm.faces)
m=bpy.data.meshes.new("membros"); bm.to_mesh(m); obs=[bpy.data.objects.new("membros",m)]; bpy.context.collection.objects.link(obs[0])
def bola(c,r,g=(0,0,0),seg=40):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg,ring_count=seg//2,location=c,scale=r,rotation=g); obs.append(bpy.context.object)
# a coxinha: gota de y=.80 até a pontinha
Y0,Y1=.82,2.26; M=72; K=64
def perfil(u): # raio pela altura (0..1): cintura, peito largo e a pontinha
    k=[(0,.0),(.015,.12),(.05,.215),(.12,.275),(.22,.325),(.34,.385),(.42,.392),(.50,.365),(.60,.292),(.70,.212),(.80,.143),(.88,.094),(.94,.063),(.975,.044),(.992,.026),(1,.0)]
    return float(np.interp(u,[x[0] for x in k],[x[1] for x in k]))
V=[];T=[]
for i in range(M+1):
    u=i/M; r=max(perfil(u),.0015); y=Y0+(Y1-Y0)*u
    for k in range(K): a=k*math.tau/K; V.append([math.cos(a)*r+.02*u**3,y,math.sin(a)*r*.90])
for i in range(M):
    for k in range(K): a0=i*K+k; a1=i*K+(k+1)%K; T+=[[a0,a0+K,a1+K],[a0,a1+K,a1]]
i0=len(V); V+=[[0,Y0,0],[.02,Y1,0]]
for k in range(K): T+=[[i0,k,(k+1)%K],[i0+1,M*K+(k+1)%K,M*K+k]]
obs.append(obj("gota",np.array(V),np.array(T)))
for l in(1,-1): # ombro, trapézio, costas e quadril (o resto é esculpido depois)
    bola((.375*l,1.475,.005),(.175,.150,.165),(0,0,-.35*l)); bola((.23*l,1.55,-.03),(.20,.085,.12),(0,0,-.50*l)); bola((.25*l,1.29,-.10),(.17,.21,.17),(0,0,-.2*l)); bola((.145*l,.88,0),(.185,.15,.195))
bpy.ops.object.select_all(action="DESELECT")
for ob in obs: ob.select_set(True)
bpy.context.view_layer.objects.active=obs[0]; bpy.ops.object.join(); ob=bpy.context.object; bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
rm=ob.modifiers.new("r","REMESH"); rm.mode="VOXEL"; rm.voxel_size=.0095; rm.use_smooth_shade=True
sm=ob.modifiers.new("s","CORRECTIVE_SMOOTH") if False else ob.modifiers.new("s","SMOOTH"); sm.factor=.5; sm.iterations=14
dg=bpy.context.evaluated_depsgraph_get(); me=ob.evaluated_get(dg).to_mesh(); me.calc_loop_triangles(); n=len(me.vertices); V=np.empty(n*3); me.vertices.foreach_get("co",V); V=V.reshape(-1,3); T=np.empty(len(me.loop_triangles)*3,np.int32); me.loop_triangles.foreach_get("vertices",T); T=T.reshape(-1,3)
print("ELIAS malha",n,len(T),V.min(0),V.max(0))
# escultura do tronco: peitoral, tanquinho, oblíquos e costas
N0=ns["normais"](V,T); y=V[:,1]; x=abs(V[:,0]); fr=np.clip((V[:,2]-.04)/.10,0,1); tr_=np.clip((.40-x)/.08,0,1)
def placa(cx,cy,a,b,e=3.0,giro=0.0):
    dx=x-cx; dy=y-cy; X=dx*math.cos(giro)+dy*math.sin(giro); Y=-dx*math.sin(giro)+dy*math.cos(giro); r=(abs(X/a)**e+abs(Y/b)**e)**(1/e); return np.clip(1-r**2.2,0,1)**.55
D=.062*placa(.150,1.385,.148,.105,2.6,.12)
for j,(cy,am) in enumerate([(1.235,.030),(1.150,.031),(1.065,.028),(.995,.018)]): D=np.maximum(D,am*placa(.062,cy,.060,.041,3.2))
for j in range(4): D=np.maximum(D,.020*placa(.205+.012*j,1.235-.062*j,.052,.027,2.4,.55))
D=D*fr*tr_-.012*np.exp(-(x/.010)**2)*fr*np.clip((1.47-y)/.05,0,1)*np.clip((y-.97)/.05,0,1)
co_=np.clip((-V[:,2]-.02)/.10,0,1); D+=co_*(.035*placa(.15,1.40,.13,.13,2.4)-.022*np.exp(-(x/.016)**2)*np.clip((1.55-y)/.08,0,1)*np.clip((y-.95)/.08,0,1)); V=V+N0*D[:,None]
# pesos: do membro mais próximo, com o tronco na coxinha
kd=KDTree(int((memb>.25).sum())); ids=np.flatnonzero(memb>.25); [kd.insert(Q[i],int(i)) for i in ids]; kd.balance(); NW=np.zeros((n,22)); dist=np.zeros(n)
for i in range(n):
    r=kd.find_n(V[i],6); d=np.array([x[2] for x in r]); w=1/(d+.004)**2; NW[i]=(WG[[x[1] for x in r]]*w[:,None]).sum(0)/w.sum(); dist[i]=d[0]
y=V[:,1]; tr=np.zeros((n,22)); g=lambda a,b:np.clip((y-a)/(b-a),0,1)
q=1-g(.90,1.05); ca=g(1.50,1.66); c=g(1.02,1.22); tr[:,0]=q; tr[:,1]=(1-q)*(1-c); tr[:,2]=(1-q)*c*(1-ca); tr[:,4]=(1-q)*c*ca
xs=abs(V[:,0]); mem=np.clip(1-(dist-.012)/.050,0,1); br=NW[:,5:11].sum(1); pe=NW[:,11:17].sum(1)
mem*=np.where(br>pe,np.clip((xs-.30)/.12,0,1),np.clip((.93-y)/.10,0,1)); mem=mem[:,None]
so=NW.copy(); so[:,[0,1,2,3,4,17,18,19,20,21]]=0; soma=so.sum(1,keepdims=True); so/=np.maximum(soma,1e-6); mem=mem*(soma>.05); NW=so*mem+tr*(1-mem); 
E=np.concatenate([T[:,[0,1]],T[:,[1,2]],T[:,[2,0]]])
for _ in range(10): # alisa a emenda dos pesos
    ac=NW.copy(); ct=np.ones(n); np.add.at(ac,E[:,0],NW[E[:,1]]); np.add.at(ct,E[:,0],1); NW=ac/ct[:,None]
reg=((br>pe)&(NW[:,5:11].sum(1)>.55)).astype(float) # 1 = braço (o shader pinta a luva)
J[ix("cabeca")]=[0,1.60,0]; J[ix("pescoco")]=[0,1.52,0]
def grava(ar,P,N,U2,NW,T):
    o4=np.argsort(-NW,1)[:,:4]; w4=np.take_along_axis(NW,o4,1); w4/=w4.sum(1,keepdims=True)
    for x,t in((P,"f4"),(N,"f4"),(P[:,:2],"f4"),(np.stack([P[:,2],U2],1),"f4"),(o4,"i4"),(w4,"f4"),(T[:,[0,2,1]],"i4")): ar.write(np.ascontiguousarray(x).astype(t).tobytes())
ar=open(AQ/"saida/elias.bin","wb"); grava(ar,V,ns["normais"](V,T),reg,NW,T)
def frente(yy,x=0): k=(abs(V[:,1]-yy)<.02)&(abs(V[:,0]-x)<.02); return V[k,2].max()
json.dump(dict(nv=n,nt=len(T),ossos=[[O[i],ns["PAI"][i],J[i].round(5).tolist()] for i in range(22)],face={"%.2f"%yy:[float(frente(yy)),float(frente(yy,.07))] for yy in(1.60,1.65,1.70,1.75,1.80,1.85,1.90)},cinto=float(frente(.95))),open(AQ/"saida/elias.json","w"))
