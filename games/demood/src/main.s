; ===========================================================================
; DEMOOD - system setup, interrupt, input, player, doors, level loader, main loop
; ===========================================================================

start
 .(
 sei
 cld
 ldx #$ff
 txs
 ; BASIC leaves junk in zero page: clear every game variable ($02-$C7) before using any
 lda #0
 ldx #$c6
zc
 sta $02,x
 dex
 bpl zc
 ldx #$ff
 lda #$7f
 sta CIA1ICR
 sta CIA2ICR
 lda CIA1ICR
 lda CIA2ICR
 lda #$33              ; character ROM visible at $d000
 sta $01
 ldx #0
cf
 lda $d000,x
 sta CHARSET,x
 lda $d100,x
 sta CHARSET+256,x
 inx
 bne cf
 lda #$35              ; I/O on, no BASIC or KERNAL ROM
 sta $01
 ; interrupt vectors live in RAM now
 lda #<nmi
 sta $fffa
 lda #>nmi
 sta $fffb
 lda #<irq
 sta $fffe
 lda #>irq
 sta $ffff
 lda CIA2PA
 and #$fc
 ora #$02              ; VIC bank 1: $4000-$7fff
 sta CIA2PA
 lda #$20              ; screen $4800, characters $4000
 sta VMEM
 lda #$1b
 sta VCTL1
 lda #$18              ; multicolour on, 40 columns
 sta VCTL2
 lda #0
 sta BORDER
 sta BGCOL0
 sta SPREN
 lda #$ff
 sta SPRMC
 lda #SHARED_A
 sta SPRMC0
 lda #SHARED_B
 sta SPRMC1
 ; PAL or NTSC?
w0
 lda RASTER
w1
 cmp RASTER
 beq w1
 bmi w0
 cmp #$20
 bcc ntsc
 lda #1
 sta palflag
 lda #4
 sta ticfr
 lda #14
 sta movspd
 lda #7
 sta rotspd
 jmp pdone
ntsc
 lda #0
 sta palflag
 lda #5
 sta ticfr
 lda #12
 sta movspd
 lda #6
 sta rotspd
pdone
 lda #$a7
 sta seed
 lda #<tsdata
 sta tsp
 lda #>tsdata
 sta tsp+1
 ; raster interrupt at line 251
 lda #251
 sta RASTER
 lda VCTL1
 and #$7f
 sta VCTL1
 lda #1
 sta VIRQEN
 lda #1
 sta VIRQ
 jsr sndinit
#ifdef PERF
 jsr perfinit
#endif
 cli
 jmp main
 .)

nmi
 rti

irq
 pha
 txa
 pha
 tya
 pha
 lda #1
 sta VIRQ
 inc frames
 jsr sndtick
 pla
 tay
 pla
 tax
 pla
 rti

; ---- wait for the raster beam to be past the view ----------------------------
waitbeam
 .(
w
 lda VCTL1
 bmi ok
 lda RASTER
 cmp #195
 bcc w
ok
 rts
 .)

vwait
 .(
 lda frames
w1
 cmp frames
 beq w1
 rts
 .)

; present: copy the staging buffers to screen and colour RAM
present
 .(
 ldx #0
pl
 lda SCRS,x
 sta SCREEN,x
 lda SCRS+256,x
 sta SCREEN+256,x
 lda COLS,x
 sta COLRAM,x
 lda COLS+256,x
 sta COLRAM+256,x
 inx
 bne pl
 ldx #0
pl2
 lda SCRS+512,x
 sta SCREEN+512,x
 lda COLS+512,x
 sta COLRAM+512,x
 inx
 cpx #208
 bne pl2
 rts
 .)

; ===========================================================================
; input
; ===========================================================================
kcols = $8D                ; 6 bytes of raw key columns ($8D..$92)
ksel = $93                 ; weapon number pressed (1..6) or 0
kmisc = $94                ; bit0 pause key, bit1 stop key

