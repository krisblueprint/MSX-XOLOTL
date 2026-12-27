; ============================================================
;  Bosses: a 64x48 bitmap head, composed off-screen with the
;  VDP command engine
; ============================================================
BW        equ 64
BH        equ 48
boss_init:
          ld a,1
          ld (b_on),a
          ld a,(r_world)
          ld (b_kind),a
          ld l,a
          ld h,0
          ld d,h
          ld e,l
          add hl,hl
          add hl,de
          ld de,.t
          add hl,de
          ld a,(hl)
          ld (b_hp),a
          inc hl
          ld a,(hl)
          ld (b_x),a
          ld (b_ox),a
          inc hl
          ld a,(hl)
          ld (b_y),a
          ld (b_oy),a
          ld a,3
          ld (b_vx),a
          ret
.t:       db 10,150,60
          db 12,176,60
          db 14,150,30
          db 14,96,20
          db 16,96,20

boss_update:
          ld a,(b_on)
          or a
          ret z
          ld a,(b_dead)
          or a
          jp nz,boss_dying
          call boss_touch
          ; one step every 4 ticks and only when the VDP has caught up
          ld hl,b_step
          inc (hl)
          ld a,(hl)
          cp 4
          ret c
          ld a,(vq_n)
          or a
          ret nz
          ld (hl),0
          ld a,(b_x)
          ld (b_ox),a
          ld a,(b_y)
          ld (b_oy),a
          ld hl,b_t
          inc (hl)
          ld a,(b_inv)
          or a
          jr z,.i
          dec a
          ld (b_inv),a
.i:       xor a
          ld (b_frame),a
          ld a,(b_kind)
          or a
          jr z,.b1
          dec a
          jp z,b2_ai
          dec a
          jp z,b3_ai
          dec a
          jp z,b4_ai
          ; Xolotl: changes tactics with his strength
          ld a,(b_hp)
          cp 11
          jp nc,b4_ai
          cp 6
          jp nc,b2_ai
.b1:
; ---- jaguar god: bounces around the hall ----
b1_ai:    ld a,(b_vy)
          inc a
          cp 9
          jr nz,.v
          dec a
.v:       ld (b_vy),a
          ld c,a
          ld a,(b_y)
          add a,c
          cp 200
          jr c,.y0
          xor a
.y0:      cp 112
          jr c,.y
          ld a,-8
          ld (b_vy),a
          ld a,S_PUSH
          call sfx
          ld a,(b_t)
          and 1
          jr z,.nos
          ld a,(b_x)
          add a,24
          ld b,140
          ld c,3
          ld de,0200h
          ld hl,0
          push af
          call shot_new
          pop af
          ld b,140
          ld c,3
          ld de,-0200h
          ld hl,0
          call shot_new
.nos:     ld a,112
.y:       ld (b_y),a
          ld a,(b_vy)
          bit 7,a
          jr nz,b_movex
          ld a,1
          ld (b_frame),a
b_movex:  ld a,(b_vx)
          ld c,a
          ld a,(b_x)
          add a,c
          ld (b_x),a
          cp 16                ; stay between the walls
          jr c,.lo
          cp 177
          jr c,.in
          cp 222
          ld a,176
          jr c,.t
.lo:      ld a,16
.t:       ld (b_x),a
          ld a,(b_vx)
          neg
          ld (b_vx),a
.in:      jp boss_draw

; ---- stone serpent: weaves, then lunges ----
b2_ai:    ld a,(b_ph)
          or a
          jr nz,.lunge
          ld a,(b_t)
          call sine
          add a,56
          call b_toy
          ld a,176
          call b_tox
          ld a,(b_t)
          and 0Fh
          call z,b_aim
          ld a,(b_t)
          cp 44
          jr c,.d
          xor a
          ld (b_t),a
          inc a
          ld (b_ph),a
.d:       jp boss_draw
.lunge:   ld a,1
          ld (b_frame),a
          ld a,(b_ph)
          dec a
          jr nz,.back
          ld a,(py+1)
          sub 14
          cp 112
          jr c,.l0
          ld a,112
.l0:      call b_toy
          ld a,(b_x)
          sub 5
          ld (b_x),a
          cp 20
          jr nc,.d
          ld a,2
          ld (b_ph),a
          jr .d
.back:    ld a,(b_x)
          add a,4
          ld (b_x),a
          cp 172
          jr c,.d
          xor a
          ld (b_ph),a
          ld (b_t),a
          jr .d

; step at most 4 towards A
b_toy:    ld hl,b_y
          jr b_to
b_tox:    ld hl,b_x
b_to:     sub (hl)
          jr c,.neg
          cp 4
          jr c,.s
          ld a,4
          jr .s
