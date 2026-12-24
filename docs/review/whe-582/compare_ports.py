import re,json,urllib.request,statistics as st
from datetime import datetime as D,timedelta as T
txt=open("/tmp/whe582/t2026.txt").read()
M=["JANEIRO","FEVEREIRO","MARÇO","ABRIL","MAIO","JUNHO","JULHO","AGOSTO","SETEMBRO","OUTUBRO","NOVEMBRO","DEZEMBRO"]
def parse(s,ml):
    ev=[];mon=None;t=[];h=[]
    for l in s.split("\n"):
        l=l.strip()
        if l in M: mon=M.index(l)+1;t=[];h=[]
        elif mon is None: continue
        elif re.match(r"^\d\d:\d\d$",l):
            if h: t=[];h=[]
            t.append(l)
        elif re.match(r"^-?\d\.\d$",l): h.append(float(l))
        elif re.match(r"^\d\d(DOM|SEG|TER|QUA|QUI|SEX|SÁB)?$",l) and t:
            if len(t)==len(h):
                for a,b in zip(t,h):
                    try: ev.append((D(2026,mon,int(l[:2]),int(a[:2]),int(a[3:])),b>ml))
                    except ValueError: pass
            t=[];h=[]
    return sorted(set(ev))
P=[("VIANA",r"VIANA DO CASTELO",41.69,-8.95,2.0),("LEIX",r"LEIX",41.19,-8.80,2.0),("PENICHE","PENICHE",39.35,-9.45,2.0),("CASCAIS","CASCAIS",38.68,-9.46,2.08),("SINES","SINES",37.95,-8.95,2.0),("LAGOS","LAGOS",37.05,-8.65,2.0),("FARO","FARO",36.93,-7.85,2.0)]
pages=re.split(r"\n=====PAGE \d+\n",txt)
u="https://marine-api.open-meteo.com/v1/marine?latitude=%s&longitude=%s&hourly=sea_level_height_msl&timezone=GMT&start_date=2026-01-01&end_date=2026-12-30"%(",".join(str(p[2]) for p in P),",".join(str(p[3]) for p in P))
R=json.load(urllib.request.urlopen(u,timeout=50))
for p,x in zip(P,R):
    pg="\n".join(q for q in pages if re.search(p[1],q[:400],re.I) and "Horas do Fuso" in q and len(re.findall(r"\d\d:\d\d",q))>100 and "horárias" not in q[:400])
    ev=parse(pg,p[4]);tm=[D.fromisoformat(a) for a in x["hourly"]["time"]];v=x["hourly"]["sea_level_height_msl"]
    o={True:[],False:[]}
    for i in range(1,len(v)-1):
        a,b,c=v[i-1:i+2]
        if None in(a,b,c):continue
        if (b>=a and b>c)or(b<=a and b<c):
            hi=b>=a and b>c;d=a-2*b+c;e=tm[i]+T(hours=.5*(a-c)/d if d else 0)
            n=[(q[0]-e).total_seconds()/60 for q in ev if q[1]==hi and abs(q[0]-e)<T(hours=3)]
            if n:o[hi].append(min(n,key=abs))
    print(p[0],"cell",x["latitude"],x["longitude"],"events",len(ev),*[("HIGH" if k else "LOW")+" official-model median %.0f min (n%d)"%(st.median(w),len(w)) if w else "none" for k,w in o.items()])
