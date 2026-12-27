#!/usr/bin/env python3
"""Builds all data for The Mask of Xolotl and assembles the ROM."""
import os,sys,random,subprocess,itertools,json,math
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
sys.path.insert(0,'tools')
from draw import *
import levels,music
os.makedirs('build',exist_ok=True)
BP=pal(WORLDPAL[0])
def dist(a,b):
    return sum((x-y)**2 for x,y in zip(BP[a],BP[b]))+1
def grid(rows,h=24):
    g=[[IDX[c] if c not in '. ' else 0 for c in r.ljust(16,'.')[:16]] for r in rows]
    return g+[[0]*16]*(h-len(g))
VSETS=[[grid(masked(f,m)) for f in FRAMES] for m in range(5)]
ESETS=[([grid(f,h) for f in fr],h) for fr,h in ENEMY]
# ---------- choose the palette order so that OR-ed sprites give the most colours
def rowsets():
    v={};e={}
    for fs in VSETS:
        for g in fs:
            for r in g:
                c={}
                for p in r:
                    if p:c[p]=c.get(p,0)+1
                if len(c)>3:
                    k=frozenset(c);v.setdefault(k,{p:0 for p in c})
                    for p,n in c.items():v[k][p]+=n
    for fr,h in ESETS:
        for g in fr:
            for r in g:
                c={}
                for p in r:
                    if p:c[p]=c.get(p,0)+1
                if len(c)>2:
                    k=frozenset(c);e.setdefault(k,{p:0 for p in c})
                    for p,n in c.items():e[k][p]+=n
    return v,e
def closure(cols):
    s=set()
    for m in range(1,1<<len(cols)):
        x=0
        for i,c in enumerate(cols):
            if m>>i&1:x|=c
        s.add(x)
    return s
CL={n:[(c,closure(c)) for c in itertools.combinations(range(1,16),n)] for n in(1,2,3)}
def best(cset,perm,n):
    inv={perm[c]:c for c in range(1,16)}
    b=None
    for cols,cl in CL[n]:
        e=0
        for c,k in cset.items():
            if perm[c] not in cl:
                e+=k*min(dist(c,inv[x]) for x in cl)
                if b and e>=b[0]:break
        else:
            if b is None or e<b[0]:b=(e,cols)
            if e==0:break
    return b
def optimise():
    p='tools/palette.json'
    if os.path.exists(p):return {int(k):v for k,v in json.load(open(p)).items()}
    vs,es=rowsets();random.seed(5)
    vl=list(vs.values());el=list(es.values())
    def cost(perm):return sum(best(c,perm,2)[0] for c in el)+sum(best(c,perm,3)[0] for c in vl)*1.5
    bestp=None
    for start in range(3):
        o=list(range(1,16));random.shuffle(o);perm={0:0,**{i+1:o[i] for i in range(15)}}
        cur=cost(perm);T0=cur/20
        for it in range(420):
            a,b=random.sample(range(1,16),2);q=dict(perm);q[a],q[b]=q[b],q[a];c=cost(q)
            if c<cur or random.random()<math.exp((cur-c)/(T0*(1-it/420)+1e-6)):perm,cur=q,c
            if bestp is None or cur<bestp[0]:bestp=(cur,dict(perm))
        print('palette search',start,round(cur),round(bestp[0]))
    json.dump(bestp[1],open(p,'w'));return bestp[1]
PERM=optimise()
INV={v:k for k,v in PERM.items()}
def encode(g,n):
    """rows of art colours -> n layers of (pattern rows, colour bytes)"""
    lay=[([],[]) for _ in range(n)]
    for r in g:
        c={}
        for p in r:
            if p:c[p]=c.get(p,0)+1
        cols=best(c,PERM,min(n,max(1,len(c))) if len(c)<n else n)[1] if c else (1,)
        cols=tuple(cols)+(0,)*(n-len(cols))
        opts={}
        for m in range(1,1<<n):
            x=0;ok=True
            for i in range(n):
                if m>>i&1:
                    if not cols[i]:ok=False
                    x|=cols[i]
            if ok and (x not in opts or bin(m).count('1')<bin(opts[x]).count('1')):opts[x]=m
        bits=[0]*n
        for i,p in enumerate(r):
            if not p:continue
            t=PERM[p]
            if t not in opts:t=min(opts,key=lambda x:dist(p,INV[x]))
            for k in range(n):
                if opts[t]>>k&1:bits[k]|=0x8000>>i
        for k in range(n):
            lay[k][0].append(bits[k]);lay[k][1].append((0x40 if k else 0)|(cols[k] or 0))
    return lay
