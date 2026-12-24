; ===========================================================================
; Maths for the hand written demos - 8 bit multiplies, a better random number.
; Uses zero page $2e-$31 (mta mtb mrl mrh).
; ===========================================================================
mta      = $2e
mtb      = $2f
mrl      = $30
mrh      = $31

; ---- maths -----------------------------------------------------------------
; unsigned mta * mtb -> A = high byte, mtb = low byte
mul8u
 lda #0
 ldx #8
 lsr mtb
@l bcc @s
 clc
 adc mta
@s ror
 ror mtb
 dex
 bne @l
 rts

; signed A * signed X -> mrh:mrl (signed 16 bit)
smul
 sta mta
 stx mtb
 eor mtb
 php
 lda mta
 bpl @a
 eor #$ff
 clc
 adc #1
 sta mta
@a lda mtb
 bpl @b
 eor #$ff
 clc
 adc #1
 sta mtb
@b jsr mul8u
 sta mrh
 lda mtb
 sta mrl
 plp
 bpl @p
 lda #0
 sec
 sbc mrl
 sta mrl
 lda #0
 sbc mrh
 sta mrh
@p rts

; (signed A * unsigned X) >> 8 -> A (signed)
smulk
 sta mta
 stx mtb
 lda mta
 php                    ; N = sign of A
 bpl @a
 eor #$ff
 clc
 adc #1
 sta mta
@a jsr mul8u
 plp
 bpl @p
 eor #$ff
 clc
 adc #1
@p rts

; a better random number (the core's random is called 8 times so that neighbours are not related)
drand
 ldy #7
@l jsr random
 dey
 bpl @l
 rts


; (A signed * X signed 7 bit fraction) -> A signed, A*X/128
smul7
 jsr smul
 lda mrl
 asl
 lda mrh
 rol
 rts

