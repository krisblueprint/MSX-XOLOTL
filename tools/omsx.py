import re,subprocess,os,glob
from PIL import Image
os.makedirs('shots',exist_ok=True)
SYM={m[0]:int(m[1],16) for m in re.findall(r'^([\w.]+): EQU 0x0*([0-9A-F]+)',open('build/xolotl.sym').read(),re.M)}
RUN='/tmp/run%d.tcl'%os.getpid()
def run(body,machine='C-BIOS_MSX2',grep=False,timeout=600):
    t='''set renderer SDLGL-PP
set speed 1000
set maxframeskip 0
set sound_driver null
set scale_factor 1
proc shot {n} { screenshot -raw '''+os.getcwd()+'''/shots/$n.png }
proc key {r m d} { keymatrixdown $r $m; after time $d "keymatrixup $r $m" }
proc pk {a v} { debug write memory $a $v }
proc rd {a} { debug read memory $a }
'''
    for k,v in SYM.items():
        if '.' not in k: t+=f'set S({k}) {v}\n'
    open(RUN,'w').write(t+body)
    r=subprocess.run(['xvfb-run','-a','openmsx','-machine',machine,'-cart','build/xolotl.rom','-script',RUN],capture_output=True,text=True,timeout=timeout)
    return '\n'.join(l for l in (r.stdout+r.stderr).split('\n') if l and 'Screen saved' not in l and 'sequencer' not in l and 'SRAM' not in l and 'ALSA' not in l)
def sheet(names,out='/tmp/c.png',cols=3,z=2):
    ims=[Image.open(f'shots/{n}.png').convert('RGB') for n in names];w,h=ims[0].size
    r=(len(ims)+cols-1)//cols;o=Image.new('RGB',(w*cols*z,h*r*z))
    for i,a in enumerate(ims):o.paste(a.resize((w*z,h*z),0),(i%cols*w*z,i//cols*h*z))
    o.save(out)
