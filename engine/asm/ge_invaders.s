; ===========================================================================
; Invaders engine - a block of aliens made of characters, a ship, a bullet, bombs and a bonus ship (sprites).
; Equates: IV_ROWS IV_COLS IV_FIRE (frames between bombs) IV_SPEED (frames per step at the start) IV_NSH (shields)
;   T_AL (aliens: type*4 + frame*2 + half, 3 types) T_SH (shield, 3 damage states) T_WALL SP_SHIP SP_BUL SP_BOMB SP_UFO
;   IV_PY (ship sprite y) defines: IV_RAPID (hold fire) IV_UFO
; Data: iv_shx (shield columns)
; ===========================================================================
iv_px    = gz            ; ship x in half pixels
iv_bx    = gz+1          ; bullet x
iv_by    = gz+2          ; bullet y, 0 = none
iv_fx    = gz+3
iv_fy    = gz+4
iv_dir   = gz+5
iv_ft    = gz+6
iv_fi    = gz+7
iv_anim  = gz+8
iv_n     = gz+9          ; aliens alive
iv_cd    = gz+10
iv_bt    = gz+11
iv_r     = gz+12
iv_c     = gz+13
iv_t1    = gz+14
iv_t2    = gz+15
iv_t3    = gz+16
iv_bbx   = gz+17         ; bomb 0 x (half px)
iv_bby   = gz+18         ; bomb 0 y, 0 none
iv_cbx   = gz+19         ; bomb 1
iv_cby   = gz+20
iv_ux    = gz+21         ; ufo x half px
iv_ut    = gz+22         ; ufo timer (frames until it appears) / 0 when flying
iv_ud    = gz+23         ; ufo direction
iv_uon   = gz+24
iv_inv   = gz+25         ; invasion flag
iv_x     = gz+26
iv_y     = gz+27
iv_cell  = gz+28
iv_lo    = gz+29

g_init
g_newgame
 rts

g_newlevel
 ; walls: none; shields
 lda #0
 sta iv_inv
 sta iv_by
 sta iv_bby
 sta iv_cby
 sta iv_uon
 ldx #0
@sh cpx #IV_NSH
 beq @shd
 lda iv_shx,x
 sta iv_x
 stx iv_t1
 lda #T_SH
 ldy #IV_SHROW
 ldx iv_x
 jsr plot
 ldx iv_x
 inx
 ldy #IV_SHROW
 lda #T_SH
 jsr plot
 ldx iv_x
 inx
 inx
 ldy #IV_SHROW
 lda #T_SH
 jsr plot
 ldx iv_x
 ldy #IV_SHROW+1
 lda #T_SH
 jsr plot
 ldx iv_x
 inx
 inx
 ldy #IV_SHROW+1
 lda #T_SH
 jsr plot
 ldx iv_t1
 inx
 jmp @sh
@shd
 ; the aliens
 ldx #0
 lda #1
@al sta iv_al,x
 inx
 cpx #72
 bne @al
 lda #IV_ROWS*IV_COLS
 sta iv_n
 lda #2
 sta iv_fx
 lda level
 sec
 sbc #1
 and #3
 clc
 adc #3
 sta iv_fy
 lda #0
 sta iv_dir
 sta iv_anim
 lda #IV_SPEED
 sta iv_fi
 lda #1
 sta iv_ft
 lda #IV_FIRE
 sta iv_bt
 lda #250
 sta iv_ut
 jsr iv_drawall
 jmp iv_serve

g_respawn
iv_serve
 lda #82
 sta iv_px
 lda #0
 sta iv_by
 sta iv_bby
 sta iv_cby
 lda #SP_SHIP
 sta sppt
 lda #SP_BUL
 sta sppt+1
 lda #SP_BOMB
 sta sppt+2
 sta sppt+3
 lda #SP_UFO
 sta sppt+4
 lda #1
 sta spcol
 lda #7
 sta spcol+1
 lda #2
 sta spcol+2
 sta spcol+3
 lda #4
 sta spcol+4
 lda #$11
 sta spmc          ; ship and ufo multicolour
 lda #PY
 sta spy
 jsr iv_sprites
 rts

