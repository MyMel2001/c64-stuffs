; ===========================================================================
; monsters, the Icon, and the player's weapons
; ===========================================================================
ddl    = $9A
ddh    = $9B
pj     = $9C
bestf  = $9D               ; 16 bit
bestl  = $9F
best   = $A0
ECOL   = ENTB+NENT*16      ; screen column of the entity centre (>= 40 when not visible)
EHH    = ENTB+NENT*17      ; half height of the floor line at the entity's distance

; movent: X = entity (also in ent), (mvxl.., mvyl..) = movement.  C = 1 when it did not move at all.
movent
 .(
 lda #0
 sta t5
 clc
 lda EXL,x
 adc mvxl
 sta ex
 lda EXH,x
 adc mvxh
 sta exh
 lda EYL,x
 sta ey
 lda EYH,x
 sta eyh
 jsr boxfree
 bcs nx1
 jsr pbox
 bcs nx1
 ldx ent
 lda ex
 sta EXL,x
 lda exh
 sta EXH,x
 inc t5
nx1
 ldx ent
 lda EXL,x
 sta ex
 lda EXH,x
 sta exh
 clc
 lda EYL,x
 adc mvyl
 sta ey
 lda EYH,x
 adc mvyh
 sta eyh
 jsr boxfree
 bcs ny1
 jsr pbox
 bcs ny1
 ldx ent
 lda ey
 sta EYL,x
 lda eyh
 sta EYH,x
 inc t5
ny1
 ldx ent
 lda t5
 beq stuck
 clc
 rts
stuck
 sec
 rts
 .)

; setvel: velocity (mvx, mvy) = direction rpl:rph * tp   (tp = speed)
setvel
 .(
 jsr sincos
 lda acos
 jsr sd87
 lda rl
 sta mvxl
 lda rh
 sta mvxh
 lda asin
 jsr sd87
 lda rl
 sta mvyl
 lda rh
 sta mvyh
 rts
 .)

montic
 .(
 ldx ent
 lda ET,x
 cmp #T_ICON
 bne notic
 jmp icontic
notic
 lda EST,x
 cmp #5
 bcc alive
 rts
alive
 cmp #4
 bne n4
 dec ETM,x
 bne d1
 lda #5
 sta EST,x
 lda #5
 ldy ET,x
 cpy #T_BARREL
 sta EFR,x
d1
 rts
n4
 cmp #3
 bne n3
 dec ETM,x
 bne d2
 lda #1
 sta EST,x
 lda #0
 sta EFR,x
d2
 rts
n3
 cmp #2
 bne n2
 jmp mattack
n2
 cmp #1
 bne n1
 jmp mchase
n1
 jmp msleep
 .)

; asleep: wake up on noise or sight
msleep
 .(
 ldx ent
 jsr entdelta
 jsr adist
 lda rph
 cmp #20
 bcs stay
 lda noisef
 beq sight
 lda rph
 cmp #14
 bcc wake
sight
 lda gtime
 eor ent
 and #1
 bne stay
 ldx ent
 jsr ldex
 jsr los
 bcc stay
wake
 ldx ent
 lda #1
 sta EST,x
 lda #4
 sta ETM,x
 lda #0
 sta EFR,x
 lda #SFX_SIGHT
 jsr sfx
stay
 rts
 .)

mchase
 .(
 ldx ent
 jsr entdelta
 jsr adist
 lda rpl
 sta ddl
 lda rph
 sta ddh
 jsr aim
 ldx ent
 lda ETM,x
 beq cdok
 dec ETM,x
cdok
 jsr mdecide
 bcc move
 rts
move
 ldx ent
 ldy ET,x
 lda tspd,y
 sta tp
 lda skill
 cmp #5
 bne sp1
 lda tp
 lsr
 clc
 adc tp
 sta tp
sp1
 jsr setvel
 ldx ent
 lda EFR,x
 eor #1
 and #1
 sta EFR,x
 jsr movent
 bcc mv
 ; blocked: sidestep
 lda rpl
 clc
 adc #170
 sta rpl
 bcc s2
 inc rph
s2
 lda rph
 and #3
 sta rph
 jsr rnd
 and #1
 beq s3
 lda rph
 clc
 adc #1
 and #3
 sta rph
s3
 ldx ent
 ldy ET,x
 lda tspd,y
 sta tp
 jsr setvel
 ldx ent
 jsr movent
mv
 rts
 .)

