"""All pictures of The Mask of Xolotl, drawn in code (16 colours, 256x212)."""
from art import *
import art
WORLDPAL=[
 {15:(3,3,7),8:(2,2,2),9:(4,4,3),10:(6,6,4)},
 {8:(1,2,2),9:(2,4,3),10:(4,6,4),15:(0,1,2)},
 {15:(2,0,2),8:(3,1,1),9:(5,3,2),10:(7,5,3),11:(0,3,4),12:(1,6,6),13:(0,3,1),14:(3,6,1)},
 {8:(2,0,2),9:(4,1,4),10:(7,4,6),15:(1,0,2),11:(1,1,4),12:(3,5,7),13:(0,3,2),14:(3,7,3)},
 {8:(1,1,3),9:(3,2,5),10:(5,4,7),15:(1,0,3),11:(0,2,3),12:(2,6,6),13:(0,3,1),14:(3,6,1)},
]
TITLEPAL={15:(1,0,2),8:(2,0,3),9:(4,1,3),10:(7,3,2)}
# ------------------------------------------------ sprites
def rep(rows,a,b): return [r.replace(a,b) for r in rows]
RUN2=VERA[:18]+A('''
.....KhhhhhK....
....KhhhhhhK....
....KhhhKhhK....
.....KSSKSHK....
.....KHHKHKK....
.....KHHHK......''')
RUN3=VERA[:18]+A('''
....KhhhhhhK....
...KhhhhKhhhK...
..KSSKK.KhhSK...
..KHHK...KSSHK..
..KHHHK..KHHHK..
...KKK....KKK...''')
JUMP=VERA[:12]+A('''
..KTTTTTTTTKK...
.KSTKWWWWKTSK...
.KSKKWWWWWKSK...
..K.KWWWWWKK....
....KWWWWWK.....
....KGGGGGK.....
....KhhhhhhKK...
...KhhhKhhhSHK..
..KSSKK.KKSHHK..
..KHHK....KHK...
..KHHHK....K....
...KKK..........''')
CR2=A('''
......KKKKKK....
.....KHHHHHHK...
....KHhhHHHHHK..
...KRRRRRRRRRK..
.KKRKHHSSKSKSK..
KTTKHHHSSKSKSK..
.KTTKHKSSSSSSK..
.KWWTTTKSSRRK...
.KhWWTTTTKKK....
KhhGWWWWWWSK....
KhhSKWWKKSSSK...
.KHHHK.KSSKKK...''')
pad=lambda r:['.'*16]*(24-len(r))+r
BACK=A('''
....KKKKKK......
...KHHHHHHK..KK.
..KHHhhHHHHKKSK.
..KHhHHHHHHKKSK.
..KRRRRRRRRKTTK.
..KHHHHHHHHKTTK.
..KHHHHHHHHKTK..
..KHHHHHHHHTTK..
...KHHHHHHKTTK..
.KKTHHHHHHTTK...
KSTTTHHHHTTTK...
KSTTTTHHTTTK....
KSKTTTHHTTTK....
.KKWWWWWWWWK....
...KWWWWWWWK....
...KWWWWWWWK....
....KGGGGGGK....
....KhhhhhhK....
....KhhhhhhKK...
....KhhKKhhSK...
....KSSK.KHHK...
....KHHK.KHHK...
....KHHK..KK....
.....KK.........''')
BACK2=[r.ljust(16,'.')[::-1][2:]+'..' for r in BACK]
BACK2=[('..'+r)[:16] for r in [x[:14] for x in BACK2]]
HURT=VERA[:12]+A('''
.KKKTTTTTTKKKK..
KSTTKWWWWWTTSSK.
KSKKKWWWWWKKKK..
.K..KWWWWWK.....
....KWWWWWK.....
....KGGGGGK.....
...KhhhhhhK.....
..KhhhhhhhhKK...
..KhhKKKhhhSHK..
.KSSK...KKSHHK..
.KHHHK....KHK...
..KKK......K....''')
CLAW=VERA[:12]+A('''
....KTTTTTTKKSK.
...KTTTTTTTSSSK.
...KTWWWWWKKKK..
...KTTWWWWKKSK..
....KTTSSSSSSK..
....KGGGGGKKK...
....KhhhhhhKKK..
....KhhhhhhhSHK.
....KhhKKKKSHHK.
.....KhhSK.KKK..
.....KKSHHK.....
.......KHHK.....''')
FRAMES=[VERA,RUN,RUN2,RUN3,JUMP,WHIP,pad(CRAWL),pad(CR2),BACK,BACK2,HURT,CLAW]
def masked(rows,m):
    if m==0:return rows
    face,band={1:('G','h'),2:('L','F'),3:('T','R'),4:('W','P')}[m]
    n0=next((i for i,r in enumerate(rows) if r.strip('.')),0)
    out=[]
    for i,r in enumerate(rows):
        if i<n0+11: r=r.replace('S',face).replace('R',band)
        out.append(r)
    return out
