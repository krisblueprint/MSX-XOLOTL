"""Which platforms can be reached from the floor of each room, without leaving it?"""
import subprocess,os,sys;sys.path.insert(0,'tools')
import levels
for n,(bg,rows,_) in levels.R.items():
    if len(sys.argv)>1 and n not in sys.argv[1:]:continue
    m={'1':0,'2':1,'3':3,'4':7,'5':15}[n[0]]
    # every separate stretch of the lowest floor is a start
    starts=[]
    for y in range(9,5,-1):
        run=False
        for x in range(16):
            ok=rows[y][x] in '.tshvw*,P@k1oe$' and rows[y-1][x] not in '#CGxL|' and rows[y+1][x] in '#'
            if ok and not run:starts.append(y*16+x)
            run=ok
        if starts:break
    got=set()
    for s in starts:
        e=dict(os.environ,ONLY='1',SURF='1',STONES='0')
        try:o=subprocess.run(['build/solver',n,str(s),str(m)],env=e,capture_output=True,text=True,timeout=60).stdout
        except subprocess.TimeoutExpired:print(n,'timeout');continue
        for l in o.split('\n'):
            if l.startswith('SURF'):got|={tuple(map(int,p.split(','))) for p in l.split()[1:]}
    miss=[]
    for y in range(2,11):
        x=0
        while x<16:
            c=lambda q:rows[y][q] in '=#G' and rows[y-1][q] not in '#CGxL|=' and not(rows[y][q]=='#' and rows[y-2][q] in '#')
            if c(x):
                x0=x
                while x<16 and c(x):x+=1
                if not any((y,q) in got for q in range(x0,x)):miss.append(f'row {y} col {x0}-{x-1}')
            else:x+=1
    print(n,'mask',m,'OK' if not miss else 'NOT FROM FLOOR: '+'; '.join(miss),flush=True)