; mdecide: C = 1 when an attack was started
mdecide
 .(
 ldx ent
 lda ETM,x
 bne no
 ldy ET,x
 lda tatk,y
 cmp #A_HIT
 beq chit
 cmp #A_MELEE
 beq cmel
 cmp #A_CAST
 beq ccast
 cmp #A_CHARGE
 beq cchg
no
 clc
 rts
chit
 lda ddh
 cmp trange,y
 bcs no
 jsr rnd
 and #3
 bne no
 jsr elos
 bcc no
 lda #1
 ldy #3
 jmp begatk
cmel
 jsr closeq
 bcc no
 lda #2
 ldy #3
 jmp begatk
ccast
 jsr closeq
 bcc cr
 lda #2
 ldy #3
 jmp begatk
cr
 ldx ent
 ldy ET,x
 lda ddh
 cmp trange,y
 bcs no
 jsr rnd
 and #7
 bne no
 jsr elos
 bcc no
 lda #3
 ldy #4
 jmp begatk
cchg
 lda ddh
 cmp trange,y
 bcs no
 jsr rnd
 and #7
 bne no
 jsr elos
 bcc no
 ; charge: fixed direction, three times the walking speed
 ldx ent
 ldy ET,x
 lda tspd,y
 asl
 clc
 adc tspd,y
 sta tp
 jsr setvel
 ldx ent
 lda mvxl
 sta EVX,x
 lda mvyl
 sta EVY,x
 lda #4
 ldy #10
 jmp begatk
begatk
 ldx ent
 sta EAU,x
 tya
 sta ETM,x
 lda #2
 sta EST,x
 sta EFR,x
 sec
 rts
 .)

; closeq: C = 1 when closer than ~1.1 tiles (ddl/ddh)
closeq
 .(
 lda ddh
 beq yes
 cmp #1
 bne no
 lda ddl
 cmp #$20
 bcc yes
no
 clc
 rts
yes
 sec
 rts
 .)

; elos: line of sight from entity ent to the player (dxe/dye valid).  C = 1 when clear
elos
 ldx ent
 jsr ldex
 jmp los

; the second half of an attack: after the windup the blow lands
mattack
 .(
 ldx ent
 lda EAU,x
 cmp #4
 bne notc
 jmp mcharge
notc
 dec ETM,x
 beq go
 rts
go
 lda EAU,x
 pha
 jsr entdelta
 jsr adist
 jsr cooldown
 pla
 cmp #1
 beq hitscan
 cmp #2
 beq melee
 jmp cast
hitscan
 ldx ent
 jsr ldex
 jsr los
 bcc miss
 lda rph
 asl
 asl
 asl
 asl
 sta t0
 lda #230
 sec
 sbc t0
 bcs lim
 lda #20
lim
 sta t0
 jsr rnd
 cmp t0
 bcs miss
 ldx ent
 ldy ET,x
 jsr rnd
 and tdmask,y
 clc
 adc tdbase,y
 jsr hurtplayer
 ldx ent
 ldy ET,x
 cpy #T_BUCK
 bne miss
 jsr rnd
 and #7
 clc
 adc #3
 jsr hurtplayer
miss
 lda #SFX_SHOT
 jsr sfx
 rts
melee
 lda rph
 cmp #2
 bcs rtn
 ldx ent
 ldy ET,x
 jsr rnd
 and tdmask,y
 clc
 adc tdbase,y
 jsr hurtplayer
 lda #SFX_CLAW
 jsr sfx
rtn
 rts
cast
 ldx ent
 jsr entdelta
 jsr aim
 ldx ent
 ldy ET,x
 lda #T_FIREBALL
 cpy #T_WARDEN
 bne fb
 lda #T_BIGBALL
fb
 sta tmpa
 tay
 lda tspd,y
 lsr
 sta tp
 jsr setvel
 ldx ent
 jsr ldex
 lda ET,x
 sta tmpb
 lda tmpa
 jsr spawn
 bcs rtn
 lda mvxl
 sta EVX,x
 lda mvyl
 sta EVY,x
 lda tmpb
 sta EAU,x
 lda #SFX_FIRE
 jsr sfx
 rts
 .)

cooldown
 .(
 ldx ent
 lda #1
 sta EST,x
 lda #0
 sta EFR,x
 sta EAU,x
 jsr rnd
 and #7
 clc
 adc #5
 ldy skill
 cpy #5
 bne ok
 lsr
ok
 sta ETM,x
 rts
 .)

