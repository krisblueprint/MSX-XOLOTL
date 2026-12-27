; ============================================================
;  Rooms, items, doors, blocks, gates, animated tiles
; ============================================================
; load the data of room (room) into RAM. no drawing
room_data:
          ld a,(curbank)
          push af
          ld a,BANK_ROOMS
          call setbank
          ; clear per-room state
          ld hl,lever
          ld de,lever+1
          ld bc,rflags-lever-1
          ld (hl),0
          ldir
          ld hl,items
          ld de,items+1
          ld bc,noenemy-items-1
          ld (hl),0
          ldir
          ld hl,enemies
          ld de,enemies+1
          ld bc,GEND-enemies-1
          ld (hl),0
          ldir
          ld a,(room)
          ld l,a
          ld h,0
          add hl,hl
          ld de,room_tab
          add hl,de
          ld e,(hl)
          inc hl
          ld d,(hl)
          ex de,hl
          ld a,(hl)
          ld (r_world),a
          inc hl
          ld a,(hl)
          ld (r_bg),a
          inc hl
          ld de,r_exits
          ld bc,4
          ldir
          ld de,TMAP
          ld bc,176
          ldir
          push hl
          ; classes from tiles
          ld hl,TMAP
          ld de,MAP
          ld b,176
.c:       push hl
          ld a,(hl)
          ld hl,tattr
          add a,l
          ld l,a
          jr nc,.c1
          inc h
.c1:      ld a,(hl)
          and 1Fh
          ld (de),a
          pop hl
          inc hl
          inc de
          djnz .c
          pop hl
          ; ---- objects: type,a,b,c ----
.o:       ld a,(hl)
          cp 0FFh
          jr z,.end
          ld b,a
          inc hl
          ld c,(hl)
          inc hl
          ld d,(hl)
          inc hl
          ld e,(hl)
          inc hl
          push hl
          call place_obj       ; B type, C a, D b, E c
          pop hl
          jr .o
.end:     call find_anims
          pop af
          jp setbank

; NZ if bit D of this room's flags is set
flag_test:
          call flag_ptr
          and (hl)
          ret
flag_set: call flag_ptr
          or (hl)
          ld (hl),a
          ret
flag_ptr: push bc
          ld a,(room)
          ld hl,rflags
          add a,l
          ld l,a
          jr nc,.n
          inc h
.n:       ld b,d
          inc b
          ld a,80h
.r:       rlca
          djnz .r
          pop bc
          ret

place_obj:
          ld a,b
          cp 10h
          jp c,.enemy
          cp 20h
          jr c,.turret
          cp 40h
          jp c,.item
          cp 43h
          jr c,.door
          cp 50h
          jr z,.tab
          cp 60h
          jp z,.kd
          cp 70h
          jr z,.boss
          cp 90h
          jr z,.lev
          cp 80h
          ret nz
          ld a,(nplate)
          ld hl,plates
          add a,l
          ld l,a
          jr nc,.p1
          inc h
.p1:      ld (hl),c
          ld hl,nplate
          inc (hl)
          ret
.lev:     ld a,d               ; gates stay open once they were opened
          inc a
          ld (gatebit),a
          push bc
          call flag_test
          pop bc
          ret z
          ld a,1
          ld (gatest),a
          ld a,c
          cp 0FFh
          jp z,set_gates
          ld (lever),a
          ld l,c
          ld h,high TMAP
          ld (hl),T_LEVER1
          jp set_gates
.tab:     ld a,d
          ld (tablet),a
          ret
.boss:    push bc
          call world_bit
          ld hl,stones
          and (hl)
          pop bc
          ret nz
          jp boss_init
.turret:  ld a,(nturret)
          ld l,a
          add a,a
          add a,l
          ld hl,turrets
          add a,l
          ld l,a
          jr nc,.t1
          inc h
.t1:      ld (hl),c
          inc hl
          ld a,b
          and 1
          ld (hl),a
          inc hl
          ld (hl),d            ; phase
          ld hl,nturret
          inc (hl)
          ret
