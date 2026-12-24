; ===========================================================================
; Backdrop and sprite set up for the sprite demos. A multicolour text screen built from the ramp font
; (a smooth dithered gradient between BGCOL, BG1, BG2 and the cell colour) with a scroller on row 24.
; Defines: SP_LEN (bytes of sprite data), BD_CHARS (custom characters, 0 = none), BD_FIRST (first code),
; SCRROW, SCRSPD, SCRNORM = $18. Data: bd_scr (1000), bd_colr (1000), bd_theme (3 bytes), sp_data, bd_chars.
; The demo supplies spr_init (after the copy) and spr_irq (once a frame from the interrupt, ends with rts).
; ===========================================================================
bd_init
 lda #0
 jsr copy_rom_font
 COPY(tab_ramp, CHARS+128*8, 96*8)
#if BD_CHARS
 COPY(bd_chars, CHARS+BD_FIRST*8, BD_CHARS*8)
#endif
 COPY(bd_scr, SCRA, 1000)
 COPY(bd_colr, COLRAM, 1000)
 lda bd_theme
 sta BGCOL
 sta BORDER
 lda bd_theme+1
 sta BG1
 lda bd_theme+2
 sta BG2
 lda #$02
 sta VMEM
 lda #$18
 sta VCTL2
 COPY(sp_data, SPRDATA, SP_LEN)
 jsr scr_init
 rts

h_bot
 inc frame
 jsr mus_play
 jsr scr_update
 jsr scr_h2
 jmp spr_irq