scan
 .(
 lda testmode
 beq real
 ; scripted input: (count, keys, weapon) triples; count 0 ends the script
 lda tsn
 bne have
 ldy #0
 lda (tsp),y
 bne newrun
 lda #0
 sta testmode
 jmp testend
newrun
 sta tsn
 iny
 lda (tsp),y
 sta tsk
 iny
 lda (tsp),y
 sta tsw
 clc
 lda tsp
 adc #3
 sta tsp
 bcc have
 inc tsp+1
have
 dec tsn
 lda tsk
 sta keys
 lda tsw
 sta ksel
 jmp edges
real
 lda #$fe
 sta CIA1PA
 lda CIA1PB
 eor #$ff
 sta kcols
 lda #$fd
 sta CIA1PA
 lda CIA1PB
 eor #$ff
 sta kcols+1
 lda #$fb
 sta CIA1PA
 lda CIA1PB
 eor #$ff
 sta kcols+2
 lda #$df
 sta CIA1PA
 lda CIA1PB
 eor #$ff
 sta kcols+3
 lda #$7f
 sta CIA1PA
 lda CIA1PB
 eor #$ff
 sta kcols+4
 lda #$ff
 sta CIA1PA
 lda CIA1PA
 eor #$ff
 and #$1f
 sta kcols+5
 lda #0
 sta keys
 ldx #0
kl
 ldy ktab,x
 lda kcols,y
 and ktab+1,x
 beq kn
 lda keys
 ora ktab+2,x
 sta keys
kn
 inx
 inx
 inx
 cpx #ktabend-ktab
 bne kl
 ; cursor keys: right = turn right, shifted = turn left; down = back, shifted = forward
 lda kcols
 and #$04
 beq c1
 lda kcols+1
 bmi cl
 lda keys
 ora #KB_TR
 sta keys
 jmp c1
cl
 lda keys
 ora #KB_TL
 sta keys
c1
 lda kcols
 and #$80
 beq c2
 lda kcols+1
 bmi cu
 lda keys
 ora #KB_BACK
 sta keys
 jmp c2
cu
 lda keys
 ora #KB_FWD
 sta keys
c2
 ldx #0
 stx ksel
sl
 ldy wtab,x
 lda kcols,y
 and wtab+1,x
 beq sn
 lda wtab+2,x
 sta ksel
sn
 inx
 inx
 inx
 cpx #wtabend-wtab
 bne sl
 lda #0
 sta kmisc
 lda kcols+3
 and #$02
 beq m1
 inc kmisc
m1
 lda kcols+4
 bpl m2
 lda kmisc
 ora #2
 sta kmisc
m2
edges
 lda kold
 eor #$ff
 and keys
 sta kedge
 lda keys
 sta kold
 rts
 .)

; (column index, mask, action)
ktab
 .byt 1,$02,KB_FWD
 .byt 5,$01,KB_FWD
 .byt 1,$20,KB_BACK
 .byt 5,$02,KB_BACK
 .byt 1,$04,KB_TL
 .byt 5,$04,KB_TL
 .byt 2,$04,KB_TR
 .byt 5,$08,KB_TR
 .byt 4,$40,KB_SL
 .byt 1,$40,KB_SR
 .byt 4,$10,KB_FIRE
 .byt 4,$04,KB_FIRE
 .byt 4,$20,KB_FIRE
 .byt 5,$10,KB_FIRE
 .byt 1,$10,KB_USE
 .byt 0,$02,KB_USE
 .byt 2,$80,KB_USE
ktabend
wtab
 .byt 4,$01,1
 .byt 4,$08,2
 .byt 1,$01,3
 .byt 1,$08,4
 .byt 2,$01,5
 .byt 2,$08,6
wtabend

tsn .byt 0
tsk .byt 0
tsw .byt 0

; ===========================================================================
; map helpers
; ===========================================================================

; solidt: A = tile x, X = tile y.  C = 1 when the tile blocks movement.
solidt
 .(
 cmp #32
 bcs yes
 cpx #32
 bcs yes
 tay
 lda rowlo,x
 sta cp
 lda rowhi,x
 sta cp+1
 lda (cp),y
 beq free
 cmp #$20
 bcc yes
 and #$1f
 tax
 lda DOPEN,x
 cmp #$a0
 bcc yes
free
 clc
 rts
yes
 sec
 rts
 .)

