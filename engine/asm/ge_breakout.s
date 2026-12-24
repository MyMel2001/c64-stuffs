; ===========================================================================
; Breakout engine - paddle and ball are sprites, walls and bricks are characters.
; Equates: T_WALL T_BR (brick tiles, 2 per type: left half, right half; types 1-7 colours, 8 hard, 9 steel, 10 wide, 11 life,
;   12 slow, 13 cracked) PADY BR_SPEED0 BR_PSPEED BR_NLAY BR_ROWS BR_ROW0
;   defines: BR_WIDE (wide paddle), BR_GRAV (ball gravity), BR_INVERT (mirrored controls)
; Data: br_laylo, br_layhi (BR_ROWS rows of 19 brick types per layout), sprites: SP_PAD, SP_BALL pointers
; ===========================================================================
br_bxl   = gz
br_bxh   = gz+1
br_byl   = gz+2
br_byh   = gz+3
br_vx    = gz+4
br_vy    = gz+5
br_pdl   = gz+6
br_pdh   = gz+7
br_stuck = gz+8
br_left  = gz+9
br_pw    = gz+10         ; paddle width in pixels
br_wt    = gz+11         ; wide paddle timer
br_slow  = gz+12
br_spd   = gz+13
br_tx    = gz+14
br_txh   = gz+15
br_ty    = gz+16
br_t1    = gz+17
br_t2    = gz+18
br_col   = gz+19
br_row   = gz+20
br_hit   = gz+21
br_pxl   = gz+22
br_pxh   = gz+23
br_pyl   = gz+24
br_cnt   = gz+25
br_lp    = gz+26         ; 2
br_x     = gz+28
br_y     = gz+29
br_sg    = gz+30

g_init
g_newgame
 rts

g_newlevel
 lda #0
 sta br_wt
 sta br_slow
 ; the border: left and right columns, top row
 ldx #0
@t ldy #1
 lda #T_WALL
 stx br_x
 jsr plot
 ldx br_x
 inx
 cpx #40
 bne @t
 ldy #2
@s sty br_y
 ldx #0
 lda #T_WALL
 jsr plot
 ldx #39
 ldy br_y
 lda #T_WALL
 jsr plot
 ldy br_y
 iny
 cpy #25
 bne @s
 ; the bricks of this level
 lda level
 sec
 sbc #1
@m cmp #BR_NLAY
 bcc @mk
 sbc #BR_NLAY
 bcs @m
@mk tax
 lda br_laylo,x
 sta br_lp
 lda br_layhi,x
 sta br_lp+1
 lda #0
 sta br_left
 sta br_row
@r lda #0
 sta br_col
@c
 ldy #0
 lda (br_lp),y
 sta br_t1
 inc br_lp
 bne @i
 inc br_lp+1
@i lda br_t1
 beq @nx
 cmp #9
 beq @nc
 inc br_left
@nc lda br_t1
 asl
 clc
 adc #T_BR
 sta br_t2
 lda br_col
 asl
 clc
 adc #1
 tax
 lda br_row
 clc
 adc #BR_ROW0
 tay
 lda br_t2
 jsr plot
 lda br_col
 asl
 clc
 adc #2
 tax
 lda br_row
 clc
 adc #BR_ROW0
 tay
 lda br_t2
 clc
 adc #1
 jsr plot
@nx inc br_col
 lda br_col
 cmp #19
 bne @c
 inc br_row
 lda br_row
 cmp #BR_ROWS
 bne @r
 ; speed from the level
 lda level
 asl
 asl
 clc
 adc #BR_SPEED0
 cmp #BR_SPEED0+24
 bcc @sp
 lda #BR_SPEED0+24
@sp sta br_spd
 jmp br_serve

g_respawn
br_serve
 lda #0
 sta br_stuck
 inc br_stuck
#ifdef BR_WIDE
 lda #48
#else
 lda #24
#endif
 sta br_pw
#ifdef BR_WIDE
 lda #1
#else
 lda #0
