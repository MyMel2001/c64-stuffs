; ===========================================================================
; Shared set up for the text mode demos
;   TX_RAMP  1 = multicolour text with the 96 level ramp font in characters 128-223
;   TXV      the $d016 value (the scroller on row 24 returns to SCRNORM)
; Data: tx_theme - BGCOL, BG1, BG2, BORDER, the colour RAM fill (screen RAM is cleared)
; Effects that draw into the back buffer call tx_back (the pointer tdl) and set tready when done.
; Big work areas live in $c000-$cfff, which is free RAM.
; ===========================================================================
tback    = $22
tready   = $23
tdl      = $24            ; 2 bytes

tx_init
 lda #0
 jsr copy_rom_font
#if TX_RAMP
 COPY(tab_ramp, CHARS+128*8, 96*8)
#endif
 lda #$20
 ldx #>SCRA
 jsr fill1k
 lda #$20
 ldx #>SCRB
 jsr fill1k
 lda tx_theme+4
 ldx #>COLRAM
 jsr fill1k
 lda #0
 sta tback
 sta tready
 lda tx_theme
 sta BGCOL
 lda tx_theme+1
 sta BG1
 lda tx_theme+2
 sta BG2
 lda tx_theme+3
 sta BORDER
 lda #TXV
 sta VCTL2
 lda #$02
 sta VMEM
 jsr scr_init
 rts

; tdl = the buffer that is not on the screen
tx_back
 lda #0
 sta tdl
 lda tback
 beq @a
 lda #>SCRB
 bne @b
@a lda #>SCRA
@b sta tdl+1
 rts

h_bot
 inc frame
 jsr mus_play
 jsr scr_update
 jsr scr_h2
 lda tready
 beq @nf
 lda #0
 sta tready
 lda tback
 beq @fa
 lda #$12
 bne @fb
@fa lda #$02
@fb sta VMEM
 lda tback
 eor #1
 sta tback
@nf rts

; tdl += 40
tx_next
 lda tdl
 clc
 adc #40
 sta tdl
 bcc @o
 inc tdl+1
@o rts
