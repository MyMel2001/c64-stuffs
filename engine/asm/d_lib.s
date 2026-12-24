; ===========================================================================
; Library for the hand written demos - maths, hires bitmap drawing, text
;
; Zero page $20-$3f belongs to this file. The demo supplies (as data) -
;   ytl, yth       200 bytes each   the address of every bitmap pixel row (BITMAP based)
;   xol, xoh, xm   256 bytes each   offset of x+32 in the row, and its bit mask
;   cyl, cyh       25 bytes each    screen RAM offset of every cell row (row*40)
;   xcol           256 bytes        cell column of x (x+32)/8
; All are made by engine/py/demoold.py (bmp_tables).
; ===========================================================================
px       = $20
py       = $21
pp       = $22            ; 2 bytes
lx0      = $24
ly0      = $25
lx1      = $26
ly1      = $27
ldxx     = $28
ldyy     = $29
lsx      = $2a
lsy      = $2b
lerr     = $2c
lcnt     = $2d
tcx      = $32
tcy      = $33
tcol     = $34
tptr     = $35            ; 2 bytes
cp       = $37            ; 2 bytes, cell pointer
sfv      = $39

#include "d_math.s"

; ---- bitmap ----------------------------------------------------------------
; hires bitmap at BITMAP, colours in screen A. A = colour byte for every cell
bmp_init
 pha
 lda #$3b
 sta VCTL1
 lda #$08
 sta VCTL2
 lda #$08
 sta VMEM
 pla
 ldx #>SCRA
 jsr fill1k
 jmp bmp_clear

bmp_clear
 lda #0
 sta tmp0
 lda #>BITMAP
 sta tmp1
 ldx #32
 ldy #0
@c lda #0
 sta (tmp0),y
 iny
 bne @c
 inc tmp1
 dex
 bne @c
 rts

; xor a pixel at px,py. Clobbers A, X, Y
plotx
 ldx py
 lda ytl,x
 ldy px
 clc
 adc xol,y
 sta pp
 lda yth,x
 adc xoh,y
 sta pp+1
 lda xm,y
 ldy #0
 eor (pp),y
 sta (pp),y
 rts

; set a pixel
plots
 ldx py
 lda ytl,x
 ldy px
 clc
 adc xol,y
 sta pp
 lda yth,x
 adc xoh,y
 sta pp+1
 lda xm,y
 ldy #0
 ora (pp),y
 sta (pp),y
 rts

; clear a pixel
plotc
 ldx py
 lda ytl,x
 ldy px
 clc
 adc xol,y
 sta pp
 lda yth,x
 adc xoh,y
 sta pp+1
 lda xm,y
 eor #$ff
 ldy #0
 and (pp),y
 sta (pp),y
 rts

; set the colour cell under px,py to A (fg*16+bg)
setcell
 pha
 lda py
 lsr
 lsr
 lsr
 tax
 lda cyl,x
 ldy px
 clc
 adc xcol,y
 sta cp
 lda cyh,x
 adc #>SCRA
 sta cp+1
 pla
 ldy #0
 sta (cp),y
 rts

; set the foreground of the cell under px,py to A (fg*16) and keep its background
setfg
 pha
 lda py
 lsr
 lsr
 lsr
 tax
 lda cyl,x
 ldy px
 clc
 adc xcol,y
 sta cp
 lda cyh,x
 adc #>SCRA
 sta cp+1
 ldy #0
 lda (cp),y
 and #$0f
 sta sfv
 pla
 ora sfv
 sta (cp),y
 rts

; xor line from lx0,ly0 to lx1,ly1
line
 lda lx1
 sec
 sbc lx0
 ldy #1
 bcs @a
 eor #$ff
 adc #1
 ldy #$ff
@a sta ldxx
 sty lsx
 lda ly1
 sec
 sbc ly0
 ldy #1
 bcs @b
 eor #$ff
 adc #1
 ldy #$ff
@b sta ldyy
 sty lsy
 lda lx0
 sta px
 lda ly0
 sta py
 lda ldxx
 cmp ldyy
 bcc @steep
 sta lcnt
 lsr
 sta lerr
@xl jsr lplot
 lda lcnt
 beq @done
 dec lcnt
 lda px
 clc
 adc lsx
 sta px
 lda lerr
 sec
 sbc ldyy
 bcs @xk
 adc ldxx
 sta lerr
 lda py
 clc
 adc lsy
 sta py
 jmp @xl
@xk sta lerr
 jmp @xl
@steep
 lda ldyy
 sta lcnt
 lsr
 sta lerr
@yl jsr lplot
 lda lcnt
 beq @done
 dec lcnt
 lda py
 clc
 adc lsy
 sta py
 lda lerr
 sec
 sbc ldxx
 bcs @yk
 adc ldyy
 sta lerr
 lda px
 clc
 adc lsx
 sta px
 jmp @yl
@yk sta lerr
 jmp @yl
@done rts

lplot jmp plotx

; line plotting mode: OR (plots) or XOR (plotx, the default)
line_or
 lda #<plots
 sta lplot+1
 lda #>plots
 sta lplot+2
 rts

; print the 0 ended screen code string at tptr in cell row tcy, column tcx, colour tcol
; (the 8x8 font must be at CHARS - copy_rom_font)
btext
 ldx tcy
 lda #0
 sta pp
 sta pp+1
 ; address = BITMAP + row*320 + col*8
 lda cyl,x              ; row*40 (low byte); high from cyh
 sta pp
 lda cyh,x
 sta pp+1
 ; times 8
 asl pp
 rol pp+1
 asl pp
 rol pp+1
 asl pp
 rol pp+1
 lda pp+1
 clc
 adc #>BITMAP
 sta pp+1
 lda tcx
 asl
 asl
 asl
 php
 clc
 adc pp
 sta pp
 bcc @c0
 inc pp+1
@c0 plp
 bcc @c1
 inc pp+1
@c1
 ; screen cell pointer
 ldx tcy
 lda cyl,x
 clc
 adc tcx
 sta cp
 lda cyh,x
 adc #>SCRA
 sta cp+1
@ch ldy #0
 lda (tptr),y
 beq @end
 ; glyph address = CHARS + code*8
 sta tmp0
 lda #0
 sta tmp1
 asl tmp0
 rol tmp1
 asl tmp0
 rol tmp1
 asl tmp0
 rol tmp1
 lda tmp1
 clc
 adc #>CHARS
 sta tmp1
 ldy #7
@g lda (tmp0),y
 sta (pp),y
 dey
 bpl @g
 lda tcol
 ldy #0
 sta (cp),y
 inc tptr
 bne @t1
 inc tptr+1
@t1 inc cp
 bne @t2
 inc cp+1
@t2 lda pp
 clc
 adc #8
 sta pp
 bcc @ch
 inc pp+1
 jmp @ch
@end rts