.neg:     cp -4
          jr nc,.s
          ld a,-4
.s:       add a,(hl)
          ld (hl),a
          ret

; shoot at Vera
b_aim:    ld a,1
          ld (b_frame),a
          ld a,(b_y)
          add a,24
          ld b,a
          ld a,(py+1)
          sub b                ; dy
          sra a
          sra a
          ld l,a               ; vy = dy/4 * 1/16
          rlca
          sbc a,a
          ld h,a
          add hl,hl
          add hl,hl
          add hl,hl
          ld de,0180h
          ld a,(b_x)
          add a,24
          ld c,a
          ld a,(px+1)
          cp c
          ld a,c
          jr nc,.r
          ld de,-0180h
.r:       ld c,3
          jp shot_new

; ---- winged serpent: sways in front of its body, rains feathers ----
b3_ai:    ld a,(b_ph)
          or a
          jr nz,.swoop
          ld a,(b_t)
          call sine
          add a,46
          call b_toy
          ld a,(b_t)
          add a,16
          call sine
          sra a
          add a,132
          call b_tox
          ld a,(b_t)
          and 0Fh
          jr nz,.n1
          call b_aim
          call rnd
          and 0F0h
          ld b,2
          ld c,4
          ld de,0
          ld hl,0180h
          call shot_new
.n1:      ld a,(b_t)
          cp 80
          jr c,.d
          ld a,1
          ld (b_ph),a
.d:       jp boss_draw
.swoop:   ld a,1
          ld (b_frame),a
          ld a,(b_ph)
          dec a
          jr nz,.back
          ld a,104
          call b_toy
          ld a,40
          call b_tox
          ld a,(b_x)
          cp 48
          jr nc,.d
          ld a,2
          ld (b_ph),a
          jr .d
.back:    ld a,46
          call b_toy
          ld a,132
          call b_tox
          ld a,(b_x)
          cp 128
          jr c,.d
          xor a
          ld (b_ph),a
          ld (b_t),a
          jr .d

; ---- lord of the dead: figure eight, calls ghosts ----
b4_ai:    ld a,(b_t)
          call sine
          ld c,a
          add a,a
          add a,96
          call b_tox
          ld a,(b_t)
          add a,a
          call sine
          add a,70
          call b_toy
          ld a,(b_t)
          and 1Fh
          jr nz,.n
          call b_aim
.n:       ld a,(b_t)
          and 3Fh
          cp 28h
          jr nz,.d
          ld a,1
          ld (b_frame),a
          ld a,(enemies)       ; two ghost at a time
          or a
          jr nz,.d
.g:       ld a,(noenemy)
          or a
          jr nz,.d
          ld b,5
          ld c,22h
          call rnd
          and 1
          jr z,.g1
          ld c,2Dh
.g1:      call enemy_spawn
.d:       jp boss_draw

; ---------------- composed drawing ----------------
boss_draw:
          ld a,(b_x)
          ld b,a
          ld a,(b_ox)
          cp b
          jr c,.x
          ld a,b
.x:       and 0FEh
          cp 184
          jr c,.x1
          ld a,184
.x1:      ld (tmp1),a          ; box x
          ld a,(b_y)
          ld b,a
          ld a,(b_oy)
          cp b
          jr c,.y
          ld a,b
.y:       cp 112
          jr c,.y1
          ld a,112
.y1:      add a,PLAYY
          ld (tmp2),a          ; box y on screen
          ; clean background -> work area (0,704)
          call .box
          ld a,(tmp1)
          ld (CMD+CMDS.sx),a
          ld a,(tmp2)
          ld (CMD+CMDS.sy),a
          ld a,1
          ld (CMD+CMDS.sy+1),a
          xor a
          ld (CMD+CMDS.dx),a
          ld a,192
          ld (CMD+CMDS.dy),a
          ld a,2
          ld (CMD+CMDS.dy+1),a
          call vq_add
          ld a,(b_dead)
          or a
          jr nz,.blink
          ld a,(b_inv)
          and 1
          jr nz,.show          ; blink when hit
.blink:   ld a,(b_dead)
          cp 2
          jr z,.show
          ld hl,BW
          ld (CMD+CMDS.nx),hl
          ld hl,BH
          ld (CMD+CMDS.ny),hl
          ld a,(b_frame)
          rrca
          rrca
          and 40h
          ld (CMD+CMDS.sx),a
          ld a,128
          ld (CMD+CMDS.sy),a
          ld a,2
          ld (CMD+CMDS.sy+1),a
          ld a,(tmp1)
          ld b,a
          ld a,(b_x)
          sub b
          ld (CMD+CMDS.dx),a
          ld a,(tmp2)
          ld b,a
          ld a,(b_y)
          add a,PLAYY
          sub b
          add a,192
          ld (CMD+CMDS.dy),a
          ld a,98h
          ld (CMD+CMDS.op),a
          call vq_add