.door:    ld a,(ndoor)
          add a,a
          add a,a
          ld hl,doors
          add a,l
          ld l,a
          jr nc,.d1
          inc h
.d1:      ld (hl),c
          inc hl
          ld (hl),d
          inc hl
          ld (hl),e
          inc hl
          ld a,b
          and 3
          ld (hl),a
          ld hl,ndoor
          inc (hl)
          ret
.kd:      push bc
          call flag_test
          pop bc
          ret z
          ld l,c               ; already opened
          ld h,high MAP
          ld (hl),0
          inc h
          ld (hl),0
          ld a,l
          add a,16
          ld l,a
          ld (hl),0
          dec h
          ld (hl),0
          ret
.item:    push bc
          push de
          call flag_test
          pop de
          pop bc
          ret nz
          ; masks, idols and gems that are owned globally
          ld hl,items
          ld a,8
.i1:      push af
          ld a,(hl)
          or a
          jr z,.i2
          inc hl
          inc hl
          inc hl
          inc hl
          pop af
          dec a
          jr nz,.i1
          ret
.i2:      pop af
          ld a,b
          add a,60h-20h        ; 20h -> tile 96
          ld (hl),a
          inc hl
          ld (hl),c
          inc hl
          ld (hl),d
          push hl
          call owned
          pop hl
          ret z
          dec hl
          dec hl
          ld (hl),0
          ret
.enemy:   ld a,(noenemy)
          or a
          ret nz
          jp enemy_spawn

; A item code tile: NZ if its global flag is already set
owned:    ld a,b
          cp 22h
          jr z,.gem
          cp 28h
          jr z,.idol
          cp 24h
          jr c,.no
          cp 28h
          jr nc,.no
          sub 24h
          ld b,a
          inc b
          ld a,80h
.r:       rlca
          djnz .r
          ld hl,masks
          and (hl)
          ret
.gem:     call world_bit
          ld hl,gems
          and (hl)
          ret
.idol:    call world_bit
          ld hl,idols
          and (hl)
          ret
.no:      xor a
          ret

; ---------------- torches and water ----------------
find_anims:
          ld hl,TMAP
          ld de,anims
          ld b,176
.l:       ld a,(hl)
          cp T_TORCH
          jr z,.y
          cp T_WATER
          jr z,.y
          jr .n
.y:       ld a,(nanim)
          cp 12
          ret z
          inc a
          ld (nanim),a
          ld a,l
          ld (de),a
          inc de
          ld a,(hl)
          ld (de),a
          inc de
.n:       inc l
          djnz .l
          ret

anim_update:
          ld a,(tick)
          and 1
          ret nz
          ld a,(vq_n)
          cp 6
          ret nc
          ld a,(nanim)
          or a
          ret z
          ld c,a
          ld a,(tick)
          rrca
          and 15
          cp c
          ret nc
          add a,a
          ld hl,anims
          add a,l
          ld l,a
          jr nc,.n
          inc h
.n:       ld a,(hl)            ; cell
          inc hl
          ld b,(hl)
          ld l,a
          ld h,high TMAP
          ld a,(hl)
          cp b
          ret nz
          ld a,(tick)
          and 20h
          ld c,a
          ld a,b
          cp T_WATER
          jr z,.water
          ; torch: frame A = page 1 cell, frame B = strip on top of page 1
          ld a,c
          or a
          jp z,cell_restore
          call cmd16
          ld h,0
          call cmd_dst
          ld a,(tick)
          rrca
          and 15
          rlca
          rlca
          rlca
          rlca
          ld (CMD+CMDS.sx),a
          xor a
          ld (CMD+CMDS.sy),a
          inc a
          ld (CMD+CMDS.sy+1),a
          jp vq_add
.water:   ld h,0
          ld a,c
          or a
          ld a,T_WATER
          jp z,cell_tile
          ld a,T_WATER2
          jp cell_tile

; build the torch strip: background + second torch frame
anim_prepare:
          ld ix,anims
          ld a,(nanim)
          or a
          ret z
          ld b,a
          ld c,0               ; strip x
