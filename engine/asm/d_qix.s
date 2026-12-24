; ===========================================================================
; String art - the line between two bouncing points is redrawn every frame; the last QN lines stay
; on screen (the oldest is erased by drawing it again, XOR), mirrored left to right. The colour cells
; are a rainbow that is rotated every few frames, so the colours flow through the lines.
; Defines QN (history length), QSPD. Data: qx_col (rainbow, 64 bytes of colours).
; ===========================================================================
qa       = $40            ; x0 y0 x1 y1 of the live line: $40-$43
qb       = $44            ; velocities of the four coordinates (signed): $44-$47
qh       = $48            ; history write index
qrot     = $49
qi       = $4a
qfill    = $4b

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 lda #30
 sta qa
 lda #20
 sta qa+1
 lda #220
 sta qa+2
 lda #150
 sta qa+3
 lda #3
 sta qb
 lda #2
 sta qb+1
 lda #$fd
 sta qb+2
 lda #$fe
 sta qb+3
 lda #0
 sta qh
 sta qrot
 sta qfill
 ; the history is empty - lines of zero length at 0,0 would toggle one pixel, so mark them
 ldx #QN*4-1
 lda #0
@z sta qhist_x,x
 dex
 bpl @z
 lda #1
 sta tcx
 lda #24
 sta tcy
 lda #<q_title
 sta tptr
 lda #>q_title
 sta tptr+1
 lda #$f0
 sta tcol
 jsr btext
 jsr q_colours
 rts

; colours of the 24 cell rows by x, offset qrot
q_colours
 lda #<SCRA
 sta tmp0
 lda #>SCRA
 sta tmp1
 ldx #0                 ; row
@r ldy #0
@c tya
 clc
 adc qrot
 sta tmp2
 txa
 asl
 clc
 adc tmp2
 and #63
 sta tmp2
 stx tmp3
 tax
 lda qx_col,x
 asl
 asl
 asl
 asl
 sta (tmp0),y
 ldx tmp3
 iny
 cpy #40
 bne @c
 lda tmp0
 clc
 adc #40
 sta tmp0
 bcc @n
 inc tmp1
@n inx
 cpx #24
 bne @r
 rts

fx_main
 ; erase the oldest line (when the history is full), then store and draw the new one
 lda qfill
 cmp #QN
 bcc @nofull
 jsr q_erase
@nofull
 ; move the 4 coordinates
 ldx #3
@mv lda qa,x
 clc
 adc qb,x
 sta qa,x
 ; bounds: x in 8..247, y in 6..185
 cpx #1
 beq @isy
 cpx #3
 beq @isy
 cmp #8
 bcc @bounce
 cmp #248
 bcs @bounce
 bcc @mnext
@isy cmp #6
 bcc @bounce
 cmp #186
 bcs @bounce
 bcc @mnext
@bounce
 lda #0
 sec
 sbc qb,x
 sta qb,x
 lda qa,x
 clc
 adc qb,x
 clc
 adc qb,x
 sta qa,x
@mnext dex
 bpl @mv
 ; store in the history
 lda qh
 asl
 asl
 tax
 lda qa
 sta qhist_x,x
 lda qa+1
 sta qhist_x+1,x
 lda qa+2
 sta qhist_x+2,x
 lda qa+3
 sta qhist_x+3,x
 jsr q_draw_ptr
 lda qfill
 cmp #QN
 bcs @adv
 inc qfill
@adv inc qh
 lda qh
 cmp #QN
 bcc @w
 lda #0
 sta qh
@w jsr waitframe
 inc qrot2
 lda qrot2
 and #3
 bne @e
 inc qrot
 jsr q_colours
@e rts

; erase = draw again the line at qh
q_erase
 lda qh
 asl
 asl
 tax
 jmp q_draw_ptr0

q_draw_ptr
 lda qh
 asl
 asl
 tax
q_draw_ptr0
 lda qhist_x,x
 sta lx0
 lda qhist_x+1,x
 sta ly0
 lda qhist_x+2,x
 sta lx1
 lda qhist_x+3,x
 sta ly1
 stx qi
 jsr line
 ; the mirror image
 ldx qi
 lda #255
 sec
 sbc qhist_x,x
 sta lx0
 lda qhist_x+1,x
 sta ly0
 lda #255
 sec
 sbc qhist_x+2,x
 sta lx1
 lda qhist_x+3,x
 sta ly1
 jmp line

qrot2 .byt 0
qhist_x .dsb QN*4,0

h_bot
 inc frame
 jsr mus_play
 rts
