; ============================================================
;  Interrupt hook, input scan and PSG player
; ============================================================
hook:     push af
          ld hl,vblcnt
          inc (hl)
          ; ---- input ----
          ld a,15
          out (0A0h),a
          in a,(0A2h)
          and 0BFh
          out (0A1h),a
          ld a,14
          out (0A0h),a
          in a,(0A2h)
          cpl
          and 3Fh
          ld c,a               ; joystick: U D L R A B
          ld a,8
          call krow
          bit 7,a
          jr z,.k1
          set J_RIGHT,c
.k1:      bit 6,a
          jr z,.k2
          set J_DOWN,c
.k2:      bit 5,a
          jr z,.k3
          set J_UP,c
.k3:      bit 4,a
          jr z,.k4
          set J_LEFT,c
.k4:      bit 0,a
          jr z,.k5
          set J_JUMP,c
.k5:      ld a,4
          call krow
          and 0Ch              ; M N
          jr z,.k6
          set J_WHIP,c
.k6:      ld a,5
          call krow
          and 0A0h             ; X Z
          jr z,.k7
          set J_WHIP,c
.k7:      ld a,6
          call krow
          bit 0,a              ; SHIFT
          jr z,.k8
          set J_MASK,c
.k8:      bit 5,a              ; F1
          jr z,.k9
          set J_PAUSE,c
.k9:      ld a,7
          call krow
          bit 2,a              ; ESC
          jr z,.k10
          set J_PAUSE,c
.k10:     ld a,c
          ld (joyraw),a
          xor a
          call krow
          and 1Eh              ; keys 1-4
          ld c,a
          ld a,4
          call krow
          and 80h              ; R
          or c
          ld (keyraw),a
          ; ---- music, 60 ticks per second on every machine ----
          call snd_tick
          ld a,(hz50)
          or a
          jr z,.end
          ld hl,hzcnt
          inc (hl)
          ld a,(hl)
          cp 5
          jr c,.end
          ld (hl),0
          call snd_tick
.end:     pop af
          ret

krow:     ld b,a
          in a,(0AAh)
          and 0F0h
          or b
          out (0AAh),a
          nop
          in a,(0A9h)
          cpl
          ret

; ------------------------------------------------------------
; channel: 0 ptr 2 count 3 length 4 volume 5 instr 6 envpos 7 note
; 8 loop ptr 10 off
; ------------------------------------------------------------
play_song:                     ; A = song number, 0 = silence
          ld (tmp4),a
          di
          ld hl,snd_song
          cp (hl)
          jr z,.same
          ld (hl),a
          or a
          jr z,.off
          dec a
          ld l,a
          ld h,0
          ld d,h
          ld e,l
          add hl,hl
          add hl,de
          add hl,hl            ; *6
          ld a,(curbank)
          push af
          ld a,BANK_MUSIC
          call setbank
          ld de,song_tab
          add hl,de
          ld ix,snd_ch
          ld b,3
.c:       ld e,(hl)
          inc hl
          ld d,(hl)
          inc hl
          ld (ix+0),e
          ld (ix+1),d
          ld (ix+2),1
          ld (ix+3),12
          ld (ix+4),12
          ld (ix+5),0
          ld (ix+6),0
          ld (ix+7),60h
          ld de,16
          add ix,de
          djnz .c
          pop af
          call setbank
          ld a,1
          ld (snd_on),a
.same:    ei
          ret
.off:     ld (snd_on),a
          ei
          ret

sfx:      push hl              ; A = effect
          push de
          push af
          ld a,(sfx_on)
          ld e,a
          pop af
          ld (sfx_on),a
          ld l,a
          ld h,0
          add hl,hl
          ld de,sfx_tab-2
          add hl,de
          di
          ld a,(curbank)
          push af
          ld a,BANK_MUSIC
          call rawbank
          ld e,(hl)
          inc hl
          ld d,(hl)
          ld (sfx_ptr),de
          pop af
          call rawbank
          ei
          pop de
          pop hl
          ret

snd_tick: ld a,BANK_MUSIC
          call rawbank
          ld a,38h             ; tones on, noise off
          ld (psg+7),a
          ld a,(snd_on)
          or a
          jr z,.quiet
          ld ix,snd_ch
          ld iy,psg
          ld c,0
.ch:      push bc
          call snd_chan
          pop bc
          ld de,16
          add ix,de
          inc iy
          inc iy
          inc c
          ld a,c
          cp 3
          jr nz,.ch
          jr .fx
