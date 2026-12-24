; ===========================================================================
; Screen melt - four pictures made of ramp font cells melt into each other, column by column (the wipe of a
; famous shooter). Pictures are stored column by column as (screen code, colour) pairs, 48 bytes a column and
; 1920 a picture. During a melt column x has an offset d (0 - 24): the rows above d show the bottom d rows of the next
; picture, the rest the top 24 - d rows of the current one, sliding down. Every column waits for a random delay (a
; random walk across the screen, like the original), then falls faster and faster. The columns are redrawn only
; when they move. Needs pic (4 * 1920 bytes), x48_l, x48_h (40 each), pb_l, pb_h (4 each), mul40 not needed.
; ===========================================================================
mdoff    = $c000          ; 40 bytes - the offset of each column
mddel    = $c030          ; 40 bytes - the delay of each column
mstate   = $34
mhold    = $35
mcur     = $36
mnxt     = $37
rcx      = $38
mdone    = $39
mcnt     = $3a
dp       = $3c            ; 2 bytes - screen
cp       = $3e            ; colour
sN       = $40            ; source pointer
mprev    = $42
mstep    = $43

fx_init
 jsr tx_init
 lda #0
 sta mstate
 sta mhold
 sta mcur
 lda #1
 sta mnxt
 ldx #39
 lda #0
@z sta mdoff,x
 dex
 bpl @z
 ; draw picture 0
 ldx #39
@c stx rcx
 jsr render_col
 ldx rcx
 dex
 bpl @c
 rts

fx_main
 jsr waitframe
 lda mstate
 bne @melt
 inc mhold
 lda mhold
 cmp #200
 bcc @r
 ; start a melt: delays as a random walk, 0 - 15
 lda #1
 sta mstate
 jsr drand
 and #7
 sta mprev
 ldx #0
@d jsr drand
 and #3
 sec
 sbc #1
 clc
 adc mprev
 bpl @p1
 lda #0
@p1 cmp #16
 bcc @p2
 lda #15
@p2 sta mprev
 sta mddel,x
 inx
 cpx #40
 bne @d
@r rts
@melt lda #0
 sta mdone
 ldx #39
@c2 lda mddel,x
 beq @mv
 dec mddel,x
 jmp @n
@mv lda mdoff,x
 cmp #24
 bcs @fin
 lsr
 lsr
 lsr
 clc
 adc #1
 clc
 adc mdoff,x
 cmp #25
 bcc @s
 lda #24
@s sta mdoff,x
 stx rcx
 jsr render_col
 ldx rcx
 jmp @n
@fin inc mdone
@n dex
 bpl @c2
 lda mdone
 cmp #40
 bne @r
 ; finished: the next picture is the current one
 lda mnxt
 sta mcur
 clc
 adc #1
 and #3
 sta mnxt
 lda #0
 sta mstate
 sta mhold
 ldx #39
@z2 sta mdoff,x
 dex
 bpl @z2
 rts

; draw column rcx with offset mdoff
render_col
 ldx rcx
 lda mdoff,x
 sta mcnt               ; d
 ; destination: screen row 0 of column x, colour likewise
 txa
 sta dp
 sta cp
 lda #>SCRA
 sta dp+1
 lda #>COLRAM
 sta cp+1
 ; rows 0..d-1 come from the bottom of the next picture
 lda mcnt
 beq @cur
 ; source = next picture + x*48 + (24-d)*2
 ldy mnxt
 lda pb_l,y
 clc
 adc x48_l,x
 sta sN
 lda pb_h,y
 adc x48_h,x
 sta sN+1
 lda #24
 sec
 sbc mcnt
 asl
 clc
 adc sN
 sta sN
 bcc @a1
 inc sN+1
@a1 ldy #0
 ldx #0
 lda mcnt
 sta mstep
@l1 lda (sN),y
 sta (dp,x)
 iny
 lda (sN),y
 sta (cp,x)
 iny
 jsr nextrow
 dec mstep
 bne @l1
@cur ; rows d..23 from the top of the current picture
 ldx rcx
 lda mcnt
 cmp #24
 bcs @done
 ldy mcur
 lda pb_l,y
 clc
 adc x48_l,x
 sta sN
 lda pb_h,y
 adc x48_h,x
 sta sN+1
 lda #24
 sec
 sbc mcnt
 sta mstep
 ldy #0
 ldx #0
@l2 lda (sN),y
 sta (dp,x)
 iny
 lda (sN),y
 sta (cp,x)
 iny
 jsr nextrow
 dec mstep
 bne @l2
@done rts

nextrow
 lda dp
 clc
 adc #40
 sta dp
 sta cp
 bcc @o
 inc dp+1
 inc cp+1
@o rts