#endif
 sta spxe
 lda #0
 sta br_wt
 lda #160
 sta br_pdl
 lda #0
 sta br_pdh
 lda #SP_PAD
 sta sppt
 lda #SP_BALL
 sta sppt+1
 lda #1
 sta spcol
 lda #7
 sta spcol+1
 lda #3
 sta spen
 lda #PADY
 sta spy
 jsr br_place
 rts

; paddle and ball on the sprite registers
br_place
 lda br_pdl
 sta spx
 lda spmsb
 and #$fe
 ldx br_pdh
 beq @p
 ora #1
@p sta spmsb
 ; the ball
 lda br_stuck
 beq @free
 ; sitting on the paddle
 lda br_pw
 lsr
 sec
 sbc #4
 clc
 adc br_pdl
 sta br_pxl
 lda br_pdh
 adc #0
 sta br_pxh
 lda #PADY-8
 sta br_pyl
 jmp @set
@free
 ; pixel position from the 1/16 pixel position
 lda br_bxl
 lsr
 lsr
 lsr
 lsr
 sta br_t1
 lda br_bxh
 asl
 asl
 asl
 asl
 ora br_t1
 sta br_pxl
 lda br_bxh
 lsr
 lsr
 lsr
 lsr
 sta br_pxh
 lda br_byl
 lsr
 lsr
 lsr
 lsr
 sta br_t1
 lda br_byh
 asl
 asl
 asl
 asl
 ora br_t1
 sta br_pyl
@set lda br_pxl
 sta spx+1
 lda br_pyl
 sta spy+1
 lda spmsb
 and #$fd
 ldx br_pxh
 beq @b
 ora #2
@b sta spmsb
 rts

; the tile code under pixel (br_txh:br_tx, br_ty) in A, row in br_row, column br_col; $ff if above the playfield
br_look
 lda br_tx
 sec
 sbc #24
 sta br_t1
 lda br_txh
 sbc #0
 lsr
 ror br_t1
 lsr br_t1
 lsr br_t1
 lda br_t1
 cmp #40
 bcs @out
 sta br_col
 lda br_ty
 sec
 sbc #50
 bcc @out
 lsr
 lsr
 lsr
 cmp #25
 bcs @out
 sta br_row
 tay
 ldx br_col
 jmp getc
@out lda #$ff
 rts

; test the point and handle bricks; carry set if it is solid
br_probe
 jsr br_look
 cmp #$ff
 beq @s2
 cmp #T_WALL
 bne @n3
@s2 sec
 rts
@n3
 cmp #T_BR+2
 bcc @free
 cmp #T_BR+28
 bcs @free
 ; a brick: the type
 sec
 sbc #T_BR
 sta br_t1
 lsr
 sta br_t2         ; the type
 lda br_t1
 and #1
 beq @left
 dec br_col        ; it was the right half
@left lda br_t2
 cmp #9
 beq @solid        ; steel
 cmp #8
 bne @norm
 lda #13           ; hard: one hit makes it cracked
 sta br_t2
 jsr br_setbrick
 lda #SFX_HIT
 jsr sfx
 SCORE(5,0)
 jmp @solid
@norm
 ; the brick is gone
 lda br_t2
 pha
 lda #0
 sta br_t2
 jsr br_setbrick
 dec br_left
 pla
 cmp #10
 bne @n10
 lda #200
 sta br_wt
 lda #48
 sta br_pw
 lda #1
 sta spxe
 jmp @sc
@n10 cmp #11
 bne @n11
 lda lives
 cmp #9
 bcs @sc
 inc lives
 jmp @sc
@n11 cmp #12
 bne @sc
 lda #200
 sta br_slow
@sc lda #SFX_GET
 jsr sfx
 SCORE($10,0)
@solid sec
 rts
@free clc
 rts

; draw brick type br_t2 at column br_col (brick column 0-18 is read from the screen column: 2*c+1), row br_row
br_setbrick
 lda br_col
 tax
 lda br_t2
 beq @e
 asl
 clc
 adc #T_BR
 jmp @d