; cellat: A = tile x, X = tile y  ->  A = map cell (walls outside the map)
cellat
 .(
 cmp #32
 bcs out
 cpx #32
 bcs out
 tay
 lda rowlo,x
 sta cp
 lda rowhi,x
 sta cp+1
 lda (cp),y
 rts
out
 lda #1
 rts
 .)

BRAD = $48                  ; collision radius (0.28 tile)

; boxfree: the box of radius BRAD around (ex:exh, ey:eyh).  C = 1 when blocked by the map.
boxfree
 .(
 sec
 lda ex
 sbc #BRAD
 lda exh
 sbc #0
 sta t0
 clc
 lda ex
 adc #BRAD
 lda exh
 adc #0
 sta t1
 sec
 lda ey
 sbc #BRAD
 lda eyh
 sbc #0
 sta t2
 clc
 lda ey
 adc #BRAD
 lda eyh
 adc #0
 sta t3
 lda t0
 ldx t2
 jsr solidt
 bcs bl
 lda t1
 ldx t2
 jsr solidt
 bcs bl
 lda t0
 ldx t3
 jsr solidt
 bcs bl
 lda t1
 ldx t3
 jsr solidt
 bcs bl
 clc
 rts
bl
 sec
 rts
 .)

; ===========================================================================
; the player
; ===========================================================================

; camtrig: camsin / camcos from the view angle
camtrig
 .(
 clc
 lda #<sintab
 adc angl
 sta sp
 lda #>sintab
 adc angh
 sta sp+1
 ldy #0
 lda (sp),y
 sta camsin
 inc sp+1
 lda (sp),y
 sta camcos
 rts
 .)

; neg8: A = -A
neg8
 eor #$ff
 clc
 adc #1
 rts

addmx
 clc
 lda mvxl
 adc rl
 sta mvxl
 lda mvxh
 adc rh
 sta mvxh
 rts
addmy
 clc
 lda mvyl
 adc rl
 sta mvyl
 lda mvyh
 adc rh
 sta mvyh
 rts

pupdate
 .(
 lda dtf
 ldx rotspd
 jsr mul8
 lda ml
 sta tq
 lda keys
 and #KB_TL
 beq nl
 sec
 lda angl
 sbc tq
 sta angl
 lda angh
 sbc #0
 and #3
 sta angh
nl
 lda keys
 and #KB_TR
 beq nr
 clc
 lda angl
 adc tq
 sta angl
 lda angh
 adc #0
 and #3
 sta angh
nr
 jsr camtrig
 lda #0
 sta mvxl
 sta mvxh
 sta mvyl
 sta mvyh
 lda dtf
 ldx movspd
 jsr mul8
 lda ml
 sta tp
 ; forward / back
 lda keys
 and #KB_FWD
 beq nf
 lda camcos
 jsr sd87
 jsr addmx
 lda camsin
 jsr sd87
 jsr addmy
nf
 lda keys
 and #KB_BACK
 beq nb
 lda camcos
 jsr neg8
 jsr sd87
 jsr addmx
 lda camsin
 jsr neg8
 jsr sd87
 jsr addmy
nb
 ; strafe: right vector is (-sin, cos)
 lda keys
 and #KB_SR
 beq nsr
 lda camsin
 jsr neg8
 jsr sd87
 jsr addmx
 lda camcos
 jsr sd87
 jsr addmy
nsr
 lda keys
 and #KB_SL
 beq nsl
 lda camsin
 jsr sd87
 jsr addmx
 lda camcos
 jsr neg8
 jsr sd87
 jsr addmy
nsl
 ; move along x, then along y (so the player slides along walls)
 clc
 lda pxl
 adc mvxl
 sta ex
 lda pxh
 adc mvxh
 sta exh
 lda pyl
 sta ey
 lda pyh
 sta eyh
 jsr boxfree
 bcs noxm
 jsr pentblock
 bcs noxm
 lda ex
 sta pxl
 lda exh
 sta pxh
noxm
 lda pxl
 sta ex
 lda pxh
 sta exh
 clc
 lda pyl
 adc mvyl
 sta ey
 lda pyh
 adc mvyh
 sta eyh
 jsr boxfree
 bcs noym
 jsr pentblock
 bcs noym
 lda ey
 sta pyl
 lda eyh
 sta pyh
noym
 jsr setmp0
 jsr puse
 jsr pfire
 rts
 .)

