; development leftovers
screeninit
 .(
 ldx #0
l1
 lda #9
 sta COLRAM,x
 sta COLRAM+256,x
 sta COLS,x
 sta COLS+256,x
 lda #1
 sta COLRAM+768,x
 lda #32
 sta SCREEN,x
 sta SCREEN+256,x
 sta SCREEN+512,x
 sta SCREEN+768,x
 inx
 bne l1
 ldx #0
l2
 lda #9
 sta COLRAM+512,x
 sta COLS+512,x
 inx
 cpx #208
 bne l2
 ldx #0
l3
 lda #1
 sta COLRAM+720,x
 inx
 cpx #48
 bne l3
 lda #1
 sta BORDER
 rts
 .)
testend
 jmp testhook
tsdata .dsb 900,0
