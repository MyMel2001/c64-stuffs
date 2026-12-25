; ===========================================================================
; Stable raster by the double interrupt trick (PAL, 63 cycle lines).
; The chain entry that uses it has the vector stab1 (a raw handler) and the line N where
; the first interrupt comes. The second one comes on line N+1; after the sync, the code at
; stab_go runs cycle exact at a known place in the line (the caller defines stab_go as a
; subroutine ending in rts). Needs STABX, the count that makes the sync (8..10 on PAL).
;
; The second interrupt has to come while the nops run, but if the first one is served late
; (the interrupt before it ran long, which happens on NTSC with its shorter frame) it can come
; later, even inside the delay loop of stab2, where X is a loop counter and no longer the stack
; pointer. So the stack pointer is kept in memory (stab_sp), not in X: stab2 starts from it
; in every case. The cycle count of stab2 is unchanged: the loop is one pass shorter, the
; two nops replace the bit, and loading the pointer from memory makes up the rest.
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
 stx stab_sp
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
 ldx stab_sp
 txs
 ldx #STABX-1
@d dex
 bne @d
 nop
 nop
 lda RASTER
 cmp RASTER
 beq @s
@s
 jsr stab_go
 lda #$ff
 sta VIRQ
 jmp irq_tail
stab_sp .byt 0