; puse: bump into doors / use switches
puse
 .(
 lda keys
 and #KB_USE
 beq bump
 lda #$e8                 ; reach 0.9 tile
 jmp probe
bump
 lda keys
 and #KB_FWD
 beq none
 lda #$8c                 ; reach 0.55 tile
probe
 sta tp
 lda camcos
 jsr sd87
 clc
 lda pxl
 adc rl
 lda pxh
 adc rh
 sta tmpa
 lda camsin
 jsr sd87
 clc
 lda pyl
 adc rl
 lda pyh
 adc rh
 tax
 lda tmpa
 jsr cellat
 cmp #13
 beq sw
 cmp #$20
 bcc none
 and #$1f
 tax
 jmp opendoor
sw
 lda #1
 sta exitf
none
 rts
 .)

; opendoor: X = door index.  Checks keys / type.
opendoor
 .(
 lda DSTATE,x
 beq closed
 cmp #3
 beq closed
 rts
closed
 lda DTYPE,x
 beq open
 cmp #4
 beq secret
 cmp #5
 beq nope
 ; keyed door: type 1..3 needs key bit (type-1)
 tay
 lda pkeys
 and keybit-1,y
 bne open
 lda #<msgkey
 ldy #>msgkey
 jsr setmsg
 rts
secret
 lda keys
 and #KB_USE
 beq nope
 inc nsecfound
 lda #<msgsecret
 ldy #>msgsecret
 jsr setmsg
open
 lda #1
 sta DSTATE,x
 lda #SFX_DOOR
 jsr sfx
nope
 rts
 .)
keybit
 .byt 1,2,4

; doortic: one logic tic for every door
doortic
 .(
 ldx #0
nx
 cpx ndoors
 bcc go
 rts
go
 lda DSTATE,x
 bne go2
 jmp next
go2
 cmp #1
 beq opening
 cmp #2
 beq waiting
 cmp #3
 beq closing
 jmp next
opening
 clc
 lda DOPEN,x
 adc #28
 bcc setop
 lda #255
 pha
 lda #2
 sta DSTATE,x
 lda #75
 sta DTIMER,x
 lda DTYPE,x
 cmp #4
 bne nosec
 lda #4
 sta DSTATE,x
nosec
 pla
setop
 sta DOPEN,x
 jmp next
waiting
 dec DTIMER,x
 bne next
 ; something standing in the doorway keeps it open
 lda DXP,x
 sta t0
 lda DYP,x
 sta t1
 lda pxh
 cmp t0
 bne chk
 lda pyh
 cmp t1
 beq keep
chk
 stx t2
 jsr doorbusy
 ldx t2
 bcs keep
 lda #3
 sta DSTATE,x
 lda #SFX_DOOR
 jsr sfx
 jmp next
keep
 lda #8
 sta DTIMER,x
 jmp next
closing
 sec
 lda DOPEN,x
 sbc #28
 bcs setcl
 lda #0
 sta DSTATE,x
 lda #0
setcl
 sta DOPEN,x
next
 inx
 jmp nx
done
 rts
 .)

; ===========================================================================
; level loader
; ===========================================================================
getb
 .(
 ldy #0
 lda (lp),y
 inc lp
 bne ok
 inc lp+1
ok
 rts
 .)

