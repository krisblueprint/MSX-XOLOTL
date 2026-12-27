; ============================================================
;  BANK 1: title, password, story, ending and all texts
; ============================================================
          org 8000h
title:    ld sp,0F380h
          ei
          xor a
          call play_song
          call spr_hide
          call pal_black
          ld a,1
          call setbank
          ld a,A_TITLE
          call load_asset
          ld hl,pal_title
          call set_pal
          ld a,SONG_TITLE
          call play_song
          ld hl,t_new
          ld de,5AB4h
          ld c,0
          call print
          ld hl,t_pass
          ld de,5AC0h
          ld c,0
          call print
          ld hl,t_version
          ld de,0E0C8h
          ld c,1
          call print
          xor a
          ld (pwbuf+7),a
          call .cur
          call vq_flush
          call fade_in
          call wait_release
.l:       call wait1
          ld hl,seed
          inc (hl)
          ld a,(joyraw)
          bit J_UP,a
          ld c,0
          jr nz,.mv
          bit J_DOWN,a
          ld c,1
          jr nz,.mv
          and 30h
          jr z,.l
          ld a,S_PICK
          call sfx
          ld a,(pwbuf+7)
          or a
          jp nz,password
          xor a
          ld (masks),a
          ld (stones),a
          ld (gems),a
          call fade_out
          call story
          jp new_game
.mv:      ld a,(pwbuf+7)
          cp c
          jr z,.l
          ld a,c
          ld (pwbuf+7),a
          ld a,S_MENU
          call sfx
          call .cur
          jr .l
.cur:     ld de,4AB4h
          call .clr
          ld de,4AC0h
          call .clr
          ld a,(pwbuf+7)
          or a
          ld de,4AB4h
          jr z,.c1
          ld de,4AC0h
.c1:      ld hl,t_cur
          ld c,1
          jp print
.clr:     ld bc,0808h
          ld a,COL_BLACK0
          jp fill

set_pal:  ld de,palram
          ld bc,32
          ldir
          ret

; ---- text pages: HL = string, waits for a button ----
textpage: push hl
          call pal_black
          call clear_screen
          pop hl
          ld de,1420h
          ld c,0
          call print
          call vq_flush
          call fade_in
          call wait_release
          call wait_button
          call wait_release
          jp fade_out

story:    ld hl,pal_title
          call set_pal
          ld hl,t_story1
          call textpage
          ld hl,t_story2
          call textpage
          ld hl,t_help
          jp textpage

; ---- password entry ----
password: call fade_out
          call clear_screen
          ld hl,t_enter
          ld de,3030h
          ld c,1
          call print
          ld hl,t_enter2
          ld de,1C90h
          ld c,0
          call print
          ld hl,pwbuf
          ld b,5
.i:       ld (hl),0
          inc hl
          djnz .i
          xor a
          ld (pwbuf+6),a       ; cursor
          call .show
          call fade_in
          call wait_release
.l:       ld b,7
.d:       push bc
          call wait1
          pop bc
          djnz .d
          ld a,(joyraw)
          ld c,a
          and 7Fh
          jr z,.l
          ld a,S_MENU
          call sfx
          ld a,(pwbuf+6)
          ld e,a
          ld d,0
          ld hl,pwbuf
          add hl,de
          bit J_UP,c
          jr z,.a1
          inc (hl)
          res 5,(hl)
.a1:      bit J_DOWN,c
          jr z,.a2
          dec (hl)
          ld a,(hl)
          and 31
          ld (hl),a
.a2:      ld a,(pwbuf+6)
          bit J_LEFT,c
          jr z,.a3
          or a
          jr z,.a3
          dec a
.a3:      bit J_RIGHT,c
          jr z,.a4
          cp 4
          jr z,.a4
          inc a
.a4:      ld (pwbuf+6),a
          push bc
          call .show
          pop bc
          bit J_WHIP,c
          jp nz,title
          bit J_JUMP,c
          jr z,.l
          call pw_decode
          jr z,.good
          ld hl,t_wrong
          ld de,4478h
          ld c,1
          call print
          ld a,S_HURT
          call sfx
          call wait_release
          jr .l
.good:    ld a,S_PICK
          call sfx
          call wait_release
          jp new_game
.show:    ld de,6050h
          ld bc,4018h
          ld a,COL_BLACK0
          call fill
          ld a,96
          ld (pr_x),a
          ld b,0
