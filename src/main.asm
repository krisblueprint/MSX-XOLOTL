; ============================================================
;  THE MASK OF XOLOTL - MSX2 - 2026
;  Assemble with sjasmplus:  sjasmplus src/main.asm
;  ASCII8 mapper, 128 KB VRAM
; ============================================================
          OUTPUT "build/xolotl.rom"
          include "defs.asm"
          include "../build/gfx.inc"     ; colours, banks, asset numbers

          org 4000h
          db "AB"
          dw start,0,0,0,0,0,0
          db "THE MASK OF XOLOTL 1.0",0

start:    di
          im 1
          ld sp,0F380h
          ld a,1               ; second half of the fixed code
          ld (MAP_6000),a
          ; page 2 to the slot of this cartridge
          call RSLREG
          rrca
          rrca
          and 3
          ld c,a
          ld b,0
          ld hl,EXPTBL
          add hl,bc
          ld a,(hl)
          and 80h
          or c
          ld c,a
          inc hl
          inc hl
          inc hl
          inc hl
          ld a,(hl)
          and 0Ch
          or c
          ld h,80h
          call ENASLT
          di
          ld hl,0C000h
          ld de,0C001h
          ld bc,RAMP-0C000h
          ld (hl),0
          ldir
          ld a,1
          call setbank
          xor a
          ld (CLIKSW),a
          ld a,(002Dh)         ; MSX1? then stop politely
          or a
          jr nz,.msx2
          ld hl,.no
.pm:      ld a,(hl)
          or a
          jr z,$
          call 00A2h
          inc hl
          jr .pm
.no:      db "MSX2 REQUIRED",0
.msx2:    ld a,5
          call CHGMOD
          di
          ld a,(RG9SAV)
          and 2
          ld (hz50),a
          jr nz,.pal
          ld a,(002Bh)         ; country byte: 50 Hz machine?
          and 80h
          jr z,.pal
          ld a,2
          ld (hz50),a
.pal:     ld a,(hz50)
          or 80h
          out (99h),a          ; 212 lines
          ld a,9|80h
          out (99h),a
          VREG 1,62h           ; screen on, 16x16 sprites
          VREG 7,0
          VREG 8,28h           ; colour 0 is a real colour
          VREG 5,0EFh
          VREG 11,0
          VREG 6,0Fh
          VREG 2,1Fh
          ld a,0C3h
          ld (HTIMI),a
          ld hl,hook
          ld (HTIMI+1),hl
          ld hl,1234h
          ld (seed),hl
          ei
          call pal_black
          ; clear the first page and the sprites
          call spr_hide
          call clear_screen
          call vq_flush
          ld a,A_FONT
          call load_asset
          call spr_init
          jp title

clear_screen:
          ld de,0
          ld b,0
          ld c,212
          xor a
          call fill
          jp vq_flush

; ------------------------------------------------------------
new_game: ; masks/stones/gems are already set (0 or from password)
          ld sp,0F380h
          ld hl,0
          ld (score),hl
          xor a
          ld (score+2),a
          ld (keys),a
          ld (idols),a
          ld (p_mask),a
          ld a,2
          ld (nextlife),a
          ld a,3
          ld (lives),a
          ld hl,rflags
          ld de,rflags+1
          ld bc,63
          ld (hl),0
          ldir
          ld a,(gems)
          ld b,8
          ld c,10
.g:       rrca
          jr nc,.g1
          inc c
.g1:      djnz .g
          ld a,c
          ld (maxlife),a
          ld (life),a
          ld a,START_ROOM
          ld c,START_CELL
          ld b,a
          ld a,(masks)
          or a
          ld a,b
          jr z,.r
          ld a,HUB_ROOM
          ld c,HUB_CELL
.r:       ld (room),a
          ld a,0FFh
          ld (curworld),a
          ld (curbg),a
          ld a,c
          call cell_to_xy
          xor a
          ld (p_dir),a
          ld (p_state),a
          jr enter_game

; A = cell of Vera's feet -> px,py, no speed
cell_to_xy:
          ld b,a
          rlca
          rlca
          rlca
          rlca
          and 0F0h
          ld h,a
          ld l,0
          ld (px),hl
          ld a,b
          and 0F0h
          sub 8
          ld h,a
          ld (py),hl
          ld hl,0
          ld (p_vy),hl
          ret

enter_game:
          call spr_hide
          call fade_out
          call clear_screen
          call hud_draw
          call room_enter
