; ===========================================================================
; Generative garden - trees grow branch by branch in front of a sky (dusk, night, day, dawn).
; A branch job (start, angle, length, depth) is popped from a stack, drawn with the line routine,
; and pushes two shorter children at +- the spread angle. Leaves get blossoms.
; Defines GT_TREES (per scene 3), GT_SCENES, JPF (jobs per frame).
; Data: gt_* per tree - x, len2, shrink, spread, maxd; gs_* per scene - sky (22 rows), moon x y colour;
; gd_hw (23 half widths of the sun), gd_col (colour of each depth), gd_bl (blossom colour).
; ===========================================================================
gtree    = $40
gscene   = $41
gsp      = $42
gx0      = $43
gy0      = $44
ga       = $45
gl       = $46
gd       = $47
gshr     = $48
gspr     = $49
gmaxd    = $4a
gcol     = $4b
gwait    = $4c            ; 2 bytes
gjob     = $4e
gblos    = $4f
gtn      = $50            ; tree number within the scene

fx_init
 lda #0
 jsr copy_rom_font
 lda #$10
 jsr bmp_init
 jsr line_or
 lda #0
 sta gscene
 jsr new_scene
 rts

new_scene
 jsr bmp_clear
 ; sky and ground colours
 ldx gscene
 lda gs_skl,x
 sta tmp0
 lda gs_skh,x
 sta tmp1
 lda #<SCRA
 sta tmp2
 lda #>SCRA
 sta tmp3
 ldx #0
@r ldy #0
 lda (tmp0),y
 ora #$90
 sta tmp4
 ldy #39
@f lda tmp4
 sta (tmp2),y
 dey
 bpl @f
 inc tmp0
 bne @a
 inc tmp1
@a lda tmp2
 clc
 adc #40
 sta tmp2
 bcc @b
 inc tmp3
@b inx
 cpx #22
 bne @r
 ; the ground: three rows of grass
 lda #$d5
 ldx #3
@g0 ldy #39
@g1 sta (tmp2),y
 dey
 bpl @g1
 pha
 lda tmp2
 clc
 adc #40
 sta tmp2
 bcc @g2
 inc tmp3
@g2 pla
 dex
 bne @g0
 ; grass texture in the bitmap rows 176-199
 lda #<(BITMAP+22*320)
 sta tmp0
 lda #>(BITMAP+22*320)
 sta tmp1
 ldx #0
 ldy #0
@t1 lda gd_grass,y
 sta (tmp0),y
 iny
 bne @t1
 inc tmp1
 inx
 cpx #4
 bne @t1
 ; the sun or moon
 ldx gscene
 lda gs_mx,x
 sta tmp3
 lda gs_my,x
 sta tmp2
 lda gs_mc,x
 asl
 asl
 asl
 asl
 sta gcol
 ldx #0
@m stx tmp5
 lda gd_hw,x
 sta lcnt
 lda tmp2
 clc
 adc tmp5
 sec
 sbc #11
 sta py
 lda tmp3
 sec
 sbc lcnt
 sta px
 lda lcnt
 asl
 sta ldxx               ; the width - 1
@mp jsr plots
 lda gcol
 jsr setfg
 inc px
 dec ldxx
 bpl @mp
 ldx tmp5
 inx
 cpx #23
 bne @m
 lda #0
 sta gtn
 jsr new_tree
 rts

; start the tree gtn of the scene
new_tree
 lda gscene
 asl
 clc
 adc gscene
 clc
 adc gtn
 tax
 lda gt_x,x
 sta gx0
 lda gt_len,x
 sta gl
 lda gt_shr,x
 sta gshr
 lda gt_spr,x
 sta gspr
 lda gt_maxd,x
 sta gmaxd
 lda #178
 sta gy0
 lda #64
 sta ga
 lda #0
 sta gd
 sta gsp
 jsr push
 lda #0
 sta gwait
 sta gwait+1
 rts

push
 ldx gsp
 lda gx0
 sta jx,x
 lda gy0
 sta jy,x
 lda ga
 sta ja,x
 lda gl
 sta jl,x
 lda gd
 sta jd,x
 inc gsp
 rts

fx_main
 lda gsp
 beq @idle
 lda #JPF
 sta gjob
@j lda gsp
 beq @done
 jsr do_job
 dec gjob
 bne @j
@done jsr waitframe
 rts
@idle jsr waitframe
 inc gwait
 bne @w
 inc gwait+1
@w lda gtn
 cmp #2
 beq @long
 lda gwait
 cmp #70
 bcc @ret
 inc gtn
 jmp new_tree
@long lda gwait+1
 beq @ret
 lda gwait
 cmp #60
 bcc @ret
 inc gscene
 lda gscene
 cmp #GT_SCENES
 bcc @ns
 lda #0
 sta gscene
@ns jmp new_scene
@ret rts

do_job
 dec gsp
 ldx gsp
 lda jx,x
 sta gx0
 lda jy,x
 sta gy0
 lda ja,x
 sta ga
 lda jl,x
 sta gl
 lda jd,x
 sta gd
 ; end point
 ldy ga
 lda sin256+64,y
 ldx gl
 jsr smulk
 sta tmp4
 clc
 adc gx0
 sta lx1
 lda tmp4               ; an end point that wrapped round the screen is dropped
 bmi @neg
 bcs @drop
 bcc @xok
@neg bcc @drop
 bcs @xok
@drop rts
@xok ldy ga
 lda sin256,y
 ldx gl
 jsr smulk
 sta tmp4
 lda gy0
 sec
 sbc tmp4
 sta ly1
 cmp #178
 bcs @drop
 lda gx0
 sta lx0
 lda gy0
 sta ly0
 jsr line
 ; colours of the cells at both ends
 ldx gd
 lda gd_col,x
 asl
 asl
 asl
 asl
 sta gcol
 lda lx0
 sta px
 lda ly0
 sta py
 lda gcol
 jsr setfg
 lda lx1
 sta px
 lda ly1
 sta py
 lda gcol
 jsr setfg
 lda gd
 cmp gmaxd
 bcs @leaf
 ; the children
 lda gl
 sta mta
 lda gshr
 sta mtb
 jsr mul8u
 cmp #6
 bcs @l1
 lda #6
@l1 sta gblos          ; the child length
 lda lx1
 sta gx0
 lda ly1
 sta gy0
 inc gd
 lda gblos
 sta gl
 jsr drand
 and #7
 sec
 sbc #3
 clc
 adc ga
 sec
 sbc gspr
 sta tmp3
 jsr drand
 and #7
 sec
 sbc #3
 clc
 adc ga
 clc
 adc gspr
 sta tmp5
 lda tmp3
 sta ga
 jsr push
 lda tmp5
 sta ga
 jsr push
 rts
@leaf ; a blossom, 2 by 2 pixels, in the colour of the blossom
 lda lx1
 sta px
 lda ly1
 sta py
 jsr plots
 inc px
 jsr plots
 inc py
 jsr plots
 dec px
 jsr plots
 ldx gscene
 lda gs_bl,x
 asl
 asl
 asl
 asl
 jsr setfg
 rts

jx .dsb 32,0
jy .dsb 32,0
ja .dsb 32,0
jl .dsb 32,0
jd .dsb 32,0

h_bot
 inc frame
 jsr mus_play
 rts