.l:       push bc
          ld a,(ix+1)
          cp T_TORCH
          jr nz,.n
          call cmd16
          ld l,(ix+0)
          ld h,1
          call cmd_dst
          ld a,(CMD+CMDS.dx)
          ld (CMD+CMDS.sx),a
          ld a,l
          and 0F0h
          ld (CMD+CMDS.sy),a
          ld a,3
          ld (CMD+CMDS.sy+1),a
          call .dst
          call vq_add
          call cmd16
          ld a,T_TORCH2
          call cmd_tile
          call .dst
          ld a,98h
          ld (CMD+CMDS.op),a
          call vq_add
.n:       inc ix
          inc ix
          pop bc
          ld a,c
          add a,16
          ld c,a
          djnz .l
          ret
.dst:     ld a,c
          ld (CMD+CMDS.dx),a
          xor a
          ld (CMD+CMDS.dy),a
          inc a
          ld (CMD+CMDS.dy+1),a
          ret

; ---------------- drawing ----------------
; build page 1, copy it to page 0 and add the moving parts
room_draw:
          ld l,0
.l:       ld h,high TMAP
          ld a,(hl)
          push hl
          or a
          jr z,.bg
          call attr
          bit 6,a              ; dynamic: background only
          jr nz,.bg
          bit 7,a
          jr z,.solid
          push hl
          call cell_bg
          pop hl
.solid:   ld h,high TMAP
          ld a,(hl)
          ld h,1
          call cell_tile
          jr .n
.bg:      call cell_bg
.n:       pop hl
          inc l
          ld a,l
          cp 176
          jr nz,.l
          call anim_prepare
          call show_page
; draw all dynamic tiles, items on the visible page
draw_dyn: ld l,0
.l:       ld h,high TMAP
          ld a,(hl)
          push hl
          call attr
          bit 6,a
          jr z,.n
          call dyn_cell
.n:       pop hl
          inc l
          ld a,l
          cp 176
          jr nz,.l
          ld ix,items
          ld b,8
.i:       ld a,(ix+0)
          or a
          jr z,.i1
          ld l,(ix+1)
          push af
          ld h,1               ; on the clean page too, gods fly over it
          call cell_tile
          pop af
          ld h,0
          call cell_tile
.i1:      ld de,4
          add ix,de
          djnz .i
          ret

attr:     push hl              ; A = tile -> attribute
          ld hl,tattr
          add a,l
          ld l,a
          jr nc,.n
          inc h
.n:       ld a,(hl)
          pop hl
          ret

; redraw dynamic cell L on page 0
dyn_cell: push hl
          call cell_restore
          pop hl
          ld h,high TMAP
          ld a,(hl)
          or a
          ret z
          cp T_GATE
          jr z,.g
          cp T_GATEI
          jr z,.gi
          cp T_PLATE0
          jr z,.p
          jr .d
.g:       ld a,(gatest)
          or a
          ret nz
          ld a,T_GATE
          jr .d
.gi:      ld a,(gatest)
          or a
          ld a,T_GATE
          jr nz,.d
          ld a,T_GATEI
          jr .d
.p:       ld h,high MAP
          ld a,(gatewant)
          and 2
          ld a,T_PLATE0
          jr z,.d
          ld a,T_PLATE1
.d:       ld h,0
          jp cell_tile

; ---------------- key door, cracked wall, lever ----------------
open_kdoor:                    ; A = any cell of the door
          ld l,a
          ld h,high TMAP
          ld a,(hl)
          cp T_KDOOR
          jr z,.top
          ld a,l
          sub 16
          ld l,a
.top:     push hl
          ; find its flag bit in the object list
          ld a,(curbank)
          push af
          ld a,BANK_ROOMS
          call setbank
          ld c,l
          ld a,(room)
          ld l,a
          ld h,0
          add hl,hl
          ld de,room_tab
          add hl,de
          ld e,(hl)
          inc hl
          ld d,(hl)
          ld hl,182
          add hl,de
