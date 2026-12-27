from PIL import Image, ImageDraw
import random, math
W,H=256,212
FONT={'A':'7E1111117E','B':'7F49494936','C':'3E41414122','D':'7F4141413E','E':'7F49494941','F':'7F09090901','G':'3E41415132','H':'7F0808087F','I':'00417F4100','J':'2040413F01','K':'7F08142241','L':'7F40404040','M':'7F021C027F','N':'7F0408107F','O':'3E4141413E','P':'7F09090906','Q':'3E4151215E','R':'7F09192946','S':'2649494932','T':'01017F0101','U':'3F4040403F','V':'1F2040201F','W':'3F4038403F','X':'6314081463','Y':'0304780403','Z':'6151494543','0':'3E5149453E','1':'00427F4000','2':'7249494946','3':'2141494D33','4':'1814127F10','5':'2745454539','6':'3C4A494931','7':'4121110907','8':'3649494936','9':'464949291E','-':'0808080808','.':'0060600000',':':'0000360000','!':'00005F0000',"'":'0000070000',' ':'0000000000'}
# index letters
K,Wt,S,Hr,R,G,h,d,m,l,t,T,F,L,P=range(1,16)
IDX=dict(K=1,W=2,S=3,H=4,R=5,G=6,h=7,d=8,m=9,l=10,t=11,T=12,F=13,L=14,P=15)
IDX['0']=0;IDX['M']=9
def pal(over=None):
    p={0:(0,0,0),1:(0,0,1),2:(7,7,7),3:(7,5,3),4:(3,1,0),5:(7,1,1),6:(7,6,1),7:(5,3,1),
       8:(2,1,1),9:(4,3,2),10:(6,5,3),11:(0,3,3),12:(1,6,5),13:(0,3,1),14:(2,5,1),15:(1,1,2)}
    p.update(over or {}); assert all(0<=c<=7 for v in p.values() for c in v); return p
