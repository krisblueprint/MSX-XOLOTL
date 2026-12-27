; ============================================================
;  Text and status panel
; ============================================================
; print string HL (0 ends, 10 = new line) at D,E colour C (0 white 1 gold)
print:    ld a,d
          ld (pr_x),a
          ld (tmp4),a
          ld a,e
          ld (pr_y),a
          ld a,c
          ld (pr_c),a
.l:       ld a,(hl)
          inc hl
          or a
          ret z
          cp 10
          jr nz,.c
          ld a,(tmp4)
          ld (pr_x),a
          ld a,(pr_y)
          add a,11
          ld (pr_y),a
          jr .l
.c:       call putc
          jr .l

putc:     push hl
          sub 32
          push af
          call cmd16
          ld hl,8
          ld (CMD+CMDS.nx),hl
          ld (CMD+CMDS.ny),hl
          pop af
          ld b,a
          rlca
          rlca
          rlca
          and 0F8h
          ld (CMD+CMDS.sx),a
          ld a,b
          and 0E0h
          rrca
          rrca                 ; row*8
          ld b,a
          ld a,(pr_c)
          or a
          ld a,176
          jr z,.w
          add a,16
.w:       add a,b
          ld (CMD+CMDS.sy),a
          ld a,3
          ld (CMD+CMDS.sy+1),a
          ld a,(pr_x)
          ld (CMD+CMDS.dx),a
          add a,8
          ld (pr_x),a
          ld a,(pr_y)
          ld (CMD+CMDS.dy),a
          xor a
          ld (CMD+CMDS.dy+1),a
          call vq_add
          pop hl
          ret

; two BCD digits of A
put_bcd:  push af
          rrca
          rrca
          rrca
          rrca
          call .d
          pop af
.d:       and 15
          add a,48
          jp putc

; ------------------------------------------------------------
hud_reset:
          ld hl,h_life
          ld de,h_life+1
          ld bc,9
          ld (hl),0FFh
          ldir
          xor a
          ld (h_life),a
          ld (h_foe),a
          ret

; world name on the panel
hud_name: ld a,(curbank)
          push af
          ld a,BANK_TEXT
          call setbank
          ld d,132
          ld e,3
          ld b,120
          ld c,8
          xor a
          call fill
          ld a,(r_world)
          add a,TXT_WORLD1
          call txt_ptr
          ld d,132
          ld e,3
          ld c,1
          call print
          pop af
          jp setbank

txt_ptr:  ld l,a               ; text A -> HL (text bank mapped)
          ld h,0
          add hl,hl
          ld de,text_tab
          add hl,de
          ld a,(hl)
          inc hl
          ld h,(hl)
          ld l,a
          ret

; one piece per tick so that the game keeps its speed
hud_update:
          ld a,(vq_n)
          cp 16
          ret nc
          ; life bar, one step per call
          ld a,(life)
          ld hl,h_life
          ld de,2800h+15       ; x=40 y=15
          ld c,COL_RED
          call bar
          ld a,(b_on)
          or a
          jr z,.f0
          ld a,(b_hp)
.f0:      ld hl,h_foe
          ld de,2800h+26
          ld c,COL_GOLD
          call bar
          ; numbers
          ld hl,(score+1)
          ld a,(h_stat)
          cp h
          jr nz,.sc
          ld a,(h_stat+1)
          cp l
          jr z,.ns
.sc:      ld a,h
          ld (h_stat),a
          ld a,l
          ld (h_stat+1),a
          ld a,52
          ld (pr_x),a
          ld a,3
          ld (pr_y),a
          xor a
          ld (pr_c),a
          ld a,(score)
          call put_bcd
          ld a,(score+1)
          call put_bcd
          ld a,(score+2)
          jp put_bcd
.ns:      ld a,(keys)
          ld hl,h_stat+2
          cp (hl)
          jr z,.nk
          ld (hl),a
          ld b,212
          jr .num
.nk:      ld a,(lives)
          inc hl
          cp (hl)
          jr z,.nl
          ld (hl),a
          ld b,246
.num:     ld c,a
          ld a,b
          ld (pr_x),a
          ld a,15
          ld (pr_y),a
          xor a
          ld (pr_c),a
          ld a,c
          add a,48
          jp putc