.s:       ld a,(hl)
          cp 0FFh
          jr z,.sx
          cp 60h
          jr nz,.sn
          inc hl
          ld a,(hl)
          dec hl
          cp c
          jr nz,.sn
          inc hl
          inc hl
          ld d,(hl)
          call flag_set
          jr .sx
.sn:      ld de,4
          add hl,de
          jr .s
.sx:      pop af
          call setbank
          pop hl
          call clear_cell
          ld a,l
          add a,16
          ld l,a
          call clear_cell
          ld a,S_DOOR
          jp sfx

; cell L becomes empty and is redrawn. keeps L
clear_cell:
          ld h,high TMAP
          ld (hl),0
          dec h
          ld (hl),0
          push hl
          call cell_restore
          pop hl
          ret

break_cell:
          ld l,a
          call clear_cell
          ld a,S_BREAK
          jp sfx

flip_lever:
          ld h,high TMAP
          ld a,(hl)
          cp T_LEVER0
          ret nz
          ld (hl),T_LEVER1
          ld a,1
          ld (lever),a
          push hl
          call dyn_cell
          pop hl
          ld a,S_GATE
          jp sfx

; ---------------- plates and gates ----------------
plates_update:
          ld a,(nplate)
          or a
          ld c,0               ; C = plates down?
          jr z,.st
          ld b,a
          ld c,2
          ld hl,plates
.l:       ld e,(hl)
          inc hl
          push hl
          ld l,e
          ld h,high MAP
          ld a,(hl)
          cp C_BLOCK
          jr z,.down
          ; Vera on it?
          ld a,(py+1)
          add a,23
          ld d,a
          and 0F0h
          ld d,a
          ld a,l
          and 0F0h
          cp d
          jr nz,.up
          ld a,l
          rlca
          rlca
          rlca
          rlca
          and 0F0h             ; plate x
          sub 12
          ld d,a
          ld a,(px+1)
          sub d
          cp 25
          jr c,.down
.up:      ld c,0
.down:    pop hl
          djnz .l
.st:      ld a,(gatewant)
          cp c
          jr z,.same
          ld a,c
          ld (gatewant),a
          ld a,(nplate)        ; redraw the plates
          ld b,a
          ld hl,plates
.r:       ld a,(hl)
          inc hl
          push hl
          push bc
          ld l,a
          ld h,high MAP
          ld a,(hl)
          cp C_BLOCK
          call nz,dyn_cell
          pop bc
          pop hl
          djnz .r
          ld a,S_GATE
          call sfx
.same:    ld a,(gatest)
          or a
          ret nz
          ld a,(gatewant)
          rrca
          and 1
          ld b,a
          ld a,(lever)
          or b
          ld b,a
          ld a,(gatest)
          cp b
          ret z
          ; do not close a gate on top of Vera
          ld a,(gatest)
          push af
          ld a,b
          ld (gatest),a
          call set_gates
          call in_gate
          jr z,.ok
          pop af
          ld (gatest),a
          jp set_gates
.ok:      pop af
          ld a,(gatebit)
          dec a
          ld d,a
          call flag_set
draw_gates:
          ld l,0
.l:       ld h,high TMAP
          ld a,(hl)
          cp T_GATE
          jr z,.d
          cp T_GATEI
          jr nz,.n
.d:       push hl
          call dyn_cell
          pop hl
.n:       inc l
          ld a,l
          cp 176
          jr nz,.l
          ret

; NZ if Vera overlaps a gate cell that is solid
in_gate:  ld b,3
          ld a,(py+1)
          add a,5
          ld d,a
.l:       push bc
          ld a,(px+1)
          add a,3
          ld e,a
          call tile_at
          cp C_GATE
          jr z,.y
          call e_right
          call tile_at
          cp C_GATE
          jr z,.y
          ld a,d
          add a,9
          ld d,a
          pop bc
          djnz .l
          xor a
          ret
.y:       pop bc
          or 1
          ret

; write the solidity of all gates into MAP
set_gates:
          ld l,0
