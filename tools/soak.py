"""Random play with everything switched on, jumping from room to room. Reports hangs."""
import sys,json;sys.path.insert(0,'tools')
from omsx import *
import levels,random
J=json.load(open('build/rooms.json'));names=J['names']
def spots():
    o=[]
    for i,m in enumerate(names):
        r=levels.R[m][1]
        c=[(x,y) for y in range(2,10) for x in range(1,15) if r[y+1][x]=='#' and r[y][x] in '.*,tP' and r[y-1][x] in '.*,tP']
        o+=[(i,x*16,y*16-8) for x,y in c]
    return o
n=len(json.load(open('build/rooms.json'))['names']);seed=int(sys.argv[1]) if len(sys.argv)>1 else 1
random.seed(seed);SP=random.choices(spots(),k=200)
b=f'''set speed 4000
set SP {{{' '.join(f'{{{a} {b} {c}}}' for a,b,c in SP)}}}
set si 0
set rs {seed*7919}
set N {n}
set j 0
set c 0
set last 0
set same 0
set ticks 0
set deaths 0
set overs 0
set hz 0
set log {{}}
after time 8 {{key 8 1 0.2}}
foreach t {{12 14 16}} {{ after time $t {{key 8 1 0.2}} }}
proc ri {{n}} {{ global rs; set rs [expr ($rs*1103515245+12345)&0x7fffffff]; return [expr ($rs>>12)%$n] }}
proc bot {{}} {{ global S j c ticks N last SP si
  incr ticks; incr c; set last [machine_info time]
  if {{$c%12==0}} {{ set j [lindex {{8 4 24 20 16 40 36 56 52 32 2 10 6 1 0 64}} [ri 16]] }}
  if {{$c%900==0}} {{ pk $S(masks) 15; pk $S(p_mask) [ri 5]; pk $S(stones) [ri 16]; pk $S(lives) [expr 1+[ri 3]]; pk $S(life) [expr 1+[ri 10]]
     set q [lindex $SP [expr $si%200]]; incr si; pk $S(evarg) [lindex $q 0]; pk [expr $S(evarg)+1] [lindex $q 1]; pk [expr $S(evarg)+2] [lindex $q 2]; pk $S(p_state) 0; pk $S(gevent) 1 }}
  pk $S(joyraw) $j }}
proc watch {{}} {{ global last S log
  set t [machine_info time]
  if {{$t-$last>12}} {{ lappend log "GEEN INVOER om $t room [rd $S(room)] PC [format %04x [reg PC]] bank [rd $S(curbank)]"; set last $t }}
  key 8 1 0.15
  after time 3 watch }}
after time 20 {{ debug set_bp $S(read_input) {{}} {{bot}}; set last [machine_info time]; watch }}
debug set_bp $S(ev_dead) {{}} {{incr deaths}}
debug set_bp $S(ev_hazard) {{}} {{incr hz}}
debug set_bp $S(game_over_p) {{}} {{incr overs}}
after time 1200 {{ puts stderr "seed {seed}: $ticks ticks, $hz kuilen, $deaths keer dood, $overs game over; meldingen: $log"; exit }}
'''
print(run(b,timeout=115))
