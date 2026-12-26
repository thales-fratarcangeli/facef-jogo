import sys,pathlib
from PIL import Image,ImageDraw
d=pathlib.Path(sys.argv[1]); l=[]
for t in sys.argv[3:]:
    for x in sorted((d/t).iterdir()):
        th=list(x.glob("*.thumb")) if x.is_dir() else []
        if th: l.append((x.name,th[0]))
C=16; W=125; im=Image.new("RGB",(C*W,((len(l)+C-1)//C)*(W+12))); g=ImageDraw.Draw(im)
for i,(n,f) in enumerate(l):
    try: a=Image.open(f).convert("RGB"); a.thumbnail((W,W)); im.paste(a,(i%C*W,i//C*(W+12)+12))
    except Exception: pass
    g.text((i%C*W+1,i//C*(W+12)),n[-21:],fill=(255,255,0))
im.save(sys.argv[2],quality=88); print(len(l),im.size)
