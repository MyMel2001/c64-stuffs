; ===========================================================================
; Merge engine - slide numbered tiles; equal tiles merge into the next number (2048 and friends).
; Equates: MG_N (grid size 3-6), MG_GOAL (exponent to reach, level adds nothing), MG_GOAL1 (added per level, max cap), MG_START (tiles at the start),
;   MG_SPAWN (tiles added per move 1-2), MG_MOVES (move limit per board, 0 = none), T_K (first of 4 kinds x 7 colours: T,B,L,R), T_E (empty centre), T_WALL
; Data: mg_walls: list of (row, col) ending $ff; mg_txt (4 chars per exponent, 17 exponents)
; ===========================================================================
mg_ox    = gz
mg_oy    = gz+1
mg_dir   = gz+2
mg_l     = gz+3
mg_i     = gz+4
mg_dst   = gz+5
mg_lm    = gz+6
mg_moved = gz+7
mg_ix    = gz+8
mg_t     = gz+9
mg_r     = gz+10
mg_c     = gz+11
mg_step  = gz+12
mg_goal  = gz+13
mg_hit   = gz+14
mg_mv    = gz+15
mg_t2    = gz+16
mg_cnt   = gz+17
mg_v     = gz+18
mg_k     = gz+19

g_init
g_newgame
 rts

g_newlevel
g_respawn
 lda #MG_GOAL
 clc
 adc level
 sec
 sbc #1
 cmp #16
 bcc @g
 lda #15
@g sta mg_goal
 ; clear the grid
 ldx #63
 lda #0
@c sta mg_g,x
 dex
 bpl @c
 ; the walls
 ldy #0
@w lda mg_walls,y
 cmp #$ff
 beq @wd
 asl
 asl
 asl
 clc
 adc mg_walls+1,y
 tax
 lda #255
 sta mg_g,x
 iny
 iny
 bne @w
@wd
 ; origin
 lda #40
 sec
 sbc #MG_N*6
 lsr
 sta mg_ox
 lda #24
 sec
 sbc #MG_N*3
 lsr
 sta mg_oy
 lda #MG_START
 sta mg_cnt
@sp jsr mg_spawn
 dec mg_cnt
 bne @sp
 lda #MG_MOVES
 sta mg_mv
 jsr mg_drawall
 lda #0
 rts

; a new tile on a random empty cell
mg_spawn
@try jsr random
 and #7
 cmp #MG_N
 bcs @try
 sta mg_r
 jsr random
 and #7
 cmp #MG_N
 bcs @try
 sta mg_c
 lda mg_r
 asl
 asl
 asl
 ora mg_c
 tax
 lda mg_g,x
 bne @try
 jsr random
 and #7
 lda #1
 sta mg_g,x
 jsr random
 and #7
 bne @d
 lda #2
 sta mg_g,x
@d rts

g_frame
 lda joyn
 and #15
 bne @m
 rts
@m lsr
 bcs @up
 lsr
 bcs @down
 lsr
 bcs @left
 ; right
 lda #3
 bne @go
@up lda #0
 beq @go
@down lda #1
 bne @go
@left lda #2
@go sta mg_dir
 jsr mg_move
 lda mg_moved
 bne @did
 rts
@did
 lda #SFX_STEP
 jsr sfx
 ; the move limit
 lda #MG_MOVES
 beq @nl
 dec mg_mv
@nl
 ; a goal tile?
 lda mg_hit
 bne @won
 ; new tiles
 lda #MG_SPAWN
 sta mg_cnt
@s2 jsr mg_empties
 beq @full
 jsr mg_spawn
 dec mg_cnt
 bne @s2
@full jsr mg_drawall
 ; the end: no free cell and no merge possible, or out of moves
 lda #MG_MOVES
 beq @nm
 lda mg_mv
 beq @lose
@nm jsr mg_empties
 bne @ok
 jsr mg_canmove
 bcs @ok
@lose lda #1
 rts
@ok lda #0
 rts
@won jsr mg_drawall
 lda #2
 rts

; Z set when there is no empty cell
mg_empties
 ldy #0
 ldx #0
