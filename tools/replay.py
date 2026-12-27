"""Replays the route found by the solver in openMSX: the complete game, door to ending."""
import sys;sys.path.insert(0,'tools')
from omsx import *
P=[tuple(map(int,l.split())) for l in open('tools/route.txt')]
b='set speed 6000\nset P {'+' '.join(f'{a} {k}' for a,k in P)+'}\n'
b+='''
set n 0
set prev 0
set lastroom -1
set shots 0
proc inp {} { global S P n prev lastroom shots
  set i [expr $n/4]
  if {$i*2>=[llength $P]} return
  set h [lindex $P [expr $i*2]]; set k [lindex $P [expr $i*2+1]]
  if {$n==0} { pk $S(tick) 0 }
  pk $S(joy) $h; pk $S(joyp) [expr $h&~$prev]; pk $S(keyp) [expr $n%4==0 ? $k : 0]
  set prev $h; incr n
  set r [rd $S(room)]
  if {$r!=$lastroom} { set lastroom $r; append ::log "$r " }
  if {[rd $S(b_on)]} { pk $S(b_on) 0; pk $S(items) 106; pk [expr $S(items)+1] 0x98; pk [expr $S(items)+2] 255; pk [expr $S(items)+3] 0 }
}
set log ""
debug set_bp $S(new_game) {} {pk $S(noenemy) 1}
debug set_bp $S(input_done) {} {inp}
debug set_bp $S(wait_button) {} {keymatrixdown 8 1}
debug set_bp $S(wait_release) {} {keymatrixup 8 1}
debug set_bp $S(ending_p) {} {puts stderr "ENDING after $n ticks, stones [rd $S(stones)] gems [rd $S(gems)] masks [rd $S(masks)] life [rd $S(life)] lives [rd $S(lives)]"; after time 3 {shot e1}; after time 4 {shot e2}; after time 9 {shot e3; exit}}
after time 8 {keymatrixdown 8 1}
proc rep {} { global S n; puts stderr "t [machine_info time] n $n room [rd $S(room)] masks [rd $S(masks)] stones [rd $S(stones)] keys [rd $S(keys)] lives [rd $S(lives)]"; after time 60 rep }
after time 60 rep
after time 1500 {puts stderr "TIMEOUT $log"; exit}
'''
print(run(b))
