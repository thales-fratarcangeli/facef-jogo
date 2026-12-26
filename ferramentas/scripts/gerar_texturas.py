"""Decalques e partículas procedurais."""
import numpy as np, pathlib
from PIL import Image
from scipy.ndimage import gaussian_filter
OUT=pathlib.Path(__file__).resolve().parents[2]/"projeto/assets/gerados"; R=np.random.default_rng(5); N=512
y,x=np.mgrid[-1:1:N*1j,-1:1:N*1j]; r=np.hypot(x,y); an=np.arctan2(y,x)
def ns(s): a=gaussian_filter(R.standard_normal((N,N)),s,mode="wrap"); return a/a.std()
def salva(n,cor,a): Image.fromarray((np.dstack([*cor,np.clip(a,0,1)])*255).clip(0,255).astype("uint8")).save(OUT/n)
um=np.ones((N,N))
for i in range(3):
    c=.42-r+ns(28)*.06+ns(9)*.018
    for _ in range(70):
        t=R.uniform(0,6.28); d=R.uniform(.3,.9)**.8; s=R.uniform(.006,.045)*(1.2-d); dx=x-d*np.cos(t); dy=y-d*np.sin(t); u=dx*np.cos(t)+dy*np.sin(t); w=-dx*np.sin(t)+dy*np.cos(t); c=np.maximum(c,(s-np.hypot(u/R.uniform(1,3.5),w))*3)
    if i==2:
        for _ in range(9):
            px=R.uniform(-.3,.3); L=R.uniform(.3,.85); c=np.maximum(c,np.where((y>0)&(y<L),(.022-np.abs(x-px-ns(60)*.004))*3,-1))
    a=np.clip(c/.035,0,1); e=.6+.4*np.clip(c/.25,0,1)+ns(14)*.06
    salva(f"sangue{i+1}.png",(.40*(1.45-e*.7),.022*um,.016*um),a*.94)
h=np.clip((.11-r+ns(5)*.012)/.03,0,1); k=np.clip((.38-r+ns(12)*.07)/.25,0,1)*.65; salva("buraco.png",(.32*(1-h)*um+.01,.30*(1-h)+.01,.28*(1-h)+.01),np.maximum(h,k*(r<.6)))
f=np.exp(-r*5)*1.6+np.exp(-r*2.7)*np.abs(np.cos(an*2.5+.6))**7*1.5; f=f*np.clip(1.0-r,0,1); salva("clarao.png",(um,np.clip(.62+f*.4,0,1),np.clip(.25+f*.6,0,1)),f)
s=np.clip((1-r),0,1)**1.4*np.clip(.65+ns(30)*.25+ns(10)*.1,0,1); salva("fumaca.png",(um,um,um),s)
q=np.clip(ns(4)*.5+.5,0,1); Image.fromarray((np.clip(.5+ns(40)*.17+ns(12)*.09+ns(3)*.05,0,1)*255).astype("uint8")).save(OUT/"ruido.png")
# facho de lanterna com anéis de lente
g=np.clip(1-r,0,1)**.55*(.82+.12*np.cos(r*23)+ns(40)*.05)*(r<.97); Image.fromarray((np.clip(gaussian_filter(g,3),0,1)*255).astype("uint8")).convert("RGB").save(OUT/"facho.png")
Image.open(OUT/"sangue1.png").resize((256,256)).save(OUT.parent.parent/"icone.png")
print("texturas ok")
