"""Can Vera always leave a room again, from every place where she can come in?"""
import subprocess,os,sys,concurrent.futures as cf;sys.path.insert(0,'tools')
import levels
G=levels.R;S='#CGx|LB><'
def nb(n,dx,dy):
    m=f'{n[0]}{chr(ord(n[1])+dy)}{int(n[2])+dx}' if n[1]!='Z' else '';return m if m in G else None
jobs=[]
for n,(b,r,_) in G.items():
    if n[1]=='Z':continue
    st=set()
    for dx,x in((-1,0),(1,15)):
        if nb(n,dx,0):
            for y in range(1,10):
                if r[y][x] not in S and r[y+1][x] in '#=G':st.add(y*16+x)
    for y in range(10):
        for x in range(16):
            if r[y][x] in '12345':st.add(y*16+x)
    if nb(n,0,-1):
        for x in range(16):
            if r[0][x] in 'Hu.' and G[nb(n,0,-1)][1][10][x] in 'Hu.':
                y=0
                while y<9 and r[y+1][x] not in '#=':y+=1
                if r[y+1][x] in '#=':st.add(y*16+x)
    if nb(n,0,1):
        for x in range(1,15):
            if r[10][x]=='H':st.add(9*16+x)
    base={'1':0,'2':1,'3':3,'4':7,'5':15}[n[0]]
    for c in st:
        for m in sorted({base,15}):jobs.append((n,c,m))
def go(j):
    n,c,m=j
    try:o=subprocess.run(['build/solver',n,str(c),str(m)],env=dict(os.environ,ONLY='1',LEAVE='1',STONES='15'),capture_output=True,text=True,timeout=100).stdout
    except subprocess.TimeoutExpired:o='timeout'
    return j,('LEFT' in o),o[-60:]
bad=0
with cf.ThreadPoolExecutor(2) as ex:
    for j,ok,o in ex.map(go,jobs):
        if not ok:bad+=1;print('TRAP? room %s cell row %d col %d masks %d'%(j[0],j[1]>>4,j[1]&15,j[2]),o.strip()[-40:].replace('\n',' '),flush=True)
print(len(jobs),'entries checked,',bad,'without a way out')
