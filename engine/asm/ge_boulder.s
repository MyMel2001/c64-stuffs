; ===========================================================================
; Boulder engine - dig through a cave, collect gems, avoid falling boulders and wandering creatures. The cave is the screen.
; Equates: T_DIRT T_STEEL T_BRICK T_PLAYER (2 frames) T_EXITC T_EXITO (2 frames) T_EXPL, objects T_BOULD (rest, falling)
;   T_GEM (rest, falling), T_EN (4 directions), BD_TICK BD_T1..BD_T4 (cumulative thresholds: gem, boulder, brick, empty)
;   BD_NEN BD_TIME0 BD_SEED
; ===========================================================================
bd_px    = gz
bd_py    = gz+1
bd_r     = gz+2
bd_c     = gz+3
bd_t     = gz+4
bd_gems  = gz+5          ; gems still needed
bd_time  = gz+6
bd_tick  = gz+7
bd_open  = gz+8
bd_ex    = gz+9
bd_ey    = gz+10
bd_dead  = gz+11
bd_t1    = gz+12
bd_t2    = gz+13
bd_p     = gz+14         ; 2
bd_q     = gz+16         ; 2
bd_ne    = gz+18         ; enemies found
bd_sec   = gz+19
bd_won   = gz+20
bd_t3    = gz+21
bd_x     = gz+22
bd_y     = gz+23
bd_d     = gz+24
bd_have  = gz+25         ; gems placed
bd_dir   = gz+26

g_init
g_newgame
 rts

g_respawn
g_newlevel
 ; the same cave every time this level is played
 lda level
 clc
 adc #BD_SEED
 sta rnd
 lda level
 asl
 asl
 eor #$5a
 ora #1
 sta rnd+1
 lda #0
 sta bd_have
 sta bd_open
 sta bd_dead
 sta bd_won
 sta bd_tick
 sta bd_sec
 ; steel border, the inside random
 lda #1
 sta bd_r
@row lda #0
 sta bd_c
@col ldx bd_c
 ldy bd_r
 lda bd_r
 cmp #1
 beq @steel
 cmp #23
 beq @steel
 lda bd_c
 beq @steel
 cmp #39
 beq @steel
 jsr random
 cmp #BD_T1
 bcc @gem
 cmp #BD_T2
 bcc @boul
 cmp #BD_T3
 bcc @brick
 cmp #BD_T4
 bcc @empty
 lda #T_DIRT
 bne @put
@gem inc bd_have
 lda #T_GEM
 bne @put
@boul lda #T_BOULD
 bne @put
@brick lda #T_BRICK
 bne @put
@empty lda #$20
 bne @put
@steel lda #T_STEEL
@put ldx bd_c
 ldy bd_r
 jsr plot
 inc bd_c
 lda bd_c
 cmp #40
 bne @col
 inc bd_r
 lda bd_r
 cmp #24
 bne @row
 ; at least a few gems
 ; the start corner
 lda #1
 sta bd_px
 lda #2
 sta bd_py
 ldx #1
 ldy #2
 lda #$20
 jsr plot
 ldx #2
 ldy #2
 lda #$20
 jsr plot
 ldx #1
 ldy #3
 lda #$20
 jsr plot
 ldx #2
 ldy #3
 lda #$20
 jsr plot
 ; gems needed: three quarters of those in the cave
 lda bd_have
 lsr
 sta bd_t1
 lsr
 clc
 adc bd_t1
 cmp #3
 bcs @gk
 lda #3
@gk sta bd_gems
 ; the exit
 jsr random
 and #7
 clc
 adc #30
 sta bd_ex
 jsr random
 and #7
 clc
 adc #14
 sta bd_ey
 ldx bd_ex
 ldy bd_ey
 lda #T_EXITC
 jsr plot
 ; the creatures
 lda #BD_NEN
 sta bd_t2
