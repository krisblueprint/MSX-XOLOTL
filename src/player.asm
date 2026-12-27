; ============================================================
;  Vera: movement, collisions, masks and whip
; ============================================================
; D = y in playfield, E = x -> A = class, HL = MAP address
tile_at:  ld a,d
          cp 176
          jr c,.ok
          cp 216
          ld a,0
          jr nc,.ok
          ld a,175
.ok:      and 0F0h
          ld l,a
          ld a,e
          rrca
          rrca
          rrca
          rrca
          and 15
          or l
          ld l,a
          ld h,high MAP
          ld a,(hl)
          ret

; NZ = solid for Vera
solid_at: call tile_at
          bit 4,a
          ret z
          cp C_GHOST
          jr nz,.s
          ld a,(p_mask)
          cp 4
          ret z
          ld a,C_GHOST
.s:       or a
          ret

; hitbox top offset -> A
top_ofs:  ld a,(p_state)
          cp 3
          ld a,4
          ret nz
          ld a,13
          ret

; test the side column at x=E. NZ = blocked, hitcls/hitcell set
col_side: ld a,(py+1)
          add a,23
          ld d,a
          call solid_at
          jr nz,.hit
          ld a,(py+1)
          add a,14
          ld d,a
          call solid_at
          jr nz,.hit
          call top_ofs
          ld d,a
          ld a,(py+1)
          add a,d
          ld d,a
          call solid_at
          ret z
.hit:     ld (hitcls),a
          ld a,l
          ld (hitcell),a
          or 1
          ret

; can Vera stand up?  Z = yes
stand_ok: ld a,(py+1)
          add a,4
          ld d,a
          call .two
          ret nz
          ld a,(py+1)
          add a,12
          ld d,a
.two:     ld a,(px+1)
          add a,3
          ld e,a
          call solid_at
          ret nz
          call e_right
          jp solid_at

; E = left foot -> right foot, never past the edge of the screen
e_right:  ld a,e
          add a,9
          jr nc,.ok
          ld a,255
.ok:      ld e,a
          ret

player_update:
          ld hl,p_lock
          ld a,(hl)
          or a
          jr z,.i0
          dec (hl)
          xor a
          ld (joy),a
          ld (joyp),a
.i0:      ld hl,p_grace        ; safe for a moment in a new room
          ld a,(hl)
          or a
          jr z,.i00
          dec (hl)
.i00:
          ld hl,p_inv
          ld a,(hl)
          or a
          jr z,.i1
          dec (hl)
.i1:      ld hl,p_atk
          ld a,(hl)
          or a
          jr z,.i2
          dec (hl)
.i2:      xor a
          ld (hitcls),a
          call mask_input
          ld a,(p_state)
          cp 1
          jp z,st_ladder
          cp 2
          jp z,st_climb
          ; ---------------- normal / crouched ----------------
          ; ladder?
          ld a,(joy)
          bit J_UP,a
          jr z,.nup
          ld a,(p_force)
          or a
          jr nz,.nup
          ld a,(py+1)
          add a,16
          call centre
          cp C_LADDER
          jr nz,.nup
          ld a,(p_state)
          cp 3
          jr z,.nup
          jp enter_ladder
.nup:     ld a,(joy)
          bit J_DOWN,a
          jr z,.nodown
          ld a,(p_ground)
          or a
          jr z,.nodown
          ld a,(joy)           ; down + sideways = crawl over a ladder
          and (1<<J_LEFT)|(1<<J_RIGHT)
          jr nz,.crouch
          ld a,(py+1)
          add a,24
          call centre
          cp C_LADDER
          jr nz,.crouch
          ld hl,(py)
          ld de,0200h
          add hl,de
          ld (py),hl
          jp enter_ladder
.crouch:  ld a,3
          ld (p_state),a
          jr .horiz
.nodown:  ld a,(p_state)
          cp 3
          jr nz,.horiz
          call stand_ok
          jr nz,.horiz
          xor a
          ld (p_state),a
          ; ---------------- horizontal ----------------
.horiz:   ld a,(p_force)
          or a
          jr z,.free
          dec a
          ld (p_force),a
          ld a,(p_fdir)
          or a
          jr nz,.goleft
          jr .goright
.free:    ld a,(p_atk)
          or a
          jr z,.dirs
          ld a,(p_ground)
          or a
          jp nz,.still
