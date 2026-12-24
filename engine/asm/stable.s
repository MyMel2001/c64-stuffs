; ===========================================================================
; Stable raster by the double interrupt trick (PAL, 63 cycle lines).
; The chain entry that uses it has the vector stab1 (a raw handler) and the line N where
; the first interrupt comes. The second one comes on line N+1; after the sync, the code at
; stab_go runs cycle exact at a known place in the line (the caller defines stab_go as a
; subroutine ending in rts). Needs STABX, the count that makes the sync (8..10 on PAL).
; ===========================================================================
stab1
 pha
 txa
 pha
 tya
 pha
 lda #<stab2
 sta $fffe
 lda #>stab2
 sta $ffff
 inc RASTER
 lda #$ff
 sta VIRQ
 tsx
 cli
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
stab2
 txs
 ldx #STABX
@d dex
 bne @d
 bit $ea
 lda RASTER
 cmp RASTER
 beq @s
@s
 jsr stab_go
 lda #$ff
 sta VIRQ
 jmp irq_tail
