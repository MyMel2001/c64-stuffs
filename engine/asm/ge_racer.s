; ===========================================================================
; Racer engine - a top-down road scrolls down the screen (the screen memory is moved a row), your car is a sprite.
; All road tiles share one colour so the colour memory never changes.
; Equates: T_G (grass) T_TREE T_ROCK T_OIL (obstacles: T_OB0..T_OB1) T_COIN T_RD T_DASH T_K0 T_K1, RC_W (road width) RC_CURVE (mask: bigger = straighter), RC_OBS (mask: obstacle chance), RC_TIME RC_DIST RC_NEN, SP_CAR SP_EN
; ===========================================================================
rc_cx    = gz
rc_t     = gz+1
rc_dir   = gz+2
rc_px    = gz+3
rc_sp    = gz+4
rc_cd    = gz+5
rc_dist  = gz+6        ; 2
rc_goal  = gz+8        ; 2
rc_time  = gz+21
rc_sec   = gz+10
rc_i     = gz+11
rc_c     = gz+12
rc_l     = gz+13
rc_r     = gz+14
rc_sd    = gz+15
rc_dead  = gz+16
rc_tmp   = gz+17
rc_tmp2  = gz+18
rc_w     = gz+19
rc_pre   = gz+20

g_init
g_newgame
 rts

g_newlevel
g_respawn
 lda #T_G
 jsr fillplay
 lda #20
 sta rc_cx
 lda #0
 sta rc_t
 sta rc_dir
 sta rc_dist
 sta rc_dist+1
 sta rc_dead
 lda #112
 sta rc_px
 lda #1
 sta rc_sp
 lda #2
 sta rc_cd
 lda #RC_TIME
 sta rc_time
 lda #0
 sta rc_sec
 ; the level length
 lda level
 asl
 asl
 asl
 asl
 clc
 adc #RC_DIST
 sta rc_goal
 lda #0
 adc #0
 sta rc_goal+1
 ; the road width shrinks a little each level
 lda #RC_W
 ldx level
 cpx #4
 bcc @w
 sec
 sbc #2
@w sta rc_w
 ; fill the screen with road rows
 lda #0
 sta rc_pre
@pre jsr rc_newrow
 jsr rc_scroll
 inc rc_pre
 lda rc_pre
 cmp #24
 bne @pre
 ldx #39
 lda #$20
@cl sta SCR+960,x
 dex
 bpl @cl
 ; sprites
 lda #0
 sta rc_ea
 sta rc_ea+1
 sta rc_ea+2
 lda #SP_CAR
 sta sppt
 lda #SP_EN
 sta sppt+1
 sta sppt+2
 sta sppt+3
 lda #SPR_P
 sta spcol
 lda #SPR_E1
 sta spcol+1
 lda #SPR_E2
 sta spcol+2
 lda #SPR_E1
 sta spcol+3
 lda #$ff
 sta spmc
 lda #0
 sta spxe
 sta spye
 sta spmsb
 jsr rc_sprites
 lda #0
 rts

; ---------------------------------------------------------------- one new row into rc_row
rc_newrow
 ; the road bends
 jsr random
 and #RC_CURVE
 bne @nb
 jsr random
 and #3
 tax
 lda rc_dirs,x
 sta rc_dir
@nb lda rc_w
 lsr
 sta rc_tmp
 lda rc_cx
 clc
 adc rc_dir
 sta rc_cx
 lda rc_tmp
 clc
 adc #3
 sta rc_tmp2
 lda rc_cx
 cmp rc_tmp2
 bcs @a
 lda rc_tmp2
 sta rc_cx
 lda #1
 sta rc_dir
@a lda #36
 sec
 sbc rc_tmp
 sta rc_tmp2
 lda rc_cx
 cmp rc_tmp2
 bcc @b
 lda rc_tmp2
 sta rc_cx
 lda #$ff
 sta rc_dir
@b lda rc_cx
 sec
 sbc rc_tmp
 sta rc_l
 lda rc_cx
 clc
 adc rc_tmp
 sta rc_r
 ; the grass
 ldx #39
 lda #T_G
@g sta rc_row,x
 dex
 bpl @g
 ; trees on the grass
 jsr random
 and #7
 bne @nt
 jsr random
 and #63
 cmp #40
 bcs @nt
 tax
 cpx rc_l
 bcc @pt
 cpx rc_r
 bcc @nt
 beq @nt
@pt lda #T_TREE
 sta rc_row,x
