import json,datetime as D
# René Egli 2026 table: month -> {day: (local time, cm)}
def seq(m,s):
    return {(m,int(a)):(b,int(c)) for a,b,c in (x.split() for x in s.split(','))}
T={}
T|=seq(6,"1 14:54 60,2 15:28 55,3 16:04 45,12 11:54 45,13 12:43 75,14 13:32 90,15 14:21 90,16 15:11 105,17 16:02 90,18 16:54 85,19 17:47 75,20 18:42 45,29 14:08 45,30 14:43 55")
T|=seq(7,"1 15:17 55,2 15:51 55,3 16:27 45,4 17:05 45,12 12:33 50,13 13:26 80,14 14:16 90,15 15:04 105,16 15:50 105,17 16:35 90,18 17:19 75,19 18:03 45,28 13:54 45,29 14:27 60,30 14:59 60,31 15:32 75")
T|=seq(8,"1 16:05 75,2 16:39 60,3 17:16 60,4 17:58 30,10 12:29 50,11 13:20 80,12 14:06 90,13 14:48 105,14 15:28 105,15 16:07 85,16 16:44 75,17 17:21 45,26 13:30 50,27 14:02 60,28 14:33 80,29 15:05 85,30 15:37 85,31 16:12 75")
T|=seq(9,"1 16:49 75,2 17:31 45,8 12:20 60,9 13:06 80,10 13:46 105,11 14:24 105,12 15:00 105,13 15:35 85,14 16:09 75,15 16:42 45,24 12:56 60,25 13:29 75,26 14:01 85,27 14:35 105,28 15:09 105,29 15:47 85,30 16:28 75")
T|=seq(10,"1 17:15 45,7 12:00 60,8 12:43 80,9 13:22 85,10 13:58 85,11 14:32 85,12 15:06 75,13 15:39 60,23 12:16 60,24 12:52 75,25 12:29 85,26 13:06 105,27 13:46 105,28 14:29 85,29 15:17 75,30 16:12 45")
T|=seq(11,"5 10:32 60,6 11:16 60,7 11:56 75,8 12:33 60,9 13:09 60,10 13:44 50,11 14:18 50,21 10:33 30,22 11:17 60,23 12:01 75,24 12:45 80,25 13:32 90,26 14:22 80,27 15:15 70,28 16:12 55,29 17:15 35")
T|=seq(12,"7 12:16 30,8 12:54 35,9 13:31 55,10 14:06 35,21 10:49 35,22 11:43 45,23 12:35 65,24 13:27 80")
h=json.load(open('/tmp/whe579/sea.json'))['hourly']
utc={D.datetime.fromisoformat(t):v for t,v in zip(h['time'],h['sea_level_height_msl'])}
days={}
for t,v in utc.items():
    l=t+D.timedelta(hours=1 if t<D.datetime(2026,10,25,1) else 0)
    days.setdefault(l.date(),{})[l.hour]=v
days={d:x for d,x in days.items() if len(x)>=23}
xs=[];ys=[]
rows=[]
for d,x in days.items():
    day={k:v for k,v in x.items() if 10<=k<=18}
    pk=max(day,key=day.get); lo,hi=min(x.values()),max(x.values())
    rows.append((d,pk,day[pk],{k:(v-lo)/(hi-lo) for k,v in day.items()},day,T.get((d.month,d.day))))
wet=[r for r in rows if r[5]];dry=[r for r in rows if not r[5]]
print('days',len(rows),'listed',len(wet),'dry',len(dry))
xs=[r[2] for r in wet];ys=[r[5][1] for r in wet];n=len(xs);mx=sum(xs)/n;my=sum(ys)/n
b=sum((x-mx)*(y-my) for x,y in zip(xs,ys))/sum((x-mx)**2 for x in xs);a=my-b*mx
r=sum((x-mx)*(y-my) for x,y in zip(xs,ys))/(sum((x-mx)**2 for x in xs)*sum((y-my)**2 for y in ys))**.5
print('depth=%.0f+%.0f*h r=%.2f'%(a,b,r))
dt=[r[1]*60-(int(r[5][0][:2])*60+int(r[5][0][3:])) for r in wet];print('peak timing diff min: mean',sum(dt)/n,'range',min(dt),max(dt))
two=lambda ok:any(ok(k) and ok(k+1) for k in range(10,18))
good=[r for r in wet if r[5][1]>=50];print('listed >=50cm',len(good))
# session = 2 consecutive hours within 10-19 local
R=[('today: relative high, full from 0.6',lambda r:lambda k:r[3][k]>=.6)]
for th in (.5,.55,.6,.65,.7): R.append(('height >= %.2f m'%th,lambda r,th=th:lambda k:r[4][k]>=th))
for name,f in R:
    bad=[r for r in dry if two(f(r))];shallow=[r for r in wet if r[5][1]<50 and two(f(r))]
    ok=[r for r in good if two(f(r))]
    hrs=[sum(f(r)(k) for k in r[4]) for r in ok]
    print('%-38s opens on dry days %d/%d | shallow(<50) %d/%d | >=50cm days kept %d/%d | mean hours %.1f'%(name,len(bad),len(dry),len(shallow),len(wet)-len(good),len(ok),len(good),sum(hrs)/len(hrs)))
    if name.startswith('height'): print('    dry opened:',[(str(r[0]),round(r[2],2)) for r in bad])
