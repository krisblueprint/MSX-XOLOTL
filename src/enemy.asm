; ============================================================
;  Enemies, projectiles, dart statues
; ============================================================
E_TYPE    equ 0
E_XL      equ 1
E_X       equ 2
E_YL      equ 3
E_Y       equ 4
E_DIR     equ 5
E_HP      equ 6
E_T       equ 7
E_ST      equ 8
E_VY      equ 9              ; 9,10
E_INV     equ 11
E_FRM     equ 12
E_H       equ 13
E_HOME    equ 14
E_UP      equ 15

;             hp, height, damage, score(BCD low), score high
en_tab:   db 2,24,2,00h,1    ; 1 skeleton
          db 1,16,1,50h,0    ; 2 bat
          db 1,16,1,50h,0    ; 3 viper
          db 3,24,2,00h,2    ; 4 warrior
          db 1,16,1,00h,2    ; 5 ghost
          db 1,16,2,00h,1    ; 6 eagle
          db 1,16,1,00h,1    ; 7 spider
          db 99,16,2,0,0     ; 8 fireball
POOF      equ 9

en_info:  ld a,(ix+E_TYPE)     ; HL -> record
          dec a
          ld l,a
          add a,a
          add a,a
          add a,l
          ld hl,en_tab
          add a,l
          ld l,a
          ret nc
          inc h
          ret

; B type, C cell, D param
enemy_spawn:
          ld ix,enemies
          ld a,NENEMY
.l:       push af
          ld a,(ix+0)
          or a
          jr z,.f
          push de
          ld de,ESZ
          add ix,de
          pop de
          pop af
          dec a
          jr nz,.l
          ret
.f:       pop af
          ld (ix+E_TYPE),b
          call en_info
          ld a,(hl)
          ld (ix+E_HP),a
          inc hl
          ld a,(hl)
          ld (ix+E_H),a
          ld b,a
          ld a,c
          rlca
          rlca
          rlca
          rlca
          and 0F0h
          ld (ix+E_X),a
          ld a,c
          and 0F0h
          add a,16
          sub b
          ld (ix+E_Y),a
          ld (ix+E_HOME),a
          ld a,d
          and 1
          ld (ix+E_DIR),a
          xor a
          ld (ix+E_XL),a
          ld (ix+E_YL),a
          ld (ix+E_ST),a
          ld (ix+E_INV),a
          ld (ix+E_VY),a
          ld (ix+E_VY+1),a
          ld a,c
          and 3Fh
          ld (ix+E_T),a
          ld (ix+E_UP),0FFh
          ret

rnd:      push hl
          ld hl,(seed)
          ld a,h
          rrca
          ld a,l
          rra
          xor h
          ld h,a
          ld a,l
          rra
          ld a,h
          rra
          xor l
          ld l,a
          xor h
          ld h,a
          ld (seed),hl
          pop hl
          ret

enemies_update:
          ld ix,enemies
          ld b,NENEMY
.l:       push bc
          ld a,(ix+E_TYPE)
          or a
          jr z,.n
          call enemy_one
.n:       ld de,ESZ
          add ix,de
          pop bc
          djnz .l
          ret

enemy_one:
          inc (ix+E_T)
          ld a,(ix+E_INV)
          or a
          jr z,.i
          dec (ix+E_INV)
.i:       ld a,(ix+E_TYPE)
          cp POOF
          jr nz,.live
          ld a,(ix+E_T)
          cp 16
          jr c,.pf
          ld (ix+E_TYPE),0
          ret
.pf:      rrca
          rrca
          rrca
          and 1
          add a,(POOF-1)*4
          ld (ix+E_FRM),a
          ret
.live:    ld a,(ix+E_INV)
          cp 10
          jr nc,.stun          ; short pause after a hit
          ld a,(ix+E_TYPE)
          dec a
          ld hl,.jt
          add a,a
          add a,l
          ld l,a
          jr nc,.j
          inc h
.j:       ld a,(hl)
          inc hl
          ld h,(hl)
          ld l,a
          ld de,.stun
          push de
          jp (hl)
.stun:    ; animation frame
          ld a,(ix+E_TYPE)
          or a
          ret z
          dec a
          add a,a
          add a,(ix+E_DIR)
          add a,a
          ld c,a
          ld a,(ix+E_T)
          rrca
          rrca
          rrca
          and 1
          or c
          ld (ix+E_FRM),a
          jp enemy_touch
.jt:      dw ai_skel,ai_bat,ai_viper,ai_warrior,ai_ghost,ai_eagle,ai_spider,ai_fire