.s:       push bc
          ld a,82
          ld (pr_y),a
          ld a,(pwbuf+6)
          cp b
          ld a,0
          jr nz,.s1
          inc a
.s1:      ld (pr_c),a
          ld e,b
          ld d,0
          ld hl,pwbuf
          add hl,de
          ld a,(hl)
          call pw_char
          call putc
          ld a,(pr_x)
          add a,4
          ld (pr_x),a
          pop bc
          inc b
          ld a,b
          cp 5
          jr nz,.s
          jp vq_flush

pw_char:  add a,65
          cp 91
          ret c
          sub 41               ; 2..7
          ret

; masks,stones,gems -> pwbuf (5 letters)
pw_encode:
          ld a,(gems)
          ld e,a
          and 1
          rlca
          rlca
          rlca
          rlca
          ld b,a
          ld a,(masks)
          and 15
          or b
          ld (pwbuf),a
          ld a,e
          and 2
          rlca
          rlca
          rlca
          ld b,a
          ld a,(stones)
          and 15
          or b
          ld (pwbuf+1),a
          ld a,e
          rrca
          rrca
          and 7
          ld (pwbuf+2),a
          call pw_check        ; D = sum, E = xor
          ld a,d
          and 3
          rlca
          rlca
          rlca
          ld hl,pwbuf+2
          or (hl)
          ld (hl),a
          ld a,d
          rrca
          rrca
          rrca
          and 31
          ld (pwbuf+3),a
          ld a,e
          ld (pwbuf+4),a
          ; scramble
          ld hl,pwbuf
          ld de,pw_key
          ld b,5
          ld c,0
.s:       ld a,(de)
          xor (hl)
          xor c
          and 31
          ld (hl),a
          ld c,a
          inc hl
          inc de
          djnz .s
          ret

pw_check: ld a,(pwbuf)
          ld b,a
          add a,a
          add a,b
          ld d,a               ; v0*3
          ld a,(pwbuf+1)
          ld c,a
          add a,a
          add a,a
          add a,c
          add a,d
          ld d,a               ; +v1*5
          ld a,(pwbuf+2)
          and 7
          ld e,a
          add a,a
          add a,a
          add a,e
          add a,a
          add a,e              ; *11
          add a,d
          add a,55h
          ld d,a
          ld a,b
          xor c
          xor e
          xor 15h
          and 31
          ld e,a
          ret

; Z = valid, sets masks/stones/gems
pw_decode:
          ld hl,pwbuf+4
          ld de,pw_key+4
          ld b,4
          ld ix,pwbuf+4
.u:       push hl
          ld a,(de)
          xor (ix+0)
          xor (ix-1)
          and 31
          ld l,a
          push hl              ; keep plain values on the stack
          dec ix
          dec de
          exx
          pop hl
          ld a,l
          exx
          pop hl
          ld c,a
          push bc              ; order 4,3,2,1
          djnz .u
          ld a,(pwbuf)
          ld hl,pw_key
          xor (hl)
          and 31
          ld (tmp1),a
          pop bc
          ld a,c
          ld (tmp2),a
          pop bc
          ld a,c
          ld (tmp3),a
          pop bc
          ld a,c
          ld (tmp4),a
          pop bc
          ld a,c
          ld (h_stat),a
          ; check on a copy
          ld hl,pwbuf
          ld de,ZBUF
          ld bc,5
          ldir
          ld a,(tmp1)
          ld (pwbuf),a
          ld a,(tmp2)
          ld (pwbuf+1),a
          ld a,(tmp3)
          ld (pwbuf+2),a
          call pw_check
          ld a,d
          and 3
          rlca
          rlca
          rlca
          ld b,a
          ld a,(tmp3)
          and 18h
          cp b
          jr nz,.bad
          ld a,d
          rrca
          rrca
          rrca
          and 31
          ld b,a
          ld a,(tmp4)
          cp b
          jr nz,.bad
          ld a,(h_stat)
          cp e
          jr nz,.bad
          ld a,(tmp1)
          and 15
          ld (masks),a
          ld a,(tmp2)
          and 15
          ld (stones),a
          ld a,(tmp1)
          rrca
          rrca
          rrca
          rrca
          and 1
          ld b,a
          ld a,(tmp2)
          rrca
          rrca
          rrca
          and 2
          or b
          ld b,a
          ld a,(tmp3)
          and 7
          rlca
          rlca
          or b
          ld (gems),a
          xor a
          ret
