; ===========================================================================
; Maze chase engine - a character maze, a hungry player and ghosts; all actors are 8x8 sprites on the tile grid.
; Equates: T_WALL T_DOT T_PILL T_FRUIT MZ_NG (ghosts, 1-4) MZ_NMAZE MZ_GSPD (ghost speed pattern base) MZ_FRIGHT (frames)
;   MZ_HOMEC MZ_HOMER (ghost home tile) MZ_PSC MZ_PSR (player start tile) SP_PAC (first of 8 player blocks: dir*2+frame)
;   SP_GH (ghost 2 frames), SP_SC (scared 2 frames) defines: MZ_FRUIT
; Data: mz_maplo mz_maphi: 23 rows of 39 codes (0 path with dot, 1 wall, 2 path, 3 power pill)
;   mz_type (ghost personalities 0 chase, 1 random, 2 ambush, 3 corner)
; ===========================================================================
mz_dx    = gz            ; 5 actors x
mz_ay    = gz+5          ; y (5)
mz_ad    = gz+10         ; direction 0-3, 4 = stopped (5)
mz_gs    = gz+15         ; ghost state 0 waiting, 1 normal, 2 scared, 3 eaten (5)
mz_gt    = gz+20         ; ghost timer (5)
mz_want  = gz+25
mz_dots  = gz+26
mz_fr    = gz+27         ; frightened frames left (16 bit)
mz_frh   = gz+28
mz_combo = gz+29
mz_c     = gz+30
mz_r     = gz+31
mz_t1    = gz+32
mz_t2    = gz+33
mz_t3    = gz+34
mz_x     = gz+35
mz_best  = gz+36
mz_bd    = gz+37
mz_mp    = gz+38         ; 2
mz_dir   = gz+40
mz_anim  = gz+41
mz_fruit = gz+42
mz_pc    = gz+43
mz_pr    = gz+44
mz_cd    = gz+45
mz_tc    = gz+46         ; target tile
mz_tr    = gz+47
mz_cnt   = gz+48
mz_spd   = gz+49
mz_cand  = gz+50

g_init
g_newgame
 rts

g_newlevel
 ; the maze of this level
 lda level
 sec
 sbc #1
@m cmp #MZ_NMAZE
 bcc @mk
 sbc #MZ_NMAZE
 bcs @m
@mk tax
 lda mz_maplo,x
 sta mz_mp
 lda mz_maphi,x
 sta mz_mp+1
 lda #0
 sta mz_dots
 sta mz_r
@r lda #0
 sta mz_c
@c ldy #0
 lda (mz_mp),y
 sta mz_t1
 inc mz_mp
 bne @i
 inc mz_mp+1
@i ldx mz_c
 ldy mz_r
 lda mz_t1
 cmp #1
 bne @n1
 lda #T_WALL
 jmp @p
@n1 cmp #0
 bne @n0
 inc mz_dots
 lda #T_DOT
 jmp @p
@n0 cmp #3
 bne @n3
 inc mz_dots
 lda #T_PILL
 jmp @p
@n3 lda #$20
@p
 ldx mz_c
 ldy mz_r
 iny
 jsr plot
 inc mz_c
 lda mz_c
 cmp #39
 bne @c
 inc mz_r
 lda mz_r
 cmp #23
 bne @r
 ; the speed of the ghosts grows with the level
 lda level
 cmp #5
 bcc @sp
 lda #5
@sp tax
 lda mz_spdtab-1,x
 sta mz_spd
 lda #0
 sta mz_fruit
 jmp mz_start

g_respawn
mz_start
 ; actors on their starting tiles
 lda #MZ_PSC
 sta mz_c
 lda #MZ_PSR
 sta mz_r
 ldx #0
 jsr mz_place
 lda #4
 sta mz_ad
 sta mz_want
 ldx #1
@g cpx #MZ_NG+1
 beq @gd
 lda #MZ_HOMEC
 sta mz_c
 lda #MZ_HOMER
 sta mz_r
 stx mz_x
 jsr mz_place
 ldx mz_x
 lda #4
 sta mz_ad,x
 lda #0
 sta mz_gs,x
 txa
 asl
 asl
 asl
 asl
 asl
 clc
 adc #20
 sta mz_gt,x
 inx
 jmp @g