mcharge
 .(
 ldx ent
 lda EVX,x
 sta mvxl
 ldy #0
 asl
 bcc px
 dey
px
 sty mvxh
 lda EVY,x
 sta mvyl
 ldy #0
 asl
 bcc py
 dey
py
 sty mvyh
 ; fix: asl destroyed the copy used for sign only, mvxl/mvyl keep the raw bytes
 jsr movent
 bcs endc
 ldx ent
 lda #$78
 jsr npl
 bcs bite
 ldx ent
 dec ETM,x
 beq endc
 rts
bite
 ldx ent
 ldy ET,x
 jsr rnd
 and tdmask,y
 clc
 adc tdbase,y
 jsr hurtplayer
 lda #SFX_CLAW
 jsr sfx
endc
 ldx ent
 lda #1
 sta EST,x
 lda #0
 sta EFR,x
 sta EAU,x
 lda #14
 sta ETM,x
 rts
 .)

; ---- the Icon of Sin ------------------------------------------------------------------------
icontic
 .(
 ldx ent
 lda EST,x
 cmp #5
 bcc alive
 rts
alive
 cmp #4
 bne n4
 dec ETM,x
 bne d1
 lda #5
 sta EST,x
d1
 rts
n4
 cmp #1
 beq active
 ; dormant: wakes when the player comes close with a clear view, or on noise
 jsr entdelta
 jsr adist
 lda rph
 cmp #14
 bcs stay
 jsr ldex
 jsr los
 bcc stay
 ldx ent
 lda #1
 sta EST,x
 lda #20
 sta ETM,x
 lda #<msgwake
 ldy #>msgwake
 jsr setmsg
stay
 rts
active
 ; pulse the brain, spawn monsters in the gaps
 lda gtime
 and #1
 sta EFR,x
 lda ETM,x
 beq spawnit
 dec ETM,x
 rts
spawnit
 lda #44
 sec
 sbc skill
 sbc skill
 sbc skill
 sta ETM,x
 ; not too many monsters alive
 lda #0
 sta tmpb
 ldx #0
cn
 lda ET,x
 beq cnx
 tay
 lda tflag,y
 and #F_MON
 beq cnx
 cpy #T_ICON
 beq cnx
 lda EST,x
 cmp #4
 bcs cnx
 inc tmpb
cnx
 inx
 cpx #NENT
 bne cn
 lda tmpb
 cmp #7
 bcc room
 rts
room
 ; find a spawner (random start)
 jsr rnd
 and #31
 tax
 ldy #NENT
fs
 lda ET,x
 cmp #T_SPAWNER
 beq gotsp
 inx
 cpx #NENT
 bcc fs2
 ldx #0
fs2
 dey
 bne fs
 rts
gotsp
 jsr ldex
 jsr rnd
 and #15
 tay
 lda pickt,y
 sta tmpa
 jsr rnd
 and #15
 bne nowarden
 lda #T_WARDEN
 sta tmpa
nowarden
 lda tmpa
 jsr spawn
 bcs sd
 lda #1
 sta EST,x
 lda #6
 sta ETM,x
 lda #T_PUFF
 jsr spawn
 lda #SFX_SPAWN
 jsr sfx
sd
 rts
 .)
pickt
 .byt T_CIND,T_CIND,T_CIND,T_CIND,T_CIND,T_CIND,T_CIND,T_HOG
 .byt T_HOG,T_HOG,T_GLARE,T_GLARE,T_WISP,T_WISP,T_BUCK,T_BUCK

; ===========================================================================
; the player's weapons
; ===========================================================================
wcooltab .byt 12,22,48,8,40,6
wammot   .byt 255,0,1,0,2,3
wbit     .byt 1,2,4,8,16,32

pfire
 .(
 lda wcool
 beq a1
 sec
 sbc dtf
 bcs a0
 lda #0
a0
 sta wcool
a1
 lda wflash
 beq a2
 sec
 sbc dtf
 bcs a3
 lda #0
a3
 sta wflash
a2
 lda grin
 beq a2b
 dec grin
a2b
 lda ksel
 beq a4
 sec
 sbc #1
 tay
 lda wbit,y
 and pwpn
 beq a4
 sty wsel
 lda #0
 sta wflash
a4
 lda keys
 and #KB_FIRE
 bne a5
 rts
a5
 lda wcool
 beq a6
 rts
a6
 ldx wsel
 ldy wammot,x
 cpy #255
 beq okam
 lda pammo,y
 bne okam
 ; out of ammo: switch to the best weapon that still has some
 ldx #5
sw
 lda wbit,x
 and pwpn
 beq swn
 ldy wammot,x
 cpy #255
 beq swok
 lda pammo,y
 bne swok
swn
 dex
 bne sw
swok
 stx wsel
 lda #10
 sta wcool
 rts
okam
 lda wcooltab,x
 sta wcool
 lda #7
 sta wflash
 lda #1
 sta hudd
 ldy wammot,x
 cpy #255
 beq noamm
 lda pammo,y
 sec
 sbc #1
 sta pammo,y
 lda #1
 sta noisef
noamm
 txa
 asl
 tay
 lda wjump,y
 sta tp
 lda wjump+1,y
 sta tp+1
 jmp (tp)
 .)
