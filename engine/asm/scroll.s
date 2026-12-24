; ===========================================================================
; Smooth text scroller on one screen row (needs defines SCRROW, SCRSPD and SCRNORM, the normal $d016)
; The message is scr_msg - screen codes, ended by 0. Colours cycle through scr_col (32 bytes).
; scr_update runs once a frame in an IRQ before the row is drawn; scr_h1 runs just before
; the row (fine scroll, 38 columns) and scr_h2 just after it (back to normal).
; ===========================================================================
SCRADA = SCRA+SCRROW*40
SCRADB = SCRB+SCRROW*40
SCRCOL = COLRAM+SCRROW*40

scr_init
 SETW(msgp, scr_msg)
 lda #7
 sta scrx
 ldx #39
 lda #$20
@i sta SCRADA,x
 sta SCRADB,x
 dex
 bpl @i
 rts

scr_update
 lda scrx
 sec
 sbc #SCRSPD
 bcs @k
 adc #8
 sta scrx
 jsr scr_shift
 jmp @c
@k sta scrx
@c lda frame           ; colour cycle
 lsr
 and #31
 sta tmp5
 ldx #39
@cl txa
 clc
 adc tmp5
 and #31
 tay
 lda scr_col,y
 sta SCRCOL,x
 dex
 bpl @cl
 rts

scr_shift
 ldx #0
@s lda SCRADA+1,x
 sta SCRADA,x
 lda SCRADB+1,x
 sta SCRADB,x
 inx
 cpx #39
 bne @s
 ldy #0
 lda (msgp),y
 bne @ok
 SETW(msgp, scr_msg)
 lda (msgp),y
@ok sta SCRADA+39
 sta SCRADB+39
 INCW(msgp)
 rts

scr_h1
 lda scrx
 and #7
 sta VCTL2
 rts

scr_h2
 lda #SCRNORM
 sta VCTL2
 rts