.quiet:   xor a
          ld (psg+8),a
          ld (psg+9),a
          ld (psg+10),a
.fx:      ld a,(sfx_on)
          or a
          jr z,.out
          ld hl,(sfx_ptr)
          ld a,(hl)
          inc hl
          bit 7,a
          jr z,.f1
          xor a
          ld (sfx_on),a
          jr .out
.f1:      ld b,a
          and 15
          ld (psg+10),a
          ld a,(hl)
          inc hl
          ld (psg+4),a
          ld a,(hl)
          inc hl
          ld (psg+5),a
          ld a,(hl)
          inc hl
          ld (sfx_ptr),hl
          bit 6,b
          jr z,.f2
          ld (psg+6),a
.f2:      ld a,(psg+7)
          and 11011011b
          bit 5,b
          jr nz,.f3
          or 4
.f3:      bit 6,b
          jr nz,.f4
          or 20h
.f4:      ld (psg+7),a
.out:     ld hl,psg
          ld b,11
          ld c,0
.o:       ld a,c
          out (0A0h),a
          ld a,(hl)
          cp 0
          inc hl
          bit 3,c              ; skip nothing, keep register 7 port bits
          jr nz,.v
          push af
          ld a,c
          cp 7
          jr nz,.p
          pop af
          and 3Fh
          or 80h
          jr .v
.p:       pop af
.v:       out (0A1h),a
          inc c
          djnz .o
          ld a,(curbank)
          call rawbank
          ret

snd_chan: dec (ix+2)
          jr nz,.env
          ld l,(ix+0)
          ld h,(ix+1)
.next:    ld a,(hl)
          inc hl
          cp 61h
          jr c,.note
          cp 0C0h
          jr c,.len
          cp 0D0h
          jr c,.vol
          cp 0E0h
          jr c,.ins
          ; loop
          ld a,(hl)
          inc hl
          ld h,(hl)
          ld l,a
          jr .next
.len:     sub 80h
          ld (ix+3),a
          jr .next
.vol:     and 15
          ld (ix+4),a
          jr .next
.ins:     and 15
          ld (ix+5),a
          jr .next
.note:    ld (ix+7),a
          ld (ix+0),l
          ld (ix+1),h
          ld a,(ix+3)
          ld (ix+2),a
          ld (ix+6),0
.env:     ld a,(ix+7)
          cp 60h
          jr nz,.play
          ld b,0
          jp .setv
.play:    ld l,(ix+5)          ; instrument
          ld h,0
          add hl,hl
          ld de,ins_tab
          add hl,de
          ld e,(hl)
          inc hl
          ld d,(hl)
          ld a,(de)
          ld (snd_t),a          ; flags
          inc de
          ld l,(ix+6)
          ld h,0
          add hl,de
          ld a,(hl)
          bit 7,a
          jr nz,.hold
          inc (ix+6)
.hold:    and 15
          add a,(ix+4)
          sub 15
          jr nc,.v1
          xor a
.v1:      ld b,a
          ; pitch
          ld l,(ix+7)
          ld h,0
          add hl,hl
          ld de,note_tab
          add hl,de
          ld e,(hl)
          inc hl
          ld d,(hl)
          ld a,(snd_t)
          bit 0,a
          jr z,.nv
          ld a,(ix+6)          ; vibrato
          cp 12
          jr c,.nv
          ld a,(vblcnt)
          and 8
          jr z,.nv
          inc de
          inc de
.nv:      ld a,(snd_t)
          bit 1,a
          jr z,.nk
          ld a,(ix+6)          ; kick: slide down
          rrca
          rrca
          rrca
          ld l,a
          and 1Fh
          ld h,a
          ld a,l
          and 0E0h
          ld l,a
          add hl,de
          ex de,hl
.nk:      ld (iy+0),e
          ld a,d
          and 15
          ld (iy+1),a
          ld a,(snd_t)
          bit 2,a
          jr z,.setv
          ld a,(ix+7)          ; noise drum: note = noise pitch
          and 1Fh
          ld (psg+6),a
          ld a,c
          or a
          ld hl,psg+7
          jr nz,.n1
          ld a,(hl)
          and 11110111b
          or 1
          jr .n3
.n1:      dec a
          jr nz,.n2
          ld a,(hl)
          and 11101111b
          or 2
          jr .n3
.n2:      ld a,(hl)
          and 11011111b
          or 4
.n3:      ld (hl),a
.setv:    ld hl,psg+8
          ld e,c
          ld d,0
          add hl,de
          ld (hl),b
          ret
