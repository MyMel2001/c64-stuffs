; ===========================================================================
; Warp speed - WN stars with x, y, z flying towards the viewer; screen = x * inv(z).
; Near stars are bigger and white, far ones small and blue. Speed swells with a sine.
; Data: wp_inv (256 bytes, 256*K/z clamped to 255).
; ===========================================================================
wi       = $40
wz       = $41
wsp      = $42
wph      = $43
wsx      = $44
wsy      = $45

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 ldx #WN-1
@i jsr drand
 sta wp_x,x
 jsr drand
 sta wp_y,x
 jsr drand
 ora #$10
 sta wp_z,x
 lda #128
 sta wp_ox,x
 lda #96
 sta wp_oy,x
 lda #0
 sta wp_on,x
 dex
 bpl @i
 lda #1
 sta tcx
 lda #24
 sta tcy
 lda #<w_title
 sta tptr
 lda #>w_title
 sta tptr+1
 lda #$f0
 sta tcol
 jsr btext
 lda #0
 sta wph
 rts

fx_main
 ; speed 2..9 from a slow sine
 inc wph
 ldy wph
 lda sin256,y
 clc
 adc #128
 lsr
 lsr
 lsr
 lsr
 lsr
 clc
 adc #3
 sta wsp
 ldx #0
@s stx wi
 lda wp_on,x
 beq @new
 ; erase the old star (1 or 4 pixels)
 lda wp_ox,x
 sta px
 lda wp_oy,x
 sta py
 jsr plotx
 ldx wi
 lda wp_big,x
 beq @new
 inc px
 jsr plotx
 inc py
 jsr plotx
 dec px
 jsr plotx
@new ldx wi
 lda wp_z,x
 sec
 sbc wsp
 bcs @ok
 ; the star passed us: new random position far away
 jsr drand
 sta wp_x,x
 jsr drand
 sta wp_y,x
 lda #255
@ok sta wp_z,x
 sta wz
 tay
 lda wp_inv,y
 sta tmp3               ; scale
 lda wp_x,x
 ldx tmp3
 jsr smulk
 clc
 adc #128
 sta wsx
 ldx wi
 lda wp_y,x
 ldx tmp3
 jsr smulk
 clc
 adc #96
 sta wsy
 ; on screen?
 ldx wi
 lda wsy
 cmp #190
 bcs @off
 sta py
 lda wsx
 sta px
 sta wp_ox,x
 lda py
 sta wp_oy,x
 lda #1
 sta wp_on,x
 ; big when near
 lda wz
 cmp #70
 bcs @small
 lda #1
 sta wp_big,x
 jsr plotx
 inc px
 jsr plotx
 inc py
 jsr plotx
 dec px
 jsr plotx
 jmp @col
@small lda #0
 sta wp_big,x
 jsr plotx
@col ldx wi
 ldy wp_z,x
 lda wp_colt,y
 asl
 asl
 asl
 asl
 jsr setcell
 ldx wi
 jmp @next
@off ldx wi
 lda #0
 sta wp_on,x
 sta wp_big,x
 ; respawn it far away next frame
 lda #255
 sta wp_z,x
@next inx
 cpx #WN
 bne @s2
 jsr waitframe
 rts
@s2 jmp @s

wp_x .dsb WN,0
wp_y .dsb WN,0
wp_z .dsb WN,0
wp_ox .dsb WN,0
wp_oy .dsb WN,0
wp_on .dsb WN,0
wp_big .dsb WN,0

h_bot
 inc frame
 jsr mus_play
 rts