def pat16(b):return bytes(x>>8 for x in b)+bytes(x&255 for x in b)
def spr_bytes(g,n):
    g=(g+[[0]*16]*32)[:32]
    lay=encode(g,n);p=b'';c=b''
    for part in(0,16):
        for k in range(n):p+=pat16(lay[k][0][part:part+16]);c+=bytes(lay[k][1][part:part+16])
    return p+c
# ---------- sprites
vera=[]
for m in range(5):
    b=b''
    for g in VSETS[m]:
        b+=spr_bytes(g,3)+spr_bytes([r[::-1] for r in g],3)
    assert len(b)==24*288;vera.append(b)
en=b''.join(spr_bytes(g,2) for fr,h in ESETS for g in fr)
assert len(en)==192*4*len(ENEMY)
def mono(rows):return pat16([sum(0x8000>>i for i,c in enumerate(r) if c!='.') for r in rows])
fixed=b''.join(mono(r) for r in FIXED);assert len(fixed)==384
# ---------- bitmaps
def raw(s,y0=0,y1=None):
    d=s.im.crop((0,y0,256,y1 or s.im.height)).tobytes()
    return bytes(PERM[d[i]]<<4|PERM[d[i+1]] for i in range(0,len(d),2))
def zx(data):
    open('build/t.bin','wb').write(data)
    subprocess.run(['zx0','-f','-q','build/t.bin','build/t.zx0'],check=True,stdout=subprocess.DEVNULL)
    return open('build/t.zx0','rb').read()
chunks=[];assets=[]
def asset(name,data,line):
    a=line*128;first=len(chunks);n=0
    for i in range(0,len(data),4096):chunks.append((zx(data[i:i+4096]),len(data[i:i+4096])));n+=1
    assets.append((name,first,n,a>>16,a&0xffff))
asset('A_FONT',raw(font()),768+176)
asset('A_HUD',raw(hud()),0)
asset('A_TITLE',raw(title()),0)
A_WORLD=len(assets)
for w in range(5):
    asset(None,raw(tileset(w)),512);asset(None,raw(boss(w)),640)
    asset(None,raw(bg(w,0)),768);asset(None,raw(bg(w,1)),768)
# ---------- palettes
def palbytes(p):
    b=b''
    for hw in range(16):
        r,g,bl=p[INV[hw]];b+=bytes([r<<4|bl,g])
    return b
# ---------- tile attributes
TR,DY=0x80,0x40
attr=[0]*128
for i in list(range(1,7+1))+list(range(8,15)):attr[i]=16
attr[15]=1|TR
for n,v in {16:2|TR,17:3|TR,18:4,19:4,20:17,21:18,22:5|TR,23:19|DY,24:20|DY,25:21|DY,26:21|DY,27:10|TR|DY,28:10|TR|DY,29:9|TR|DY,30:9|TR|DY,31:22|DY,
    32:23,33:23,34:8|TR,43:0|TR|DY,44:TR,45:TR,46:TR,47:TR,48:0,49:0,50:TR,53:4,54:TR}.items():attr[n]=v
for n in(35,36,37,38):attr[n]=6
for n in(39,40,41,42):attr[n]=7
for n in range(96,128):attr[n]=TR
# ---------- rooms
names=list(levels.R);rid={n:i for i,n in enumerate(names)}
texts=[]
def nb(n,dc,dr):
    if n[1]=='Z':return 0xff
    m=f"{n[0]}{chr(ord(n[1])+dr)}{int(n[2])+dc}"
    return rid.get(m,0xff)
def find(room,ch):
    for y,r in enumerate(levels.R[room][1]):
        if ch in r:return y*16+r.index(ch)
