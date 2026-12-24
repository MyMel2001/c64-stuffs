; ===========================================================================
; Falling blocks engine - any set of pieces (3, 4 or 5 cells), any board width.
; Equates: BW BH (board size) BX0 BY0 (screen position) NC (cells per piece, shapes padded) NPT (piece types)
;   T_BLOCK (first piece tile, one per type) T_WALL T_FLASH BL_JUNK (start garbage rows) BL_RISE (a new garbage row after
;   this many pieces, 0 = never) BL_GOAL (lines that finish a level, 0 = endless) BL_LPL (lines per level up) BL_SPEED0
; Data: pc_rot_lo/hi (pointers to the NC (dx,dy) pairs of each type*4+rotation), bl_speed (delay per level, 16 entries),
;   bl_score (score for 0-5 lines, BCD)
; ===========================================================================
bl_px    = gz
bl_py    = gz+1
bl_rot   = gz+2
bl_type  = gz+3
bl_next  = gz+4
bl_gc    = gz+5
bl_gd    = gz+6
bl_lines = gz+7
bl_x     = gz+8
bl_y     = gz+9
bl_i     = gz+10
bl_st    = gz+11
bl_fl    = gz+12
bl_nrows = gz+13
bl_rep   = gz+14
bl_pcs   = gz+15
bl_try   = gz+16
bl_t     = gz+17
bl_lv    = gz+18
bl_lvl   = gz+19
bl_rows  = gz+20          ; 6 bytes
bl_sp    = gz+26          ; shape pointer (2)
bl_bp    = gz+28          ; board row pointer (2)
bl_opx   = gz+30
bl_opy   = gz+31
bl_orot  = gz+32
bl_jt    = gz+33
bl_lc    = gz+34          ; lines this level

g_init
g_newgame
 rts

g_respawn
g_newlevel
 ; clear the board
 lda #<bd
 sta bl_bp
 lda #>bd
 sta bl_bp+1
 ldx #2
 ldy #0
 tya
@c sta (bl_bp),y
 iny
 bne @c
 inc bl_bp+1
 dex
 bne @c
 lda #0
 sta bl_lines
 sta bl_lc
 sta bl_pcs
 sta bl_st
 sta bl_rep
 sta bl_fl
 jsr bl_frame
 ; garbage rows
 lda #BL_JUNK
 clc
 adc level
 sec
 sbc #1
 cmp #12
 bcc @jk
 lda #12
@jk sta bl_jt
@jl lda bl_jt
 beq @jd
 jsr bl_junkrow
 dec bl_jt
 jmp @jl
@jd jsr bl_redraw
 jsr bl_setspeed
 jsr random
 jsr bl_rtype
 sta bl_next
 jsr bl_spawn
 lda #0
 rts

; a random piece type in A
bl_rtype
@r jsr random
 and #15
@m cmp #NPT
 bcc @d
 sbc #NPT
 jmp @m
@d rts

; the fall speed from the level
bl_setspeed
 lda level
 sec
 sbc #1
 cmp #15
 bcc @k
 lda #15
@k tax
 lda bl_speed,x
 sta bl_gd
 rts

; draw the frame and the side panels
bl_frame
 ldy #BY0
@r sty bl_y
 ldx #BX0-1
 lda #T_WALL
 jsr plot
 ldx #BX0+BW
 ldy bl_y
 lda #T_WALL
 jsr plot
 ldy bl_y
 iny
 cpy #BY0+BH
 bne @r
 ldx #BX0-1
@b stx bl_x
 ldy #BY0+BH
 lda #T_WALL
 jsr plot
 ldx bl_x
 inx
 cpx #BX0+BW+1
 bne @b
 TXT(BX0+BW+3,BY0,3,s_next)
 TXT(2,BY0+2,3,s_lines)
 TXT(2,BY0+8,3,s_lvl)
 jmp bl_stats

s_next .byt 14,5,24,20,$ff
s_lines .byt 12,9,14,5,19,$ff
s_lvl .byt 12,5,22,5,12,$ff

bl_stats
 lda #7
 sta tcol
 ldx #2
 ldy #BY0+4
 lda bl_lines
 jsr pdec3
 ldx #2
 ldy #BY0+10
 lda level
 jsr pdec3
 rts

; a garbage row pushed in from below
bl_junkrow
 ; move everything up one row
 ldy #1
