; ===========================================================================
; Falling sand - a cellular automaton. The grid has 25 rows of 64 bytes (the cell for screen column c is at
; byte c+1, so every row has a wall on both sides, and row 24 is the floor), 0 = empty, 1-5 = a grain of that
; colour, 15 = wall. Every frame the rows are scanned from the bottom: a grain falls straight down if it can,
; otherwise it slides down to the left or right (the preferred side swaps every frame). Only the cells that change
; are written to the screen. Three spouts at the top move along sine waves and pour grains of changing colours
; over a field of pegs onto two funnels; every few hundred frames a trap door in the floor opens and the pile drains.
; Data: sand_col (colour of each grain type), fs_wr, fs_wc (wall cells, FS_WALLS of them), fs_hole1/2 (the trap door).
; ===========================================================================
gridb    = $c000
cr       = $34
nr       = $36
sr       = $38
sn       = $3a
cn       = $3c
ct       = $3e
cy       = $3f
fsd      = $40
frow     = $41
fst      = $42            ; 2 bytes
fe       = $44
ft       = $45

fx_init
 jsr tx_init
 ; clear the grid, 1600 bytes
 lda #0
 tay
 sta fst
 sta fst+1
 ldx #6
 lda #>gridb
 sta cr+1
 lda #0
 sta cr
@z sta (cr),y
 iny
 bne @z
 inc cr+1
 dex
 bne @z
 ldy #63
@z2 lda #0
 sta (cr),y
 dey
 bpl @z2
 ; side walls
 ldx #0
 lda #<gridb
 sta cr
 lda #>gridb
 sta cr+1
@sw ldy #0
 lda #15
 sta (cr),y
 ldy #41
 sta (cr),y
 lda cr
 clc
 adc #64
 sta cr
 bcc @sw2
 inc cr+1
@sw2 inx
 cpx #25
 bne @sw
 ; the walls and pegs
 ldx #FS_WALLS-1
@w lda fs_wr,x
 sta frow
 lda fs_wc,x
 sta cy
 jsr gridptr
 lda cy
 clc
 adc #1
 tay
 lda #15
 sta (cr),y
 ; screen: row*40 + col
 lda frow
 tay
 lda mulrow_l,y
 clc
 adc cy
 sta sr
 lda mulrow_h,y
 adc #>SCRA
 sta sr+1
 ldy #0
 lda #81
 sta (sr),y
 lda sr+1
 clc
 adc #>(COLRAM-SCRA)
 sta sr+1
 lda #12
 sta (sr),y
 dex
 bpl @w
 rts

; cr = gridb + frow*64
gridptr
 lda frow
 lsr
 lsr
 clc
 adc #>gridb
 sta cr+1
 lda frow
 and #3
 asl
 asl
 asl
 asl
 asl
 asl
 sta cr
 rts

fx_main
 jsr waitframe
 inc fst
 bne @a
 inc fst+1
@a jsr floor
 jsr spouts
 lda fst
 and #1
 sta fsd
 ; scan from the bottom row up
 lda #23
 sta frow
@row jsr rowptrs
 ldy #40
@c lda (cr),y
 beq @n
 jsr movecell
@n dey
 bne @c
 dec frow
 bpl @row
 rts

; the pointers of row frow: cr/nr (grid), sr/sn (screen, one column back), cn (colour of the row below)
rowptrs
 jsr gridptr
 lda cr
 sta nr
 lda cr+1
 sta nr+1
 lda nr
 clc
 adc #64
 sta nr
 bcc @1
 inc nr+1
@1 ldy frow
 lda mulrow_l,y
 sec
 sbc #1
 sta sr
 lda mulrow_h,y
 sbc #0
 clc
 adc #>SCRA
 sta sr+1
 lda frow
 cmp #23
 bne @n
 ; the row below the screen is not drawn - a scratch area takes the writes
 lda #<fs_dummy
 sta sn
 sta cn
 lda #>fs_dummy
 sta sn+1
 sta cn+1
 rts
@n lda sr
 clc
 adc #40
 sta sn
 lda sr+1
 adc #0
 sta sn+1
 lda sn
 sta cn
 lda sn+1
 clc
 adc #>(COLRAM-SCRA)
 sta cn+1
 rts

; one grain (type in A, column in Y) - falls or slips down
movecell
 cmp #15
 bcs @r
 sta ct
 sty cy
 lda (nr),y
 beq @fall
 lda fsd
 bne @r1
 dey
 lda (nr),y
 beq @fall
 iny
 iny
 lda (nr),y
 beq @fall
 bne @no
@r1 iny
 lda (nr),y
 beq @fall
 dey
 dey
 lda (nr),y
 beq @fall
@no ldy cy
@r rts
@fall lda ct
 sta (nr),y
 lda #160
 sta (sn),y
 ldx ct
 lda sand_col,x
 sta (cn),y
 ldy cy
 lda #0
 sta (cr),y
 lda #32
 sta (sr),y
 rts

; the floor (row 24): wall, except the trap door while it is open
floor
 lda #<(gridb+24*64)
 sta cr
 lda #>(gridb+24*64)
 sta cr+1
 lda fst+1
 and #3
 cmp #3
 bne @closed
 lda #0
 sta ft
 beq @fl
@closed lda #15
 sta ft
@fl ldy #40
@f lda #15
 cpy #FS_H1
 bcc @w
 cpy #FS_H2+1
 bcs @w
 lda ft
 beq @e
 lda #15
@w sta (cr),y
 dey
 bne @f
 rts
@e lda #0
 jmp @w

; three spouts pour grains into row 0
spouts
 lda fst
 and #1
 bne @no
 lda #0
 sta fe
@s lda fst
 ldx fe
 clc
 adc fs_ph,x
 asl
 ldx fe
 bne @m
 clc
 adc #0
@m tay
 lda sin256,y
 ; -8..7 columns
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 cmp #$80
 ror
 clc
 ldx fe
 adc fs_base,x
 clc
 adc #1
 tay
 lda gridb,y
 bne @x
 ; type: 1-5 by time and spout
 lda fst+1
 clc
 adc fe
 and #3
 clc
 adc #1
 ldx fe
 cpx #2
 bne @t
 lda #5
@t sta gridb,y
 lda #160
 sta SCRA-1,y
 ldx gridb,y
 lda sand_col,x
 sta COLRAM-1,y
@x inc fe
 lda fe
 cmp #3
 bne @s
@no rts

fs_dummy .dsb 48,0
