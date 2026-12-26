"""Acha 'if a: x; if b: y' seguido de elif/else no mesmo recuo: o GDScript liga o elif/else ao if de dentro."""
import re,glob,sys
n=0
for f in sorted(glob.glob(sys.argv[1]+"/scripts/*.gd")):
    L=open(f).read().split("\n")
    for i in range(len(L)-1):
        a=re.match(r"(\t*)(if|elif|for|while)\b.*?:\s.*;\s*if [^;]*?: ",L[i]) or re.match(r"(\t*)(if|elif)\b[^;]*?: if [^;]*?: ",L[i]); b=re.match(r"(\t*)(elif|else)\b",L[i+1])
        if a and b and a.group(1)==b.group(1): n+=1; print("SCRIPT ERROR armadilha",f"{f}:{i+1}",L[i].strip()[:160])
print("ARMADILHAS",n)
