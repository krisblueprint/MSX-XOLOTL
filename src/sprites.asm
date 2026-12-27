; ============================================================
;  Sprites: two complete attribute sets are swapped every frame,
;  the second one lists the enemies in reverse order (flicker
;  instead of disappearing when a line is full)
; ============================================================
SET_A     equ 7400h
SET_B     equ 7000h

; choose Vera's animation frame -> A (0..11)
; 0 stand 1-3 run 4 jump 5 whip 6 crouch 7 crawl 8-9 ladder 10 hurt 11 claw
vera_frame:
          ld a,(p_inv)
          cp 78
          jr c,.nh
          ld a,10
          ret
.nh:      ld a,(p_state)
          or a
          jr z,.norm
          dec a
          jr nz,.nl
          ld a,(p_anim)
          rrca
          rrca
          rrca
          and 1
          add a,8
          ret
.nl:      dec a
          jr nz,.cr
          ld a,11
          ret
.cr:      ld a,(p_anim)
          rrca
          rrca
          rrca
          and 1
          add a,6
          ret
.norm:    ld a,(p_atk)
          cp 3
          ld a,5
          ret nc
          ld a,(p_ground)
          or a
          ld a,4
          ret z
          ld a,(p_anim)
          or a
          ret z
          rrca
          rrca
          and 3
          jr z,.r2
          ret
.r2:      ld a,2
          ret

build_sat:
          ld hl,SATBUF
          ld de,SATBUF+1
          ld bc,127
          ld (hl),217
          ldir
          ; ---- Vera ----
          ld a,(p_inv)
          and 4
          jr nz,.nov
          ld a,(py+1)
          add a,PLAYY-1
          ld c,a
          ld a,(px+1)
          ld b,a
          ld hl,SATBUF
          xor a
          call .three
          ld a,c
          add a,16
          ld c,a
          ld a,12
          call .three
.nov:     ; ---- whip ----
          ld a,(p_atk)
          cp 5
          jr c,.now
          cp 14
          jr nc,.now
          call whip_box
          ld hl,SATBUF+24
          ld a,(p_dir)
          or a
          jr nz,.wl
          ld a,(px+1)
          add a,13
          jr c,.now
          cp 241
          jr nc,.now
          ld b,a
          ld e,24
          call .wone
          ld a,b
          add a,16
          cp 241
          jr nc,.now
          jr c,.w2
.w2:      ld b,a
          ld e,28
          call .wone
          jr .now
.wl:      ld a,(px+1)
          sub 13
          jr c,.now
          ld b,a
          ld e,32
          call .wone
          ld a,b
          sub 16
          jr c,.now
          ld b,a
          ld e,36
          call .wone
.now:     ; ---- shots ----
          ld ix,shots
          ld hl,SATBUF+32
          ld d,NSHOT
.s:       ld a,(ix+0)
          or a
          jr z,.s0
          dec a
          add a,a
          bit 7,(ix+6)
          jr z,.s1
          inc a
.s1:      add a,a
          add a,a
          add a,40
          ld e,a
          ld a,(ix+4)
          add a,PLAYY-1
          ld (hl),a
          inc hl
          ld a,(ix+2)
          ld (hl),a
          inc hl
          ld (hl),e
          inc hl
          ld (hl),0
          inc hl
          jr .s2
.s0:      inc hl
          inc hl
          inc hl
          inc hl
.s2:      ld bc,SSZ
          add ix,bc
          dec d
          jr nz,.s
          ; ---- enemies ----
          ld ix,enemies
          ld d,80              ; pattern
          ld b,NENEMY
          ld hl,SATBUF+48
          ld a,(satset)
          or a
          jr z,.e
          ld hl,SATBUF+48+16*(NENEMY-1)
.e:       push bc
          push hl
          ld a,(ix+0)
          or a
          jr z,.e0
          ld a,(ix+E_UP)
          cp (ix+E_FRM)
          jr nz,.e0            ; its picture is not in VRAM yet
          ld a,(ix+E_Y)
          cp 190
          jr nc,.e0
          add a,PLAYY-1
          ld c,a
          ld b,(ix+E_X)
          ld e,d
          call .eone
          call .eone
          ld a,(ix+E_H)
          cp 24
          jr nz,.e0
          ld a,c
          add a,16
          ld c,a
          call .eone
          call .eone
.e0:      pop hl
          ld a,(satset)
          or a
          ld bc,16
          jr z,.en
          ld bc,-16
.en:      add hl,bc
          ld a,d
          add a,16
          ld d,a
          ld bc,ESZ
          add ix,bc
          pop bc
          djnz .e
          ret
.eone:    ld (hl),c
          inc hl
          ld (hl),b
          inc hl
          ld (hl),e
          inc hl
          ld (hl),0
          inc hl
          ld a,e
          add a,4
          ld e,a
          ret
.three:   ld d,3
.t:       ld (hl),c
          inc hl
          ld (hl),b
          inc hl
          ld (hl),a
          inc hl
          ld (hl),0
          inc hl
          add a,4
          dec d
          jr nz,.t
          ret
.wone:    ld a,(wh_y)
          add a,PLAYY-5
          ld (hl),a
          inc hl
          ld (hl),b
          inc hl
          ld (hl),e
          inc hl
          ld (hl),0
          inc hl
          ret

; called right after vblank: send SATBUF to the hidden set and show it
spr_flush:
          ld a,(satset)
          or a
          ld hl,SET_A+200h
          jr z,.a
          ld hl,SET_B+200h
