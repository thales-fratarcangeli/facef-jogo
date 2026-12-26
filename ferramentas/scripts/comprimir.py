# Marca as texturas 3D para compressão de vídeo (4x menos memória): comprimir.py <projeto>
import sys,pathlib,re
n=0
for d in ("gente","modelos","texturas"):
    for f in (pathlib.Path(sys.argv[1])/"assets"/d).rglob("*.import"):
        s=f.read_text()
        if 'importer="texture"' not in s or "compress/mode=2" in s: continue
        nor=bool(re.search(r"(_n|_nor|_nor_gl.*|normal.*|nrm)\.(png|jpg)\.import$",f.name,re.I))
        s=s.replace("compress/mode=0","compress/mode=2").replace("mipmaps/generate=false","mipmaps/generate=true").replace("detect_3d/compress_to=1","detect_3d/compress_to=0")
        if nor: s=s.replace("compress/normal_map=0","compress/normal_map=1")
        f.write_text(s); n+=1
print(n,"texturas marcadas")
