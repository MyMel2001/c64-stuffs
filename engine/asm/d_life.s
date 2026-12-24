; ===========================================================================
; Life bloom - Conway's Game of Life on a 40 x 24 torus, with glowing trails. Two grids of 26 rows of 64 bytes
; (cell column c is at byte c+1; the extra rows and columns hold copies of the opposite edge, which is what makes
; the world wrap) are played against each other. Per cell the eight neighbours are added through nine row
; pointers; a table says whether the cell lives. A cell that is born lights up in a colour that depends on its row
; and the generation, and when it dies its level on the ramp font falls away over a dozen generations - only the
; cells that change are written to the screen. A new random soup is seeded when little has changed for a while.
; Data: life_pal (8 colours), hdec (256), surv/birth (9 each), off_l/off_h (9 pointer offsets), mulrow_l/h.
; ===========================================================================
gridA    = $8000
gridB    = $8700
gridH    = $8e00
n0       = $34            ; nine row pointers (n4 is the cell itself)
o        = $46
sp       = $48
cp       = $4a
hp       = $4c
gb       = $4e
gn       = $50
frow     = $52
chg      = $53            ; 2 bytes
quiet    = $55
gen      = $56            ; 2 bytes
bcol     = $58
pb       = $59            ; 2 bytes
sel      = $5b
sc       = $5c
dcol     = $5d

fx_init
 jsr tx_init
 lda #0
 sta gen
 sta gen+1
 sta quiet
 sta sel
 ; level 0 everywhere (code 128), colours are set when cells are born
 lda #128
 ldx #>SCRA
 jsr fill1k
 jsr scr_init
 ; clear the level grid
 lda #<gridH
 sta o
 lda #>gridH
 sta o+1
 ldx #7
 ldy #0
 tya
@z sta (o),y
 iny
 bne @z
 inc o+1
 dex
 bne @z
 lda #<gridA
 sta gb
 lda #>gridA
 sta gb+1
 lda #<gridB
 sta gn
 lda #>gridB
 sta gn+1
 jsr seed
 rts

; a random soup in the current grid (about a quarter of the cells)
seed
 lda #0
 sta frow
@r jsr rowbase         ; o = gb row base
 lda #1
 sta sc
@c jsr drand
 and #3
 sta tmp4
 ldy sc
 lda tmp4
 beq @a
 lda #0
 sta (o),y
 jmp @n
@a lda #1
 sta (o),y
 jsr drawalive
@n inc sc
 lda sc
 cmp #41
 bne @c
 inc frow
 lda frow
 cmp #24
 bne @r
 lda gb
 sta pb
 lda gb+1
 sta pb+1
 jsr pad
 rts

; o = gb + (frow+1)*64
rowbase
 lda frow
 clc
 adc #1
 pha
 lsr
 lsr
 clc
 adc gb+1
 sta o+1
 pla
 and #3
 asl
 asl
 asl
 asl
 asl
 asl
 clc
 adc gb
 sta o
 rts

; draw a living cell at (frow, column byte Y): level 95 on the screen, colour by row and generation
drawalive
 sty dcol
 ldy frow
 lda mulrow_l,y
 sec
 sbc #1
 sta sp
 sta cp
 lda mulrow_h,y
 sbc #0
 sta tmp1
 clc
 adc #>SCRA
 sta sp+1
 lda tmp1
 clc
 adc #>COLRAM
 sta cp+1
 lda frow
 clc
 adc #1
 pha
 lsr
 lsr
 clc
 adc #>gridH
 sta hp+1
 pla
 and #3
 asl
 asl
 asl
 asl
 asl
 asl
 sta hp
 ldy dcol
 lda #95
 sta (hp),y
 lda #223
 sta (sp),y
 lda frow
 clc
 adc gen
 lsr
 and #7
 tax
 lda life_pal,x
 clc
 adc #8
 sta (cp),y
 rts

; copy the edges of the grid at pb so that it wraps
pad
 ; rows 1-24: byte 0 = byte 40, byte 41 = byte 1
 lda pb
 sta o
 lda pb+1
 sta o+1
 ldx #26
