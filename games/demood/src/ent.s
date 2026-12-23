; ===========================================================================
; entities: spawning, monsters, projectiles, items, damage
; ===========================================================================
asin   = $95
acos   = $96
noisef = $97
bidx   = $98
grin   = $99
EKIND_NONE = 0

; spawn: A = type, position in ex/exh/ey/eyh.  X = slot, C = 0 on success; C = 1 when full.
spawn
 .(
 sta tp
 ldx #0
fn
 lda ET,x
 beq found
 inx
 cpx #NENT
 bne fn
 sec
 rts
found
 lda tp
 sta ET,x
 lda ex
 sta EXL,x
 lda exh
 sta EXH,x
 lda ey
 sta EYL,x
 lda eyh
 sta EYH,x
 ldy tp
 lda thp,y
 sta EHP,x
 lda #0
 sta EST,x
 sta ETM,x
 sta EVX,x
 sta EVY,x
 sta EFR,x
 sta EAU,x
 clc
 rts
 .)

; ldex: ex/ey = position of entity X
ldex
 lda EXL,x
 sta ex
 lda EXH,x
 sta exh
 lda EYL,x
 sta ey
 lda EYH,x
 sta eyh
 rts

; entdelta: (dxe, dye) = player - entity X
entdelta
 sec
 lda pxl
 sbc EXL,x
 sta dxe
 lda pxh
 sbc EXH,x
 sta dxeh
 sec
 lda pyl
 sbc EYL,x
 sta dye
 lda pyh
 sbc EYH,x
 sta dyeh
 rts

; absd: A = high byte, Y = low byte of a signed 16 bit value.  C = 1 when |d| >= 256, else C = 0 and A = |d|
absd
 .(
 cmp #0
 beq lo
 cmp #$ff
 bne big
 tya
 eor #$ff
 clc
 adc #1
 rts
lo
 tya
 clc
 rts
big
 sec
 rts
 .)

; npl: X = entity, A = threshold.  C = 1 when the entity is within A/256 tile of the player on both axes
npl
 .(
 sta tmpa
 sec
 lda pxl
 sbc EXL,x
 tay
 lda pxh
 sbc EXH,x
 jsr absd
 bcs no
 cmp tmpa
 bcs no
 sec
 lda pyl
 sbc EYL,x
 tay
 lda pyh
 sbc EYH,x
 jsr absd
 bcs no
 cmp tmpa
 bcs no
 sec
 rts
no
 clc
 rts
 .)

; adist: approximate distance |(dxe,dye)| -> rpl:rph (8.8), = max + min/2
adist
 .(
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
p2
 ; order so that t1:t0 >= t3:t2
 lda t1
 cmp t3
 bcc sw
 bne ok
 lda t0
 cmp t2
 bcs ok
sw
 lda t0
 ldx t2
 sta t2
 stx t0
 lda t1
 ldx t3
 sta t3
 stx t1
ok
 lsr t3
 ror t2
 clc
 lda t0
 adc t2
 sta rpl
 lda t1
 adc t3
 sta rph
 ldx ent
 rts
 .)

; los: line of sight from (ex,ey) to the player using (dxe,dye).  C = 1 when clear.
los
 .(
 ; step = delta / 16 (arithmetic)
 lda dxe
 sta t0
 lda dxeh
 sta t1
 lda dye
 sta t2
 lda dyeh
 sta t3
 ldx #4
sh
 lda t1
 cmp #$80
 ror t1
 ror t0
 lda t3
 cmp #$80
 ror t3
 ror t2
 dex
 bne sh
 lda ex
 sta t4
 lda exh
 sta t5
 lda ey
 sta t6
 lda eyh
 sta t7
 ldx #15
st
 clc
 lda t4
 adc t0
 sta t4
 lda t5
 adc t1
 sta t5
 clc
 lda t6
 adc t2
 sta t6
 lda t7
 adc t3
 sta t7
 stx tmpd
 lda t5
 ldx t7
 jsr solidt
 bcs blocked
 ldx tmpd
 dex
 bne st
 sec
 rts
blocked
 clc
 rts
 .)

