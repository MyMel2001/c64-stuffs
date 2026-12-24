; ===========================================================================
; Matrix rain - 40 columns of falling code in hires text mode. Every column has a head (a row, a speed in
; frames per row and a pause before it restarts). The head draws a random glyph from a made up set of 64
; characters (codes 128-191) in white; every cell has an age that counts up every other frame and colours the
; cell through a white - light green - green - dark grey - black table. Now and then the rain parts and
; leaves a message, which is held bright for a while and then fades with everything else.
; Data: mx_glyph (64*8), mx_col (16 colours by age), mx_ro_l mx_ro_h (row*40 for 24 rows), mx_mo_l/h/c (message
; cells: offset low, high and screen code), mx_mn (their number).
; ===========================================================================
mxage    = $c000          ; 960 ages
mxhy     = $c400          ; 40 each: head row, speed, countdown, pause
mxsp     = $c430
mxcn     = $c460
mxhd     = $c490
AMAX     = 12

mxp      = $28            ; screen pointer
mxq      = $2a            ; age pointer
mxr      = $2c            ; colour pointer
mxc      = $2e
mxph     = $2f            ; 2 bytes

fx_init
 jsr tx_init
 COPY(mx_glyph, CHARS+128*8, 64*8)
 ; all black and old, glyphs everywhere
 lda #0
 sta mxph
 sta mxph+1
 ldx #0
@a lda #AMAX
 sta mxage,x
 sta mxage+256,x
 sta mxage+512,x
 sta mxage+768,x
 dex
 bne @a
 ldx #39
@h stx mxc
 jsr drand
 and #3
 tay
 lda mx_spd,y
 ldx mxc
 sta mxsp,x
 sta mxcn,x
 jsr drand
 and #31
 sta mxhy,x
 jsr drand
 and #15
 clc
 adc #4
 ldx mxc
 sta mxhd,x
 ; start somewhere above the screen: hy = 24 + delay so they restart at once at different times
 lda mxhd,x
 clc
 adc #24
 sta mxhy,x
 dex
 bpl @h
 ; fill the screen with random glyphs, black
 ldx #0
@g jsr drand
 and #63
 ora #128
 sta SCRA,x
 jsr drand
 and #63
 ora #128
 sta SCRA+256,x
 jsr drand
 and #63
 ora #128
 sta SCRA+512,x
 dex
 bne @g
 ldx #190
@g2 jsr drand
 and #63
 ora #128
 sta SCRA+768,x
 dex
 bne @g2
 lda #0
 ldx #0
@bl sta COLRAM,x
 sta COLRAM+256,x
 sta COLRAM+512,x
 dex
 bne @bl
 ldx #191
@b2 sta COLRAM+768,x
 dex
 bpl @b2
 rts

fx_main
 jsr waitframe
 inc mxph
 bne @1
 inc mxph+1
@1 lda mxph
 and #1
 bne @na
 jsr age_all
@na jsr heads
 jsr flicker
 jsr message
 rts

; one step older - and the colour that goes with it
age_all
 ldx #0
@l0 lda mxage,x
 cmp #AMAX
 bcs @s0
 adc #1
 sta mxage,x
 tay
 lda mx_col,y
 sta COLRAM,x
@s0 inx
 bne @l0
@l1 lda mxage+256,x
 cmp #AMAX
 bcs @s1
 adc #1
 sta mxage+256,x
 tay
 lda mx_col,y
 sta COLRAM+256,x
@s1 inx
 bne @l1
@l2 lda mxage+512,x
 cmp #AMAX
 bcs @s2
 adc #1
 sta mxage+512,x
 tay
 lda mx_col,y
 sta COLRAM+512,x
@s2 inx
 bne @l2
@l3 lda mxage+768,x
 cmp #AMAX
 bcs @s3
 adc #1
 sta mxage+768,x
 tay
 lda mx_col,y
 sta COLRAM+768,x
@s3 inx
 cpx #192
 bne @l3
 rts

heads
 ldx #39
@c stx mxc
 dec mxcn,x
 bne @n
 lda mxsp,x
 sta mxcn,x
 inc mxhy,x
 lda mxhy,x
 cmp #24
 bcc @draw
 sec
 sbc #24
 cmp mxhd,x
 bcc @n
 ; restart with a new speed and pause
 lda #0
 sta mxhy,x
 jsr drand
 and #3
 tay
 lda mx_spd,y
 ldx mxc
 sta mxsp,x
 jsr drand
 and #31
 ldx mxc
 sta mxhd,x
 lda #0
@draw tay
 lda mx_ro_l,y
 sta mxp
 sta mxq
 sta mxr
 lda mx_ro_h,y
 clc
 adc #>SCRA
 sta mxp+1
 lda mx_ro_h,y
 clc
 adc #>mxage
 sta mxq+1
 lda mx_ro_h,y
 clc
 adc #>COLRAM
 sta mxr+1
 jsr drand
 and #63
 ora #128
 ldy mxc
 sta (mxp),y
 lda #0
 sta (mxq),y
 lda mx_col
 sta (mxr),y
@n ldx mxc
 dex
 bpl @c
 rts

; a few cells get a new glyph every frame, so the trails shimmer
flicker
 ldx #12
@f jsr drand
 sta tmp0
 jsr drand
 and #3
 sta tmp1
 lda tmp1
 clc
 adc #>SCRA
 sta mxp+1
 lda tmp0
 sta mxp
 lda tmp1
 cmp #3
 bne @ok
 lda tmp0
 cmp #192
 bcs @s
@ok jsr drand
 and #63
 ora #128
 ldy #0
 sta (mxp),y
@s dex
 bne @f
 rts

; the message is held for 256 passes (about ten seconds) out of every 1024
message
 lda mxph+1
 and #3
 tay
 lda mx_win,y
 beq @no
 ldx mx_mn
@m dex
 bmi @no
 lda mx_mo_l,x
 sta mxp
 sta mxq
 sta mxr
 lda mx_mo_h,x
 clc
 adc #>SCRA
 sta mxp+1
 lda mx_mo_h,x
 clc
 adc #>mxage
 sta mxq+1
 lda mx_mo_h,x
 clc
 adc #>COLRAM
 sta mxr+1
 lda mx_mc,x
 ldy #0
 sta (mxp),y
 lda #2
 sta (mxq),y
 lda mx_col+2
 sta (mxr),y
 jmp @m
@no rts
