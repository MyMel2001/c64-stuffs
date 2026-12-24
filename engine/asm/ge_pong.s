; ===========================================================================
; Pong engine - ball and two paddles (sprites). One player against the computer, or two players (TWO_PLAYERS).
; Defines: PG_SQUASH (a wall instead of the second paddle), PG_GRAV (gravity), PG_BUMP (bumper tiles in the field), PG_ACC (the ball speeds up), TWO_PLAYERS
; Equates: PG_PH (paddle height 21 or 42), PG_SP0 PG_SPMAX PG_CPU PG_TARGET (points for a level), PG_SERVE, T_WALL T_NET T_BMP SP_BALL SP_PAD
; ===========================================================================
pg_bx    = gz
pg_by    = gz+1
pg_vx    = gz+2
pg_vy    = gz+3
pg_p1    = gz+4
pg_p2    = gz+5
pg_pts   = gz+6
pg_sp    = gz+7
pg_ser   = gz+8
pg_t     = gz+9
pg_t2    = gz+10
pg_l2    = gz+11
pg_hits  = gz+12
pg_ox    = gz+13
pg_oy    = gz+14

g_init
g_newgame
 lda #3
 sta pg_l2
 rts

g_newlevel
 lda #0
 sta pg_pts
 lda level
 clc
 adc #PG_SP0-1
 cmp #PG_SPMAX
 bcc @s
 lda #PG_SPMAX
@s sta pg_sp
 ; the field
 lda #1
 sta pg_t
@w lda #0
 sta pg_t2
@wl ldx pg_t2
 ldy pg_t
 lda #T_WALL
 jsr plot
 inc pg_t2
 lda pg_t2
 cmp #40
 bne @wl
 lda pg_t
 cmp #23
 beq @wd
 lda #23
 sta pg_t
 bne @w
@wd
#ifdef PG_SQUASH
 lda #2
 sta pg_t
@sq ldx #33
 ldy pg_t
 lda #T_WALL
 jsr plot
 ldx #34
 ldy pg_t
 lda #T_WALL
 jsr plot
 inc pg_t
 lda pg_t
 cmp #23
 bne @sq
#endif
 ; the net
 ldy #2
@n lda #T_NET
 ldx #20
 sty pg_t
 jsr plot
 ldy pg_t
 iny
 iny
 cpy #23
 bcc @n
#ifdef PG_BUMP
 ; a few bumpers: level dependent positions
 lda level
 and #3
 asl
 sta pg_t2
 asl
 clc
 adc pg_t2
 tax
 lda #3
 sta pg_t
@b ldy pg_bump+1,x
 lda pg_bump,x
 stx pg_t2
 tax
 lda #T_BMP
 jsr plot
 ldx pg_t2
 inx
 inx
 dec pg_t
 bne @b
#endif
 ; sprites
 lda #0
 sta spmc
 sta spxe
 sta spmsb
 lda #PG_BIG
 sta spye
 lda #SP_BALL
 sta sppt
 lda #SP_PAD
 sta sppt+1
 sta sppt+2
 lda #1
 sta spcol
 lda #PG_C1
 sta spcol+1
 lda #PG_C2
 sta spcol+2
 lda #3
 sta pg_hits
g_respawn
#ifdef PG_SQUASH
 lda #3
#else
 lda #7
#endif
 sta spen
 lda #96-PG_PH/2
 sta pg_p1
 sta pg_p2
 lda #PG_SERVE
 sta pg_ser
 jsr pg_serve
 jsr pg_sprites
 lda #0
 rts

pg_serve
 lda #108
 sta pg_bx
 lda #92
 sta pg_by
 lda pg_sp
 sta pg_vx
 jsr random
 and #1
 beq @a
 lda #0
 sec
 sbc pg_vx
 sta pg_vx
@a jsr random
 and #3
 tax
 lda pg_vys,x
 sta pg_vy
 rts
pg_vys .byt 1,$ff,2,$fe

; sprite registers from the game positions
pg_sprites
 lda #0
 sta pg_t
 lda pg_bx
 clc
 adc #56
 sta spx
 bcc @a
 lda #1
 sta pg_t