game_loop:
          call wait_tick
          call spr_flush
          call spr_upload
          call read_input
          call game_logic
          call vq_pump
          ld a,(hz50)
          or a
          jr z,.n50
          ld a,(tick50)
          inc a
          ld (tick50),a
          cp 5
          jr c,.n50
          xor a
          ld (tick50),a
          ld (joyp),a
          ld (keyp),a
          ld a,(gevent)
          or a
          call z,game_logic
.n50:     call vq_pump
          call build_sat
          call vq_pump
          ld a,(gevent)
          or a
          jr z,game_loop
          call do_event
          jr game_loop

wait_tick:
          ld a,(sprflag)
          ld b,a
.w:       push bc
          call vq_pump
          pop bc
          ld a,(vblcnt)
          cp b
          jr z,.w
          ld (sprflag),a
          ret

read_input:
          ld a,(joyraw)
          ld c,a
          ld a,(joyold)
          cpl
          and c
          ld (joyp),a
          ld a,c
          ld (joyold),a
          ld (joy),a
          ld a,(keyraw)
          ld c,a
          ld a,(keyold)
          cpl
          and c
          ld (keyp),a
          ld a,c
          ld (keyold),a
input_done:
          ld a,(joyp)
          bit J_PAUSE,a
          ret z
pause:    ld a,(snd_on)
          push af
          xor a
          ld (snd_on),a
          ld a,TXT_PAUSE
          call message_open
          ld a,(curbank)
          push af
          ld a,BANK_TEXT
          call setbank
          ld hl,t_code2
          ld de,8450h
          ld c,0
          call print
          ld de,0BC50h
          call show_pw
          pop af
          call setbank
          call vq_flush
.l:       call wait1
          ld a,(keyraw)
          bit 7,a
          jr nz,.retry
          ld a,(joyraw)
          and 0B0h
          jr nz,.l
.l2:      call wait1
          ld a,(keyraw)
          bit 7,a
          jr nz,.retry
          ld a,(joyraw)
          and 0B0h
          jr z,.l2
          jr .out
.retry:   ld a,EV_RETRY
          ld (gevent),a
.out:     call wait_release
          call show_page
          call vq_flush
          call draw_dyn
          pop af
          ld (snd_on),a
          xor a
          ld (joyp),a
          ld (joy),a
          ret

message_open:
          jp message.open

; ------------------------------------------------------------
; one tick of the game (1/60 s). no hardware access except
; the VDP command queue and sound effects
; ------------------------------------------------------------
game_logic:
          ld hl,tick
          inc (hl)
          call player_update
          ld a,(gevent)
          or a
          ret nz
          call action_update
          call plates_update
          call mover_update
          call items_update
          ld a,(gevent)
          or a
          ret nz
          call enemies_update
          call shots_update
          call turrets_update
          call boss_update
          call anim_update
          jp hud_update

; ------------------------------------------------------------
do_event: ld a,(gevent)
          ld b,a
          xor a
          ld (gevent),a
          ld a,b
          dec a
          jp z,ev_room
          dec a
          jp z,ev_dead
          dec a
          jp z,ev_door
          dec a
          jp z,ev_text
          dec a
          jp z,ev_hazard
          dec a
          jp z,ending
          dec a
          jp z,ev_stone
          dec a
          jp z,ev_mask
          dec a
          jp z,ev_retry
          ret

ev_room:  ld a,(evarg)
          ld (room),a
          ld a,(evarg+1)
          ld (px+1),a
          ld a,(evarg+2)
          ld (py+1),a
          xor a
          ld (px),a
          ld (py),a
          ld (p_force),a
          ld (p_atk),a
room_enter:
          ld a,(px+1)
          ld (ent_x),a
          ld (safe_x),a
          ld a,(py+1)
          ld (ent_y),a
          ld (safe_y),a
          ld a,(p_state)
          ld (ent_st),a
          ld a,(p_mask)
          ld (ent_mask),a
          ld a,50
          ld (p_grace),a
room_load:
          call room_data
          call vq_flush
          call spr_hide
          ld a,(r_world)
          ld b,a
          ld a,(curworld)
          cp b
          jr nz,.world
          ld a,(r_bg)
          ld b,a
          ld a,(curbg)
          cp b
          call nz,load_bg
          call room_draw
          jr .done
.world:   call fade_out
          call load_world
          call room_draw
          call hud_name
          call vq_flush
          call fade_in
.done:    ; music: boss tune or the tune of the world
          ld a,(b_on)
          or a
          ld a,SONG_BOSS
          jr nz,.m
          ld a,(r_world)
          add a,SONG_W1
