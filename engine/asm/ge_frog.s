; ===========================================================================
; Lane crossing engine - rows of roads and rivers scroll sideways; cross them to reach the home slots.
; Equates: T_SLOT T_FILLED T_HZ0 T_HZ1 (hazard tiles on the roads) T_LG0 T_LG1 (logs) T_WATER FR_NLEV FR_HOMES FR_TIME SP_FROG
; Data: fr_levlo fr_levhi: per level 23 rows (rows 1-23) of: type (0 safe 1 road 2 river 3 home), direction (0 left 1 right), period, 40 tiles
; ===========================================================================
fr_col   = gz
fr_row   = gz+1
fr_best  = gz+2
fr_homes = gz+3
fr_time  = gz+4
fr_sec   = gz+5
fr_y     = gz+6
fr_c     = gz+7
fr_i     = gz+8
fr_dead  = gz+9
fr_t     = gz+10
fr_lp    = gz+11         ; 2 (level pointer)
fr_bp    = gz+13         ; 2
fr_lvl   = gz+15

g_init
g_newgame
 rts

g_newlevel
 lda #0
 sta fr_homes
g_respawn
 lda level
 lsr
 cmp #6
 bcc @lv
 lda #6
@lv sta fr_lvl
 lda #1
 sta fr_dead
 ; the level data
 lda level
 sec
 sbc #1
@m cmp #FR_NLEV
 bcc @ok
 sbc #FR_NLEV
 bcs @m
@ok tax
 lda fr_levlo,x
 sta fr_lp
 lda fr_levhi,x
 sta fr_lp+1
 ; filled home slots stay filled: the home row is only copied the first time
 lda fr_homes
 bne @keep
 lda #1
 sta fr_y
@row ldy #0
 ldx fr_y
 lda (fr_lp),y
 sta fr_ty,x
 iny
 lda (fr_lp),y
 sta fr_dr,x
 iny
 lda (fr_lp),y
 sta fr_pd,x
 lda #0
 sta fr_off,x
 txa
 sta fr_cn,x
 ; copy the 40 tiles into the lane buffer
 lda fr_bl,x
 sta fr_bp
 lda fr_bh,x
 sta fr_bp+1
 ldy #0
@cp sty fr_t
 tya
 clc
 adc #3
 tay
 lda (fr_lp),y
 ldy fr_t
 sta (fr_bp),y
 iny
 cpy #40
 bne @cp
 ; next row
 lda fr_lp
 clc
 adc #43
 sta fr_lp
 bcc @n
 inc fr_lp+1
@n inc fr_y
 lda fr_y
 cmp #24
 bne @row
@keep
 ; draw everything
 lda #1
 sta fr_y
@dr jsr fr_draw
 inc fr_y
 lda fr_y
 cmp #24
 bne @dr
 ; the frog
 lda #20
 sta fr_col
 lda #23
 sta fr_row
 sta fr_best
 lda #FR_TIME
 sta fr_time
 lda #0
 sta fr_sec
 sta fr_dead
 lda #SP_FROG
 sta sppt
 lda #5
 sta spcol
 lda #$ff
 sta spmc
 lda #0
 sta spmsb
 sta spxe
 sta spye
 lda #1
 sta spen
 jsr fr_place
 lda #0
 rts

; sprite position from the frog's cell
fr_place
 lda fr_col
 asl
 asl
 asl
 sta spx
 lda #0
 rol
 sta fr_t
 lda spx
 clc
 adc #24
 sta spx
 bcc @n
 inc fr_t
@n lda fr_t
 sta spmsb
 lda fr_row
 asl
 asl
 asl
 clc
 adc #50
 sta spy
 rts

; draw row fr_y from its buffer and offset
fr_draw
 ldx fr_y
 lda fr_bl,x
 sta fr_bp
 lda fr_bh,x
 sta fr_bp+1
 lda rowlo,x
 sta ptr
 sta ptr2
 lda rowhi,x
 sta ptr+1
 clc
 adc #$98
 sta ptr2+1
 lda fr_off,x
 sta fr_i
 ldy #0
@l sty fr_c
 ldy fr_i
 lda (fr_bp),y
 iny
 cpy #40
 bne @w
 ldy #0
@w sty fr_i
 ldy fr_c
 sta (ptr),y
 tax
 lda tilecol,x
 sta (ptr2),y
 iny
 cpy #40
 bne @l
 rts

g_frame
 ; time
 inc fr_sec
 lda fr_sec
 cmp #50
 bcc @nt
 lda #0
 sta fr_sec
 dec fr_time
 bne @nt
 jmp fr_die