ENT=dict(s=1,b=2,v=3,w=4,o=5,e=6,z=7,f=8)
ITEM=dict(k=0x20,h=0x21,g=0x22,p=0x23,K=0x28)
ITEM['$']=0x29
KEEP={}
SOLID=set('#CGx|LB><')
roomdata=[];warn=0
TABS=[]
for n in names:
    bgk,rows,tab=levels.R[n];w=int(n[0])-1;rnd2=random.Random(n)
    t=[0]*176;ob=[];bit=0;c=lambda x,y:rows[y][x] if 0<=x<16 and 0<=y<11 else '#'
    objs2=[]
    for y in range(11):
        for x in range(16):
            ch=rows[y][x];i=y*16+x
            if ch=='#':
                top=y>0 and c(x,y-1) not in '#CGxI|L'
                k=rnd2.random();lst=[0,1,2,3,4,5,6]
                m={0:[1,1,2,3],1:[1,1,2,2],2:[1,1,2,4],3:[1,1,5,5],4:[1,2,2,4]}[w][int(k*4)]
                t[i]=m+7 if top else m
                if y==0:t[i]=m
            elif ch in '=H^~CGux|I/_B><@t*!P,i':
                t[i]={'=':15,'H':16,'^':17,'~':18,'C':20,'G':21,'u':22,'x':23,'|':24,'I':43,'/':27,'_':29,'B':31,'>':32,'<':33,'@':34,'t':44,'*':45,'!':46,'P':47,',':50,'i':49}[ch]
                if ch=='_':ob.append((0x80,i,0,0))
                if ch in '><':ob.append((0x10|(ch=='<'),i,40+i%50,0))
                if ch=='@':
                    assert tab,n;ob.append((0x50,i,len(TABS),0));TABS.append(tab)
            elif ch=='L' and c(x,y-1)!='L':
                assert c(x,y+1)=='L',n
                t[i]=25;t[i+16]=26;ob.append((0x60,i,bit,0));bit+=1
            elif ch in ENT:ob.append((ENT[ch],i,rnd2.randrange(2),0))
            elif ch in ITEM or ch=='M':
                code=ITEM.get(ch,0x24+w);ob.append((code,i,bit,0));KEEP.setdefault(ch,[]).append(n);bit+=1
            elif ch in '12345':
                for d,o in((-16,35),(-15,36),(0,37),(1,38)):t[i+d]=o
                if ch=='1':dst=next(q for q in names if q[0]=='1' and find(q,n[0]) is not None);cell=find(dst,n[0]);kind=0
                else:dst=ch+'B0' if ch+'B0' in rid and find(ch+'B0','1') is not None else ch+'D0';cell=find(dst,'1');kind=2 if ch=='5' else 0
                ob.append((0x40|kind,i,rid[dst],cell))
            elif ch=='X':
                for d,o in((-16,39),(-15,40),(0,41),(1,42)):t[i+d]=o
                ob.append((0x40|(0 if w==4 else 1),i,rid[n[0]+'Z'],9*16+3))
            elif ch=='Q':ob.append((0x70,i,0,0))
    if any(ch in r for r in rows for ch in '|I'):
        lv=find(n,'/');ob.append((0x90,0xff if lv is None else lv,bit,0));bit+=1
    assert bit<=8,n
    ne=sum(1 for o in ob if 1<=o[0]<=8);assert ne<=5,(n,ne)
    ex=[nb(n,0,-1),nb(n,0,1),nb(n,-1,0),nb(n,1,0)]
    op=lambda a,b:sum(p in '.HuC' and q in '.HuC' for p,q in zip(a,b))
    if ex[0]!=255 and not op(rows[0],levels.R[names[ex[0]]][1][10]):ex[0]=255
    if ex[1]!=255 and not op(rows[10],levels.R[names[ex[1]]][1][0]):ex[1]=255
    # an opening must lead somewhere (the jungle sky may be open)
    if n!='3Z':
        for e,x in((ex[2],0),(ex[3],15)):
            if e==0xff:
                for y in range(11):
                    if rows[y][x] not in SOLID:print(f'FALSE EXIT {n} row {y} col {x}');warn+=1
        if ex[0]==0xff and w!=0:
            for x in range(16):
                if rows[0][x] not in SOLID:print(f'FALSE EXIT {n} top col {x}');warn+=1
        if ex[1]==0xff:
            for x in range(16):
                if rows[10][x] not in SOLID and rows[10][x] not in '^~':print(f'FALSE EXIT {n} bottom col {x}');warn+=1
    # check that edges fit
    for e,(xs,ys,ox,oy) in zip(ex,((range(16),[0],0,10),(range(16),[10],0,-10),([0],range(11),15,0),([15],range(11),-15,0))):
        if e==0xff:continue
        o=levels.R[names[e]][1]
        for x in xs:
            for y in ys:
                a=rows[y][x] in SOLID;b=o[y+oy if oy else y][x+ox if ox else x] in SOLID
                if a!=b:print(f'edge mismatch {n} ({x},{y})={rows[y][x]} vs {names[e]}');warn+=1
    roomdata.append(bytes([w,bgk]+ex)+bytes(t)+b''.join(bytes(o) for o in ob)+b'\xff')