@e lda #$20
@d sta br_t1
 ldy br_row
 lda br_t1
 jsr plot
 ldx br_col
 inx
 ldy br_row
 lda br_t1
 cmp #$20
 beq @p
 clc
 adc #1
@p jmp plot

g_frame
 ; ---- the paddle
 lda joy
#ifdef BR_INVERT
 tax
 and #4
 beq @a1
 lda #8
 sta br_t1
 jmp @a2
@a1 txa
 and #8
 beq @a3
 lda #4
 sta br_t1
 jmp @a2
@a3 lda #0
 sta br_t1
@a2 lda br_t1
#endif
 tax
 and #4
 beq @nl
 lda br_pdl
 sec
 sbc #BR_PSPEED
 sta br_pdl
 lda br_pdh
 sbc #0
 sta br_pdh
@nl txa
 and #8
 beq @nr
 lda br_pdl
 clc
 adc #BR_PSPEED
 sta br_pdl
 lda br_pdh
 adc #0
 sta br_pdh
@nr
 ; keep it between the walls: x from 32 to 336 - width
 lda br_pdh
 bmi @lo
 bne @chk
 lda br_pdl
 cmp #32
 bcs @chk
@lo lda #32
 sta br_pdl
 lda #0
 sta br_pdh
@chk lda #<336
 sec
 sbc br_pw
 sta br_t1
 lda #>336
 sbc #0
 sta br_t2
 lda br_pdh
 cmp br_t2
 bcc @pok
 bne @hi
 lda br_pdl
 cmp br_t1
 bcc @pok
 beq @pok
@hi lda br_t1
 sta br_pdl
 lda br_t2
 sta br_pdh
@pok
 ; the wide paddle wears off
 lda br_wt
 beq @nw
 lda frame
 and #3
 bne @nw
 dec br_wt
 bne @nw
#ifndef BR_WIDE
 lda #24
 sta br_pw
 lda #0
 sta spxe
#endif
@nw lda br_slow
 beq @ns
 lda frame
 and #3
 bne @ns
 dec br_slow
@ns lda br_stuck
 beq @move
 ; waiting on the paddle
 jsr br_place
 lda joyn
 and #16
 beq @ret0
 lda #0
 sta br_stuck
 ; the ball starts at the paddle position, going up
 lda br_pxl
 sta br_t1
 lda br_pxh
 sta br_t2
 jsr br_mul16
 lda br_t1
 sta br_bxl
 lda br_t2
 sta br_bxh
 lda #PADY-9
 sta br_t1
 lda #0
 sta br_t2
 jsr br_mul16
 lda br_t1
 sta br_byl
 lda br_t2
 sta br_byh
 lda frame
 and #7
 tax
 lda br_startvx,x
 sta br_vx
 lda br_spd
 eor #$ff
 clc
 adc #1
 sta br_vy
 lda #SFX_SHOT
 jsr sfx
 jmp br_ok
@ret0 lda #0
 rts
@move
 ; ---- the ball moves horizontally
 lda br_slow
 beq @fast
 ; slow: move at 3/4 speed by skipping every fourth frame
 lda frame
 and #3
 beq @ret0
@fast
 ; x step
 lda br_vx
 sta br_t1
 jsr br_signext
 lda br_bxl
 clc
 adc br_vx
 sta br_bxl
 lda br_bxh
 adc br_sg
 sta br_bxh
 jsr br_place
 ; leading edge probes
 lda br_vx
 bmi @west
 lda br_pxl
 clc
 adc #7
 sta br_tx
 lda br_pxh
 adc #0
 sta br_txh
 jmp @xp
@west lda br_pxl
 sta br_tx
 lda br_pxh
 sta br_txh
@xp lda br_pyl
 clc
 adc #1
 sta br_ty
 jsr br_probe
 bcs @xhit
 lda br_pyl
 clc
 adc #6
 sta br_ty
 jsr br_probe
 bcc @ydo
@xhit
 ; undo the step and turn around
 lda br_vx
 jsr br_signext
 lda br_bxl
 sec
 sbc br_vx
 sta br_bxl
 lda br_bxh
 sbc br_sg
 sta br_bxh
 lda br_vx
 eor #$ff
 clc
 adc #1
 sta br_vx