@r stx mg_r
 ldx #0
@c stx mg_c
 lda mg_r
 asl
 asl
 asl
 ora mg_c
 tax
 lda mg_g,x
 bne @n
 iny
@n ldx mg_c
 inx
 cpx #MG_N
 bne @c
 ldx mg_r
 inx
 cpx #MG_N
 bne @r
 tya
 rts

; carry set when two neighbours match (or are... any equal pair, not walls)
mg_canmove
 lda #0
 sta mg_r
@r lda #0
 sta mg_c
@c lda mg_r
 asl
 asl
 asl
 ora mg_c
 tax
 lda mg_g,x
 beq @n
 cmp #255
 beq @n
 ; right neighbour
 ldy mg_c
 iny
 cpy #MG_N
 bcs @dn
 cmp mg_g+1,x
 beq @yes
@dn ldy mg_r
 iny
 cpy #MG_N
 bcs @n
 cmp mg_g+8,x
 beq @yes
@n inc mg_c
 lda mg_c
 cmp #MG_N
 bne @c
 inc mg_r
 lda mg_r
 cmp #MG_N
 bne @r
 clc
 rts
@yes sec
 rts

; slide and merge all lines in mg_dir
mg_move
 lda #0
 sta mg_moved
 sta mg_hit
 sta mg_l
@line
 ; the start index and step of this line
 ldx mg_dir
 lda mg_l
 cpx #2
 bcs @horiz
 ; vertical: line = column
 cpx #1
 beq @dn
 sta mg_ix                  ; up: from the top row
 lda #8
 bne @st
@dn clc
 adc #(MG_N-1)*8
 sta mg_ix
 lda #$f8
 bne @st
@horiz asl
 asl
 asl
 cpx #3
 beq @rt
 sta mg_ix
 lda #1
 bne @st
@rt clc
 adc #MG_N-1
 sta mg_ix
 lda #$ff
@st sta mg_step
 ; walk the line
 lda #0
 sta mg_i
 sta mg_lm
 ; mg_dst holds the index of the next free slot (as an offset along the line)
 sta mg_dst
@cell
 ; cell i
 lda mg_i
 jsr mg_idx
 tax
 lda mg_g,x
 beq @next
 cmp #255
 bne @tile
 ; a wall: nothing moves across it
 lda mg_i
 clc
 adc #1
 sta mg_dst
 lda #0
 sta mg_lm
 beq @next
@tile
 sta mg_v
 lda mg_lm
 beq @place
 ; try to merge with the tile placed last (at dst-1)
 lda mg_dst
 sec
 sbc #1
 jsr mg_idx
 tay
 lda mg_g,y
 cmp mg_v
 bne @place
 ; merge
 clc
 adc #1
 sta mg_g,y
 stx mg_t
 sty mg_t2
 cmp mg_goal
 bcc @ng
 lda #1
 sta mg_hit
@ng ldx mg_g,y
 lda mg_sclo,x
 pha
 lda mg_schi,x
 tax
 pla
 jsr addscore
 ldx mg_t
 lda #0
 sta mg_g,x
 sta mg_lm
 lda #1
 sta mg_moved
 jmp @next
@place
 ; move the tile to dst
 lda mg_dst
 jsr mg_idx
 tay
 txa
 sty mg_t2
 cmp mg_t2
 beq @stay
 lda mg_v
 sta mg_g,y
 lda #0
 sta mg_g,x
 lda #1
 sta mg_moved
@stay lda #1
 sta mg_lm
 inc mg_dst
@next inc mg_i
 lda mg_i
 cmp #MG_N
 beq @ld
 jmp @cell
@ld inc mg_l
 lda mg_l
 cmp #MG_N
 beq @done
 jmp @line
@done rts

; A = position along the line -> A = grid index
mg_idx
 sta mg_k
 lda mg_ix
 ldy mg_step
 bmi @neg
 ; positive step: add k times step (1 or 8)
 cpy #1
 beq @one
 lda mg_k
 asl
 asl
 asl
 clc
 adc mg_ix
 rts
