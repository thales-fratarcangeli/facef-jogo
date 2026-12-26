import base64, json, pathlib, subprocess
AQUI=pathlib.Path(__file__).resolve().parent
def assinar(d):
    t=json.dumps(d,separators=(",",":")); s=subprocess.run(["openssl","dgst","-sha256","-sign",str(AQUI/"chaves/privada.pem")],input=t.encode(),capture_output=True,check=True).stdout
    return json.dumps({"d":t,"s":base64.b64encode(s).decode()})