@gd lda #0
 sta mz_fr
 sta mz_frh
 sta mz_combo
 ; sprites
 lda #$ff
 sta spmc          ; all multicolour
 lda #0
 sta spxe
 sta spye
 jsr mz_setcols
 jsr mz_sprites
 lda #MZ_PSC
 sta mz_pc
 lda #MZ_PSR
 sta mz_pr
 lda #3
 sta mz_dir
 rts

mz_bits .byt 1,3,7,15,31
mz_bit .byt 1,2,4,8,16

mz_setcols
 lda #7
 sta spcol
 ldx #1
@l lda mz_gcol-1,x
 sta spcol,x
 inx
 cpx #5
 bne @l
 rts

; actor X to tile (mz_c, mz_r)
mz_place
 lda mz_c
 asl
 asl
 clc
 adc #12
 sta mz_dx,x
 lda mz_r
 asl
 asl
 asl
 clc
 adc #50
 sta mz_ay,x
 rts

; the tile (screen column and row) of actor X in mz_c, mz_r
mz_tile
 lda mz_dx,x
 sec
 sbc #12
 lsr
 lsr
 sta mz_c
 lda mz_ay,x
 sec
 sbc #50
 lsr
 lsr
 lsr
 sta mz_r
 rts

; sprites from the actor positions
mz_sprites
 ldx #0
 stx mz_t3          ; msb bits
@a lda mz_dx,x
 asl
 sta spx,x
 bcc @b
 lda mz_bit,x
 ora mz_t3
 sta mz_t3
@b lda mz_ay,x
 sta spy,x
 inx
 cpx #MZ_NG+1
 bne @a
 lda mz_t3
 sta spmsb
 ; the pointers: player by direction and mouth, ghosts by state
 lda mz_ad
 cmp #4
 bcc @d
 lda mz_dir
@d asl
 clc
 adc #SP_PAC
 sta sppt
 lda frame
 and #4
 beq @f
 inc sppt
@f ldx #1
@g cpx #MZ_NG+1
 beq @gd
 lda mz_gs,x
 cmp #2
 beq @sc
 lda #SP_GH
 bne @s
@sc lda #SP_SC
@s sta sppt,x
 lda frame
 and #8
 beq @n
 inc sppt,x
@n inx
 jmp @g
@gd ldx #MZ_NG
 lda mz_bits,x
 sta mz_t1
 ldx #1
@vs cpx #MZ_NG+1
 beq @vd
 lda mz_gs,x
 cmp #3
 bne @vn
 lda mz_bit,x
 eor #$ff
 and mz_t1
 sta mz_t1
@vn inx
 jmp @vs
@vd lda mz_t1
 sta spen
 rts

; can actor tile (mz_c, mz_r) go in direction A? carry set if free. clobbers X Y
mz_free
 tax
 lda mz_c
 clc
 adc mz_ddx,x
 cmp #39
 bcs @ok           ; off the edge: the tunnel
 pha
 lda mz_r
 clc
 adc mz_ddy,x
 tay
 pla
 tax
 jsr getc
 cmp #T_WALL
 beq @no
 sec
 rts
@no clc
 rts
@ok sec
 rts

mz_ddx .byt 0,0,$ff,1
mz_ddy .byt $ff,1,0,0
mz_opp .byt 1,0,3,2

g_frame
 ; ---- the player
 lda joy
 and #1
 beq @a1
 lda #0
 sta mz_want
@a1 lda joy
 and #2
 beq @a2
 lda #1
 sta mz_want
@a2 lda joy
 and #4
 beq @a3
 lda #2
 sta mz_want
@a3 lda joy
 and #8
 beq @a4
 lda #3
 sta mz_want
@a4
 ; turning back is always possible
 lda mz_ad
 cmp #4
 bcs @al
 tax
 lda mz_opp,x
 cmp mz_want
 bne @al
 lda mz_want
 sta mz_ad
 sta mz_dir
@al
 ; on a tile: choose the direction
 lda mz_dx
 and #3
 beq @tq1
 jmp @mv
@tq1 lda mz_ay
 and #7
 cmp #2
 beq @tq2
 jmp @mv
@tq2 ldx #0
 jsr mz_tile
 lda mz_c
 sta mz_pc
 lda mz_r
 sta mz_pr
 ; eat what is here
 ldx mz_c
 ldy mz_r
 jsr getc
 cmp #T_DOT
 bne @nd
 lda #$20
 jsr @clear
 dec mz_dots
 SCORE(1,0)
 lda #SFX_STEP
 jsr sfx
 jmp @turn