B4=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
class Scr:
    def __init__(s,p,w=W,h=H,bg=0):
        s.p=p;s.im=Image.new('L',(w,h),bg);s.d=ImageDraw.Draw(s.im);s.d.fontmode='1'
    def px(s,x,y,c):
        if 0<=x<s.im.width and 0<=y<s.im.height:s.im.putpixel((int(x),int(y)),c)
    def g(s,x,y): return s.im.getpixel((x,y)) if 0<=x<s.im.width and 0<=y<s.im.height else -1
    def rect(s,x,y,w,h,c): s.d.rectangle([x,y,x+w-1,y+h-1],fill=c)
    def poly(s,pts,c,o=None): s.d.polygon(pts,fill=c,outline=o)
    def grad(s,x,y,w,h,cols):
        n=len(cols)-1
        for j in range(h):
            v=j/max(1,h-1)*n;i=min(int(v),n-1);f=v-i
            for q in range(w): s.px(x+q,y+j,cols[i+1] if f*16>B4[(y+j)%4][(x+q)%4]+.5 else cols[i])
    def spr(s,rows,x,y,flip=False,mir=False,sub=None):
        for j,r in enumerate(rows):
            if mir:r=r+r[::-1]
            if flip:r=r.ljust(16,'.')[::-1]
            for i,c in enumerate(r):
                if c!='.':
                    if sub:c=sub.get(c,c)
                    s.px(x+i,y+j,IDX[c])
    def text(s,x,y,str,c,sh=None,bold=True):
        for ch in str:
            b=bytes.fromhex(FONT[ch])
            for i in range(5):
                for j in range(7):
                    if b[i]>>j&1:
                        for e in ((0,1) if bold else (0,)):
                            if sh is not None:s.px(x+i+e+1,y+j+1,sh)
            for i in range(5):
                for j in range(7):
                    if b[i]>>j&1:
                        for e in ((0,1) if bold else (0,)): s.px(x+i+e,y+j,c)
            x+=8 if bold else 6
    def ctext(s,y,str,c,sh=None): s.text((s.im.width-len(str)*8)//2+1,y,str,c,sh)
    def rgb(s):
        lut=[tuple(round(v*255/7) for v in s.p[i]) for i in range(16)]
        o=Image.new('RGB',s.im.size);o.putdata([lut[i] for i in s.im.getdata()]);return o
    def save(s,n,z=4):
        a=s.rgb();a.resize((a.width*z,a.height*z),0).save(n);print(n,'kleuren:',len(set(s.im.getdata())))
def A(t): return [r for r in t.strip('\n').split('\n')]
GRECA=A('''
.##########.
.#........#.
.#.######.#.
.#.#....#.#.
.#.#.##.#.#.
.#.#.#..#.#.
.#.#.####.#.
.#.#......#.
.#.########.
.#..........
.###########
............''')
FACE=A('''
..########..
.#........#.
.#.##..##.#.
.#.##..##.#.
.#...##...#.
.#...##...#.
.#.#....#.#.
.#.######.#.
.#.#.##.#.#.
.#........#.
..########..
............''')
SUN=A('''
.....##.....
.#...##...#.
..#.####.#..
...#....#...
..#..##..#..
###.####.###
###.####.###
..#..##..#..
...#....#...
..#.####.#..
.#...##...#.
.....##.....''')
SKUL=A('''
..########..
.##########.
.##########.
.#..####..#.
.#..####..#.
.####..####.
..########..
...#.##.#...
...#.##.#...
...######...
............
............''')
def block(s,x,y,motif=None,c=(d,m,l),rng=random):
    D,M,Lc=c
    s.rect(x,y,16,16,M);s.rect(x,y,16,1,Lc);s.rect(x,y,1,16,Lc);s.rect(x,y+15,16,1,D);s.rect(x+15,y,1,16,D)
    if motif:
        for j,r in enumerate(motif):
            for i,ch in enumerate(r):
                if ch=='#':
                    s.px(x+3+i,y+3+j,Lc) if s.g(x+3+i,y+3+j)==M else 0
        for j,r in enumerate(motif):
            for i,ch in enumerate(r):
                if ch=='#': s.px(x+2+i,y+2+j,D)
    else:
        for _ in range(6): s.px(x+rng.randrange(2,14),y+rng.randrange(2,14),rng.choice([D,Lc]))
        if rng.random()<.45:
            a,b=x+rng.randrange(3,12),y+1
            for _ in range(8): s.px(a,b,D);a+=rng.choice([-1,0,1]);b+=1
def bricks(s,x,y,w,h,lo,hi,bw=24,bh=12):
    s.rect(x,y,w,h,lo)
    for r in range(h//bh+1):
        for c in range(-1,w//bw+2):
            bx=x+c*bw+(bw//2 if r%2 else 0);by=y+r*bh
            for i in range(bw-1):
                if x<=bx+i<x+w and by<y+h:
                    s.px(bx+i,by,hi)
            for j in range(bh-1):
                if x<=bx<x+w and by+j<y+h:s.px(bx,by+j,hi)
            if random.random()<.3:
                for i in range(3,bw-4):
                    for j in range(3,bh-2):
                        if (i+j)%2==0 and x<=bx+i<x+w and by+j<y+h:s.px(bx+i,by+j,hi)
VERA=A('''
....KKKKKK......
...KHHHHHHK.....
..KHHhhHHHHK....
..KHhHHHHHHK....
.KRRRRRRRRRK....
KRKHHHSSSSSK....
RK.HHSSKSKSK....
.KHHHSSKSKSK....
.KHHKSSSSSSK....
KHHK.KSSRRK.....
KHK..KKSSK......
.K..KTTTTTK.....
...KTTTTTTTK....
..KTTKWWWWKSK...
.KTKKWWWWWWSK...
.KK.KSWWWWKSK...
....KSKWWWKK....
....KSGGGGGK....
.....KhhhhhK....
....KhhhhhhK....
....KhhKKhhK....
....KSSKKSSK....
....KHHKKHHHK...
....KHHHKHHHK...''')
RUN=VERA[:18]+A('''
....KhhhhhhKKK..
...KhhhKKhhhSHK.
..KhhKK..KKSHHK.
.KSSK......KHK..
KHHK........K...
KHHHK...........''')
WHIP=VERA[:12]+A('''
...KTTTTTTTKKKK.
..KTTKWWWWSSSSSK
.KTKKWWWWWWKKKK.
.KK.KWWWWWK.....
....KWWWWWK.....''')+VERA[17:]
CRAWL=A('''
......KKKKKK....
.....KHHHHHHK...
....KHhhHHHHHK..
...KRRRRRRRRRK..
.KKRKHHSSKSKSK..
KTTKHHHSSKSKSK..
.KTTKHKSSSSSSK..
KhWWTTTKSSRRK...
KhhWWTTTTKKK....
KhhGWWWWWSK.....
KSKhhKWWKSSK....
HHHKSSKKKKSSK...''')
JAG=A('''
.KK.....
KGGK.KKK
KGRGKGGG
KGGGGGhG
.KGGhGGG
KGhGGGGG
KGGKKKGG
KGKTTKGG
KGGKKGGG
KGhGGGGK
KGGGGGKK
.KGhGWWK
.KGGKRRR
..KGWRWR
...KGGGG
....KKKK''')
SNA=A('''
....KKKK
..KKLLLL
.KLLLFLL
KLLFFLFF
KLFFFFLF
KLFKKKFF
KFKGGKFF
KFFKGKFF
KFFFKFFF
.KFFFFKF
.KFLLFFF
..KWFFFF
..KWKWKR
...KWKKR
.....KKR
......KR''')
BIR=A('''
.....R.R
..R..RKR
..RRKRRR
.KRRRRRR
KTTTRRRR
KTTTTTTT
KTWWWTTT
KTWKWTTT
KTWWWTKK
KTTTTKGG
.KTTTKGG
.KTTTKGG
..KTTKGG
...KTTKG
....KKKG
.......K''')
DEA=A('''
...KKKKK
.KKWWWWW
KWWWWWWW
KWWWWWWW
KWWWWWWW
KWKKKKWW
KWKRRKWW
KWKRRKWW
KWWKKKWW
KWWWWWKK
.KWWWWKK
..KWWWWW
..KWKWKW
..KWKWKW
...KWWWW
....KKKK''')
SKEL=A('''
...T.R.T........
W..TTRTTK.......
WK.TTRTTTK......
WKKGGGGGGK......
G.KWWWWWWK......
G.KKWKKWWK......
G.KRWKRWWK......
G.KWWWWWWK......
G..KWKWKK.......
G...KKWKK.......
G..KWWWWWK......
G.KWKKWKKWK.....
GKWKWWWKKWK.....
GKWKKWKKKWK.....
WWK.KWWKWK......
G...KKWK........
G..KRRRRRK......
G..KRGGGRK......
G..KRRGRRK......
G..KWKKKWK......
G..KWK.KWK......
G..KWK.KWK......
..KKWK.KWK......
..KWWK.KWWK.....''')
BAT=A('''
.....K..
.KK..KPK
KPPKKPPP
KPPPPKRP
KPKPPPPP
KKKPKPWP
....KKPP
......KK''')
VIP=A('''
..KKKK..........
.KLLLLK.........
KLKRLLLK........
KLLLLFLK........
RKKKLLFK....KK..
...KLLFK...KLK..
..KLLFK..KKLFK..
.KLLFKKKKLLFK...
.KLFFLLLLFFK....
.KGFFFGFFFKGK...
..KKGKKGKKKK....''')
KEY=A('''
..KKKK..........
.KGGGGK.........
KGGKKGGKKKKKKKK.
KGK..KGGGGGGGGGK
KGK..KGGhhhGhGhK
KGGKKGGKKKKGKGK.
.KGhhhK...KGKGK.
..KKKK.....K.K..''')
HEART=A('''
.KK..KK.
KRRKKRRK
KRWRRRRK
KRRRRRRK
.KRRRRK.
..KRRK..
...KK...''')
GEM=A('''
...KKKK
..KTTWW
.KTTWTT
KTTWTTT
KtttTTT
.KtttTT
..KtttT
...KttT
....KtT
.....KT''')
POT=A('''
..KKKK..
..KhhK..
...KWK..
..KWWK..
.KW..WK.
KWRRRRWK
KRRWRRRK
KRRRRRRK
.KRRRRK.
..KKKK..''')
WHEEL=['T','F']
def hud(s,world,masks=4,sel=0,life=11,boss=None,score='012450',keys=2):
    s.rect(0,0,W,36,0)
    s.text(4,3,'SCORE '+score,Wt);s.text(132,3,world,G)
    s.text(4,15,'VERA',T);
    for i in range(16): s.rect(40+i*4,15,3,7,R if i<life else Hr)
    s.text(4,26,'FOE' if not boss else boss,R)
    for i in range(16): s.rect(40+i*4,26,3,7,h if (boss or i<5) else Hr)
    for i,mk in enumerate((JAG,SNA,BIR,DEA)):
        x=112+i*21
        s.d.rectangle([x,15,x+19,34],outline=G if i==sel else Hr)
        if i<masks:s.spr(mk,x+2,17,mir=True)
    s.spr(KEY,200,16);s.text(200,26,'X%d'%keys,Wt)
    s.spr(POT,232,14);s.text(228,26,'X1',Wt)
def outline_poly(s,pts,c): s.poly(pts,c,K)
def leaf(s,x,y,n,dx,c1,c2):
    for i in range(n):
        w=max(1,int(3*math.sin((i+1)/(n+1)*math.pi)+.6));yy=y+int((i/n)**2*n*.6)
        for j in range(w): s.px(x+dx*i,yy+j,c1 if j==0 else c2)
def fern(s,x,y,n=14,c1=L,c2=F):
    for k,(a) in enumerate((-1.0,-.6,-.2,.2,.6,1.0)):
        for i in range(n):
            q=i/n;xx=x+a*n*q;yy=y-n*(q*1.5-q*q*(.7+abs(a)*.7))
            s.px(xx,yy,c1);s.px(xx,yy+1,c2)
            if i%2 and i>3:s.px(xx,yy+2,c1 if i%4==1 else c2);
def vine(s,x,y,n):
    for j in range(n):
        o=int(round(math.sin(j/5)*1.4));s.px(x+o,y+j,F);s.px(x+o+1,y+j,L)
        if j%6==2:
            for i in range(4):s.px(x+o+2+i,y+j-(i%3>0),L if i<3 else F)
        if j%6==5:
            for i in range(4):s.px(x+o-1-i,y+j-(i%3>0),F if i>1 else L)
def torch(s,x,y):
    s.poly([(x+4,y-8),(x+8,y),(x+6,y+5),(x+2,y+5),(x,y)],R);s.poly([(x+4,y-4),(x+6,y+1),(x+5,y+4),(x+3,y+4),(x+2,y+1)],G)
    s.px(x+4,y+3,Wt);s.px(x+4,y+2,Wt)
    s.rect(x,y+6,9,2,G);s.rect(x+2,y+8,5,2,h);s.rect(x+3,y+10,3,5,Hr)
