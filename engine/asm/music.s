; ===========================================================================
; SID music player - three voices, call mus_play once per frame
;
; The song data comes from a song file (written by engine/py/music.py) -
;   mus_tempo mus_starts_l/h  ins_* tables  arp_tab  mus_f* filter set up, and the streams
; Stream bytes - $00-$5f note, $60 rest, $61 tie, $80-$9f duration-1 in ticks,
;   $a0-$bf instrument, $c0-$df arpeggio type, $ff loop to the start
; Needs defs.s (zp0..zp7) and ftab.s (ftab_lo, ftab_hi).
; ===========================================================================
zp_o     = $14            ; SID register offset of the voice being worked on
zp_i     = $15            ; its instrument
zp4      = $16
zp5      = $17

mus_init
        lda #0
        ldx #24
@c      sta SIDBASE,x
        dex
        bpl @c
        ldx #2
@v      lda #1
        sta v_left,x
        sta v_dur,x
        lda #0
        sta v_ins,x
        sta v_arp,x
        sta v_on,x
        sta v_ph3,x
        sta v_gc,x
        lda mus_starts_l,x
        sta v_pl,x
        sta v_sl,x
        lda mus_starts_h,x
        sta v_ph,x
        sta v_sh,x
        dex
        bpl @v
        lda #0
        sta mus_c
        sta mus_fc
        lda mus_fres
        sta SIDBASE+23
        lda mus_fvol
        sta SIDBASE+24
        rts

mus_play
        lda #0
        sta mus_tick
        dec mus_c
        bpl @nt
        lda mus_tempo
        sec
        sbc #1
        sta mus_c
        inc mus_tick
@nt     ldx #2
@vl     lda mus_tick
        beq @fx
        dec v_left,x
        bne @fx
        jsr mus_read
@fx     jsr mus_fx
        dex
        bpl @vl
        inc mus_fc
        ; filter sweep - cutoff = base + triangle(frame >> shift)
        lda mus_fres
        beq @nf
        lda mus_fc
        ldy mus_fshift
        beq @f1
@fs     lsr
        dey
        bne @fs
@f1     and #63
        tay
        lda tri64,y
        clc
        adc mus_fbase
        sta SIDBASE+22
@nf     rts

; read stream events of voice X until a note or rest comes up
mus_read
        lda v_pl,x
        sta zp0
        lda v_ph,x
        sta zp1
        ldy #0
@nx     lda (zp0),y
        iny
        cmp #$ff
        bne @nf
        lda v_sl,x
        sta zp0
        lda v_sh,x
        sta zp1
        ldy #0
        jmp @nx
@nf     cmp #$80
        bcc @note
        cmp #$a0
        bcc @dur
        cmp #$c0
        bcc @ins
        and #$1f
        sta v_arp,x
        jmp @nx
@dur    and #$1f
        clc
        adc #1
        sta v_dur,x
        jmp @nx
@ins    and #$1f
        sta v_ins,x
        jmp @nx
@note   sta zp2             ; the note
        tya                 ; stream pointer moves on
        clc
        adc zp0
        sta v_pl,x
        lda zp1
        adc #0
        sta v_ph,x
        lda v_dur,x
        sta v_left,x
        sta zp3
        lda #0              ; gate frames = duration * tempo - 1
@m      clc
        adc mus_tempo
        dec zp3
        bne @m
        sec
        sbc #1
        sta v_gc,x
        lda vofs,x
        sta zp_o
        lda v_ins,x
        sta zp_i
        lda zp2
        cmp #$61
        beq @done           ; tie - keep playing
        cmp #$60
        bne @real
        lda v_ctrl,x        ; rest
        and #$fe
        sta v_ctrl,x
        ldy zp_o
        sta SIDBASE+4,y
        lda #0
        sta v_on,x
        sta v_gc,x
@done   rts
@real   sta v_note,x
        ldy zp_i
        lda ins_gate,y      ; short notes - cap the gate time
        beq @nog
        cmp v_gc,x
        bcs @nog
        sta v_gc,x
