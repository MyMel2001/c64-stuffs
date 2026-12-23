; ===========================================================================
; sprites: projecting entities, choosing the nearest ones, filling the sprite registers
; sprite 0 = weapon, 1..6 = entities, 7 = face
; ===========================================================================
SPX  = SPRSH
SPY  = SPRSH+8
SPP  = SPRSH+16
SPC  = SPRSH+24
SMSB = SPRSH+32
SEN  = SPRSH+33
SXE  = SPRSH+34
SYE  = SPRSH+35
SPRI = SPRSH+36
VIS    = $F100
VISI   = VIS
VISFL  = VIS+48
VISFH  = VIS+96
VISXL  = VIS+144
VISXH  = VIS+192
nvis   = $A1
hhe    = $A2
kk     = $A3
spxl   = $A4
spxh   = $A5
spp    = $A6
spc    = $A7
spexp  = $A8
sppri  = $A9
bestv  = $AA
fcl    = $AB
fch    = $AC
rrl    = $AD
rrh    = $AE
spfr   = $AF
spy    = $B0
sphalf = $B1
spcnt  = $B2

bits
 .byt 1,2,4,8,16,32,64,128

; ---- projection of all entities into camera space ------------------------------------------
spriteframe
 .(
 lda #0
 sta nvis
 sta SMSB
 sta SEN
 sta SXE
 sta SYE
 sta SPRI
 ldx #0
pe
 stx ent
 lda #255
 sta ECOL,x
 lda ET,x
 bne have
 jmp nx
have
 tay
 lda tfam,y
 bne have2
 jmp nx
have2
 ; delta = entity - player
 sec
 lda EXL,x
 sbc pxl
 sta dxe
 lda EXH,x
 sbc pxh
 sta dxeh
 clc
 adc #16
 cmp #32
 bcc c1
 jmp nx
c1
 sec
 lda EYL,x
 sbc pyl
 sta dye
 lda EYH,x
 sbc pyh
 sta dyeh
 clc
 adc #16
 cmp #32
 bcc c2
 jmp nx
c2
 ; scale the deltas to signed bytes: 1/16 tile when both are within 8 tiles, else 1/4 tile
 lda dxeh
 clc
 adc #8
 cmp #16
 bcs farm
 lda dyeh
 clc
 adc #8
 cmp #16
 bcs farm
 lda dxe
 lsr
 lsr
 lsr
 lsr
 sta t0
 lda dxeh
 asl
 asl
 asl
 asl
 ora t0
 sta t0
 lda dye
 lsr
 lsr
 lsr
 lsr
 sta t1
 lda dyeh
 asl
 asl
 asl
 asl
 ora t1
 sta t1
 lda #3
 sta t2
 jmp scaled
farm
 lda dxe
 lsr
 lsr
 lsr
 lsr
 lsr
 lsr
 sta t0
 lda dxeh
 asl
 asl
 ora t0
 sta t0
 lda dye
 lsr
 lsr
 lsr
 lsr
 lsr
 lsr
 sta t1
 lda dyeh
 asl
 asl
 ora t1
 sta t1
 lda #1
 sta t2
scaled
 ; forward distance f = dx cos + dy sin
 lda t0
 ldx camcos
 jsr ms8
 lda rl
 sta fcl
 lda rh
 sta fch
 lda t1
 ldx camsin
 jsr ms8
 clc
 lda fcl
 adc rl
 sta fcl
 lda fch
 adc rh
 sta fch
 bpl fpos
 jmp nx
fpos
 ldx t2
fsh
 lsr fch
 ror fcl
 dex
 bne fsh
 lda fch
 bne fok
 lda fcl
 cmp #$50
 bcs fok
 jmp nx
fok
 lda fch
 cmp #24
 bcc fok2
 jmp nx
fok2
 ; right offset r = dy cos - dx sin
 lda t1
 ldx camcos
 jsr ms8
 lda rl
 sta rrl
 lda rh
 sta rrh
 lda t0
 ldx camsin
 jsr ms8
 sec
 lda rrl
 sbc rl
 sta rrl
 lda rrh
 sbc rh
 sta rrh
 ldx t2
rsh
 lda rrh
 cmp #$80
 ror rrh
 ror rrl
 dex
 bne rsh
 ; scale: K and half height from f
 lda fch
 cmp #8
 bcs far
 lda fcl
 lsr
 lsr
 lsr
 sta t0
 lda fch
 asl
 asl
 asl
 asl
 asl
 ora t0
 tax
 lda rcpnear,x
 sta kk
 lda hhnear,x
 sta hhe
 jmp haveh
far
 lda fcl
 lsr
 lsr
 lsr
 lsr
 lsr
 sta t0
 lda fch
 asl
 asl
 asl
 ora t0
 tax
 lda rcpfar,x
 sta kk
 lda hhfar,x
 sta hhe
haveh
 ; xs = r * K / 256
 lda rrl
 sta sxl
 lda rrh
 sta sxh
 lda kk
 jsr smulu
 lda rh
 beq xpos
 cmp #$ff
 beq xneg
 jmp nx
xpos
 lda rl
 cmp #200
 bcc xok
 jmp nx
xneg
 lda rl
 cmp #56
 bcs xok
 jmp nx
xok
 ; screen centre x = 184 + xs  (9 bit)
 clc
 lda rl
 adc #184
 sta t6
 lda rh
 adc #0
 sta t7
  ; column = 20 + xs/8
 lda rh
 cmp #$80
 lda rl
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc #20
 sta t5
 ldx ent
 ; record
 lda fcl
 sta EFL,x
 lda fch
 sta EFH,x
 lda rrl
 sta ERL,x
 lda rrh
 sta ERH,x
 lda hhe
 sta EHH,x
 ; the entity centre is shootable only when it is on screen
 lda t5
 bmi offs
 cmp #40
 bcs offs
 sta ECOL,x
offs
 ldy nvis
 txa
 sta VISI,y
 lda fcl
 sta VISFL,y
 lda fch
 sta VISFH,y
 lda t6
 sta VISXL,y
 lda t7
 sta VISXH,y
 inc nvis
nx
 ldx ent
 inx
 cpx #NENT
 beq sdone
 jmp pe
sdone
#ifdef PERF
 ldx #7
 jsr pm
#endif
 ; the 6 nearest entities get sprites
 lda #0
 sta nsel
pick
 lda nsel
 cmp #6
 bcc pk1
 jmp wep
pk1
 lda #$ff
 sta bestv
 sta fch
 sta fcl
 ldy #0
scl
 cpy nvis
 beq scd
 lda VISFH,y
 cmp fch
 bcc better
 bne scn
 lda VISFL,y
 cmp fcl
 bcs scn
better
 lda VISFH,y
 sta fch
 lda VISFL,y
 sta fcl
 sty bestv
scn
 iny
 bne scl
scd
 lda bestv
 cmp #$ff
 beq wep
 tay
 lda #$ff                 ; mark as used: both bytes, or it can win the next pick again
 sta VISFH,y
 sta VISFL,y
 sty tmpa
 jsr placeent
 jmp pick
wep
#ifdef PERF
 ldx #8
 jsr pm
#endif
 jsr placeweapon
 jmp placeface
 .)