@nt
 lda frame
 and #7
 bne @ns
 lda #7
 sta tcol
 ldx #1
 ldy #24
 lda #<s_time
 sta ptr
 lda #>s_time
 sta ptr+1
 jsr print
 lda #3
 sta tcol
 lda fr_time
 ldx #7
 ldy #24
 jsr pdec3
@ns
 ; the frog hops
 lda joyn
 and #1
 beq @a
 lda fr_row
 cmp #2
 bcc @a
 dec fr_row
 jsr @hop
 lda fr_row
 cmp fr_best
 bcs @a
 sta fr_best
 SCORE(1,0)
@a lda joyn
 and #2
 beq @b
 lda fr_row
 cmp #23
 bcs @b
 inc fr_row
 jsr @hop
@b lda joyn
 and #4
 beq @c
 lda fr_col
 beq @c
 dec fr_col
 jsr @hop
@c lda joyn
 and #8
 beq @d
 lda fr_col
 cmp #39
 bcs @d
 inc fr_col
 jsr @hop
@d
 ; the lanes scroll
 lda #1
 sta fr_y
@lane ldx fr_y
 lda fr_ty,x
 beq @nx
 cmp #3
 beq @nx
 dec fr_cn,x
 bne @nx
 ; speed up with the level
 lda fr_pd,x
 sec
 sbc fr_lvl
 bcs @pk
 lda #1
@pk cmp #1
 bcs @ps
 lda #1
@ps sta fr_cn,x
 lda fr_dr,x
 beq @left
 dec fr_off,x
 bpl @sh
 lda #39
 sta fr_off,x
 bne @sh
@left inc fr_off,x
 lda fr_off,x
 cmp #40
 bcc @sh
 lda #0
 sta fr_off,x
@sh jsr fr_draw
 ; the frog rides a log
 lda fr_row
 cmp fr_y
 bne @nx
 ldx fr_y
 lda fr_ty,x
 cmp #2
 bne @nx
 lda fr_dr,x
 beq @rl
 inc fr_col
 lda fr_col
 cmp #40
 bcc @nx
 jmp fr_die
@rl lda fr_col
 beq @dd
 dec fr_col
 jmp @nx
@dd jmp fr_die
@nx inc fr_y
 lda fr_y
 cmp #24
 beq @ld
 jmp @lane
@ld jsr fr_place
 ; where is the frog?
 ldx fr_col
 ldy fr_row
 jsr getc
 sta fr_t
 ldx fr_row
 lda fr_ty,x
 beq @safe
 cmp #1
 beq @road
 cmp #2
 beq @river
 ; the home row
 lda fr_t
 cmp #T_SLOT
 beq @home
 jmp fr_die
@road lda fr_t
 cmp #T_HZ0
 bcc @safe
 cmp #T_HZ1+1
 bcs @safe
 jmp fr_die
@river lda fr_t
 cmp #T_LG0
 bcc @wet
 cmp #T_LG1+1
 bcc @safe
@wet jmp fr_die
@safe lda #0
 rts
@hop lda #SFX_STEP
 jmp sfx
@home
 ; fill the slot (and its neighbour)
 ldx fr_col
 jsr fr_fill
 ldx fr_col
 dex
 ldy #1
 jsr getc
 cmp #T_SLOT
 bne @r2
 ldx fr_col
 dex
 jsr fr_fill
 jmp @sc
@r2 ldx fr_col
 inx
 ldy #1
 jsr getc
 cmp #T_SLOT
 bne @sc
 ldx fr_col
 inx
 jsr fr_fill
@sc SCORE(0,1)
 lda fr_time
 sta fr_t
@bt SCORE(1,0)
 dec fr_t
 bne @bt
 lda #SFX_BONUS
 jsr sfx
 inc fr_homes
 lda fr_homes
 cmp #FR_HOMES
 bcc @more
 lda #0
 sta spen
 lda #2
 rts
@more
 ; the next frog
 lda #20
 sta fr_col
 lda #23
 sta fr_row
 sta fr_best
 lda #FR_TIME
 sta fr_time
 lda #0
 rts

fr_fill
 lda #T_FILLED
 sta fr_buf,x
 ldy #1
 jmp plot

fr_ty .dsb 24,0
fr_dr .dsb 24,0
fr_pd .dsb 24,0
fr_off .dsb 24,0
fr_cn .dsb 24,0
fr_buf .dsb 920,0

fr_die
 lda #0
 sta spen
 lda #1
 rts

s_time .byt 20,9,13,5,32,$ff