.bad:     ld hl,ZBUF
          ld de,pwbuf
          ld bc,5
          ldir
          or 1
          ret
pw_key:   db 9,22,5,27,14

show_pw:  ld a,d
          ld (pr_x),a
          ld a,e
          ld (pr_y),a
          ld a,1
          ld (pr_c),a
          call pw_encode
          ld hl,pwbuf
          ld b,5
.l:       ld a,(hl)
          inc hl
          push bc
          call pw_char
          call putc
          pop bc
          djnz .l
          ret

; ---- game over ----
game_over_p:
          call spr_hide
          call fade_out
          call clear_screen
          ld hl,pal_title
          call set_pal
          ld a,SONG_OVER
          call play_song
          ld hl,t_over
          ld de,5838h
          ld c,1
          call print
          ld hl,t_code
          ld de,4060h
          ld c,0
          call print
          ld de,6C74h
          call show_pw
          ld hl,t_cont
          ld de,2090h
          ld c,0
          call print
          call vq_flush
          call fade_in
          call wait_release
.w:       call wait1
          ld a,(joyraw)
          bit J_JUMP,a
          jp nz,new_game
          bit J_WHIP,a
          jr z,.w
          jp title

; ---- ending ----
ending_p: xor a
          call play_song
          call spr_hide
          call fade_out
          ld a,SONG_END
          call play_song
          ld hl,pal_title
          call set_pal
          ld hl,t_end1
          call textpage
          ld hl,t_end2
          call textpage
          call pal_black
          ld a,A_TITLE
          call load_asset
          ld hl,t_theend
          ld de,64B0h
          ld c,1
          call print
          ld hl,t_score
          ld de,50C0h
          ld c,0
          call print
          ld a,(score)
          call put_bcd
          ld a,(score+1)
          call put_bcd
          ld a,(score+2)
          call put_bcd
          call vq_flush
          call fade_in
          call wait_release
          call wait_button
          call wait_release
          call fade_out
          jp title

t_version: db "V8",0
t_new:    db "NEW GAME",0
t_pass:   db "PASSWORD",0
t_cur:    db ">",0
t_enter:  db "ENTER YOUR PASSWORD",0
t_enter2: db "CURSOR KEYS: CHANGE",10,"SPACE: OK    M: BACK",0
t_wrong:  db "WRONG PASSWORD",0
t_over:   db "GAME OVER",0
t_code:   db "YOUR PASSWORD IS",0
t_code2:  db "CODE:",0
t_cont:   db "SPACE: CONTINUE",10,10,"M: TITLE SCREEN",0
t_theend: db "THE END",0
t_score:  db "SCORE ",0
t_story1: db "MEXICO, 1926.",10,10
          db "ARCHEOLOGIST VERA HAS",10
          db "FOUND A LOST TEMPLE",10
          db "DEEP IN THE JUNGLE.",10,10
          db "AS SHE STEPS INSIDE,",10
          db "THE SUN GOES DARK...",0
t_story2: db "XOLOTL, THE DOG GOD,",10
          db "HAS STOLEN THE LIGHT.",10,10
          db "FOUR GODS GUARD THE",10
          db "FOUR SUN STONES.",10,10
          db "WEAR THEIR MASKS.",10
          db "USE THEIR POWERS.",10
          db "BRING BACK THE SUN!",0
t_help:   db "CURSORS  WALK, CLIMB,",10
          db "         DUCK, ENTER",10
          db "SPACE    JUMP",10
          db "M OR N   WHIP",10
          db "1 2 3 4  WEAR A MASK",10
          db "SHIFT    NEXT MASK",10
          db "ESC      PAUSE",10,10
          db "JOYSTICK: A JUMP,",10
          db "B WHIP, UP+B NEXT MASK",0
t_end1:   db "THE MASK OF XOLOTL",10
          db "CRACKS IN TWO.",10,10
          db "A BEAM OF LIGHT CLIMBS",10
          db "FROM THE TEMPLE INTO",10
          db "THE BLACK SKY.",0
t_end2:   db "THE SUN IS BACK!",10,10
          db "VERA PUTS THE MASKS ON",10
          db "THEIR ALTARS, WHERE",10
          db "THEY BELONG.",10,10
          db "SOME TREASURES SHOULD",10
          db "STAY LOST.",10,10
          db "SOME STORIES SHOULDN'T.",0

          include "../build/texts.asm"
          ASSERT $ <= 0C000h
          ds 0C000h-$,0FFh
