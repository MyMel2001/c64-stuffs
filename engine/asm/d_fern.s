; ===========================================================================
; Iterated function systems drawn in real time. Each map is  x' = a x + b y + e,  y' = c x + d y + f
; with a-d as signed 7 bit fractions (value/128) and e, f in pixels; x and y are signed 8 bit values
; around the middle of the picture. One map is picked at random by its probability.
; Defines FN_SETS, FN_FRAMES, PPF. Data per set: fs_n (number of maps), fs_map (the address of 6+2 bytes per map),
; fs_th (the thresholds 4 per set), titles fn_tl/fn_th.
; Map record (8 bytes): a b c d e f colour pad.
; ===========================================================================
fset     = $40
fx_x     = $41
fx_y     = $42
fmap     = $43            ; pointer to the map record (2 bytes) $43/$44
fsum     = $45
fcnt     = $46            ; 2 bytes $46/$47
fppf     = $48
fnx      = $49
fcol     = $4a
fthp     = $4b            ; pointer to thresholds (2 bytes)

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 lda #0
 sta fset
 jsr f_set
 rts

f_set
 lda #$00
 ldx #>SCRA
 jsr fill1k
 jsr bmp_clear
 ldx fset
 lda fn_ml,x
 sta fmap
 lda fn_mh,x
 sta fmap+1
 lda fn_tl,x
 sta fthp
 lda fn_th,x
 sta fthp+1
 lda fn_n,x
 sta fnx
 lda #0
 sta fx_x
 sta fx_y
 sta fcnt
 sta fcnt+1
 ; title
 ldx fset
 lda fn_ttl,x
 sta tptr
 lda fn_tth,x
 sta tptr+1
 lda #1
 sta tcx
 lda #24
 sta tcy
 lda #$f0
 sta tcol
 jsr btext
 rts

fx_main
 lda #PPF
 sta fppf
@pt
 ; choose the map
 jsr drand
 ldy #0
@k cmp (fthp),y
 bcc @got
 iny
 cpy fnx
 bcc @k
 dey
@got
 ; record = fmap + y*8
 tya
 asl
 asl
 asl
 clc
 adc fmap
 sta tmp0
 lda fmap+1
 adc #0
 sta tmp1
 ; nx = a x + b y + e
 ldy #0
 lda (tmp0),y
 ldx fx_x
 sta tmp2               ; keep a
 txa
 ldx tmp2
 jsr smul7
 sta fsum
 ldy #1
 lda (tmp0),y
 ldx fx_y
 stx tmp3
 tax
 lda tmp3
 jsr smul7
 clc
 adc fsum
 ldy #4
 clc
 adc (tmp0),y
 sta fsum               ; new x (kept until y is done)
 ; ny = c x + d y + f
 ldy #2
 lda (tmp0),y
 tax
 lda fx_x
 jsr smul7
 sta tmp4
 ldy #3
 lda (tmp0),y
 tax
 lda fx_y
 jsr smul7
 clc
 adc tmp4
 ldy #5
 clc
 adc (tmp0),y
 sta fx_y
 lda fsum
 sta fx_x
 ; the colour of the map
 ldy #6
 lda (tmp0),y
 sta fcol
 ; plot
 lda fx_x
 clc
 adc #FX_OX
 sta px
 lda #FX_OY
 sec
 sbc fx_y
 cmp #192
 bcs @skip
 sta py
 jsr plots
 lda fcol
 asl
 asl
 asl
 asl
 jsr setcell
@skip dec fppf
 beq @fin
 jmp @pt
@fin
 jsr waitframe
 inc fcnt
 bne @n
 inc fcnt+1
@n lda fcnt+1
 cmp #>FN_FRAMES
 bcc @e
 bne @sw
 lda fcnt
 cmp #<FN_FRAMES
 bcc @e
@sw inc fset
 lda fset
 cmp #FN_SETS
 bcc @ns
 lda #0
 sta fset
@ns jsr f_set
@e rts

h_bot
 inc frame
 jsr mus_play
 rts