.show:    call .box
          xor a
          ld (CMD+CMDS.sx),a
          ld a,192
          ld (CMD+CMDS.sy),a
          ld a,2
          ld (CMD+CMDS.sy+1),a
          ld a,(tmp1)
          ld (CMD+CMDS.dx),a
          ld a,(tmp2)
          ld (CMD+CMDS.dy),a
          xor a
          ld (CMD+CMDS.dy+1),a
          jp vq_add
.box:     call cmd16
          ld hl,72
          ld (CMD+CMDS.nx),hl
          ld hl,64
          ld (CMD+CMDS.ny),hl
          ret

; ---------------- contact ----------------
boss_touch:
          ld a,(p_atk)
          cp 5
          jr c,.body
          cp 14
          jr nc,.body
          ld a,(b_inv)
          or a
          jr nz,.body
          call whip_box
          ld a,(b_x)
          add a,8
          ld b,a
          ld a,(wh_x)
          add a,28
          jr c,.x1
          cp b
          jr c,.body
.x1:      ld a,b
          add a,48
          ld b,a
          ld a,(wh_x)
          cp b
          jr nc,.body
          ld a,(wh_y)
          add a,6
          ld c,a
          ld a,(b_y)
          add a,4
          cp c
          jr nc,.body
          add a,42
          cp c
          jr c,.body
          ; hit!
          ld a,7
          ld (b_inv),a
          ld a,S_BHIT
          call sfx
          ld hl,b_hp
          dec (hl)
          jr nz,.body
          ld a,1
          ld (b_dead),a
          xor a
          ld (b_step),a
          ld de,3000h
          call add_score
          ret
.body:    ld a,(p_inv)
          or a
          ret nz
          ld a,(b_x)
          sub 2
          jr nc,.b0
          xor a
.b0:      ld b,a
          ld a,(px+1)
          sub b
          ret c
          cp 54
          ret nc
          call top_ofs
          ld c,a
          ld a,(py+1)
          add a,24
          sub 6
          ld b,a
          ld a,(b_y)
          cp b
          ret nc
          add a,BH-8
          sub c
          ld b,a
          ld a,(py+1)
          cp b
          ret nc
          ld a,(b_x)
          add a,24
          ld b,a
          ld a,(px+1)
          cp b
          ld b,0
          jr nc,.h
          inc b
.h:       ld a,2
          jp hurt

; ---------------- death: explosions, then the sun stone ----------------
boss_dying:
          ld hl,b_step
          inc (hl)
          ld a,(hl)
          ld c,a
          and 7
          jr nz,.n
          ld a,S_BOOM
          call sfx
          xor a
          ld (enemies),a
          ld ix,enemies
          ld b,POOF
          push bc
          call rnd
          and 1Fh
          ld c,a
          ld a,(b_x)
          add a,c
          rrca
          rrca
          rrca
          rrca
          and 0Fh
          ld e,a
          call rnd
          and 1Fh
          ld c,a
          ld a,(b_y)
          add a,c
          and 0F0h
          or e
          pop bc
          ld c,a
          ld d,0
          ld b,2               ; any small record, then turn into smoke
          call enemy_spawn
          ld (ix+E_TYPE),POOF
          ld (ix+E_T),0
          ld a,(vq_n)
          or a
          jr nz,.n
          ld a,(b_frame)
          xor 1
          ld (b_frame),a
          call boss_draw
.n:       ld a,(b_step)
          cp 120
          ret c
          ld a,(vq_n)
          or a
          ret nz
          ld a,2
          ld (b_dead),a
          call boss_draw
          xor a
          ld (b_on),a
          ld (shots),a
          ld (shots+SSZ),a
          ld (shots+2*SSZ),a
          ld (shots+3*SSZ),a
          ld (b_step),a
          ; the sun stone appears in the middle of the floor
          ld hl,items
          ld (hl),T_STONE
          inc hl
          ld (hl),98h
          inc hl
          ld (hl),0FFh
          inc hl
          ld (hl),0
          ld l,98h
          ld h,0
          ld a,T_STONE
          call cell_tile
          ld a,S_PICK
          jp sfx

; fixed entry points into bank 1
game_over: ld a,BANK_TEXT
          call setbank
          jp game_over_p
ending:   ld a,BANK_TEXT
          call setbank
          jp ending_p
