"""Original music and sound effects, compiled to a small byte format."""
N={'c':0,'d':2,'e':4,'f':5,'g':7,'a':9,'b':11}
def comp(s,loop=True):
    out=[];o=4;l=4;t=6;cur=None;total=0;i=0
    s=s.replace('|',' ')
    def num(d):
        nonlocal i
        j=i
        while i<len(s) and s[i].isdigit():i+=1
        return int(s[j:i]) if i>j else d
    while i<len(s):
        c=s[i];i+=1
        if c in ' \n':continue
        if c in 'cdefgabr':
            n=N.get(c,0);rest=c=='r'
            while i<len(s) and s[i] in '+-':n+=1 if s[i]=='+' else -1;i+=1
            ln=num(l);d=16//ln*t
            if i<len(s) and s[i]=='.':i+=1;d=d*3//2
            while i<len(s) and s[i]=='&':
                i+=1;d+=16//num(l)*t
            v=0x60 if rest else (o-1)*12+n
            assert v==0x60 or 0<=v<96
            while d>0:
                q=min(d,63)
                if q!=cur:out.append(0x80+q);cur=q
                out.append(v);total+=q;d-=q
                if d and v!=0x60:pass
        elif c=='o':o=num(4)
        elif c=='>':o+=1
        elif c=='<':o-=1
        elif c=='l':l=num(4)
        elif c=='t':t=num(6)
        elif c=='v':out.append(0xC0+num(12))
        elif c=='@':out.append(0xD0+num(0))
        elif c=='n': # drum: noise pitch
            v=num(10);d=16//l*t
            if d!=cur:out.append(0x80+d);cur=d
            out.append(v);total+=d
        else:raise ValueError(c+' in '+s)
    comp.o=o
    return out,total
# instruments: 0 lead, 1 soft lead with vibrato, 2 bass, 3 pluck, 4 snare, 5 hat, 6 kick, 7 pad
INS=[(0,[15,15,14,13,12,12,11,11,10,10,9]),(1,[12,14,15,15,14,14,13,13,13,12,12,12,12,12,12,11]),(0,[15,15,14,13,12,11,10,9,8,7,6,5]),
     (0,[15,13,11,9,7,6,5,4,3,2,1,0]),(4,[15,13,11,8,6,4,2,0]),(4,[10,6,2,0]),(2,[15,15,13,11,8,5,2,0]),(1,[8,9,10,11,11,11,10,10,9,9,9,8])]
K='@6o2c';S='@4n8 ';H='@5n1 '
def drums(p,reps=1):
    m={'k':K+' ','s':S,'h':H,'.':'r '}
    return ('l16 '+''.join(m[c] for c in p))*reps
# ---- building blocks for longer pieces ----
QUAL={'':(0,4,7),'m':(0,3,7),'d':(0,3,6),'7':(0,4,7,10)}
def chord(c):
    r=N[c[0].lower()];c=c[1:]
    while c and c[0] in '+-':r+=1 if c[0]=='+' else -1;c=c[1:]
    return r%12,QUAL[c]
NAMES=['c','c+','d','d+','e','f','f+','g','g+','a','a+','b']
def tok(n):return f"o{n//12+1}{NAMES[n%12]}"
def bass(ch,style='oct',t=6,v=13,lo=12):
    """one bar per chord; lo = lowest note"""
    def half(c,k):
        r,q=chord(c);r+=lo
        while r<lo+4:r+=12
        f=r+q[2];x=r+12;third=r+q[1]
        if style=='oct':n=(r,r,x,r,r,x,r,f)
        elif style=='walk':n=(r,third,f,third,x,f,third,f)
        elif style=='pulse':n=(r,)*6+(f,f)
        elif style=='long':return 'l2 '+tok((r,f)[k])
        else:return 'l16 '+tok(r)+'8 '+tok(r)+' '+tok(x)+' '+tok(r)+'8 '+tok(r)+' '+tok(f)
        return 'l8 '+' '.join(map(tok,n[k*4:k*4+4]))
    o=f't{t} v{v} @2 '
    for c in ch.split():            # "Gm/A" = half a bar each
        a,b=(c.split('/')*2)[:2];o+=half(a,0)+' '+half(b,1)+' '
    return o
def arp(ch,t=6,v=10,lo=48,pat=(0,1,2,3,2,1,2,1)):
    """broken chords on the third channel, for parts without drums"""
    o=f't{t} v{v} @3 l16 '
    for c in ch.split():
        r,q=chord(c);n=[r+lo+z for z in q[:3]]+[r+lo+12]
        o+=' '.join(tok(n[k]) for k in pat*2)+' '
    return o