.dirs:    ld a,(joy)
          bit J_RIGHT,a
          jr nz,.right
          bit J_LEFT,a
          jp z,.still
          ld a,(p_atk)
          or a
          jr nz,.goleft
          ld a,1
          ld (p_dir),a
.goleft:  call speed
          ld hl,(px)
          or a
          sbc hl,de
          ld (px),hl
          ld a,h
          add a,3
          ld e,a
          call col_side
          jr z,.moved
          ld a,e
          and 0F0h
          add a,13
          ld (px+1),a
          xor a
          ld (px),a
          ld a,1
          jr .blocked
.right:   ld a,(p_atk)
          or a
          jr nz,.goright
          xor a
          ld (p_dir),a
.goright: call speed
          ld hl,(px)
          add hl,de
          ld (px),hl
          ld a,h
          add a,12
          jr c,.moved
          ld e,a
          call col_side
          jr z,.moved
          ld a,e
          and 0F0h
          sub 13
          ld (px+1),a
          xor a
          ld (px),a
.blocked: ld (tmp1),a          ; direction we bumped
          call bump
          jr .vert0
.moved:   ld hl,p_anim
          inc (hl)
          xor a
          ld (p_push),a
          jr .vert0
.still:   xor a
          ld (p_push),a
          ld (p_anim),a
          ; ---------------- jump ----------------
.vert0:   ld a,(joyp)
          bit J_JUMP,a
          jr z,.nojump
          ld a,(p_coy)
          or a
          jr z,.nojump
          ld a,(p_state)
          cp 3
          jr z,.drop
          ld hl,JUMPV
          ld (p_vy),hl
          xor a
          ld (p_coy),a
          ld (p_ground),a
          inc a
          ld (p_cut),a
          ld a,S_JUMP
          call sfx
          jr .nojump
.drop:    ld a,(joy)           ; down+jump on a thin platform
          bit J_DOWN,a
          jr z,.nojump
          call stand_ok
          jr nz,.nojump
          ld a,(py+1)
          add a,24
          ld d,a
          ld a,(px+1)
          add a,3
          ld e,a
          call tile_at
          bit 4,a
          jr nz,.nojump
          call e_right
          call tile_at
          bit 4,a
          jr nz,.nojump
          ld hl,(py)
          ld de,0200h
          add hl,de
          ld (py),hl
          xor a
          ld (p_coy),a
          ld (p_ground),a
          ld (p_state),a
          ; ---------------- gravity ----------------
.nojump:  ld a,(py+1)
          add a,24
          ld (oldfeet),a
          ld hl,(p_vy)
          bit 7,h
          jr z,.grav
          ld a,(p_cut)
          or a
          jr z,.grav
          ld a,(joy)
          bit J_JUMP,a
          jr nz,.grav
          ld a,h
          cp 0FDh
          jr nc,.grav
          ld hl,-0300h
.grav:    ld de,GRAV
          add hl,de
          ld a,(p_mask)
          cp 3
          jr nz,.noglide
          ld a,(joy)
          bit J_JUMP,a
          jr z,.noglide
          push hl
          ld a,(py+1)
          add a,12
          call centre
          pop hl
          cp C_DRAFT
          jr nz,.glide
          ld de,-00A0h
          add hl,de
          bit 7,h
          jr z,.noglide
          ld a,h
          cp 0FEh
          jr nc,.noglide
          ld hl,-0200h
          jr .noglide
.glide:   bit 7,h
          jr nz,.noglide
          ld a,h
          or a
          jr nz,.g1
          ld a,l
          cp low GLIDEV
          jr c,.noglide
.g1:      ld hl,GLIDEV
.noglide: bit 7,h
          jr nz,.vok
          ld a,h
          cp high MAXFALL
          jr c,.vok
          ld hl,MAXFALL
.vok:     ld (p_vy),hl
          ld de,(py)
          add hl,de
          ld (py),hl
          ld a,(p_vy+1)
          bit 7,a
          jr nz,.rising
          ; ---- falling: floor? ----
          ld a,h
          add a,24
          ld d,a
          ld a,(px+1)
          add a,3
          ld e,a
          call floor_at
          ld b,0
          jr nc,.f1
          inc b
.f1:      call e_right
          push bc
          call floor_at
          pop bc
          jr nc,.f2
          inc b
          inc b