; sincos: asin/acos from the angle in rpl:rph
sincos
 .(
 clc
 lda #<sintab
 adc rpl
 sta sp
 lda #>sintab
 adc rph
 sta sp+1
 ldy #0
 lda (sp),y
 sta asin
 inc sp+1
 lda (sp),y
 sta acos
 rts
 .)

; pbox: candidate position (ex,ey) overlaps the player?  C = 1 when it does
pbox
 .(
 sec
 lda ex
 sbc pxl
 tay
 lda exh
 sbc pxh
 jsr absd
 bcs ok
 cmp #$90
 bcs ok
 sec
 lda ey
 sbc pyl
 tay
 lda eyh
 sbc pyh
 jsr absd
 bcs ok
 cmp #$90
 bcs ok
 sec
 rts
ok
 clc
 rts
 .)

; pentblock: candidate player position (ex,ey) overlaps a solid entity?  C = 1 when blocked
pentblock
 .(
 ldx #0
nx
 lda ET,x
 beq next
 tay
 lda tflag,y
 and #F_BLOCK
 beq next
 lda EST,x
 cmp #4
 bcs next
 sec
 lda ex
 sbc EXL,x
 tay
 lda exh
 sbc EXH,x
 jsr absd
 bcs next
 cmp #$78
 bcs next
 sec
 lda ey
 sbc EYL,x
 tay
 lda eyh
 sbc EYH,x
 jsr absd
 bcs next
 cmp #$78
 bcs next
 sec
 rts
next
 inx
 cpx #NENT
 bne nx
 clc
 rts
 .)

; doorbusy: X = door index.  C = 1 when an entity stands in the door cell
doorbusy
 .(
 stx tmpb
 ldx #0
nx
 lda ET,x
 beq next
 tay
 lda tflag,y
 and #F_BLOCK|F_MON
 beq next
 lda EST,x
 cmp #4
 bcs next
 ldy tmpb
 lda EXH,x
 cmp DXP,y
 bne next
 lda EYH,x
 cmp DYP,y
 bne next
 ldx tmpb
 sec
 rts
next
 inx
 cpx #NENT
 bne nx
 ldx tmpb
 clc
 rts
 .)

; ===========================================================================
; hurting the player
; ===========================================================================
; hurtplayer: A = damage in HP (armour absorbs a third)
hurtplayer
 .(
 sta tmpa
 lda skill
 cmp #1
 bne full
 lsr tmpa
 bne full
 inc tmpa
full
 lda parm
 beq noarm
 lda tmpa
 ldx #85
 jsr mul8
 lda mh
 cmp parm
 bcc armok
 lda parm
armok
 sta tmpb
 lda parm
 sec
 sbc tmpb
 sta parm
 lda tmpa
 sec
 sbc tmpb
 sta tmpa
noarm
 .)
hurtraw
 .(
 lda tmpa
 beq hd
 lda phealth
 sec
 sbc tmpa
 bcs hok
 lda #0
hok
 sta phealth
 lda #8
 sta hurt
 lda #1
 sta hudd
 lda tmpa
 cmp #12
 bcc ml1
 lda #SFX_OUCH
 jsr sfx
ml1
 lda phealth
 bne hd
 lda #2
 sta exitf
hd
 rts
 .)

; hurtp3: three points of direct damage (no armour)
hurtp3
 lda #3
 sta tmpa
 jmp hurtraw