CHECK=[]
def lead(ch,mel,t=6,v=13,ins=0):
    """a melody of one bar per chord, separated by |"""
    CHECK.append((ch,mel));return f't{t} v{v} @{ins} l8 '+mel
def piece(*parts):
    """each part = (lead, bass, third channel)"""
    for n,x in enumerate(parts):
        l=[comp(y)[1] for y in x];assert len(set(l))==1,('part',n,l)
    song(*(' '.join(x[k] for x in parts) for k in range(3)))
SONGS=[]
def song(a,b,c):
    r=[]
    for x in(a,b,c):r.append(comp(x))
    assert len({x[1] for x in r})==1,('lengths',len(SONGS)+1,[x[1] for x in r])
    SONGS.append([x[0] for x in r])
# 1 title: slow, mysterious, E phrygian
song('t8 v13 @1 o4 l8 e4. f8 e4 d4 | e2 <b2 > | c4. d8 e4 g4 | f2 e2 | a4. b-8 a4 g4 | f4 e4 d4 f4 | e1 | r2 <b4 > d4 |',
     't8 v12 @2 o2 l8 e e b e e e b e | e e b e d d a d | c c g c c c g c | d d a d e e b e | <a a > e <a a a > e <a | b- b- > f <b- g g > d <g | > e e b e e e b e | e e b e e4 <b4 > |'.replace('| b- b-','| b- b-'),
     't8 v10 @3 o5 l16 '+'e<b>e<b>e<b>e<b>e<b>e<b>e<b>e<b> '*2+'e c e c e c e c e c e c e c e c f d f d f d f d e <b> e <b> e <b> e <b> '+'e c e c e c e c e c e c e c e c d <b-> d <b-> d <b-> d <b-> d <b> d <b> d <b> d <b> '+'e <b> e <b> e <b> e <b> e <b> e <b> e <b> e <b> '*2)
# 2 jungle: driving, D dorian
D1=drums('k.h.s.hkk.h.s.hh')
A=('t6 v13 @0 o4 l8 d16r16 d a g f16g16 f d4 | f16r16 f > c < b- a16b-16 a f4 | g a b- a g f e f | d2 r4 a16g16f16e16 | d16r16 d a g f16g16 f d4 | f16r16 f > c < b- a16b-16 a f4 | > d c < b- a g f e c+ | d2 r2 |',
     't6 v13 @2 o2 l8 d d > d < d d > d < d c | <b- b- > b- <b- b- > b- <b- > c | <g g > g <g > c c > c < c | d d > d < d d c <b- a > | d d > d < d d > d < d c | <b- b- > b- <b- b- > b- <b- > c | <g g > g <g a a > a <a > | d d > d < d d4 r4 |',
     't6 v12 '+D1*7+drums('k.h.s.hkssskssss'))
# the theme, a variation, a bright second tune, a quiet part with harp, a build-up
JA='Dm B- Gm Dm Dm B- Gm Dm'
A1=(A[0],A[1],A[2])
A2=(lead(JA,'o4 d a > d < a g16 f16 g a4 | o5 f d < b- > c d c16 < b-16 a4 | o4 g b- > d < b- > c < a g e | f e d e f g a4 |'
     'o4 d a > d e f e d < a | o5 d c < b- a b- > d f4 | d < b- g b- > c+ < a e g | f e d2 r4'),
    bass('Dm B- Gm/C Dm Dm B- Gm/A Dm','walk'),'t6 v12 '+drums('k..hs..hk.khs..h')*7+drums('k.h.s.ssk.s.ssss'))
JB='F C Dm Am B- F Gm A'
B=(lead(JB,'o4 a4. > c8 f4 e d | e4 c4 < g4 > c4 | d4. e8 f4 d4 | e2. c d | d4. c8 < b-4 > d4 | c4 < a4 f4 a4 | g a b- > c d4 < b-4 | a2 > c+4 e4',ins=1),
   bass(JB,'gallop'),'t6 v12 '+drums('k.hhs.h.k.k.s.hh')*7+drums('k.hhs.hhk.sss.ss'))
JC='Gm Dm B- F Gm Dm Ed A'
C=(lead(JC,'o4 b-2. a g | a2 f2 | o5 d2 c4 < b-4 | o5 c2. r4 | o4 b-4. > c8 d4 < b-4 | a4 f4 d2 | e4 g4 b-4 > d4 | c+2 < a2',ins=1,v=12),
   bass(JC,'long',v=12),arp(JC))
