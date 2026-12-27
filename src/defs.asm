; ============================================================
;  THE MASK OF XOLOTL - constants and RAM map
; ============================================================
; ASCII8 mapper. The game thinks in 16 KB banks at 8000h: bank n is
; 8 KB page 2n at 8000h and 2n+1 at A000h
MAP_6000  equ 6800h
MAP_8000  equ 7000h
MAP_A000  equ 7800h
CHGMOD    equ 005Fh
RSLREG    equ 0138h
ENASLT    equ 0024h
EXPTBL    equ 0FCC1h
HTIMI     equ 0FD9Fh
CLIKSW    equ 0F3DBh
RG9SAV    equ 0FFE8h
RG8SAV    equ 0FFE7h

; joystick bits
J_UP      equ 0
J_DOWN    equ 1
J_LEFT    equ 2
J_RIGHT   equ 3
J_JUMP    equ 4
J_WHIP    equ 5
J_MASK    equ 6
J_PAUSE   equ 7

; physics (8.8 fixed point, per 1/60 s)
WALK      equ 0180h
CRAWLSPD  equ 0100h
JUMPV     equ -0460h
GRAV      equ 0040h
MAXFALL   equ 0400h
GLIDEV    equ 0080h
PLAYY     equ 36             ; top of playfield on screen

; tile classes (bit 4 = solid)
C_EMPTY   equ 0
C_ONEWAY  equ 1
C_LADDER  equ 2
C_SPIKE   equ 3
C_WATER   equ 4
C_DRAFT   equ 5
C_DOOR    equ 6
C_BDOOR   equ 7
C_TABLET  equ 8
C_PLATE   equ 9
C_LEVER   equ 10
C_SOLID   equ 16
C_CLAW    equ 17
C_GHOST   equ 18
C_CRACK   equ 19
C_GATE    equ 20
C_KDOOR   equ 21
C_BLOCK   equ 22
C_STATUE  equ 23

; tiles used from code
T_LADDER  equ 16
T_WATER   equ 18
T_WATER2  equ 53
T_CRACK   equ 23
T_GATE    equ 24
T_KDOOR   equ 25
T_LEVER0  equ 27
T_LEVER1  equ 28
T_PLATE0  equ 29
T_PLATE1  equ 30
T_BLOCK   equ 31
T_GATEI   equ 43             ; inverse gate (starts open)
T_TORCH   equ 44
T_TORCH2  equ 54
T_KEY     equ 96
T_HEART   equ 97
T_STONE   equ 106

; game events
EV_ROOM   equ 1
EV_DEAD   equ 2
EV_DOOR   equ 3
EV_TEXT   equ 4
EV_HAZARD equ 5
EV_WIN    equ 6
EV_STONE  equ 7
EV_MASK   equ 8
EV_RETRY  equ 9

; sound effects
S_JUMP    equ 1
S_WHIP    equ 2
S_HIT     equ 3
S_HURT    equ 4
S_PICK    equ 5
S_DOOR    equ 6
S_GATE    equ 7
S_BREAK   equ 8
S_BHIT    equ 9
S_BOOM    equ 10
S_MENU    equ 11
S_SWAP    equ 12
S_PUSH    equ 13
S_SHOOT   equ 14

NENEMY    equ 5
NSHOT     equ 4
ESZ       equ 16
SSZ       equ 12

MAP       equ 0C000h         ; class per cell, index = row*16+col
TMAP      equ 0C100h         ; tile per cell
VQ        equ 0C200h         ; VDP command ring, 32*16 bytes
SATBUF    equ 0C400h
ZBUF      equ 0D000h         ; 4 KB unpack buffer

          MACRO VREG reg,val
          ld a,val
          out (99h),a
          ld a,reg|80h
          out (99h),a
          ENDM

          STRUCT CMDS
sx        dw 0
sy        dw 0
dx        dw 0
dy        dw 0
nx        dw 0
ny        dw 0
clr       db 0
arg       db 0
op        db 0
          ENDS

          MACRO RV name, size
