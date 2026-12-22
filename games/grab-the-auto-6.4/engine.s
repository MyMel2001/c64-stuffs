
.setcpu "6502"
XT=$0380
YT=$0388
TY=$0390
DR=$0398
ORI=$03A0
FRM=$03A8
HX=$03A9
HY=$03AA
HR=$03AB
SNF=$03AC
BUF=$03AD
RMF=$03AE
SHF=$03AF
RND=$03B0
EVF=$03B7
THF=$03B1
HD=$03B2
HN=$03B3
PEW=$03B4
PEH=$03B5
LIM=$03B6
t0=$F7
t1=$F8
t2=$F9
t3=$FA
t4=$FB
t5=$FC
ptr=$FD
t6=$02

.segment "CODE"
.export UPD
.export RAY
.export BLIT
.export GRAB
UPD:
  inc FRM
  lda #0
  sta SNF
  sta BUF
  sta RMF
  sta SHF
  sta THF
  ldx #0
  jsr getext
  lda t0
  sta PEW
  lda t1
  sta PEH
  ldx #1
ov:
  lda TY,x
  cmp #1
  bne ovn
  jsr overlap
  bcc ovn
  stx THF
ovn:
  inx
  cpx #7
  bne ov
  ldx #1
ent:
  lda TY,x
  beq entn
  cmp #1
  beq tr
  jsr cop
  jmp entn
tr:
  jsr traffic
entn:
  inx
  cpx #7
  bne ent
  jsr sprites
  lda THF
  beq e1
  lda #1
  jmp e2
e1:
  lda #0
e2:
  sta t0
  lda FRM
  and #3
  bne e3
  lda t0
  ora #2
  sta t0
e3:
  lda $028D
  and #1
  beq e4
  lda t0
  ora #4
  sta t0
e4:
  lda t0
  sta EVF
  rts

getext:
  lda #0
  sta t0
  sta t1
  lda TY,x
  beq gxd
  cmp #2
  beq gxd
  lda ORI,x
  bne gxv
  inc t0
  rts
gxv:
  inc t1
gxd:
  rts

overlap:
  jsr getext
  lda XT,x
  clc
  adc t0
  cmp XT
  bcc ovno
  lda XT
  clc
  adc PEW
  cmp XT,x
  bcc ovno
  lda YT,x
  clc
  adc t1
  cmp YT
  bcc ovno
  lda YT
  clc
  adc PEH
  cmp YT,x
  bcc ovno
  sec
  rts
ovno:
  clc
  rts

rnd:
  lda RND
  asl a
  bcc rn1
  eor #$1D
rn1:
  sta RND
  rts

cop:
  lda #8
  sta LIM
  sec
  lda XT
  sbc XT,x
  bcs dxp
  eor #$FF
  clc
  adc #1
  ldy #2
  jmp dxs
dxp:
  ldy #3
dxs:
  sta t0
  sty t2
  sec
  lda YT
  sbc YT,x
  bcs dyp
  eor #$FF
  clc
  adc #1
  ldy #0
  jmp dys
dyp:
  ldy #1
dys:
  sta t1
  sty t3
  lda t0
  clc
  adc t1
  sta t4
  cmp #16
  bcs nosn
  lda #1
  sta SNF
nosn:
  lda t4
  cmp #8
  bcs nosh
  lda #1
  sta SHF
nosh:
  lda TY,x
  cmp #2
  bne carfl
  lda t4
  cmp #2
  bcs nobu
  lda #1
  sta BUF
  rts             ; beside the player: stop, do not walk onto them
nobu:
  lda FRM
  and #1
  bne cpdone
  jmp chase
carfl:
  lda t4
  cmp #3
  bcs chase
  lda #1
  sta RMF
chase:
  lda t1
  cmp t0
  bcc xprim
  lda t3
  sta t4
  lda t2
  sta t5
  jmp cgo
xprim:
  lda t2
  sta t4
  lda t3
  sta t5
cgo:
  lda t4
  jsr trymove
  bcs cpdone
  lda t5
  jsr trymove
  bcs cpdone
  jsr rnd
  and #3
  jsr trymove
cpdone:
  rts

traffic:
  lda #3
  sta LIM
  txa
  clc
  adc FRM
  and #1
  bne tdone
  lda DR,x
  jsr trymove
  bcs tmoved
  jsr rnd
  and #3
  sta DR,x
  rts
tmoved:
  jsr rnd
  and #15
  bne tdone
  jsr rnd
  and #3
  sta DR,x
tdone:
  rts

trymove:
  sta t6
  tay
  lda XT,x
  clc
  adc DXT,y
  sta t0
  lda YT,x
  clc
  adc DYT,y
  sta t1
  lda #0
  sta t2
  sta t3
  lda TY,x
  cmp #2
  beq chk
  lda t6
  cmp #2
  bcs hz
  inc t3
  jmp chk
hz:
  inc t2
