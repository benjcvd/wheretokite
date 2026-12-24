import json,datetime as D
# (month): days listed with >=50 cm ; days listed below 50 ; from the table's Jan-May pages
G={1:[2,3,4,5,6,21,31],2:[1,2,3,4,5,17,18,19,20,21],3:[1,2,3,4,5,6,17,18,19,20,21,22,23,30,31],4:[1,2,3,4,15,16,17,18,19,20,21,29,30],5:[1,2,3,14,15,16,17,18,19,20,21,30,31]}
S={1:[1,19,20,22,23],2:[16,22],3:[7,24,29],4:[5,14,28],5:[4,13,29]}
h=json.load(open('/tmp/whe579/sea1.json'))['hourly'];days={}
for t,v in zip(h['time'],h['sea_level_height_msl']):
    if v is None: continue
    t=D.datetime.fromisoformat(t);t+=D.timedelta(hours=1 if t>=D.datetime(2026,3,29,1) else 0)
    days.setdefault(t.date(),{})[t.hour]=v
print('missing',sum(v is None for v in h['sea_level_height_msl']))
days={d:x for d,x in days.items() if len(x)>=23 and d.month<6 and d!=D.date(2026,5,28)}
kind=lambda d:'good' if d.day in G[d.month] else 'shallow' if d.day in S[d.month] else 'dry'
from collections import Counter
print(Counter(map(kind,days)))
for th in (None,.5,.55,.6,.65):
    c=Counter();bad=[]
    for d,x in days.items():
        lo,hi=min(x.values()),max(x.values())
        ok=lambda k:((x[k]-lo)/(hi-lo)>=.6) if th is None else x[k]>=th
        if any(ok(k) and ok(k+1) for k in range(10,18)):
            c[kind(d)]+=1
            if kind(d)=='dry':bad.append((str(d),round(max(x[k] for k in range(10,19)),2)))
    print(th or 'relative',dict(c),bad if th else '')
