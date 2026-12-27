; ============================================================
;  VDP helpers and command queue
; ============================================================

setbank:  ld (curbank),a
; map bank A without remembering it (interrupt). keeps all registers
rawbank:  push af
          add a,a
          ld (MAP_8000),a
          inc a
          ld (MAP_A000),a
          pop af
          ret

; A = VRAM bit 16, HL = address -> ready for writing to port 98h
vram_w:   rlc h
          rla
          rlc h
          rla
          srl h
          srl h
          di
          out (99h),a
          ld a,14|80h
          out (99h),a
          ld a,l
          out (99h),a
          ld a,h
          or 40h
          out (99h),a
          ei
          ret

; carry set while the command engine is busy
vdp_ce:   di
          VREG 15,2
          in a,(99h)
          ld b,a
          VREG 15,0
          ei
          ld a,b
          rra
          ret

vq_pump:  ld a,(vq_n)
          or a
          ret z
          call vdp_ce
          ret c
          ld a,(vq_tail)
          call vq_addr
          di
          VREG 17,32
          ld bc,0F9Bh
          otir
          ei
          ld a,(vq_tail)
          inc a
          and 31
          ld (vq_tail),a
          ld hl,vq_n
          dec (hl)
          ret

vq_addr:  ld l,a
          ld h,0
          add hl,hl
          add hl,hl
          add hl,hl
          add hl,hl
          ld de,VQ
          add hl,de
          ret

; queue the command in CMD
vq_add:   push hl
          push de
          push bc
.w:       call vq_pump
          ld a,(vq_n)
          cp 31
          jr nc,.w
          ld a,(vq_head)
          call vq_addr
          ex de,hl
          ld hl,CMD
          ld bc,15
          ldir
          ld a,(vq_head)
          inc a
          and 31
          ld (vq_head),a
          ld hl,vq_n
          inc (hl)
          call vq_pump
          pop bc
          pop de
          pop hl
          ret

vq_flush: call vq_pump
          ld a,(vq_n)
          or a
          jr nz,vq_flush
.w:       call vdp_ce
          jr c,.w
          ret

; prepare CMD for a 16x16 copy. clears high bytes
cmd16:    push hl
          ld hl,16
          ld (CMD+CMDS.nx),hl
          ld (CMD+CMDS.ny),hl
          xor a
          ld (CMD+CMDS.sx+1),a
          ld (CMD+CMDS.dx+1),a
          ld (CMD+CMDS.clr),a
          ld (CMD+CMDS.arg),a
          ld a,0D0h
          ld (CMD+CMDS.op),a
          pop hl
          ret

; destination = cell L on page H (0/1)
cmd_dst:  ld a,l
          rlca
          rlca
          rlca
          rlca
          and 0F0h
          ld (CMD+CMDS.dx),a
          ld a,l
          and 0F0h
          add a,PLAYY
          ld (CMD+CMDS.dy),a
          ld a,h
          ld (CMD+CMDS.dy+1),a
          ret

; source = tile A on page 2
cmd_tile: push af
          rlca
          rlca
          rlca
          rlca
          and 0F0h
          ld (CMD+CMDS.sx),a
          pop af
          and 0F0h
          ld (CMD+CMDS.sy),a
          ld a,2
          ld (CMD+CMDS.sy+1),a
          ret

; clean cell L of page 1 from the background picture on page 3
cell_bg:  call cmd16
          ld h,1
          call cmd_dst
          ld a,(CMD+CMDS.dx)
          ld (CMD+CMDS.sx),a
          ld a,l
          and 0F0h
          ld (CMD+CMDS.sy),a
          ld a,3
          ld (CMD+CMDS.sy+1),a
          jp vq_add

; restore cell L of the visible page from the clean page 1
cell_restore:
          call cmd16
          ld h,0
          call cmd_dst
          ld a,(CMD+CMDS.dx)
          ld (CMD+CMDS.sx),a
          ld a,(CMD+CMDS.dy)
          ld (CMD+CMDS.sy),a
          ld a,1
          ld (CMD+CMDS.sy+1),a
          jp vq_add

; draw tile A on cell L, page H (transparent or solid by attribute)
cell_tile:
          push af
          call cmd16
          call cmd_dst
          pop af
          push af
          call cmd_tile
          pop af
          push hl
          ld hl,tattr
          add a,l
          ld l,a
          jr nc,.n
          inc h