@a lda pg_by
 clc
 adc #50
 sta spy
 lda #PG_X1L
 sta spx+1
 lda #PG_X2L
 sta spx+2
 lda pg_t
 ora #4
 sta spmsb
 lda pg_p1
 clc
 adc #50
 sta spy+1
 lda pg_p2
 clc
 adc #50
 sta spy+2
 rts

; carry set when the ball overlaps a paddle at Y = A
pg_ovl
 sta pg_t2
 lda pg_by
 clc
 adc #8
 cmp pg_t2
 bcc @no
 beq @no
 lda pg_t2
 clc
 adc #PG_PH
 cmp pg_by
 bcc @no
 beq @no
 sec
 rts
@no clc
 rts

g_frame
 ; paddle 1
 lda joy
 and #1
 beq @u
 lda pg_p1
 sec
 sbc #3
 cmp #16
 bcs @o1
 lda #16
@o1 sta pg_p1
@u lda joy
 and #2
 beq @d
 lda pg_p1
 clc
 adc #3
 cmp #184-PG_PH
 bcc @o2
 lda #184-PG_PH
@o2 sta pg_p1
@d
#ifndef PG_SQUASH
 jsr pg_paddle2
#endif
#ifdef TWO_PLAYERS
 lda frame
 and #7
 bne @np
 lda #7
 sta tcol
 ldx #28
 ldy #24
 lda #<s_p2
 sta ptr
 lda #>s_p2
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda pg_l2
 ldx #34
 ldy #24
 jsr pdec3
@np
#endif
 lda pg_ser
 beq @play
 dec pg_ser
 jmp @done
@play
#ifdef PG_GRAV
 lda frame
 and #3
 bne @ng
 lda pg_vy
 cmp #6
 bpl @ng
 inc pg_vy
@ng
#endif
 lda pg_bx
 sta pg_ox
 clc
 adc pg_vx
 sta pg_bx
#ifdef PG_BUMP
 jsr pg_tile
 bcc @nbx
 lda pg_ox
 sta pg_bx
 jsr pg_flipx
@nbx
#endif
 lda pg_by
 sta pg_oy
 clc
 adc pg_vy
 sta pg_by
#ifdef PG_BUMP
 jsr pg_tile
 bcc @nby
 lda pg_oy
 sta pg_by
 jsr pg_flipy
@nby
#endif
 ; the walls above and below
 lda pg_by
 cmp #$e0
 bcs @top
 cmp #177
 bcs @floor
 cmp #16
 bcs @t2
@top lda #16
 sta pg_by
 jsr pg_flipy
 jmp @t2
@floor lda #176
 sta pg_by
 jsr pg_flipy
#ifdef PG_GRAV
 lda pg_vy
 cmp #$fd
 bcc @t2
 lda #$fd
 sta pg_vy
#endif
@t2
 lda pg_vx
 bmi @left
 jmp @right
@left
 lda pg_bx
 cmp #232
 bcc @l1
 jmp pg_lost1
@l1 cmp #PG_X1+8
 bcs @nh
 lda pg_p1
 jsr pg_ovl
 bcc @l2
 lda pg_p1
 jsr pg_bounce
 lda #PG_X1+8
 sta pg_bx
 jmp @nh
@l2 lda pg_bx
 cmp #5
 bcs @nh
 jmp pg_lost1
@right
 lda pg_bx
#ifdef PG_SQUASH
 cmp #PG_X2-8
 bcc @nh
 lda #PG_X2-8
 sta pg_bx
 lda #0
 sec
 sbc pg_vx
 sta pg_vx
 lda #SFX_SHOT
 jsr sfx
 jsr pg_ret
 jmp @nh
#else
 cmp #PG_X2-8
 bcc @nh
 lda pg_p2
 jsr pg_ovl
 bcc @r2
 lda pg_p2
 jsr pg_bounce
 lda #PG_X2-8
 sta pg_bx
 jmp @nh
@r2 lda pg_bx
 cmp #PG_X2+14
 bcc @nh
 jmp pg_lost2
