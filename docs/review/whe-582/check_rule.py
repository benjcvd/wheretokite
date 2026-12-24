# Hours the not-low rule blocks (factor 0) or cuts in daylight 8-20 UTC: official vs model at several delays
import json
from datetime import datetime as D,timedelta as T
import math
ev=[(D.fromisoformat(a),b,c) for a,b,c in json.load(open("/tmp/whe582/lisbon2026.json"))]
def corr(a,h,hi):
    if hi: return a+T(minutes=10),h+.2+(h-2.96)*.1/.79
    return a,h-.1-(1.44-h)*.1/.79
A=[(*corr(*e),e[2]) for e in ev]
def off(t):
    for (a,x,_),(b,y,_) in zip(A,A[1:]):
        if a<=t<=b: return (x+y)/2+(x-y)/2*math.cos(math.pi*((t-a)/(b-a)))
O={}; k=0
t=D(2026,1,2)
while t<D(2026,12,30):
    while A[k+1][0]<t:k+=1
    (a,x,_),(b,y,_)=A[k],A[k+1]
    O[t]=(x+y)/2+(x-y)/2*math.cos(math.pi*((t-a)/(b-a)));t+=T(hours=1)
x=json.load(open("/tmp/whe582/om.json"))[0]["hourly"]
S={D.fromisoformat(a):v for a,v in zip(x["time"],x["sea_level_height_msl"])}
def fac(L,day):
    v=[L[day+T(hours=h)] for h in range(24)];lo,hi=min(v),max(v)
    return [min(1,max(0,((q-lo)/(hi-lo)-.15)/.15)) for q in v]
for d in (0,30,45,60,75,90):
    m={t:S[t-T(minutes=d)-T(minutes=(t-T(minutes=d)).minute)]*(1-((-d)%60)/60)+S[t-T(minutes=d)-T(minutes=(t-T(minutes=d)).minute)+T(hours=1)]*(((-d)%60)/60) for t in O}
    n=bad=miss=ob=0;day=D(2026,1,2)
    while day<D(2026,12,30):
        p,q=fac(O,day),fac(m,day)
        for h in range(8,20):
            n+=1;ob+=p[h]==0
            bad+=p[h]==0 and q[h]==1      # really low, app says fine
            miss+=p[h]==1 and q[h]==0     # fine, app blocks it
        day+=T(days=1)
    print("delay",d,"day hours",n,"officially blocked",ob,"| too low but counted fully",bad,"| fine but blocked",miss)