.nl:      ld a,(masks)
          inc hl
          cp (hl)
          jp nz,.masks
          ld a,(p_mask)
          inc hl
          cp (hl)
          jp nz,.sel
          ld a,(stones)
          inc hl
          cp (hl)
          jr nz,.stones
          call world_bit
          ld hl,idols
          and (hl)
          ld hl,h_stat+7
          cp (hl)
          ret z
          ld (hl),a
          or a
          ld a,T_IDOLH
          jr nz,.id
          ld a,T_BLANK
.id:      ld d,238
          ld e,25
          jp icon8
.stones:  ld (hl),a
          ld c,a
          ld b,4
          ld d,198
.st1:     push bc
          bit 0,c
          ld a,T_STONEH
          jr nz,.st2
          ld a,T_STONE0
.st2:     ld e,25
          push de
          call icon8
          pop de
          pop bc
          srl c
          ld a,d
          add a,10
          ld d,a
          djnz .st1
          ret
.masks:   ld (hl),a
          ld c,a
          ld b,4
          ld d,114
          ld e,100
.m1:      push bc
          push de
          bit 0,c
          jr z,.m2
          call cmd16
          ld a,e
          call cmd_tile
          ld a,d
          ld (CMD+CMDS.dx),a
          ld a,17
          ld (CMD+CMDS.dy),a
          xor a
          ld (CMD+CMDS.dy+1),a
          call vq_add
.m2:      pop de
          pop bc
          srl c
          ld a,d
          add a,20
          ld d,a
          inc e
          djnz .m1
          ret
.sel:     ld c,(hl)
          ld (hl),a
          push af
          ld a,c
          ld c,COL_BROWN
          call .frame
          pop af
          ld c,COL_GOLD
.frame:   dec a
          cp 4
          ret nc
          add a,a              ; x = 112+20*n
          add a,a
          ld b,a
          add a,a
          add a,a
          add a,b
          add a,112
          ld d,a
          ld e,15
          ld a,c
          push af
          push de
          ld b,20
          ld c,1
          call fill
          pop de
          pop af
          push af
          push de
          ld e,34
          ld b,20
          ld c,1
          call fill
          pop de
          pop af
          push af
          push de
          ld b,1
          ld c,20
          call fill
          pop de
          pop af
          push af
          ld a,d
          add a,19
          ld d,a
          pop af
          ld b,1
          ld c,20
          jp fill

; 8x8 icon A (index in the icon strip on page 3) at D,E
icon8:    push de
          push af
          call cmd16
          ld hl,8
          ld (CMD+CMDS.nx),hl
          ld (CMD+CMDS.ny),hl
          pop af
          rlca
          rlca
          rlca
          ld (CMD+CMDS.sx),a
          ld a,208
          ld (CMD+CMDS.sy),a
          ld a,3
          ld (CMD+CMDS.sy+1),a
          pop de
          ld a,d
          ld (CMD+CMDS.dx),a
          ld a,e
          ld (CMD+CMDS.dy),a
          xor a
          ld (CMD+CMDS.dy+1),a
          jp vq_add

; move bar HL one unit towards A. DE = x,y  C = colour
bar:      cp (hl)
          ret z
          jr c,.down
          ld a,(hl)
          inc (hl)
          jr .d
.down:    dec (hl)
          ld a,(hl)
          ld c,COL_BROWN
.d:       add a,a
          add a,a
          add a,d
          ld d,a
          ld a,c
          ld b,3
          ld c,7
          jp fill

; ------------------------------------------------------------
; message window with text A; waits for a button
; ------------------------------------------------------------
message:  call .open
          call wait_release
          call wait_button
          call wait_release
          call show_page
          call vq_flush
          jp draw_dyn
.open:    ld (tmp3),a
          push af
          call spr_hide
          pop af
          ld a,(curbank)
          push af
          ld a,BANK_TEXT
          call setbank
          ld d,16
          ld e,70
          ld b,224
          ld c,76
          ld a,COL_GOLD
          call fill
          ld d,18
          ld e,72
          ld b,220
          ld c,72
          ld a,COL_BLACK
          call fill
          ld a,(tmp3)
          call txt_ptr
          ld d,26
          ld e,80
          ld c,0
          call print
          pop af
          call setbank
          jp vq_flush

wait_release:
          call wait1
          ld a,(joyraw)
          and 73h
          jr nz,wait_release
          ret
wait_button:
          call wait1
          ld hl,seed
          inc (hl)
          ld a,(joyraw)
          and 30h
          jr z,wait_button
          ld a,S_MENU
          jp sfx
