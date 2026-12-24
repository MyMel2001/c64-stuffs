; ===========================================================================
; Core for the machine code demos and games - BASIC stub, boot, raster IRQ chain
;
; The program that includes this file defines
;   irq_cnt   before including this file (the number of chain entries)
;   fx_init   once, with interrupts off, after the VIC bank is set up
;   fx_main   called over and over from the main loop
;   the IRQ chain tables irq_ln, irq_hb, irq_al, irq_ah, irq_vl, irq_vh. Each entry is a
;   subroutine that runs when the raster reaches its line (A, X and Y are saved around it);
;   vl/vh is the vector, irq_entry or a raw handler that ends with a jump to irq_tail.
; Space leaves the program (a reset).
; ===========================================================================
 .word $0801
 *=$0801
 .word bend
 .word 10
 .byt $9e,"2064",0
bend
 .word 0
 .dsb $0810-*, 0
 *=$0810
 jmp boot

boot
 sei
 lda #$35
 sta $01
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #0
 sta VIRQEN
 sta SPREN
 sta BORDER
 sta BGCOL
 lda #<nmi
 sta $fffa
 lda #>nmi
 sta $fffb
 lda irq_vl
 sta $fffe
 lda irq_vh
 sta $ffff
 lda $dd02
 ora #3
 sta $dd02
 lda $dd00
 and #$fc
 ora #2                 ; VIC bank 1 - $4000-$7fff
 sta $dd00
 lda #$1b
 sta VCTL1
 lda #$08
 sta VCTL2
 lda #$ff
 sta rnd
 lda #$7f
 sta rnd+1
 lda #0
 sta frame
 sta irq_i
 jsr fx_init
 jsr mus_init
 lda irq_ln
 sta RASTER
 lda VCTL1
 and #$7f
 ora irq_hb
 sta VCTL1
 lda #1
 sta VIRQEN
 lda #$ff
 sta VIRQ
 cli
main
 jsr fx_main
 lda #$7f
 sta CIA1PA
 lda CIA1PB
 and #$10
 bne main               ; Space is down when the bit is 0
 sei
 lda #$37
 sta $01
 jmp $fce2

nmi rti

irq_entry
 pha
 txa
 pha
 tya
 pha
 lda #$ff
 sta VIRQ
 ldx irq_i
 lda irq_al,x
 sta @jr+1
 lda irq_ah,x
 sta @jr+2
@jr jsr $0000
; the end of every chain entry, also reached by the raw (stable raster) ones
irq_tail
 ldx irq_i
 inx
 cpx #irq_cnt
 bcc @ok
 ldx #0
@ok stx irq_i
 lda irq_ln,x
 sta RASTER
 lda VCTL1
 and #$7f
 ora irq_hb,x
 sta VCTL1
 lda irq_vl,x
 sta $fffe
 lda irq_vh,x
 sta $ffff
 pla
 tay
 pla
 tax
 pla
 rti

; ---- helpers ---------------------------------------------------------------
waitframe
 lda frame
@w cmp frame
 beq @w
 rts

; copy the 2K character ROM set (A = 0 upper case/graphics, 8 lower case) to CHARS
copy_rom_font
 clc
 adc #$d0
 sta @cf+2
 lda #$33
 sta $01
 lda #<CHARS
 sta tmp0
 lda #>CHARS
 sta tmp1
 ldy #0
 ldx #8
@cf lda $d000,y
 sta (tmp0),y
 iny
 bne @cf
 inc @cf+2
 inc tmp1
 dex
 bne @cf
 lda #$35
 sta $01
 rts

; fill 1000 bytes (4 pages) with A, X = the high byte of the start address
fill1k
 sta tmp2
 stx tmp1
 lda #0
 sta tmp0
 ldx #4
 ldy #0
@f lda tmp2
 sta (tmp0),y
 iny
 bne @f
 inc tmp1
 dex
 bne @f
 rts

; clear screen A and B to spaces and colour RAM to A
clear_screens
 pha
 lda #$20
 ldx #>SCRA
 jsr fill1k
 lda #$20
 ldx #>SCRB
 jsr fill1k
 pla
 ldx #>COLRAM
 jmp fill1k

; 16 bit LFSR random number in A (state in rnd/rnd+1, must not be 0)
random
 lsr rnd+1
 ror rnd
 bcc @n
 lda rnd+1
 eor #$b4
 sta rnd+1
@n lda rnd
 eor rnd+1
 rts

; copy memory - source (tmp0/tmp1), destination (tmp2/tmp3), length (tmp4/tmp5, at least 1)
memcpy
 ldy #0
@l lda (tmp0),y
 sta (tmp2),y
 iny
 bne @n
 inc tmp1
 inc tmp3
@n lda tmp4
 bne @a
 dec tmp5
@a dec tmp4
 lda tmp4
 ora tmp5
 bne @l
 rts

#define COPY(src,dst,len) lda #<(src):sta tmp0:lda #>(src):sta tmp1:lda #<(dst):sta tmp2:lda #>(dst):sta tmp3:lda #<(len):sta tmp4:lda #>(len):sta tmp5:jsr memcpy
