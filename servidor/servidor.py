#!/usr/bin/env python3
"""Servidor do Facef: entrega as atualizações publicadas e leva a partida (WebSocket em /jogo) até o jogo do host.
Só escuta neste computador; quem expõe na internet é o túnel do cloudflared, com endereço sorteado a cada vez."""
import asyncio, json, os, re, subprocess, sys, time, urllib.request, pathlib
from comum import AQUI, assinar
PUB=AQUI/"publicado"; PORTA=8777; JOGO=27455; vagas=asyncio.Semaphore(80); LOCAL="--local" in sys.argv
def log(*a): print(time.strftime("%H:%M:%S"),*a,flush=True)
def atual():
    try: return json.load(open(PUB/"atual.json"))["v"]
    except Exception: return 0
async def responde(w,cod,corpo=b"",tipo="application/json",extra=""):
    w.write(f"HTTP/1.1 {cod}\r\nContent-Type: {tipo}\r\nContent-Length: {len(corpo)}\r\nCache-Control: no-store\r\n{extra}Connection: close\r\n\r\n".encode()+corpo); await w.drain()
ERROS=AQUI/"erros"; recentes=[]
def guardar_erro(b):
    """O conteúdo vem de fora: só é guardado como texto, com limite de tamanho e de quantidade."""
    d=json.loads(b.decode("utf-8")); tipo=d.get("tipo") if isinstance(d,dict) else None
    if tipo not in("erro","travou","caiu"): raise ValueError("tipo")
    ERROS.mkdir(exist_ok=True); agora=time.time(); recentes[:]=[x for x in recentes if agora-x<3600]
    if len(recentes)>=120 or sum(1 for _ in ERROS.glob("*.json"))>=3000: return
    recentes.append(agora); n=f"{time.strftime('%Y%m%d-%H%M%S')}_{len(recentes):03d}_{tipo}.json"; (ERROS/n).write_text(json.dumps(d,ensure_ascii=False,indent=1)); log("chegou relato:",tipo,n)
    if not LOCAL:
        try: subprocess.Popen(["notify-send","-a","Facef","Facef: chegou um relato",{"erro":"Deu erro no jogo.","travou":"O jogo travou.","caiu":"O jogo fechou sozinho."}[tipo]],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        except OSError: pass
async def arquivo(w,cam,o,n,cod,tipo,extra=""):
    w.write(f"HTTP/1.1 {cod}\r\nContent-Type: {tipo}\r\nContent-Length: {n}\r\nCache-Control: no-store\r\n{extra}Connection: close\r\n\r\n".encode())
    with open(cam,"rb") as f:
        f.seek(o)
        while n>0:
            b=f.read(min(n,262144))
            if not b: break
            w.write(b); await w.drain(); n-=len(b)
async def cano(a,b):
    try:
        while (d:=await a.read(65536)): b.write(d); await b.drain()
    except Exception: pass
    finally:
        try: b.close()
        except Exception: pass
async def cliente(r,w):
    try:
        async with vagas:
            cab=await asyncio.wait_for(r.readuntil(b"\r\n\r\n"),15); met,cam,_=cab.split(b"\r\n",1)[0].decode("latin1").split(" ",2); cam=cam.split("?")[0]; v=atual()
            if met=="POST" and cam=="/erro":
                m=re.search(rb"\r\n[Cc]ontent-[Ll]ength: *(\d{1,7})\r\n",cab); n=int(m[1]) if m else 0
                if not 0<n<=98304: return await responde(w,"413 Payload Too Large")
                b=await asyncio.wait_for(r.readexactly(n),20)
                try: guardar_erro(b)
                except (ValueError,UnicodeDecodeError,RecursionError): return await responde(w,"400 Bad Request")
                return await responde(w,"200 OK",b"{}")
            if met not in("GET","HEAD"): return await responde(w,"405 Method Not Allowed")
            if cam=="/jogo":
                try: jr,jw=await asyncio.open_connection("127.0.0.1",JOGO)
                except OSError: return await responde(w,"503 Service Unavailable",b"sala fechada","text/plain")
                log("jogador entrando"); jw.write(cab); await jw.drain(); await asyncio.gather(cano(r,jw),cano(jr,w)); log("jogador saiu"); return
            if cam=="/versao" and v: return await responde(w,"200 OK",(PUB/str(v)/"versao.json").read_bytes())
            if (m:=re.fullmatch(r"/manifesto/(windows|linux)",cam)) and v: log("alguém está atualizando para a versão",v,m[1]); return await responde(w,"200 OK",(PUB/str(v)/f"{m[1]}.json").read_bytes())
            if m:=re.fullmatch(r"/bloco/(\d{1,6})/(windows|linux)/(FacefJogo\.(?:pck|exe|x86_64|zfim))/(\d{1,12})/(\d{1,8})",cam):
                f=PUB/m[1]/m[2]/m[3]; o,n=int(m[4]),int(m[5])
                if not f.is_file() or n>8<<20 or o+n>f.stat().st_size: return await responde(w,"404 Not Found")
                return await arquivo(w,f,o,n,"200 OK","application/octet-stream")
            if cam=="/Facef_Instalador.exe" and (f:=PUB/"Facef_Instalador.exe").is_file():
                t=f.stat().st_size; m=re.search(rb"\r\n[Rr]ange: bytes=(\d+)-(\d*)",cab); ex='Accept-Ranges: bytes\r\nContent-Disposition: attachment; filename="Facef_Instalador.exe"\r\n'
                if m:
                    a=int(m[1]); b=min(int(m[2]) if m[2] else t-1,t-1)
                    if a>b: return await responde(w,"416 Range Not Satisfiable")
                    return await arquivo(w,f,a,b-a+1,"206 Partial Content","application/octet-stream",ex+f"Content-Range: bytes {a}-{b}/{t}\r\n")
                log("baixando o instalador"); return await arquivo(w,f,0,0 if met=="HEAD" else t,"200 OK","application/octet-stream",ex)
            if cam=="/": return await responde(w,"200 OK",f'<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width"><title>Facef</title><body style="background:#08080a;color:#ddd;font:20px system-ui;text-align:center;padding:12vh 20px"><h1 style="color:#c02015;font-size:64px;margin:0">FACEF</h1><p>Versão {v} para Windows</p><p><a style="color:#fff;background:#8c170f;padding:14px 26px;border-radius:6px;text-decoration:none" href="/Facef_Instalador.exe">Baixar instalador</a></p>'.encode(),"text/html; charset=utf-8")
            await responde(w,"404 Not Found")
    except Exception as e:
        if not isinstance(e,(ConnectionError,asyncio.IncompleteReadError,asyncio.TimeoutError)): log("erro",repr(e))
    finally:
        try: w.close()
        except Exception: pass
def anunciar(u):
    q=urllib.request.Request("https://ntfy.sh/"+(AQUI/"chaves/topico").read_text().strip(),data=assinar({"u":u,"t":int(time.time())}).encode(),headers={"User-Agent":"servidor/1"}); urllib.request.urlopen(q,timeout=15).read()
async def tunel():
    while True:
        p=await asyncio.create_subprocess_exec(str(AQUI/"cloudflared"),"tunnel","--config","/dev/null","--no-autoupdate","--url",f"http://127.0.0.1:{PORTA}",stdout=asyncio.subprocess.DEVNULL,stderr=asyncio.subprocess.PIPE,env={**os.environ,"NO_AUTOUPDATE":"1"}); u=""
        async def avisa():
            await asyncio.sleep(6)
            while True:
                try: await asyncio.to_thread(anunciar,u); log("endereço anunciado"); await asyncio.sleep(3600)
                except Exception as e: log("anúncio falhou",repr(e)); await asyncio.sleep(30)
        t=None
        try:
            async for l in p.stderr:
                l=l.decode(errors="replace")
                if not u and (m:=re.search(r"https://[a-z0-9-]+\.trycloudflare\.com",l)): u=m[0]; (AQUI/"endereco.txt").write_text(u+"\n"); log("no ar:",u); t=asyncio.create_task(avisa())
                elif " ERR " in l: log("túnel:",l.strip()[:200])
        finally:
            if t: t.cancel()
            if p.returncode is None: p.terminate()
        log("túnel caiu, religando"); await asyncio.sleep(5)
async def main():
    s=await asyncio.start_server(cliente,"127.0.0.1",PORTA,limit=16384); log("servidor local na porta",PORTA,"versão",atual())
    if LOCAL: await s.serve_forever()
    else: await tunel()
try: asyncio.run(main())
except KeyboardInterrupt: pass
