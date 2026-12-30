; HOUR EATER: a small hourglass made from live C64 text cells.
irq_cnt = 1
#include "defs.s"
#include "core.s"
irq_ln .byt 250
irq_hb .byt 0
irq_al .byt <h_bot
irq_ah .byt >h_bot
irq_vl .byt <irq_entry
irq_vh .byt >irq_entry
h_bot
 rts

mus_init
 rts

fx_init
 ; Bank zero exposes ROM character set at $1000 and normal screen at $0400.
 lda $dd00
 and #$fc
 ora #3
 sta $dd00
 lda #$14
 sta VMEM
 lda #6
 sta BORDER
 lda #0
 sta BGCOL
 ; Clear screen, set cyan ink.
 lda #32
 ldx #0
@clear
 sta $0400,x
 sta $0500,x
 sta $0600,x
 sta $06e8,x
 lda #11
 sta $d800,x
 sta $d900,x
 sta $da00,x
 sta $dae8,x
 lda #32
 inx
 bne @clear
 ; Title and frame.
 ldx #0
@title
 lda title,x
 beq @frame
 sta $0400+40*2+9,x
 inx
 bne @title
@frame
 ldx #0
@rim
 lda #81
 sta $0400+40*7+10,x
 sta $0400+40*21+10,x
 lda #81
 sta $0400+40*13+10,x
 sta $0400+40*15+10,x
 inx
 cpx #20
 bne @rim
 ; Seed top bulb with the full 9/7/5/3/1 pattern.
 ldx #0
@seed
 lda poslo,x
 sta tmp0
 lda poshi,x
 sta tmp1
 lda #81
 ldy #0
 sta (tmp0),y
 inx
 cpx #25
 bne @seed
 lda #1
 sta phase
 lda #0
 sta tick
 rts

fx_main
 ; Raster-lock, then move one grain every 24 frames.
 WAITLINE(250)
 inc tick
 lda tick
 cmp #24
 beq @tickgo
 jmp @done
@tickgo
 lda #0
 sta tick
 lda phase
 beq @fall
 cmp #2
 beq @refill
 ; drain upper bulb into lower bulb, one matching cell per tick.
 ldx grain
 lda poslo,x
 sta tmp0
 lda poshi,x
 sta tmp1
 lda #32
 ldy #0
 sta (tmp0),y
 lda dstlo,x
 sta tmp0
 lda dsthi,x
 sta tmp1
 lda #81
 ldy #0
 sta (tmp0),y
 inc grain
 lda grain
 cmp #25
 bne @done
 lda #0
 sta phase
 lda #24
 sta grain
 jmp @done
@fall
 ; empty lower bulb from widest row toward neck.
 ldx grain
 lda dstlo,x
 sta tmp0
 lda dsthi,x
 sta tmp1
 lda #32
 ldy #0
 sta (tmp0),y
 lda grain
 beq @startrefill
 dec grain
 jmp @done
@startrefill
 lda #2
 sta phase
 lda #24
 sta grain
 jmp @done
@refill
 ; rebuild upper bulb from neck outward.
 ldx grain
 lda poslo,x
 sta tmp0
 lda poshi,x
 sta tmp1
 lda #81
 ldy #0
 sta (tmp0),y
 lda grain
 beq @cycle
 dec grain
 jmp @done
@cycle
 lda #1
 sta phase
 lda #0
 sta grain
@done
 rts

; Grain positions: 5 rows, 9/7/5/3/1 cells, centered at x=20.
putgrain
 ldx grain
 lda poslo,x
 sta tmp0
 lda poshi,x
 sta tmp1
 lda #81
 ldy #0
 sta (tmp0),y
 rts
erasegrain
 ldx grain
 lda poslo,x
 sta tmp0
 lda poshi,x
 sta tmp1
 lda #32
 ldy #0
 sta (tmp0),y
 rts

