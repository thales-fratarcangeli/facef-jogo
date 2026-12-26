#!/usr/bin/env python3
"""Resumo dos relatos que chegaram do jogo, agrupados. Uso: erros.py [quantos]"""
import json, sys, pathlib, collections, re
P=pathlib.Path(__file__).resolve().parent/"erros"; g=collections.OrderedDict(); so=lambda x,n=300: re.sub(r"[^\x20-\x7e\xa0-\uffff]"," ",str(x))[:n]
for f in sorted(P.glob("*.json"),reverse=True):
    try: d=json.loads(f.read_text())
    except ValueError: continue
    e=d.get("estado") or {}; er=d.get("erros") or [{}]; k=(d.get("tipo"),e.get("v"),er[0].get("texto") if d.get("tipo")=="erro" else e.get("cena")); g.setdefault(k,[]).append((f,d,e))
if not g: print("Nenhum relato chegou.")
for k,l in list(g.items())[:int(sys.argv[1]) if len(sys.argv)>1 else 20]:
    f,d,e=l[0]; print(f"\n[{so(k[0]).upper()}] {len(l)}x  versão {so(k[1],20)}  computadores: {len({x[2].get('quem') for x in l})}  último: {f.name}"); print("  ",so(e.get("so"),60),"|",so(e.get("video"),80),"|",so(e.get("qualidade"),10),"|",so(e.get("rede"),10),"| cena",so(e.get("cena"),30),"|",so(e.get("personagem"),12),"|",so(e.get("fps"),6),"FPS")
    for x in (d.get("erros") or [])[:4]: print("   -",so(x.get("texto"))); [print("       ",so(y,160)) for y in str(x.get("pilha","")).splitlines()[:5]]
    if k[0]!="erro": [print("    ",so(y,200)) for y in (str(d.get("motor",""))+"\n"+str(d.get("registro",""))).strip().splitlines()[-8:]]
