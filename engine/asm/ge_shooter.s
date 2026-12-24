; ===========================================================================
; Vertical shooter engine - a ship at the bottom, waves of enemies from the top, a starfield in the characters.
; Sprites: 0 ship, 1-2 your shots, 3-6 enemies, 7 enemy shot.
; Defines: SH_SPREAD (both shots at once, fanned), SH_AIM (enemy shots lean towards you)
; Equates: SH_PAT (0 straight 1 sine 2 zigzag 3 dive 4 sweep 5 mixed), SH_VY (half pixels per frame), SH_SPAWN SH_FIREMASK SH_COOL SH_HP SH_PTS SH_QUOTA0
;   SP_SHIP SP_EN (two frames) SP_SHOT SP_ESHOT, SPR colours SH_C0 SH_C1..SH_C4, T_STAR (2 tiles: dim, bright)
; ===========================================================================
sh_px    = gz
sh_py    = gz+1
sh_cool  = gz+2
sh_kills = gz+3
sh_quota = gz+4
sh_spawn = gz+5
sh_fx    = gz+6
sh_fy    = gz+7
sh_fdx   = gz+8
sh_fa    = gz+9
sh_i     = gz+10
sh_j     = gz+11
sh_t     = gz+12
sh_t2    = gz+13
sh_vy    = gz+14
sh_en    = gz+15
sh_alt   = gz+16
sh_msb   = gz+17

g_init
 ldx #23
@s jsr random
 and #31
 sta sh_t
 jsr random
 and #15
 clc
 adc sh_t
 cmp #40
 bcc @c
 sbc #40
@c sta st_c,x
 jsr random
 and #15
 clc
 adc #1
 sta st_r,x
 jsr random
 and #3
 clc
 adc #2
 sta st_s,x
 sta st_k,x
 dex
 bpl @s
g_newgame
 rts

g_newlevel
 lda #0
 sta sh_kills
 lda level
 asl
 clc
 adc #SH_QUOTA0
 cmp #40
 bcc @q
 lda #40
@q sta sh_quota
 lda #SH_VY
 clc
 adc level
 cmp #7
 bcc @v
 lda #6
@v sta sh_vy
g_respawn
 ; the ship, no enemies, no shots
 lda #112
 sta sh_px
 lda #170
 sta sh_py
 lda #0
 sta sh_cool
 sta sh_fa
 sta sh_alt
 lda #SH_SPAWN
 sta sh_spawn
 ldx #3
@e lda #0
 sta sh_ehp,x
 sta sh_ey,x
 dex
 bpl @e
 lda #0
 sta sh_ba
 sta sh_ba+1
 lda #SP_SHIP
 sta sppt
 lda #SP_SHOT
 sta sppt+1
 sta sppt+2
 lda #SP_ESHOT
 sta sppt+7
 lda #SH_C0
 sta spcol
 lda #1
 sta spcol+1
 sta spcol+2
 lda #2
 sta spcol+7
 lda #SH_C1
 sta spcol+3
 lda #SH_C2
 sta spcol+4
 lda #SH_C3
 sta spcol+5
 lda #SH_C4
 sta spcol+6
 lda #%01111001
 sta spmc
 lda #0
 sta spxe
 sta spye
 sta spmsb
 jsr sh_draw
 lda #0
 rts

; ---------------------------------------------------------------- one frame
g_frame
 jsr sh_stars
 ; the ship
 lda joy
 and #4
 beq @r
 lda sh_px
 sec
 sbc #3
 bcs @l1
 lda #0
@l1 sta sh_px
@r lda joy
 and #8
 beq @u
 lda sh_px
 clc
 adc #3
 cmp #233
 bcc @r1
 lda #232
@r1 sta sh_px
@u lda joy
 and #1
 beq @d
 lda sh_py
 cmp #110
 bcc @d
 sbc #2
 sta sh_py
@d lda joy
 and #2
 beq @f
 lda sh_py
 cmp #174
 bcs @f
 adc #2
 sta sh_py
@f
 ; fire
 lda sh_cool
 beq @cf
 dec sh_cool
 jmp @nf
@cf lda joy
 and #16
 beq @nf
 lda #SH_COOL
 sta sh_cool
#ifdef SH_SPREAD
 lda sh_ba
 ora sh_ba+1
 bne @nf
 lda #1
 sta sh_ba
 sta sh_ba+1
 lda sh_px
 sta sh_bx
 sta sh_bx+1
 lda sh_py
 sta sh_by
 sta sh_by+1
 lda #$ff
 sta sh_bdx
 lda #1
 sta sh_bdx+1
 lda #SFX_SHOT
 jsr sfx
#else
 lda sh_alt
 eor #1
 sta sh_alt
 tax
 lda sh_ba,x
 bne @nf
 lda #1
 sta sh_ba,x
 lda sh_px
 sta sh_bx,x
 lda sh_py
 sta sh_by,x
 lda #0
 sta sh_bdx,x
 lda #SFX_SHOT
 jsr sfx