@nt
 ; the road

 lda rc_t
 and #2
 beq @k0
 lda #T_K1
 bne @k2
@k0 lda #T_K0
@k2 ldx rc_l
 sta rc_row,x
 ldx rc_r
 sta rc_row,x
 ldx rc_l
 inx
@rd lda #T_RD
 sta rc_row,x
 inx
 cpx rc_r
 bne @rd
 ; the dashed line
 lda rc_t
 and #4
 bne @nd
 ldx rc_cx
 lda #T_DASH
 sta rc_row,x
@nd
 ; obstacles and coins

 jsr random
 and #RC_OBS
 bne @no
 jsr random
 and #15
 sta rc_tmp2
 lda rc_w
 sec
 sbc #4
 sta rc_i
@md lda rc_tmp2
 cmp rc_i
 bcc @mok
 sbc rc_i
 sta rc_tmp2
 jmp @md
@mok lda rc_tmp2
 clc
 adc rc_l
 adc #2
 tax
 jsr random
 and #7
 tay
 lda rc_obs,y
 sta rc_row,x
@no inc rc_t
 rts

; screen memory down one row, the new row on top
rc_scroll
 ; backward copy: rows 1-22 to rows 2-23
 ldy #111
@a lda SCR+40+768,y
 sta SCR+80+768,y
 dey
 bpl @a
 ldy #255
@b lda SCR+40+512,y
 sta SCR+80+512,y
 dey
 cpy #255
 bne @b
 ldy #255
@c lda SCR+40+256,y
 sta SCR+80+256,y
 dey
 cpy #255
 bne @c
 ldy #255
@d lda SCR+40,y
 sta SCR+80,y
 dey
 cpy #255
 bne @d
 ; the new top row
 ldy #39
@n lda rc_row,y
 sta SCR+40,y
 dey
 bpl @n
 ; the centre of every row follows the screen down
 ldx #22
@m lda rc_cen,x
 sta rc_cen+1,x
 dex
 bne @m
 lda rc_cx
 sta rc_cen+1
 rts

; ---------------------------------------------------------------- the frame
g_frame
 ; time
 inc rc_sec
 lda rc_sec
 cmp #50
 bcc @nt
 lda #0
 sta rc_sec
 dec rc_time
 bne @nt
 jmp rc_end
@nt
 lda frame
 and #7
 bne @ns
 lda #7
 sta tcol
 ldx #1
 ldy #24
 lda #<s_time
 sta ptr
 lda #>s_time
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda rc_time
 ldx #6
 ldy #24
 jsr pdec3
 lda #7
 sta tcol
 ldx #12
 ldy #24
 lda #<s_dist
 sta ptr
 lda #>s_dist
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda rc_goal
 sec
 sbc rc_dist
 ldx #17
 ldy #24
 jsr pdec3
@ns
 ; steering
 lda joy
 and #4
 beq @r
 lda rc_px
 sec
 sbc #3
 bcs @l1
 lda #0
@l1 sta rc_px
@r lda joy
 and #8
 beq @u
 lda rc_px
 clc
 adc #3
 cmp #240
 bcc @r1
 lda #239
@r1 sta rc_px
@u
 ; speed
 lda frame
 and #15
 bne @sp
 lda joy
 and #1
 beq @dn
 lda rc_sp
 cmp #2
 bcs @sp
 inc rc_sp
 jmp @sp
@dn lda joy
 and #2
 beq @sp
 lda rc_sp
 beq @sp
 dec rc_sp
@sp
 ; off the road? slow down (checked with the tile under the car)
 jsr rc_under
 lda rc_hit
 beq @road
 cmp #1
 beq @grass
 cmp #3
 bne @cn
 jmp @crash
@cn ; a coin
 SCORE($50,0)
 lda #SFX_GET
 jsr sfx
 lda rc_time
 clc
 adc #3
 bcc @tm
 lda #255
@tm sta rc_time
 jmp @road
@grass lda #0
 sta rc_sp
@road
 ; scroll
 dec rc_cd
 bne @es
 ldx rc_sp
 lda rc_ints,x
 sta rc_cd
 jsr rc_newrow
 jsr rc_scroll
 inc rc_dist
 bne @d2
 inc rc_dist+1
@d2 SCORE(1,0)
 ; the enemies move down with the road
 ldx #2