name      equ RAMP
RAMP      = RAMP + size
          ENDM

RAMP      = 0C480h
          RV curbank,1
          RV vblcnt,1
          RV hz50,1
          RV hzcnt,1
          RV vq_head,1
          RV vq_tail,1
          RV vq_n,1
          RV CMD,16
          RV joyraw,1
          RV keyraw,1
          RV joy,1
          RV joyp,1
          RV joyold,1
          RV keyp,1
          RV keyold,1
          RV satset,1
          RV seed,2
          RV palram,32
          RV sprflag,1
          RV tick50,1
          RV h_life,1
          RV h_foe,1
          RV h_stat,8
          RV pr_x,1
          RV pr_y,1
          RV pr_c,1
          RV tmp1,1
          RV tmp2,1
          RV tmp3,1
          RV tmp4,1
          RV curworld,1
          RV curbg,1
          RV curboss,1
          RV pwbuf,8
          RV la_chunk,1
          RV la_n,1
          RV la_hi,1
          RV la_addr,2
; ---- sound ----
          RV snd_ch,48
          RV snd_t,1
          RV snd_on,1
          RV snd_song,1
          RV sfx_ptr,2
          RV sfx_on,1
          RV psg,14
; ---- game state: everything a savestate for the solver needs ----
GSTART    equ RAMP
          RV room,1
          RV gevent,1
          RV evarg,4
          RV r_world,1
          RV r_bg,1
          RV r_exits,4        ; N S W E
          RV px,2
          RV py,2
          RV p_vy,2
          RV p_dir,1
          RV p_state,1        ; 0 normal 1 ladder 2 claw 3 crouch/crawl
          RV p_ground,1
          RV p_coy,1
          RV p_cut,1
          RV p_inv,1
          RV p_lock,1
          RV p_grace,1
          RV p_atk,1
          RV p_force,1
          RV p_fdir,1
          RV p_mask,1
          RV p_anim,1
          RV p_push,1
          RV oldfeet,1
          RV hitcls,1
          RV hitcell,1
          RV safe_x,1
          RV safe_y,1
          RV ent_x,1
          RV ent_y,1
          RV ent_st,1
          RV ent_mask,1
          RV life,1
          RV maxlife,1
          RV lives,1
          RV keys,1
          RV masks,1          ; bit0..3
          RV stones,1         ; bit0..4
          RV gems,1           ; bit0..4
          RV idols,1          ; bit0..4
          RV score,3          ; BCD, high first
          RV nextlife,1
          RV tick,1
          RV lever,1
          RV gatest,1
          RV gatewant,1
          RV gatebit,1
          RV nplate,1
          RV plates,4
          RV mv_on,1          ; pushed block mover
          RV mv_from,1
          RV mv_to,1
          RV mv_pos,1
          RV mv_dir,1         ; 0 right 1 left 2 down
          RV rflags,64
          RV items,8*4        ; tile,cell,bit,timer
          RV doors,4*4        ; cell,room,dcell,kind
          RV ndoor,1
          RV tablet,1
          RV anims,12*2       ; cell,kind
          RV nanim,1
          RV animpos,1
          RV turrets,4*3      ; cell,dir,timer
          RV nturret,1
          RV noenemy,1        ; test switch: enemies off
          RV enemies,NENEMY*ESZ
          RV shots,NSHOT*SSZ
          RV b_on,1
          RV b_kind,1
          RV b_hp,1
          RV b_x,1
          RV b_y,1
          RV b_ox,1
          RV b_oy,1
          RV b_vx,1
          RV b_vy,1
          RV b_t,1
          RV b_step,1
          RV b_inv,1
          RV b_frame,1
          RV b_ph,1
          RV b_dead,1
          RV wh_x,1
          RV wh_y,1
GEND      equ RAMP
          RV sh_frame,1       ; uploaded player frame
          RV sh_var,1
          RV cheat,1
          ASSERT RAMP < 0D000h