; move horizontally by DE (positive), in the direction it faces
en_walk:  ld l,(ix+E_XL)
          ld h,(ix+E_X)
          ld a,(ix+E_DIR)
          or a
          jr nz,.l
          add hl,de
          jr .s
.l:       sbc hl,de
.s:       ld (ix+E_XL),l
          ld (ix+E_X),h
          ret

; does it have to turn around? checks wall and floor ahead
en_turn:  ld a,(ix+E_X)
          cp 241
          jr nc,.edge
          ld c,a
          ld a,(ix+E_DIR)
          or a
          ld a,c
          jr nz,.l
          add a,13
          jr c,.edge
          jr .t
.l:       add a,2
.t:       ld e,a
          ld a,(ix+E_Y)
          add a,(ix+E_H)
          sub 6
          ld d,a
          call tile_at
          bit 4,a
          jr nz,.edge
          ld a,d
          add a,10
          ld d,a
          push de
          ld a,(ix+E_DIR)      ; keep well away from spikes and water,
          or a                 ; so that there is room to land
          ld a,e
          jr nz,.pl
          add a,34
          jr .pt
.pl:      sub 34
.pt:      ld e,a
          ld a,0
          call nc,tile_at
          pop de
          cp C_SPIKE
          jr z,.edge
          cp C_WATER
          jr z,.edge
          call tile_at
          cp C_ONEWAY
          ret z
          cp C_LADDER
          ret z
          bit 4,a
          ret nz
.edge:    ld a,(ix+E_DIR)
          xor 1
          ld (ix+E_DIR),a
          ld a,(ix+E_X)
          cp 241
          ret c
          cp 249
          ld a,240
          jr c,.e2
          xor a
.e2:      ld (ix+E_X),a
          ret

; carry if Vera is roughly on the same height
same_row: ld a,(py+1)
          add a,24+12
          ld c,a
          ld a,(ix+E_Y)
          add a,(ix+E_H)
          ld b,a
          ld a,c
          sub b
          cp 25
          ret

; A = 0 when Vera is to the right, 1 to the left
side:     ld a,(px+1)
          cp (ix+E_X)
          ld a,0
          ret nc
          inc a
          ret

ai_skel:  ld de,0080h
          call en_walk
          call en_turn
          ld a,(ix+E_T)
          and 7Fh
          ret nz
          call same_row
          ret nc
          call side
          ld (ix+E_DIR),a
          ; throw a bone
          ld c,1
          ld hl,-0300h
          jp en_shoot

; C = kind, HL = vy ; vx by direction
en_shoot: ld a,(ix+E_Y)
          add a,2
          ld b,a
          ld de,0180h
          ld a,(ix+E_DIR)
          or a
          jr z,.r
          ld de,-0180h
.r:       ld a,(ix+E_X)
          jp shot_new

ai_viper: call same_row
          ld de,0060h
          jr nc,.s
          ld de,0120h
.s:       call en_walk
          jp en_turn

ai_warrior:
          call same_row
          ld de,0080h
          jr nc,.s
          call side
          cp (ix+E_DIR)
          jr nz,.s
          ld de,0160h
.s:       call en_walk
          jp en_turn

ai_bat:   ld de,00E0h
          call en_walk
          ld a,(ix+E_T)
          and 3Fh
          call sine
          sra a
          sra a
          add a,(ix+E_HOME)
          ld (ix+E_Y),a
; turn at walls only
fly_turn: ld a,(ix+E_X)
          cp 241
          jp nc,en_turn.edge
          ld c,a
          ld a,(ix+E_DIR)
          or a
          ld a,c
          jr nz,.l
          add a,13
          jr .t
.l:       add a,2
.t:       ld e,a
          ld a,(ix+E_Y)
          add a,8
          ld d,a
          call tile_at
          bit 4,a
          ret z
          jp en_turn.edge

; A = 0..63 -> sine -32..32
sine:     and 3Fh
          ld hl,sine_tab
          add a,l
          ld l,a
          jr nc,.n
          inc h
.n:       ld a,(hl)
          ret

ai_ghost: call side
          ld (ix+E_DIR),a
          ld de,0060h
          call en_walk
          ld l,(ix+E_YL)
          ld h,(ix+E_Y)
          ld de,0050h
          ld a,(py+1)
          add a,4
          cp h
          jr c,.u
          add hl,de
          jr .s
.u:       or a
          sbc hl,de
.s:       ld (ix+E_YL),l
          ld (ix+E_Y),h
          ret