@ed lda rc_ea,x
 beq @en
 lda rc_ey,x
 clc
 adc #8
 sta rc_ey,x
 cmp #200
 bcc @en
 lda #0
 sta rc_ea,x
@en dex
 bpl @ed
 ; the goal
 lda rc_dist
 cmp rc_goal
 bcc @es
 lda rc_dist+1
 cmp rc_goal+1
 bcc @es
 lda #0
 sta spen
 lda #2
 rts
@es
 jsr rc_enemies
 jsr rc_sprites
 lda rc_dead
 bne @crash
 lda #0
 rts
@crash
rc_end
 lda #0
 sta spen
 lda #1
 rts

; what is under the car: rc_hit 0 road, 1 grass, 2 obstacle, 3 coin
rc_under
 lda #0
 sta rc_hit
 lda rc_px
 clc
 adc #6+32
 lsr
 lsr
 lsr
 tax
 ldy #22
 jsr rc_cls
 lda rc_px
 clc
 adc #17+32
 lsr
 lsr
 lsr
 tax
 ldy #22
 jsr rc_cls
 rts

; classify the tile at X, Y and keep the worst in rc_hit (1 grass, 2 coin, 3 obstacle)
rc_cls
 stx rc_tmp
 sty rc_tmp2
 jsr getc
 cmp #T_COIN
 beq @coin
 cmp #T_OB0
 bcc @g
 cmp #T_OB1+1
 bcs @g
 lda #3
 bne @s
@g cmp #T_G
 bne @r
 lda #1
 bne @s
@coin ldx rc_tmp
 ldy rc_tmp2
 lda #T_RD
 jsr plot
 lda #2
@s cmp rc_hit
 bcc @r
 sta rc_hit
@r rts

; opponents: spawn and steer
rc_enemies
 lda frame
 and #63
 bne @mv
 jsr random
 and #RC_NEN
 bne @mv
 ldx #2
@f lda rc_ea,x
 beq @free
 dex
 bpl @f
 bmi @mv
@free lda #1
 sta rc_ea,x
 lda #24
 sta rc_ey,x
 jsr random
 and #7
 tay
 lda rc_lane,y
 sta rc_eo,x
@mv ldx #2
@l lda rc_ea,x
 beq @n
 ; the road centre under it
 lda rc_ey,x
 lsr
 lsr
 lsr
 tay
 lda rc_cen,y
 asl
 asl
 asl
 sec
 sbc #32
 clc
 adc rc_eo,x
 sta rc_ex,x
 ; slower than the player: drifts up a little each frame
 lda frame
 and #1
 beq @nu
 lda rc_ey,x
 sec
 sbc #1
 sta rc_ey,x
@nu
 ; crash?
 lda rc_ex,x
 sec
 sbc rc_px
 clc
 adc #13
 cmp #27
 bcs @n
 lda rc_ey,x
 sec
 sbc #170
 clc
 adc #17
 cmp #35
 bcs @n
 lda #1
 sta rc_dead
@n dex
 bpl @l
 rts

rc_sprites
 lda #0
 sta rc_sd
 lda rc_px
 clc
 adc #56
 sta spx
 bcc @a
 lda #1
 sta rc_sd
@a lda #170+50
 sta spy
 lda #1
 sta rc_i
 ldx #0
@e lda rc_ea,x
 beq @off
 lda rc_ex,x
 clc
 adc #56
 ldy rc_i
 sta spx,y
 bcc @c
 lda rc_sd
 ora rc_bit,y
 sta rc_sd
@c lda rc_ey,x
 clc
 adc #50
 sta spy,y
 jmp @n
@off ldy rc_i
 lda #0
 sta spy,y
@n inx
 inc rc_i
 cpx #3
 bne @e
 lda rc_sd
 sta spmsb
 ; enable
 lda #1
 ldx #0
@x ldy rc_ea,x
 beq @nx
 ora rc_bit+1,x
@nx inx
 cpx #3
 bne @x
 sta spen
 rts

rc_bit .byt 1,2,4,8
rc_dirs .byt $ff,0,1,0
rc_ints .byt 4,3,2
rc_lane .byt $f4,$f8,$fc,0,0,4,8,12
rc_hit .byt 0
rc_ea .dsb 3,0
rc_ey .dsb 3,0
rc_ex .dsb 3,0
rc_eo .dsb 3,0
rc_row .dsb 40,0
rc_cen .dsb 25,20
s_time .byt 20,9,13,5,32,$ff
s_dist .byt 4,9,19,20,32,$ff