@mv sty bl_y
 lda bdlo,y
 sta bl_bp
 lda bdhi,y
 sta bl_bp+1
 dey
 lda bdlo,y
 sta ptr
 lda bdhi,y
 sta ptr+1
 ldy #0
@cp lda (bl_bp),y
 sta (ptr),y
 iny
 cpy #BW
 bne @cp
 ldy bl_y
 iny
 cpy #BH
 bcc @mv
 ; the new bottom row: random cells and one hole
 lda bdlo+BH-1
 sta bl_bp
 lda bdhi+BH-1
 sta bl_bp+1
 jsr random
 and #15
@h cmp #BW
 bcc @hk
 sbc #BW
 jmp @h
@hk sta bl_t
 ldy #0
@g jsr random
 and #3
 beq @e
 jsr bl_rtype
 clc
 adc #T_BLOCK
 sta bl_x
 jmp @st
@e lda #0
 sta bl_x
@st cpy bl_t
 bne @w
 lda #0
 sta bl_x
@w lda bl_x
 sta (bl_bp),y
 iny
 cpy #BW
 bne @g
 rts

; redraw the whole board from the array
bl_redraw
 lda #0
 sta bl_y
@r ldy bl_y
 lda bdlo,y
 sta bl_bp
 lda bdhi,y
 sta bl_bp+1
 lda #0
 sta bl_x
@c ldy bl_x
 lda (bl_bp),y
 bne @t
 lda #$20
@t ldx bl_x
 pha
 txa
 clc
 adc #BX0
 tax
 lda bl_y
 clc
 adc #BY0
 tay
 pla
 jsr plot
 inc bl_x
 lda bl_x
 cmp #BW
 bne @c
 inc bl_y
 lda bl_y
 cmp #BH
 bne @r
 rts

; the shape pointer of type bl_type, rotation bl_rot
bl_shape
 lda bl_type
 asl
 asl
 ora bl_rot
 tax
 lda pc_rot_lo,x
 sta bl_sp
 lda pc_rot_hi,x
 sta bl_sp+1
 rts

; does the piece fit at bl_px, bl_py with the shape bl_sp? A = 0 fits
bl_fits
 ldy #0
@l lda (bl_sp),y
 clc
 adc bl_px
 cmp #BW
 bcs @no
 sta bl_x
 iny
 lda (bl_sp),y
 clc
 adc bl_py
 cmp #BH
 bcs @no
 iny
 tax
 lda bdlo,x
 sta bl_bp
 lda bdhi,x
 sta bl_bp+1
 sty bl_i
 ldy bl_x
 lda (bl_bp),y
 ldy bl_i
 cmp #0
 bne @no
 cpy #NC*2
 bne @l
 lda #0
 rts
@no lda #1
 rts

; draw (A = tile) or erase ($20) the piece
bl_draw
 sta bl_t
 ldy #0
 sty bl_i
@l ldy bl_i
 lda (bl_sp),y
 clc
 adc bl_px
 clc
 adc #BX0
 sta bl_x
 iny
 lda (bl_sp),y
 clc
 adc bl_py
 clc
 adc #BY0
 iny
 sty bl_i
 tay
 ldx bl_x
 lda bl_t
 jsr plot
 ldy bl_i
 cpy #NC*2
 bne @l
 rts

bl_tile
 lda bl_type
 clc
 adc #T_BLOCK
 rts

; the next piece comes in; A = 1 if there is no room
bl_spawn
 lda bl_next
 sta bl_type
 jsr bl_rtype
 sta bl_next
 lda #0
 sta bl_rot
 sta bl_py
 sta bl_gc
 lda #(BW/2)-1
 sta bl_px
 jsr bl_shape
 jsr bl_fits
 pha
 jsr bl_shownext
 pla
 beq @ok
 ; draw it anyway on the top, then the game ends
 lda #1
 rts
@ok jsr bl_tile
 jsr bl_draw
 inc bl_pcs
 lda #0
 rts

; the preview of the next piece
bl_shownext
 ; clear a 5x5 box
 ldy #0
@r ldx #0
 sty bl_y
@c stx bl_x
 txa
 clc
 adc #BX0+BW+3
 tax
 lda bl_y
 clc
 adc #BY0+3
 tay
 lda #$20
 jsr plot
 ldx bl_x
 ldy bl_y
 inx
 cpx #5
 bne @c
 iny
 cpy #5
 bne @r
 lda bl_type
 pha
 lda bl_rot
 pha
 lda bl_next
 sta bl_type
 lda #0
 sta bl_rot
 jsr bl_shape
 ldy #0
 sty bl_i
