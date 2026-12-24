; ===========================================================================
; Lava lamp - five metaballs in real time. The field is worked out on a 20 x 12 grid (half cells) and drawn
; two cells wide and two high: per grid point the five balls add inv[distance squared], where the distance squared
; comes from a table of squares (dx and dy are measured in half cells, big balls and small balls use different
; tables), the sum goes through a table to a level of the ramp font. The balls move on sine waves of their own
; (smul7 scales them), the whole thing is double buffered, and every ~40 seconds a new palette takes over.
; Per pass the 20 sample columns of every ball (sx) are made once, per row the rows (dy), then per point the five
; balls are added with unrolled code (this part of the file was written by a script).
; Data: sin256, sqtab (128: 64 for big balls, 64 for small), inv (256), lut (256), lv_kind (5), lv_fx lv_fy
; (phase speeds), lv_ax lv_ay (amplitudes), lv_pals.
; ===========================================================================
lvt      = $34
lvh      = $35
acc      = $36
gy       = $37
gy2      = $38
gx       = $39
ox       = $3a
tdl2     = $3b            ; 2 bytes
bxx      = $3d            ; 5 bytes
byy      = $42            ; 5 bytes
dy0      = $47            ; 5 bytes
dy1      = $48
dy2      = $49
dy3      = $4a
dy4      = $4b
lpx      = $4c            ; 5 bytes
lpy      = $51            ; 5 bytes
lvpal    = $56
sxi      = $57
lvsv     = $58

fx_init
 jsr tx_init
 lda #0
 sta lvt
 sta lvh
 sta lvpal
 ldx #4
@i lda lv_px,x
 sta lpx,x
 lda lv_py,x
 sta lpy,x
 dex
 bpl @i
 jsr set_pal
 rts

set_pal
 lda lvpal
 asl
 asl
 tay
 lda lv_pals,y
 sta BGCOL
 sta BORDER
 lda lv_pals+1,y
 sta BG1
 lda lv_pals+2,y
 sta BG2
 lda lv_pals+3,y
 clc
 adc #8
 ldx #>COLRAM
 jsr fill1k
 rts

; the balls move
move
 ldx #4
@m lda lpx,x
 clc
 adc lv_fx,x
 sta lpx,x
 tay
 lda sin256,y
 stx lvsv
 pha
 lda lv_ax,x
 tax
 pla
 jsr smul7
 clc
 adc #20
 ldx lvsv
 sta bxx,x
 lda lpy,x
 clc
 adc lv_fy,x
 sta lpy,x
 tay
 lda sin256,y
 stx lvsv
 pha
 lda lv_ay,x
 tax
 pla
 jsr smul7
 clc
 adc #12
 ldx lvsv
 sta byy,x
 dex
 bpl @m
 rts

; the 20 columns of every ball
makesx
 lda #0
 sta sxi
 ldx #0
@b lda #0
 sta gx
@g lda gx
 asl
 sec
 sbc bxx,x
 bcs @p
 eor #$ff
 clc
 adc #1
@p clc
 adc lv_kind,x
 tay
 lda sqtab,y
 ldy sxi
 sta sxall,y
 inc sxi
 inc gx
 lda gx
 cmp #20
 bne @g
 inx
 cpx #5
 bne @b
 rts

fx_main
 jsr waitframe
 jsr tx_back
 inc lvt
 bne @np
 inc lvh
 lda lvh
 and #3
 bne @np
 inc lvpal
 lda lvpal
 cmp #LV_PALS
 bcc @pk
 lda #0
 sta lvpal
@pk jsr set_pal
@np jsr move
 jsr makesx
 lda #0
 sta gy
@row lda gy
 asl
 sta gy2
 ldx #4
@d lda gy2
 sec
 sbc byy,x
 bcs @pp
 eor #$ff
 clc
 adc #1
@pp clc
 adc lv_kind,x
 tay
 lda sqtab,y
 sta dy0,x
 dex
 bpl @d
 lda tdl
 clc
 adc #40
 sta tdl2
 lda tdl+1
 adc #0
 sta tdl2+1
 lda #0
 sta gx
 sta ox
@cell ldy gx
 lda sx0,y
 clc
 adc dy0
 bcs @z0
 tax
 lda inv,x
 jmp @s0
@z0 lda #0
@s0 sta acc
 lda sx1,y
 clc
 adc dy1
 bcs @s1
 tax
 lda inv,x
 adc acc
 sta acc
@s1
 lda sx2,y
 clc
 adc dy2
 bcs @s2
 tax
 lda inv,x
 adc acc
 sta acc
@s2
 lda sx3,y
 clc
 adc dy3
 bcs @s3
 tax
 lda inv,x
 adc acc
 sta acc
@s3
 lda sx4,y
 clc
 adc dy4
 bcs @s4
 tax
 lda inv,x
 adc acc
 sta acc
@s4 lda acc
 tax
 lda lut,x
 ldy ox
 sta (tdl),y
 sta (tdl2),y
 iny
 sta (tdl),y
 sta (tdl2),y
 inc gx
 lda ox
 clc
 adc #2
 sta ox
 cmp #40
 beq @rd
 jmp @cell
@rd lda tdl
 clc
 adc #80
 sta tdl
 bcc @r2
 inc tdl+1
@r2 inc gy
 lda gy
 cmp #12
 beq @fin
 jmp @row
@fin lda #1
 sta tready
 rts

sxall .dsb 100,0
sx0 = sxall
sx1 = sxall+20
sx2 = sxall+40
sx3 = sxall+60
sx4 = sxall+80
