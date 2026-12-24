; ===========================================================================
; Lissajous scope - SC_N dots (two pixels wide) on a curve x = sin(a t + phase), y = sin(b t), redrawn every frame
; (the old dots are erased by plotting them again, XOR), the ratio changes every SC_FRAMES frames.
; Defines: SC_N (dots, 96), SC_MODES, SC_FRAMES. Data: sc_a, sc_b (16 bit angle step per dot for each
; mode, lo/hi tables sc_al sc_ah sc_bl sc_bh), sc_ps (phase speed), sc_tl/th titles, sc_cols (25 colours).
; sin256 (signed) from the demo.
; ===========================================================================
si       = $40
axl      = $41
axh      = $42
ayl      = $43
ayh      = $44
phl      = $45
phh      = $46
smode    = $47
sdl      = $48
sdh      = $49
sdc      = $4a            ; frame counter 2 bytes: $4a/$4b
sstl     = $4c            ; step a (16 bit)
ssth     = $4d
sbtl     = $4e            ; step b
sbth     = $4f
sph      = $50            ; phase speed

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 lda #0
 sta smode
 sta phl
 sta phh
 ldx #SC_N-1
 lda #128
@o sta sc_ox,x
 sta sc_oy,x
 dex
 bpl @o
 jsr sc_mode
 rts

; set up the mode in smode - steps, title, colours
sc_mode
 ldx smode
 lda sc_al,x
 sta sstl
 lda sc_ah,x
 sta ssth
 lda sc_bl,x
 sta sbtl
 lda sc_bh,x
 sta sbth
 lda sc_ps,x
 sta sph
 lda #0
 sta sdc
 sta sdc+1
 ; clear the title row (bitmap cells 960-999) and write the new title
 lda #<(BITMAP+24*320)
 sta tmp0
 lda #>(BITMAP+24*320)
 sta tmp1
 ldy #0
 ldx #2
 lda #0
@cl sta (tmp0),y
 iny
 bne @cl
 inc tmp1
 dex
 bne @cl
 ldx smode
 lda sc_tl,x
 sta tptr
 lda sc_th,x
 sta tptr+1
 lda #24
 sta tcy
 lda #1
 sta tcx
 lda #$f0
 sta tcol
 jsr btext
 ; colours: the row colours of the mode, 40 cells wide, all 24 rows
 ldx smode
 lda sc_cl,x
 sta tmp0
 lda sc_ch,x
 sta tmp1
 lda #<SCRA
 sta tmp2
 lda #>SCRA
 sta tmp3
 ldx #0
@r ldy #0
 lda (tmp0),y
 sta tmp4
 ldy #39
 lda tmp4
@f sta (tmp2),y
 dey
 bpl @f
 inc tmp0
 bne @a
 inc tmp1
@a lda tmp2
 clc
 adc #40
 sta tmp2
 bcc @b
 inc tmp3
@b inx
 cpx #24
 bne @r
 rts

fx_main
 ; step the phase
 lda phl
 clc
 adc sph
 sta phl
 bcc @p
 inc phh
@p lda phh
 sta axh
 lda phl
 sta axl
 lda #0
 sta ayl
 sta ayh
 ldx #0
@d stx si
 ; erase the old dot
 lda sc_ox,x
 sta px
 lda sc_oy,x
 sta py
 jsr plot4
 ; new dot
 ldx axh
 lda sin256,x
 eor #$80
 sta px
 ldx ayh
 lda sin256,x
 sta tmp5
 cmp #$80
 ror
 cmp #$80
 ror                    ; s/4 (signed)
 sta tmp4
 lda tmp5
 sec
 sbc tmp4               ; s - s/4 = 0.75 s
 clc
 adc #96
 sta py
 ldx si
 lda px
 sta sc_ox,x
 lda py
 sta sc_oy,x
 jsr plot4
 ; advance the angles
 lda axl
 clc
 adc sstl
 sta axl
 lda axh
 adc ssth
 sta axh
 lda ayl
 clc
 adc sbtl
 sta ayl
 lda ayh
 adc sbth
 sta ayh
 ldx si
 inx
 cpx #SC_N
 bne @d
 jsr waitframe
 ; mode change
 inc sdc
 bne @m
 inc sdc+1
@m lda sdc+1
 cmp #>SC_FRAMES
 bcc @e
 bne @sw
 lda sdc
 cmp #<SC_FRAMES
 bcc @e
@sw inc smode
 lda smode
 cmp #SC_MODES
 bcc @s2
 lda #0
 sta smode
@s2 jsr sc_mode
@e rts

; a dot is 2 by 2 pixels
plot4
 jsr plotx
 inc px
 jmp plotx

sc_ox .dsb SC_N,0
sc_oy .dsb SC_N,0

h_bot
 inc frame
 jsr mus_play
 rts
