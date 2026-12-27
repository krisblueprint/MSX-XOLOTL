"""Screenshot of every room (enemies on, Vera invulnerable)."""
import sys,json;sys.path.insert(0,'tools')
from omsx import *
J=json.load(open('build/rooms.json'));names=J['names']
import levels
sel=sys.argv[1:] or names
b='''
after time 8 {key 8 1 0.2}
foreach t {12 14 16} { after time $t {key 8 1 0.2} }
'''
t=20
for n in sel:
    i=J['rid'][n];rows=levels.R[n][1]
    # some open floor cell to stand in
    pos=None
    for y in range(9,0,-1):
        for x in range(1,15):
            if rows[y][x]=='.' and rows[y-1][x] in '.*t' and y<10 and rows[y+1][x] in '#=':pos=pos or (x,y)
    x,y=pos
    b+=f'after time {t} {{pk $S(cheat) 1; pk $S(life) 10; pk $S(evarg) {i}; pk [expr $S(evarg)+1] {x*16}; pk [expr $S(evarg)+2] {y*16-8}; pk $S(p_state) 0; pk $S(p_mask) 0; pk $S(gevent) 1}}\n'
    t+=2.9;b+=f'after time {t} {{shot r{n}}}\n';t+=.1
b+=f'after time {t} {{exit}}\n'
print(run(b))
if __name__=='__main__':
    ns=['r'+n for n in sel]
    for k in range(0,len(ns),12):
        sheet(ns[k:k+12],f'/tmp/tour{k//12}.png',4,1)