.n:       bit 7,(hl)
          pop hl
          jr z,.go
          ld a,98h             ; LMMM, TIMP
          ld (CMD+CMDS.op),a
.go:      jp vq_add

; fill rectangle: D=x E=y B=w C=h A=colour (visible page, LMMV)
fill:     ld (CMD+CMDS.clr),a
          xor a
          ld (CMD+CMDS.dx+1),a
          ld (CMD+CMDS.dy+1),a
          ld (CMD+CMDS.nx+1),a
          ld (CMD+CMDS.ny+1),a
          ld (CMD+CMDS.arg),a
          ld a,d
          ld (CMD+CMDS.dx),a
          ld a,e
          ld (CMD+CMDS.dy),a
          ld a,b
          or a
          jr nz,.n
          ld a,1
          ld (CMD+CMDS.nx+1),a
          xor a
.n:       ld (CMD+CMDS.nx),a
          ld a,c
          ld (CMD+CMDS.ny),a
          ld a,80h
          ld (CMD+CMDS.op),a
          jp vq_add

; copy the whole playfield page 1 -> page 0
show_page:
          ld hl,.c
          ld de,CMD
          ld bc,15
          ldir
          jp vq_add
.c:       dw 0,256+PLAYY,0,PLAYY,256,176
          db 0,0,0D0h

; ------------------------------------------------------------
; palette: palram holds the target; A = level 0..7
; ------------------------------------------------------------
pal_level:
          ld c,a
          di
          VREG 16,0
          ei
          ld hl,palram
          ld b,32
.l:       ld a,(hl)
          push bc
          ld e,a
          rrca
          rrca
          rrca
          rrca
          and 7
          call .sc
          rlca
          rlca
          rlca
          rlca
          ld d,a
          ld a,e
          and 7
          call .sc
          or d
          pop bc
          out (9Ah),a
          inc hl
          djnz .l
          ret
.sc:      push hl              ; A*(C+1)/8
          ld h,0
          ld l,a
          ld b,c
          inc b
          xor a
.m:       add a,l
          djnz .m
          rrca
          rrca
          rrca
          and 7
          pop hl
          ret

pal_black:
          di
          VREG 16,0
          ei
          ld b,32
          xor a
.l:       out (9Ah),a
          nop
          djnz .l
          ret

fade_out: ld b,7
.l:       push bc
          call wait1
          call wait1
          pop bc
          push bc
          ld a,b
          dec a
          call pal_level
          pop bc
          djnz .l
          call wait1
          jp pal_black

fade_in:  ld b,0
.l:       push bc
          call wait1
          call wait1
          pop bc
          push bc
          ld a,b
          call pal_level
          pop bc
          inc b
          ld a,b
          cp 8
          jr nz,.l
          ret

; simple one-frame wait
wait1:    push hl
          ld hl,vblcnt
          ld a,(hl)
.w:       cp (hl)
          jr z,.w
          pop hl
          ret

; ------------------------------------------------------------
; unpack asset A into VRAM.  asset table: first chunk, count,
; vram bit16, vram address
; ------------------------------------------------------------
load_asset:
          ld l,a
          ld a,(curbank)
          push af
          ld h,0
          ld d,h
          ld e,l
          add hl,hl
          add hl,hl
          add hl,de            ; *5
          ld de,asset_tab
          add hl,de
          ld de,la_chunk
          ld bc,5
          ldir
.l:       ld a,(la_chunk)
          ld l,a
          inc a
          ld (la_chunk),a
          ld h,0
          ld d,h
          ld e,l
          add hl,hl
          add hl,hl
          add hl,de            ; *5
          ld de,chunk_tab
          add hl,de
          ld a,(hl)
          inc hl
          call setbank
          ld e,(hl)
          inc hl
          ld d,(hl)
          inc hl
          ld c,(hl)
          inc hl
          ld b,(hl)            ; raw length
          push bc
          ex de,hl
          ld de,ZBUF
          call dzx0_standard
          ld a,(la_hi)
          ld hl,(la_addr)
          call vram_w
          pop bc
          ld hl,(la_addr)
          add hl,bc
          ld (la_addr),hl
          jr nc,.nc
          ld hl,la_hi
          inc (hl)
.nc:      ld hl,ZBUF
          ld e,b
          ld a,c
          or a
          jr z,.b0
          inc e
.b0:      ld b,a
          ld c,98h
.o:       otir
          dec e
          jr nz,.o
          ld hl,la_n
          dec (hl)
          jr nz,.l
          pop af
          jp setbank