dstlo .byt <($0400+40*17+16),<($0400+40*17+17),<($0400+40*17+18),<($0400+40*17+19),<($0400+40*17+20),<($0400+40*17+21),<($0400+40*17+22),<($0400+40*17+23),<($0400+40*17+24), <($0400+40*18+17),<($0400+40*18+18),<($0400+40*18+19),<($0400+40*18+20),<($0400+40*18+21),<($0400+40*18+22),<($0400+40*18+23), <($0400+40*19+18),<($0400+40*19+19),<($0400+40*19+20),<($0400+40*19+21),<($0400+40*19+22), <($0400+40*20+19),<($0400+40*20+20),<($0400+40*20+21), <($0400+40*21+20)
dsthi .byt >($0400+40*17+16),>($0400+40*17+17),>($0400+40*17+18),>($0400+40*17+19),>($0400+40*17+20),>($0400+40*17+21),>($0400+40*17+22),>($0400+40*17+23),>($0400+40*17+24), >($0400+40*18+17),>($0400+40*18+18),>($0400+40*18+19),>($0400+40*18+20),>($0400+40*18+21),>($0400+40*18+22),>($0400+40*18+23), >($0400+40*19+18),>($0400+40*19+19),>($0400+40*19+20),>($0400+40*19+21),>($0400+40*19+22), >($0400+40*20+19),>($0400+40*20+20),>($0400+40*20+21), >($0400+40*21+20)
phase .byt 0
tick .byt 0
grain .byt 0
title .byt 8,15,21,18,32,5,1,20,5,18,32,45,32,20,9,13,5,32,9,19,32,5,1,20,9,14,7,0
; Data offsets into screen: 5 rows (rows 12..16) with tapered widths.
poslo .byt <($0400+40*12+16),<($0400+40*12+17),<($0400+40*12+18),<($0400+40*12+19),<($0400+40*12+20),<($0400+40*12+21),<($0400+40*12+22),<($0400+40*12+23),<($0400+40*12+24), <($0400+40*13+17),<($0400+40*13+18),<($0400+40*13+19),<($0400+40*13+20),<($0400+40*13+21),<($0400+40*13+22),<($0400+40*13+23), <($0400+40*14+18),<($0400+40*14+19),<($0400+40*14+20),<($0400+40*14+21),<($0400+40*14+22), <($0400+40*15+19),<($0400+40*15+20),<($0400+40*15+21), <($0400+40*16+20), <($0400+40*16+20),<($0400+40*16+19),<($0400+40*16+21),<($0400+40*16+18),<($0400+40*16+22),<($0400+40*16+17),<($0400+40*16+23),<($0400+40*16+16),<($0400+40*16+24), <($0400+40*15+19),<($0400+40*15+20),<($0400+40*15+21),<($0400+40*14+18),<($0400+40*14+19),<($0400+40*14+20),<($0400+40*14+21),<($0400+40*14+22),<($0400+40*13+17),<($0400+40*13+18),<($0400+40*13+19)
poshi .byt >($0400+40*12+16),>($0400+40*12+17),>($0400+40*12+18),>($0400+40*12+19),>($0400+40*12+20),>($0400+40*12+21),>($0400+40*12+22),>($0400+40*12+23),>($0400+40*12+24), >($0400+40*13+17),>($0400+40*13+18),>($0400+40*13+19),>($0400+40*13+20),>($0400+40*13+21),>($0400+40*13+22),>($0400+40*13+23), >($0400+40*14+18),>($0400+40*14+19),>($0400+40*14+20),>($0400+40*14+21),>($0400+40*14+22), >($0400+40*15+19),>($0400+40*15+20),>($0400+40*15+21), >($0400+40*16+20), >($0400+40*16+20),>($0400+40*16+19),>($0400+40*16+21),>($0400+40*16+18),>($0400+40*16+22),>($0400+40*16+17),>($0400+40*16+23),>($0400+40*16+16),>($0400+40*16+24), >($0400+40*15+19),>($0400+40*15+20),>($0400+40*15+21),>($0400+40*14+18),>($0400+40*14+19),>($0400+40*14+20),>($0400+40*14+21),>($0400+40*14+22),>($0400+40*13+17),>($0400+40*13+18),>($0400+40*13+19)
