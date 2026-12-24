; ===========================================================================
; Analog clock - dial with 60 ticks, three hands drawn with XOR lines, a ring of 60 dots that fills up
; with the seconds and a digital readout. The time runs from the raster interrupt (50 frames = 1 second).
; Data: ck_ox ck_oy (outer tick ends), ck_ix ck_iy (inner ends of the minute ticks), ck_hx ck_hy (inner ends of hour
; ticks), ck_sx ck_sy (second hand end), ck_mx ck_my (minute hand), ck_nx ck_ny (hour hand), ck_dx ck_dy
; (ring dots), ck_col (1000 cell colours), ck_num (4 numerals - 3 bytes each: column, row, text pointer lo/hi is in
; ck_nl/ck_nh). 60 entries each.
; ===========================================================================
tsec     = $40
tmin     = $41
thr      = $42
tcount   = $43
tchg     = $44
osec     = $45
omin     = $46
ohr      = $47
ci2      = $48
cstr     = $50            ; 8 text bytes + 0

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 ; cell colours
 lda #<ck_col
 sta tmp0
 lda #>ck_col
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
 lda #40
 sta tsec
 lda #8
 sta tmin
 lda #10
 sta thr
 lda #0
 sta tcount
 sta tchg
 ; the dial
 ldx #0
@t stx ci2
 lda ck_ox,x
 sta lx0
 lda ck_oy,x
 sta ly0
 lda ck_ix,x
 sta lx1
 lda ck_iy,x
 sta ly1
 jsr line
 ldx ci2
 inx
 cpx #60
 bne @t
 ; the numerals
 ldx #0
@n stx ci2
 lda ck_nc,x
 sta tcx
 lda ck_nr,x
 sta tcy
 lda ck_nl,x
 sta tptr
 lda ck_nh,x
 sta tptr+1
 lda #$7b
 sta tcol
 jsr btext
 ldx ci2
 inx
 cpx #4
 bne @n
 ; ring dots up to the current second
 ldx #0
@d stx ci2
 jsr ring_dot
 ldx ci2
 inx
 cpx tsec
 bcc @d
 beq @d
 ; hands and text
 jsr hands
 jsr show_text
 rts

; set the dot of ring position X (2 by 2 pixels)
ring_dot
 lda ck_dx,x
 sta px
 lda ck_dy,x
 sta py
 jsr plots
 inc px
 jsr plots
 inc py
 jsr plots
 dec px
 jmp plots

; XOR the three hands
hands
 ldx tsec
 lda ck_sx,x
 sta lx1
 lda ck_sy,x
 sta ly1
 jsr hand
 ldx tmin
 lda ck_mx,x
 sta lx1
 lda ck_my,x
 sta ly1
 jsr hand
 ; the hour hand: hour*5 + minute/12
 lda thr
 asl
 asl
 clc
 adc thr
 sta tmp5
 lda tmin
 ldx #0
@h cmp #12
 bcc @hd
 sbc #12
 inx
 bne @h
@hd txa
 clc
 adc tmp5
 tax
 lda ck_nx,x
 sta lx1
 lda ck_ny,x
 sta ly1
hand
 lda #128
 sta lx0
 lda #96
 sta ly0
 jmp line

show_text
 ; HH:MM:SS
 lda thr
 bne @h1
 lda #12
@h1 ldx #0
 jsr two
 lda #58
 sta cstr+2
 lda tmin
 ldx #3
 jsr two
 lda #58
 sta cstr+5
 lda tsec
 ldx #6
 jsr two
 lda #0
 sta cstr+8
 lda #<cstr
 sta tptr
 lda #>cstr
 sta tptr+1
 lda #16
 sta tcx
 lda #24
 sta tcy
 lda #$f0
 sta tcol
 jmp btext

; two decimal digits of A at cstr+X
two
 ldy #0
@t cmp #10
 bcc @u
 sbc #10
 iny
 bne @t
@u clc
 adc #48
 sta cstr+1,x
 tya
 clc
 adc #48
 sta cstr,x
 rts

fx_main
 jsr waitframe
 lda tchg
 beq @e
 lda #0
 sta tchg
 jsr hands              ; erase
 ; the ring: a new minute clears it
 lda tsec
 bne @r
 ldx #59
@cl stx ci2
 lda ck_dx,x
 sta px
 lda ck_dy,x
 sta py
 jsr plotc
 inc px
 jsr plotc
 inc py
 jsr plotc
 dec px
 jsr plotc
 ldx ci2
 dex
 bpl @cl
@r ldx tsec
 jsr ring_dot
 jsr hands              ; draw
 jsr show_text
@e rts

h_bot
 inc frame
 jsr mus_play
 inc tcount
 lda tcount
 cmp #50
 bcc @e
 lda #0
 sta tcount
 lda #1
 sta tchg
 inc tsec
 lda tsec
 cmp #60
 bcc @e
 lda #0
 sta tsec
 inc tmin
 lda tmin
 cmp #60
 bcc @e
 lda #0
 sta tmin
 inc thr
 lda thr
 cmp #12
 bcc @e
 lda #0
 sta thr
@e rts