def mirh(h): return [r+r[::-1] for r in h]
def spc(h): return [r.replace('R','W').replace('P','R').replace('L','G') for r in mirh(h)]
def flip(rows): return [r.ljust(16,'.')[::-1] for r in rows]
def shift(rows,dy): return (['.'*16]*dy+rows)[:len(rows)] if dy>0 else rows[-dy:]+['.'*16]*(-dy)
SKEL=[r.ljust(16,'.')[:16] for r in SKEL]
SKEL2=SKEL[:18]+A('''
G..KRRGRRK......
G..KWWKKWWK.....
G.KWWK..KWK.....
..KWK...KWWK....
.KWWK....KWK....
.KWWWK...KWWK...''')
WAR=[r.replace('W','G').replace('T','L').replace('R','T') for r in SKEL]
WAR2=[r.replace('W','G').replace('T','L').replace('R','T') for r in SKEL2]
p16=lambda rows:(['.'*16]*((16-len(rows))//2)+[r.ljust(16,'.')[:16] for r in rows]+['.'*16]*16)[:16]
b16=lambda rows:['.'*16]*(16-len(rows))+[r.ljust(16,'.')[:16] for r in rows]
BAT=rep(BAT,'P','T');BATA=p16(mirh(BAT))
BATB=p16(mirh(A('''
........
......KT
.....KTT
...KKTRT
..KTTTTT
.KTTTTWT
KTTKTTTT
KTK.KKTT
.K....KK''')))
VIP2=A('''
..KKKK..........
.KLLLLK.........
KLKRLLLK........
KLLLLFLK........
.KKKLLFK........
..RKLLFK..KK....
..KLLFK..KLLK...
.KLLFKKKKLLFK...
.KLFFLLLLFFKLK..
.KGFFFGFFFKGGK..
..KKGKKGKKKKK...''')
GHO=mirh(A('''
....KKKK
..KKTTTT
.KTTTWWW
.KTWWWWW
KTTWKKWW
KTWWKRWW
KTWWKKWW
KTTWWWWW
KTTWWWKK
KTTTWWKK
KTTTTWWW
.KTTTTTW
.KTTTTTT
..KTKTTT
..KTKKTT
...K..KK'''))
GHO2=GHO[:12]+mirh(A('''
KTTTTTTT
KTTKTTTT
.KTKKTKK
..K..K..'''))
EAG=A('''
.....KK.........
....KhhK........
...KhhhK........
...KhhhhK..KKK..
..KGhhhhK.KWWWK.
..KGhhhhhKWWKWK.
KKKGhhhhhhWWWGGK
KhhhhhhhhhWWKKGK
KGhhhhhhhhhWK.K.
KhhhhhhhhhhK....
.KKKKhhhhKK.....
.....KGKGK......
......K.K.......''')
EAG2=A('''
...........KKK..
KK........KWWWK.
KhKKKKKKKKWWKWK.
KGhhhhhhhhWWWGGK
KhhhhhhhhhWWKKGK
.KhhhhhhhhhWK.K.
..KGhhhhhhhK....
..KGhhhhKKK.....
...KhhhK........
...KhhK.........
....KK..........''')
SPI=spc(A('''
..KK....
.KPPK...
KPK.KKKK
KK.KPPPP
.KKPPPLP
KPPPPPPP
KPKPPLLP
KK.KPPPP
.KKPRRPP
KPPPWRPP
KPKKPPPP
KK..KWPK
.....K.K'''))
SPI2=spc(A('''
........
.KKK....
KPPPKKKK
.KKKPPPP
KKPPPPLP
KPKPPPPP
.KPPPLLP
KPKKPPPP
KK.PRRPP
KKKPWRPP
KPPKPPPP
.KK.KWPK
.....K.K'''))
FIR=mirh(A('''
......RR
.....RRG
...R.RGG
...RRRGG
..RRGGGG
..RGGGGW
.RRGGGWW
.RGGGWWW
.RGGGWWW
.RGGWKWW
.RGGWKWW
.RRGGWWW
..RGGGWK
..RRGGGG
...RRRGG
.....RRR'''))
FIR2=shift(mirh(A('''
........
...R...R
....R.RR
..R.RRRG
...RRGGG
..RRGGGG
.RRGGGWW
.RGGGWWW
.RGGGWWW
.RGGWKWW
.RGGWKWW
.RRGGWWW
..RGGGWK
..RRGGGG
...RRRGG
.....RRR''')),0)
PUF=mirh(A('''
........
........
........
.....KKK
....KWWW
...KWWWG
..KWWGGG
..KWWGGG
..KWGGGG
..KWWGGG
...KWWGG
....KWWW
.....KKK
........
........
........'''))
PUF2=mirh(A('''
...KK...
..KWWK..
..KWWK.K
...KK.KW
.......K
.KK.....
KWWK....
KWWK....
.KK.....
.......K
......KW
..KK..KW
.KWWK..K
.KWWK...
..KK....
........'''))
# each enemy: (right1,right2,left1,left2), height
def LR(a,b,facing='L'):
    return [flip(a),flip(b),a,b] if facing=='L' else [a,b,flip(a),flip(b)]
ENEMY=[(LR(SKEL,SKEL2),24),(LR(BATA,BATB),16),(LR(b16(VIP),b16(VIP2)),16),(LR(WAR,WAR2),24),(LR(GHO,GHO2),16),
       (LR(p16(EAG),p16(EAG2),'R'),16),(LR(p16(SPI),p16(SPI2)),16),(LR(FIR,FIR2),16),(LR(PUF,PUF2),16)]
W1=p16(A('''
................
KKKK......KKKK..
XXXXKK..KKXXXXKK
..XXXXXXXXXXXXXX
....XXXXXX..XXXX'''))
WHIPA=['.'*16]*4+A('''
XXX.............
XXXXXX......XXXX
...XXXXXXXXXXXXX
......XXXXXX....''')+['.'*16]*8
WHIPB=['.'*16]*4+A('''
.......XXX......
XXXXXXXXXXXX....
XXXX.......XX...
............X...''')+['.'*16]*8
BONE=p16(A('''
....XX..........
...XXXX.........
...XXXXX........
....XXXXX.......
.......XXX......
........XXXXX...
.........XXXX...
.........XXX....
..........X.....'''))
DART=p16(A('''
XX...........X..
.XXXXXXXXXXXXXX.
XX...........X..'''))
BALL=p16(A('''
.....XXXX.......
...XXXXXXXX.....
..XXX.XXXXXX....
..XX.XXXXXXX....
.XXX.XXXXXXXX...
.XXXXXXXXXXXX...
.XXXXXXXXXXXX...
..XXXXXXXXXX....
..XXXXXXXXXX....
...XXXXXXXX.....
.....XXXX.......'''))
FEAT=p16(A('''
.......X........
......XXX.......
.....XXXX.......
.....X.XXX......
.....XX.XX......
.....XXX.X......
......XX.X......
......X.XX......
.......X.X......
........X.......
........X.......'''))
FIXED=[WHIPA,WHIPB,flip(WHIPA),flip(WHIPB),BONE,flip(BONE),DART,flip(DART),BALL,flip(BALL),FEAT,flip(FEAT)]
SHOTCOL='WGRT'
# ------------------------------------------------ tiles
IDOL=mirh(A('''
...K..KK
..KGKKGG
..KGGGGG
.KGGGGGG
.KGKKGGG
KGGKTKGG
KhGGKKGG
.KGGGGGK
.KGhKKKK
..KGGGGG
..KKhhGG
.KGGKKKG
.KGKGGGG
.KGKGhhG
..KKGGGG
...KKKKK'''))
CHEST=mirh(A('''
........
........
..KKKKKK
.KhhhhhH
KhhhhhhH
KGGGGGGG
KhhhhhhH
KKKKKKGG
KhhhhKGK
KhhhhhKG
KGhhhhhK
KhhhhhhH
KhhhhhhH
KGGGGGGG
KKKKKKKK
........'''))
STONE=mirh(A('''
......GG
..G..GKK
..GG.KGG
...GKGGG
....GGWW
GG.KGWWG
.GKGWWGG
GKGGWGKG
GKGGWGGG
.GKGGGGK
GG.KGGKK
....KGGG
...GKKGG
..GG.KKK
..G..GKK
......GG'''))
def tileset(w):
    random.seed(100+w)
    s=Scr(pal(WORLDPAL[w]),256,128)
    trim={0:L,1:T,2:G,3:m,4:G}[w]
    mots=[None,GRECA,FACE,SUN,SKUL]
    X=lambda n:(n%16*16,n//16*16)
    def trimtop(x,y):
        s.rect(x,y,16,1,Wt);s.rect(x,y+1,16,2,trim);s.rect(x,y+3,16,1,K)
        if w==0:
            for q in range(16):
                n=2+random.randrange(3);s.rect(x+q,y,1,n,L if q%3 else F);s.px(x+q,y+n,F)
    for i,mo in enumerate(mots): block(s,*X(1+i),mo);block(s,*X(8+i),mo);trimtop(*X(8+i))
    for n in(6,7):block(s,*X(n))
    for n in(13,14):block(s,*X(n));trimtop(*X(n))
    x,y=X(15) # thin platform
    s.rect(x,y,16,8,h);s.rect(x,y,16,1,Wt);s.rect(x,y+1,16,2,G);s.rect(x,y+3,16,1,K);s.rect(x,y+7,16,1,K)
    for q in(3,11):s.rect(x+q,y+4,2,2,Hr)
    x,y=X(16)
    for j in range(16):
        s.px(x+2,y+j,h);s.px(x+3,y+j,Hr);s.px(x+12,y+j,h);s.px(x+13,y+j,Hr)
        if j%5==2:s.rect(x+2,y+j,12,1,G);s.rect(x+2,y+j+1,12,1,Hr)
    x,y=X(17)
    for q in(0,5,10):s.poly([(x+q,y+15),(x+q+3,y+4),(x+q+5,y+15)],l,d);s.px(x+q+3,y+5,Wt);s.px(x+q+3,y+6,Wt)
    wa,wb=(L,F) if w==3 else ((G,R) if w in(2,4) else (T,t))
    for n,ph in((18,0),(53,4)):
        x,y=X(n);s.rect(x,y,16,16,wb);s.rect(x,y,16,3,0)
        for q in range(16):
            z=int(1.6+1.5*math.sin((q+ph*2)*math.pi/8));s.px(x+q,y+z,Wt);s.rect(x+q,y+z+1,1,2,wa)
            s.rect(x+q,y+z+3,1,3-z if z<3 else 0,wb) if z<3 else None
        for a,b in((2,8),(9,11),(5,13)):s.rect(x+(a+ph)%12,y+b,4,1,wa)
    x,y=X(19);s.rect(x,y,16,16,wb)
    for a,b in((1,3),(9,7),(4,12)):s.rect(x+a,y+b,4,1,wa)
    x,y=X(20);block(s,x,y,None,(Hr,h,G))
    for q in(3,7,11):s.d.line([(x+q+2,y+2),(x+q-1,y+13)],fill=K);s.d.line([(x+q+3,y+2),(x+q,y+13)],fill=Wt)
    x,y=X(21)
    s.rect(x,y,16,16,t)
    for j in range(16):
        for i in range(16):
            if (i+j)%2==0 and (i in(0,1,14,15) or j in(0,1,14,15)):s.px(x+i,y+j,T)
    for j,r in enumerate(SKUL):
        for i,c in enumerate(r):
            if c=='#':s.px(x+2+i,y+3+j,T if (i+j)%2 else Wt)
    x,y=X(22)
    for a,b in((3,2),(10,6),(5,10),(12,14)):
        for q in range(3):s.px(x+a-q,y+b+q-(b+q>15)*16,Wt);s.px(x+a+q,y+b+q-(b+q>15)*16,T)
    x,y=X(23);block(s,x,y)
    for ln in([(2,1),(6,6),(4,10),(8,15)],[(6,6),(12,4),(15,7)],[(8,15),(11,10),(14,12)]):s.d.line([(x+a,y+b) for a,b in ln],fill=K)
    x,y=X(24)
    s.rect(x,y,16,16,0)
    for q in(1,6,11):s.rect(x+q,y,3,16,h);s.rect(x+q,y,1,16,G);s.rect(x+q+3,y,1,16,K)
    s.rect(x,y+6,16,3,Hr);s.rect(x,y+6,16,1,G)
    for n in(25,26):
        x,y=X(n);s.rect(x,y,16,16,Hr);s.rect(x,y,2,16,l);s.rect(x+14,y,2,16,d)
        for q in(5,10):s.rect(x+q,y,1,16,K)
        if n==25:s.rect(x,y,16,2,l);s.d.ellipse([x+3,y+6,x+12,y+15],fill=G,outline=K);s.rect(x+7,y+9,2,5,K)
        else:s.rect(x+2,y+4,12,2,G)
    for n,f in((27,1),(28,-1)):
        x,y=X(n);s.poly([(x+2,y+15),(x+4,y+11),(x+11,y+11),(x+13,y+15)],m,K)
        s.d.line([(x+7,y+11),(x+7+5*f,y+4)],fill=h,width=2);s.d.ellipse([x+5+5*f,y+1,x+9+5*f,y+5],fill=R if f>0 else L,outline=K)
    x,y=X(29);s.rect(x+1,y+12,14,4,K);s.rect(x+2,y+12,12,3,R);s.rect(x+2,y+12,12,1,Wt)
    x,y=X(30);s.rect(x+1,y+14,14,2,K);s.rect(x+2,y+14,12,2,L)
    x,y=X(31);block(s,x,y,None,(Hr,h,G));s.d.rectangle([x+3,y+3,x+12,y+12],outline=Hr);s.d.ellipse([x+5,y+5,x+10,y+10],fill=T,outline=K)
    for n,f in((32,0),(33,1)):
        x,y=X(n);q=Scr(s.p,16,16);block(q,0,0)
        q.rect(5,4,11,8,K);q.poly([(3,2),(10,2),(15,5),(15,6),(3,6)],l,K);q.poly([(3,14),(10,14),(15,11),(15,10),(3,10)],l,K);q.rect(6,3,3,2,G);q.px(7,3,K)
        im=q.im.transpose(0) if f else q.im
        s.im.paste(im,(x,y));s.d=ImageDraw.Draw(s.im);s.d.fontmode='1'
    x,y=X(34);s.rect(x+3,y+12,10,4,d);s.poly([(x+2,y+12),(x+2,y+3),(x+5,y),(x+10,y),(x+13,y+3),(x+13,y+12)],l,K)
    for j in(4,6,8):s.rect(x+5,y+j,6,1,d)
    def door(n0,bossd):
        x,y=X(n0)
        q=Scr(s.p,32,32);q.rect(0,0,32,32,m);q.rect(0,0,32,2,l);q.rect(0,0,2,32,l);q.rect(30,0,2,32,d)
        q.poly([(6,31),(6,12),(11,6),(20,6),(25,12),(25,31)],K)
        if bossd:
            q.poly([(8,31),(8,13),(12,8),(19,8),(23,13),(23,31)],R)
            q.rect(15,8,2,24,K);q.spr(SKULLS,8,13) if 0 else None
            for a in(11,19):q.d.ellipse([a-2,17,a+2,21],fill=G,outline=K)
            for a in(4,28):q.rect(a-1,4,2,2,G)
            for a in range(9,23,3):q.px(a,28,G)
        else:
            q.poly([(8,31),(8,13),(12,8),(19,8),(23,13),(23,31)],0)
            for _ in range(26):q.px(random.randrange(9,23),random.randrange(11,31),random.choice([T,t,P]))
            q.d.ellipse([12,14,19,21],outline=T);q.d.ellipse([14,16,17,19],outline=t)
        for a in(3,28):
            for b in range(8,30,6):q.rect(a,b,1,3,d)
        for i,(a,b) in enumerate(((0,0),(16,0),(0,16),(16,16))):
            s.im.paste(q.im.crop((a,b,a+16,b+16)),X(n0+i))
        s.d=ImageDraw.Draw(s.im);s.d.fontmode='1'
    door(35,0);door(39,1)
    x,y=X(43)
    for q in(1,6,11):s.rect(x+q,y,3,3,h);s.rect(x+q,y,1,3,G)
    for n,ph in((44,0),(54,1)):
        x,y=X(n);q=Scr(s.p,16,16);torch(q,4,8)
        if ph:
            q=Scr(s.p,16,16);torch(q,4,8);q.rect(4,0,9,9,0);q.poly([(9,1),(12,8),(10,13),(6,13),(4,9)],R);q.poly([(8,5),(10,9),(9,12),(7,12),(6,9)],G);q.px(8,11,Wt)
            q.rect(4,14,9,2,G)
        s.im.paste(q.im,(x,y))
    s.d=ImageDraw.Draw(s.im);s.d.fontmode='1'
    x,y=X(45);q=Scr(s.p,16,16);fern(q,8,16,11);s.im.paste(q.im,(x,y))
    x,y=X(46);q=Scr(s.p,16,16);vine(q,7,0,16);s.im.paste(q.im,(x,y))
    s.d=ImageDraw.Draw(s.im);s.d.fontmode='1'
    x,y=X(47);s.spr(['..'+r[:12] for r in A('''
...KKKKKK...
...KhhhhK...
....KhhK....
..KKhhhhKK..
.KhhhhhhhhK.
.KGTGTGTGTK.
.KhhhhhhhhK.
..KhhhhhhK..
...KKKKKK...''')],x,y+7)
    # pillar 48 top 49 middle
    x,y=X(48);s.rect(x,y,16,5,m);s.rect(x,y,16,1,l);s.rect(x,y+4,16,1,K);s.rect(x+2,y+5,12,11,d);s.rect(x+2,y+5,1,11,m)
    x,y=X(49);s.rect(x+2,y,12,16,d);s.rect(x+2,y,1,16,m);s.rect(x+13,y,1,16,K)
    for j in(2,10):s.d.rectangle([x+5,y+j,x+10,y+j+4],outline=m)
    x,y=X(50);s.rect(x,y,16,16,0) if 0 else None
    for q in range(3):s.spr(['.RR.','RGGR','.RR.','.L..','.LL.','.L..'],x+1+q*5,y+10-(q%2)*2)
    # items
    s.spr(b16(KEY)[4:]+['.'*16]*4,*X(96))
    s.spr(HEART,X(97)[0]+4,X(97)[1]+5)
    s.spr(GEM,X(98)[0],X(98)[1]+3,mir=True) if 0 else s.spr([r+r[::-1] for r in GEM],X(98)[0]+1,X(98)[1]+3)
    s.spr(POT,X(99)[0]+4,X(99)[1]+3)
    for i,mk in enumerate((JAG,SNA,BIR,DEA)):s.spr(mk,*X(100+i),mir=True)
    s.spr(IDOL,*X(104));s.spr(CHEST,*X(105));s.spr(STONE,*X(106))
    return s
# ------------------------------------------------ backgrounds
def bg(w,k):
    random.seed(40+w*2+k)
    s=Scr(pal(WORLDPAL[w]),256,176)
    if w==0 and k==0:
        s.grad(0,0,W,110,[P,P,T,Wt,G]);s.d.ellipse([196,18,224,46],fill=Wt);s.d.ellipse([199,21,221,43],fill=G)
        for q in range(6):
            ww=132-q*20;y=114-q*11;x0=96-ww//2
            s.rect(x0,y-11,ww,11,t);s.rect(x0,y-11,ww,1,T)
            for a in range(x0+3,x0+ww-5,10):s.rect(a,y-7,5,4,P)
        s.rect(86,48,20,66,P)
        for y in range(50,114,3):s.rect(87,y,18,1,T)
        s.rect(84,38,24,11,t);s.rect(92,41,8,8,0);s.rect(82,36,28,2,T)
        pts=[(0,176)]+[(x,int(100-7*abs(math.sin(x/11))-5*abs(math.sin(x/23+2)))) for x in range(0,257,2)]+[(256,176)]
        s.poly(pts,F)
        for _ in range(420):
            x=random.randrange(W);y=random.randrange(98,176);c=L if y<116 else t;s.rect(x,y,3,1,c);s.px(x+1,y+1,c)
        for x in(14,232):
            s.rect(x,0,12,176,Hr);s.rect(x,0,2,176,h);s.rect(x+10,0,2,176,K)
            for y in range(4,176,7):s.rect(x+3+(y%3),y,4,1,K)
    elif w==0:
        bricks(s,0,0,W,176,0,d,24,12)
        for x in(40,120,200):
            s.rect(x,0,18,176,d);s.rect(x,0,2,176,m);s.rect(x+15,0,3,176,0)
            for y in range(6,170,18):
                for j,r in enumerate(FACE):
                    for i,c in enumerate(r):
                        if c=='#':s.px(x+3+i,y+j,m)
        for x in(80,160):
            s.poly([(x-12,96),(x-12,50),(x,36),(x+12,50),(x+12,96)],P);s.d.line([(x-12,96),(x-12,50),(x,36),(x+12,50),(x+12,96)],fill=m)
            for y in range(50,96):
                for i in range(-11,12):
                    if (x+i+y)%2==0 and y>66:s.px(x+i,y,T)
            s.poly([(x-11,95),(x-4,82),(x+3,88),(x+11,80),(x+11,95)],F)
        for x in(6,70,150,236):vine(s,x,0,30+x%17)
    elif w==1 and k==0:
        bricks(s,0,0,W,176,0,P)
        for x in(62,174):
            s.rect(x,0,20,176,P);s.rect(x,0,2,176,t);s.rect(x+17,0,3,176,0)
            for y in range(6,170,16):
                for j,r in enumerate(GRECA):
                    for i,c in enumerate(r):
                        if c=='#':s.px(x+4+i,y+j,d)
        for r0,c in((3,t),(1,d)):
            for i in range(260):
                a=i/260;X=90+a*76;Y=60+math.sin(a*13)*14
                if r0==3 or i%12<5:s.d.ellipse([X-r0,Y-r0,X+r0,Y+r0],fill=c)
        s.d.ellipse([158,48,172,60],fill=t);s.rect(166,52,2,2,G)
    elif w==1:
        bricks(s,0,0,W,176,0,P,32,16)
        for x in(24,104,184):
            s.poly([(x,176),(x,52),(x+24,30),(x+48,52),(x+48,176)],0);s.d.line([(x,176),(x,52),(x+24,30),(x+48,52),(x+48,176)],fill=d,width=2)
            for y in range(54,176):
                for i in range(14,34):
                    v=(i*7+(y//3)*5)%9
                    if v<3:s.px(x+i,y,t)
                    elif v==4 and (y+i)%2:s.px(x+i,y,T)
                    elif v>6:s.px(x+i,y,P)
            for j,r in enumerate(FACE):
                for i,c in enumerate(r):
                    if c=='#':s.px(x+18+i,40+j,m)
    elif w==2:
        s.grad(0,0,W,150,[P,P,d,R,l,G])
        if k==0:
            s.d.ellipse([92,60,164,132],fill=G);s.d.ellipse([97,65,159,127],fill=Wt)
        for a,b,ww in((10,24,40),(180,16,56),(60,46,34),(200,64,46),(6,76,50),(116,28,26)):
            for q in range(ww):
                hh=int(4*math.sin(q/ww*math.pi)+2*abs(math.sin(q/5)));s.rect(a+q,b-hh,1,hh+2,P if b<40 else d);s.px(a+q,b-hh,R if b<40 else l)
        pts=[(0,176)]+[(x,int(130-10*abs(math.sin(x/31))-6*abs(math.sin(x/13)))) for x in range(0,257,2)]+[(256,176)]
        s.poly(pts,d)
        for _ in range(160):s.rect(random.randrange(W),random.randrange(140,176),4,1,P)
        if k==0:
            for x,hh in((30,70),(214,50),(120,30)):
                for q in range(4):s.rect(x-16+q*3,150-q*hh//5-0,32-q*6,176,P if q%2 else 0) if 0 else None
        else: serpent_body(s)
    elif w==3:
        bricks(s,0,0,W,176,0,P,32,16)
        if k==0:
            s.d.ellipse([92,20,164,92],fill=K,outline=d);s.d.ellipse([98,26,158,86],fill=t);s.d.ellipse([106,32,150,76],fill=T);s.d.ellipse([110,35,146,72],fill=Wt)
            for a,b,r in((120,46,4),(134,58,6),(131,42,2),(118,61,2)):s.d.ellipse([a-r,b-r,a+r,b+r],fill=T)
            s.rect(98,74,61,13,t)
            for x in(112,128,144):s.rect(x,22,2,70,K)
            s.d.arc([90,18,166,94],0,360,fill=m)
            for x0 in(20,180):
                for yy in(30,46,62):
                    s.rect(x0-4,yy+5,60,2,Hr);s.rect(x0-4,yy+5,60,1,h)
                    for q in range(4):
                        for j,r in enumerate(SKUL):
                            for i,c in enumerate(r):
                                if c=='#':s.px(x0+q*13+i,yy+j,m if j<4 else d)
                                elif 2<j<6 and 1<i<10:s.px(x0+q*13+i,yy+j,K)
                for q in(-4,54):s.rect(x0+q,24,3,56,Hr);s.rect(x0+q,24,1,56,h)
        else:
            for x in(28,76,164,212):
                s.rect(x,0,14,176,d);s.rect(x,0,1,176,m);s.rect(x+11,0,3,176,P)
                for y in range(4,176,14):
                    for j,r in enumerate(SKUL):
                        for i,c in enumerate(r):
                            if c=='#':s.px(x+1+i,y+j,P)
            s.d.ellipse([94,24,162,92],outline=d,width=3);s.d.ellipse([102,32,154,84],outline=d)
            for j,r in enumerate(SKUL):
                for i,c in enumerate(r):
                    if c=='#':s.rect(104+i*4,40+j*4,4,4,P);s.rect(104+i*4,40+j*4,4,1,d)
    else:
        bricks(s,0,0,W,176,0,P,32,16)
        cx,cy=128,66
        if k==0:
            s.grad(0,0,W,90,[0,P,d,P,0])
            for _ in range(70):s.px(random.randrange(W),random.randrange(100),random.choice([Wt,T,m]))
            for x in range(0,256,64):
                s.rect(x,0,16,176,d);s.rect(x,0,2,176,m);s.rect(x+13,0,3,176,0)
                for y in range(4,176,16):
                    for j,r in enumerate(GRECA):
                        for i,c in enumerate(r):
                            if c=='#':s.px(x+2+i,y+j,P)
        else:
            for q in range(24):
                a=q/24*2*math.pi;r2=62 if q%2 else 54
                s.poly([(cx+44*math.cos(a-.1),cy+44*math.sin(a-.1)),(cx+r2*math.cos(a),cy+r2*math.sin(a)),(cx+44*math.cos(a+.1),cy+44*math.sin(a+.1))],h if q%2 else Hr)
            for r2,c in((46,Hr),(42,d),(32,P),(28,d),(16,Hr),(12,0)):s.d.ellipse([cx-r2,cy-r2,cx+r2,cy+r2],fill=c)
            for q in range(8):
                a=q/8*2*math.pi;x,y=int(cx+37*math.cos(a))-3,int(cy+37*math.sin(a))-3;s.d.rectangle([x,y,x+6,y+6],outline=m)
            for x in(20,60,180,220):s.rect(x,0,14,176,d);s.rect(x,0,2,176,m);s.rect(x+11,0,3,176,0)
    return s
def serpent_body(s):
    P0=[(290,220),(264,178),(230,150),(246,112),(234,82),(206,86),(196,112),(184,104),(178,88)]
    path=[]
    for i in range(1,len(P0)-2):
        for q in range(40):
            u=q/40;c=[0.5*((2*P0[i][z])+(-P0[i-1][z]+P0[i+1][z])*u+(2*P0[i-1][z]-5*P0[i][z]+4*P0[i+1][z]-P0[i+2][z])*u*u+(-P0[i-1][z]+3*P0[i][z]-3*P0[i+1][z]+P0[i+2][z])*u**3) for z in(0,1)]
            path.append((c[0],c[1],12-3*(i+u)/7))
    n=len(path)
    for i in range(0,n,7):
        x,y,r=path[i];x1,y1,_=path[max(0,i-3)];x2,y2,_=path[min(n-1,i+3)];dx,dy=x2-x1,y2-y1;L0=math.hypot(dx,dy) or 1;dx/=L0;dy/=L0;nx,ny=dy,-dx
        c=[T,R,F][(i//7)%3];ln=10
        s.poly([(x+nx*(r-3)+dx*5,y+ny*(r-3)+dy*5),(x+nx*(r+ln*.6)-dx,y+ny*(r+ln*.6)-dy),(x+nx*(r+ln)-dx*8,y+ny*(r+ln)-dy*8),(x+nx*(r-3)-dx*5,y+ny*(r-3)-dy*5)],c,K)
        for k in range(i,min(i+7,n)):
            x,y,r=path[k];s.d.ellipse([x-r,y-r,x+r,y+r],fill=K)
        for k in range(max(0,i-12),min(i+7,n)):
            x,y,r=path[k];s.d.ellipse([x-r+1,y-r+1,x+r-1,y+r-1],fill=F)
        for k in range(max(0,i-14),min(i+7,n)):
            x,y,r=path[k];s.d.ellipse([x-r+3,y-r+2,x+r-4,y+r-5],fill=T if (k//7)%2 else L)
# ------------------------------------------------ bosses 64x48, two frames
def boss(w):
    s=Scr(pal(WORLDPAL[w]),256,48)
    for f in(0,1):
        q=Scr(s.p,64,48);cx=32
        def P2(pts,c,o=K):
            q.poly([(cx-1-a,b) for a,b in pts],c,o);q.poly([(cx+a,b) for a,b in pts],c,o)
        if w==0:
            P2([(12,12),(20,1),(29,3),(30,14),(24,20)],G);P2([(17,11),(21,5),(26,7),(26,14)],R)
            P2([(0,4),(14,6),(26,18),(27,32),(18,42),(10,46),(0,47)],G,K);q.rect(cx-2,6,4,38,G)
            for a,b in((6,9),(12,12),(20,20),(22,28),(18,36),(3,14),(9,17)):
                P2([(a,b),(a+3,b),(a+3,b+3),(a,b+3)],h,h)
            P2([(8,20),(18,18),(21,23),(16,27),(9,26)],Wt);P2([(12,20),(15,20),(15,26),(12,26)],K)
            P2([(6,17),(19,14),(20,17),(8,20)],h)
            P2([(0,24),(4,25),(6,30),(0,33)],h);q.poly([(cx-5,30),(cx+4,30),(cx+1,34),(cx-2,34)],K)
            P2([(0,34),(12,34),(13,40 if not f else 45),(0,42 if not f else 47)],R if f else K)
            for a in(3,9):P2([(a,34),(a+3,34),(a+1,40)],Wt,Wt)
            P2([(16,30),(27,28),(28,29),(16,32)],Wt,Wt);P2([(16,34),(26,35),(16,35)],Wt,Wt)
            P2([(0,2),(5,4),(4,12),(0,14)],T);q.rect(cx-1,6,2,4,R)
        elif w==1:
            Z=lambda *p:[(a,b) for a,b in p]
            j=8 if f else 0
            q.poly(Z((62,24),(38,28),(10,31+j//2),(6,36+j//2),(20,40+j//2),(44,44),(62,42)),m,K)
            q.poly(Z((56,26),(38,28),(13,32+j//2),(24,35+j//2),(50,36)),R if f else K,K)
            q.poly(Z((62,2),(44,1),(30,4),(8,15),(1,21),(4,28),(24,28),(44,29),(62,30)),m,K)
            q.d.line(Z((60,3),(44,2),(31,5),(9,16)),fill=l,width=2)
            for a in(48,55):q.d.line(Z((a,4),(a-4,16),(a,26)),fill=d,width=2)
            q.poly(Z((24,10),(36,8),(40,14),(34,18),(25,17)),G,K);q.rect(31,9,3,8,K)
            q.poly(Z((22,8),(38,4),(42,10),(36,7)),T,K);q.rect(5,20,3,2,K)
            for a,b in((4,9),(11,6),(18,6),(26,6),(34,6)):q.poly(Z((a,28),(a+4,28),(a+1,28+b)),Wt,Wt)
            for a in(14,22,31):q.poly(Z((a,36+j//2),(a+4,36+j//2),(a+2,31+j//2)),Wt,Wt)
            for a in range(44,62,6):q.rect(a,20,3,3,T)
            q.d.line(Z((30,40+j//2),(58,41)),fill=d)
        elif w==2:
            hx,hy,z=33,13,.62
            for k in range(9):
                a=math.radians(-100+k*22);ox,oy=hx+5,hy+10;r=26-abs(k-4)
                ex,ey=ox+r*math.cos(a),oy+r*math.sin(a);nx,ny=-math.sin(a)*3.6,math.cos(a)*3.6;mx,my=ox+(ex-ox)*.75,oy+(ey-oy)*.75;c=[R,T,G][k%3]
                q.poly([(ox,oy),(mx-nx,my-ny),(ex,ey),(mx+nx,my+ny)],c,K);q.d.line([(ox,oy),(mx,my)],fill={R:G,T:Wt,G:h}[c])
            j=6 if f else 0
            Z=lambda *p:[(hx+a*z,hy+b*z) for a,b in p]
            q.poly(Z((14,20),(-6,24),(-34,33+j),(-44,40+j),(-20,42+j),(6,40),(18,32)),F,K)
            q.poly(Z((8,22),(-8,25),(-32,33+j),(-20,36+j),(4,33)),R,K)
            q.poly(Z((20,2),(8,-5),(-8,-4),(-20,4),(-40,8),(-49,14),(-47,22),(-26,22),(-4,24),(16,26),(22,16)),L,K)
            q.d.line(Z((-44,19),(-26,20),(-4,22),(14,23)),fill=F);q.d.line(Z((-40,10),(-20,6),(-8,-2),(6,-3)),fill=Wt)
            q.poly(Z((-12,2),(2,0),(9,7),(2,13),(-10,12)),G,K);q.rect(hx-3,hy+2,2,5,K)
            q.poly(Z((-14,2),(-4,-4),(8,-3),(10,3),(0,-1)),T,K);q.rect(hx-27,hy+7,2,1,K)
            for a,n in((-45,8),(-36,5),(-29,5),(-22,5),(-14,5)):q.poly(Z((a,22),(a+5,22),(a+2,23+n)),Wt,Wt)
        elif w==3:
            for k,(a,r,c) in enumerate(((-62,31,R),(-40,30,T),(-20,27,R),(0,26,T),(20,27,R),(40,30,T),(62,31,R))):
                a=math.radians(a-90);ox,oy=32,26;ex,ey=ox+r*math.cos(a),oy+r*math.sin(a);nx,ny=-math.sin(a)*4,math.cos(a)*4;mx,my=ox+(ex-ox)*.8,oy+(ey-oy)*.8
                q.poly([(ox,oy),(mx-nx,my-ny),(ex,ey),(mx+nx,my+ny)],c,K)
            P2([(0,8),(14,9),(22,17),(22,28),(17,34),(12,35),(11,40),(0,41)],Wt);q.rect(cx-2,10,4,30,Wt)
            P2([(5,20),(12,17),(18,20),(17,28),(10,30),(5,27)],K)
            P2([(9,22),(13,21),(13,26),(9,26)],R if f else G,R if f else G)
            q.poly([(cx-1,28),(cx-4,34),(cx+3,34),(cx,28)],K)
            o=6 if f else 1
            P2([(0,40),(10,40),(10,41+o),(0,41+o)],R if f else K)
            for a in(1,4,7):P2([(a,36),(a+2,36),(a+2,41),(a,41)],Wt,K)
            P2([(0,41+o),(11,40+o),(9,47),(0,47)],Wt)
            P2([(0,9),(19,12),(22,16),(0,13)],G);P2([(0,8),(5,9),(5,14),(0,15)],T);
            for a in(9,15):P2([(a,11),(a+2,11),(a+2,13),(a,13)],R,R)
            P2([(21,28),(27,28),(27,36),(21,36)],G);P2([(23,30),(25,30),(25,33),(23,33)],T,T)
        else:
            for k in range(8):
                a=math.radians(12+k*13);r=31-k*.4
                for sg in(-1,1):
                    ox,oy=32+sg*5,27;ex,ey=32+sg*r*math.sin(a),27-min(26,r*math.cos(a));nx,ny=math.cos(a)*4,math.sin(a)*4*sg;c=[T,R,F][k%3];mx,my=ox+(ex-ox)*.8,oy+(ey-oy)*.8
                    q.poly([(ox,oy),(mx-nx,my-ny),(ex,ey),(mx+nx,my+ny)],c,K);q.d.line([(ox,oy),(mx,my)],fill={T:Wt,R:G,F:L}[c])
            P2([(8,14),(13,3),(19,6),(20,18),(14,22)],G);P2([(12,12),(14,7),(17,9),(17,16)],R)
            P2([(0,8),(10,10),(18,18),(18,29),(12,36),(9,46),(0,47)],G);q.rect(cx-2,9,4,36,G)
            P2([(0,8),(5,9),(5,17),(3,22),(0,23)],T);q.rect(cx-1,11,2,5,R)
            P2([(6,20),(14,18),(16,22),(13,26),(7,25)],Wt);P2([(9,20),(12,20),(12,24),(9,24)],R)
            P2([(6,16),(15,15),(16,17),(7,18)],h)
            P2([(0,24),(4,25),(8,31),(8,37),(0,37)],h);P2([(0,28),(4,28),(5,31),(0,33)],K)
            P2([(0,37),(8,37),(7,40 if not f else 45),(0,41 if not f else 46)],R if f else K)
            for a in(1,5):P2([(a,37),(a+2,37),(a+1,41)],Wt,Wt)
            P2([(20,26),(25,26),(25,33),(20,33)],T);P2([(22,28),(23,28),(23,30),(22,30)],G,G)
        s.im.paste(q.im,(f*64,0))
    return s
# ------------------------------------------------ title and panel
def title():
    import scenes_title as st
    return st.title()
def font():
    s=Scr(pal(),256,40)
    extra={'(':'001C224100',')':'0041221C00','+':'08083E0808',',':'0050300000','?':'0201510906','>':'7F3E1C0800','/':'2010080402'}
    f=dict(FONT);f.update(extra)
    art.FONT.update(extra)
    for n in range(64):
        ch=chr(32+n)
        if ch in f:
            s.text(n%32*8,n//32*8,ch,Wt);s.text(n%32*8,16+n//32*8,ch,G)
    # icons at y=32: 0 stone, 1 empty stone, 2 idol, 3 blank
    s.d.ellipse([0,32,7,39],fill=G,outline=h);s.rect(2,34,2,2,Wt)
    s.d.ellipse([8,32,15,39],outline=Hr)
    s.spr(A('''
K.KK.K..
GGGGGG..
GKGGKG..
GGGGGG..
.GRRG...
GGGGGG..
G.GG.G..
.GGGG...'''),16,32)
    return s
def hud():
    s=Scr(pal(),256,36)
    s.text(4,3,'SCORE',Wt);s.text(4,15,'VERA',T);s.text(4,26,'FOE',R)
    for i in range(16):s.rect(40+i*4,15,3,7,Hr);s.rect(40+i*4,26,3,7,Hr)
    for i in range(4):s.d.rectangle([112+i*20,15,131+i*20,34],outline=Hr)
    s.spr(KEY,196,15);s.spr([r[2:12] for r in VERA[:9]],233,14)
    return s