; ===========================================================================
; damaging entities
; ===========================================================================
; dmgent: X = entity, A = damage in units.  (alive shootable entities only)
dmgent
 .(
 sta tmpc
 stx tmpb
 lda ET,x
 tay
 lda tflag,y
 and #F_SHOOT
 beq out
 lda EST,x
 cmp #4
 bcs out
 lda EHP,x
 sec
 sbc tmpc
 bcc dead
 beq dead
 sta EHP,x
 ; wake up and maybe flinch
 lda EST,x
 bne awake
 lda #1
 sta EST,x
awake
 lda ET,x
 cmp #T_ICON
 beq out
 tay
 lda tflag,y
 and #F_MON
 beq out
 jsr rnd
 cmp tpain,y
 bcs out
 lda #3
 sta EST,x
 lda #3
 sta ETM,x
 lda #3
 sta EFR,x
 lda EAU,x
 and #$f0
 sta EAU,x
out
 ldx tmpb
 rts
dead
 ldx tmpb
 jsr killent
 ldx tmpb
 rts
 .)

; killent: X = entity
killent
 .(
 stx tmpb
 lda ET,x
 tay
 lda tflag,y
 and #F_BARREL
 beq mon
 ; barrel: explode where it stands
 jsr ldex
 lda #0
 sta ET,x
 jmp blast
mon
 lda #0
 sta EHP,x
 lda #4
 sta EST,x
 lda #4
 sta ETM,x
 lda #4
 sta EFR,x
 lda ET,x
 cmp #T_ICON
 bne notic
 lda #6
 sta ETM,x
 lda #2
 sta EFR,x
 lda #<msgicon
 ldy #>msgicon
 jsr setmsg
 lda #SFX_BOOM
 jsr sfx
notic
 inc nkill
 bne nk
 inc nkillh
nk
 lda #SFX_DIE
 jsr sfx
 ; drops
 ldx tmpb
 lda ET,x
 cmp #T_HUSK
 beq dclip
 cmp #T_BUCK
 beq dshell
 jmp trig
dclip
 lda #T_CLIP
 .byt $2c
dshell
 lda #T_SHELL
 pha
 jsr ldex
 pla
 jsr spawn
trig
 jsr checktrig
 ldx tmpb
 rts
 .)

; checktrig: opens the gate doors when no entity of the trigger type is left alive
checktrig
 .(
 lda trigt
 beq out
 ldx #0
ct
 lda ET,x
 cmp trigt
 bne cn
 lda EST,x
 cmp #4
 bcc out
cn
 inx
 cpx #NENT
 bne ct
 lda #0
 sta trigt
 ldx #0
od
 cpx ndoors
 bcs dn
 lda DTYPE,x
 cmp #5
 bne on
 lda #1
 sta DSTATE,x
 lda #4
 sta DTYPE,x
on
 inx
 jmp od
dn
 lda #<msggate
 ldy #>msggate
 jsr setmsg
 lda #SFX_DOOR
 jsr sfx
out
 rts
 .)

; blast: explosion at (ex,ey): effect sprite plus radial damage to everything near
blast
 .(
 lda bidx
 pha
 lda ex
 pha
 lda exh
 pha
 lda ey
 pha
 lda eyh
 pha
 lda #T_EXPLO
 jsr spawn
 lda #SFX_BOOM
 jsr sfx
 pla
 sta eyh
 pla
 sta ey
 pla
 sta exh
 pla
 sta ex
 ; the player
 sec
 lda pxl
 sbc ex
 sta dxe
 lda pxh
 sbc exh
 sta dxeh
 sec
 lda pyl
 sbc ey
 sta dye
 lda pyh
 sbc eyh
 sta dyeh
 jsr adist
 jsr splash
 beq pl2
 asl
 asl
 jsr hurtplayer
pl2
 ldx #0
nx
 stx bidx
 lda ET,x
 beq next
 tay
 lda tflag,y
 and #F_SHOOT
 beq next
 lda EST,x
 cmp #4
 bcs next
 sec
 lda EXL,x
 sbc ex
 sta dxe
 lda EXH,x
 sbc exh
 sta dxeh
 sec
 lda EYL,x
 sbc ey
 sta dye
 lda EYH,x
 sbc eyh
 sta dyeh
 jsr adist
 jsr splash
 beq next
 ldx bidx
 jsr dmgent
next
 ldx bidx
 inx
 cpx #NENT
 bne nx
 pla
 sta bidx
 rts
 .)

