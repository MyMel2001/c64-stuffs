; ===========================================================================
; Snake engine - the snake lives on the screen itself, the tiles are the map.
; Defines (present or not) from the game: SN_WRAP SN_BONUS, and SN_HUNGER with its value. Equates: SN_DELAY0 SN_MINDELAY SN_EVERYMASK SN_GROW SN_FOODS SN_OBST SN_OBSTINC
;   SN_BONUS SN_POISON SN_HUNGER SN_NMAPS and the tiles T_WALL T_BODY T_HEAD (4: up down left right)
;   T_FOOD T_BONUS T_POISON; data sn_maplo sn_maphi (rectangle lists x,y,w,h ending $ff)
; ===========================================================================
sn_dir   = gz
sn_ndir  = gz+1
sn_hx    = gz+2
sn_hy    = gz+3
sn_hi    = gz+4
sn_ti    = gz+5
sn_grow  = gz+6
sn_delay = gz+7
sn_tmr   = gz+8
sn_eaten = gz+9
sn_hun   = gz+10
sn_bt    = gz+11
sn_bx    = gz+12
sn_by    = gz+13
sn_x     = gz+14
sn_y     = gz+15
sn_cnt   = gz+16
sn_nx    = gz+17
sn_ny    = gz+18
sn_win   = gz+19
sn_rx    = gz+20
sn_ry    = gz+21
sn_rw    = gz+22
sn_rh    = gz+23
sn_rt    = gz+24
sn_pt    = gz+25
sn_mp    = gz+26          ; 2 bytes

g_init
g_newgame
 rts

g_respawn
g_newlevel
 lda #0
 sta sn_eaten
 sta sn_hun
 sta sn_bt
 sta sn_win
 sta sn_tmr
 sta sn_grow
 ; the delay gets shorter with every level
 lda #SN_DELAY0+1
 sec
 sbc level
 bcs @d
 lda #0
@d cmp #SN_MINDELAY
 bcs @dk
 lda #SN_MINDELAY
@dk sta sn_delay
#ifndef SN_WRAP
 lda #0
 sta sn_rx
 lda #1
 sta sn_ry
 lda #40
 sta sn_rw
 lda #1
 sta sn_rh
 jsr sn_wall
 lda #24
 sta sn_ry
 lda #40
 sta sn_rw
 lda #1
 sta sn_rh
 jsr sn_wall
 lda #0
 sta sn_rx
 lda #1
 sta sn_ry
 lda #1
 sta sn_rw
 lda #24
 sta sn_rh
 jsr sn_wall
 lda #39
 sta sn_rx
 lda #1
 sta sn_ry
 lda #1
 sta sn_rw
 lda #24
 sta sn_rh
 jsr sn_wall
#endif
 ; the map of this level
 lda level
 sec
 sbc #1
@m cmp #SN_NMAPS
 bcc @mk
 sbc #SN_NMAPS
 bcs @m
@mk tax
 lda sn_maplo,x
 sta sn_mp
 lda sn_maphi,x
 sta sn_mp+1
 ldy #0
@r lda (sn_mp),y
 cmp #$ff
 beq @md
 sta sn_rx
 iny
 lda (sn_mp),y
 sta sn_ry
 iny
 lda (sn_mp),y
 sta sn_rw
 iny
 lda (sn_mp),y
 sta sn_rh
 iny
 tya
 pha
 jsr sn_wall
 pla
 tay
 jmp @r
@md
 ; random obstacles
 lda level
 sec
 sbc #1
 tax
 lda #0
@oc cpx #0
 beq @od
 clc
 adc #SN_OBSTINC
 dex
 jmp @oc
@od clc
 adc #SN_OBST
 cmp #70
 bcc @ok
 lda #70
@ok sta sn_cnt
@ol lda sn_cnt
 beq @on
 jsr sn_rcell
 lda sn_y
 cmp #9
 bcc @put
 cmp #16
 bcs @put
 lda sn_x
 cmp #26
 bcc @skip
@put ldx sn_x
 ldy sn_y
 jsr getc
 cmp #$20
 bne @skip
 ldx sn_x
 ldy sn_y
 lda #T_WALL
 jsr plot
@skip dec sn_cnt
 jmp @ol
@on
 ; the snake: four segments heading right
 ldx #0
@sl txa
 clc
 adc #10
 sta sn_xs,x
 lda #12
 sta sn_ys,x
 inx
 cpx #4
 bne @sl
 lda #3
 sta sn_hi
 lda #0
 sta sn_ti
 lda #3
 sta sn_dir
 sta sn_ndir
 lda #13
 sta sn_hx
 lda #12
 sta sn_hy
 ldx #10
@dl ldy #12
 lda #T_BODY
 stx sn_x
 jsr plot
 ldx sn_x
 inx
 cpx #13
 bne @dl
 ldx #13
 ldy #12
 lda #T_HEAD+3
 jsr plot
 lda #T_FOOD
 jsr sn_place
 lda #SN_POISON
 sta sn_cnt
@pl lda sn_cnt
 beq @pe
 lda #T_POISON
 jsr sn_place
 dec sn_cnt
 jmp @pl
@pe rts

; draw the rectangle sn_rx, sn_ry, sn_rw, sn_rh with the wall tile
sn_wall
 lda #T_WALL
 sta sn_rt
sn_rect
 lda sn_ry
 sta sn_y
@r lda sn_rx
 sta sn_x
 lda sn_rw
 sta sn_cnt