#endif
@nf
 ; shots fly
 ldx #1
@b lda sh_ba,x
 beq @bn
 lda sh_by,x
 sec
 sbc #6
 bcc @bk
 sta sh_by,x
 lda sh_bx,x
 clc
 adc sh_bdx,x
 sta sh_bx,x
 jmp @bn
@bk lda #0
 sta sh_ba,x
@bn dex
 bpl @b
 ; enemies spawn
 lda sh_spawn
 beq @sp
 dec sh_spawn
 jmp @ns
@sp ldx #3
@sf lda sh_ehp,x
 beq @sfree
 dex
 bpl @sf
 jmp @ns
@sfree
 lda #SH_SPAWN
 sec
 sbc level
 cmp #12
 bcs @sw
 lda #12
@sw sta sh_spawn
 lda #SH_HP
 sta sh_ehp,x
 lda #10
 sta sh_ey,x
 lda #0
 sta sh_et,x
 jsr random
 and #$7f
 clc
 adc #50
 sta sh_ex,x
 sta sh_ebx,x
 lda #2
 sta sh_edx,x
 jsr random
 and #1
 beq @pt
 lda #$fe
 sta sh_edx,x
@pt lda #SH_PAT
 cmp #5
 bcc @ps
 jsr random
 and #3
 clc
 adc #1
 cmp #5
 bcc @ps
 lda #1
@ps sta sh_ep,x
@ns
 ; enemies move
 ldx #3
@em lda sh_ehp,x
 bne @ea
 jmp @en
@ea inc sh_et,x
 ; down
 lda sh_vy
 lsr
 clc
 adc sh_ey,x
 sta sh_ey,x
 lda sh_vy
 and frame
 and #1
 beq @nv
 inc sh_ey,x
@nv lda sh_ey,x
 cmp #195
 bcc @xp
 lda #0
 sta sh_ehp,x
 jmp @en
@xp lda sh_ep,x
 beq @en            ; straight
 cmp #1
 bne @p2
 ; sine
 lda sh_et,x
 lsr
 and #31
 tay
 lda sh_sin,y
 clc
 adc sh_ebx,x
 sta sh_ex,x
 jmp @en
@p2 cmp #2
 bne @p3
 ; zigzag
 lda sh_et,x
 and #31
 bne @zz
 lda #0
 sec
 sbc sh_edx,x
 sta sh_edx,x
@zz jsr sh_movex
 jmp @en
@p3 cmp #3
 bne @p4
 ; dive: after a while head for the ship
 lda sh_ey,x
 cmp #40
 bcc @en
 lda sh_ex,x
 cmp sh_px
 beq @en
 bcc @dr
 dec sh_ex,x
 jmp @en
@dr inc sh_ex,x
 jmp @en
@p4 ; sweep
 jsr sh_movex
@en dex
 bmi @ed
 jmp @em
@ed
 ; enemy shot
 lda sh_fa
 bne @fly
 jsr random
 and #SH_FIREMASK
 bne @nofire
 jsr random
 and #3
 tax
 lda sh_ehp,x
 beq @nofire
 lda sh_ey,x
 cmp #20
 bcc @nofire
 cmp #140
 bcs @nofire
 lda #1
 sta sh_fa
 lda sh_ex,x
 sta sh_fx
 lda sh_ey,x
 clc
 adc #14
 sta sh_fy
 lda #0
 sta sh_fdx
#ifdef SH_AIM
 lda sh_fx
 cmp sh_px
 beq @nofire
 bcc @ar
 lda #$ff
 sta sh_fdx
 bne @nofire
@ar lda #1
 sta sh_fdx
#endif
 jmp @nofire
@fly lda sh_fy
 clc
 adc #3
 sta sh_fy
 cmp #200
 bcc @fx
 lda #0
 sta sh_fa
 beq @nofire
@fx lda sh_fx
 clc
 adc sh_fdx
 sta sh_fx
@nofire
 ; ---- collisions: shots against enemies
 ldx #1
@sc lda sh_ba,x
 beq @snx
 ldy #3
@sy lda sh_ehp,y
 beq @sny
 lda sh_bx,x
 sec
 sbc sh_ex,y
 clc
 adc #14
 cmp #28
 bcs @sny
 lda sh_by,x
 sec
 sbc sh_ey,y
 clc
 adc #8
 cmp #29
 bcs @sny
 ; a hit
 lda #0
 sta sh_ba,x
 lda sh_ehp,y
 sec
 sbc #1
 sta sh_ehp,y
 bne @sound
 stx sh_t
 sty sh_t2
 SCORE(SH_PTS,0)
 lda #SFX_HIT
 jsr sfx
 ldx sh_t
 inc sh_kills
 jmp @snx
@sound stx sh_t
 lda #SFX_STEP
 jsr sfx
 ldx sh_t
 jmp @snx