.l:       ld h,high TMAP
          ld a,(hl)
          cp T_GATE
          jr z,.a
          cp T_GATEI
          jr nz,.n
          ld a,(gatest)
          xor 1
          jr .s
.a:       ld a,(gatest)
.s:       or a
          ld a,C_GATE
          jr z,.w
          xor a
.w:       ld h,high MAP
          ld (hl),a
.n:       inc l
          ld a,l
          cp 176
          jr nz,.l
          ret

; ---------------- pushed blocks ----------------
start_mover:                   ; C from, B to, A direction (0 r, 1 l, 2 down)
          ld (mv_dir),a
          ld a,c
          ld (mv_from),a
          ld a,b
          ld (mv_to),a
          xor a
          ld (mv_pos),a
          inc a
          ld (mv_on),a
          ld l,b               ; the target is solid at once
          ld h,high MAP
          ld (hl),C_BLOCK
          ld a,S_PUSH
          jp sfx

mover_update:
          ld a,(mv_on)
          or a
          ret z
          ld a,(mv_pos)
          ld c,a
          ld b,2
          ld a,(mv_dir)
          cp 2
          jr nz,.sp
          ld b,4
          jr .mv
.sp:      ld a,(tick)          ; one step every other tick
          and 1
          ret nz
.mv:      ld a,c
          add a,b
          ld (mv_pos),a
          ; restore the old place, draw the new one
          ld a,(mv_from)
          ld l,a
          push hl
          call cell_restore
          ld a,(mv_to)
          ld l,a
          call cell_restore
          call cmd16
          ld a,T_BLOCK
          call cmd_tile
          pop hl
          ld h,0
          call cmd_dst
          ld a,(mv_pos)
          ld c,a
          ld a,(mv_dir)
          or a
          jr nz,.l
          ld a,(CMD+CMDS.dx)
          add a,c
          ld (CMD+CMDS.dx),a
          jr .go
.l:       dec a
          jr nz,.d
          ld a,(CMD+CMDS.dx)
          sub c
          ld (CMD+CMDS.dx),a
          jr .go
.d:       ld a,(CMD+CMDS.dy)
          add a,c
          ld (CMD+CMDS.dy),a
.go:      call vq_add
          ld a,(mv_pos)
          cp 16
          ret c
          ; arrived
          ld a,(mv_from)
          ld l,a
          call .leave
          ld a,(mv_to)
          ld l,a
          ld h,high TMAP
          ld a,(hl)
          cp T_WATER           ; a block fills shallow water
          push hl
          ld b,a
          ld a,(mv_dir)
          pop hl
          ld h,high TMAP
          ld a,(hl)
          cp T_PLATE0
          jr z,.keep
          ld (hl),T_BLOCK
.keep:    xor a
          ld (mv_on),a
          ; fall?
          ld a,l
          cp 160
          ret nc
          add a,16
          ld b,a
          ld c,l
          push hl
          ld l,b
          ld h,high MAP
          ld a,(hl)
          pop hl
          or a
          jr z,.fall
          cp C_PLATE
          jr z,.fall
          cp C_WATER
          jr z,.fall
          cp C_SPIKE
          ret nz
.fall:    ld a,2
          jp start_mover
; cell L is no longer a block; a plate shows again
.leave:   ld h,high TMAP
          ld a,(hl)
          cp T_PLATE0
          ld c,C_PLATE
          jr z,.w
          ld (hl),0
          ld c,0
.w:       ld h,high MAP
          ld (hl),c
          push hl
          call dyn_cell
          pop hl
          ret

; ---------------- items ----------------
items_update:
          ld a,(p_state)
          ld ix,items
          ld b,8
.l:       push bc
          ld a,(ix+0)
          or a
          jr z,.n
          ld a,(ix+3)          ; timed drops
          or a
          jr z,.t
          dec a
          ld (ix+3),a
          jr nz,.t
          call .remove
          jr .n