.f2:      ld a,b
          or a
          jr z,.air
          ld a,d
          and 0F0h
          sub 24
          ld (py+1),a
          xor a
          ld (py),a
          ld (p_vy),a
          ld (p_vy+1),a
          ld a,1
          ld (p_ground),a
          ld a,6
          ld (p_coy),a
          ld a,b
          cp 3
          jr nz,.vdone
          ld a,(hitcls)        ; remember a safe spot to restart
          or a
          jr nz,.vdone
          ld a,(tmp2)
          or a
          jr z,.vdone
          ld a,(px+1)
          ld (safe_x),a
          ld a,(py+1)
          ld (safe_y),a
          jr .vdone
.air:     xor a
          ld (p_ground),a
          ld hl,p_coy
          ld a,(hl)
          or a
          jr z,.vdone
          dec (hl)
          jr .vdone
.rising:  xor a
          ld (p_ground),a
          ld (p_coy),a
          call top_ofs
          ld d,a
          ld a,(py+1)
          add a,d
          ld d,a
          ld a,(px+1)
          add a,3
          ld e,a
          call solid_at
          jr nz,.head
          call e_right
          call solid_at
          jr z,.vdone
.head:    push de
          call top_ofs
          ld c,a
          pop de
          ld a,d
          and 0F0h
          add a,16
          sub c
          ld (py+1),a
          xor a
          ld (py),a
          ld (p_vy),a
          ld (p_vy+1),a
.vdone:   ; ---------------- grab a claw wall ----------------
          ld a,(p_mask)
          dec a
          jr nz,.noclaw
          ld a,(p_state)
          or a
          jr nz,.noclaw
          ld a,(p_force)
          or a
          jr nz,.noclaw
          ld a,(joy)
          ld c,a
          and (1<<J_LEFT)|(1<<J_RIGHT)
          jr z,.noclaw
          bit J_UP,c
          jr nz,.cl1
          ld a,(p_ground)
          or a
          jr nz,.noclaw
          ld a,(p_vy+1)
          bit 7,a
          jr nz,.noclaw
.cl1:     ld a,(joy)
          bit J_RIGHT,a
          ld a,0
          jr nz,.cl2
          inc a
.cl2:     ld (p_dir),a
          ld a,(py+1)
          add a,18
          call claw_side
          jr nz,.noclaw
          ld a,2
          ld (p_state),a
          xor a
          ld (p_ground),a
          ld (p_coy),a
.noclaw:
; ---------------- things that hurt, screen edges ----------------
player_tail:
          ld a,(py+1)
          add a,23
          call centre
          cp C_SPIKE
          jr z,.haz
          cp C_WATER
          jr nz,.nohaz
.haz:     ld a,EV_HAZARD
          ld (gevent),a
          ret
.nohaz:
check_exits:
          ld a,(px+1)
          cp 0F8h
          jr nc,.west
          cp 244
          jr c,.vert
          ld a,(r_exits+3)
          ld c,1
          ld b,0
          cp 0FFh
          jr nz,.gox
          ld a,243
          ld (px+1),a
          jr .vert
.west:    ld a,(r_exits+2)
          ld c,242
          ld b,0
          cp 0FFh
          jr nz,.gox
          xor a
          ld (px+1),a
          ld (px),a
          jr .vert
.gox:     ld (evarg),a
          ld a,c
          ld (evarg+1),a
          ld a,(py+1)
          ld (evarg+2),a
          jr .go
.vert:    ld a,(py+1)
          cp 160
          ret c
          cp 200
          jr c,.south
          cp 244
          jr nc,.top
          ld a,(r_exits)
          cp 0FFh
          jr z,.ceil
          ld (evarg),a
          ld a,150
          ld (evarg+2),a
          jr .gov
.south:   ld a,(r_exits+1)
          cp 0FFh
          jr nz,.gos
          ld a,EV_HAZARD
          ld (gevent),a
          ret
.gos:     ld (evarg),a
          ld a,246
          ld (evarg+2),a
.gov:     ld a,(px+1)
          ld (evarg+1),a
.go:      ld a,EV_ROOM
          ld (gevent),a
          ret
.top:     ld a,(r_exits)
          cp 0FFh
          ret nz
.ceil:    ld a,(py+1)
          cp 252
          ret nc
          ld a,252
          ld (py+1),a
          xor a
          ld (p_vy),a
          ld (p_vy+1),a
          ret

; walking speed -> DE
speed:    ld de,WALK
          ld a,(p_force)
          or a
          ret nz
          ld a,(p_state)
          cp 3
          ret nz
          ld de,CRAWLSPD
          ld a,(p_mask)
          cp 2
          ret z
          ld de,0
          ret

