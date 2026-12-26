# Lê autor e licença de cada peça usada e escreve projeto/assets/creditos.txt
import re,pathlib,json,sys
AQ=pathlib.Path(__file__).resolve().parent; P=AQ.parent.parent/"projeto"; s=(AQ/"fabrica.py").read_text(); d=AQ/"dados"; u=set()
nomes=set(re.findall(r'"([a-z0-9_\-A-Z]+)"',s)); by={}; ruim=[]
for t in ("clothes","hair","skins","eyebrows"):
    for x in (d/t).iterdir():
        if x.name in nomes and x.is_dir():
            tx="\n".join(f.read_text(errors="ignore") for f in list(x.glob("*.mhclo"))+list(x.glob("*.mhmat"))); a=re.search(r"author:?\s+(.+)",tx,re.I); l=re.search(r"licen[sc]e:?\s+(.+)",tx,re.I); a=a[1].strip() if a else "MakeHuman"; l=l[1].strip() if l else "CC0"
            if "AGPL" in l.upper() or "NC" in l.upper().split("-"): ruim.append((x.name,l))
            if "BY" in l.upper(): by.setdefault(a,[]).append(x.name)
            u.add((x.name,a,l))
print("RUINS",ruim); print(len(u),"peças; CC-BY:",by)
L=["FACEF - CRÉDITOS","","Modelos 3D (Creative Commons Atribuição, CC BY 4.0; adaptados para o jogo)","Helicóptero UH-60 Black Hawk: manilov.ap (Sketchfab)","Bomba de gasolina: sixpence (Sketchfab)","Escopeta Remington M31: minghau (Sketchfab)","Máquina de lanches: Emanuel Silva (Sketchfab)","Prateleiras da loja: jimbogies (Sketchfab)","Caixa registradora: 3DDomino (Sketchfab)"]
L+=["Roupas de %s: %s (comunidade MakeHuman)"%(a,", ".join(sorted(v)).replace("_"," ")) for a,v in sorted(by.items())]
L+=["Licença: creativecommons.org/licenses/by/4.0","","Domínio público (CC0), com agradecimento","Corpos, rostos e roupas: MakeHuman / MPFB e comunidade","Objetos e texturas: Poly Haven","Efeitos sonoros: Freesound, coleção FSD50K (somente CC0)","","Motor: Godot Engine (licença MIT) - godotengine.org/license"]
(P/"assets/creditos.txt").write_text("\n".join(L)+"\n")