ai_eagle: ld a,(ix+E_ST)
          or a
          jr nz,.dive
          ld de,0100h
          call en_walk
          call fly_turn
          ld a,(ix+E_T)
          and 1Fh
          ret nz
          ld a,(px+1)
          sub (ix+E_X)
          add a,56
          cp 112
          ret nc
          call side
          ld (ix+E_DIR),a
          ld (ix+E_ST),1
          ld (ix+E_VY),0
          ld (ix+E_VY+1),3
          ret
.dive:    ld de,0140h
          call en_walk
          call fly_turn
          ld l,(ix+E_VY)
          ld h,(ix+E_VY+1)
          ld de,-0018h
          add hl,de
          ld (ix+E_VY),l
          ld (ix+E_VY+1),h
          ld e,(ix+E_YL)
          ld d,(ix+E_Y)
          add hl,de
          ld a,h
          cp 152
          jr c,.y
          ld h,151
.y:       ld (ix+E_YL),l
          ld (ix+E_Y),h
          bit 7,(ix+E_VY+1)
          ret z
          ld a,(ix+E_HOME)
          cp h
          ret c
          ld (ix+E_Y),a
          ld (ix+E_ST),0
          ret

ai_spider:
          ld l,(ix+E_YL)
          ld h,(ix+E_Y)
          ld de,00C0h
          ld a,(ix+E_ST)
          or a
          jr nz,.u
          add hl,de
          ld a,(ix+E_HOME)
          add a,56
          cp h
          jr nc,.s
          ld (ix+E_ST),1
          jr .s
.u:       or a
          sbc hl,de
          ld a,h
          cp (ix+E_HOME)
          jr z,.b
          jr nc,.s
.b:       ld (ix+E_ST),0
.s:       ld (ix+E_YL),l
          ld (ix+E_Y),h
          ret

ai_fire:  ld a,(ix+E_ST)
          or a
          jr nz,.fly
          ld a,(ix+E_T)
          cp 90
          ret c
          ld (ix+E_ST),1
          ld (ix+E_VY),0
          ld (ix+E_VY+1),0FBh
          ret
.fly:     ld l,(ix+E_VY)
          ld h,(ix+E_VY+1)
          ld de,0028h
          add hl,de
          ld (ix+E_VY),l
          ld (ix+E_VY+1),h
          ld e,(ix+E_YL)
          ld d,(ix+E_Y)
          add hl,de
          ld (ix+E_YL),l
          ld (ix+E_Y),h
          bit 7,(ix+E_VY+1)
          ret nz
          ld a,h
          cp (ix+E_HOME)
          ret c
          ld a,(ix+E_HOME)
          ld (ix+E_Y),a
          ld (ix+E_ST),0
          ld (ix+E_T),0
          ret

; ---------------- contact with Vera and the whip ----------------
enemy_touch:
          ; whip first
          ld a,(p_atk)
          cp 5
          jr c,.body
          cp 14
          jr nc,.body
          ld a,(ix+E_INV)
          or a
          jr nz,.body
          ld a,(ix+E_TYPE)
          cp 8
          jr z,.body
          call whip_box
          ld a,(wh_x)
          add a,28
          jr nc,.w1
          ld a,255
.w1:      ld c,a
          ld a,(ix+E_X)
          add a,2
          cp c
          jr nc,.body
          ld a,(ix+E_X)
          add a,14
          jr nc,.w2
          ld a,255
.w2:      ld c,a
          ld a,(wh_x)
          cp c
          jr nc,.body
          ld a,(wh_y)
          add a,7
          sub (ix+E_Y)
          jr c,.body
          sub 7
          jr c,.hit
          cp (ix+E_H)
          jr c,.hit
.body:    ; body contact
          ld a,(p_inv)
          or a
          ret nz
          ld a,(px+1)
          sub (ix+E_X)
          add a,11
          cp 23
          ret nc
          call top_ofs
          ld c,a
          ld a,(py+1)
          add a,24
          sub (ix+E_Y)         ; feet below enemy top
          ret c
          cp 3
          ret c
          ld a,(ix+E_Y)
          add a,(ix+E_H)
          sub 3
          ld b,a
          ld a,(py+1)
          add a,c
          cp 230
          ret nc
          cp b
          ret nc
          call en_info
          inc hl
          inc hl
          push hl
          call side
          pop hl
          ld b,a
          xor 1
          ld b,a
          call side
          ; Vera right of the enemy -> pushed right
          ld b,a
          ld a,(hl)
          jp hurt
.hit:     ld (ix+E_INV),16
          dec (ix+E_HP)
          jr z,.die
          ld a,S_HIT
          jp sfx
