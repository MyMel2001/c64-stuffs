; ===========================================================================
; Sokoban engine - push every box onto a goal. The screen is the state.
; Equates: T_WALL T_FLOOR T_GOAL T_BOX T_BOXG T_PL T_PLG, SK_NLEV
; Data: sk_levlo sk_levhi; level: budget, w, h, w*h cells (0 outside 1 wall 2 floor 3 goal 4 box 5 box on goal 6 player 7 player on goal)
; ===========================================================================
sk_px    = gz
sk_py    = gz+1
sk_left  = gz+2
sk_mv    = gz+3
sk_ox    = gz+4
sk_oy    = gz+5
sk_w     = gz+6
sk_h     = gz+7
sk_dx    = gz+8
sk_dy    = gz+9
sk_t1    = gz+10
sk_t2    = gz+11
sk_x     = gz+12
sk_y     = gz+13
sk_hold  = gz+14
sk_lp    = gz+15        ; 2

g_init
g_newgame
 rts

g_respawn
g_newlevel
 lda level
 sec
 sbc #1
@m cmp #SK_NLEV
 bcc @ok
 sbc #SK_NLEV
 bcs @m
@ok tax
 lda sk_levlo,x
 sta sk_lp
 lda sk_levhi,x
 sta sk_lp+1
sk_load
 ; budget, size
 ldy #0
 lda (sk_lp),y
 sta sk_mv
 iny
 lda (sk_lp),y
 sta sk_w
 iny
 lda (sk_lp),y
 sta sk_h
 lda #40
 sec
 sbc sk_w
 lsr
 sta sk_ox
 lda #23
 sec
 sbc sk_h
 lsr
 clc
 adc #1
 sta sk_oy
 lda #0
 sta sk_left
 sta sk_hold
 ; the cells
 lda sk_lp
 clc
 adc #3
 sta ptr3
 lda sk_lp+1
 adc #0
 sta ptr3+1
 lda #0
 sta sk_y
@r lda #0
 sta sk_x
@c ldy #0
 lda (ptr3),y
 inc ptr3
 bne @n
 inc ptr3+1
@n tax
 cmp #4
 bne @n4
 inc sk_left
@n4 cmp #6
 bcc @n6
 ; the player
 pha
 lda sk_x
 clc
 adc sk_ox
 sta sk_px
 lda sk_y
 clc
 adc sk_oy
 sta sk_py
 pla
@n6 tax
 lda sk_tiles,x
 pha
 lda sk_x
 clc
 adc sk_ox
 tax
 lda sk_y
 clc
 adc sk_oy
 tay
 pla
 jsr plot
 inc sk_x
 lda sk_x
 cmp sk_w
 bne @c
 inc sk_y
 lda sk_y
 cmp sk_h
 bne @r
 lda #0
 rts

sk_tiles .byt $20,T_WALL,T_FLOOR,T_GOAL,T_BOX,T_BOXG,T_PL,T_PLG

g_frame
 ; moves left
 lda frame
 and #7
 bne @nm
 lda #7
 sta tcol
 ldx #1
 ldy #24
 lda #<s_moves
 sta ptr
 lda #>s_moves
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda sk_mv
 ldx #8
 ldy #24
 jsr pdec3
@nm
 ; fire: start the level again
 lda joyn
 and #16
 beq @mv
 lda level
 sec
 sbc #1
@m cmp #SK_NLEV
 bcc @ok
 sbc #SK_NLEV
 bcs @m
@ok tax
 lda sk_levlo,x
 sta sk_lp
 lda sk_levhi,x
 sta sk_lp+1
 jsr sk_load
 lda #0
 rts
@mv
 ; which way
 lda joy
 and #15
 beq @rel
 lda joyn
 and #15
 bne @go
 inc sk_hold
 lda sk_hold
 cmp #12
 bcc @none
 lda frame
 and #3
 bne @none
 lda joy
 jmp @dirs
@go lda #0
 sta sk_hold
 lda joyn
@dirs
 ldx #0
 ldy #0
 lsr
 bcc @u
 ldy #$ff
 bne @st
@u lsr
 bcc @d
 ldy #1
 bne @st
@d lsr
 bcc @l
 ldx #$ff
 bne @st
@l lsr
 bcc @none
 ldx #1
@st stx sk_dx
 sty sk_dy
 jsr sk_step
 lda sk_left
 bne @ch
 ; level done: bonus for the moves left
 lda sk_mv
 sta sk_t1
@bn
 SCORE(2,0)
 dec sk_t1
 bne @bn
 lda #2
 rts
@ch lda sk_mv
 beq @out
@none lda #0
 rts
@rel lda #0
 sta sk_hold
 rts
@out lda #1
 rts

; one step in (sk_dx, sk_dy), pushing a box if there is one
sk_step
 lda sk_px
 clc
 adc sk_dx
 sta sk_x
 lda sk_py
 clc
 adc sk_dy
 sta sk_y
 ldx sk_x
 ldy sk_y
 jsr getc
 sta sk_t1
 cmp #T_FLOOR
 beq @free
 cmp #T_GOAL
 beq @free
 cmp #T_BOX
 beq @push
 cmp #T_BOXG
 beq @push
 rts
@push
 ; the cell behind the box
 lda sk_x
 clc
 adc sk_dx
 tax
 lda sk_y
 clc
 adc sk_dy
 tay
 jsr getc
 cmp #T_FLOOR
 beq @fl
 cmp #T_GOAL
 beq @gl
 rts
@gl dec sk_left
 lda #T_BOXG
 pha
 SCORE(10,0)
 lda #SFX_GET
 jsr sfx
 jmp @put
@fl lda #T_BOX
 pha
 lda #SFX_STEP
 jsr sfx
@put lda sk_x
 clc
 adc sk_dx
 tax
 lda sk_y
 clc
 adc sk_dy
 tay
 pla
 jsr plot
 ; the box leaves its cell: a goal under it?
 lda sk_t1
 cmp #T_BOXG
 bne @free
 inc sk_left
 lda #T_GOAL
 sta sk_t1
 ; fall through: the player steps on a goal
 lda #T_PLG
 bne @stepin
@free
 lda sk_t1
 cmp #T_GOAL
 beq @pg
 cmp #T_BOXG
 beq @pg
 lda #T_PL
 bne @stepin
@pg lda #T_PLG
@stepin pha
 ; the old cell
 ldx sk_px
 ldy sk_py
 jsr getc
 ldx sk_px
 ldy sk_py
 cmp #T_PLG
 beq @og
 lda #T_FLOOR
 bne @oc
@og lda #T_GOAL
@oc jsr plot
 lda sk_x
 sta sk_px
 lda sk_y
 sta sk_py
 ldx sk_px
 ldy sk_py
 pla
 jsr plot
 dec sk_mv
 rts

s_moves .byt 13,15,22,5,19,32,$ff