; ship, bullet, bombs and ufo on the sprite registers
iv_sprites
 lda #0
 sta iv_t3          ; msb bits
 lda #1
 sta iv_t2          ; enable bits
 lda iv_px
 asl
 sta spx
 bcc @a
 lda iv_t3
 ora #1
 sta iv_t3
@a lda iv_by
 beq @nb
 lda iv_t2
 ora #2
 sta iv_t2
 lda iv_bx
 asl
 sta spx+1
 bcc @b
 lda iv_t3
 ora #2
 sta iv_t3
@b lda iv_by
 sta spy+1
@nb lda iv_bby
 beq @nc
 lda iv_t2
 ora #4
 sta iv_t2
 lda iv_bbx
 asl
 sta spx+2
 bcc @c
 lda iv_t3
 ora #4
 sta iv_t3
@c lda iv_bby
 sta spy+2
@nc lda iv_cby
 beq @nd
 lda iv_t2
 ora #8
 sta iv_t2
 lda iv_cbx
 asl
 sta spx+3
 bcc @d
 lda iv_t3
 ora #8
 sta iv_t3
@d lda iv_cby
 sta spy+3
@nd lda iv_uon
 beq @ne
 lda iv_t2
 ora #16
 sta iv_t2
 lda iv_ux
 asl
 sta spx+4
 bcc @e
 lda iv_t3
 ora #16
 sta iv_t3
@e lda #62
 sta spy+4
@ne lda iv_t3
 sta spmsb
 lda iv_t2
 sta spen
 rts

; ---- the aliens
; the alien at row iv_r, column iv_c: draw (A = 1) or erase (A = 0)
iv_draw
 sta iv_t1
 lda iv_c
 sta iv_t2
 asl
 clc
 adc iv_t2
 clc
 adc iv_fx
 sta iv_x
 lda iv_r
 asl
 clc
 adc iv_fy
 sta iv_y
 lda iv_t1
 beq @er
 ; the tile: type by row, frame
 ldx iv_r
 lda iv_type,x
 asl
 asl
 ldx iv_anim
 beq @f0
 clc
 adc #2
@f0 clc
 adc #T_AL
 sta iv_t3
 ldx iv_x
 ldy iv_y
 jsr plot
 ldx iv_x
 inx
 ldy iv_y
 lda iv_t3
 clc
 adc #1
 jmp plot
@er ldx iv_x
 ldy iv_y
 lda #$20
 jsr plot
 ldx iv_x
 inx
 ldy iv_y
 lda #$20
 jmp plot

; erase (A = 0) or draw (A = 1) every living alien
iv_all
 sta iv_lo
 lda #0
 sta iv_r
@r lda #0
 sta iv_c
@c ldx iv_r
 lda iv_rowoff,x
 clc
 adc iv_c
 tax
 lda iv_al,x
 beq @n
 lda iv_lo
 jsr iv_draw
@n inc iv_c
 lda iv_c
 cmp #IV_COLS
 bne @c
 inc iv_r
 lda iv_r
 cmp #IV_ROWS
 bne @r
 rts

iv_drawall
 lda #1
 jmp iv_all

; ---- one step of the formation
iv_step
 lda #0
 jsr iv_all
 lda iv_anim
 eor #1
 sta iv_anim
 ; the edge: the formation is IV_COLS*3-1 wide
 lda iv_dir
 bne @left
 lda iv_fx
 cmp #39-IV_COLS*3+1
 bcs @drop
 inc iv_fx
 jmp @dr
@left lda iv_fx
 cmp #2
 beq @drop
 dec iv_fx
 jmp @dr
@drop lda iv_dir
 eor #1
 sta iv_dir
 inc iv_fy
@dr lda #1
 jsr iv_all
 ; the lowest living row touching the ground?
 lda iv_fy
 clc
 adc #IV_ROWS*2
 cmp #21
 bcc @ok
 lda #1
 sta iv_inv
@ok lda #SFX_STEP
 jmp sfx

; ---- the main frame
g_frame
 ; ship
 lda joy
 and #4
 beq @nl
 lda iv_px
 cmp #16
 bcc @nl
 dec iv_px
 dec iv_px