; class at the centre column, A = y
centre:   ld d,a
          ld a,(px+1)
          add a,8
          ld e,a
          jp tile_at

; A = y. Z if the tile Vera faces is a claw wall
claw_side:
          ld d,a
          ld a,(p_dir)
          or a
          ld a,(px+1)
          jr nz,.l
          add a,13
          jr .t
.l:       add a,2
.t:       ld e,a
          call tile_at
          cp C_CLAW
          ret

; carry = lands on D(y),E(x). tmp2 = 1 when it is firm ground
floor_at: xor a
          ld (tmp2),a
          call solid_at
          jr z,.soft
          cp C_GHOST
          jr z,.yes
          cp C_BLOCK
          jr z,.yes
          cp C_CRACK
          jr z,.yes
          cp C_GATE
          jr z,.yes
          ld a,1
          ld (tmp2),a
.yes:     scf
          ret
.soft:    ld a,(hl)
          cp C_ONEWAY
          jr z,.one
          cp C_LADDER
          jr nz,.no
          ld a,l
          sub 16
          jr c,.no
          ld l,a
          ld a,(hl)
          cp C_LADDER
          jr z,.no
.one:     ld a,d
          cp 176
          jr nc,.no
          and 0F0h
          ld c,a
          ld a,(oldfeet)
          cp c
          jr z,.y1
          jr nc,.no
.y1:      ld a,1
          ld (tmp2),a
          scf
          ret
.no:      or a
          ret

; ---------------- ladder ----------------
enter_ladder:
          ld a,1
          ld (p_state),a
          ld a,(px+1)
          add a,8
          and 0F0h
          ld (px+1),a
          xor a
          ld (px),a
          ld (p_vy),a
          ld (p_vy+1),a
          ld (p_ground),a
          ld (p_atk),a
          jp player_tail

st_ladder:
          ld a,(joyp)
          bit J_JUMP,a
          jr z,.nj
          xor a
          ld (p_state),a
          ld (p_cut),a
          ld hl,-0200h
          ld (p_vy),hl
          jp player_tail
.nj:      ld a,(joy)
          bit J_UP,a
          jr z,.nu
          ld hl,p_anim
          inc (hl)
          ld hl,(py)
          ld de,-0140h
          add hl,de
          ld (py),hl
          ld a,h
          add a,23
          call centre
          cp C_LADDER
          jp z,player_tail
          ld a,d
          and 0F0h
          sub 8
          ld (py+1),a
          xor a
          ld (py),a
          ld (p_state),a
          inc a
          ld (p_ground),a
          ld (p_coy),a
          jp player_tail
.nu:      bit J_DOWN,a
          jp z,player_tail
          ld hl,p_anim
          inc (hl)
          ld hl,(py)
          ld de,0140h
          add hl,de
          ld (py),hl
          ld a,h
          add a,24
          call centre
          bit 4,a
          jr z,.nf
          ld a,d
          and 0F0h
          sub 24
          ld (py+1),a
          xor a
          ld (py),a
          ld (p_state),a
          inc a
          ld (p_ground),a
          jp player_tail
.nf:      cp C_LADDER
          jp z,player_tail
          ld a,(py+1)
          add a,18
          call centre
          cp C_LADDER
          jp z,player_tail
          xor a
          ld (p_state),a
          jp player_tail

; ---------------- claw wall ----------------
st_climb: ld a,(p_mask)
          dec a
          jp nz,.off
          ld a,(joyp)
          bit J_JUMP,a
          jr z,.nj
          ld a,(p_dir)
          xor 1
          ld (p_dir),a
          ld (p_fdir),a
          ld a,12
          ld (p_force),a
          ld hl,JUMPV
          ld (p_vy),hl
          ld a,1
          ld (p_cut),a
          ld a,S_JUMP
          call sfx
          jp .off
.nj:      ld a,(joy)
          ld c,a
          ld a,(p_dir)
          or a
          jr nz,.dl
          bit J_LEFT,c
          jp nz,.off
          jr .ud
.dl:      bit J_RIGHT,c
          jp nz,.off
.ud:      ld hl,0
          ld (p_vy),hl
          bit J_UP,c
          jr z,.nu
          ld hl,p_anim
          inc (hl)
          ld hl,(py)
          push hl
          ld de,-0100h
          add hl,de
          ld (py),hl
          ld a,h
          add a,4
          ld d,a
          ld a,(px+1)
          add a,3
          ld e,a
          call solid_at
          jr nz,.undo
          call e_right
          call solid_at
          jr nz,.undo
          pop hl
          jr .still
