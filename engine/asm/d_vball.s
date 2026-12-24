; ===========================================================================
; Vector balls - 8 sprite balls on the corners of a 3D shape that turns and morphs into the next shape.
; Every ball is rotated about two axes with signed multiplies; the nearest ball gets sprite 0 (in front),
; balls in the front half are doubled in size. Shapes come from vb_shape (8 balls x 3 coordinates, signed).
; Defines VB_SHAPES, VB_FRAMES. Data: vb_shape, vb_col (8 sprite colours), sin256 (320 entries), sprite 0 = ball.
; ===========================================================================
vi       = $40
vax      = $41
vay      = $42
vsh      = $43
vcnt     = $44            ; 2 bytes
vsx      = $46
vcos     = $47
vsin     = $48
vcos2    = $49
vsin2    = $4a
vtmp     = $4b
vcur     = $4f
vrank    = $4c
vxc      = $4d            ; x 16 bit scratch: $4d/$4e
vvx      = $50            ; current coordinates, 8 each (signed): x $50, y $58, z $60
vvy      = $58
vvz      = $60
vrx      = $68            ; rotated: x $68, y $70, z $78
vry      = $70
vrz      = $78
shx      = $80            ; sprite shadow: x low (8), y (8), colour (8) at $80, $88, $90
shy      = $88
shc      = $90
shmsb    = $98
shexp    = $99

fx_init
 jsr bd_init
 ; the balls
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
 ; the first shape directly
 lda #0
 sta vsh
 sta vcnt
 sta vcnt+1
 sta vax
 sta vay
 ldx #7
@s lda vb_shape,x
 sta vvx,x
 txa
 clc
 adc #8
 tay
 lda vb_shape,y
 sta vvy,x
 txa
 clc
 adc #16
 tay
 lda vb_shape,y
 sta vvz,x
 dex
 bpl @s
 rts

fx_main
 jsr waitframe
 ; time for the next shape?
 inc vcnt
 bne @t
 inc vcnt+1
@t lda vcnt+1
 cmp #>VB_FRAMES
 bcc @mo
 bne @sw
 lda vcnt
 cmp #<VB_FRAMES
 bcc @mo
@sw lda #0
 sta vcnt
 sta vcnt+1
 inc vsh
 lda vsh
 cmp #VB_SHAPES
 bcc @mo
 lda #0
 sta vsh
@mo ; morph the coordinates towards the shape (an eighth of the way each frame)
 lda vsh
 asl
 asl
 asl
 sta vtmp               ; shape * 8
 asl
 clc
 adc vtmp               ; shape * 24
 sta vtmp
 ldx #7
@m stx vi
 txa
 clc
 adc vtmp
 tay
 lda vvx,x
 sta vcur
 lda vb_shape,y
 jsr morph
 ldx vi
 sta vvx,x
 lda vtmp
 clc
 adc #8
 sta vsx
 txa
 clc
 adc vsx
 tay
 lda vvy,x
 sta vcur
 lda vb_shape,y
 jsr morph
 ldx vi
 sta vvy,x
 lda vtmp
 clc
 adc #16
 sta vsx
 txa
 clc
 adc vsx
 tay
 lda vvz,x
 sta vcur
 lda vb_shape,y
 jsr morph
 ldx vi
 sta vvz,x
 ldx vi
 dex
 bpl @m
 ; angles
 inc vax
 lda frame
 and #1
 clc
 adc vay
 sta vay
 inc vay
 ; sine and cosine of both angles
 ldy vay
 lda sin256,y
 sta vsin
 lda sin256+64,y
 sta vcos
 ldy vax
 lda sin256,y
 sta vsin2
 lda sin256+64,y
 sta vcos2
 ldx #7
@r stx vi
 ; x1 = (x c + z s)/128 ; z1 = (z c - x s)/128   (turn about the y axis)
 lda vvx,x
 ldx vcos
 jsr smul7
 sta vtmp
 ldx vi
 lda vvz,x
 ldx vsin
 jsr smul7
 clc
 adc vtmp
 ldx vi
 sta vrx,x
 lda vvz,x
 ldx vcos
 jsr smul7
 sta vtmp
 ldx vi
 lda vvx,x
 ldx vsin
 jsr smul7
 sta vsx
 lda vtmp
 sec
 sbc vsx
 ldx vi
 sta vrz,x
 ; y2 = (y c2 - z1 s2)/128 ; z2 = (y s2 + z1 c2)/128   (turn about the x axis)
 lda vvy,x
 ldx vcos2
 jsr smul7
 sta vtmp
 ldx vi
 lda vrz,x
 ldx vsin2
 jsr smul7
 sta vsx
 lda vtmp
 sec
 sbc vsx
 ldx vi
 sta vry,x
 lda vvy,x
 ldx vsin2
 jsr smul7
 sta vtmp
 ldx vi
 lda vrz,x
 ldx vcos2
 jsr smul7
 clc
 adc vtmp
 ldx vi
 sta vrz,x
 dex
 bpl @r
 ; rank by depth (the nearest, the highest z, is sprite 0) and fill the shadow registers
 lda #0
 sta shmsb
 sta shexp
 ldx #7
@k stx vi
 lda #0
 sta vrank
 ldy #7
@c cpy vi
 beq @nc
 lda vrz,y
 sec
 sbc vrz,x              ; z[y] - z[x]
 beq @tie
 bvc @nv
 eor #$80
@nv bmi @nc            ; z[y] < z[x]
 inc vrank
 jmp @nc
@tie cpy vi
 bcs @nc
 inc vrank
@nc dey
 bpl @c
 ; the ball vi goes to sprite vrank
 ldy vrank
 lda vrz,x
 bmi @small
 ; near: doubled, centre 24 pixels from the corner
 lda shexp
 ora bit8,y
 sta shexp
 lda #24
 bne @off
@small lda #12
@off sta vtmp
 ; x = 184 + x - off  (9 bits)
 lda vrx,x
 clc
 adc #184
 sta vxc
 lda #0
 adc #0
 sta vxc+1
 lda vrx,x
 bpl @xp
 dec vxc+1              ; negative offset: undo the carry
@xp lda vxc
 sec
 sbc vtmp
 sta vxc
 lda vxc+1
 sbc #0
 sta vxc+1
 lda vxc
 sta shx,y
 lda vxc+1
 and #1
 beq @nm
 lda shmsb
 ora bit8,y
 sta shmsb
@nm lda vry,x
 clc
 adc #150
 sec
 sbc vtmp
 sta shy,y
 lda vb_col,x
 sta shc,y
 ldx vi
 dex
 bmi @kd
 jmp @k
@kd rts

; A = target, vcur = current -> A = current + (target - current) / 8, at least one step
morph
 cmp #$80
 ror
 sta tmp0
 lda vcur
 cmp #$80
 ror
 sta tmp1
 lda tmp0
 sec
 sbc tmp1               ; (t - c) / 2
 sta tmp2
 cmp #$80
 ror
 cmp #$80
 ror                    ; / 8 in all
 bne @st
 lda tmp2               ; no step: move by one towards the target if there is a difference
 beq @same
 bmi @dn
 lda #1
 bne @st
@dn lda #$ff
@st clc
 adc vcur
 rts
@same lda vcur
 rts

bit8 .byt 1,2,4,8,16,32,64,128

; copy the shadow registers to the VIC
spr_irq
 ldx #7
@s txa
 asl
 tay
 lda shx,x
 sta SPRX,y
 lda shy,x
 sta SPRX+1,y
 lda shc,x
 sta SPRCOL,x
 dex
 bpl @s
 lda shmsb
 sta SPRXMSB
 lda shexp
 sta SPRXEX
 sta SPRYEX
 rts