@sny dey
 bpl @sy
@snx dex
 bne @sc
 ; ---- the ship against enemies and the shot
 ldx #3
@pc lda sh_ehp,x
 beq @pn
 lda sh_ex,x
 sec
 sbc sh_px
 clc
 adc #18
 cmp #37
 bcs @pn
 lda sh_ey,x
 sec
 sbc sh_py
 clc
 adc #16
 cmp #33
 bcs @pn
 jmp sh_dead
@pn dex
 bpl @pc
 lda sh_fa
 beq @nsh
 lda sh_fx
 sec
 sbc sh_px
 clc
 adc #10
 cmp #20
 bcs @nsh
 lda sh_fy
 sec
 sbc sh_py
 clc
 adc #8
 cmp #24
 bcs @nsh
 jmp sh_dead
@nsh
 jsr sh_draw
 lda sh_kills
 cmp sh_quota
 bcc @go
 lda #0
 sta spen
 lda #2
 rts
@go lda #0
 rts

sh_dead
 lda #0
 sta spen
 lda #1
 rts

; zigzag and sweep: move sideways and bounce at the edges
sh_movex
 lda sh_ex,x
 clc
 adc sh_edx,x
 cmp #232
 bcc @ok
 lda #0
 sec
 sbc sh_edx,x
 sta sh_edx,x
 lda sh_ex,x
@ok sta sh_ex,x
 rts

; the sprite registers
sh_draw
 lda #0
 sta sh_msb
 sta sh_en
 ; ship
 ldx #0
 lda sh_px
 ldy sh_py
 jsr sh_put
 lda #1
 sta sh_en
 ; shots
 ldx #1
@s lda sh_ba,x
 beq @sn
 lda sh_en
 ora sh_bit,x
 sta sh_en
 lda sh_bx,x
 ldy sh_by,x
 stx sh_j
 jsr sh_put
 ldx sh_j
@sn inx
 cpx #3
 bne @s
 ; enemies (sprites 3-6 for 0-3)
 ldx #0
@e lda sh_ehp,x
 beq @en
 stx sh_j
 txa
 clc
 adc #3
 tax
 lda sh_en
 ora sh_bit,x
 sta sh_en
 ldy sh_j
 lda sh_ex,y
 pha
 lda sh_ey,y
 tay
 pla
 jsr sh_put
 ; two frames
 lda frame
 and #16
 beq @f0
 lda #SP_EN+1
 bne @f1
@f0 lda #SP_EN
@f1 sta sppt,x
 ldx sh_j
@en inx
 cpx #4
 bne @e
 ; enemy shot
 lda sh_fa
 beq @nf
 lda sh_en
 ora #$80
 sta sh_en
 ldx #7
 lda sh_fx
 ldy sh_fy
 jsr sh_put
@nf lda sh_msb
 sta spmsb
 lda sh_en
 sta spen
 rts

; sprite X: field x in A, y in Y
sh_put
 sty sh_t
 clc
 adc #56
 sta spx,x
 bcc @c
 lda sh_msb
 ora sh_bit,x
 sta sh_msb
@c lda sh_t
 clc
 adc #50
 sta spy,x
 rts

sh_bit .byt 1,2,4,8,16,32,64,128

; the stars
sh_stars
 ldx #23
@l dec st_k,x
 bne @n
 lda st_s,x
 sta st_k,x
 ; erase
 lda st_c,x
 sta sh_t
 ldy st_r,x
 stx sh_t2
 ldx sh_t
 lda #$20
 jsr plot
 ldx sh_t2
 inc st_r,x
 lda st_r,x
 cmp #24
 bcc @d
 lda #1
 sta st_r,x
 jsr random
 and #$3f
 sta sh_t
 jsr random
 and #$1f
 clc
 adc sh_t
 cmp #40
 bcc @c
 sbc #40
@c sta st_c,x
@d lda st_c,x
 sta sh_t
 ldy st_r,x
 stx sh_t2
 ldx sh_t
 lda st_s,x
 cmp #4
 lda #T_STAR
 bcs @dim
 lda #T_STAR+1
@dim jsr plot
 ldx sh_t2
@n dex
 bpl @l
 rts

sh_sin .byt 0,6,12,18,23,28,32,36,38,40,40,40,38,36,32,28,23,18,12,6,0,$fa,$f4,$ee,$e9,$e4,$e0,$dc,$da,$d8,$d8,$d8
sh_ex .dsb 4,0
sh_ey .dsb 4,0
sh_et .dsb 4,0
sh_ehp .dsb 4,0
sh_ebx .dsb 4,0
sh_edx .dsb 4,0
sh_ep .dsb 4,0
sh_ba .dsb 2,0
sh_bx .dsb 2,0
sh_by .dsb 2,0
sh_bdx .dsb 2,0
st_c .dsb 24,0
st_r .dsb 24,0
st_s .dsb 24,0
st_k .dsb 24,0
st_d .byt 0