loadlevel
 .(
 ; clear entities, doors
 ldx #0
 lda #0
ce
 sta ENTB,x
 sta ENTB+256,x
 sta ENTB+512,x
 inx
 bne ce
 ldx #0
cd
 lda #0
 sta DOPEN,x
 sta DSTATE,x
 sta DTIMER,x
 inx
 cpx #32
 bne cd
 lda #0
 sta nmon
 sta nkill
 sta nkillh
 sta nitems
 sta pitems
 sta nsec
 sta nsecfound
 sta gtime
 sta gtimeh
 sta nsel
 ldx lvl
 lda lvltab_lo,x
 sta lp
 lda lvltab_hi,x
 sta lp+1
 jsr getb
 sta lvceil
 jsr getb
 sta lvfloor
 jsr getb
 sta lvdark
 jsr getb                  ; start x (half tiles)
 sta tmpa
 jsr getb
 sta tmpb
 jsr getb
 sta tmpc                  ; start angle (quarter turns)
 jsr getb
 sta trigt
 jsr getb
 sta lvparl
 jsr getb
 sta lvparh
 ; player position = half tiles * 128
 lda tmpa
 lsr
 sta pxh
 lda #0
 ror
 sta pxl
 lda tmpb
 lsr
 sta pyh
 lda #0
 ror
 sta pyl
 lda #0
 sta angl
 lda tmpc
 sta angh
 ; doors
 jsr getb
 sta ndoors
 ldx #0
dl
 cpx ndoors
 bcs dd
 jsr getb
 sta DXP,x
 jsr getb
 sta DYP,x
 jsr getb
 sta DKIND,x
 jsr getb
 sta DTYPE,x
 cmp #4
 bne dl2
 inc nsec
dl2
 inx
 jmp dl
dd
 ; things
 jsr getb
 sta tmpd                  ; count
thl
 lda tmpd
 beq thd
 dec tmpd
 jsr getb
 sta tmpa
 jsr getb
 sta tmpb
 jsr getb
 sta tmpc                  ; type
 jsr getb                  ; tier
 cmp skill
 beq tok
 bcs thl                    ; tier > skill: skip
tok
 ; position
 lda tmpa
 lsr
 sta exh
 lda #0
 ror
 sta ex
 lda tmpb
 lsr
 sta eyh
 lda #0
 ror
 sta ey
 lda tmpc
 jsr spawn
 bcs thl
 ; counters
 lda tmpc
 tay
 lda tflag,y
 and #F_MON
 beq notm
 cpy #T_ICON
 beq notm
 inc nmon
notm
 lda tflag,y
 and #F_ITEM
 beq thl
 inc nitems
 jmp thl
thd
 ; map: run length decoded
 lda #<MAP
 sta mp
 lda #>MAP
 sta mp+1
rlp
 jsr getb
 cmp #$80
 bcs rls                   ; $80|value = one cell
 sta t0
 jsr getb
 jmp rlr
rls
 and #$7f
 ldx #1
 stx t0
rlr
 ldy #0
rlp2
 sta (mp),y
 iny
 dec t0
 bne rlp2
 tya
 clc
 adc mp
 sta mp
 bcc rlp3
 inc mp+1
rlp3
 lda mp+1
 cmp #>MAPEND
 bne rlp
 ; colours
 lda lvceil
 sta BGCOL0
 lda lvfloor
 sta BGCOL1
 lda lvdark
 sta BGCOL2
 rts
 .)

; ===========================================================================
; the game loop
; ===========================================================================
render
 .(
 jsr setmp0
 lda #0
 sta col
rnl
 jsr castcol
 lda fastmode
 beq nof
 jsr dupcol
 inc col
nof
 inc col
 lda col
 cmp #40
 bne rnl
 rts
 .)


framedt
 .(
 lda frames
 sec
 sbc lastfr
 pha
 clc
 adc tfr
 sta tfr
 bcc tf1
 inc tfr+1
tf1
 pla
 bne nz
 lda #1
nz
 cmp #9
 bcc ok
 lda #8
ok
 sta dtf
 lda frames
 sta lastfr
 rts
 .)

playlevel
 .(
 lda #0
 sta exitf
 sta tacc
 lda frames
 sta lastfr
 jsr camtrig
loop
 jsr scan
 jsr pausecheck
 jsr framedt
#ifdef PERF
 ldx #0
 jsr pm
#endif
 jsr pupdate
#ifdef PERF
 ldx #1
 jsr pm
#endif
 jsr gamelogic
#ifdef PERF
 ldx #2
 jsr pm
#endif
 jsr render
#ifdef PERF
 ldx #3
 jsr pm
#endif
 jsr spriteframe
#ifdef PERF
 ldx #4
 jsr pm
#endif
 jsr waitbeam
 jsr spriteapply
 jsr present
#ifdef PERF
 ldx #5
 jsr pm
#endif
 jsr hudframe
#ifdef PERF
 ldx #6
 jsr pm
#endif
testhook_play
 lda exitf
 beq loop
 rts
 .)