.a:       xor a
          call vram_w
          ld hl,SATBUF
          ld bc,8098h
          otir
          ld a,(satset)
          or a
          ld b,0EFh
          jr z,.r
          ld b,0E7h
.r:       di
          ld a,b
          out (99h),a
          ld a,5|80h
          out (99h),a
          ei
          ld a,(satset)
          xor 1
          ld (satset),a
          ret

; send new pictures of Vera and enemies when they changed
spr_upload:
          call shot_colours
          call vera_frame
          add a,a
          ld c,a
          ld a,(p_dir)
          or c
          ld c,a
          ld a,(p_mask)
          ld b,a
          ld a,(sh_frame)
          cp c
          jr nz,.v
          ld a,(sh_var)
          cp b
          jr z,.nov
.v:       ld a,c
          ld (sh_frame),a
          ld a,b
          ld (sh_var),a
          ; bank and address: variant table (bank, address)
          ld l,b
          ld h,0
          ld d,h
          ld e,l
          add hl,hl
          add hl,de
          ld de,vera_tab
          add hl,de
          ld a,(curbank)
          push af
          ld a,(hl)
          call setbank
          inc hl
          ld e,(hl)
          inc hl
          ld d,(hl)
          ld l,c               ; *288 = 256+32
          ld h,0
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          ld a,h
          add a,c
          ld h,a
          add hl,de
          push hl
          ld hl,7800h
          xor a
          call vram_w
          pop hl
          ld bc,0C098h
          otir                 ; 6 patterns
          push hl
          ld hl,SET_A
          xor a
          call vram_w
          pop hl
          push hl
          ld bc,6098h
          otir
          ld hl,SET_B
          xor a
          call vram_w
          pop hl
          ld bc,6098h
          otir
          pop af
          call setbank
.nov:     ; ---- enemies, two per frame at most ----
          ld ix,enemies
          ld bc,NENEMY*256+2
          ld de,0              ; D = slot
.l:       ld a,(ix+0)
          or a
          jr z,.n
          ld a,(ix+E_FRM)
          cp (ix+E_UP)
          jr z,.n
          push bc
          push de
          call enemy_upload
          pop de
          pop bc
          dec c
          ret z
.n:       push bc
          ld bc,ESZ
          add ix,bc
          pop bc
          inc d
          djnz .l
          ret

enemy_upload:                  ; D = slot, IX enemy
          ld a,(ix+E_FRM)
          ld (ix+E_UP),a
          ld l,a               ; *192
          ld h,0
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          push de
          ld d,h
          ld e,l
          add hl,hl
          add hl,de
          ld de,enemy_spr
          add hl,de
          pop de
          ld a,(curbank)
          push af
          ld a,BANK_SPR
          call setbank
          push de
          push hl
          ld l,d               ; pattern address 7800h + 80*8 + slot*128
          ld h,0
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          ld de,7800h+640
          add hl,de
          xor a
          call vram_w
          pop hl
          ld bc,8098h
          otir
          pop de
          push hl
          ld a,d               ; colours: sprite 12+4*slot in set A
          rrca
          rrca
          and 0C0h
          ld l,a
          ld h,0
          push af
          ld a,d
          cp 4
          jr nz,.lo
          ld hl,256
.lo:      push de
          ld de,SET_A+12*16
          add hl,de
          pop de
          xor a
          call vram_w
          pop af
          pop hl
          push hl
          ld bc,4098h
          otir
          ld a,4               ; mirrored slot in set B
          sub d
          ld l,a
          ld h,0
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          ld de,SET_B+12*16
          add hl,de
          xor a
          call vram_w
          pop hl
          ld bc,4098h
          otir
          pop af
          jp setbank

; new projectiles need their colour (sprites 8-11)
shot_colours:
          ld ix,shots
          ld b,NSHOT
          ld hl,8*16
.l:       ld a,(ix+0)
          or a
          jr z,.n
          cp (ix+10)
          jr z,.n
          ld (ix+10),a
          push bc
          push hl
          ld de,shot_col-1
          add a,e
          ld e,a
          jr nc,.c
          inc d
.c:       ld a,(de)
          ld c,a
          push hl
          ld de,SET_A
          add hl,de
          xor a
          call vram_w
          call .f
          pop hl
          ld de,SET_B
          add hl,de
          xor a
          call vram_w
          call .f
          pop hl
          pop bc
.n:       ld de,16
          add hl,de
          ld de,SSZ
          add ix,de
          djnz .l
          ret
.f:       ld b,16
          ld a,c
.f1:      out (98h),a
          nop
          nop
          djnz .f1
          ret

; hide all sprites at once
spr_hide: ld hl,SATBUF
          ld de,SATBUF+1
          ld bc,127
          ld (hl),217
          ldir
          call wait1
          jp spr_flush

; fixed patterns (whip, shots) and their colours
spr_init: ld a,(curbank)
          push af
          ld a,BANK_SPR
          call setbank
          ld hl,7800h+24*8
          xor a
          call vram_w
          ld hl,fixed_spr
          ld bc,0098h
          otir
          ld b,(40+32-24)*8-256
          otir
          ld hl,SET_A+6*16
          call .w
          ld hl,SET_B+6*16
          call .w
          pop af
          call setbank
          ld a,0FFh
          ld (sh_frame),a
          ret
.w:       xor a
          call vram_w
          ld b,32
          ld a,COL_WHIP
.w1:      out (98h),a
          nop
          nop
          djnz .w1
          ret