; placeent: vis index in tmpa
placeent
 .(
 ldy tmpa
 lda VISI,y
 tax
 stx ent
 lda VISXL,y
 sta spxl
 lda VISXH,y
 sta spxh
 ldy ET,x
 lda tflag,y
 sta tmpd
 ; frame (generic 0..5, remapped for the small round monsters)
 lda EFR,x
 cpy #T_WISP
 bne nw
 tay
 lda wispmap,y
 jmp gf
nw
 cpy #T_GLARE
 bne gf
 tay
 lda glaremap,y
gf
 sta spfr
 ; colour
 ldy ET,x
 lda tcol,y
 ldy EST,x
 cpy #3
 bne nc
 lda #1
nc
 sta spc
 ldy ET,x
 lda ttall,y
 bne tall
 jmp small
tall
 ; pointer base = family + frame * 3
 lda spfr
 asl
 clc
 adc spfr
 clc
 adc tfam,y
 sta spp
 lda EHH,x
 sta hhe
 cmp #20
 bcs notS
 ; S: one block, 24 x 21
 lda nsel
 cmp #6
 bcc s1
 rts
s1
 lda #12
 sta sphalf
 lda #0
 sta spexp
 jsr behindcheck
 lda #122-21
 clc
 adc hhe
 sta spy
 jsr putx
 inc nsel
 ldy nsel
 lda spy
 jmp setspr
notS
 lda nsel
 cmp #5
 bcc s2
 rts
s2
 lda hhe
 cmp #42
 bcs bigL
 ; M: two stacked blocks, unexpanded (24 x 42)
 lda #12
 sta sphalf
 lda #0
 sta spexp
 jsr behindcheck
 clc
 lda hhe
 adc #122-42
 sta spy
 inc spp
 jmp two
bigL
 lda #24
 sta sphalf
 lda #1
 sta spexp
 jsr behindcheck
 clc
 lda hhe
 adc #122-84
 sta spy
 inc spp
two
 jsr putx
 inc nsel
 ldy nsel
 lda spy
 jsr setspr
 inc spp
 lda spexp
 bne l2
 clc
 lda spy
 adc #21
 jmp l3
l2
 clc
 lda spy
 adc #42
l3
 sta spy
 inc nsel
 ldy nsel
 lda spy
 jmp setspr
 .)

; putx: spxl/spxh = centre x  ->  left edge (centre - sphalf); sets Y-range clipping by dropping the sprite
putx
 sec
 lda spxl
 sbc sphalf
 sta spxl
 lda spxh
 sbc #0
 sta spxh
 rts

