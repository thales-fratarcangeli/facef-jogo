# Explosão volumétrica em 64 quadros (8x8): explosao.py <saida.png> <semente> [so_prova]
# rgb = raiz(luz/8); alfa = opacidade. O shader separa fogo de fumaça pelo canal mais fraco.
import sys,numpy as np
from PIL import Image
rng=np.random.default_rng(int(sys.argv[2])); prova=len(sys.argv)>3; N=256; f4=np.float32
def ruido(n,k):
    q=rng.random((k,k,k),dtype=f4); x=np.arange(n)*k/n; i=x.astype(int); t=(x-i).astype(f4); t=t*t*(3-2*t); j=(i+1)%k
    a=q[i]*(1-t)[:,None,None]+q[j]*t[:,None,None]; a=a[:,i]*(1-t)[None,:,None]+a[:,j]*t[None,:,None]; return a[:,:,i]*(1-t)+a[:,:,j]*t
M=160
def bolhas(n,k): # células: bojo redondo de couve-flor
    p=np.indices((3,3,3)).reshape(3,-1).T-1; pt=rng.random((k,k,k,3),dtype=f4); g=(np.indices((n,n,n),dtype=f4)*k/n); c=g.astype(int); d=np.full((n,n,n),9,f4)
    for o in p:
        q=[(c[a]+o[a]) for a in range(3)]; w=pt[q[0]%k,q[1]%k,q[2]%k]; e=sum((q[a]+w[...,a]-g[a])**2 for a in range(3)); d=np.minimum(d,e)
    return 1-np.sqrt(d)
B=bolhas(M,5)*.55+bolhas(M,11)*.28+bolhas(M,22)*.15; B=(B-B.min())/(B.max()-B.min()); R=ruido(M,6)*.5+ruido(M,13)*.3+ruido(M,29)*.2
def am(V,x,y,z): return V[(x*M).astype(np.int32)%M,(y*M).astype(np.int32)%M,(z*M).astype(np.int32)%M]
def tri(V,x,y,z):
    p=[q*M for q in (x,y,z)]; i=[np.floor(q).astype(np.int32) for q in p]; t=[(q-j).astype(f4) for q,j in zip(p,i)]; o=0
    for a in (0,1):
        for b in (0,1):
            for c in (0,1): o=o+V[(i[0]+a)%M,(i[1]+b)%M,(i[2]+c)%M]*(t[0] if a else 1-t[0])*(t[1] if b else 1-t[1])*(t[2] if c else 1-t[2])
    return o
K=17; dirs=rng.normal(size=(K,3)).astype(f4); dirs/=np.linalg.norm(dirs,axis=1,keepdims=True); dirs[:,1]=np.abs(dirs[:,1])*.95-.18; dirs[0]=0; vel=rng.uniform(.30,.62,K).astype(f4); rai=rng.uniform(.17,.32,K).astype(f4); rai[0]=.42
L=np.array([-.55,.75,.36],f4); L/=np.linalg.norm(L); st=60; zs=np.linspace(.95,-.95,st,dtype=f4); dz=1.9/st
ys,xs=np.mgrid[0:N,0:N].astype(f4); X=(xs/(N-1)*2-1); Y=1-ys/(N-1)*2; Z_=.84
def campo(x,y,z,t,am=am):
    cr=1-(1-t)**3.2; sobe=.30*t**1.3; d=np.full(x.shape,9,f4)
    for k in range(K):
        c=dirs[k]*vel[k]*cr; r=rai[k]*(.30+.92*cr); e=np.sqrt((x-c[0])**2+((y+.22-sobe*(1+.4*dirs[k,1])-c[1])*1.03)**2+(z-c[2])**2)-r; h=np.clip(.5+.5*(d-e)/.09,0,1); d=d*(1-h)+e*h-.09*h*(1-h)
    s=.42/(.55+.45*cr); u=t*.16; b=am(B,x*s+.5,(y-sobe*1.2)*s+.5-u,z*s+.5); n=am(R,x*1.3+.3,y*1.3-u*2,z*1.3+.7); return d-(b-.42)*.38*(.35+.65*cr)-(n-.5)*.07,b,n
def quadro(k):
    t=(k+.6)/64; T=np.ones((N,N),f4); C=np.zeros((N,N,3),f4); vivo=(X**2+Y**2)<1.0; calor0=1.32-t*2.7; 
    for z in zs:
        m=vivo&(T>.015)
        if not m.any(): break
        x,y=X[m]*Z_,Y[m]*Z_; zz=np.full(x.shape,z*Z_,f4); d,b,n=campo(x,y,zz,t,tri); ero=max(0,(t-.42)/.58); den=np.clip(-d/.05,0,1)*np.clip(1-ero*1.45+(n-.5)*2.4*min(1,ero*2),0,1); q=den>.004
        if not q.any(): continue
        ii=np.flatnonzero(m.ravel())[q]; den=den[q]; xq,yq,zq,bq,nq,dq=x[q],y[q],zz[q],b[q],n[q],d[q]
        som=np.zeros_like(den)
        for a in (.05,.13,.26): e,_,_=campo(xq+L[0]*a,yq+L[1]*a,zq+L[2]*a,t); som+=np.clip(-e/.05,0,1)
        lz=np.exp(-som*.85)*1.25+.16
        ca=np.clip(calor0+(0.50-bq)*2.3*(.35+t*1.6)+(nq-.5)*1.1+np.clip(-dq,0,.25)*1.6*(1-t),0,1.35)
        em=np.stack([ca**1.7*4.6,ca**3.4*1.75,ca**6.2*.42],-1); fu=np.stack([lz*.36,lz*.325,lz*.295],-1)*np.clip(1-ca*1.1,0,1)[:,None]
        a=1-np.exp(-den*(20-9*ero)*dz*2.0); Tr=T.ravel(); w=(Tr[ii]*a)[:,None]; Cr=C.reshape(-1,3); Cr[ii]+=w*(em+fu); Tr[ii]*=1-a
    al=1-T; bo=np.clip((1-np.sqrt(X**2+Y**2))/.12,0,1); c=C/np.maximum(al,.02)[...,None]; return np.dstack([np.sqrt(np.clip(c/8,0,1)),al*bo])
qs=[0,2,5,9,14,20,28,40,54] if prova else range(64); n=3 if prova else 8; A=np.zeros((n*N,n*N,4),f4)
for i,k in enumerate(qs): r,c=divmod(i,n); A[r*N:(r+1)*N,c*N:(c+1)*N]=quadro(k)
Image.fromarray((A*255+.5).astype(np.uint8),"RGBA").save(sys.argv[1])
if prova:
    c=A[...,:3]**2*8; g=c.min(-1,keepdims=True); c=(c-g)*1.5+g*.35; al=A[...,3:]; c=c*al+np.array([.02,.03,.05])*(1-al); c=c*(2.51*c+.03)/(c*(2.43*c+.59)+.14); Image.fromarray((np.clip(c,0,1)**(1/2.2)*255).astype("uint8")).save(sys.argv[1][:-4]+"v.jpg")
print("ok")