chk:
  lda t0
  cmp #36
  bcs fail
  lda t1
  cmp #24
  bcs fail
  lda t0
  clc
  adc t2
  cmp #36
  bcs fail
  lda t1
  clc
  adc t3
  cmp #24
  bcs fail
  ldy t1
  lda ROWLO,y
  sta ptr
  lda ROWHI,y
  sta ptr+1
  ldy t0
  lda (ptr),y
  cmp LIM
  bcs fail
  lda t1
  clc
  adc t3
  tay
  lda ROWLO,y
  sta ptr
  lda ROWHI,y
  sta ptr+1
  lda t0
  clc
  adc t2
  tay
  lda (ptr),y
  cmp LIM
  bcs fail
  lda t0
  sta XT,x
  lda t1
  sta YT,x
  lda TY,x
  cmp #2
  beq tmok
  lda t3
  sta ORI,x
  clc
  adc #1
  sta $C7F8,x
tmok:
  sec
  rts
fail:
  clc
  rts

sprites:
  lda #0
  sta t5
  ldx #0
sp:
  lda XT,x
  sta t0
  lda #0
  sta t1
  asl t0
  rol t1
  asl t0
  rol t1
  asl t0
  rol t1
  clc
  lda t0
  adc #24
  sta t0
  lda t1
  adc #0
  sta t1
  txa
  asl a
  tay
  lda t0
  sta $D000,y
  lda YT,x
  asl a
  asl a
  asl a
  clc
  adc #50
  sta $D001,y
  lsr t1
  ror t5
  inx
  cpx #7
  bne sp
  lda t5
  lsr a
  sta t5
  lda $D010
  and #$80
  ora t5
  sta $D010
  rts

; copy a 12x12 block of tiles and colours between the screen and the cache
; BTY = block type, BCOL = column, BROW = 0 or 12
BTY=$03B8
BCOL=$03B9
BROW=$03BA
CACHE=$8800
GRAB:
  lda #1
  bne blk
BLIT:
  lda #0
blk:
  sta t6
  ldx BTY
  lda #<CACHE
  sta ptr
  lda #>CACHE
  sta ptr+1
bsrc:
  dex
  bmi bdst
  clc
  lda ptr
  adc #<288
  sta ptr
  lda ptr+1
  adc #>288
  sta ptr+1
  jmp bsrc
bdst:
  clc
  lda ptr
  adc #144
  sta t4
  lda ptr+1
  adc #0
  sta t5
  ldx BROW
  lda ROWLO,x
  clc
  adc BCOL
  sta t0
  sta t2
  lda ROWHI,x
  adc #0
  sta t1
  clc
  adc #$14
  sta t3
  ldx #12
brow:
  ldy #11
bcell:
  lda t6
  bne bgr
  lda (ptr),y
  sta (t0),y
  lda (t4),y
  sta (t2),y
  jmp bnx
bgr:
  lda (t0),y
  sta (ptr),y
  lda (t2),y
  sta (t4),y
bnx:
  dey
  bpl bcell
  clc
  lda ptr
  adc #12
  sta ptr
  bcc b1
  inc ptr+1
b1:
  clc
  lda t4
  adc #12
  sta t4
  bcc b2
  inc t5
b2:
  clc
  lda t0
  adc #40
  sta t0
  sta t2
  bcc b3
  inc t1
  inc t3
b3:
  dex
  bne brow
  rts

RAY:
  lda #0
  sta HR
  lda HN
  sta t4
  ldx #1
  jmp rx          ; anyone standing on the firing square is hit first
rl:
  lda t4
  beq rdone
  dec t4
  ldy HD
  lda HX
  clc
  adc DXT,y
  sta HX
  lda HY
  clc
  adc DYT,y
  sta HY
  lda HX
  cmp #36
  bcs rdone
  lda HY
  cmp #24
  bcs rdone
  ldx #1
rx:
  lda TY,x
  beq rxn
  jsr getext
  lda HX
  sec
  sbc XT,x
  bcc rxn
  cmp t0
  beq rxo1
  bcs rxn
rxo1:
  lda HY
  sec
  sbc YT,x
  bcc rxn
  cmp t1
  beq rxo2
  bcs rxn
rxo2:
  stx HR
  rts
rxn:
  inx
  cpx #7
  bne rx
  ldy HY
  lda ROWLO,y
  sta ptr
  lda ROWHI,y
  sta ptr+1
  ldy HX
  lda (ptr),y
  cmp #8
  bcc rl
rdone:
  rts

DXT: .byte 0,0,$FF,1
DYT: .byte $FF,1,0,0
ROWLO: .byte $00,$28,$50,$78,$A0,$C8,$F0,$18,$40,$68,$90,$B8,$E0,$08,$30,$58,$80,$A8,$D0,$F8,$20,$48,$70,$98
ROWHI: .byte $C4,$C4,$C4,$C4,$C4,$C4,$C4,$C5,$C5,$C5,$C5,$C5,$C5,$C6,$C6,$C6,$C6,$C6,$C6,$C6,$C7,$C7,$C7,$C7