wjump
 .word wmelee, wpistol, wshotgun, wpistol, wrocket, wplasma

wpistol
 lda #SFX_SHOT
 jsr sfx
 jsr rnd
 and #15
 sec
 sbc #8
 pha
 jsr rnd
 and #1
 clc
 adc #2
 sta tmpc
 pla
 jmp pellet

wshotgun
 .(
 lda #SFX_SHOTGUN
 jsr sfx
 lda #7
 sta tmpb
nx
 jsr rnd
 and #63
 sec
 sbc #32
 pha
 jsr rnd
 and #1
 clc
 adc #2
 sta tmpc
 pla
 jsr pellet
 dec tmpb
 bne nx
 rts
 .)

wmelee
 .(
 lda #SFX_CLAW
 jsr sfx
 ldx #0
nx
 lda ET,x
 beq next
 tay
 lda tflag,y
 and #F_SHOOT
 beq next
 lda EST,x
 cmp #4
 bcs next
 lda ECOL,x
 cmp #40
 bcs next
 lda EFH,x
 bne next
 lda EFL,x
 cmp #$c0
 bcs next
 lda ERH,x
 beq rp
 cmp #$ff
 bne next
 lda ERL,x
 cmp #$a0
 bcc next
 jmp hitm
rp
 lda ERL,x
 cmp #$60
 bcs next
hitm
 jsr rnd
 and #3
 clc
 adc #3
 jsr dmgent
 rts
next
 inx
 cpx #NENT
 bne nx
 rts
 .)

wrocket
 lda #T_ROCKETP
 jmp pshot
wplasma
 lda #T_PLASMA
pshot
 .(
 sta tmpa
 lda #SFX_FIRE
 jsr sfx
 ; start 0.3 tile ahead of the player
 lda #77
 sta tp
 lda camcos
 jsr sd87
 clc
 lda pxl
 adc rl
 sta ex
 lda pxh
 adc rh
 sta exh
 lda camsin
 jsr sd87
 clc
 lda pyl
 adc rl
 sta ey
 lda pyh
 adc rh
 sta eyh
 lda tmpa
 jsr spawn
 bcs no
 ldy tmpa
 lda tspd,y
 lsr
 sta tp
 stx tmpb
 lda camcos
 jsr sd87
 ldx tmpb
 lda rl
 sta EVX,x
 lda camsin
 jsr sd87
 ldx tmpb
 lda rl
 sta EVY,x
 lda #0
 sta EAU,x
no
 rts
 .)

; pellet: A = lateral error (signed, 1/128 tile per tile of distance), tmpc = damage units.
; hits the nearest visible shootable entity within reach of the line.
pellet
 .(
 sta pj
 lda #$ff
 sta bestf
 sta bestl
 sta best
 ldx #0
pe
 stx tmpd
 lda ET,x
 bne p1
 jmp nxt
p1
 tay
 lda tflag,y
 and #F_SHOOT
 bne p2
 jmp nxt
p2
 lda EST,x
 cmp #4
 bcc p3
 jmp nxt
p3
 lda ECOL,x
 cmp #40
 bcc p4
 jmp nxt
p4
 ; closer than the best so far?
 lda EFH,x
 cmp bestf
 bcc closer
 bne nxt1
 lda EFL,x
 cmp bestl
 bcs nxt1
closer
 ; hidden behind a wall?
 ldy ECOL,x
 lda EHH,x
 cmp ZHH,y
 bcc nxt1
 ; lateral distance of the shot line from the entity centre
 lda EFL,x
 sta sxl
 lda EFH,x
 sta sxh
 stx tmpd
 lda pj
 jsr smul
 ldx tmpd
 sec
 lda ERL,x
 sbc rl
 tay
 lda ERH,x
 sbc rh
 jsr absd
 ldx tmpd
 bcs nxt1
 ldy ET,x
 cpy #T_ICON
 bne nrm
 cmp #$f0
 bcs nxt1
 jmp ok
nrm
 cmp #$60
 bcs nxt1
ok
 stx best
 lda EFH,x
 sta bestf
 lda EFL,x
 sta bestl
nxt1
nxt
 ldx tmpd
 inx
 cpx #NENT
 beq fin
 jmp pe
fin
 ldx best
 cpx #$ff
 beq no
 lda tmpc
 jsr dmgent
no
 rts
 .)
