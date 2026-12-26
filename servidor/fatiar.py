"""Corta os arquivos em pedaços pelo conteúdo: ao atualizar, só os pedaços diferentes são baixados."""
from multiprocessing import Pool
import sys, json, hashlib, pathlib, numpy as np
from comum import assinar
def blocos(cam):
    b=open(cam,"rb").read(); n=len(b); d=np.frombuffer(b,np.uint8); cortes=[]; J=16<<20
    for o in range(0,max(0,n-7),J): # por janelas, para não encher a memória
        x=d[o:min(o+J+7,n)]; h=np.zeros(len(x)-7,np.uint32)
        for i in range(8): h*=np.uint32(16777619); h^=x[i:len(x)-7+i]
        h^=h>>np.uint32(15); h*=np.uint32(2654435761); cortes.append(np.nonzero((h>>np.uint32(15))==77)[0]+o)
    cortes=np.concatenate(cortes) if cortes else []
    r=[]; a=0
    def poe(f):
        nonlocal a
        while f-a>1<<20: r.append([hashlib.sha256(b[a:a+(1<<20)]).hexdigest()[:32],1<<20]); a+=1<<20
        if f>a: r.append([hashlib.sha256(b[a:f]).hexdigest()[:32],f-a]); a=f
    for c in cortes:
        if c-a>=32768: poe(int(c))
    poe(n); return {"sha":hashlib.sha256(b).hexdigest(),"tam":n,"blocos":r}
if __name__=="__main__":
    base=pathlib.Path(sys.argv[1]); v=int(sys.argv[2])
    fs=[f for p in("windows","linux") for f in sorted((base/p).glob("FacefJogo*"))]
    with Pool(4) as q: tudo=dict(zip(fs,q.map(blocos,fs,1)))
    for p in("windows","linux"):
        m={"v":v,"arquivos":{f.name:tudo[f] for f in fs if f.parent.name==p}}; (base/f"{p}.json").write_text(assinar(m)); (base/f"{p}_local.json").write_text(json.dumps(m)); print(p,{k:len(x["blocos"]) for k,x in m["arquivos"].items()})
    (base/"versao.json").write_text(assinar({"v":v}))