@one lda mg_ix
 clc
 adc mg_k
 rts
@neg cpy #$ff
 beq @m1
 lda mg_k
 asl
 asl
 asl
 sta mg_t
 lda mg_ix
 sec
 sbc mg_t
 rts
@m1 lda mg_ix
 sec
 sbc mg_k
 rts

; ------------------------------------------------------------- drawing
mg_drawall
 lda #0
 sta mg_r
@r lda #0
 sta mg_c
@c jsr mg_cell
 inc mg_c
 lda mg_c
 cmp #MG_N
 bne @c
 inc mg_r
 lda mg_r
 cmp #MG_N
 bne @r
 rts

; draw cell (mg_r, mg_c): 6 x 3 characters
mg_cell
 lda mg_r
 asl
 asl
 asl
 ora mg_c
 tax
 lda mg_g,x
 sta mg_v
 ; screen origin of the cell
 lda mg_c
 asl
 sta mg_t
 asl
 clc
 adc mg_t           ; c*6
 clc
 adc mg_ox
 sta mg_ix
 lda mg_r
 asl
 sta mg_t
 clc
 adc mg_r           ; r*3
 clc
 adc mg_oy
 sta mg_step
 lda mg_v
 cmp #255
 bne @n1
 jmp @wall
@n1 cmp #0
 bne @n2
 jmp @empty
@n2
 ; tile kinds of the colour: (exp-1) mod 7 * 4
 sec
 sbc #1
@m7 cmp #7
 bcc @m
 sbc #7
 bcs @m7
@m asl
 asl
 clc
 adc #T_K
 sta mg_k
 ; row 0: top bar, row 2: bottom bar
 lda #0
 sta mg_i
@t ldx mg_ix
 txa
 clc
 adc mg_i
 tax
 ldy mg_step
 lda mg_k
 jsr plot
 ldx mg_ix
 txa
 clc
 adc mg_i
 tax
 ldy mg_step
 iny
 iny
 lda mg_k
 clc
 adc #1
 jsr plot
 inc mg_i
 lda mg_i
 cmp #6
 bne @t
 ; middle row: left bar, four digits, right bar
 ldx mg_ix
 ldy mg_step
 iny
 lda mg_k
 clc
 adc #2
 jsr plot
 lda mg_ix
 clc
 adc #5
 tax
 ldy mg_step
 iny
 lda mg_k
 clc
 adc #3
 jsr plot
 ; digits
 lda mg_v
 asl
 asl
 tax
 ldy #0
@dg lda mg_txt,x
 sta mg_buf,y
 inx
 iny
 cpy #4
 bne @dg
 lda #$ff
 sta mg_buf+4
 ; colour: the same as the tile colour
 ldx mg_k
 lda tilecol,x
 and #7
 sta tcol
 lda #<mg_buf
 sta ptr
 lda #>mg_buf
 sta ptr+1
 lda mg_ix
 clc
 adc #1
 tax
 ldy mg_step
 iny
 jmp print
@empty
 ; an empty cell: blank with a dim dot
 ldy #0
@e0 sty mg_i
 ldx #0
@e1 stx mg_t
 lda mg_ix
 clc
 adc mg_t
 tax
 lda mg_step
 clc
 adc mg_i
 tay
 lda #$20
 jsr plot
 ldx mg_t
 inx
 cpx #6
 bne @e1
 ldy mg_i
 iny
 cpy #3
 bne @e0
 lda mg_ix
 clc
 adc #2
 tax
 ldy mg_step
 iny
 lda #T_E
 jsr plot
 rts
@wall
 ldy #0
@w0 sty mg_i
 ldx #0
@w1 stx mg_t
 lda mg_ix
 clc
 adc mg_t
 tax
 lda mg_step
 clc
 adc mg_i
 tay
 lda #T_WALL
 jsr plot
 ldx mg_t
 inx
 cpx #6
 bne @w1
 ldy mg_i
 iny
 cpy #3
 bne @w0
 rts

mg_g .dsb 64,0
mg_buf .dsb 6,0