@l ldy bl_i
 lda (bl_sp),y
 clc
 adc #BX0+BW+3
 sta bl_x
 iny
 lda (bl_sp),y
 clc
 adc #BY0+3
 iny
 sty bl_i
 tay
 ldx bl_x
 jsr bl_tile
 jsr plot
 ldy bl_i
 cpy #NC*2
 bne @l
 pla
 sta bl_rot
 pla
 sta bl_type
 jmp bl_shape

; write the piece into the board
bl_lock
 ldy #0
 sty bl_i
@l ldy bl_i
 lda (bl_sp),y
 clc
 adc bl_px
 sta bl_x
 iny
 lda (bl_sp),y
 clc
 adc bl_py
 iny
 sty bl_i
 tax
 lda bdlo,x
 sta bl_bp
 lda bdhi,x
 sta bl_bp+1
 ldy bl_x
 jsr bl_tile
 sta (bl_bp),y
 ldy bl_i
 cpy #NC*2
 bne @l
 rts

; find the full rows
bl_find
 lda #0
 sta bl_nrows
 sta bl_y
@r ldy bl_y
 lda bdlo,y
 sta bl_bp
 lda bdhi,y
 sta bl_bp+1
 ldy #0
@c lda (bl_bp),y
 beq @n
 iny
 cpy #BW
 bne @c
 ldx bl_nrows
 lda bl_y
 sta bl_rows,x
 inc bl_nrows
@n inc bl_y
 lda bl_y
 cmp #BH
 bne @r
 rts

; paint the full rows with tile A
bl_paintrows
 sta bl_t
 ldx #0
@r stx bl_i
 lda bl_rows,x
 clc
 adc #BY0
 sta bl_y
 lda #0
 sta bl_x
@c lda bl_x
 clc
 adc #BX0
 tax
 ldy bl_y
 lda bl_t
 jsr plot
 inc bl_x
 lda bl_x
 cmp #BW
 bne @c
 ldx bl_i
 inx
 cpx bl_nrows
 bne @r
 rts

; remove the full rows, the rows above drop down
bl_collapse
 ldx #0
@r stx bl_i
 lda bl_rows,x
 sta bl_y
@d lda bl_y
 beq @top
 tay
 lda bdlo,y
 sta bl_bp
 lda bdhi,y
 sta bl_bp+1
 dey
 lda bdlo,y
 sta ptr
 lda bdhi,y
 sta ptr+1
 ldy #0
@cp lda (ptr),y
 sta (bl_bp),y
 iny
 cpy #BW
 bne @cp
 dec bl_y
 jmp @d
@top lda bdlo
 sta bl_bp
 lda bdhi
 sta bl_bp+1
 ldy #0
 tya
@z sta (bl_bp),y
 iny
 cpy #BW
 bne @z
 ldx bl_i
 inx
 cpx bl_nrows
 bne @r
 rts

; erase the piece at its old place and draw it at the new one
bl_refresh
 lda bl_px
 pha
 lda bl_py
 pha
 lda bl_rot
 pha
 lda bl_opx
 sta bl_px
 lda bl_opy
 sta bl_py
 lda bl_orot
 sta bl_rot
 jsr bl_shape
 lda #$20
 jsr bl_draw
 pla
 sta bl_rot
 pla
 sta bl_py
 pla
 sta bl_px
 jsr bl_shape
 jsr bl_tile
 jmp bl_draw


g_frame
 lda bl_st
 beq @play
 jmp @flash
@play
 ; ---- the piece is falling
 lda bl_px
 sta bl_opx
 lda bl_py
 sta bl_opy
 lda bl_rot
 sta bl_orot
 jsr bl_shape
 ; left and right
 lda joy
 and #12
 beq @norep
 lda joyn
 and #12
 beq @held
 lda #0
 sta bl_rep
 beq @mv
@held inc bl_rep
 lda bl_rep
 cmp #10
 bcc @nomove
 lda #7
 sta bl_rep
@mv lda joy
 and #4
 beq @right
 dec bl_px
 jsr bl_fits
 beq @nomove
 inc bl_px
 jmp @nomove