.t:       ld a,(ix+1)
          rlca
          rlca
          rlca
          rlca
          and 0F0h
          sub 10
          ld c,a
          ld a,(px+1)
          sub c                ; |dx| test
          cp 21
          jr nc,.n
          ld a,(ix+1)
          and 0F0h
          ld c,a
          ld a,(py+1)
          add a,24
          sub c                ; feet - item top : 1..36
          jr z,.n
          cp 36
          jr nc,.n
          call .take
.n:       ld de,4
          add ix,de
          pop bc
          djnz .l
          ret

.remove:  ld (ix+0),0
          ld l,(ix+1)
          call cell_bg
          ld l,(ix+1)
          jp dyn_cell

.take:    ld a,(ix+0)
          sub 96
          cp 11
          ret nc
          ld c,a
          ld a,(ix+2)
          cp 0FFh
          jr z,.nf
          ld d,a
          push bc
          call flag_set
          pop bc
.nf:      push bc
          call .remove
          pop bc
          ld a,S_PICK
          call sfx
          ld a,c
          or a
          jr nz,.k1
          ld hl,keys
          inc (hl)
          ld de,0100h
          jp add_score
.k1:      dec a
          jr nz,.k2
          ld b,3               ; heart
.heal:    ld a,(maxlife)
          ld c,a
          ld a,(life)
          add a,b
          cp c
          jr c,.h1
          ld a,c
.h1:      ld (life),a
          ld de,0050h
          jp add_score
.k2:      dec a
          jr nz,.k3
          call world_bit       ; jade gem: more life
          ld hl,gems
          or (hl)
          ld (hl),a
          ld hl,maxlife
          inc (hl)
          ld a,(hl)
          ld (life),a
          ld a,TXT_GEM
          jr .msg
.k3:      dec a
          jr nz,.k4
          ld b,16
          jr .heal
.k4:      cp 5
          jr nc,.k5
          ld b,a               ; 1..4 = mask
          ld (p_mask),a
          ld a,80h
.r:       rlca
          djnz .r
          ld hl,masks
          or (hl)
          ld (hl),a
          ld a,EV_MASK
          ld (gevent),a
          ld a,(p_mask)
          add a,TXT_MASK1-1
          ld (evarg),a
          ld de,1000h
          jp add_score
.k5:      sub 5
          jr nz,.k6
          call world_bit
          ld hl,idols
          or (hl)
          ld (hl),a
          ld a,TXT_IDOL
.msg:     ld (evarg),a
          ld a,EV_TEXT
          ld (gevent),a
          ld de,0500h
          jp add_score
.k6:      dec a
          jr nz,.k7
          ld de,0500h          ; golden idol = points
          jp add_score
.k7:      ld a,EV_STONE        ; sun stone
          ld (gevent),a
          ld de,5000h
; DE = BCD points
add_score:
          ld hl,score+2
          ld a,(hl)
          add a,e
          daa
          ld (hl),a
          dec hl
          ld a,(hl)
          adc a,d
          daa
          ld (hl),a
          dec hl
          ld a,(hl)
          adc a,0
          daa
          ld (hl),a
          ld b,a
          ld a,(nextlife)
          ld c,a
          ld a,b
          cp c
          ret c
          ret z
          ld a,c
          add a,2
          daa
          ld (nextlife),a
          ld hl,lives
          ld a,(hl)
          cp 9
          ret nc
          inc (hl)
          ret

; drop a heart at cell L (called when an enemy dies)
drop_item:
          ld h,high MAP
          ld a,(hl)
          inc h
          or (hl)
          ret nz
          ld e,l
          ld hl,items
          ld b,8
.l:       ld a,(hl)
          or a
          jr z,.f
          inc hl
          inc hl
          inc hl
          inc hl
          djnz .l
          ret
.f:       ld (hl),T_HEART
          inc hl
          ld (hl),e
          inc hl
          ld (hl),0FFh
          inc hl
          ld (hl),250
          ld l,e
          ld h,1
          ld a,T_HEART
          call cell_tile
          ld h,0
          ld a,T_HEART
          jp cell_tile
