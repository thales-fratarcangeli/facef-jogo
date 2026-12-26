# transcreve cada fala e compara com o texto: conferir.py <pasta>
import json,sys,os,re,unicodedata,difflib
import soundfile as sf
from scipy.signal import resample_poly
from faster_whisper import WhisperModel
D=os.path.dirname(os.path.abspath(__file__)); F=json.load(open(D+"/falas.json")); S=sys.argv[1]; so=sys.argv[2:] or list(F)
m=WhisperModel("small",device="cpu",compute_type="int8",cpu_threads=8,download_root=D+"/modelos/whisper")
n=lambda t: re.sub(r"[^a-z0-9 ]","",unicodedata.normalize("NFD",t.lower()).encode("ascii","ignore").decode()).split()
for i in so:
    q,t=F[i][:2]; s,_=m.transcribe(resample_poly(sf.read(f"{S}/{i}.ogg",dtype="float32")[0],2,3).astype("float32"),language="pt",beam_size=2); x=" ".join(a.text for a in s).strip(); r=difflib.SequenceMatcher(None," ".join(n(t))," ".join(n(x))).ratio(); print(f"{r:.2f} {i:14s} {x}" if r<.9 else f"{r:.2f} {i}",flush=True)
