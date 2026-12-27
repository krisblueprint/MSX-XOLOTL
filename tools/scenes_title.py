from art import *
def bigmask(s,cx,y):
    # Xolotl: hondenmasker, helft + spiegel
    def P(pts,c,o=K):
        s.poly([(cx-a,y+b) for a,b in pts],c,o);s.poly([(cx+a-1,y+b) for a,b in pts],c,o)
    # verenkrans
    for k in range(9):
        a=math.radians(8+k*13);r=54-k*1.3
        for sg in(-1,1):
            ox,oy=cx+sg*14*math.sin(a),y+34-14*math.cos(a)
            ex,ey=cx+sg*r*math.sin(a),y+38-r*math.cos(a)
            nx,ny=math.cos(a)*5,math.sin(a)*5*sg
            c=[T,R,F][k%3];mx,my=ox+(ex-ox)*.8,oy+(ey-oy)*.8
            s.poly([(ox-nx*.5,oy-ny*.5),(mx-nx,my-ny),(ex,ey),(mx+nx,my+ny),(ox+nx*.5,oy+ny*.5)],c,K)
            s.d.line([(ox,oy),(mx,my)],fill={T:Wt,R:G,F:L}[c])
    P([(10,14),(18,-2),(29,2),(32,16),(28,30),(18,24)],G);P([(16,14),(20,4),(26,8),(27,17),(23,22)],R)
    P([(0,8),(14,9),(26,20),(29,36),(24,50),(17,57),(14,70),(0,75)],G)
    P([(0,8),(6,9),(7,24),(4,34),(0,36)],T);P([(0,11),(3,14),(3,19),(0,22)],R)
    P([(9,22),(17,20),(23,25),(20,28),(11,27)],h)
    P([(9,30),(15,27),(22,30),(20,36),(13,37)],Wt);P([(13,30),(17,29),(18,34),(14,35)],R)
    P([(0,36),(5,38),(11,46),(13,56),(12,60),(0,61)],h);P([(0,46),(6,46),(8,50),(3,53),(0,53)],K)
    P([(0,58),(13,57),(12,68),(0,71)],R)
    for k in(3,8):P([(k-2,58),(k+2,58),(k,65)],Wt)
    P([(20,38),(26,37),(23,48),(18,52)],T)
    for sg in(-1,1):
        s.d.ellipse([cx+sg*32-6,y+36,cx+sg*32+5,y+47],fill=T,outline=K);s.d.ellipse([cx+sg*32-3,y+39,cx+sg*32+2,y+44],fill=G,outline=K)
    for a0,a1,c in((9,35,T),(39,45,h),(61,69,R)):s.rect(cx-1,y+a0,2,a1-a0,c)
    s.rect(cx-1,y+13,2,8,R);s.rect(cx-1,y+58,2,3,Wt);s.rect(cx-1,y+71,2,3,G)
    for j in range(24,56,2):
        for a in(24,25): s.px(cx-a,y+j,h) if s.g(cx-a,y+j)==G else 0;s.px(cx+a-1,y+j,h) if s.g(cx+a-1,y+j)==G else 0
LOGO={'X':["##...##","##...##",".##.##.","..###..","..###..",".##.##.","##...##","##...##"],
'O':[".#####.","##...##","##...##","##...##","##...##","##...##","##...##",".#####."],
'L':["##.....","##.....","##.....","##.....","##.....","##.....","##...##","#######"],
'T':["#######","#.###.#","..###..","..###..","..###..","..###..","..###..",".#####."]}
def logo(s,x,y,t,z=3):
    cols=[Wt,G,G,G,h,h,R,R]
    for off,o in((3,K),(0,None)):
        xx=x
        for ch in t:
            for j,r in enumerate(LOGO[ch]):
                for i,c in enumerate(r):
                    if c=='#':
                        if o: s.rect(xx+i*z-1,y+j*z-1,z+4,z+4,o)
                        else:
                            s.rect(xx+i*z,y+j*z,z,z,cols[j])
                            if j<7:
                                for q in range(z):
                                    if (xx+i*z+q)%2:s.px(xx+i*z+q,y+j*z+z-1,cols[j+1])
            xx+=7*z+5
def title():
    random.seed(4)
    s=Scr(pal({15:(1,0,2),8:(2,0,3),9:(4,1,3),10:(7,3,2)}))
    s.grad(0,0,W,166,[0,P,P,d,m,l])
    for _ in range(60):
        s.px(random.randrange(W),random.randrange(75),random.choice([Wt,Wt,T,m]))
    # verre bergen
    pts=[(0,170)]+[(x,int(140-9*math.sin(x/19)-7*math.sin(x/47+1))) for x in range(0,257,4)]+[(256,170)]
    s.poly(pts,d)
    for k in range(7): # piramide
        w=196-k*24;y=160-k*10
        s.rect(128-w//2,y-10,w,10,P);s.rect(128-w//2,y-10,w,1,m)
        for q in range(128-w//2+4,128+w//2-6,12):s.rect(q,y-6,6,3,0)
    s.rect(114,90,28,70,d)
    for y in range(92,160,3):s.rect(116,y,24,1,m)
    bigmask(s,128,15)
    for x in range(-8,260,11):
        fern(s,x+random.randrange(5),176+random.randrange(6),random.randrange(16,26),F,0)
    s.rect(0,170,W,42,0)
    for x in range(0,260,13): fern(s,x,178,13,F,0)
    s.ctext(99,'THE MASK OF',Wt,K)
    logo(s,50,110,'XOLOTL',3)
    s.spr(VERA,20,150);s.spr(JAG,222,157,mir=True)
    return s