; splash: damage units for distance rpl:rph  (32 - d/16, 0 beyond two tiles); Z set when none
splash
 .(
 lda rph
 cmp #2
 bcs none
 lda rpl
 lsr
 lsr
 lsr
 lsr
 sta t0
 lda rph
 asl
 asl
 asl
 asl
 ora t0
 sta t0
 lda #32
 sec
 sbc t0
 bcc none
 rts
none
 lda #0
 rts
 .)

; ===========================================================================
; the logic tic
; ===========================================================================
enttic
 .(
 ldx #0
el
 stx ent
 lda ET,x
 beq en
 tay
 lda tflag,y
 sta tmpd
 and #F_ITEM
 beq n1
 jsr itemtic
 jmp en
n1
 lda tmpd
 and #F_PROJ
 beq n2
 jsr projtic
 jmp en
n2
 lda tmpd
 and #F_FX
 beq n3
 jsr fxtic
 jmp en
n3
 ldx ent
 lda ET,x
 cmp #T_CLAUDE
 beq cl
 lda tmpd
 and #F_MON
 beq en
 jsr montic
 jmp en
cl
 jsr claudetic
en
 ldx ent
 inx
 cpx #NENT
 bne el
 lda #0
 sta noisef
 rts
 .)

fxtic
 .(
 ldx ent
 inc ETM,x
 lda ET,x
 cmp #T_PUFF
 beq pf
 lda ETM,x
 cmp #3
 bcc fr
 lda #0
 sta ET,x
 rts
fr
 sta EFR,x
 rts
pf
 lda ETM,x
 cmp #2
 bcc done
 lda #0
 sta ET,x
done
 rts
 .)

; ---- items ------------------------------------------------------------------------
itemtic
 .(
 ldx ent
 lda #$80
 jsr npl
 bcc no
 ldx ent
 lda ET,x
 jsr pickup
 bcc no
 ldx ent
 lda #0
 sta ET,x
 inc pitems
 lda #1
 sta hudd
 lda #SFX_PICK
 jsr sfx
no
 rts
 .)

; addammo: X = ammo type, A = amount (doubled on the easiest and the hardest skill).  C = 1 if taken
addammo
 .(
 sta tmpa
 lda skill
 cmp #1
 beq dbl
 cmp #5
 bne nd
dbl
 asl tmpa
nd
 lda pammo,x
 cmp pmax,x
 bcs full
 clc
 adc tmpa
 bcs cap
 cmp pmax,x
 bcc ok
cap
 lda pmax,x
ok
 sta pammo,x
 sec
 rts
full
 clc
 rts
 .)

; getweapon: A = weapon number (0..5), X = ammo type, tmpb = ammo amount
getweapon
 .(
 pha
 tay
 lda wbit,y
 ora pwpn
 sta pwpn
 lda tmpb
 jsr addammo
 pla
 cmp wsel
 bcc keep
 sta wsel
 lda #0
 sta wflash
 sta wcool
keep
 lda #12
 sta grin
 sec
 rts
 .)

; pickup: A = item type.  C = 1 when it was picked up.
pickup
 .(
 sec
 sbc #T_MEDKIT
 asl
 tay
 lda puptab,y
 sta tp
 lda puptab+1,y
 sta tp+1
 jmp (tp)
 .)

puptab
 .word pu_medkit, pu_stim, pu_armor, pu_clip, pu_bulbox, pu_shell, pu_shelbox
 .word pu_rocket, pu_rockbox, pu_cell, pu_cellpack, pu_keyr, pu_keyb, pu_keyy
 .word pu_wshot, pu_wchain, pu_wlob, pu_warc, pu_super

pu_medkit
 lda #25
 ldx #<msgmed
 ldy #>msgmed
 jmp heal
pu_stim
 lda #10
 ldx #<msgstim
 ldy #>msgstim