@ydo
 ; y step
 lda br_vy
 bpl @yp
 lda #$ff
 bne @ys
@yp lda #0
@ys sta br_sg
#ifdef BR_GRAV
 lda frame
 and #7
 bne @ng
 lda br_vy
 cmp #40
 bpl @ng
 inc br_vy
@ng
#endif
 lda br_byl
 clc
 adc br_vy
 sta br_byl
 lda br_byh
 adc br_sg
 sta br_byh
 jsr br_place
 lda br_vy
 bmi @north
 lda br_pyl
 clc
 adc #7
 sta br_ty
 jmp @yp2
@north lda br_pyl
 sta br_ty
@yp2 lda br_pxl
 clc
 adc #1
 sta br_tx
 lda br_pxh
 adc #0
 sta br_txh
 jsr br_probe
 bcs @yhit
 lda br_pxl
 clc
 adc #6
 sta br_tx
 lda br_pxh
 adc #0
 sta br_txh
 jsr br_probe
 bcc @pad
@yhit
 lda br_vy
 jsr br_signext2
 lda br_byl
 sec
 sbc br_vy
 sta br_byl
 lda br_byh
 sbc br_sg
 sta br_byh
 lda br_vy
 eor #$ff
 clc
 adc #1
 sta br_vy
 jsr br_place
@pad
 ; the paddle
 lda br_vy
 bpl @pd1
 jmp br_ok
@pd1 lda br_pyl
 clc
 adc #8
 cmp #PADY
 bcs @pd2
 jmp br_ok
@pd2 cmp #PADY+8
 bcc @pd3
 jmp br_nopad
@pd3 lda br_pxl
 sec
 sbc br_pdl
 sta br_t1
 lda br_pxh
 sbc br_pdh
 sta br_t2
 bmi @neg
 bne br_nopad
 lda br_t1
 cmp br_pw
 bcs br_nopad
 jmp @hit
@neg cmp #$ff
 bne br_nopad
 lda br_t1
 cmp #$f9
 bcc br_nopad
@hit
 ; bounce: the hit position decides the angle
 lda br_t1
 clc
 adc #4
 sta br_t1
 lda br_pw
 lsr
 sta br_t2
 lda br_t1
 sec
 sbc br_t2
 sta br_t1
 cmp #$80
 ror
 clc
 adc br_t1
 sta br_vx
 bpl @cp
 cmp #$d4
 bcs @cok
 lda #$d4
 sta br_vx
 jmp @cok
@cp cmp #45
 bcc @cok
 lda #44
 sta br_vx
@cok
 ; vertical speed keeps the total speed roughly constant
 lda br_vx
 bpl @ab
 eor #$ff
 clc
 adc #1
@ab lsr
 sta br_t1
 lda br_spd
 sec
 sbc br_t1
 cmp #18
 bcs @vk
 lda #18
@vk eor #$ff
 clc
 adc #1
 sta br_vy
 lda #PADY-9
 sta br_t1
 lda #0
 sta br_t2
 jsr br_mul16
 lda br_t1
 sta br_byl
 lda br_t2
 sta br_byh
 lda #SFX_STEP
 jsr sfx
 jsr br_place
 jmp br_ok
br_nopad
 ; lost below the paddle
 lda br_pyl
 cmp #240
 bcc br_ok
 lda #1
 rts
br_ok
 lda br_left
 bne @go
 lda #2
 rts
@go lda #0
 rts

; br_t2:br_t1 times 16
br_mul16
 asl br_t1
 rol br_t2
 asl br_t1
 rol br_t2
 asl br_t1
 rol br_t2
 asl br_t1
 rol br_t2
 rts

; sign extension of A (a signed byte already in br_vx / br_vy) into br_sg
br_signext
 lda br_vx
br_signext2
 bpl @p
 lda #$ff
 bne @s
@p lda #0
@s sta br_sg
 rts

br_startvx .byt $f4,$f8,$fc,$fe,2,4,8,12