; pause (P) and quit (RUN/STOP)
pausecheck
 .(
 lda testmode
 bne out
 lda kcols+4
 and #$80
 beq nostop
 lda #3
 sta exitf
nostop
 lda kcols+2
 and #$20
 cmp fastold
 sta fastold
 beq nof2
 and #$20
 beq nof2
 lda fastmode
 eor #1
 sta fastmode
 lda #<msgfast
 ldy #>msgfast
 jsr setmsg
nof2
 lda kcols+3
 and #$02
 beq out
 lda #<msgpaused
 ldy #>msgpaused
 jsr setmsg
 jsr hudframe
rel
 jsr vwait
 jsr scan
 lda kcols+3
 and #$02
 bne rel
prs
 jsr vwait
 jsr scan
 lda kcols+4
 and #$80
 beq nq
 lda #3
 sta exitf
 jmp resume
nq
 lda kcols+3
 and #$02
 beq prs
rel2
 jsr vwait
 jsr scan
 lda kcols+3
 and #$02
 bne rel2
resume
 lda #0
 sta msgt
 lda #1
 sta msgnew
out
 rts
 .)
msgfast .byt "F: FAST/SMOOTH RENDERING SWITCHED",0
msgpaused .byt "PAUSED - P TO RESUME, STOP TO QUIT",0

; devplace: test hook - patched start position
devplace
 .(
 lda devx
 beq no
 lsr
 sta pxh
 lda #0
 ror
 sta pxl
 lda devy
 lsr
 sta pyh
 lda #0
 ror
 sta pyl
 lda devang
 sta angl
 lda devang+1
 sta angh
 lda devhp
 beq no
 sta phealth
no
 rts
 .)

; ---- main entry (development version) ------------------------------------------------
main
 .(
 lda #0                ; zero page is not clean after BASIC: real input unless a test says otherwise
 sta testmode
 sta kold
 sta kedge
 sta keys
 sta ksel
 sta kmisc
 lda testflag
 beq prod
 cmp #2
 beq flowtest
 jmp dev
flowtest
 sta testmode
prod
 jmp gameflow
dev
 lda devskill
 sta skill
 lda devscr
 beq dev0
 jmp devscreen
dev0
 lda devlevel
 sta lvl
 lda testflag
 sta testmode
 jsr gameinit
 jsr loadlevel
 jsr levelinit
 jsr devplace
 jsr playlevel
 jmp testhook
 .)

#ifdef PERF
; pm: stage X ends now; adds the cycles since the previous mark to perf+4*X (24 bit)
pm
 .(
rd
 lda $dc05
 sta t0
 lda $dc06
 sta t1
 lda $dc04
 sta t2
 lda $dc05
 cmp t0
 bne rd
 ; elapsed = last - now   (the counter counts down)
 sec
 lda pmlast
 sbc t2
 sta t3
 lda pmlast+1
 sbc t0
 sta t4
 lda pmlast+2
 sbc t1
 sta t5
 lda t2
 sta pmlast
 lda t0
 sta pmlast+1
 lda t1
 sta pmlast+2
 txa
 asl
 asl
 tay
 clc
 lda perf,y
 adc t3
 sta perf,y
 lda perf+1,y
 adc t4
 sta perf+1,y
 lda perf+2,y
 adc t5
 sta perf+2,y
 lda perf+3,y
 adc #0
 sta perf+3,y
 rts
 .)
pmlast .byt 0,0,0
perf .dsb 48,0
perfinit
 lda #$ff
 sta $dc04
 sta $dc05
 sta $dc06
 sta $dc07
 lda #$41
 sta $dc0f
 lda #$01
 sta $dc0e
 rts
#endif