@nd cmp #T_PILL
 bne @nf
 lda #$20
 jsr @clear
 dec mz_dots
 SCORE($50,0)
 lda #SFX_GET
 jsr sfx
 lda #<MZ_FRIGHT
 sta mz_fr
 lda #>MZ_FRIGHT
 sta mz_frh
 lda #0
 sta mz_combo
 ; the ghosts get scared and turn around
 ldx #1
@sg cpx #MZ_NG+1
 beq @turn
 lda mz_gs,x
 cmp #1
 bne @sn
 lda #2
 sta mz_gs,x
 lda mz_ad,x
 cmp #4
 bcs @sn
 tay
 lda mz_opp,y
 sta mz_ad,x
@sn inx
 jmp @sg
@nf
#ifdef MZ_FRUIT
 cmp #T_FRUIT
 bne @turn
 lda #$20
 jsr @clear
 SCORE($00,1)
 lda #SFX_BONUS
 jsr sfx
#endif
 jmp @turn
@clear ldx mz_pc
 ldy mz_pr
 jmp plot
@turn
 lda mz_want
 cmp #4
 bcs @keep
 jsr mz_free
 bcc @keep
 lda mz_want
 sta mz_ad
 sta mz_dir
 jmp @mv
@keep lda mz_ad
 cmp #4
 bcs @mv
 jsr mz_free
 bcs @mv
 lda #4
 sta mz_ad
@mv lda mz_ad
 cmp #4
 bcs @pd
 tax
 lda mz_dx
 clc
 adc mz_ddx,x
 sta mz_dx
 lda mz_ay
 ldy mz_ddy,x
 bmi @up
 beq @pd
 clc
 adc #2
 sta mz_ay
 jmp @pd
@up sec
 sbc #2
 sta mz_ay
@pd
 ; the tunnel
 lda mz_dx
 cmp #6
 bcs @t1
 lda #166
 sta mz_dx
 jmp @pe
@t1 cmp #170
 bcc @pe
 lda #8
 sta mz_dx
@pe
 ; ---- frightened time
 lda mz_fr
 ora mz_frh
 beq @gh
 lda mz_fr
 bne @f1
 dec mz_frh
@f1 dec mz_fr
 lda mz_fr
 ora mz_frh
 bne @gh
 ; back to normal
 ldx #1
@bk cpx #MZ_NG+1
 beq @gh
 lda mz_gs,x
 cmp #2
 bne @bn
 lda #1
 sta mz_gs,x
@bn inx
 jmp @bk
@gh
 ; ---- the ghosts
 ldx #1
@gl cpx #MZ_NG+1
 beq @gd
 stx mz_x
 jsr mz_ghost
 ldx mz_x
 inx
 jmp @gl
@gd
 ; ---- the fruit
#ifdef MZ_FRUIT
 lda mz_fruit
 bne @nofr
 lda mz_dots
 cmp #MZ_FRUITAT
 bcs @nofr
 lda #1
 sta mz_fruit
 lda #T_FRUIT
 ldx #MZ_PSC
 ldy #MZ_PSR
 jsr plot
@nofr
#endif
 jsr mz_sprites
 ; contact with the ghosts
 ldx #1
@ct cpx #MZ_NG+1
 beq @ce
 lda mz_gs,x
 beq @cn
 cmp #3
 beq @cn
 lda mz_dx,x
 sec
 sbc mz_dx
 clc
 adc #3
 cmp #7
 bcs @cn
 lda mz_ay,x
 sec
 sbc mz_ay
 clc
 adc #5
 cmp #11
 bcs @cn
 lda mz_gs,x
 cmp #2
 beq @eat
 lda #1
 rts
@eat lda #3
 sta mz_gs,x
 lda #100
 sta mz_gt,x
 stx mz_x
 lda mz_combo
 tax
 lda mz_pts,x
 ldx #0
 jsr addscore
 lda mz_combo
 cmp #3
 bcs @cb
 inc mz_combo
@cb ldx mz_x
 lda #SFX_BONUS
 jsr sfx
@cn inx
 jmp @ct
@ce lda mz_dots
 bne @ok
 lda #2
 rts
@ok lda #0
 rts

mz_pts .byt $20,$40,$80,$99

; one ghost, X = mz_x
mz_ghost
 ldx mz_x
 lda mz_gs,x
 bne @act
 ; waiting in the house
 dec mz_gt,x
 bne @r
 lda #1
 sta mz_gs,x
 lda #0
 sta mz_ad,x
 rts