@nl lda joy
 and #8
 beq @nr
 lda iv_px
 cmp #158
 bcs @nr
 inc iv_px
 inc iv_px
@nr
 ; the bullet
 lda iv_cd
 beq @nc
 dec iv_cd
@nc lda iv_by
 bne @bul
#ifdef IV_RAPID
 lda joy
#else
 lda joyn
#endif
 and #16
 beq @nobul
 lda iv_cd
 bne @nobul
 lda #IV_PY0
 sta iv_by
 lda iv_px
 sta iv_bx
 lda #SFX_SHOT
 jsr sfx
 lda #IV_COOL
 sta iv_cd
 jmp @nobul
@bul lda iv_by
 sec
 sbc #7
 sta iv_by
 cmp #58
 bcs @bk
 lda #0
 sta iv_by
 jmp @nobul
@bk jsr iv_bulhit
@nobul
 ; the formation steps
 dec iv_ft
 bne @nostep
 jsr iv_interval
 jsr iv_step
@nostep
 lda iv_inv
 beq @ni
 lda #3
 rts
@ni
 ; bombs
 dec iv_bt
 bne @nobomb
 lda #IV_FIRE
 sta iv_bt
 jsr iv_dropbomb
@nobomb
 jsr iv_movebombs
 lda iv_t3
 bne @hit
 ; the bonus ship
#ifdef IV_UFO
 jsr iv_ufo
#endif
 jsr iv_sprites
 lda iv_n
 bne @go
 lda #2
 rts
@go lda #0
 rts
@hit lda #1
 rts

; frames until the next step: faster with fewer aliens
iv_interval
 lda iv_n
 lsr
 lsr
 clc
 adc #IV_MIN
 cmp iv_fi
 bcc @a
 lda iv_fi
@a sta iv_ft
 rts

; the player's bullet against the tiles
iv_bulhit
 ; column = (x*2 + 12 - 24) / 8  = (x - 6) / 4
 lda iv_bx
 sec
 sbc #6
 bcc @r
 lsr
 lsr
 sta iv_c
 lda iv_by
 sec
 sbc #50
 bcc @r
 lsr
 lsr
 lsr
 sta iv_r
 tay
 ldx iv_c
 jsr getc
 cmp #T_AL
 bcc @sh
 cmp #T_AL+12
 bcs @sh
 jmp iv_kill
@sh cmp #T_SH
 bcc @ufo
 cmp #T_SH+3
 bcs @ufo
 ; a shield is damaged
 clc
 adc #1
 cmp #T_SH+3
 bcc @dm
 lda #$20
@dm ldx iv_c
 ldy iv_r
 jsr plot
 lda #0
 sta iv_by
 lda #SFX_HIT
 jmp sfx
@ufo
#ifdef IV_UFO
 lda iv_uon
 beq @r
 lda iv_by
 cmp #70
 bcs @r
 lda iv_bx
 sec
 sbc iv_ux
 clc
 adc #12
 cmp #24
 bcs @r
 ; bonus ship hit
 lda #0
 sta iv_by
 sta iv_uon
 lda #250
 sta iv_ut
 SCORE($50,1)
 lda #SFX_BONUS
 jmp sfx
#endif
@r rts

; the alien under tile (iv_c, iv_r) is shot
iv_kill
 lda iv_c
 sec
 sbc iv_fx
 bcc @r
 ldx #0
@d cmp #3
 bcc @dd
 sbc #3
 inx
 bne @d
@dd stx iv_cell        ; column index of the alien
 lda iv_r
 sec
 sbc iv_fy
 bcc @r
 lsr
 sta iv_t1             ; row index
 tax
 lda iv_rowoff,x
 clc
 adc iv_cell
 tax
 lda iv_al,x
 beq @r
 lda #0
 sta iv_al,x
 dec iv_n
 lda #0
 sta iv_by
 lda iv_cell
 sta iv_c
 lda iv_t1
 sta iv_r
 lda #0
 jsr iv_draw
 ; score by row type
 ldx iv_r
 lda iv_pts,x
 ldx #0
 jsr addscore
 lda #SFX_HIT
 jmp sfx
@r rts

