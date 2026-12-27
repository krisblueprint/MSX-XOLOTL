"""Jumps the spike pit of the second screen at many moments: is it always fair?"""
import sys,json;sys.path.insert(0,'tools')
from omsx import *
J=json.load(open('build/rooms.json'))
b='''after time 8 {key 8 1 0.2}
foreach t {12 14 16} { after time $t {key 8 1 0.2} }
set on 0
proc bot {} { global S on; if {!$on} {pk $S(joyraw) 0; return}
 set x [rd [expr $S(px)+1]]; set j 8
 if {$x>=66 && $x<130} {set j 24}
 if {$x>=130} {set j 0}
 pk $S(joyraw) $j }
debug set_bp $S(read_input) {} {bot}
'''
t=20
for i in range(16):
    b+=f'after time {t} {{set on 0; pk $S(life) 10; pk $S(p_inv) 0; pk $S(evarg) {J["rid"]["1B1"]}; pk [expr $S(evarg)+1] 30; pk [expr $S(evarg)+2] 136; pk $S(gevent) 1}}\n'
    b+=f'after time {t+1.5+i*.37:.2f} {{set on 1}}\nafter time {t+3.6+i*.37:.2f} {{puts stderr "wait {i*.37:.1f}s: x [rd [expr $S(px)+1]] life [rd $S(life)] skeleton x [rd [expr $S(enemies)+18]] / [rd [expr $S(enemies)+2]]"}}\n'
    t+=4+i*.37
print(run(b+f'after time {t} exit\n'))
