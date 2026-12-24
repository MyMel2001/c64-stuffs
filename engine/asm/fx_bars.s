; ===========================================================================
; Raster bars behind a big title, with scroller. The stable raster kernel (made by
; engine/py/chain.py) writes $d021 and $d020 on every line from the bar buffers.
; Defines BARN BARG NBARS BARBG (see bars.s); BAR2 = 1 for a second buffer in the border.
; ===========================================================================
fx_init
 lda #0
 jsr copy_rom_font
 COPY(big_font, CHARS+128*8, BIGLEN)
 lda #1
 jsr clear_screens
 lda #$02
 sta VMEM
 jsr scr_init
 ; the big title, two rows
 ldx #BIGW-1
@t lda big_top,x
 sta SCRA+TITLEROW*40+TITLECOL,x
 lda big_bot,x
 sta SCRA+(TITLEROW+1)*40+TITLECOL,x
 dex
 bpl @t
 ; the sub title on its own row
 ldx #0
@s lda bar_sub,x
 beq @e
 sta SCRA+SUBROW*40,x
 inx
 bne @s
@e jsr bar_init
#if BAR2
 jsr bar2_init
#endif
 rts

fx_main
 jsr waitframe
 jsr bar_draw
#if BAR2
 jsr bar2_draw
#endif
 rts

h_bot
 inc frame
 jsr mus_play
 jsr scr_update
 jsr scr_h2
 rts