#endif
@nh
@done
 jsr pg_sprites
#ifdef PG_SQUASH
 lda pg_won
 beq @nw
 lda #0
 sta pg_won
 sta spen
 lda #2
 rts
@nw
#endif
 lda #0
 rts

s_p2 .byt 16,50,32,12,9,22,5,19,32,$ff

pg_flipx
 lda #0
 sec
 sbc pg_vx
 sta pg_vx
 lda #SFX_HIT
 jmp sfx
pg_flipy
 lda #0
 sec
 sbc pg_vy
 sta pg_vy
 rts

; carry set when the ball centre is inside a bumper
pg_tile
 lda pg_bx
 clc
 adc #32+4
 lsr
 lsr
 lsr
 tax
 lda pg_by
 clc
 adc #4
 lsr
 lsr
 lsr
 tay
 jsr getc
 cmp #T_BMP
 beq @y
 clc
 rts
@y sec
 rts

; the ball hit a paddle at Y A: new directions
pg_bounce
 sta pg_t
 lda pg_by
 clc
 adc #4
 sec
 sbc pg_t
 sec
 sbc #PG_PH/2
 ; A = offset from the paddle centre (signed)
 cmp #$80
 ror
 cmp #$80
 ror
 ; clamp to +-4
 bmi @neg
 cmp #5
 bcc @sv
 lda #4
 bne @sv
@neg cmp #$fc
 bcs @sv
 lda #$fc
@sv sta pg_vy
 lda #0
 sec
 sbc pg_vx
 sta pg_vx
 ; the ball speeds up
#ifdef PG_ACC
 inc pg_hits
 lda pg_hits
 and #3
 bne @na
 lda pg_sp
 cmp #PG_SPMAX
 bcs @na
 inc pg_sp
@na
#endif
 ; the length of the speed
 lda pg_vx
 bmi @m
 lda pg_sp
 sta pg_vx
 jmp @sd
@m lda #0
 sec
 sbc pg_sp
 sta pg_vx
@sd lda #SFX_SHOT
 jsr sfx
 jsr pg_ret
 rts

; a return counts in the squash game
pg_ret
#ifdef PG_SQUASH
 SCORE(5,0)
 inc pg_pts
 lda pg_pts
 cmp #PG_TARGET
 bcc @r
 lda #1
 sta pg_won
@r
#endif
 rts
pg_won .byt 0

#ifndef PG_SQUASH
pg_paddle2
#ifdef TWO_PLAYERS
 lda joyb
 and #1
 beq @u
 lda pg_p2
 sec
 sbc #3
 cmp #16
 bcs @o1
 lda #16
@o1 sta pg_p2
@u lda joyb
 and #2
 beq @d
 lda pg_p2
 clc
 adc #3
 cmp #184-PG_PH
 bcc @o2
 lda #184-PG_PH
@o2 sta pg_p2
@d rts
#else
 ; the computer follows the ball when it comes its way
 lda pg_vx
 bmi @centre
 lda pg_by
 clc
 adc #4
 sec
 sbc #PG_PH/2
 sta pg_t
 jmp @move
@centre lda #96-PG_PH/2
 sta pg_t
@move lda pg_p2
 cmp pg_t
 beq @r
 bcc @down
 sec
 sbc #PG_CPU
 cmp #16
 bcs @s
 lda #16
 bne @s
@down clc
 adc #PG_CPU
 cmp #184-PG_PH
 bcc @s
 lda #184-PG_PH
@s sta pg_p2
@r rts
#endif
#endif

pg_lost1
 lda #0
 sta spen
 lda #1
 rts

pg_lost2
 lda #SFX_BONUS
 jsr sfx
 SCORE(10,0)
 inc pg_pts
#ifdef TWO_PLAYERS
 dec pg_l2
 bne @c
 lda #0
 sta spen
 lda #3
 rts
@c
#endif
 lda pg_pts
 cmp #PG_TARGET
 bcc @again
 lda #0
 sta spen
 lda #2
 rts
@again
 lda #PG_SERVE
 sta pg_ser
 jsr pg_serve
 lda #0
 rts