@act cmp #3
 bne @live
 ; eaten: back after a while
 dec mz_gt,x
 bne @r
 lda #MZ_HOMEC
 sta mz_c
 lda #MZ_HOMER
 sta mz_r
 jsr mz_place
 lda #1
 sta mz_gs,x
 lda #0
 sta mz_ad,x
 rts
@live
 ; speed: ghosts skip frames, scared ones more
 lda mz_gs,x
 cmp #2
 beq @slow
 lda frame
 and mz_spd
 beq @r
 bne @go
@slow lda frame
 and #1
 bne @r
@go
 ; on a tile?
 lda mz_dx,x
 and #3
 bne @step
 lda mz_ay,x
 and #7
 cmp #2
 bne @step
 jsr mz_tile
 jsr mz_choose
@step ldx mz_x
 lda mz_ad,x
 cmp #4
 bcs @r
 tay
 lda mz_dx,x
 clc
 adc mz_ddx,y
 sta mz_dx,x
 lda mz_ddy,y
 beq @r
 bmi @u
 lda mz_ay,x
 clc
 adc #2
 sta mz_ay,x
 rts
@u lda mz_ay,x
 sec
 sbc #2
 sta mz_ay,x
@r
 ; the tunnel
 ldx mz_x
 lda mz_dx,x
 cmp #6
 bcs @t1
 lda #166
 sta mz_dx,x
 rts
@t1 cmp #170
 bcc @e
 lda #8
 sta mz_dx,x
@e rts

; the ghost X on tile mz_c, mz_r picks a direction
mz_choose
 ldx mz_x
 lda mz_ad,x
 cmp #4
 bcs @any
 tay
 lda mz_opp,y
 sta mz_t2          ; the way back is not allowed
 jmp @tgt
@any lda #9
 sta mz_t2
@tgt
 ; the target tile
 lda mz_pc
 sta mz_tc
 lda mz_pr
 sta mz_tr
 lda mz_gs,x
 cmp #2
 beq @rand
 lda mz_type-1,x
 beq @cands
 cmp #1
 beq @rand
 cmp #2
 bne @corner
 ; ambush: a few tiles ahead of the player
 lda mz_dir
 tay
 lda mz_pc
 clc
 adc mz_ddx,y
 adc mz_ddx,y
 adc mz_ddx,y
 adc mz_ddx,y
 sta mz_tc
 lda mz_pr
 clc
 adc mz_ddy,y
 adc mz_ddy,y
 adc mz_ddy,y
 adc mz_ddy,y
 sta mz_tr
 jmp @cands
@corner
 ; the corner of this ghost, for a while, then the player
 lda frame
 and #64
 beq @cands
 lda mz_x
 and #1
 beq @cl
 lda #36
 bne @cs
@cl lda #2
@cs sta mz_tc
 lda mz_x
 and #2
 beq @cu
 lda #21
 bne @cs2
@cu lda #2
@cs2 sta mz_tr
 jmp @cands
@rand lda #$ff
 sta mz_tc
@cands
 ; try the four directions
 lda #$ff
 sta mz_best
 lda #9
 sta mz_bd
 jsr random
 and #3
 sta mz_t3          ; random start for ties
 lda #0
 sta mz_cnt
@d lda mz_cnt
 clc
 adc mz_t3
 and #3
 sta mz_cand
 cmp mz_t2
 beq @next
 jsr mz_free
 bcc @next
 ; distance of the next tile to the target
 ldx mz_cand
 lda mz_tc
 cmp #$ff
 beq @rd
 lda mz_c
 clc
 adc mz_ddx,x
 sec
 sbc mz_tc
 bpl @a1
 eor #$ff
 clc
 adc #1
@a1 sta mz_t1
 lda mz_r
 clc
 adc mz_ddy,x
 sec
 sbc mz_tr
 bpl @a2
 eor #$ff
 clc
 adc #1
@a2 clc
 adc mz_t1
 jmp @cmp
@rd jsr random
 and #$3f
@cmp cmp mz_best
 bcs @next
 sta mz_best
 lda mz_cand
 sta mz_bd
@next inc mz_cnt
 lda mz_cnt
 cmp #4
 bne @d
 ldx mz_x
 lda mz_bd
 cmp #9
 bne @pick
 ; dead end: turn around
 lda mz_ad,x
 cmp #4
 bcs @none
 tay
 lda mz_opp,y
 sta mz_ad,x
 jmp @fix
@none lda #4
 sta mz_ad,x
 jmp @fix
@pick sta mz_ad,x
@fix rts