JD='Dm Dm Gm Gm B- C A A'
D=(lead(JD,'l16 o4 d f a f d f a f > d8 < a8 f8 a8 | d f a f d f a f > e8 < a8 f8 a8 | g b- > d < b- g b- > d < b- > g8 d8 < b-8 > d8 | < g b- > d < b- g b- > d < b- > a8 d8 < b-8 > d8 |'
     'l8 o5 d < b- f b- > f4 d4 | e c < g > c g4 e4 | a4. g8 f4 e4 | e c+ < a g e g a > c+'),
   bass(JD,'pulse'),'t6 v12 '+drums('k...k...k...k...')*2+drums('k.h.k.h.k.h.k.h.')*2+drums('k.hhs.hhk.hhs.hh')*2+drums('kshskshskshsksss')+drums('ssssssssssssssss'))
A3=(A[0].replace('@0','@1'),bass('Dm B- Gm/C Dm Dm B- Gm/A Dm','gallop'),'t6 v12 '+drums('k.h.s.hkk.hks.hh')*7+drums('k.h.s.hkssskssss'))
B2=(B[0].replace('@1','@0',1),bass(JB,'walk'),B[2])
piece(A1,A2,B,A3,C,D,B2,A2)
# 3 serpent: snake charmer, E harmonic
D2=drums('k..hk.s.k..hk.sh')
A=('t7 v13 @1 o4 l8 e4 f8 g+8 a4 g+8 f8 | e8 f16 e16 d8 e8 e2 | a4 b8 > c8 < b4 a8 g+8 | a8 g+8 f8 g+8 e2 | e4 f8 g+8 a4 b8 > c8 | d8 c16 <b16 a8 b8 > c4 < b4 | a8 g+8 f8 e8 f8 g+8 f8 d+8 | e2. r4 |',
     't7 v13 @2 o2 l8 e r e b e r b e | e r e b e r b e | <a r a > e <a r > e <a | a r a > e e r b e | e r e b e r b e | f r f > c < a r > e < a | f r f > c < f r <b b > | e r e b e4 r4 |',
     't7 v11 '+D2*8)
SB='Am Am Dm Dm F G E E';SC='E F E F Am F E E'
B=(lead(SB,'o4 a b > c d e4 c4 | e d c < b a2 | o5 d4 f4 e d c < b | o5 d2. r4 | f4. e8 d c < a4 | b4. > c8 d4 < g4 | g+ b > d f e4 d c | o4 b2 g+4 e4',t=7),
   bass(SB,'oct',7),'t7 v11 '+drums('k.h.s..hk.hhs..h')*7+drums('k.h.s..hs.s.ssss'))
C=(lead(SC,'o5 e2 d c < b4 | o5 c4 < a4 f2 | g+4 b4 > d4 < b4 | a2 > c2 | e4. d8 c4 < b4 | a4 > c4 < f4 a4 | g+ f g+ a b a g+ f | e2. r4',t=7,v=12,ins=1),
   bass(SC,'long',7,12),arp(SC,7))
piece(A,B,(A[0].replace('@1','@0'),bass('E E Am Am/E E F/Am F/B E','walk',7),A[2]),C,B)
# 4 sky: hopeful, G mixolydian waltz-like in 4
D3=drums('k.hhs.h.k.hks.hh')
A=('t6 v13 @0 o4 l8 g4. b8 > d4 c < b | a4. b8 > c4 < b a | g4. b8 > d4 e d | c < b a b g4 r4 | > e4. d8 c4 < b > c | d4. c8 <b4 a b | > c < b a g a4 f+4 | g2 r4 d4 |',
     't6 v12 @2 o2 l8 g g > d < g g g > d < g | f f > c < f f f > c < f | e e b e e e b e | <a a > e <a > d d a d | c c g c c c g c | <b b > f+ <b e e > e <e > | <a a > e <a > d d a d | <g g > d <g g4 r4 |'.replace('<b b > f+ <b e e > e <e >','<b b > f+ <b > e e b e'),
     't6 v11 '+D3*8)
