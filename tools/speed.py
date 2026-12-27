"""Does the game keep 60 logic ticks per second? (also on 50 Hz machines)"""
import sys,json;sys.path.insert(0,'tools')
from omsx import *
J=json.load(open('build/rooms.json'))
m=sys.argv[1] if len(sys.argv)>1 else 'C-BIOS_MSX2'
b='''
set ticks 0
debug set_bp $S(game_logic) {} {incr ticks}
after time 8 {key 8 1 0.2}
foreach t {12 14 16} { after time $t {key 8 1 0.2} }
'''
t=20
for n in ['1B0','1B1','2B1','2C1','3B1','4B2','1Z','2Z','3Z','4Z','5Z']:
    b+=f'after time {t} {{pk $S(cheat) 1; pk $S(evarg) {J["rid"][n]}; pk [expr $S(evarg)+1] 16; pk [expr $S(evarg)+2] 136; pk $S(gevent) 1; keymatrixup 8 128}}\n'
    b+=f'after time {t+2.5} {{set ticks 0; keymatrixdown 8 128}}\nafter time {t+4.5} {{puts stderr "{n}: [expr $ticks/2.0] ticks/s"}}\n'
    t+=5
b+=f'after time {t} exit\n'
print(m);print(run(b,m))
