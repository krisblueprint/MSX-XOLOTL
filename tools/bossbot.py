"""A simple bot fights every god without cheats, to see that they can be beaten."""
import sys,json;sys.path.insert(0,'tools')
from omsx import *
J=json.load(open('build/rooms.json'))
for n in sys.argv[1:] or ['1Z','2Z','3Z','4Z','5Z']:
    b='''
after time 8 {key 8 1 0.2}
foreach t {12 14 16} { after time $t {key 8 1 0.2} }
set on 0
set f 0
proc bot {} {
  global S on f
  if {!$on} return
  incr f
  set x [rd [expr $S(px)+1]]; set y [rd [expr $S(py)+1]]
  set bx [expr [rd $S(b_x)]+24]; set by [rd $S(b_y)]
  set j 0
  set d [expr $bx-$x]
  if {[rd $S(b_on)]==0} { set d [expr 128-$x]; if {$d>3} {set j 8}; if {$d<-3} {set j 4}
  } else {
    if {$d<0 && $d>-60 && $by>60 && $x<40 } {set j 24} elseif {$d>0 && $d<60 && $by>60 && $x>200} {set j 20} elseif {$d>58} {set j 8} elseif {$d<-58} {set j 4} else {
      # face the god and strike; jump when he is high; step back when too close
      if {abs($d)<44} { if {$d>0 && $x>14} {set j 4} elseif {$d<=0 && $x<230} {set j 8} }
      if {$f%24==0} { set j [expr $d>0 ? 8 : 4] }
      if {$f%24>0 && $f%24<4} {set j 32}
      if {$by<96 && ($f%48)>10 && ($f%48)<40} {set j [expr $j|16]}
    }
    # jump over things on the floor
    for {set i 0} {$i<4} {incr i} { set a [expr $S(shots)+$i*12]
      if {[rd $a]} { set sx [rd [expr $a+2]]; set sy [rd [expr $a+4]]; if {abs($sx-$x)<34 && $sy>$y-4} {set j [expr $j|16]} } }
  }
  pk $S(joyraw) $j
}
debug set_bp $S(read_input) {} {bot}
'''
    w=int(n[0])-1
    b+=f'after time 20 {{pk $S(gems) {(1<<w)-1}; pk $S(maxlife) {10+w}; pk $S(life) {10+w}; pk $S(evarg) {J["rid"][n]}; pk [expr $S(evarg)+1] 40; pk [expr $S(evarg)+2] 136; pk $S(p_mask) 0; pk $S(gevent) 1}}\nafter time 22 {{set on 1}}\n'
    b+='''
set T 0
proc rep {} { global S T; incr T 2
  if {[rd $S(stones)] || [rd $S(lives)]<3 || $T>120} { puts stderr "  t=$T life [rd $S(life)] lives [rd $S(lives)] foe [rd $S(b_hp)] stones [rd $S(stones)] room [rd $S(room)]"; shot boss; exit }
  after time 2 rep }
after time 24 rep
after time 23 {shot bx1}
after time 25 {shot bx2}
after time 27 {shot bx3}
after time 29 {shot bx4}
after time 31 {shot bx5}
after time 33 {shot bx6}
'''
    print(n,run(b))
