; ===========================================================================
; Chip jam - a look inside the player. A cursor sweeps across the screen; wherever a voice is sounding it leaves a dot
; at the height of its note (rows 0-19, high notes at the top) in a colour of its own, and everything glows away
; behind the cursor (a level of the ramp font that counts down). Under the roll three bars show the voices: a
; new note (the gate counter of the player goes up) fills a bar and it drains again. The third voice - the drums -
; flashes the border. The notes come straight from the player's variables: v_note, v_on and v_gc.
; Data: rowof (128 bytes: note to row), vcol (3 colours), mulrow_l/h (26), flashcols (6).
; ===========================================================================
cx       = $34
cpass    = $35
gcprev   = $36            ; 3 bytes
vu       = $39            ; 3 bytes
bfl      = $3c
crow     = $3d
cvoice   = $3e
sp       = $40            ; 2 bytes
cp       = $42
vlen     = $44

fx_init
 jsr tx_init
 lda #0
 sta cx
 sta cpass
 sta bfl
 ldx #2
@z sta vu,x
 sta gcprev,x
 dex
 bpl @z
 ; the screen is level 0 everywhere
 lda #128
 ldx #>SCRA
 jsr fill1k
 jsr scr_init
 ; the colours of the voice bars
 ldx #39
@c lda vcol
 clc
 adc #8
 sta COLRAM+20*40,x
 lda vcol+1
 clc
 adc #8
 sta COLRAM+21*40,x
 lda vcol+2
 clc
 adc #8
 sta COLRAM+22*40,x
 dex
 bpl @c
 rts

fx_main
 jsr waitframe
 inc cpass
 jsr decay
 lda cpass
 and #1
 bne @nc
 inc cx
 lda cx
 cmp #40
 bcc @nc
 lda #0
 sta cx
@nc ldx #2
@v stx cvoice
 ; a new note? the gate counter went up
 lda v_gc,x
 cmp gcprev,x
 sta gcprev,x
 bcc @nonew
 beq @nonew
 lda #39
 sta vu,x
 cpx #2
 bne @nonew
 lda #5
 sta bfl
@nonew lda vu,x
 beq @d0
 sec
 sbc #1
 sta vu,x
@d0 ; the dot
 lda v_on,x
 beq @next
 ldy v_note,x
 lda rowof,y
 sta crow
 jsr cellptr
 ldy cx
 lda #223
 sta (sp),y
 ldx cvoice
 lda vcol,x
 clc
 adc #8
 sta (cp),y
 ; the cells above and below
 lda crow
 beq @nu
 sec
 sbc #1
 jsr cellptr
 ldy cx
 jsr glow
@nu lda crow
 cmp #19
 bcs @next
 clc
 adc #1
 jsr cellptr
 ldy cx
 jsr glow
@next ldx cvoice
 dex
 bpl @v
 jsr bars
 ; the border flash
 lda bfl
 beq @nb
 dec bfl
 ldx bfl
 lda flashcols,x
 sta BORDER
@nb rts

glow
 ldx cvoice
 lda (sp),y
 cmp #188
 bcs @o
 lda #188
 sta (sp),y
 lda vcol,x
 clc
 adc #8
 sta (cp),y
@o rts

; A = row -> sp = SCRA + row*40, cp = COLRAM + row*40
cellptr
 tay
 lda mulrow_l,y
 sta sp
 sta cp
 lda mulrow_h,y
 clc
 adc #>SCRA
 sta sp+1
 lda mulrow_h,y
 clc
 adc #>COLRAM
 sta cp+1
 rts

; the three bars on rows 20-22
bars
 ldx #0
@b lda mulrow_l+20,x
 sta sp
 lda mulrow_h+20,x
 clc
 adc #>SCRA
 sta sp+1
 lda vu,x
 sta vlen
 ldy #0
@c cpy vlen
 bcs @off
 lda #223
 sec
 sbc vgrad,y
 jmp @w
@off lda #128
@w sta (sp),y
 iny
 cpy #40
 bne @c
 inx
 cpx #3
 bne @b
 rts

; every cell of the roll (rows 0-19, 800 cells) loses two levels
decay
 ldx #0
@a lda SCRA,x
 cmp #130
 bcs @a1
 lda #130
@a1 sec
 sbc #2
 sta SCRA,x
 inx
 bne @a
@b lda SCRA+256,x
 cmp #130
 bcs @b1
 lda #130
@b1 sec
 sbc #2
 sta SCRA+256,x
 inx
 bne @b
@c lda SCRA+512,x
 cmp #130
 bcs @c1
 lda #130
@c1 sec
 sbc #2
 sta SCRA+512,x
 inx
 bne @c
@d lda SCRA+768,x
 cmp #130
 bcs @d1
 lda #130
@d1 sec
 sbc #2
 sta SCRA+768,x
 inx
 cpx #32
 bne @d
 rts