@en lda bd_t2
 beq @ed
 jsr random
 and #31
 clc
 adc #7
 sta bd_x
 jsr random
 and #15
 clc
 adc #6
 sta bd_y
 ldx bd_x
 ldy bd_y
 jsr getc
 cmp #T_STEEL
 beq @en
 ldx bd_x
 ldy bd_y
 lda #T_EN
 jsr plot
 ; a little room around it
 ldx bd_x
 dex
 ldy bd_y
 lda #$20
 jsr plot
 ldx bd_x
 inx
 ldy bd_y
 lda #$20
 jsr plot
 dec bd_t2
 jmp @en
@ed lda #BD_TIME0
 sta bd_time
 ; the player
 ldx bd_px
 ldy bd_py
 lda #T_PLAYER
 jsr plot
 lda #0
 rts

; ---------------------------------------------------------------- one frame
g_frame
 ; the exit blinks when open
 lda bd_open
 beq @nx
 lda frame
 and #8
 beq @e0
 lda #T_EXITO+1
 bne @e1
@e0 lda #T_EXITO
@e1 ldx bd_ex
 ldy bd_ey
 jsr plot
@nx
 ; the player blinks
 lda frame
 and #16
 beq @p0
 lda #T_PLAYER+1
 bne @p1
@p0 lda #T_PLAYER
@p1 ldx bd_px
 ldy bd_py
 jsr plot
 ; time: one second is 50 frames
 inc bd_sec
 lda bd_sec
 cmp #50
 bcc @nt
 lda #0
 sta bd_sec
 lda bd_time
 beq @nt
 dec bd_time
 bne @nt
 jmp bd_die
@nt
 ; status line
 lda frame
 and #7
 bne @ns
 lda #7
 sta tcol
 ldx #1
 ldy #24
 lda #<s_need
 sta ptr
 lda #>s_need
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda bd_gems
 ldx #6
 ldy #24
 jsr pdec3
 lda #7
 sta tcol
 ldx #12
 ldy #24
 lda #<s_time
 sta ptr
 lda #>s_time
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda bd_time
 ldx #17
 ldy #24
 jsr pdec3
@ns
 inc bd_tick
 lda bd_tick
 cmp #BD_TICK
 bcc @ret
 lda #0
 sta bd_tick
 jsr bd_player
 lda bd_won
 beq @cont
 lda #2
 rts
@cont jsr bd_phys
 lda bd_dead
 bne bd_die
@ret lda #0
 rts

bd_die
 ; explosion
 lda #1
 sta bd_dead
 ldx bd_px
 dex
 stx bd_x
 lda bd_py
 sec
 sbc #1
 sta bd_y
 lda #0
 sta bd_t
@er ldx bd_x
 ldy bd_y
 jsr getc
 cmp #T_STEEL
 beq @sk
 ldx bd_x
 ldy bd_y
 lda #T_EXPL
 jsr plot
@sk inc bd_x
 inc bd_t
 lda bd_t
 cmp #3
 bcc @er
 lda #0
 sta bd_t
 lda bd_px
 sec
 sbc #1
 sta bd_x
 inc bd_y
 lda bd_y
 sec
 sbc bd_py
 cmp #2
 bcc @er
 lda #1
 rts

s_need .byt 14,5,5,4,32,$ff
s_time .byt 20,9,13,5,32,$ff

; the player moves
bd_player
 lda joy
 and #15
 bne @mv
 rts
@mv
 ; pick one direction: up, down, left, right
 lda joy
 lsr
 bcs @up
 lsr
 bcs @down
 lsr
 bcs @left
 ldx #1
 ldy #0
 beq @go
@up ldx #0
 ldy #$ff
 bne @go
@down ldx #0
 ldy #1
 bne @go
@left ldx #$ff
 ldy #0
@go stx bd_t1
 sty bd_t2
 lda bd_px
 clc
 adc bd_t1
 sta bd_x
 lda bd_py
 clc
 adc bd_t2
 sta bd_y
 ldx bd_x
 ldy bd_y
 jsr getc
 cmp #$20
 beq @walk
 cmp #T_DIRT
 beq @walk
 cmp #T_GEM
 beq @gem
 cmp #T_EXITO
 beq @exit
 cmp #T_EXITO+1
 beq @exit
 cmp #T_BOULD
 bne @no
 ; push a boulder sideways into an empty cell
 lda bd_t2
 bne @no
 lda bd_x
 clc
 adc bd_t1
 tax
 ldy bd_y
 jsr getc
 cmp #$20
 bne @no
 lda bd_x
 clc
 adc bd_t1
 tax
 ldy bd_y
 lda #T_BOULD
 jsr plot
 lda #SFX_STEP
 jsr sfx
 jmp @walk
