; ===========================================================================
; Spiral galaxy - GN stars on two log spiral arms, each turning at its own speed (inner stars faster),
; seen at an angle. Stars are plotted with XOR so the old ones are erased by plotting them again.
; Data: gx_r (radius 0-255), gx_a (start angle), gx_w (speed, 16 bit lo/hi gx_wl gx_wh), gal_col (1000 cell colours),
; sin256, cos is sin256+64.
; ===========================================================================
gi       = $40
gan      = $41            ; angle of the star being done
gr       = $42
gy       = $43
gcnt     = $44

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 ; cell colours from the table
 lda #<gal_col
 sta tmp0
 lda #>gal_col
 sta tmp1
 lda #<SCRA
 sta tmp2
 lda #>SCRA
 sta tmp3
 ldx #4
 ldy #0
@c lda (tmp0),y
 sta (tmp2),y
 iny
 bne @c
 inc tmp1
 inc tmp3
 dex
 bne @c
 ldx #GN-1
 lda #128
@o sta ga_ox,x
 lda #96
 sta ga_oy,x
 dex
 bpl @o
 ; angles start at gx_a
 ldx #GN-1
@a lda gx_a,x
 sta ga_ah,x
 lda #0
 sta ga_al,x
 dex
 bpl @a
 lda #1
 sta tcx
 lda #24
 sta tcy
 lda #<g_title
 sta tptr
 lda #>g_title
 sta tptr+1
 lda #$f0
 sta tcol
 jsr btext
 rts

fx_main
 ldx #0
@s stx gi
 ; erase
 lda ga_ox,x
 sta px
 lda ga_oy,x
 sta py
 jsr plotx
 ldx gi
 ; advance the angle
 lda ga_al,x
 clc
 adc gx_wl,x
 sta ga_al,x
 lda ga_ah,x
 adc gx_wh,x
 sta ga_ah,x
 tay
 lda gx_r,x
 sta gr
 ; x = 128 + cos(a) * r >> 8 ; y = 96 + sin(a) * r * 0.6 >> 8
 lda sin256+64,y
 ldx gr
 jsr smulk
 clc
 adc #128
 sta px
 ldx gi
 ldy ga_ah,x
 lda sin256,y
 ldx gr
 jsr smulk
 sta tmp5
 cmp #$80
 ror
 sta tmp4               ; s/2
 cmp #$80
 ror
 cmp #$80
 ror                    ; s/8
 clc
 adc tmp4
 clc
 adc #92
 sta py
 ldx gi
 lda px
 sta ga_ox,x
 lda py
 sta ga_oy,x
 jsr plotx
 ldx gi
 inx
 cpx #GN
 bne @s
 jsr waitframe
 rts

ga_ox .dsb GN,0
ga_oy .dsb GN,0
ga_ah .dsb GN,0
ga_al .dsb GN,0

h_bot
 inc frame
 jsr mus_play
 rts
