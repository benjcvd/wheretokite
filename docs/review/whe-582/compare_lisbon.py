import re,json,urllib.request,os,statistics as st
from datetime import datetime as D,timedelta as T
L=open("/tmp/whe582/t2026.txt").read().split("\n")[21690:24986]
M=["JANEIRO","FEVEREIRO","MARÇO","ABRIL","MAIO","JUNHO","JULHO","AGOSTO","SETEMBRO","OUTUBRO","NOVEMBRO","DEZEMBRO"]
ev=[];mon=None;t=[];h=[]
for l in L:
    l=l.strip()
    if l in M: mon=M.index(l)+1;t=[];h=[]
    elif re.match(r"^\d\d:\d\d$",l):
        if h: t=[];h=[]
        t.append(l)
    elif re.match(r"^-?\d\.\d$",l): h.append(float(l))
    elif re.match(r"^\d\d(DOM|SEG|TER|QUA|QUI|SEX|SÁB)?$",l) and t:
        if len(t)!=len(h): print("bad",mon,l,t,h)
        else:
            for a,b in zip(t,h): ev.append((D(2026,mon,int(l[:2]),int(a[:2]),int(a[3:])),b))
        t=[];h=[]
ev.sort()
gaps=[(b[0]-a[0]).total_seconds()/3600 for a,b in zip(ev,ev[1:])]
print(len(ev),ev[0],ev[-1],"gap min/max",min(gaps),max(gaps),"days",len({e[0].date() for e in ev}))
ev=[(a,b,b>2.2) for a,b in ev]   # is high
json.dump([(a.isoformat(),b,c) for a,b,c in ev],open("/tmp/whe582/lisbon2026.json","w"))
f="/tmp/whe582/om.json"
if not os.path.exists(f):
    u="https://marine-api.open-meteo.com/v1/marine?latitude=38.70,38.70&longitude=-9.21,-9.42&hourly=sea_level_height_msl&timezone=GMT&start_date=2026-01-01&end_date=2026-12-30"
    open(f,"wb").write(urllib.request.urlopen(u,timeout=60).read())
for x in json.load(open(f)):
    tm=[D.fromisoformat(a) for a in x["hourly"]["time"]];v=x["hourly"]["sea_level_height_msl"]
    print("cell",x["latitude"],x["longitude"],"nulls",sum(a is None for a in v),"first",next((tm[i] for i in range(len(v)) if v[i] is not None),None))
    ex=[]
    for i in range(1,len(v)-1):
        a,b,c=v[i-1:i+2]
        if None in(a,b,c):continue
        if (b>=a and b>c)or(b<=a and b<c):
            d=a-2*b+c;s=max(-.5,min(.5,.5*(a-c)/d)) if d else 0
            ex.append((tm[i]+T(hours=s),b,b>a or b>c))
    for hi in(True,False):
        dt=[]
        for a,hgt,ish in ev:
            if ish!=hi: continue
            c=[e for e in ex if e[2]==hi and abs(e[0]-a)<T(hours=3)]
            if c:
                e=min(c,key=lambda e:abs(e[0]-a));dt.append((a,(a+T(minutes=10 if hi else 0)-e[0]).total_seconds()/60))
        d=[q for _,q in dt];d.sort()
        print("HIGH" if hi else "LOW","n",len(d),"Alcochete official minus model, min: mean %.0f median %.0f p5 %.0f p95 %.0f"%(st.mean(d),st.median(d),d[len(d)//20],d[-len(d)//20]),
          "by month",[round(st.mean([q for a,q in dt if a.month==m] or [0])) for m in range(1,13)])