.die:     call en_info
          inc hl
          inc hl
          inc hl
          ld e,(hl)
          inc hl
          ld d,(hl)
          call add_score
          ld (ix+E_T),0
          ld a,(ix+E_TYPE)
          ld (ix+E_TYPE),POOF
          ld (ix+E_FRM),(POOF-1)*4
          ld a,S_BOOM
          call sfx
          call rnd
          and 3
          ret nz
          ; heart on the cell it stood in
          ld a,(ix+E_X)
          add a,8
          ld e,a
          ld a,(ix+E_Y)
          add a,(ix+E_H)
          sub 4
          cp 176
          ret nc
          ld d,a
          call tile_at
          jp drop_item

; ============================================================
;  projectiles.  0 type 1,2 x 3,4 y 5,6 vx 7,8 vy 9 gravity 10 col sent
;  kinds: 1 bone (falls) 2 dart 3 fireball 4 feather
; ============================================================
; A = x, B = y, C = kind, DE = vx, HL = vy
shot_new: push ix
          push hl
          ld ix,shots
          ld l,NSHOT
          ld h,a
.l:       ld a,(ix+0)
          or a
          jr z,.f
          push de
          ld de,SSZ
          add ix,de
          pop de
          dec l
          jr nz,.l
          pop hl
          pop ix
          ret
.f:       ld (ix+0),c
          ld (ix+1),0
          ld (ix+2),h
          ld (ix+3),0
          ld (ix+4),b
          ld (ix+5),e
          ld (ix+6),d
          pop hl
          ld (ix+7),l
          ld (ix+8),h
          ld (ix+10),0
          pop ix
          ld a,S_SHOOT
          jp sfx

shots_update:
          ld ix,shots
          ld b,NSHOT
.l:       push bc
          ld a,(ix+0)
          or a
          call nz,.one
          ld de,SSZ
          add ix,de
          pop bc
          djnz .l
          ret
.one:     cp 1
          jr nz,.ng
          ld l,(ix+7)
          ld h,(ix+8)
          ld de,0020h
          add hl,de
          ld (ix+7),l
          ld (ix+8),h
.ng:      ld l,(ix+1)
          ld h,(ix+2)
          ld e,(ix+5)
          ld d,(ix+6)
          add hl,de
          ld (ix+1),l
          ld (ix+2),h
          ld a,h
          cp 243
          jp nc,.kill
          ld l,(ix+3)
          ld h,(ix+4)
          ld e,(ix+7)
          ld d,(ix+8)
          add hl,de
          ld (ix+3),l
          ld (ix+4),h
          ld a,h
          cp 170
          jr c,.in
          cp 236
          jr c,.kill
.in:      add a,8
          ld d,a
          ld a,(ix+2)
          add a,8
          ld e,a
          call tile_at
          bit 4,a
          jr nz,.kill
          ; hit by the whip?
          ld a,(p_atk)
          cp 5
          jr c,.body
          cp 14
          jr nc,.body
          call whip_box
          ld a,(ix+2)
          ld c,a
          ld a,(wh_x)
          sub c
          add a,28
          cp 40
          jr nc,.body
          ld a,(wh_y)
          sub (ix+4)
          add a,2
          cp 16
          jr nc,.body
          ld a,S_HIT
          call sfx
          jr .kill
.body:    ld a,(px+1)
          sub (ix+2)
          add a,9
          cp 19
          ret nc
          call top_ofs
          ld c,a
          ld a,(py+1)
          add a,c
          sub 11
          ld c,a               ; lowest shot y that still touches
          ld a,(ix+4)
          sub c
          bit 7,a
          ret nz
          ld a,(py+1)
          add a,24-6
          sub (ix+4)
          bit 7,a
          ret nz
          ld a,(ix+6)
          rlca
          and 1
          ld b,a
          ld a,1
          call hurt
.kill:    ld (ix+0),0
          ret

; ---------------- dart statues ----------------
turrets_update:
          ld a,(noenemy)
          or a
          ret nz
          ld a,(nturret)
          or a
          ret z
          ld b,a
          ld hl,turrets
.l:       push bc
          ld c,(hl)            ; cell
          inc hl
          ld b,(hl)            ; direction
          inc hl
          dec (hl)
          jr nz,.n
          ld (hl),120
          push hl
          ld a,c
          and 0F0h
          ld h,a
          ld a,c
          rlca
          rlca
          rlca
          rlca
          and 0F0h
          ld l,a
          ld a,b
          ld b,h
          ld de,0200h
          or a
          ld a,l
          jr nz,.left
          add a,14
          jr .s
.left:    ld de,-0200h
          sub 14
.s:       ld c,2
          ld hl,0
          call shot_new
          pop hl
.n:       inc hl
          pop bc
          djnz .l
          ret