print('rooms',len(names),'keys',{k:v for k,v in KEEP.items() if k in 'kKgM'},'edge warnings',warn)
# ---------- texts
T=[('TXT_WORLD%d'%(i+1),x) for i,x in enumerate(levels.WORLDS)]
T+=[('TXT_NEEDIDOL','THE SEAL OF THE GOD IS\nSHUT. FIND THE GOLDEN\nIDOL OF THIS WORLD.'),
('TXT_NEEDSTONES','FOUR EMPTY SOCKETS...\nTHE DOOR WAITS FOR\nFOUR SUN STONES.'),
('TXT_GONE','THE HALL IS EMPTY.\nTHIS GOD IS BEATEN AND\nHIS SUN STONE IS YOURS.'),
('TXT_PAUSE','PAUSE\n\nSPACE: GO ON\nR: RESTART THIS ROOM\n   (COSTS SOME LIFE)'),
('TXT_GEM','A JADE GEM!\n\nYOUR LIFE GROWS.'),
('TXT_IDOL','THE GOLDEN IDOL!\n\nIT OPENS THE SEALED\nDOOR OF THE GOD.'),
('TXT_MASK1','THE MASK OF THE JAGUAR\n\nCLIMB SCRATCHED WALLS:\nWALK INTO THEM AND\nHOLD UP. JUMP TO LEAP.'),
('TXT_MASK2','THE MASK OF THE SERPENT\n\nHOLD DOWN AND WALK TO\nCRAWL THROUGH TUNNELS.'),
('TXT_MASK3','THE MASK OF THE BIRD\n\nHOLD JUMP TO GLIDE AND\nTO RIDE RISING AIR.'),
('TXT_MASK4','THE MASK OF THE DEAD\n\nWALK THROUGH BLUE\nSTONE. TAKE IT OFF TO\nSTAND ON BLUE STONE.'),
('TXT_STONE1','THE JAGUAR GOD FALLS!\n\nA SUN STONE IS YOURS.\nTHE TEMPLE CALLS YOU.'),
('TXT_STONE2','THE STONE SERPENT\nCRUMBLES!\n\nA SUN STONE IS YOURS.'),
('TXT_STONE3','THE WINGED SERPENT\nFLIES NO MORE!\n\nA SUN STONE IS YOURS.'),
('TXT_STONE4','DEATH HIMSELF BOWS!\n\nA SUN STONE IS YOURS.')]
nt=len(T);T+=[('TXT_TAB%d'%i,x) for i,x in enumerate(TABS)]
for n,x in T:
    assert all(len(l)<=25 for l in x.split('\n')) and x.count('\n')<=4,x
# tablet objects hold the final text number
rd=[]
for r in roomdata:
    b=bytearray(r);i=182
    while b[i]!=0xff:
        if b[i]==0x50:b[i+2]+=nt
        i+=4
    rd.append(bytes(b))
def db(b):return '\n'.join('          db '+','.join(str(x) for x in b[i:i+24]) for i in range(0,len(b),24))+'\n'
def esc(x):return ','.join(('"%s"'%l) if l else '""' for l in [x]) 
o='text_tab: dw '+'\n          dw '.join(','.join('t%d'%j for j in range(i,min(i+8,len(T)))) for i in range(0,len(T),8))+'\n'
for i,(n,x) in enumerate(T):
    o+='t%d:'%i
    ls=x.split('\n')
    for j,l in enumerate(ls):
        end='10' if j<len(ls)-1 else '0'
        o+='          db '+(f'"{l}",' if l else '')+end+'\n'
open('build/texts.asm','w').write(o)
# ---------- bank layout
BANKS={2:('ROOMS',None),3:('MUSIC',None),4:('SPR',en+fixed)}
files={}
files[2]='room_tab: dw '+'\n          dw '.join(','.join('r%d'%j for j in range(i,min(i+8,len(rd)))) for i in range(0,len(rd),8))+'\n'
for i,r in enumerate(rd):files[2]+=f'r{i}: ; {names[i]}\n'+db(r)
m='song_tab:\n'
for i in range(len(music.SONGS)):m+=f'          dw s{i}a,s{i}b,s{i}c\n'
for i,s in enumerate(music.SONGS):
    for ch,d in zip('abc',s):m+=f's{i}{ch}:\n'+db(d)+f'          db 0E0h\n          dw s{i}{ch}\n'
