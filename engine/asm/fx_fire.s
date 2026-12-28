; ===========================================================================
; Fire in multicolour text mode.
;
; heat is a grid of 40 x 26 bytes. Every update each cell becomes the average of four
; cells below it (shifted sideways by FWIND) less some noise, then the cell shows
; the ramp font character flut[heat]. The last two rows are the fuel, seeded from fsrc minus noise.
; Optional pinned cells (fpin, PINH rows from row PINROW, 40 bytes a row) stay hot, so that
; text can burn. Defines FWIND (-1 0 1), FSEED (noise mask for the fuel), PINH (0 = none), PINROW,
; FBG FC1 FC2 FFG (the theme). Needs fsrc (40), fpin (PINH*40), flut (256), fnoise (512, page aligned).
; ===========================================================================
tback    = $22
tready   = $23
tcnt     = $26
fnoff    = $27
; pointers of fire_pin. Not zp0-zp3: the music player overwrites those in its interrupt
fpheat   = $28            ; 2 bytes
fpsrc    = $2a            ; 2 bytes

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
 lda #8+FFG
 ldx #>COLRAM
 jsr fill1k
 lda #0
 sta tback
 sta tready
 sta fnoff
 ; the heat starts out cold
 lda #<fheat
 sta zp0
 lda #>fheat
 sta zp1
 ldx #5
 ldy #0
 tya
@z sta (zp0),y
 iny
 bne @z
 inc zp1
 dex
 bne @z
 lda #$18
 sta VCTL2
 lda #FBG
 sta BGCOL
 lda #FC1
 sta BG1
 lda #FC2
 sta BG2
 jsr scr_init
 rts

fx_main
 jsr fire_update
 lda #1
 sta tready
 jsr waitframe
 rts

; the fuel
fire_update
 ldx #39
@s jsr random
 and #FSEED
 sta tmp0
 lda fsrc,x
 sec
 sbc tmp0
 bcs @o
 lda #0
@o sta fheat+25*40,x
 sta fheat+24*40,x
 dex
 bpl @s
 ; self modified operands for the first row
 lda #<(fheat+39+FWIND)
 sta ra+1
 lda #>(fheat+39+FWIND)
 sta ra+2
 lda #<(fheat+40+FWIND)
 sta rb+1
 lda #>(fheat+40+FWIND)
 sta rb+2
 lda #<(fheat+41+FWIND)
 sta rc+1
 lda #>(fheat+41+FWIND)
 sta rc+2
 lda #<(fheat+80+FWIND)
 sta rd+1
 lda #>(fheat+80+FWIND)
 sta rd+2
 lda #<fheat
 sta re+1
 lda #>fheat
 sta re+2
 lda #0
 sta rs+1
 lda tback
 beq @sa
 lda #>SCRB
 bne @sb
@sa lda #>SCRA
@sb sta rs+2
 lda fnoff
 clc
 adc #53
 sta fnoff
 sta rn+1
 lda #>fnoise
 sta rn+2
 lda #24
 sta tcnt
frow ldy #39
fcol
ra lda $1000,y
 clc
rb adc $1000,y
 ror
 sta tmp0
rc lda $1000,y
 clc
rd adc $1000,y
 ror
 clc
 adc tmp0
 ror
 sec
rn sbc $1000,y
 bcs @k
 lda #0
@k
re sta $1000,y
 tax
 lda flut,x
rs sta $1000,y
 dey
 bpl fcol
 ; next row, 40 cells on
 lda ra+1
 clc
 adc #40
 sta ra+1
 bcc @1
 inc ra+2
@1 lda rb+1
 clc
 adc #40
 sta rb+1
 bcc @2
 inc rb+2
@2 lda rc+1
 clc
 adc #40
 sta rc+1
 bcc @3
 inc rc+2
@3 lda rd+1
 clc
 adc #40
 sta rd+1
 bcc @4
 inc rd+2
@4 lda re+1
 clc
 adc #40
 sta re+1
 bcc @5
 inc re+2
@5 lda rs+1
 clc
 adc #40
 sta rs+1
 bcc @6
 inc rs+2
@6 lda rn+1
 clc
 adc #37
 sta rn+1
 dec tcnt
 beq @fd
 jmp frow
@fd
#if PINH
 jsr fire_pin
#endif
 rts

#if PINH
; cells that burn all the time (the letters of the title)
fire_pin
 lda #<fpin
 sta fpsrc
 lda #>fpin
 sta fpsrc+1
 lda #<(fheat+PINROW*40)
 sta fpheat
 lda #>(fheat+PINROW*40)
 sta fpheat+1
 lda tback
 beq @sa
 lda #<(SCRB+PINROW*40)
 sta tmp2
 lda #>(SCRB+PINROW*40)
 bne @sb
@sa lda #<(SCRA+PINROW*40)
 sta tmp2
 lda #>(SCRA+PINROW*40)
@sb sta tmp3
 lda #PINH
 sta tcnt
@row ldy #39
@c lda (fpsrc),y
 beq @n
 sta tmp4
 jsr random
 and #$1f
 sta tmp5
 lda tmp4
 sec
 sbc tmp5
 sta (fpheat),y
 tax
 lda flut,x
 sta (tmp2),y
@n dey
 bpl @c
 lda fpsrc
 clc
 adc #40
 sta fpsrc
 bcc @1
 inc fpsrc+1
@1 lda fpheat
 clc
 adc #40
 sta fpheat
 bcc @2
 inc fpheat+1
@2 lda tmp2
 clc
 adc #40
 sta tmp2
 bcc @3
 inc tmp3
@3 dec tcnt
 bne @row
 rts
#endif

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
