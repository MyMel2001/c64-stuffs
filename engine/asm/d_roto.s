; ===========================================================================
; Rotozoom - a 16 x 16 texture of ramp font levels is rotated and zoomed over the screen in real time.
; The screen is 20 x 24 samples, each drawn into two cells. Per sample the texture position (8.8 fixed point,
; u and v) steps by (cos, sin) * zoom, per row by (-sin, cos) * zoom; the zoom and the centre follow sine waves
; and every 512 passes a new palette (BGCOL BG1 BG2 and the cell colour) takes over.
; Data: sin256 (needs the +64 cosine), rz_tex (256 levels), rz_pals (4 bytes each), RZ_PALS.
; ===========================================================================
sn       = $34
cs       = $35
zf       = $36
rzang    = $37
rzt      = $38
rzr      = $39
dux2     = $3a            ; 2 bytes each
dvx2     = $3c
duy      = $3e
dvy      = $40
ur       = $42
vr       = $44
ul       = $46
uh       = $47
vl       = $48
vh       = $49
cul      = $4a
cuh      = $4b
cvl      = $4c
cvh      = $4d
rzpal    = $4e
dux      = $4f            ; 2 bytes
dvx      = $51

fx_init
 jsr tx_init
 lda #0
 sta rzang
 sta rzt
 sta rzpal
 jsr set_pal
 rts

set_pal
 lda rzpal
 asl
 asl
 tay
 lda rz_pals,y
 sta BGCOL
 sta BORDER
 lda rz_pals+1,y
 sta BG1
 lda rz_pals+2,y
 sta BG2
 lda rz_pals+3,y
 clc
 adc #8
 ldx #>COLRAM
 jsr fill1k
 rts

; (A signed * X signed) >> 6 -> mrl / mrh
mulsh6
 jsr smul
 ldy #6
@s lda mrh
 cmp #$80
 ror mrh
 ror mrl
 dey
 bne @s
 rts

fx_main
 jsr waitframe
 jsr tx_back
 inc rzt
 bne @p
 ; every 256 passes
@p lda rzt
 bne @np
 inc rzpal
 lda rzpal
 cmp #RZ_PALS
 bcc @pk
 lda #0
 sta rzpal
@pk jsr set_pal
@np lda rzt
 and #1
 bne @na
 inc rzang
@na ; zoom: 80 + sin/2, at most 127
 lda rzt
 tay
 lda sin256,y
 cmp #$80
 ror
 clc
 adc #80
 cmp #127
 bcc @zk
 lda #127
@zk sta zf
 ; sin and cos of the angle
 ldy rzang
 lda sin256,y
 sta sn
 lda sin256+64,y
 sta cs
 lda cs
 ldx zf
 jsr mulsh6
 lda mrl
 sta dux
 lda mrh
 sta dux+1
 lda sn
 ldx zf
 jsr mulsh6
 lda mrl
 sta dvx
 lda mrh
 sta dvx+1
 ; per sample steps (two cells) and per row steps
 lda dux
 asl
 sta dux2
 lda dux+1
 rol
 sta dux2+1
 lda dvx
 asl
 sta dvx2
 lda dvx+1
 rol
 sta dvx2+1
 lda #0
 sec
 sbc dvx
 sta duy
 lda #0
 sbc dvx+1
 sta duy+1
 lda dux
 sta dvy
 lda dux+1
 sta dvy+1
 ; the centre wanders: u = sin(t*2)*2, v = sin(t*3+64)*2 in 8.8
 lda rzt
 asl
 tay
 lda sin256,y
 jsr sex2
 sta cuh
 stx cul
 lda rzt
 asl
 clc
 adc rzt
 clc
 adc #64
 tay
 lda sin256,y
 jsr sex2
 sta cvh
 stx cvl
 ; start of the first row = centre - 10 samples - 12 rows
 lda cul
 sta ur
 lda cuh
 sta ur+1
 lda cvl
 sta vr
 lda cvh
 sta vr+1
 ldx #10
@a lda ur
 sec
 sbc dux2
 sta ur
 lda ur+1
 sbc dux2+1
 sta ur+1
 lda vr
 sec
 sbc dvx2
 sta vr
 lda vr+1
 sbc dvx2+1
 sta vr+1
 dex
 bne @a
 ldx #12
@b lda ur
 sec
 sbc duy
 sta ur
 lda ur+1
 sbc duy+1
 sta ur+1
 lda vr
 sec
 sbc dvy
 sta vr
 lda vr+1
 sbc dvy+1
 sta vr+1
 dex
 bne @b
 lda #24
 sta rzr
@row lda ur
 sta ul
 lda ur+1
 sta uh
 lda vr
 sta vl
 lda vr+1
 sta vh
 ldy #0
@c lda ul
 clc
 adc dux2
 sta ul
 lda uh
 adc dux2+1
 sta uh
 lda vl
 clc
 adc dvx2
 sta vl
 lda vh
 adc dvx2+1
 sta vh
 asl
 asl
 asl
 asl
 sta tmp0
 lda uh
 and #15
 ora tmp0
 tax
 lda rz_tex,x
 sta (tdl),y
 iny
 sta (tdl),y
 iny
 cpy #40
 bne @c
 lda ur
 clc
 adc duy
 sta ur
 lda ur+1
 adc duy+1
 sta ur+1
 lda vr
 clc
 adc dvy
 sta vr
 lda vr+1
 adc dvy+1
 sta vr+1
 jsr tx_next
 dec rzr
 bne @row
 lda #1
 sta tready
 rts

; A signed (-127..127) -> X = A*4 low byte, A = high byte of A*4 (sign extended): an 8.8 number of +-2 texels
sex2
 sta tmp1
 asl
 asl
 tax
 lda tmp1
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 rts
