; ===========================================================================
; math: quarter-square multiplication and friends
; ===========================================================================

; mul8: ml/mh = A * X   (unsigned 8 x 8 -> 16). Clobbers A, X, Y.
mul8
 .(
 sta ma
 stx mb
 clc
 adc mb              ; a+b
 bcs big
 tay
 lda sqlo,y
 sta ml
 lda sqhi,y
 sta mh
 jmp diff
big
 tay
 lda sqlo+256,y
 sta ml
 lda sqhi+256,y
 sta mh
diff
 lda ma
 sec
 sbc mb
 bcs pos
 eor #$ff
 adc #1
pos
 tay
 lda ml
 sec
 sbc sqlo,y
 sta ml
 lda mh
 sbc sqhi,y
 sta mh
 rts
 .)

; fmul: rh:rl = (fa * (f1:f0)) >> 8.  fa in A.  Clobbers A,X,Y.
fmul
 .(
 sta fa
 ldx f1
 jsr mul8
 lda ml
 sta rl
 lda mh
 sta rh
 lda fa
 ldx f0
 jsr mul8
 lda mh
 clc
 adc rl
 sta rl
 bcc done
 inc rh
done
 rts
 .)

; smcore: t7:t6:t5 = |sx| * sc   (sxl/sxh signed 16, sc unsigned); toggles sg if sx < 0
smcore
 .(
 lda sxh
 bpl spos
 sec
 lda #0
 sbc sxl
 sta sxl
 lda #0
 sbc sxh
 sta sxh
 lda sg
 eor #1
 sta sg
spos
 lda sxh
 ldx sc
 jsr mul8
 lda ml
 sta t6
 lda mh
 sta t7
 lda sxl
 ldx sc
 jsr mul8
 lda ml
 sta t5
 lda mh
 clc
 adc t6
 sta t6
 bcc ok
 inc t7
ok
 rts
 .)

; smul: rh:rl = (sx * A) >> 7    (sx signed 16, A signed 8)
smul
 .(
 ldx #0
 stx sg
 tax
 bpl pos
 eor #$ff
 clc
 adc #1
 inc sg
pos
 sta sc
 jsr smcore
 asl t5
 rol t6
 rol t7
 jmp smfin
 .)

; smulu: rh:rl = (sx * A) >> 8   (sx signed 16, A unsigned 8)
smulu
 .(
 ldx #0
 stx sg
 sta sc
 jsr smcore
 .)
smfin
 .(
 lda t6
 sta rl
 lda t7
 sta rh
 lda sg
 beq done
 sec
 lda #0
 sbc rl
 sta rl
 lda #0
 sbc rh
 sta rh
done
 rts
 .)

; sd87: rh:rl = (A * tp) >> 7  (A signed 8, tp unsigned 8) -> signed 16 (small)
sd87
 .(
 ldx #0
 stx sg
 tax
 bpl pos
 eor #$ff
 clc
 adc #1
 inc sg
pos
 ldx tp
 jsr mul8
 asl ml
 rol mh
 lda mh
 sta rl
 lda #0
 sta rh
 lda sg
 beq done
 sec
 lda #0
 sbc rl
 sta rl
 lda #0
 sbc rh
 sta rh
done
 rts
 .)

; rnd: A = next pseudo random byte
rnd
 .(
 lda seed
 asl
 bcc nx
 eor #$1d
nx
 sta seed
 rts
 .)

; div8: A = (A * 256) / X  for A <= X  (result clamped to 255).  Clobbers t0,t1,t2.
div8
 .(
 stx t0
 sta t1
 lda #0
 sta t2
 ldx #8
dl
 asl t1
 bcs sub
 lda t1
 cmp t0
 bcc nos
sub
 lda t1
 sec
 sbc t0
 sta t1
 sec
 bcs sh
nos
 clc
sh
 rol t2
 dex
 bne dl
 lda t2
 rts
 .)

; aim: angle (0..1023, 0 = east, growing toward +y) of the vector (dxe,dye), both signed 16.
;      out rpl:rph.  Clobbers t0..t4.
aim
 .(
 lda #0
 sta t4
 lda dxe
 sta t0
 lda dxeh
 sta t1
 bpl p1
 sec
 lda #0
 sbc t0
 sta t0
 lda #0
 sbc t1
 sta t1
 lda #1
 sta t4
p1
 lda dye
 sta t2
 lda dyeh
 sta t3
 bpl p2
 sec
 lda #0
 sbc t2
 sta t2
 lda #0
 sbc t3
 sta t3
 lda t4
 ora #2
 sta t4
p2
 lda t1
 ora t3
 beq scd
 lsr t1
 ror t0
 lsr t3
 ror t2
 jmp p2
scd
 lda t0
 cmp t2
 bcc ylarger
 ; |dy| <= |dx|:  a = atan(dy/dx)
 ldx t0
 bne nz
 lda #0                   ; both zero
 beq haveA
nz
 lda t2
 jsr div8
 tax
 lda atanq,x
haveA
 sta rpl
 lda #0
 sta rph
 jmp quad
ylarger
 ldx t2
 lda t0
 jsr div8
 tax
 lda atanq,x
 sta rpl
 sec
 lda #0
 sbc rpl
 sta rpl
 lda #1
 sbc #0
 sta rph                   ; 256 - atan
quad
 lda t4
 beq done
 cmp #1
 beq q1
 cmp #3
 beq q3
 ; q2: dx >= 0, dy < 0 : 1024 - a
 sec
 lda #0
 sbc rpl
 sta rpl
 lda #0
 sbc rph
 and #3
 sta rph
 rts
q1
 ; 512 - a
 sec
 lda #0
 sbc rpl
 sta rpl
 lda #2
 sbc rph
 sta rph
 rts
q3
 ; 512 + a
 clc
 lda rpl
 adc #0
 sta rpl
 lda rph
 adc #2
 sta rph
done
 rts
 .)

; ms8: rl:rh = A * X, both signed bytes (result signed 16)
ms8
 .(
 ldy #0
 sty sg
 stx t6
 cmp #0
 bpl p1
 eor #$ff
 clc
 adc #1
 inc sg
p1
 sta t5
 lda t6
 bpl p2
 eor #$ff
 clc
 adc #1
 inc sg
p2
 tax
 lda t5
 jsr mul8
 lda ml
 sta rl
 lda mh
 sta rh
 lda sg
 and #1
 beq done
 sec
 lda #0
 sbc rl
 sta rl
 lda #0
 sbc rh
 sta rh
done
 rts
 .)
