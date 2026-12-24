; ===========================================================================
; Snowfall - 16 snowflakes on 8 hardware sprites (a sprite multiplexer). The flakes are kept sorted by y; sprites 0-7
; show the upper eight, and as soon as sprite k has finished its flake a raster interrupt gives it flake k+8.
; The raster lines of those eight interrupts are worked out every frame (irq_ln 0-7); the chain is
; mux0..mux7, scroller (242), top of frame (252).
; Flake f has a sprite shape (0 small, 1 medium, 2 big - they fall at different speeds), x and y in 1/16 pixel.
; Data: sin256, fl_x0 (start x high bytes), fl_y0, fl_sh (shape of each flake), fl_ph (sway phases), fl_spd (speed per
; shape), fl_col (colour per shape), sprite shapes at sp_data (blocks 64-66).
; ===========================================================================
fi       = $40
fj       = $41
fkey     = $42
fsv      = $43
fvt      = $44
fk       = $45
fready   = $46
fwind    = $47
fln      = $48

fx_init
 jsr bd_init
 lda #$ff
 sta SPREN
 lda #0
 sta SPRMC
 sta SPRPRI
 sta SPRXEX
 sta SPRYEX
 sta SPRXMSB
 sta fready
 ldx #15
@i lda fl_x0,x
 sta fxh,x
 lda #0
 sta fxl,x
 lda fl_y0,x
 sta fyh,x
 lda #0
 sta fyl,x
 txa
 sta ord,x
 dex
 bpl @i
 jsr build
 jsr commit
 rts

fx_main
 jsr waitframe
 ; wind: a slow sine
 lda frame
 lsr
 lsr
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
 sta fwind
 ldx #15
@f stx fi
 ; sway
 lda frame
 asl
 clc
 adc fl_ph,x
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
 ror                    ; / 32
 clc
 adc fwind
 sta fvt
 ldy #0
 bpl @sp
 ldy #$ff
@sp lda fvt
 bpl @sq
 ldy #$ff
@sq clc
 adc fxl,x
 sta fxl,x
 tya
 adc fxh,x
 sta fxh,x
 ; keep x on the screen: 0-22 (about 8 to 360 pixels)
 cmp #23
 bcc @xo
 cmp #240
 bcs @xlo
 lda #0
 sta fxh,x
 beq @xo
@xlo lda #22
 sta fxh,x
@xo ; fall
 ldy fl_sh,x
 lda fl_spd,y
 clc
 adc fyl,x
 sta fyl,x
 bcc @yo
 inc fyh,x
@yo lda fyh,x
 cmp #224
 bcc @nx
 ; a new flake at the top, in a new place
 lda #26
 sta fyh,x
 jsr drand
 and #15
 clc
 adc #4
 sta fxh,x
@nx ldx fi
 dex
 bpl @f
 jsr sortflakes
 jsr build
 lda #1
 sta fready
 rts

; insertion sort of ord[] by the y of the flakes
sortflakes
 ldx #1
@i stx fi
 lda ord,x
 sta fsv
 tay
 lda fyh,y
 sta fkey
 ldy fi
@c cpy #0
 beq @put
 lda ord-1,y
 tax
 lda fyh,x
 cmp fkey
 bcc @put
 beq @put
 lda ord-1,y
 sta ord,y
 dey
 bne @c
@put lda fsv
 sta ord,y
 ldx fi
 inx
 cpx #16
 bne @i
 rts

; the shadow registers (sorted order) and the interrupt lines
build
 ldx #0
@b stx fi
 ldy ord,x
 ; x pixel = x16 / 16, bit 8 in nm
 lda fxl,y
 lsr
 lsr
 lsr
 lsr
 sta fvt
 lda fxh,y
 asl
 asl
 asl
 asl
 ora fvt
 sta nxl,x
 lda fxh,y
 lsr
 lsr
 lsr
 lsr
 and #1
 sta nm,x
 lda fyh,y
 sta ny,x
 lda fl_sh,y
 sta fvt
 clc
 adc #64
 sta np,x
 ldy fvt
 lda fl_col,y
 sta nc,x
 inx
 cpx #16
 bne @b
 ; interrupt lines: sprite k is free 22 lines after its flake started; at least 3 lines apart, at most 238
 lda #30
 sta fln
 ldx #0
@l lda ny,x
 clc
 adc #22
 cmp #238
 bcc @l1
 lda #238
@l1 cmp fln
 bcs @l2
 lda fln
@l2 sta nl,x
 clc
 adc #3
 sta fln
 inx
 cpx #8
 bne @l
 rts

; copy the shadows to the live registers (every frame, from the interrupt at the top of the frame)
commit
 ldx #15
@c lda nxl,x
 sta lxl,x
 lda nm,x
 sta lm,x
 lda ny,x
 sta ly,x
 lda np,x
 sta lp,x
 lda nc,x
 sta lc,x
 dex
 bpl @c
 ldx #7
@d lda nl,x
 sta irq_ln,x
 dex
 bpl @d
 rts

spr_irq
 lda fready
 beq @p1
 jsr commit
 lda #0
 sta fready
@p1 ldx #7
@s stx fk
 txa
 tay
 jsr setspr
 ldx fk
 dex
 bpl @s
 rts

; the multiplexer interrupt: sprite k (the chain index) gets flake k+8
mux_irq
 lda irq_i
 sta fk
 clc
 adc #8
 tay
setspr
 lda fk
 asl
 tax
 lda lxl,y
 sta SPRX,x
 lda ly,y
 sta SPRX+1,x
 ldx fk
 lda lp,y
 sta SCRA+$3f8,x
 lda lc,y
 sta SPRCOL,x
 lda bit8,x
 eor #$ff
 and SPRXMSB
 sta SPRXMSB
 lda lm,y
 beq @e
 lda SPRXMSB
 ora bit8,x
 sta SPRXMSB
@e rts

bit8 .byt 1,2,4,8,16,32,64,128
ord  .dsb 16,0
fxl  .dsb 16,0
fxh  .dsb 16,0
fyl  .dsb 16,0
fyh  .dsb 16,0
nxl  .dsb 16,0
nm   .dsb 16,0
ny   .dsb 16,0
np   .dsb 16,0
nc   .dsb 16,0
lxl  .dsb 16,0
lm   .dsb 16,0
ly   .dsb 16,0
lp   .dsb 16,0
lc   .dsb 16,0
nl   .dsb 8,0