@nog    lda ins_ctrl,y
        sta v_ctrl,x
        lda ins_ad,y
        sta zp4
        lda ins_sr,y
        sta zp5
        lda #1
        sta v_on,x
        lda #0
        sta v_ph3,x
        ldy zp2
        lda ftab_lo,y
        sta v_fl,x
        lda ftab_hi,y
        sta v_fh,x
        ldy zp_o
        lda v_ctrl,x
        sta SIDBASE+4,y     ; gate off first, so the envelope restarts
        lda zp4
        sta SIDBASE+5,y
        lda zp5
        sta SIDBASE+6,y
        lda v_ctrl,x
        ora #1
        sta SIDBASE+4,y
        rts

; per frame work for voice X
mus_fx
        lda v_on,x
        bne @on
        rts
@on     lda vofs,x
        sta zp_o
        lda v_ins,x
        sta zp_i
        lda v_gc,x          ; gate
        beq @gd
        dec v_gc,x
        bne @gd
        ldy zp_o
        lda v_ctrl,x
        sta SIDBASE+4,y
@gd     ldy zp_i
        lda ins_slide,y
        bne @slide
        lda v_arp,x         ; arpeggio
        beq @na
        asl
        clc
        adc v_arp,x
        clc
        adc v_ph3,x
        tay
        lda arp_tab,y
        jmp @ap
@na     lda #0
@ap     clc
        adc v_note,x
        tay
        lda ftab_lo,y
        sta zp0
        lda ftab_hi,y
        sta zp1
        lda v_ph3,x
        clc
        adc #1
        cmp #3
        bcc @p1
        lda #0
@p1     sta v_ph3,x
        ldy zp_i            ; vibrato
        lda ins_vib,y
        beq @wf
        sta zp5
        lda mus_fc
        and #15
        tay
        lda vib_tab,y
        sta zp4
        bpl @vp
        lda #$ff
        bne @vq
@vp     lda #0
@vq     sta zp3
@vs     dec zp5
        beq @va
        asl zp4
        rol zp3
        jmp @vs
@va     lda zp0
        clc
        adc zp4
        sta zp0
        lda zp1
        adc zp3
        sta zp1
        jmp @wf
@slide  bmi @up             ; slide down by A per frame in the high byte
        sta zp2
        lda v_fh,x
        sec
        sbc zp2
        bcs @s1
        lda #1
@s1     sta v_fh,x
        jmp @s3
@up     and #$7f
        clc
        adc v_fh,x
        bcc @s2
        lda #$ff
@s2     sta v_fh,x
@s3     lda v_fl,x
        sta zp0
        lda v_fh,x
        sta zp1
@wf     ldy zp_o
        lda zp0
        sta SIDBASE,y
        lda zp1
        sta SIDBASE+1,y
        ldy zp_i            ; pulse width
        lda ins_pws,y
        beq @pc
        lda mus_fc
        clc
        adc vofs,x
        and #31
        tay
        lda tri32,y
        ldy zp_i
        clc
        adc ins_pwh,y
        jmp @pw
@pc     lda ins_pwh,y
@pw     ldy zp_o
        sta SIDBASE+3,y
        lda #0
        sta SIDBASE+2,y
        rts

vofs        .byt 0,7,14
tri32       .byt 0,1,2,3,4,5,6,7,8,7,6,5,4,3,2,1,0,1,2,3,4,5,6,7,8,7,6,5,4,3,2,1
tri64       .byt 0,2,4,6,8,10,12,14,16,18,20,22,24,26,28,30,32,34,36,38,40,42,44,46,48,50,52,54,56,58,60,62
            .byt 63,61,59,57,55,53,51,49,47,45,43,41,39,37,35,33,31,29,27,25,23,21,19,17,15,13,11,9,7,5,3,1
vib_tab     .byt 0,1,2,3,4,3,2,1,0,$ff,$fe,$fd,$fc,$fd,$fe,$ff
mus_tick    .byt 0
mus_c       .byt 0
mus_fc      .byt 0
v_pl        .dsb 3,0
v_ph        .dsb 3,0
v_sl        .dsb 3,0
v_sh        .dsb 3,0
v_left      .dsb 3,0
v_dur       .dsb 3,0
v_ins       .dsb 3,0
v_arp       .dsb 3,0
v_note      .dsb 3,0
v_gc        .dsb 3,0
v_ctrl      .dsb 3,0
v_fl        .dsb 3,0
v_fh        .dsb 3,0
v_on        .dsb 3,0
v_ph3       .dsb 3,0