m+='ins_tab:  dw '+','.join('i%d'%i for i in range(len(music.INS)))+'\n'
for i,(f,e) in enumerate(music.INS):m+=f'i{i}:\n'+db([f]+e[:-1]+[0x80|e[-1]])
m+='sfx_tab:  dw '+','.join('x%d'%i for i in range(len(music.SFX)))+'\n'
for i,e in enumerate(music.SFX):m+=f'x{i}:\n'+db(music.encode_sfx(e))
m+='note_tab: dw '+','.join(str(min(4095,round(3579545/32/(440*2**((n+12-57)/12))))) for n in range(96))+'\n'
files[3]=m
open('build/spr.bin','wb').write(en+fixed)
files[4]='enemy_spr:\n          incbin "../build/spr.bin"\nfixed_spr equ enemy_spr+%d\n'%len(en)
vt=[]
for k in range(5):
    open(f'build/vera{k}.bin','wb').write(vera[k]);b=5+k//2;files.setdefault(b,'')
    files[b]+=f'vera{k}: incbin "../build/vera{k}.bin"\n';vt.append((b,k))
# compressed chunks, first fit
free={7:16384-len(vera[4])};nextb=8;ct=[]
blob=b''
for i,(d,rl) in enumerate(chunks):
    b=next((b for b in sorted(free) if free[b]>=len(d)),None)
    if b is None:b=nextb;nextb+=1;free[b]=16384;files[b]=''
    free[b]-=len(d);open(f'build/c{i}.bin','wb').write(d)
    files[b]+=f'c{i}: incbin "../build/c{i}.bin"\n';ct.append((b,i,rl))
total=nextb
size=16
while size<total:size*=2
o=''
for b in range(2,size):o+=f'; ---- bank {b} ----\n          org 8000h\n'+files.get(b,'')+'          ASSERT $ <= 0C000h\n          ds 0C000h-$,0FFh\n'
open('build/banks.asm','w').write(o)
# ---------- tables in the fixed bank
o='asset_tab:\n'
for a in assets:o+=f'          db {a[1]},{a[2]},{a[3]}\n          dw {a[4]}\n'
o+='chunk_tab:\n'
for b,i,rl in ct:o+=f'          db {b}\n          dw c{i},{rl}\n'
o+='vera_tab:\n'
for b,k in vt:o+=f'          db {b}\n          dw vera{k}\n'
o+='tattr:\n'+db(attr)+'pal_tab:\n'
for w in range(5):o+=db(palbytes(pal(WORLDPAL[w])))
o+='pal_title:\n'+db(palbytes(pal(TITLEPAL)))
o+='sine_tab:\n'+db([round(32*math.sin(i*math.pi/32))&255 for i in range(64)])
o+='shot_col: db '+','.join(str(PERM[IDX[c]]) for c in SHOTCOL)+'\n'
open('build/tables.asm','w').write(o)
g='; generated\n'
for i,a in enumerate(assets):
    if a[0]:g+=f'{a[0]:10}equ {i}\n'
g+=f'A_WORLD   equ {A_WORLD}\nBANK_TEXT equ 1\nBANK_ROOMS equ 2\nBANK_MUSIC equ 3\nBANK_SPR  equ 4\n'
for i,(n,_) in enumerate(T):g+=f'{n} equ {i}\n'
for i,n in enumerate(music.SONG_NAMES):g+=f'SONG_{n} equ {i+1}\n'
for n,c in(('COL_RED','R'),('COL_GOLD','G'),('COL_BROWN','H'),('COL_WHIP','h')):g+=f'{n} equ {PERM[IDX[c]]}\n'
g+='COL_BLACK equ 0\nCOL_BLACK0 equ 0\nT_STONEH equ 0\nT_STONE0 equ 1\nT_IDOLH equ 2\nT_BLANK equ 3\n'
g+=f'START_ROOM equ {rid["1B0"]}\nSTART_CELL equ {find("1B0","S")}\nHUB_ROOM equ {rid["1B2"]}\nHUB_CELL equ {9*16+6}\n'
open('build/gfx.inc','w').write(g)
json.dump(dict(names=names,rid=rid),open('build/rooms.json','w'))
print('banks used',total,'-> ROM',size*16,'KB; free',{b:f for b,f in free.items()})
r=subprocess.run(['sjasmplus','--nologo','--sym=build/xolotl.sym','--msg=err','src/main.asm'],capture_output=True,text=True)
print(r.stdout[-3000:],r.stderr[-5000:])
if r.returncode:sys.exit(1)
assert 'error' not in r.stdout+r.stderr
print('ROM size',os.path.getsize('build/xolotl.rom'))