.undo:    pop hl
          ld (py),hl
          jr .still
.nu:      bit J_DOWN,c
          jr z,.still
          ld hl,p_anim
          inc (hl)
          ld hl,(py)
          ld de,0100h
          add hl,de
          ld (py),hl
          ld a,h
          add a,24
          call centre
          bit 4,a
          jr z,.still
          ld a,d
          and 0F0h
          sub 24
          ld (py+1),a
          jr .off
.still:   ld a,(py+1)
          add a,18
          call claw_side
          jp z,player_tail
          ld a,(joy)           ; over the top: hop onto it
          bit J_UP,a
          jr z,.off
          ld hl,-0340h
          ld (p_vy),hl
          ld a,(p_dir)
          ld (p_fdir),a
          ld a,14
          ld (p_force),a
          xor a
          ld (p_cut),a
.off:     xor a
          ld (p_state),a
          jp player_tail

; ---------------- bumped into something: tmp1 = direction ----------------
bump:     ld a,(hitcls)
          cp C_KDOOR
          jr z,.key
          cp C_BLOCK
          jr z,.push
          xor a
          ld (p_push),a
          ret
.key:     ld a,(keys)
          or a
          ret z
          dec a
          ld (keys),a
          ld a,(hitcell)
          jp open_kdoor
.push:    ld a,(p_ground)
          or a
          ret z
          ld a,(mv_on)
          or a
          ret nz
          ld hl,p_push
          inc (hl)
          ld a,(hl)
          cp 14
          ret c
          ld (hl),0
          ld a,(hitcell)
          ld l,a
          ld h,high MAP
          ld c,a               ; from
          ld a,(tmp1)
          or a
          jr nz,.left
          ld a,l
          and 15
          cp 15
          ret z
          inc l
          jr .chk
.left:    ld a,l
          and 15
          ret z
          dec l
.chk:     ld a,(hl)
          or a
          jr z,.ok
          cp C_PLATE
          jr z,.ok
          cp C_WATER
          jr z,.ok
          cp C_ONEWAY
          jr z,.ok
          cp C_SPIKE
          ret nz
.ok:      ld a,l
          ld b,a
          ld a,(tmp1)
          jp start_mover       ; C from, B to, A dir

; ---------------- choosing a mask ----------------
mask_input:
          ld a,(keyp)
          ld b,4
          ld c,4
          bit 4,a
          jr nz,.want
          dec c
          bit 3,a
          jr nz,.want
          dec c
          bit 2,a
          jr nz,.want
          dec c
          bit 1,a
          jr nz,.want
          ld a,(joyp)
          bit J_MASK,a
          jr nz,.next
          bit J_WHIP,a         ; joystick: down+B in the air is not used,
          ret z                ; up+B cycles the masks
          ld a,(joy)
          bit J_UP,a
          ret z
          ld hl,joyp
          res J_WHIP,(hl)
.next:    ld a,(p_mask)
          ld c,a
          ld b,5
.n1:      inc c
          ld a,c
          cp 5
          jr c,.n2
          ld c,0
.n2:      call has_mask
          jr nz,.swap
          djnz .n1
          ret
.want:    call has_mask
          ret z
          ld a,(p_mask)        ; same key again takes it off
          cp c
          jr nz,.swap
          ld c,0
.swap:    ld a,(p_mask)
          cp c
          ret z
          ; not while inside a ghost wall or a low tunnel
          cp 4
          jr nz,.s2
          push bc
          ld a,3
          ld (p_mask),a
          call stand_ok
          pop bc
          ld a,4
          ld (p_mask),a
          jr nz,.no
          push bc
          ld a,(py+1)
          add a,23
          ld d,a
          ld a,3
          ld (p_mask),a
          call stand_ok.two
          pop bc
          ld a,4
          ld (p_mask),a
          jr nz,.no
.s2:      ld a,(p_mask)
          cp 2
          jr nz,.s3
          ld a,(p_state)
          cp 3
          jr nz,.s3
          push bc
          call stand_ok
          pop bc
          jr nz,.no
.s3:      ld a,c
          ld (p_mask),a
          ld a,S_SWAP
          jp sfx
.no:      ld a,S_PUSH
          jp sfx

; C = mask 0-4 -> NZ if Vera owns it (0 is always allowed)
has_mask: ld a,c
          or a
          jr nz,.m
          inc a
          ret