YB='Em Bm C G Am Em D D';YC='C G Am Em F C D D'
B=(lead(YB,'o5 e4 < b4 g4 b4 | o5 d4. e8 f+4 d4 | e4 g4 e4 c4 | d2. < b4 | o5 c4. d8 e4 c4 | < b4 > e4 < b4 g4 | a b > c d e f+ g e | d2. r4',ins=1),
   bass(YB,'walk'),'t6 v11 '+drums('k..hs.h.k.khs..h')*7+drums('k..hs.h.s.s.ssss'))
C=(lead(YC,'o5 g2 e4 c4 | d2 < b2 | o5 c4 e4 a4 e4 | g2. r4 | f4. e8 c4 < a4 | o5 e4 c4 g4 e4 | d4 f+4 a4 f+4 | d2 < a4 b > c',v=12,ins=1),
   bass(YC,'long',6,12),arp(YC))
piece(A,B,(A[0].replace('@0','@1'),A[1],A[2]),C,B,(A[0],bass('G F Em Am/D C Bm/Em Am/D G','gallop'),A[2]))
# 5 death: slow, chromatic, C minor
D4=drums('k.......s...k...')
A=('t9 v13 @7 o4 l8 c4 e-4 d4 <b4 > | c2 <g2 > | e-4 g4 g-4 e-4 | d2. r4 | f4 a-4 g4 e-4 | d4 f4 e-4 c4 | <b4 > d4 a-4 g4 | c2. r4 |',
     't9 v12 @2 o2 l4 c g < g b > | c g e- c | c g < a > e- | < g b > d < g > | f > c < c g | < b- > f c g | < g b > d < g > | c g c r |',
     't9 v11 '+D4*8)
XB='Fm Cm A- G Fm B- E- G';XC='Cm Cm Fm Fm D- D- G G'
B=(lead(XB,'o4 a-4. g8 f4 a-4 | g2 e-2 | o5 c4. < b-8 a-4 > c4 | < b2. r4 | o5 c4 < a-4 f4 a-4 | b-4. a-8 f4 d4 | g2 b-2 | b4 g4 d4 f4',t=9,ins=1),
   bass(XB,'pulse',9,12),'t9 v11 '+drums('k...h...s...h.h.')*8)
C=(lead(XC,'o5 c2. < b > c | e-4 d4 c2 | < a-2. g a- | > c4 < b-4 a-2 | o5 d-4. c8 < a-4 f4 | a-4 > d-4 f4 d-4 | d4 < b4 g4 b4 | g2. r4',t=9,ins=7),
   bass(XC,'long',9,12),arp(XC,9,9))
piece(A,B,C,(A[0].replace('@7','@1'),A[1],A[2]))
# 6 sanctum: heroic, A minor
D5=drums('k.hks.h.kkhks.sh')
A=('t6 v13 @0 o4 l8 a4 e a b > c < b a | g4 d g a b a g | f4 c f g a g f | e4 g+ b > e4 d < b | > c4 < a > c d e d c | < b4 g b > c d c < b | a > c < b a g+ a b g+ | a2 r2 |',
     't6 v13 @2 o1 l8 a a > a <a a a > a <a | g g > g <g g g > g <g | f f > f <f f f > f <f | > e e > e <e e e g+ b <| a a > a <a a a > a <a | g g > g <g g g > g <g | f f > f <f > e e > e <e | <a a > a <a a4 r4 |',
     't6 v12 '+D5*8)
ZB='F G Am Am F G C E';ZC='Dm Am Dm Am F C E E'
B=(lead(ZB,'o5 c4 < a > c f4 e d | d4 < b > d g4 f e | e4. d8 c4 < b4 | a2 > c4 e4 | f4. e8 d4 c4 | d4. e8 f4 d4 | e4 g4 e4 c4 | < b4 > d4 e4 < g+4',ins=1),
   bass(ZB,'gallop'),'t6 v12 '+drums('k.hks.hkk.hks.hh')*7+drums('k.hks.hkssskssss'))
C=(lead(ZC,'o5 d2 f4 d4 | c2 e4 c4 | d4. e8 f4 a4 | e2. r4 | c4 < a4 f4 a4 | o5 g4 e4 c4 e4 | d4 < b4 g+4 b4 | o5 e2 < b2',v=12,ins=1),
   bass(ZC,'long',6,12),arp(ZC))
