; ===========================================================================
; Ball collider - 8 sprite balls bounce in a box. Positions are 16 bit in 1/16 pixel, velocities are signed
; bytes (1/16 pixel a frame) with gravity that turns every GFRAMES frames. Balls bounce off the walls with a little
; loss and exchange their speed on the axis of impact when two of them touch (a software test); the VIC-II
; sprite collision register ($d01e) makes every touching ball flash white.
; Data: bn_x0 bn_y0 (start positions as high bytes, 8), bn_vx bn_vy (start speeds), bn_col (8), gdx gdy (4),
; sprite 0 = ball.
; ===========================================================================
bi       = $40
bj       = $41
dxl      = $42
dxh      = $43
dyl      = $44
dyh      = $45
axl      = $46            ; |dx|, |dy|
axh      = $47
ayl      = $48
ayh      = $49
gx       = $4a
gy       = $4b
gtl      = $4c            ; 2 bytes
gdir     = $4e
vt       = $4f
bxl      = $50
bxh      = $58
byl      = $60
byh      = $68
bvx      = $70
bvy      = $78
bfl      = $80
msbacc   = $88

BXMIN    = 56*16
BXMAX    = 288*16
BYMIN    = 90*16
BYMAX    = 205*16

fx_init
 jsr bd_init
 lda #64
 ldx #7
@p sta SCRA+$3f8,x
 dex
 bpl @p
 lda #$ff
 sta SPRMC
 sta SPREN
 lda #0
 sta SPRPRI
 lda #11
 sta SPRMC0
 lda #1
 sta SPRMC1
 ldx #7
@i lda bn_x0,x
 sta bxh,x
 lda #0
 sta bxl,x
 lda bn_y0,x
 sta byh,x
 lda #0
 sta byl,x
 lda bn_vx,x
 sta bvx,x
 lda bn_vy,x
 sta bvy,x
 lda #0
 sta bfl,x
 dex
 bpl @i
 lda #0
 sta gx
 sta gdir
 lda #2
 sta gy
 lda #0
 sta gtl
 sta gtl+1
 rts

fx_main
 jsr waitframe
 ; turn the gravity
 inc gtl
 bne @g
 inc gtl+1
@g lda gtl+1
 cmp #>GFRAMES
 bcc @gm
 lda gtl
 cmp #<GFRAMES
 bcc @gm
 lda #0
 sta gtl
 sta gtl+1
 inc gdir
 lda gdir
 and #3
 sta gdir
 tax
 lda gdx,x
 sta gx
 lda gdy,x
 sta gy
 ; and a kick for everyone
 ldx #7
@k jsr drand
 and #31
 sec
 sbc #16
 clc
 adc bvx,x
 bvs @k1
 sta bvx,x
@k1 jsr drand
 and #31
 sec
 sbc #16
 clc
 adc bvy,x
 bvs @k2
 sta bvy,x
@k2 dex
 bpl @k
@gm ldx #7
@b stx bi
 ; gravity
 lda bvx,x
 clc
 adc gx
 bvs @n1
 sta bvx,x
@n1 lda bvy,x
 clc
 adc gy
 bvs @n2
 sta bvy,x
@n2 ; x += vx
 ldy #0
 lda bvx,x
 bpl @pxp
 ldy #$ff
@pxp clc
 adc bxl,x
 sta bxl,x
 tya
 adc bxh,x
 sta bxh,x
 ; y += vy
 ldy #0
 lda bvy,x
 bpl @pyp
 ldy #$ff
@pyp clc
 adc byl,x
 sta byl,x
 tya
 adc byh,x
 sta byh,x
 ; walls
 lda bxh,x
 cmp #>BXMIN
 bcc @wl
 bne @wr
 lda bxl,x
 cmp #<BXMIN
 bcs @wr
@wl lda #<BXMIN
 sta bxl,x
 lda #>BXMIN
 sta bxh,x
 lda bvx,x
 jsr refl
 sta bvx,x
 jmp @wy
@wr lda bxh,x
 cmp #>BXMAX
 bcc @wy
 bne @wr2
 lda bxl,x
 cmp #<BXMAX
 bcc @wy
@wr2 lda #<BXMAX
 sta bxl,x
 lda #>BXMAX
 sta bxh,x
 lda bvx,x
 jsr refl
 sta bvx,x
@wy lda byh,x
 cmp #>BYMIN
 bcc @wt
 bne @wb
 lda byl,x
 cmp #<BYMIN
 bcs @wb
@wt lda #<BYMIN
 sta byl,x
 lda #>BYMIN
 sta byh,x
 lda bvy,x
 jsr refl
 sta bvy,x
 jmp @wd