@p ldy #40
 lda (o),y
 ldy #0
 sta (o),y
 ldy #1
 lda (o),y
 ldy #41
 sta (o),y
 lda o
 clc
 adc #64
 sta o
 bcc @q
 inc o+1
@q dex
 bne @p
 ; row 0 = row 24, row 25 = row 1
 lda pb+1
 clc
 adc #6
 sta o+1
 lda pb
 clc
 adc #0
 sta o                  ; row 24 starts at pb + 24*64 = pb + $600
 lda pb
 sta sp
 lda pb+1
 sta sp+1
 ldy #41
@a lda (o),y
 sta (sp),y
 dey
 bpl @a
 ; row 25 at pb + 25*64 = pb + $640, from row 1 at pb + 64
 lda pb
 clc
 adc #$40
 sta o
 lda pb+1
 adc #6
 sta o+1
 lda pb
 clc
 adc #64
 sta sp
 lda pb+1
 adc #0
 sta sp+1
 ldy #41
@b lda (sp),y
 sta (o),y
 dey
 bpl @b
 rts

fx_main
 lda #0
 sta chg
 sta chg+1
 sta frow
@row
 ; the pointers: row base of row frow (storage row frow+1) of gb plus the nine offsets
 jsr rowbase
 ldx #8
@pt txa
 asl
 tay
 lda o
 clc
 adc off_l,x
 sta n0,y
 lda o+1
 adc off_h,x
 sta n0+1,y
 dex
 bpl @pt
@go
 ; output pointers: o = gn row, hp = level row, sp/cp = screen row (one column back)
 lda frow
 clc
 adc #1
 pha
 lsr
 lsr
 clc
 adc gn+1
 sta o+1
 pla
 pha
 and #3
 asl
 asl
 asl
 asl
 asl
 asl
 sta tmp0
 clc
 adc gn
 sta o
 pla
 lsr
 lsr
 clc
 adc #>gridH
 sta hp+1
 lda tmp0
 sta hp
 ldy frow
 lda mulrow_l,y
 sec
 sbc #1
 sta sp
 sta cp
 lda mulrow_h,y
 sbc #0
 sta tmp1
 clc
 adc #>SCRA
 sta sp+1
 lda tmp1
 clc
 adc #>COLRAM
 sta cp+1
 ; the colour of the cells born in this row
 lda frow
 clc
 adc gen
 lsr
 and #7
 tax
 lda life_pal,x
 clc
 adc #8
 sta bcol
 ldy #40
@c clc
 lda (n0),y
 adc (n0+2),y
 adc (n0+4),y
 adc (n0+6),y
 adc (n0+10),y
 adc (n0+12),y
 adc (n0+14),y
 adc (n0+16),y
 tax
 lda (n0+8),y
 beq @dead
 lda surv,x
 sta (o),y
 bne @next
 inc chg
 bne @d1
 inc chg+1
@d1 lda #84
 sta (hp),y
 ora #128
 sta (sp),y
 jmp @next
@dead lda birth,x
 sta (o),y
 beq @fade
 inc chg
 bne @b1
 inc chg+1
@b1 lda #95
 sta (hp),y
 ora #128
 sta (sp),y
 lda bcol
 sta (cp),y
 jmp @next
@fade lda (hp),y
 beq @next
 tax
 lda hdec,x
 sta (hp),y
 ora #128
 sta (sp),y
@next dey
 beq @rd
 jmp @c
@rd inc frow
 lda frow
 cmp #24
 beq @fin
 jmp @row
@fin
 ; the new grid wraps, then it becomes the current one
 lda gn
 sta pb
 lda gn+1
 sta pb+1
 jsr pad
 lda gb
 pha
 lda gb+1
 pha
 lda gn
 sta gb
 lda gn+1
 sta gb+1
 pla
 sta gn+1
 pla
 sta gn
 inc gen
 bne @g
 inc gen+1
@g ; little going on for a while - or an old world - a new soup
 lda chg+1
 bne @act
 lda chg
 cmp #4
 bcs @act
 inc quiet
 bne @qq
@act lda #0
 sta quiet
@qq lda quiet
 cmp #20
 bcs @new
 lda gen+1
 cmp #4
 bcc @ok
@new lda #0
 sta gen
 sta gen+1
 sta quiet
 jsr seed
@ok rts