; a new bomb from the lowest alien of a random column
iv_dropbomb
 lda iv_bby
 beq @use0
 lda iv_cby
 beq @use1
 rts
@use0 lda #0
 beq @go
@use1 lda #1
@go sta iv_t2
 ; a random column that still has aliens
 lda #8
 sta iv_t1
@try jsr random
 and #15
@m cmp #IV_COLS
 bcc @c
 sbc #IV_COLS
 jmp @m
@c sta iv_c
 ; lowest living alien in that column
 ldx #IV_ROWS-1
@f stx iv_r
 lda iv_rowoff,x
 clc
 adc iv_c
 tay
 lda iv_al,y
 bne @found
 dex
 bpl @f
 dec iv_t1
 bne @try
 rts
@found
 ; screen position to pixels: the sprite is centred on the alien: half px = (fx + c*3)*4 + 10
 lda iv_c
 asl
 clc
 adc iv_c
 clc
 adc iv_fx
 asl
 asl
 clc
 adc #10
 sta iv_x
 lda iv_r
 asl
 clc
 adc iv_fy
 asl
 asl
 asl
 clc
 adc #50+8
 sta iv_y
 lda iv_t2
 bne @b1
 lda iv_x
 sta iv_bbx
 lda iv_y
 sta iv_bby
 rts
@b1 lda iv_x
 sta iv_cbx
 lda iv_y
 sta iv_cby
 rts

; move the bombs; iv_t3 = 1 if the ship is hit
iv_movebombs
 lda #0
 sta iv_t3
 lda iv_bby
 beq @b2
 clc
 adc #IV_BSPEED
 sta iv_bby
 lda iv_bbx
 sta iv_x
 lda iv_bby
 sta iv_y
 jsr iv_bombcheck
 lda iv_y
 sta iv_bby
@b2 lda iv_cby
 beq @r
 clc
 adc #IV_BSPEED
 sta iv_cby
 lda iv_cbx
 sta iv_x
 lda iv_cby
 sta iv_y
 jsr iv_bombcheck
 lda iv_y
 sta iv_cby
@r rts

; the bomb at (iv_x, iv_y): hits a shield, the ship or the ground; iv_y = 0 when gone
iv_bombcheck
 lda iv_y
 cmp #PY-4
 bcc @tile
 cmp #PY+16
 bcs @gone
 ; the ship is as wide as 24 pixels: 12 half pixels
 lda iv_x
 sec
 sbc iv_px
 clc
 adc #8
 cmp #16
 bcs @tile
 lda #1
 sta iv_t3
 lda #0
 sta iv_y
 rts
@gone lda #0
 sta iv_y
 rts
@tile lda iv_x
 sec
 sbc #6
 bcc @r
 lsr
 lsr
 sta iv_c
 lda iv_y
 clc
 adc #6
 sec
 sbc #50
 bcc @r
 lsr
 lsr
 lsr
 sta iv_r
 tay
 ldx iv_c
 jsr getc
 cmp #T_SH
 bcc @r
 cmp #T_SH+3
 bcs @r
 clc
 adc #1
 cmp #T_SH+3
 bcc @dm
 lda #$20
@dm ldx iv_c
 ldy iv_r
 jsr plot
 lda #0
 sta iv_y
@r rts

#ifdef IV_UFO
iv_ufo
 lda iv_uon
 bne @fly
 dec iv_ut
 bne @r
 ; launch it
 lda #1
 sta iv_uon
 lda #IV_UFOWAIT
 sta iv_ut
 lda frame
 and #1
 sta iv_ud
 beq @fromleft
 lda #164
 sta iv_ux
 rts
@fromleft lda #10
 sta iv_ux
 rts
@fly lda iv_ud
 bne @west
 inc iv_ux
 inc iv_ux
 lda iv_ux
 cmp #168
 bcc @r
 lda #0
 sta iv_uon
 rts
@west dec iv_ux
 dec iv_ux
 lda iv_ux
 cmp #8
 bcs @r
 lda #0
 sta iv_uon
@r rts
#endif

iv_rowoff .byt 0,12,24,36,48,60
iv_pts .byt $30,$20,$20,$10,$10,$10
iv_al .dsb 72,1
