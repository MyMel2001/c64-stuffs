; ===========================================================================
; Lights engine - a grid of cells; pressing a cell changes it and its neighbours by a pattern (lights out and relatives).
; Equates: T_S (12 tiles: state*4 + kind), LO_N (grid size 3-8), LO_CS (cell size in tiles 2-3), LO_ST (states 2-3), LO_BASE LO_STEP (number of scrambling presses),
;   SP_CUR (cursor sprite), LO_MOVES (extra moves allowed, per scramble press x/2)
; Data: lo_pat: dx,dy pairs (signed) ending $80
; ===========================================================================
lo_ox    = gz
lo_oy    = gz+1
lo_cx    = gz+2
lo_cy    = gz+3
lo_mv    = gz+4
lo_pres  = gz+5
lo_x     = gz+6
lo_y     = gz+7
lo_px    = gz+8
lo_py    = gz+9
lo_t     = gz+10
lo_i     = gz+11
lo_j     = gz+12
lo_s0    = gz+13
lo_s1    = gz+14
lo_k     = gz+15
lo_dr    = gz+16
lo_last  = gz+17

g_init
g_newgame
 rts

g_newlevel
 lda rnd
 sta lo_s0
 lda rnd+1
 sta lo_s1
 jmp lo_make
g_respawn
 lda lo_s0
 sta rnd
 lda lo_s1
 sta rnd+1
lo_make
 ; origin of the grid
 lda #LO_N*LO_CS
 sta lo_t
 lda #40
 sec
 sbc lo_t
 lsr
 sta lo_ox
 lda #23
 sec
 sbc lo_t
 lsr
 clc
 adc #1
 sta lo_oy
 ; clear the cells
 ldx #63
 lda #0
@c sta lo_g,x
 dex
 bpl @c
 ; the scramble
 lda level
 asl
 clc
 adc #LO_BASE
 cmp #LO_MAX
 bcc @p
 lda #LO_MAX
@p sta lo_pres
 sta lo_i
@s jsr lo_rnd
 sta lo_x
 jsr lo_rnd
 sta lo_y
 jsr lo_press
 dec lo_i
 bne @s
 ; there must be something to solve
 jsr lo_solved
 bne @ok
 lda #0
 sta lo_x
 sta lo_y
 jsr lo_press
@ok
 lda lo_pres
 lsr
 clc
 adc lo_pres
 clc
 adc #LO_MOVES
#ifdef LO_TRI
 clc
 adc lo_pres
#endif
 sta lo_mv
 lda #0
 sta lo_cx
 sta lo_cy
 jsr lo_drawall
 ; the cursor
 lda #SP_CUR
 sta sppt
 lda #1
 sta spcol
 lda #1
 sta spen
 lda #0
 sta spmc
 sta spmsb
 sta spxe
 sta spye
 jsr lo_cursor
 lda #1
 sta lo_last
 lda #0
 rts

; random number below LO_N
lo_rnd
@l jsr random
 and #7
 cmp #LO_N
 bcs @l
 rts

; press the cell (lo_x, lo_y): every cell of the pattern goes one state on
lo_press
 ldy #0
@l lda lo_pat,y
 cmp #$80
 beq @d
 clc
 adc lo_x
 bmi @n
 cmp #LO_N
 bcs @n
 sta lo_px
 lda lo_pat+1,y
 clc
 adc lo_y
 bmi @n
 cmp #LO_N
 bcs @n
 asl
 asl
 asl
 ora lo_px
 tax
 inc lo_g,x
 lda lo_g,x
 cmp #LO_ST
 bcc @n
 lda #0
 sta lo_g,x
@n iny
 iny
 jmp @l
@d rts

; Z set when everything is off
lo_solved
 ldx #63
@l lda lo_g,x
 bne @r
 dex
 bpl @l
 lda #0
@r rts

lo_drawall
 lda #0
 sta lo_y
@r lda #0
 sta lo_x
@c jsr lo_drawcell
 inc lo_x
 lda lo_x
 cmp #LO_N
 bne @c
 inc lo_y
 lda lo_y
 cmp #LO_N
 bne @r
 rts

; draw cell (lo_x, lo_y)
lo_drawcell
 lda lo_y
 asl
 asl
 asl
 ora lo_x
 tax
 lda lo_g,x
 asl
 asl
 clc
 adc #T_S
 sta lo_t
 lda #0
 sta lo_j
@r ldx lo_y
 ; row on screen = oy + y*cs + j
 lda lo_oy
 clc
 adc lo_csm,x
 clc
 adc lo_j
 sta lo_py
 lda #0
 sta lo_i
@c ldx lo_x
 lda lo_ox
 clc
 adc lo_csm,x
 clc
 adc lo_i
 sta lo_px
 ; the kind of tile: 1 = top row, 2 = left column
 lda #0
 ldx lo_j
 bne @nt
 lda #1
@nt ldx lo_i
 bne @nl
 clc
 adc #2
@nl clc
 adc lo_t
 ldx lo_px
 ldy lo_py
 jsr plot
 inc lo_i
 lda lo_i
 cmp #LO_CS
 bne @c
 inc lo_j
 lda lo_j
 cmp #LO_CS
 bne @r
 rts

lo_csm
 .byt 0,LO_CS,LO_CS*2,LO_CS*3,LO_CS*4,LO_CS*5,LO_CS*6,LO_CS*7

lo_cursor
 ldx lo_cx
 lda lo_csm,x
 clc
 adc lo_ox
 asl
 asl
 asl
 clc
 adc #LO_CS*4+24-12
 sta spx
 ldx lo_cy
 lda lo_csm,x
 clc
 adc lo_oy
 asl
 asl
 asl
 clc
 adc #LO_CS*4+50-10
 sta spy
 rts

g_frame
 ; moves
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
 lda lo_mv
 ldx #8
 ldy #24
 jsr pdec3
@nm
 ; the cursor moves
 lda joyn
 and #1
 beq @a
 lda lo_cy
 beq @a
 dec lo_cy
@a lda joyn
 and #2
 beq @b
 lda lo_cy
 cmp #LO_N-1
 bcs @b
 inc lo_cy
@b lda joyn
 and #4
 beq @c
 lda lo_cx
 beq @c
 dec lo_cx
@c lda joyn
 and #8
 beq @d
 lda lo_cx
 cmp #LO_N-1
 bcs @d
 inc lo_cx
@d jsr lo_cursor
 lda joyn
 and #16
 beq @ret
 ; a press
 lda lo_cx
 sta lo_x
 lda lo_cy
 sta lo_y
 jsr lo_press
 jsr lo_drawall
 lda #SFX_STEP
 jsr sfx
 dec lo_mv
 jsr lo_solved
 bne @ns
 ; solved: score by the moves left
 lda lo_mv
 clc
 adc #LO_MOVES
 sta lo_t
@bon
 SCORE(5,0)
 dec lo_t
 bne @bon
 lda #0
 sta spen
 lda #2
 rts
@ns lda lo_mv
 bne @ret
 lda #0
 sta spen
 lda #1
 rts
@ret lda #0
 rts

s_moves .byt 13,15,22,5,19,32,$ff
lo_g .dsb 64,0
