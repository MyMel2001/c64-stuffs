; ===========================================================================
; sound (placeholder until the SID driver is written)
; ===========================================================================
SFX_DOOR   = 1
SFX_OUCH   = 2
SFX_BOOM   = 3
SFX_DIE    = 4
SFX_SIGHT  = 5
SFX_PICK   = 6
SFX_SHOT   = 7
SFX_SHOTGUN = 8
SFX_FIRE   = 9
SFX_CLAW   = 10
SFX_PINCH  = 11
SFX_SPAWN  = 12
sfxtmp .byt 0
sfxctl .byt 0
sfxdur .byt 0
sfxfh  .byt 0
sfxsw  .byt 0
mtic   .byt 0
mstep  .byt 0
musicon .byt 1

sndinit
 .(
 ldx #24
c
 lda #0
 sta $d400,x
 dex
 bpl c
 lda #15
 sta $d418
 ; voice 1: bass, pulse
 lda #0
 sta $d402
 lda #8
 sta $d403
 lda #$09
 sta $d405
 lda #$60
 sta $d406
 ; voice 2: lead, saw
 lda #$0a
 sta $d40c
 lda #$a9
 sta $d40d
 ; voice 3: sound effects, pulse width
 lda #0
 sta $d410
 lda #8
 sta $d411
 lda #0
 sta mtic
 sta mstep
 sta sfxdur
 rts
 .)

; sfx: A = effect number (1..12); preserves registers
sfx
 .(
 sta sfxtmp
 txa
 pha
 tya
 pha
 lda sfxtmp
 beq out
 sec
 sbc #1
 sta sfxtmp
 asl
 clc
 adc sfxtmp
 asl                     ; (id-1) * 6
 tax
 lda #0
 sta $d412
 lda sfxtab,x
 sta sfxctl
 lda sfxtab+1,x
 sta $d413
 lda sfxtab+2,x
 sta $d414
 lda sfxtab+3,x
 sta sfxfh
 sta $d40f
 lda #0
 sta $d40e
 lda sfxtab+4,x
 sta sfxsw
 lda sfxtab+5,x
 sta sfxdur
 lda sfxctl
 sta $d412
out
 pla
 tay
 pla
 tax
 lda sfxtmp
 rts
 .)

sndtick
 .(
 lda sfxdur
 beq nosfx
 dec sfxdur
 clc
 lda sfxfh
 adc sfxsw
 sta sfxfh
 sta $d40f
 lda sfxdur
 bne nosfx
 lda sfxctl
 and #$fe
 sta $d412
nosfx
 lda musicon
 beq done
 inc mtic
 lda mtic
 cmp #4
 bcc done
 lda #0
 sta mtic
 ldx mstep
 lda bassd,x
 beq nb
 tay
 lda ntlo,y
 sta $d400
 lda nthi,y
 sta $d401
 lda #$40
 sta $d404
 lda #$41
 sta $d404
nb
 lda leadd,x
 beq nl
 tay
 lda ntlo,y
 sta $d407
 lda nthi,y
 sta $d408
 lda #$20
 sta $d40b
 lda #$21
 sta $d40b
nl
 inx
 cpx #64
 bne ms
 ldx #0
ms
 stx mstep
done
 rts
 .)

sfxtab
 .byt 33,8,168,12,0,12
 .byt 65,9,136,28,255,10
 .byt 129,10,169,20,255,26
 .byt 129,10,168,36,255,22
 .byt 33,8,136,32,2,8
 .byt 17,8,136,48,4,6
 .byt 129,8,132,48,253,7
 .byt 129,10,150,28,255,14
 .byt 33,9,136,44,254,8
 .byt 65,8,136,68,253,8
 .byt 65,9,153,80,252,12
 .byt 17,9,137,8,3,14
bassd
 .byt 28,28,40,28,28,40,28,28,28,28,40,28,28,40,28,28
 .byt 28,28,40,28,28,40,28,28,28,28,40,28,28,40,31,30
 .byt 24,24,36,24,24,36,24,24,26,26,38,26,26,38,29,28
 .byt 28,28,40,28,28,40,28,28,28,28,40,28,28,40,31,30
leadd
 .byt 52,0,0,0,55,0,0,0,59,0,0,0,55,0,0,0
 .byt 52,0,0,0,55,0,0,0,62,0,0,0,59,0,0,0
 .byt 48,0,0,0,52,0,0,0,55,0,0,0,52,0,0,0
 .byt 52,0,0,0,55,0,0,0,59,0,0,0,57,0,0,0