heal
 .(
 sta tmpb
 lda phealth
 cmp #100
 bcs no
 clc
 adc tmpb
 cmp #101
 bcc ok
 lda #100
ok
 sta phealth
 txa
 jsr setmsg
 sec
 rts
no
 clc
 rts
 .)
pu_armor
 .(
 lda parm
 cmp #100
 bcs no
 lda #100
 sta parm
 lda #<msgarm
 ldy #>msgarm
 jsr setmsg
 sec
 rts
no
 clc
 rts
 .)
pu_clip
 ldx #0
 lda #10
 ldy #0
 jmp ammo
pu_bulbox
 ldx #0
 lda #50
 ldy #1
 jmp ammo
pu_shell
 ldx #1
 lda #4
 ldy #2
 jmp ammo
pu_shelbox
 ldx #1
 lda #20
 ldy #3
 jmp ammo
pu_rocket
 ldx #2
 lda #1
 ldy #4
 jmp ammo
pu_rockbox
 ldx #2
 lda #5
 ldy #5
 jmp ammo
pu_cell
 ldx #3
 lda #20
 ldy #6
 jmp ammo
pu_cellpack
 ldx #3
 lda #100
 ldy #7
ammo
 .(
 sty tmpd
 jsr addammo
 bcc no
 ldy tmpd
 lda ammomsg_lo,y
 pha
 lda ammomsg_hi,y
 tay
 pla
 jsr setmsg
 sec
 rts
no
 clc
 rts
 .)
pu_keyr
 lda #1
 ldx #<msgkeyr
 ldy #>msgkeyr
 jmp key
pu_keyb
 lda #2
 ldx #<msgkeyb
 ldy #>msgkeyb
 jmp key
pu_keyy
 lda #4
 ldx #<msgkeyy
 ldy #>msgkeyy
key
 .(
 ora pkeys
 sta pkeys
 txa
 jsr setmsg
 sec
 rts
 .)
pu_wshot
 lda #8
 sta tmpb
 ldx #1
 lda #2
 ldy #<msgwshot
 sty msgp
 ldy #>msgwshot
 jmp getwep
pu_wchain
 lda #20
 sta tmpb
 ldx #0
 lda #3
 ldy #<msgwchain
 sty msgp
 ldy #>msgwchain
 jmp getwep
pu_wlob
 lda #2
 sta tmpb
 ldx #2
 lda #4
 ldy #<msgwlob
 sty msgp
 ldy #>msgwlob
 jmp getwep
pu_warc
 lda #40
 sta tmpb
 ldx #3
 lda #5
 ldy #<msgwarc
 sty msgp
 ldy #>msgwarc
getwep
 .(
 sty msgp+1
 jsr getweapon
 lda msgp
 ldy msgp+1
 jsr setmsg
 sec
 rts
 .)
pu_super
 lda #200
 sta phealth
 lda parm
 cmp #100
 bcs sk
 lda #100
 sta parm
sk
 lda #<msgsuper
 ldy #>msgsuper
 jsr setmsg
 lda #12
 sta grin
 sec
 rts

