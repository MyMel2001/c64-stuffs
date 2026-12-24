; ===========================================================================
; Chaos game - a point jumps a fixed fraction of the way to a random corner, again and again.
; Defines: CH_MODES, PPF (points per frame), CH_FRAMES (frames per shape).
; Data (demo file): ch_n ch_k ch_x ch_y ch_c (per mode, 8 corners each), ch_tl/ch_th and the titles.
; ===========================================================================
ci       = $40
ck       = $41
cn       = $42
crule    = $48
cprev    = $4a
cmode    = $43
cur      = $44
ccx      = $45            ; current point
ccy      = $46
dcnt     = $47            ; 2 bytes
ptsl     = $49
cxs      = $50            ; 8 each
cys      = $58
ccs      = $60

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 lda #0
 sta cmode
 jsr new_mode
 rts

new_mode
 lda #$10
 ldx #>SCRA
 jsr fill1k
 jsr bmp_clear
 ldx cmode
 lda ch_r,x
 sta crule
 lda #0
 sta cprev
 lda ch_n,x
 sta cn
 lda ch_k,x
 sta ck
 ; copy the 8 corners
 txa
 asl
 asl
 asl
 tay
 ldx #0
@c lda ch_x,y
 sta cxs,x
 lda ch_y,y
 sta cys,x
 lda ch_c,y
 sta ccs,x
 iny
 inx
 cpx #8
 bne @c
 lda #128
 sta ccx
 lda #96
 sta ccy
 lda #0
 sta dcnt
 sta dcnt+1
 ; title
 ldx cmode
 lda ch_tl,x
 sta tptr
 lda ch_th,x
 sta tptr+1
 lda #24
 sta tcy
 lda #$f0
 sta tcol
 lda #1
 sta tcx
 jsr btext
 rts

fx_main
 ldx #PPF
@pt stx ptsl
@r jsr drand
 and #7
 cmp cn
 bcs @r
 sta ci
 ldx crule
 beq @ok2
 cpx #1
 bne @r2
 cmp cprev
 beq @r
 bne @ok2
@r2 ldx cprev        ; rule 2 - not the corner after the previous one
 inx
 cpx cn
 bcc @r3
 ldx #0
@r3 cpx ci
 beq @r
@ok2 lda ci
 sta cprev
 tay
 lda ccx
 sta cur
 lda cxs,y
 jsr mvto
 sta ccx
 ldy ci
 lda ccy
 sta cur
 lda cys,y
 jsr mvto
 sta ccy
 sta py
 lda ccx
 sta px
 jsr plots
 ldy ci
 lda ccs,y
 asl
 asl
 asl
 asl
 jsr setcell
 ldx ptsl
 dex
 bne @pt
 jsr waitframe
 inc dcnt
 bne @n
 inc dcnt+1
@n lda dcnt+1
 cmp #>CH_FRAMES
 bcc @ok
 bne @sw
 lda dcnt
 cmp #<CH_FRAMES
 bcc @ok
@sw inc cmode
 lda cmode
 cmp #CH_MODES
 bcc @m
 lda #0
 sta cmode
@m jsr new_mode
@ok rts

; move cur toward the target A by ck/256 of the distance, returns the new value in A
mvto
 sta mta
 cmp cur
 bcs @up
 lda cur
 sec
 sbc mta
 sta mta
 lda ck
 sta mtb
 jsr mul8u
 sta mrl
 lda cur
 sec
 sbc mrl
 rts
@up lda mta
 sec
 sbc cur
 sta mta
 lda ck
 sta mtb
 jsr mul8u
 clc
 adc cur
 rts

h_bot
 inc frame
 jsr mus_play
 rts
