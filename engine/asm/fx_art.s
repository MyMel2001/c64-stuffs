; ===========================================================================
; Multicolour bitmap picture. Options (define before including)
;   ART_STRIP  1 = picture on rows 0-21, a text strip with title and scroller below
;   ART_WOB    1 = every line is shifted sideways by a sine (kernel writes $d016)
;   ART_BAR    1 = border bars ($d020), 2 = background bars ($d021) from the bar buffer
; art_data holds 8000 bitmap bytes, 1000 screen, 1000 colour and the background colour.
; Needs the kernel, tables and title text of the demo (see engine/py/demofx.py).
; ===========================================================================
fx_init
 COPY(art_data, BITMAP, 8000)
 COPY(art_data+8000, SCRA, 1000)
 COPY(art_data+9000, COLRAM, 1000)
 lda art_data+10000
 sta BGCOL
#if ART_STRIP
 lda #$20
 ldx #>SCRB
 jsr fill1k
 lda #0
 jsr copy_rom_font
 jsr scr_init
 ; colours of the strip rows: row 22 title, row 23 line, row 24 scroller
 ldx #39
@c lda #1
 sta COLRAM+22*40,x
 lda #11
 sta COLRAM+23*40,x
 dex
 bpl @c
 ldx #0
@t lda art_title,x
 beq @e
 sta SCRB+22*40+1,x
 inx
 bne @t
@e ldx #0
@u lda art_sub,x
 beq @f
 sta SCRB+23*40+1,x
 inx
 bne @u
@f
#endif
#if ART_WOB
 jsr wob_init
#endif
#if ART_BAR
 jsr bar_init
#endif
 rts

fx_main
#if ART_WOB + ART_BAR
 jsr waitframe
#if ART_WOB
 jsr wob_make
#endif
#if ART_BAR
 jsr bar_draw
#endif
#endif
 rts

#if ART_WOB
; the sideways shift of every line: wob_tab[i] = $10 + (wob_sin[(i*WOBF + wob_ph) & 255]) (CSEL off, multicolour on)
wob_init
 lda #0
 sta wob_ph
 rts
wob_make
 lda frame
 asl
 clc
 adc frame
 sta wob_ph             ; the wave moves 3 phase steps a frame
 ldx #0
 lda wob_ph
@w tay
 lda wob_sin,y
 sta wob_tab,x
 tya
 clc
 adc #WOBF
 inx
 cpx #WOBN
 bne @w
 rts
#endif

h_bot
 inc frame
 jsr mus_play
#if ART_STRIP
 jsr scr_update
 jsr scr_h2
#endif
 lda #$3b
 sta VCTL1
 lda #$18
 sta VCTL2
 lda #$08
 sta VMEM
 lda art_data+10000
 sta BGCOL
 rts

#if ART_STRIP
h_split
 lda #0
 sta BGCOL
 lda #$1b
 sta VCTL1
 lda #$12
 sta VMEM
 lda #$08
 sta VCTL2
 rts
#endif