@c ldx sn_x
 ldy sn_y
 lda sn_rt
 jsr plot
 inc sn_x
 dec sn_cnt
 bne @c
 inc sn_y
 dec sn_rh
 bne @r
 rts

; a random cell: column sn_x 0-39, row sn_y 1-24
sn_rcell
@a jsr random
 and #63
 cmp #40
 bcs @a
 sta sn_x
@b jsr random
 and #31
 cmp #24
 bcs @b
 clc
 adc #1
 sta sn_y
 rts

; put tile A on a random empty cell (sn_x, sn_y keep the place)
sn_place
 sta sn_pt
@t jsr sn_rcell
 ldx sn_x
 ldy sn_y
 jsr getc
 cmp #$20
 bne @t
 ldx sn_x
 ldy sn_y
 lda sn_pt
 jmp plot

; erase the tail segment
sn_cut
 ldx sn_ti
 lda sn_xs,x
 pha
 lda sn_ys,x
 tay
 pla
 tax
 lda #$20
 jsr plot
 inc sn_ti
 rts

g_frame
 ; steering - a turn straight back is ignored
 lda sn_dir
 eor #1
 sta sn_x
 lda joy
 and #1
 beq @n1
 lda #0
 cmp sn_x
 beq @n1
 sta sn_ndir
@n1 lda joy
 and #2
 beq @n2
 lda #1
 cmp sn_x
 beq @n2
 sta sn_ndir
@n2 lda joy
 and #4
 beq @n3
 lda #2
 cmp sn_x
 beq @n3
 sta sn_ndir
@n3 lda joy
 and #8
 beq @n4
 lda #3
 cmp sn_x
 beq @n4
 sta sn_ndir
@n4 inc sn_tmr
 lda sn_tmr
 cmp sn_delay
 bcc @r0
 lda #0
 sta sn_tmr
 lda sn_ndir
 sta sn_dir
 tax
 lda sn_hx
 clc
 adc sn_dx,x
 sta sn_nx
 lda sn_hy
 clc
 adc sn_dy,x
 sta sn_ny
#ifdef SN_WRAP
 lda sn_nx
 cmp #40
 bcc @wx
 lda sn_dx,x
 bmi @wl
 lda #0
 beq @ws
@wl lda #39
@ws sta sn_nx
@wx lda sn_ny
 beq @wt
 cmp #25
 bcc @wy
 lda #1
 bne @wset
@wt lda #24
@wset sta sn_ny
@wy
#endif
 ; the tail moves on unless the snake is growing
 lda sn_grow
 beq @tl
 dec sn_grow
 jmp @nt
@tl jsr sn_cut
@nt
#ifdef SN_HUNGER
 inc sn_hun
 lda sn_hun
 cmp #SN_HUNGER
 bcc @hn
 lda #0
 sta sn_hun
 lda sn_hi
 sec
 sbc sn_ti
 cmp #4
 bcc @die
 jsr sn_cut
@hn
#endif
 ; the bonus runs out
 lda sn_bt
 beq @nb
 dec sn_bt
 bne @nb
 ldx sn_bx
 ldy sn_by
 jsr getc
 cmp #T_BONUS
 bne @nb
 ldx sn_bx
 ldy sn_by
 lda #$20
 jsr plot
@nb ldx sn_nx
 ldy sn_ny
 jsr getc
 cmp #$20
 bne @nm
 jmp @move
@nm cmp #T_FOOD
 beq @eat
 cmp #T_BONUS
 beq @bon
@die lda #1
 rts
@r0 lda #0
 rts
@bon
 SCORE($50,0)
 lda #SFX_BONUS
 jsr sfx
 lda #0
 sta sn_bt
 lda sn_grow
 clc
 adc #2
 sta sn_grow
 jmp @move
@eat
 SCORE($10,0)
 lda #SFX_GET
 jsr sfx
 lda sn_hi
 sec
 sbc sn_ti
 cmp #200
 bcs @ng
 lda sn_grow
 clc
 adc #SN_GROW
 sta sn_grow
@ng lda #0
 sta sn_hun
 inc sn_eaten
 lda sn_eaten
 cmp #SN_FOODS
 bcc @nw
 lda #1
 sta sn_win
@nw lda sn_eaten
 and #SN_EVERYMASK
 bne @ns
 lda sn_delay
 cmp #SN_MINDELAY+1
 bcc @ns
 dec sn_delay
@ns
#ifdef SN_BONUS
 lda sn_eaten
 and #3
 bne @nbn
 lda sn_win
 bne @nbn
 lda #T_BONUS
 jsr sn_place
 lda sn_x
 sta sn_bx
 lda sn_y
 sta sn_by
 lda #70
 sta sn_bt
@nbn
#endif
 lda sn_win
 bne @move
 lda #T_FOOD
 jsr sn_place
@move
 ; the old head becomes body, the new head goes on the screen
 ldx sn_hx
 ldy sn_hy
 lda #T_BODY
 jsr plot
 lda sn_nx
 sta sn_hx
 lda sn_ny
 sta sn_hy
 inc sn_hi
 ldx sn_hi
 lda sn_hx
 sta sn_xs,x
 lda sn_hy
 sta sn_ys,x
 ldx sn_hx
 ldy sn_hy
 lda sn_dir
 clc
 adc #T_HEAD
 jsr plot
 lda sn_win
 beq @r1
 lda #2
 rts
@r1 lda #0
 rts

sn_dx .byt 0,0,$ff,1
sn_dy .byt $ff,1,0,0

 .dsb 256-(*&255),0
sn_xs .dsb 256,0
sn_ys .dsb 256,0
