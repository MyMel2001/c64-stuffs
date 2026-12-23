; ===========================================================================
; the raycaster: one view column per call
;   in:  col = column 0..39, player in pxl/pxh/pyl/pyh, angle in angl/angh,
;        mp0 = map row pointer of the player's row (MAP + pyh*32)
;   out: the column is drawn into the staging buffers, ZHH[col] = half height
; The DDA loop itself lives in dda.s (four copies, one per ray direction).
; ===========================================================================

castcol
 .(
;@PROBE 0
 ldx col
 clc
 lda angl
 adc offl,x
 sta ral
 lda angh
 adc offh,x
 and #3
 sta rah
 tay
 lda vidx,y
 sta t0                  ; DDA variant
 lda ral
 tax
 eor #$ff
 tay
 lda rah
 and #1
 bne odd
 stx ixx
 sty iyy
 jmp go
odd
 sty ixx
 stx iyy
go
 ldx ixx
 lda invclo,x
 sta dxl
 lda invchi,x
 sta dxh
 ldx iyy
 lda invclo,x
 sta dyl
 lda invchi,x
 sta dyh
 ; distance to the first x grid line
 lda dxl
 sta f0
 lda dxh
 sta f1
 ldx rah
 lda negcos,x
 bne xneg
 lda pxl
 eor #$ff
 jmp xf
xneg
 lda pxl
xf
 jsr fmul
 lda rl
 sta sdxl
 lda rh
 sta sdxh
 ; ... and to the first y grid line
 lda dyl
 sta f0
 lda dyh
 sta f1
 ldx rah
 lda negsin,x
 bne yneg
 lda pyl
 eor #$ff
 jmp yf
yneg
 lda pyl
yf
 jsr fmul
 lda rl
 sta sdyl
 lda rh
 sta sdyh
 lda mp0
 sta mp
 lda mp0+1
 sta mp+1
 ldy t0
 lda vlo,y
 sta rv
 lda vhi,y
 sta rv+1
;@PROBE 1
 ldy pxh
 jmp (rv)
 .)

; ---- the ray hit something solid or a door ----
; A = map cell, X = side (0 = crossed a vertical grid line), Y = map x index
hit
 .(
 sta cell
 stx side
 sty mx
;@PROBE 2
 cpx #0
 bne hy
 sec
 lda sdxl
 sbc dxl
 sta tl
 lda sdxh
 sbc dxh
 sta th
 jmp got
hy
 sec
 lda sdyl
 sbc dyl
 sta tl
 lda sdyh
 sbc dyh
 sta th
got
 jsr getfrac
;@PROBE 3
 lda cell
 cmp #$20
 bcc solid
 and #$1f
 tax
 lda hu
 cmp DOPEN,x
 bcs doorhit
 ldy mx             ; the ray slips through the open part of the door
 jmp (rv)
doorhit
 lda DKIND,x
 sta cell
solid
;@PROBE 4
 ; perpendicular distance = t * cos(column offset)
 lda tl
 sta f0
 lda th
 sta f1
 ldx col
 lda coscol,x
 jsr fmul
 lda rh
 cmp #32
 bcs farthest
 cmp #8
 bcs far
 lda rl
 lsr
 lsr
 lsr
 sta t0
 lda rh
 asl
 asl
 asl
 asl
 asl
 ora t0
 tax
 lda hhnear,x
 jmp gothh
far
 lda rl
 lsr
 lsr
 lsr
 lsr
 lsr
 sta t0
 lda rh
 asl
 asl
 asl
 ora t0
 tax
 lda hhfar,x
 jmp gothh
farthest
 lda #2
gothh
;@PROBE 5
 sta hh
 ldx col
 sta ZHH,x
 ; shade: distance, darker on y faces, darker near block edges
 tay
 lda shadetab,y
 sta shl
 lda side
 beq s0
 inc shl
s0
 lda hu
 cmp #22
 bcc edge
 cmp #234
 bcc noedge
edge
 inc shl
noedge
 lda shl
 cmp #6
 bcc shok
 lda #5
shok
 sta shl
 ldx cell
 lda kstyle6,x
 clc
 adc shl
 tay
 lda blkbase,y
 sta cwal
 lda #72
 sec
 sbc hh
 sta t0
 and #7
 sta t1
 lda cwal
 clc
 adc t1
 sta ctop
 ldy t1
 lda btab,y
 clc
 adc cwal
 sta cbot
 ldx cell
 lda kcol,x
 sta ccol
 lda t0
 lsr
 lsr
 lsr
 tay
 lda drlo,y
 sta dv
 lda drhi,y
 sta dv+1
;@PROBE 6
 ldx col
 jmp (dv)
 .)

#include "dda.s"

; getfrac: hu = fractional position (0..255) of the hit along the wall face
getfrac
 .(
 lda side
 bne s1
 ldx iyy
 lda cost,x
 sta t2
 ldx rah
 lda negsin,x
 sta t3
 lda pyl
 sta t4
 jmp calc
s1
 ldx ixx
 lda cost,x
 sta t2
 ldx rah
 lda negcos,x
 sta t3
 lda pxl
 sta t4
calc
 lda t2
 ldx th
 jsr mul8
 lda ml
 sta t5
 lda t2
 ldx tl
 jsr mul8
 lda mh
 clc
 adc t5
 ldx t3
 bne neg
 clc
 adc t4
 sta hu
 rts
neg
 sta t5
 lda t4
 sec
 sbc t5
 sta hu
 rts
 .)

; setmp0: mp0 = MAP + pyh*32 (row pointer of the player's row)
setmp0
 .(
 lda pyh
 lsr
 lsr
 lsr
 clc
 adc #>MAP
 sta mp0+1
 lda pyh
 asl
 asl
 asl
 asl
 asl
 sta mp0
 rts
 .)
