; Still Alive C64 music driver. Runs from the IRQ at 60 Hz.
; Layout (fixed so the BASIC loader can find the tables):
;   +0 init  +3 start  +6 stop  +16 note high bytes  +144 note low bytes
        jmp init
        jmp start
        jmp stop
        .res 7
fhtab:  .res 128
fltab:  .res 128
run:    .byte 0
wait:   .byte 0
acc:    .byte 0
stepcnt: .byte 0
ss:     .byte 0
broot:  .byte 0
a0:     .byte 0
a1:     .byte 0
a2:     .byte 0
a3:     .byte 0
lenleft: .byte 0
cf:     .byte 0
pwl:    .byte 0
fl_:    .byte 0
fh_:    .byte 0
bendl:  .byte 0
bendh:  .byte 0
tmpl:   .byte 0
tmph:   .byte 0
bptab:  .byte 0,12,7,12
aptab:  .byte 2,9,3,9

init:   sei
        lda #<irq
        sta $0314
        lda #>irq
        sta $0315
        lda #0
        sta run
        cli
        rts

stop:   sei
        lda #0
        sta run
        lda #$31
        sta $0314
        lda #$ea
        sta $0315
        lda #$40
        sta $d404
        sta $d40b
        lda #$20
        sta $d412
        cli
        rts

start:  sei
        lda #<stream
        sta $fb
        lda #>stream
        sta $fc
        ldy #0
        lda ($fb),y
        clc
        adc #1
        sta wait
        jsr adv
        lda #0
        sta acc
        sta lenleft
        sta bendl
        sta bendh
        sta pwl
        lda #120
        sta cf
        lda #1
        sta run
        cli
        rts

adv:    inc $fb
        bne advr
        inc $fc
advr:   rts

irq:    lda run
        beq irqx
        jsr player
irqx:   jmp $ea31

player: lda lenleft
        beq nogate
        dec lenleft
        bne nogate
        lda #$40
        sta $d404
nogate: lda cf
        cmp #43
        bcc nofilt
        sec
        sbc #3
        sta cf
nofilt: sta $d416
        lda pwl
        clc
        adc #7
        sta pwl
        sta $d402
        lda bendl
        ora bendh
        beq nobend
        lda bendh
        lsr a
        sta tmph
        lda bendl
        ror a
        sta tmpl
        lsr tmph
        ror tmpl
        lda tmpl
        ora tmph
        bne dobend
        lda #0
        sta bendl
        sta bendh
        jmp wrfreq
dobend: lda bendl
        sec
        sbc tmpl
        sta bendl
        lda bendh
        sbc tmph
        sta bendh
wrfreq: lda fl_
        clc
        adc bendl
        sta $d400
        lda fh_
        adc bendh
        sta $d401
nobend: lda acc
        beq noacc
        dec stepcnt
        bne noacc
        lda #{{BEAT}}
        sta stepcnt
        jsr step
noacc:  dec wait
        bne pret
exec:   ldy #0
        lda ($fb),y
        jsr adv
        cmp #1
        bne d1
        jmp oplead
d1:     cmp #2
        bne d2
        jmp opchord
d2:     cmp #3
        bne d3
        jmp opaccoff
d3:     cmp #0
        bne next
        jmp opend
next:   ldy #0
        lda ($fb),y
        tax
        jsr adv
        txa
        sta wait
        bne pret
        jmp exec
pret:   rts

oplead: ldy #0
        lda ($fb),y
        tax
        jsr adv
        lda ($fb),y
        sta lenleft
        jsr adv
        lda fhtab,x
        sta fh_
        lda fltab,x
        sta fl_
        lda fh_
        lsr a
        lsr a
        lsr a
        lsr a
        sta bendh
        lda fh_
        asl a
        asl a
        asl a
        asl a
        sta tmpl
        lda fl_
        lsr a
        lsr a
        lsr a
        lsr a
        ora tmpl
        sta bendl
        lda #$40
        sta $d404
        lda fl_
        clc
        adc bendl
        sta $d400
        lda fh_
        adc bendh
        sta $d401
        lda #$41
        sta $d404
        lda #120
        sta cf
        jmp next

opchord: ldy #0
        lda ($fb),y
        sta tmpl
        jsr adv
        lda ($fb),y
        sta tmph
        jsr adv
        lda tmpl
        clc
        adc #36
        sta broot
        lda tmpl
        clc
        adc #48
        sta a0
        clc
        adc tmph
        sta a1
        lda a0
        clc
        adc #7
        sta a2
        lda a0
        clc
        adc #12
        sta a3
        lda #1
        sta acc
        sta stepcnt
        lda #0
        sta ss
        jmp next

opaccoff: lda #0
        sta acc
        lda #$40
        sta $d40b
        lda #$20
        sta $d412
        jmp next

opend:  lda #0
        sta run
        lda #$40
        sta $d404
        sta $d40b
        lda #$20
        sta $d412
        rts

step:   ldx ss
        lda bptab,x
        clc
        adc broot
        tay
        lda #$40
        sta $d40b
        lda fltab,y
        sta $d407
        lda fhtab,y
        sta $d408
        lda #$41
        sta $d40b
        lda aptab,x
        cmp #9
        beq snare
        tax
        lda a0,x
        tay
        lda #$20
        sta $d412
        lda fltab,y
        sta $d40e
        lda fhtab,y
        sta $d40f
        lda #$21
        sta $d412
        jmp stepx
snare:  lda #$80
        sta $d412
        lda #0
        sta $d40e
        lda #$46
        sta $d40f
        lda #$81
        sta $d412
stepx:  ldx ss
        inx
        txa
        and #3
        sta ss
        rts

stream:
