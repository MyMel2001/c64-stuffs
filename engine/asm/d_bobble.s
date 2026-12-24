; ===========================================================================
; Bobbing letters - eight double size sprite letters on sine waves. The message changes now and then:
; the letters fly off to the right, get new shapes, and ease back into the line (positions are 16 bit,
; 1/16 pixel; every frame a letter moves an eighth of the way to its target).
; Defines BL_MSGS, BL_HOLD. Data: bl_msg (8 sprite blocks per message), bl_bx (the x of each letter, lo/hi
; bl_bxl bl_bxh in pixels), bl_col (16 colours), sin256, the glyph sprites (sp_data).
; ===========================================================================
bi       = $40
bph      = $41
bst      = $42            ; 0 hold, 1 fly off
btm      = $43            ; 2 bytes
bmsg     = $45
bt       = $46            ; scratch
bth      = $47
bdl      = $48
bdh      = $49
vt       = $4a
msbacc   = $4b
pxl      = $50            ; positions x16: lo $50.., hi $58..; y: $60, $68
pxh      = $58
pyl      = $60
pyh      = $68
sht      = $70

fx_init
 jsr bd_init
 lda #$ff
 sta SPREN
 sta SPRXEX
 sta SPRYEX
 lda #0
 sta SPRMC
 sta SPRPRI
 sta bst
 sta bmsg
 sta bph
 sta btm
 sta btm+1
 jsr set_msg
 ; start offscreen to the right
 ldx #7
@i lda #$80
 sta pxl,x
 lda #$1c
 sta pxh,x
 lda #0
 sta pyl,x
 lda #$09
 sta pyh,x
 dex
 bpl @i
 rts

set_msg
 lda bmsg
 asl
 asl
 asl
 tay
 ldx #0
@m lda bl_msg,y
 sta SCRA+$3f8,x
 iny
 inx
 cpx #8
 bne @m
 rts

fx_main
 jsr waitframe
 inc bph
 ; the state timer
 inc btm
 bne @t
 inc btm+1
@t lda bst
 bne @fly
 lda btm+1
 cmp #>BL_HOLD
 bcc @go
 lda btm
 cmp #<BL_HOLD
 bcc @go
 lda #1
 sta bst
 lda #0
 sta btm
 sta btm+1
 beq @go
@fly lda btm
 cmp #48
 bcc @go
 lda #0
 sta bst
 sta btm
 sta btm+1
 inc bmsg
 lda bmsg
 cmp #BL_MSGS
 bcc @nm
 lda #0
 sta bmsg
@nm jsr set_msg
@go ldx #7
@l stx bi
 lda bst
 bne @offs
 ; target x = bl_bx + wave
 lda bph
 asl
 clc
 adc bl_ph,x
 tay
 lda sin256,y
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror                    ; /32 signed
 sta bt
 ldy #0
 bpl @px
 ldy #$ff
@px lda bt
 bpl @px2
 ldy #$ff
@px2 lda bl_bxl,x
 clc
 adc bt
 sta bt
 lda bl_bxh,x
 sty vt
 adc vt
 sta bth
 ; target y = 136 + sin(bph*2 + i*28)/4 + sin(bph*3 - i*40)/16
 lda bph
 asl
 clc
 adc bl_ph2,x
 tay
 lda sin256,y
 cmp #$80
 ror
 cmp #$80
 ror
 sta vt
 lda bph
 asl
 clc
 adc bph
 sec
 sbc bl_ph3,x
 tay
 lda sin256,y
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 adc vt
 clc
 adc #136
 sta bdl                ; target y (8 bit)
 lda #0
 sta bdh
 jmp @ease
@offs lda bl_bxl,x
 clc
 adc #<400
 sta bt
 lda #>400
 sta bth
 lda bl_fy,x
 sta bdl
 lda #0
 sta bdh
@ease ; target x -> x16
 ldx bi
 asl bt
 rol bth
 asl bt
 rol bth
 asl bt
 rol bth
 asl bt
 rol bth
 ; ease the x position: p += (t - p) / 8
 lda bt
 sec
 sbc pxl,x
 sta sht
 lda bth
 sbc pxh,x
 jsr asr3
 pha
 lda sht
 clc
 adc pxl,x
 sta pxl,x
 pla
 adc pxh,x
 sta pxh,x
 ; y: target << 4
 asl bdl
 rol bdh
 asl bdl
 rol bdh
 asl bdl
 rol bdh
 asl bdl
 rol bdh
 lda bdl
 sec
 sbc pyl,x
 sta sht
 lda bdh
 sbc pyh,x
 jsr asr3
 pha
 lda sht
 clc
 adc pyl,x
 sta pyl,x
 pla
 adc pyh,x
 sta pyh,x
 ldx bi
 dex
 bmi @done
 jmp @l
@done rts

; (A:sht) >> 3 arithmetic -> A high, sht low
asr3
 ldy #3
@a cmp #$80
 ror
 ror sht
 dey
 bne @a
 rts

spr_irq
 lda #0
 sta msbacc
 ldx #7
@s txa
 asl
 tay
 lda pxl,x
 lsr
 lsr
 lsr
 lsr
 sta vt
 lda pxh,x
 asl
 asl
 asl
 asl
 ora vt
 sta SPRX,y
 lda pyl,x
 lsr
 lsr
 lsr
 lsr
 sta vt
 lda pyh,x
 asl
 asl
 asl
 asl
 ora vt
 sta SPRX+1,y
 lda pxh,x
 and #$10
 beq @nm
 lda msbacc
 ora bit8,x
 sta msbacc
@nm lda frame
 lsr
 sta vt
 txa
 asl
 clc
 adc vt
 and #15
 tay
 lda bl_col,y
 sta SPRCOL,x
 dex
 bpl @s
 lda msbacc
 sta SPRXMSB
 rts

bit8 .byt 1,2,4,8,16,32,64,128