.m:       call play_song
          ld a,(vblcnt)
          ld (sprflag),a
          jp build_sat

load_world:
          ld a,(r_world)
          ld (curworld),a
          ld l,a               ; palette
          ld h,0
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          ld de,pal_tab
          add hl,de
          ld de,palram
          ld bc,32
          ldir
          ld a,(r_world)       ; tiles + boss
          ld b,a
          add a,a
          add a,a
          add a,A_WORLD
          push af
          call load_asset
          pop af
          inc a
          call load_asset
load_bg:  ld a,(r_bg)
          ld (curbg),a
          ld a,(r_world)
          add a,a
          add a,a
          ld b,a
          ld a,(r_bg)
          add a,b
          add a,A_WORLD+2
          jp load_asset

hud_draw: ld a,A_HUD
          call load_asset
          jp hud_reset

ev_door:  call spr_hide
          ld a,S_DOOR
          call sfx
          ld a,(evarg)
          ld (room),a
          ld a,(evarg+1)
          call cell_to_xy
          xor a
          ld (p_state),a
          ld a,0FFh            ; always fade through a door
          ld (curworld),a
          jp room_enter

ev_text:  ld a,(evarg)
          call message
          jp back_in

ev_mask:  xor a
          call play_song
          ld a,SONG_FAN
          call play_song
          ld a,(evarg)
          call message
          call back_in.m
back_in:  ld a,(vblcnt)
          ld (sprflag),a
          xor a
          ld (joyold),a
          jp build_sat
.m:       ld a,(r_world)
          add a,SONG_W1
          jp play_song

ev_hazard:
          ld a,(p_inv)         ; just hurt: no second punishment
          ld hl,cheat
          or (hl)
          ld c,2
          jr z,.c
          ld c,0
.c:       call lose_life
          ld a,S_HURT
          call sfx
          ld a,(gevent)
          or a
          jr z,.alive
          xor a                ; that was the last bit of life
          ld (gevent),a
          jp ev_dead
.alive:   ld a,(safe_x)
          ld (px+1),a
          ld a,(safe_y)
          ld (py+1),a
          xor a
          ld (px),a
          ld (py),a
          ld (p_vy),a
          ld (p_vy+1),a
          ld (p_state),a
          ld (p_force),a
          ld (p_atk),a
          ld a,75
          ld (p_inv),a
          ld a,30              ; stand still for a moment
          ld (p_lock),a
          ret

ev_retry: ld hl,life
          ld a,(hl)
          dec a
          jr z,restart_room
          ld (hl),a
restart_room:
          ld a,(ent_x)
          ld (px+1),a
          ld a,(ent_y)
          ld (py+1),a
          xor a
          ld (px),a
          ld (py),a
          ld (p_vy),a
          ld (p_vy+1),a
          ld (p_force),a
          ld (p_atk),a
          ld a,(ent_st)
          ld (p_state),a
          ld a,(ent_mask)
          ld (p_mask),a
          ld a,75
          ld (p_inv),a
          jp room_enter

ev_dead:  xor a
          call play_song
          ld b,50
.w:       push bc
          call wait1
          call vq_pump
          pop bc
          djnz .w
          ld a,(maxlife)
          ld (life),a
          ld hl,lives
          dec (hl)
          jr nz,restart_room
          jp game_over

; a god was beaten: back to the temple with a new sun stone
ev_stone: call world_bit
          ld hl,stones
          or (hl)
          ld (hl),a
          ld a,(maxlife)
          ld (life),a
          ld a,(r_world)
          cp 4
          jp z,ending
          xor a
          call play_song
          ld a,SONG_FAN
          call play_song
          ld a,(r_world)
          add a,TXT_STONE1
          call message
          ld a,HUB_ROOM
          ld (room),a
          ld a,HUB_CELL
          call cell_to_xy
          xor a
          ld (p_state),a
          jp room_enter

          include "vdp.asm"
          include "dzx0.asm"
          include "sound.asm"
          include "player.asm"
          include "room.asm"
          include "enemy.asm"
          include "boss.asm"
          include "sprites.asm"
          include "hud.asm"
          include "../build/tables.asm"
; never executed: bank-switch instructions that let emulators which
; count them (openMSX, blueMSX) recognise the ASCII8 mapper
mapper_hint:
          DUP 12
          ld (MAP_6000),a
          ld (MAP_A000),a
          EDUP
fixed_end:
          ASSERT $ <= 8000h
          ds 8000h-$,0FFh

          include "title.asm"
          include "../build/banks.asm"