.m:       push bc
          ld b,a
          ld a,(masks)
.r:       rrca
          djnz .r
          pop bc
          sbc a,a              ; carry -> FF
          or a
          ret

; ---------------- damage ----------------
; A = damage, B = 0 push right / 1 push left
hurt:     ld c,a
          ld a,(p_grace)
          or a
          ret nz
          ld a,(p_inv)
          or a
          ret nz
          ld a,(cheat)
          or a
          ret nz
          ld a,b
          ld (p_fdir),a
          ld a,10
          ld (p_force),a
          ld a,90
          ld (p_inv),a
          ld hl,-0240h
          ld (p_vy),hl
          xor a
          ld (p_cut),a
          ld a,(p_state)
          cp 3
          jr z,.cr
          xor a
          ld (p_state),a
.cr:      ld a,S_HURT
          call sfx
lose_life:                     ; C = points
          ld a,(life)
          sub c
          jr z,.dead
          jr nc,.ok
.dead:    ld a,EV_DEAD
          ld (gevent),a
          xor a
.ok:      ld (life),a
          ret

; ---------------- whip and actions ----------------
action_update:
          ld a,(joyp)
          bit J_UP,a
          call nz,use_thing
          ld a,(joyp)
          bit J_WHIP,a
          jr z,.w
          ld a,(p_atk)
          or a
          jr nz,.w
          ld a,(p_state)
          cp 1
          jr z,.w
          cp 2
          jr z,.w
          ld a,(p_mask)
          cp 4
          jr z,.w
          ld a,18
          ld (p_atk),a
          ld a,S_WHIP
          call sfx
.w:       ld a,(p_atk)
          cp 11
          ret nz
          ; tiles under the whip
          call whip_box
          ld a,(wh_x)
          add a,6
          call .tile
          ld a,(wh_x)
          add a,22
.tile:    ld e,a
          ld a,(wh_y)
          add a,3
          ld d,a
          call tile_at
          cp C_LEVER
          jp z,flip_lever
          cp C_CRACK
          ret nz
          ld a,l
          jp break_cell

; whip rectangle (28 x 8) -> wh_x, wh_y ; Z set if whip is live
whip_box: ld a,(p_state)
          cp 3
          ld a,9
          jr nz,.s
          ld a,14
.s:       ld b,a
          ld a,(py+1)
          add a,b
          ld (wh_y),a
          ld a,(p_dir)
          or a
          ld a,(px+1)
          jr nz,.l
          add a,13
          jr nc,.set
          ld a,227
          jr .set
.l:       sub 25
          jr nc,.set
          xor a
.set:     cp 228
          jr c,.s2
          ld a,227
.s2:      ld (wh_x),a
          ret

; UP pressed: door, tablet
use_thing:
          ld a,(p_ground)
          or a
          ret z
          ld a,(py+1)
          add a,20
          call centre
          cp C_TABLET
          jr nz,.nt
          ld a,EV_TEXT
          ld (gevent),a
          ld a,(tablet)
          ld (evarg),a
          ret
.nt:      cp C_DOOR
          jr z,.door
          cp C_BDOOR
          ret nz
.door:    ld c,l               ; cell at the feet
          ld ix,doors
          ld a,(ndoor)
          or a
          ret z
          ld b,a
.l:       ld a,(ix+0)
          cp c
          jr z,.f
          inc a
          cp c
          jr z,.f
          ld de,4
          add ix,de
          djnz .l
          ret
.f:       ld a,(ix+3)          ; kind: 0 open, 1 needs idol, 2 needs four stones
          or a
          jr z,.go
          dec a
          jr nz,.st
          call world_bit
          ld hl,stones         ; this god is already beaten: stay out
          and (hl)
          ld a,TXT_GONE
          jp nz,.msg
          call world_bit
          ld hl,idols
          and (hl)
          ld a,TXT_NEEDIDOL
          jr z,.msg
          jr .go
.st:      ld a,(stones)
          and 15
          cp 15
          ld a,TXT_NEEDSTONES
          jr nz,.msg
.go:      ld a,(ix+1)
          ld (evarg),a
          ld a,(ix+2)
          ld (evarg+1),a
          ld a,EV_DOOR
          ld (gevent),a
          ret
.msg:     ld (evarg),a
          ld a,EV_TEXT
          ld (gevent),a
          ret

; A = 1 << world
world_bit:
          ld a,(r_world)
          ld b,a
          inc b
          ld a,80h
.l:       rlca
          djnz .l
          ret
