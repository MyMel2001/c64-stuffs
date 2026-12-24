; ===========================================================================
; Table driven character effects in multicolour text mode.
;
; Each of the 960 cells (rows 0-23) has two index bytes, tab_a and tab_b (and optionally a
; third, tab_c, that is added). Every frame two 256 byte look up tables are turned by the
; phases, and the cell becomes   lut3[ lut1[a + pa] OP lut2[b + pb] (+ c) ]   a character
; 128-223 of the ramp font (96 levels of dither between the four colours). The picture is drawn
; into the hidden screen and shown at the bottom of the frame.
; Options (define) - TAB_OP (an instruction text that combines A with a lookup in l2r,y),
;   TAB_C 1 to add tab_c, TAB_PAL the number of colour themes, TAB_COLDYN unused
; Needs tab_a, tab_b (960 bytes each), tab_l1, tab_l2, tab_l3 (256 each), tab_theme (4 bytes each),
; tab_fg (the 'cell colour' for the brightest level, 0-7), SPA, SPB (phase speeds per frame).
; ===========================================================================
tpa      = $20
tpb      = $21
tback    = $22
tready   = $23
tpal     = $24
tpalt    = $25
tcnt     = $26

fx_init
 lda #0
 jsr copy_rom_font
 COPY(tab_ramp, CHARS+128*8, 96*8)
 lda #$20
 ldx #>SCRA
 jsr fill1k
 lda #$20
 ldx #>SCRB
 jsr fill1k
 ; the effect area is multicolour with the cell colour tab_fg, the scroller row normal
 lda #8+TAB_FG
 ldx #>COLRAM
 jsr fill1k
 lda #0
 sta tpa
 sta tpb
 sta tback
 sta tready
 sta tpal
 sta tpalt
 lda #$18
 sta VCTL2
 jsr scr_init
 jsr tab_theme
 jsr tab_render_all
 lda #1
 sta tready
 rts

; four colours of the current theme
tab_theme
 lda tpal
 asl
 asl
 tax
 lda tab_theme_tab,x
 sta BGCOL
 lda tab_theme_tab+1,x
 sta BG1
 lda tab_theme_tab+2,x
 sta BG2
 rts

fx_main
 jsr tab_render_all
 lda #1
 sta tready
 jsr waitframe          ; the picture is shown at the bottom of the frame
 rts

tab_render_all
 lda tpa
 clc
 adc #SPA
 sta tpa
 lda tpb
 clc
 adc #SPB
 sta tpb
 ; turn the look up tables
 ldy tpa
 ldx #0
@r1 lda tab_l1,y
 sta l1r,x
 iny
 inx
 bne @r1
 ldy tpb
 ldx #0
@r2 lda tab_l2,y
 sta l2r,x
 iny
 inx
 bne @r2
 ; destination is the hidden screen
 lda tback
 beq @sa
 lda #>SCRB
 bne @sb
@sa lda #>SCRA
@sb sta tdst+1
 lda #0
 sta tdst
 ; four chunks of 240 cells
 lda #<tab_a
 sta ra+1
 lda #>tab_a
 sta ra+2
 lda #<tab_b
 sta rb+1
 lda #>tab_b
 sta rb+2
#if TAB_C
 lda #<tab_c
 sta rc+1
 lda #>tab_c
 sta rc+2
#endif
 lda tdst
 sta rd+1
 lda tdst+1
 sta rd+2
 lda #4
 sta tcnt
chunk ldx #0
ra ldy $1000,x
 lda l1r,y
rb ldy $1000,x
 TAB_OP
#if TAB_C
 clc
rc adc $1000,x
#endif
 tay
 lda tab_l3,y
rd sta $1000,x
 inx
 cpx #240
 bne ra
 ; next chunk, 240 cells further
 lda ra+1
 clc
 adc #240
 sta ra+1
 bcc @n1
 inc ra+2
@n1 lda rb+1
 clc
 adc #240
 sta rb+1
 bcc @n2
 inc rb+2
@n2
#if TAB_C
 lda rc+1
 clc
 adc #240
 sta rc+1
 bcc @n3
 inc rc+2
@n3
#endif
 lda rd+1
 clc
 adc #240
 sta rd+1
 bcc @n4
 inc rd+2
@n4 dec tcnt
 bne chunk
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
 ; show the screen that was just drawn
 lda tback
 beq @fa
 lda #$12
 bne @fb
@fa lda #$02
@fb sta VMEM
 lda tback
 eor #1
 sta tback
@nf
#if TAB_PAL > 1
 lda frame
 and #7
 bne @np
 inc tpalt
 lda tpalt
 cmp #TAB_PAL*4
 bcc @pq
 lda #0
 sta tpalt
@pq lsr
 lsr
 sta tpal
 jsr tab_theme
@np
#endif
 rts

tdst .word 0
l1r .dsb 256,0
l2r .dsb 256,0