piece(A,B,(A[0].replace('@0','@1'),bass('Am G F E Am G F/E Am','walk'),A[2]),C,B)
# 7 boss: fast, tritones
D6=drums('kkhkskhkkkhksshs')
A=('t5 v14 @0 o4 l16 e e r e g e b- a g e r e g f+ f e | e e r e g e b- a > c < b b- a g f+ f d+ | g g r g b- g > d- c < b- g r g b- a a- g | a a- g f+ f e d+ d c+ d d+ e f f+ g d+ |',
     't5 v13 @2 o2 l8 e e e e b- b- a a | e e e e g g f d+ | g g g g > d- d- c c < | a a g+ g+ f+ f+ d+ d+ |',
     't5 v13 '+D6*4)
B=('t5 v14 @0 l16 o5 e r e r d+ r d r c+ r d r d+ r e r | f r f r e r d+ r d r d+ r e r f r | g8 e8 < b-8 > e8 g8 f+8 f8 e8 | d+ e f+ d+ < b > d+ f+ a- a- f+ d+ < b > d+ < b a f+ |',
   bass('Em F Em B','pulse',5),'t5 v13 '+drums('k.hkk.hkk.hks.ss')*4)
C=('t5 v14 @1 l4 o5 e2 b- a | g2. f+ | f2 b b- | a g+ f+ d+ |',bass('Em Em F B','gallop',5),A[2])
piece(A,A,B,C,A,B)
# 8 fanfare
song('t6 v14 @0 o4 l16 g r g g > c4 e4 g8 e8 g2 r1 r1 r1','t6 v12 @0 o4 l16 e r e e g4 > c4 e8 c8 e2 r1 r1 r1','t6 v12 @2 o3 l16 c r c c c4 c4 c8 c8 c2 r1 r1 r1')
# 9 game over
song('t9 v13 @1 o4 l4 e d c < b | a2. r4 | f e d c | <b2. > r4 r1 r1','t9 v11 @7 o3 l4 a g f e | c2. r4 | d c <b a | g+2. > r4 r1 r1','t9 v12 @2 o2 l2 a f | c1 | d d | e1 r1 r1')
# 10 ending
song('t7 v13 @1 o4 l8 c4 e g > c4 < b a | g2 e2 | f4 a > c d4 c < a | b2 g2 | > e4 d c < a4 b > c | d4 < g b > d4 c < b | > c4 < g e c4 e g | > c2 < r2 |',
     't7 v12 @2 o2 l8 c c g c c c g c | e e b e <a a > e <a > | f f > c < f d d a d | g g > d < g g f e d | c c g c <a a > e <a | > g g > d < g g g > d < g | c c g c c c g c | c c g c c4 r4 |',
     't7 v10 @3 o4 l16 '+'c e g e '*4+'<b> e g e <b> e g e <a> c e c <a> c e c '+'<a> c f c <a> c f c <a> d f d <a> d f d '+'<b> d g d '*4+'c e g e c e g e <a> c e c <a> c e c '+'<b> d g d '*4+'c e g e '*8)
# a melody should mostly rest on notes of its chord
SONG_NAMES=['TITLE','W1','W2','W3','W4','W5','BOSS','FAN','OVER','END']
# ---- effects: list of (vol,period or None,noise or None)
def sw(p0,p1,n,v0,v1,noise=None):
    return [(round(v0+(v1-v0)*i/max(1,n-1)),None if p0 is None else round(p0+(p1-p0)*i/max(1,n-1)),noise) for i in range(n)]
SFX=[sw(420,180,10,11,7),sw(None,0,3,12,9,4)+sw(None,0,5,10,2,12),sw(300,700,5,14,8,10)+sw(700,900,4,8,2),
     sw(200,900,16,14,6),sw(214,214,4,13,11)+sw(170,170,4,13,11)+sw(143,143,4,13,11)+sw(107,107,8,13,4),
     sw(600,500,6,12,10,20)+sw(300,240,8,12,8)+sw(200,190,8,11,2),sw(900,850,6,12,10,24)+sw(700,1100,10,12,3,28),
     sw(None,0,14,15,3,18),sw(500,1200,8,15,10,6)+sw(1200,1500,6,10,3),sw(None,0,8,15,12,24)+sw(None,0,18,12,1,31),
     sw(180,180,3,12,9),sw(400,200,5,11,10)+sw(300,150,5,11,10)+sw(200,100,6,10,3),sw(1100,1600,8,13,4,22),sw(250,420,8,10,3)]
def encode_sfx(e):
    out=[]
    for v,p,n in e:
        f=(0x20 if p is not None else 0)|(0x40 if n is not None else 0)
        p=p or 0;out+=[f|max(0,min(15,v)),p&255,p>>8,n or 0]
    return out+[0x80]