@gem lda bd_gems
 beq @g2
 dec bd_gems
 bne @g2
 ; the exit opens
 lda #1
 sta bd_open
 lda #SFX_BONUS
 jsr sfx
@g2 SCORE($10,0)
 lda #SFX_GET
 jsr sfx
 jmp @walk
@exit lda bd_open
 beq @no
 lda #1
 sta bd_won
 rts
@walk
 ; leave an empty cell, step in
 ldx bd_px
 ldy bd_py
 lda #$20
 jsr plot
 lda bd_x
 sta bd_px
 lda bd_y
 sta bd_py
 ldx bd_px
 ldy bd_py
 lda #T_PLAYER
 jsr plot
@no rts

; ---------------------------------------------------------------- physics and creatures
bd_phys
 lda #0
 sta bd_ne
 lda #22
 sta bd_r
@row ldy bd_r
 lda rowlo,y
 sta bd_p
 lda rowhi,y
 sta bd_p+1
 iny
 lda rowlo,y
 sta bd_q
 lda rowhi,y
 sta bd_q+1
 lda #1
 sta bd_c
@col jsr bd_one
inc bd_c
 lda bd_c
 cmp #39
 beq @rd
 jmp @col
@rd dec bd_r
 lda bd_r
 cmp #1
 beq @done
 jmp @row
@done
 ; the creatures move
 ldx #0
@ce cpx bd_ne
 bne @c1
 rts
@c1 stx bd_t3
 lda bd_ex2,x
 sta bd_x
 lda bd_ey2,x
 sta bd_y
 jsr bd_creature
 ldx bd_t3
 inx
 jmp @ce

bd_one
 ldy bd_c
 lda (bd_p),y
 sec
 sbc #T_BOULD
 cmp #8
 bcc *+5
 jmp @next
 tax
 lda bd_kind,x
 beq @rest
 cmp #1
 bne @cr
 jmp @fall
@cr ; a creature: remember it
 ldx bd_ne
 cpx #12
 bcc *+5
 jmp @next
 lda bd_c
 sta bd_ex2,x
 lda bd_r
 sta bd_ey2,x
 inc bd_ne
 jmp @next
@rest
 ; a resting boulder or gem: does it start to fall or roll?
 lda (bd_q),y
 cmp #$20
 bne @notempty
 ; falls
 lda (bd_p),y
 sta bd_t1
 inc bd_t1                 ; the falling version
 jsr bd_move_down
 jmp @next
@notempty
 cmp #T_BRICK
 beq @round
 sec
 sbc #T_BOULD
 cmp #4
 bcc *+5
 jmp @next
 ; a resting object below: round, so things roll off it (the falling ones are not)
 lda (bd_q),y
 sec
 sbc #T_BOULD
 and #1
 beq *+5
 jmp @next
@round
 ; roll left
 dey
 lda (bd_p),y
 cmp #$20
 bne @tryr
 lda (bd_q),y
 cmp #$20
 bne @tryr
 ldy bd_c
 lda (bd_p),y
 sta bd_t1
 inc bd_t1
 lda #$ff
 jsr bd_roll
 jmp @next
@tryr ldy bd_c
 iny
 lda (bd_p),y
 cmp #$20
 beq *+5
 jmp @next
 lda (bd_q),y
 cmp #$20
 beq *+5
 jmp @next
 ldy bd_c
 lda (bd_p),y
 sta bd_t1
 inc bd_t1
 lda #1
 jsr bd_roll
 jmp @next
@fall
 lda (bd_q),y
 cmp #$20
 bne @landed
 lda (bd_p),y
 sta bd_t1
 jsr bd_move_down
 jmp @next