@wb lda byh,x
 cmp #>BYMAX
 bcc @wd
 bne @wb2
 lda byl,x
 cmp #<BYMAX
 bcc @wd
@wb2 lda #<BYMAX
 sta byl,x
 lda #>BYMAX
 sta byh,x
 lda bvy,x
 jsr refl
 sta bvy,x
@wd ldx bi
 dex
 bmi @pairs
 jmp @b

; ---- every pair of balls
@pairs
 lda #0
 sta bi
@pi lda bi
 clc
 adc #1
 sta bj
@pj ldx bi
 ldy bj
 lda bxl,x
 sec
 sbc bxl,y
 sta dxl
 sta axl
 lda bxh,x
 sbc bxh,y
 sta dxh
 sta axh
 bpl @ax
 lda #0
 sec
 sbc axl
 sta axl
 lda #0
 sbc axh
 sta axh
@ax lda byl,x
 sec
 sbc byl,y
 sta dyl
 sta ayl
 lda byh,x
 sbc byh,y
 sta dyh
 sta ayh
 bpl @ay
 lda #0
 sec
 sbc ayl
 sta ayl
 lda #0
 sbc ayh
 sta ayh
@ay ; near? |dx| < 22 px (352), |dy| < 21 px (336)
 lda axh
 cmp #2
 bcs @far
 cmp #1
 bne @nx
 lda axl
 cmp #$60
 bcs @far
@nx lda ayh
 cmp #2
 bcs @far
 cmp #1
 bne @ny
 lda ayl
 cmp #$50
 bcc @ny
@far jmp @next
@ny ; touching: the larger distance is the axis of impact
 lda axh
 cmp ayh
 bcc @yaxis
 bne @xaxis
 lda axl
 cmp ayl
 bcc @yaxis
@xaxis lda dxh
 bmi @xneg
 lda bvx,x              ; dx > 0: i is on the right, approaching if vx[i] < vx[j]
 sec
 sbc bvx,y
 bvc @xv1
 eor #$80
@xv1 bmi @swapx
 jmp @next
@xneg lda bvx,y         ; i is on the left: approaching if vx[j] < vx[i]
 sec
 sbc bvx,x
 bvc @xv2
 eor #$80
@xv2 bmi @swapx
 jmp @next
@swapx lda bvx,x
 pha
 lda bvx,y
 sta bvx,x
 pla
 sta bvx,y
 jmp @flash
@yaxis lda dyh
 bmi @yneg
 lda bvy,x
 sec
 sbc bvy,y
 bvc @yv1
 eor #$80
@yv1 bmi @swapy
 jmp @next
@yneg lda bvy,y
 sec
 sbc bvy,x
 bvc @yv2
 eor #$80
@yv2 bmi @swapy
 jmp @next
@swapy lda bvy,x
 pha
 lda bvy,y
 sta bvy,x
 pla
 sta bvy,y
@flash lda #7
 sta bfl,x
 sta bfl,y
@next inc bj
 lda bj
 cmp #8
 bcs @pe
 jmp @pj
@pe inc bi
 lda bi
 cmp #7
 bcs @hw
 jmp @pi
@hw ; the sprite collision register - balls that touch flash
 lda $d01e
 sta vt
 ldx #0
@h lsr vt
 bcc @h2
 lda #2
 sta bfl,x
@h2 inx
 cpx #8
 bne @h
 ; count the flashes down
 ldx #7
@c lda bfl,x
 beq @c2
 dec bfl,x
@c2 dex
 bpl @c
 rts

; A = -(A * 7 / 8): the bounce, with a little loss
refl
 sta vt
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 sta tmp0
 lda vt
 sec
 sbc tmp0
 eor #$ff
 clc
 adc #1
 rts

spr_irq
 lda #0
 sta msbacc
 ldx #7
@s txa
 asl
 tay
 lda bxl,x
 lsr
 lsr
 lsr
 lsr
 sta vt
 lda bxh,x
 asl
 asl
 asl
 asl
 ora vt
 sta SPRX,y
 lda byl,x
 lsr
 lsr
 lsr
 lsr
 sta vt
 lda byh,x
 asl
 asl
 asl
 asl
 ora vt
 sta SPRX+1,y
 lda bxh,x
 and #$10
 beq @nm
 lda msbacc
 ora bit8,x
 sta msbacc
@nm lda bfl,x
 beq @nc
 lda #1
 bne @sc
@nc lda bn_col,x
@sc sta SPRCOL,x
 dex
 bpl @s
 lda msbacc
 sta SPRXMSB
 rts

bit8 .byt 1,2,4,8,16,32,64,128
