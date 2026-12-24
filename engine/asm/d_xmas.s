; ===========================================================================
; Christmas tree - a multicolour bitmap picture (rows 0-21) of a tree with lights, a star, presents and a moon,
; and a text strip under it (title, line, scroller). The lights are the multicolour pixels that take their colour from
; colour RAM, so making them blink is writing one nibble per cell: XM_N cells, each with a palette class (lights, sky
; stars, the star on top) and a phase, and every XM_RATE frames the cell takes the next colour of its palette. Eight
; snowflake sprites fall in front of it all and sway on a sine.
; Data: art_data (bitmap 8000, screen 1000, colour 1000, background 1), xm_ol xm_oh (colour RAM offset of each blinking
; cell), xm_cls (palette class * 8), xm_ph (phase), xm_pal (3 palettes of 8), art_title, art_sub, sprite data (sp_data),
; sin256, fl_xl fl_xh (base x), fl_y (start y), fl_spd, fl_ph.
; ===========================================================================
xt       = $34
xcnt     = $35
fk       = $36
fvt      = $37
zpa      = $38            ; 2 bytes
fyl      = $3a            ; 8 bytes: y fraction
fyh      = $42            ; 8 bytes: y
msbacc   = $4a
fxl      = $4b
fxh      = $4c

fx_init
 COPY(art_data, BITMAP, 8000)
 COPY(art_data+8000, SCRA, 1000)
 COPY(art_data+9000, COLRAM, 1000)
 lda art_data+10000
 sta BGCOL
 lda #$20
 ldx #>SCRB
 jsr fill1k
 lda #0
 jsr copy_rom_font
 jsr scr_init
 ldx #39
@c lda #1
 sta COLRAM+22*40,x
 lda #13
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
@f COPY(sp_data, SPRDATA, 64)
 lda #64
 ldx #7
@p sta SCRA+$3f8,x
 sta SCRB+$3f8,x
 dex
 bpl @p
 lda #$ff
 sta SPREN
 lda #0
 sta SPRMC
 sta SPRPRI
 sta SPRXEX
 sta SPRYEX
 lda #1
 ldx #7
@k sta SPRCOL,x
 dex
 bpl @k
 lda #0
 sta xt
 sta xcnt
 ldx #7
@s lda fl_y,x
 sta fyh,x
 lda #0
 sta fyl,x
 dex
 bpl @s
 rts

fx_main
 jsr waitframe
 ; the lights
 inc xcnt
 lda xcnt
 cmp #XM_RATE
 bcc @sn
 lda #0
 sta xcnt
 inc xt
 jsr blink
@sn jsr snow
 rts

blink
 ldx #XM_N-1
@b lda xm_ol,x
 sta zpa
 lda xm_oh,x
 clc
 adc #>COLRAM
 sta zpa+1
 lda xm_ph,x
 clc
 adc xt
 and #7
 ora xm_cls,x
 tay
 lda xm_pal,y
 ldy #0
 sta (zpa),y
 dex
 bpl @b
 rts

; the snowflakes
snow
 ldx #7
@f stx fk
 lda fyl,x
 clc
 adc fl_spd,x
 sta fyl,x
 bcc @nc
 inc fyh,x
@nc lda fyh,x
 cmp #205
 bcc @ok
 lda #34
 sta fyh,x
@ok txa
 asl
 tay
 lda fyh,x
 sta SPRX+1,y
 ; x = base + a sway of -16..15
 lda frame
 asl
 clc
 adc fl_ph,x
 tax
 lda sin256,x
 ldx fk
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 sta fvt
 lda fl_xl,x
 clc
 adc fvt
 sta fxl
 lda #0
 ldy fvt
 bpl @p
 lda #$ff
@p adc fl_xh,x
 sta fxh
 txa
 asl
 tay
 lda fxl
 sta SPRX,y
 lda fxh
 and #1
 beq @m0
 lda msbacc
 ora bit8,x
 jmp @m1
@m0 lda msbacc
 and mask8,x
@m1 sta msbacc
 dex
 bmi @done
 jmp @f
@done lda msbacc
 sta SPRXMSB
 rts

bit8 .byt 1,2,4,8,16,32,64,128
mask8 .byt $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f

h_bot
 inc frame
 jsr mus_play
 jsr scr_update
 jsr scr_h2
 lda #$3b
 sta VCTL1
 lda #$18
 sta VCTL2
 lda #$08
 sta VMEM
 lda art_data+10000
 sta BGCOL
 rts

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
