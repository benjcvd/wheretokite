import json,math,sys
d=json.load(open(sys.argv[1]))
sp=d['spots']
def xy(lat0,lon0,la,lo):
    return ((lo-lon0)*111320*math.cos(math.radians(lat0)),(la-lat0)*110540)
rows=[]
for s in sp:
    sh=s.get('shore')
    if s.get('tier')=='archived': continue
    if not sh: rows.append((s['id'],'NOSHORE',''));continue
    p=[xy(s['latitude'],s['longitude'],*q) for q in sh]
    L=sum(math.dist(p[i],p[i+1]) for i in range(len(p)-1))
    flags=[]
    if L<500: flags.append('short %dm'%L)
    # nearest dist pin to line
    def pd(a,b):
        ax,ay=a;bx,by=b;dx,dy=bx-ax,by-ay;t=max(0,min(1,-(ax*dx+ay*dy)/(dx*dx+dy*dy or 1)));return math.hypot(ax+t*dx,ay+t*dy)
    nd=min(pd(p[i],p[i+1]) for i in range(len(p)-1))
    if nd>300: flags.append('pin %dm from line'%nd)
    # spikes: turn > 140deg
    for i in range(1,len(p)-1):
        a=math.atan2(p[i][1]-p[i-1][1],p[i][0]-p[i-1][0]);b=math.atan2(p[i+1][1]-p[i][1],p[i+1][0]-p[i][0])
        t=abs((math.degrees(b-a)+180)%360-180)
        if t>120: flags.append('spike %d°'%t);break
    # self-intersection
    def ccw(a,b,c):return (c[1]-a[1])*(b[0]-a[0])>(b[1]-a[1])*(c[0]-a[0])
    def inter(a,b,c,d):return ccw(a,c,d)!=ccw(b,c,d) and ccw(a,b,c)!=ccw(a,b,d)
    n=len(p)
    if any(inter(p[i],p[i+1],p[j],p[j+1]) for i in range(n-1) for j in range(i+2,n-1)): flags.append('self-cross')
    # shore direction vs seaFacing: line bearing normal
    ax,ay=p[0];bx,by=p[-1]
    br=(math.degrees(math.atan2(bx-ax,by-ay)))%360
    if math.hypot(bx-ax,by-ay)>200:
        n1=(br+90)%360;n2=(br-90)%360
        diff=min(abs((n-s['seaFacingDeg']+180)%360-180) for n in(n1,n2))
        if diff>50: flags.append('normal off %d°'%diff)
    if flags: rows.append((s['id'],'; '.join(flags),s.get('country')))
for r in rows: print(*r,sep=' | ')
print(len(rows),'flagged of',len(sp))