@right lda joy
 and #8
 beq @nomove
 inc bl_px
 jsr bl_fits
 beq @nomove
 dec bl_px
 jmp @nomove
@norep lda #0
 sta bl_rep
@nomove
 ; rotate with up, with a little kick off the walls
 lda joyn
 and #1
 beq @nr
 lda bl_rot
 clc
 adc #1
 and #3
 sta bl_rot
 jsr bl_shape
 lda bl_px
 sta bl_try
 lda #0
 sta bl_t
@kk ldx bl_t
 lda bl_try
 clc
 adc kicks,x
 sta bl_px
 jsr bl_fits
 beq @rok
 inc bl_t
 lda bl_t
 cmp #5
 bne @kk
 lda bl_try
 sta bl_px
 lda bl_orot
 sta bl_rot
 jsr bl_shape
 jmp @nr
@rok lda #SFX_STEP
 jsr sfx
@nr
 ; fire slams the piece down
 lda joyn
 and #16
 beq @ng
@sl inc bl_py
 jsr bl_fits
 beq @sl
 dec bl_py
 jmp @land
@ng
 ; gravity, down speeds it up
 lda bl_gd
 sta bl_t
 lda joy
 and #2
 beq @nsd
 lda #2
 cmp bl_t
 bcs @nsd
 sta bl_t
@nsd inc bl_gc
 lda bl_gc
 cmp bl_t
 bcc @redraw
 lda #0
 sta bl_gc
 inc bl_py
 jsr bl_fits
 beq @redraw
 dec bl_py
@land
 jsr bl_refresh
 jsr bl_lock
 lda #SFX_HIT
 jsr sfx
 jsr bl_find
 lda bl_nrows
 beq @next
 lda #24
 sta bl_fl
 lda #1
 sta bl_st
 lda #0
 rts
@redraw
 jsr bl_refresh
 lda #0
 rts

 ; ---- the full rows flash, then go away
@flash
 dec bl_fl
 beq @clear
 lda bl_fl
 and #3
 bne @fl2
 lda bl_fl
 and #4
 beq @norm
 lda #T_FLASH
 jmp @pp
@norm lda #T_FLASH+1
@pp jsr bl_paintrows
@fl2 lda #0
 rts
@clear
 jsr bl_collapse
 jsr bl_redraw
 lda #0
 sta bl_st
 ; the score for the rows
 ldx bl_nrows
 cpx #6
 bcc @sk
 ldx #5
@sk lda bl_score,x
 ldx #0
 jsr addscore
 lda #SFX_BONUS
 jsr sfx
 lda bl_lines
 clc
 adc bl_nrows
 sta bl_lines
 lda bl_lc
 clc
 adc bl_nrows
 sta bl_lc
@lv lda bl_lc
 cmp #BL_LPL
 bcc @nolv
 sec
 sbc #BL_LPL
 sta bl_lc
 inc level
 jsr bl_setspeed
 jmp @lv
@nolv jsr bl_stats
#ifdef BL_GOAL
 lda bl_lines
 cmp #BL_GOAL
 bcc @next
 lda #2
 rts
#endif
@next
#ifdef BL_RISE
 lda bl_pcs
 cmp #BL_RISE
 bcc @nr2
 lda #0
 sta bl_pcs
 jsr bl_junkrow
 jsr bl_redraw
@nr2
#endif
 jsr bl_spawn
 beq @ok
 lda #1
 rts
@ok lda #0
 rts

kicks .byt 0,$ff,1,$fe,2

bdlo
 .byt <(bd+0),<(bd+16),<(bd+32),<(bd+48),<(bd+64),<(bd+80),<(bd+96),<(bd+112),<(bd+128),<(bd+144),<(bd+160),<(bd+176)
 .byt <(bd+192),<(bd+208),<(bd+224),<(bd+240),<(bd+256),<(bd+272),<(bd+288),<(bd+304),<(bd+320),<(bd+336),<(bd+352),<(bd+368)
bdhi
 .byt >(bd+0),>(bd+16),>(bd+32),>(bd+48),>(bd+64),>(bd+80),>(bd+96),>(bd+112),>(bd+128),>(bd+144),>(bd+160),>(bd+176)
 .byt >(bd+192),>(bd+208),>(bd+224),>(bd+240),>(bd+256),>(bd+272),>(bd+288),>(bd+304),>(bd+320),>(bd+336),>(bd+352),>(bd+368)
bd .dsb 512,0