@landed
 cmp #T_PLAYER
 beq @crush
 cmp #T_PLAYER+1
 beq @crush
 ; a creature under it dies and becomes gems
 sec
 sbc #T_EN
 cmp #4
 bcs @rest2
 lda #T_GEM
 sta bd_t1
 jsr bd_set_below
 jsr bd_clear_here
 lda #SFX_HIT
 jsr sfx
 SCORE($50,0)
 jmp @next
@rest2
 ; it settles
 lda (bd_p),y
 sec
 sbc #1
 sta bd_t1
 ldx bd_c
 ldy bd_r
 lda bd_t1
 jsr plot
 lda #SFX_STEP
 jsr sfx
 jmp @next
@crush lda #1
 sta bd_dead
@next rts

; the object tile in bd_t1 moves from (bd_c, bd_r) down one row
bd_move_down
 ldx bd_c
 ldy bd_r
 iny
 lda bd_t1
 jsr plot
 jsr bd_clear_here
 ldy bd_c
 rts

bd_clear_here
 ldx bd_c
 ldy bd_r
 lda #$20
 jmp plot

bd_set_below
 ldx bd_c
 ldy bd_r
 iny
 lda bd_t1
 jmp plot

; roll sideways: A = +1 or -1; the falling tile is in bd_t1
bd_roll
 sta bd_d
 lda bd_c
 clc
 adc bd_d
 tax
 ldy bd_r
 lda bd_t1
 jsr plot
 jsr bd_clear_here
 ldy bd_c
 rts

; the creature at (bd_x, bd_y) takes a step: it follows the wall on its left hand
bd_creature
 ldx bd_x
 ldy bd_y
 jsr getc
 sec
 sbc #T_EN
 cmp #4
 bcc @ok
 rts
@ok sta bd_dir
 ; try left
 lda bd_dir
 clc
 adc #3
 and #3
 jsr bd_look
 bne @nl
 lda bd_dir
 clc
 adc #3
 and #3
 sta bd_dir
 jmp @fwd
@nl lda bd_dir
 jsr bd_look
 beq @fwd
 ; blocked ahead: turn right and wait
 lda bd_dir
 clc
 adc #1
 and #3
 sta bd_dir
 ldx bd_x
 ldy bd_y
 lda bd_dir
 clc
 adc #T_EN
 jmp plot
@fwd
 ; look at the cell ahead: empty or the player
 lda bd_dir
 jsr bd_cell
 cmp #T_PLAYER
 beq @kill
 cmp #T_PLAYER+1
 beq @kill
 cmp #$20
 bne @stay
 ldx bd_x
 ldy bd_y
 lda #$20
 jsr plot
 lda bd_dir
 tax
 lda bd_x
 clc
 adc bd_ddx,x
 sta bd_x
 lda bd_y
 clc
 adc bd_ddy,x
 sta bd_y
 ldx bd_x
 ldy bd_y
 lda bd_dir
 clc
 adc #T_EN
 jsr plot
 ; next to the player?
 lda bd_x
 sec
 sbc bd_px
 clc
 adc #1
 cmp #3
 bcs @r
 lda bd_y
 sec
 sbc bd_py
 clc
 adc #1
 cmp #3
 bcs @r
@kill lda #1
 sta bd_dead
@stay
@r rts

; A = direction: zero flag set if the cell ahead of (bd_x, bd_y) is free (empty or the player)
bd_look
 jsr bd_cell
 cmp #$20
 rts

; the tile one step from (bd_x, bd_y) in direction A
bd_cell
 tax
 lda bd_x
 clc
 adc bd_ddx,x
 pha
 lda bd_y
 clc
 adc bd_ddy,x
 tay
 pla
 tax
 jmp getc

bd_ddx .byt 0,1,0,$ff
bd_ddy .byt $ff,0,1,0
; the kind of each object tile: 0 resting, 1 falling, 2 creature
bd_kind .byt 0,1,0,1,2,2,2,2
bd_ex2 .dsb 12,0
bd_ey2 .dsb 12,0