; ---- projectiles --------------------------------------------------------------------
; sub-step movement: two half steps per tic so fast shots cannot skip walls or targets
projtic
 .(
 ldx ent
 inc ETM,x
 lda ETM,x
 and #1
 clc
 adc #0
 sta EFR,x
 lda ET,x
 cmp #T_ROCKETP
 bne notrk
 lda #0
 sta EFR,x
notrk
 jsr ldex
 lda #2
 sta tmpc
sub
 ldx ent
 ; x += vx
 lda EVX,x
 bpl px
 clc
 adc ex
 sta ex
 lda exh
 adc #$ff
 sta exh
 jmp py0
px
 clc
 adc ex
 sta ex
 lda exh
 adc #0
 sta exh
py0
 lda EVY,x
 bpl py
 clc
 adc ey
 sta ey
 lda eyh
 adc #$ff
 sta eyh
 jmp chk
py
 clc
 adc ey
 sta ey
 lda eyh
 adc #0
 sta eyh
chk
 lda exh
 ldx eyh
 jsr solidt
 bcs wall
 ldx ent
 lda EAU,x
 bne hostile
 ; the player's shots: hit the first shootable entity close enough
 ldx #0
sh
 lda ET,x
 beq shn
 tay
 lda tflag,y
 and #F_SHOOT
 beq shn
 lda EST,x
 cmp #4
 bcs shn
 sec
 lda EXL,x
 sbc ex
 tay
 lda EXH,x
 sbc exh
 jsr absd
 bcs shn
 cmp #$68
 bcs shn
 sec
 lda EYL,x
 sbc ey
 tay
 lda EYH,x
 sbc eyh
 jsr absd
 bcs shn
 cmp #$68
 bcs shn
 jmp hitent
shn
 inx
 cpx #NENT
 bne sh
 jmp nexts
hostile
 ldx ent
 jsr hostile_hit
 bcs hitpl
nexts
 dec tmpc
 beq store
 jmp sub
store
 ldx ent
 lda ex
 sta EXL,x
 lda exh
 sta EXH,x
 lda ey
 sta EYL,x
 lda eyh
 sta EYH,x
 rts
wall
 ldx ent
 jmp expl
hitent
 ; X = target entity
 stx tmpa
 ldx ent
 lda ET,x
 cmp #T_ROCKETP
 beq expl
 ; plasma: direct damage
 jsr rnd
 and #3
 clc
 adc #4
 ldx tmpa
 jsr dmgent
 ldx ent
 lda #0
 sta ET,x
 rts
hitpl
 ldx ent
 lda EAU,x
 tay
 jsr rnd
 and tdmask,y
 clc
 adc tdbase,y
 jsr hurtplayer
 ldx ent
 lda #0
 sta ET,x
 rts
expl
 ; X = projectile: remove and blast (rockets) or puff (balls)
 lda ET,x
 pha
 lda #0
 sta ET,x
 pla
 cmp #T_ROCKETP
 beq big
 lda #T_PUFF
 jsr spawn
 rts
big
 jmp blast
 .)

; hostile_hit: the hostile projectile (ex,ey) touches the player?  C = 1 when it does
hostile_hit
 .(
 sec
 lda ex
 sbc pxl
 tay
 lda exh
 sbc pxh
 jsr absd
 bcs no
 cmp #$60
 bcs no
 sec
 lda ey
 sbc pyl
 tay
 lda eyh
 sbc pyh
 jsr absd
 bcs no
 cmp #$60
 bcs no
 sec
 rts
no
 clc
 rts
 .)

; ---- Claude -----------------------------------------------------------------------------
claudetic
 .(
 ldx ent
 jsr entdelta
 jsr adist
 ldx ent
 lda EAU,x
 bne seen
 lda rph
 cmp #6
 bcs seen
 lda #1
 sta EAU,x
 lda #<msgclaude
 ldy #>msgclaude
 jsr setmsg
seen
 ; the claw timer ticks down
 lda claw
 ora clawh
 beq ready
 lda claw
 bne lo
 dec clawh
lo
 dec claw
ready
 ldx ent
 lda ETM,x
 beq noanim
 dec ETM,x
 bne done
 lda #0
 sta EFR,x
noanim
 lda claw
 ora clawh
 bne done
 ; way too close?  pinch!
 lda rph
 cmp #2
 bcs done
 cmp #1
 bcc near
 lda rpl
 cmp #$a0
 bcs done
near
 jsr hurtp3
 lda clawtim
 sta claw
 lda clawtim+1
 sta claw+1
 ldx ent
 lda #1
 sta EFR,x
 lda #4
 sta ETM,x
 lda #<msgpinch
 ldy #>msgpinch
 jsr setmsg
 lda #SFX_PINCH
 jsr sfx
done
 rts
 .)
