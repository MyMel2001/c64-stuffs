; ===========================================================================
; Bar drawing into a per-line colour buffer (the stable raster kernel reads it)
; Needs BARN (lines in the buffer), BARG (gradient length), NBARS, and the data
;   bar_buf  BARN bytes    bar_sin  256 bytes, line offset 0..BARN-BARG
;   bar_ph0 bar_sp bar_gr (per bar - start phase, speed, gradient number), bar_grad (gradients)
;   BARBG    the colour between the bars
; bar_draw clears the buffer, moves every bar and draws it.
; ===========================================================================
bar_clear
 ldx #0
 lda #BARBG
@c sta bar_buf,x
 inx
 cpx #BARN
 bne @c
 rts

bar_draw
 jsr bar_clear
 ldx #0
@b lda bar_ph,x
 clc
 adc bar_sp,x
 sta bar_ph,x
 tay
 lda bar_sin,y
 sta tmp0               ; first line
 lda bar_gr,x
 tay
 lda bar_goff,y         ; offset of the gradient in bar_grad
 sta tmp1
 stx tmp2
 ldx tmp0
 ldy tmp1
 lda #BARG
 sta tmp3
@d lda bar_grad,y
 beq @s                 ; colour 0 in a gradient means transparent
 sta bar_buf,x
@s inx
 iny
 dec tmp3
 bne @d
 ldx tmp2
 inx
 cpx #NBARS
 bne @b
 rts

; the phases advance by themselves, bar_ph starts out as bar_ph0
bar_init
 ldx #NBARS-1
@i lda bar_ph0,x
 sta bar_ph,x
 dex
 bpl @i
 rts