small
 .(
 ; X = entity, Y = type, tmpd = flags
 lda spfr
 clc
 adc tfam,y
 sta spp
 lda nsel
 cmp #6
 bcc ok
 rts
ok
 lda EHH,x
 sta hhe
 ; lift above the floor
 lda #0
 sta t0
 lda tmpd
 and #F_PROJ|F_FX
 beq nolift1
 lda hhe
 lsr
 lsr
 sta t1
 lda hhe
 sec
 sbc t1
 sta t0
 jmp lifted
nolift1
 lda tmpd
 and #F_FLY
 beq lifted
 lda hhe
 lsr
 sta t0
lifted
 ; threshold for the big (expanded) size
 lda tmpd
 and #F_ITEM|F_PROJ|F_FX
 beq th26
 lda #40
 bne havet
th26
 lda #26
havet
 cmp hhe
 beq big
 bcs smallsz
big
 lda #24
 sta sphalf
 lda #1
 sta spexp
 jsr behindcheck
 lda #122
 clc
 adc hhe
 sec
 sbc t0
 sec
 sbc #42
 sta spy
 jmp go
smallsz
 lda #12
 sta sphalf
 lda #0
 sta spexp
 jsr behindcheck
 lda #122
 clc
 adc hhe
 sec
 sbc t0
 sec
 sbc #21
 sta spy
go
 jsr putx
 inc nsel
 ldy nsel
 lda spy
 jmp setspr
 .)

; behindcheck: sppri = 1 when the walls around the entity are nearer than it (sprite goes behind them)
behindcheck
 .(
 ldx ent
 lda ECOL,x
 cmp #40
 bcc have
 ; off screen centre: use the edge column on its side
 lda spxh
 bne right
 lda spxl
 cmp #184
 bcs right
 lda #0
 beq have
right
 lda #39
have
 tay
 lda #0
 sta sppri
 lda ZHH,y
 cmp EHH,x
 beq out
 bcc out
 lda #1
 sta sppri
out
 rts
 .)

; setspr: Y = sprite slot (1..6, already incremented), A = y.  Uses spxl/spxh, spp, spc, spexp, sppri
setspr
 .(
 sta SPY,y
 lda spxl
 sta SPX,y
 lda spp
 sta SPP,y
 lda spc
 sta SPC,y
 lda spxh
 and #1
 beq nm
 lda SMSB
 ora bits,y
 sta SMSB
nm
 lda SEN
 ora bits,y
 sta SEN
 lda spexp
 beq ne
 lda SXE
 ora bits,y
 sta SXE
 lda SYE
 ora bits,y
 sta SYE
ne
 lda sppri
 beq np
 lda SPRI
 ora bits,y
 sta SPRI
np
 rts
 .)

wispmap  .byt 0,1,1,0,2,2
glaremap .byt 0,0,1,2,3,3

; ---- weapon (sprite 0) and face (sprite 7) -------------------------------------------------
placeweapon
 .(
 ldx wsel
 lda wpbase,x
 ldy wflash
 beq nf
 clc
 adc #1
nf
 sta spp
 lda wpcol,x
 sta spc
 lda #<160
 sta spxl
 lda #0
 sta spxh
 lda #1
 sta spexp
 lda #0
 sta sppri
 ; walking bob
 lda #152
 sta spy
 lda keys
 and #KB_FWD|KB_BACK|KB_SL|KB_SR
 beq nobob
 lda frames
 lsr
 lsr
 lsr
 and #3
 tay
 lda bobtab,y
 clc
 adc spy
 sta spy
nobob
 ldy #0
 lda spy
 jmp setspr
 .)
bobtab .byt 0,2,4,2
wpbase .byt SPB_W_KNUCKLES, SPB_W_SIDEARM, SPB_W_PUMP, SPB_W_RATTLER, SPB_W_LOBBER, SPB_W_ARC
wpcol  .byt 10,12,8,15,5,14

placeface
 .(
 lda phealth
 bne alive
 lda #5
 jmp gotf
alive
 lda grin
 beq nogrin
 lda #6
 jmp gotf
nogrin
 lda #0
 ldx phealth
 cpx #80
 bcs gotf
 lda #1
 cpx #60
 bcs gotf
 lda #2
 cpx #40
 bcs gotf
 lda #3
 cpx #20
 bcs gotf
 lda #4
gotf
 clc
 adc #SPB_FACE
 sta spp
 lda #10
 sta spc
 lda #172
 sta spxl
 lda #0
 sta spxh
 sta spexp
 sta sppri
 ldy #7
 lda #206
 jmp setspr
 .)

; spriteapply: copy the shadow registers into the VIC (done while the beam is below the view)
spriteapply
 .(
 ldx #0
 ldy #0
sl
 lda SPX,x
 sta $d000,y
 lda SPY,x
 sta $d001,y
 lda SPP,x
 sta SPRPTR,x
 lda SPC,x
 sta SPRCOL0,x
 iny
 iny
 inx
 cpx #8
 bne sl
 lda SMSB
 sta SPRMSB
 lda SXE
 sta SPRXEX
 lda SYE
 sta SPRYEX
 lda SPRI
 sta SPRPRI
 lda SEN
 sta SPREN
 rts
 .)
