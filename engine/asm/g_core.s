; ===========================================================================
; Game shell - BASIC stub, boot, one raster interrupt (music, sound effects, sprite registers),
; joystick and keyboard, text, tiles on the screen, title / game over / lives / score.
;
; The game file defines (before including this file):
;   GAME_LIVES  number of lives to start with
;   TWO_PLAYERS 1 if player 2 uses joystick port 1 / IJKL (otherwise both inputs are merged)
; and after including it supplies
;   g_init      once, with the screen set up
;   g_newgame   a new game starts (level = 1, score = 0)
;   g_newlevel  draw level `level` (the screen has been cleared, HUD row 0 drawn)
;   g_respawn   after a lost life (screen cleared again) - often the same as g_newlevel
;   g_frame     once per frame while playing; returns A = 0 go on, 1 life lost, 2 level done, 3 game over
;   data: charset_data (2048 bytes), sprite_data (blocks from pointer 64), tilecol (256), title strings
; #define KEEP_SCREEN: the screen is not cleared after a lost life (g_respawn only moves the actors)
; Memory: VIC bank 1 - screen $4000, characters $4800, sprites $5000 (pointer 64 and up)
; Zero page: $02-$17 core and music, $18-$2f shell, $30 and up for the game
; ===========================================================================
SCR      = $4000
CHARS    = $4800
SPRBASE  = $5000
SPRPTR   = $43f8
COLRAM   = $d800
VIC      = $d000
VCTL1    = $d011
RASTER   = $d012
SPREN    = $d015
VCTL2    = $d016
VMEM     = $d018
VIRQ     = $d019
VIRQEN   = $d01a
BORDER   = $d020
BGCOL    = $d021
SIDBASE  = $d400

frame    = $02
tmp0     = $08
tmp1     = $09
tmp2     = $0a
tmp3     = $0b
tmp4     = $0c
tmp5     = $0d
rnd      = $0e
zp0      = $10
zp1      = $11
zp2      = $12
zp3      = $13
joy      = $18            ; bits 1 up, 2 down, 4 left, 8 right, 16 fire
joyn     = $19            ; pressed since the last frame
joyo     = $1a
joyb     = $1b            ; player 2
joybn    = $1c
ptr      = $1d
ptr2     = $1f
ptr3     = $21
; $30 and up belongs to the game
gz       = $30

#define COPY(src,dst,len) lda #<(src):sta tmp0:lda #>(src):sta tmp1:lda #<(dst):sta tmp2:lda #>(dst):sta tmp3:lda #<(len):sta tmp4:lda #>(len):sta tmp5:jsr memcpy

 .word $0801
 *=$0801
 .word bend
 .word 10
 .byt $9e,"2064",0
bend
 .word 0
 .dsb $0810-*, 0
 *=$0810
 jmp boot

boot
 sei
 lda #$35
 sta $01
 lda #$7f
 sta $dc0d
 sta $dd0d
 lda $dc0d
 lda $dd0d
 lda #0
 sta VIRQEN
 sta SPREN
 lda #<nmi
 sta $fffa
 lda #>nmi
 sta $fffb
 lda #<irq
 sta $fffe
 lda #>irq
 sta $ffff
 lda $dd02
 ora #3
 sta $dd02
 lda $dd00
 and #$fc
 ora #2                 ; VIC bank 1 - $4000-$7fff
 sta $dd00
 lda #$02               ; screen $4000, characters $4800
 sta VMEM
 lda #$1b
 sta VCTL1
 lda #$18               ; multicolour characters
 sta VCTL2
 lda #BORDERCOL
 sta BORDER
 lda #BGCOLOR0
 sta BGCOL
 lda #BGCOLOR1
 sta $d022
 lda #BGCOLOR2
 sta $d023
 lda #SPRMC1
 sta $d025
 lda #SPRMC2
 sta $d026
 lda #$ff
 sta rnd
 lda #$7f
 sta rnd+1
 ; copy the character set and the sprites to the video bank
 COPY(charset_data,CHARS,2048)
 COPY(sprite_data,SPRBASE,SPRBYTES)
 lda #0
 sta frame
 sta sfx_t
 sta paused
 lda #1
 sta mus_on
 jsr mus_init
 jsr g_init
 lda #251
 sta RASTER
 lda VCTL1
 and #$7f
 sta VCTL1
 lda #1
 sta VIRQEN
 lda #$ff
 sta VIRQ
 cli
 jmp title

nmi rti

; ---------------------------------------------------------------- the interrupt
irq
 pha
 txa
 pha
 tya
 pha
 lda #$ff
 sta VIRQ
 inc frame
 ; sprite registers from the shadow copy
 ldx #7
@s lda spy,x
 pha
 txa
 asl
 tay
 pla
 sta $d001,y
 lda spx,x
 sta $d000,y
 lda spcol,x
 sta $d027,x
 lda sppt,x
 sta SPRPTR,x
 dex
 bpl @s
 lda spmsb
 sta $d010
 lda spmc
 sta $d01c
 lda spxe
 sta $d01d
 lda spye
 sta $d017
 lda sppri
 sta $d01b
 lda spen
 sta SPREN
 lda mus_on
 beq @nm
 jsr mus_play
 jmp @ms
@nm lda #0
 sta SIDBASE+4
 sta SIDBASE+11
@ms jsr sfx_update
 pla
 tay
 pla
 tax
 pla
 rti

; ---------------------------------------------------------------- sound effects (voice 3)
; sfx_tab entries of 8 bytes: control (waveform, gate set), AD, SR, pulse width high, frequency high,
; change per frame (signed), frames
sfx
 asl
 asl
 asl
 tax
 lda sfx_tab,x
 sta sfx_c
 lda sfx_tab+1,x
 sta SIDBASE+19
 lda sfx_tab+2,x
 sta SIDBASE+20
 lda sfx_tab+3,x
 sta SIDBASE+17
 lda sfx_tab+4,x
 sta sfx_f
 lda sfx_tab+5,x
 sta sfx_d
 lda sfx_tab+6,x
 sta sfx_t
 lda #0
 sta SIDBASE+18
 sta SIDBASE+16
 rts

sfx_update
 lda sfx_t
 beq @r
 dec sfx_t
 beq @off
 lda sfx_f
 clc
 adc sfx_d
 sta sfx_f
 sta SIDBASE+15
 lda sfx_c
 sta SIDBASE+18
 lda #0
 sta SIDBASE+14
@r rts
@off lda sfx_c
 and #$fe
 sta SIDBASE+18
 rts

; ---------------------------------------------------------------- random number
random
 lda #8
 sta rnd_c
@l lsr rnd+1
 ror rnd
 bcc @n
 lda rnd+1
 eor #$b4
 sta rnd+1
@n dec rnd_c
 bne @l
 lda rnd
 eor rnd+1
 rts
rnd_c .byt 0

; ---------------------------------------------------------------- input
; joy = port 2 / WASD / space, joyb = port 1 / IJKL / RETURN (merged into joy unless TWO_PLAYERS)
readinput
 lda joy
 sta joyo
 lda joyb
 sta tmp5
 lda #$ff
 sta $dc00
 lda $dc00
 eor #$ff
 and #$1f
 sta joy
 lda $dc01
 eor #$ff
 and #$1f
 sta joyb
 ; keyboard columns
 lda #$fd               ; column 1: W (row 1), A (row 2), S (row 5)
 sta $dc00
 lda $dc01
 pha
 and #$02
 bne @nw
 lda joy
 ora #1
 sta joy
@nw pla
 pha
 and #$04
 bne @na
 lda joy
 ora #4
 sta joy
@na pla
 and #$20
 bne @ns
 lda joy
 ora #2
 sta joy
@ns lda #$fb           ; column 2: D (row 2)
 sta $dc00
 lda $dc01
 and #$04
 bne @nd
 lda joy
 ora #8
 sta joy
@nd lda #$7f           ; column 7: space (row 4), Q (row 6), STOP (row 7)
 sta $dc00
 lda $dc01
 sta tmp4
 and #$10
 bne @nsp
 lda joy
 ora #16
 sta joy
@nsp lda #$ef          ; column 4: I (row 1), J (row 2), K (row 4), M (row 4)
 sta $dc00
 lda $dc01
 sta tmp3
 lda #$df               ; column 5: L (row 2), P (row 1)
 sta $dc00
 lda $dc01
 sta tmp2
 lda #$fe               ; column 0: RETURN (row 1)
 sta $dc00
 lda $dc01
 sta tmp1
 lda #$ff
 sta $dc00
 ; player 2 keys
 lda tmp3
 and #$02
 bne @ni
 lda joyb
 ora #1
 sta joyb
@ni lda tmp3
 and #$04
 bne @nj
 lda joyb
 ora #4
 sta joyb
@nj lda tmp3
 and #$20
 bne @nk
 lda joyb
 ora #2
 sta joyb
@nk lda tmp2
 and #$04
 bne @nl
 lda joyb
 ora #8
 sta joyb
@nl lda tmp1
 and #$02
 bne @nr
 lda joyb
 ora #16
 sta joyb
@nr
 ; M toggles the music, P pauses
 lda tmp3
 and #$10
 bne @nm2
 lda mkey
 bne @pp
 lda #1
 sta mkey
 lda mus_on
 eor #1
 sta mus_on
 jmp @pp
@nm2 lda #0
 sta mkey
@pp lda tmp2
 and #$02
 bne @np
 lda pkey
 bne @sq
 lda #1
 sta pkey
 lda paused
 eor #1
 sta paused
 jmp @sq
@np lda #0
 sta pkey
@sq lda tmp4           ; RUN/STOP or Q returns to the title screen
 and #$80
 beq @quit
 lda tmp4
 and #$40
 beq @quit
#ifndef TWO_PLAYERS
 lda joy
 ora joyb
 sta joy
 lda #0
 sta joyb
#endif
 lda joy
 eor joyo
 and joy
 sta joyn
 lda joyb
 eor tmp5
 and joyb
 sta joybn
 clc
 rts
@quit sec
 rts

; ---------------------------------------------------------------- screen helpers
; A = tile, X = column, Y = row. Writes the character and its colour. Clobbers A, X, Y.
plot
 sta tmp0
 lda rowlo,y
 sta ptr
 sta ptr2
 lda rowhi,y
 sta ptr+1
 clc
 adc #$98
 sta ptr2+1
 txa
 tay
 lda tmp0
 sta (ptr),y
 tax
 lda tilecol,x
 sta (ptr2),y
 rts

; A = tile at column X, row Y
getc
 lda rowlo,y
 sta ptr
 lda rowhi,y
 sta ptr+1
 txa
 tay
 lda (ptr),y
 rts

; fill the playfield (rows 1-24) with tile A
fillplay
 sta tmp0
 tax
 lda tilecol,x
 sta tmp1
 lda #<(SCR+40)
 sta ptr
 lda #>(SCR+40)
 sta ptr+1
 lda #<(COLRAM+40)
 sta ptr2
 lda #>(COLRAM+40)
 sta ptr2+1
 ldx #3
 ldy #0
@l lda tmp0
 sta (ptr),y
 lda tmp1
 sta (ptr2),y
 iny
 bne @l
 inc ptr+1
 inc ptr2+1
 dex
 bne @l
@m lda tmp0
 sta (ptr),y
 lda tmp1
 sta (ptr2),y
 iny
 cpy #192
 bne @m
 rts

cls
 lda #$20
 jsr fillplay
 ldx #0
 lda #$20
@t sta SCR,x
 lda #1
 sta COLRAM,x
 lda #$20
 inx
 cpx #40
 bne @t
 lda #0
 sta spen
 sta spmsb
 rts

; wait for the next frame
waitframe
 lda frame
@w cmp frame
 bne @r
 beq @w
@r rts

; print the string at ptr (screen codes, ends with $ff) at column X, row Y in colour tcol
print
 txa
 clc
 adc rowlo,y
 sta ptr2
 sta ptr3
 lda rowhi,y
 adc #0
 sta ptr2+1
 clc
 adc #$98
 sta ptr3+1
 ldy #0
@l lda (ptr),y
 cmp #$ff
 beq @d
 sta (ptr2),y
 lda tcol
 sta (ptr3),y
 iny
 bne @l
@d rts

; two BCD digits of A at column X, row Y in colour tcol
pbcd
 pha
 lsr
 lsr
 lsr
 lsr
 ora #48
 sta pbuf
 pla
 and #15
 ora #48
 sta pbuf+1
 lda #$ff
 sta pbuf+2
 lda #<pbuf
 sta ptr
 lda #>pbuf
 sta ptr+1
 jmp print

; three digits of the binary value A at column X, row Y in colour tcol
pdec3
 stx tmp3
 sty tmp4
 ldx #0
@h cmp #100
 bcc @h2
 sbc #100
 inx
 bne @h
@h2 pha
 txa
 ora #48
 sta pbuf
 pla
 ldx #0
@t cmp #10
 bcc @t2
 sbc #10
 inx
 bne @t
@t2 pha
 txa
 ora #48
 sta pbuf+1
 pla
 ora #48
 sta pbuf+2
 lda #$ff
 sta pbuf+3
 lda #<pbuf
 sta ptr
 lda #>pbuf
 sta ptr+1
 ldx tmp3
 ldy tmp4
 jmp print

#define TXT(c,r,k,s) ldx #c:ldy #r:lda #k:sta tcol:lda #<s:sta ptr:lda #>s:sta ptr+1:jsr print

; two BCD digits of A at screen column X of row 0
pr2
 pha
 lsr
 lsr
 lsr
 lsr
 ora #48
 sta SCR,x
 inx
 pla
 and #15
 ora #48
 sta SCR,x
 inx
 rts

hud
 ldx #6
 lda score+2
 jsr pr2
 lda score+1
 jsr pr2
 lda score
 jsr pr2
 ldx #17
 lda hiscore+2
 jsr pr2
 lda hiscore+1
 jsr pr2
 lda hiscore
 jsr pr2
 lda level
 ldx #0
@t cmp #10
 bcc @o
 sbc #10
 inx
 bne @t
@o pha
 txa
 ora #48
 sta SCR+29
 pla
 ora #48
 sta SCR+30
 lda lives
 ora #48
 sta SCR+39
 rts

hudlabels
 ldx #39
@c lda #1
 sta COLRAM,x
 lda #$20
 sta SCR,x
 dex
 bpl @c
 TXT(0,0,7,s_score)
 TXT(14,0,7,s_hi)
 TXT(26,0,7,s_lv)
 TXT(32,0,7,s_lives)
 jmp hud

; score += BCD value in A (low byte) and X (hundreds and thousands)
addscore
 sed
 clc
 adc score
 sta score
 txa
 adc score+1
 sta score+1
 lda score+2
 adc #0
 sta score+2
 cld
 rts

#define SCORE(lo,hi) lda #lo:ldx #hi:jsr addscore

; ---------------------------------------------------------------- game flow
title
 sei
 lda #0
 sta SPREN
 sta spen
 cli
 jsr cls
 ldx #39
@c lda #1
 sta COLRAM,x
 dex
 bpl @c
 ; the big title in two rows
 ldx #0
@tl cpx #TTL_LEN
 beq @tp
 lda title_top,x
 sta tmp0
 txa
 clc
 adc #TTL_COL
 tay
 lda tmp0
 sta SCR+40*TTL_ROW,y
 lda title_bot,x
 sta SCR+40*(TTL_ROW+1),y
 inx
 bne @tl
@tp TXT(1,TTL_ROW+3,7,s_tag)
 TXT(1,TTL_ROW+5,3,s_ctl1)
 TXT(1,TTL_ROW+6,3,s_ctl2)
 TXT(1,TTL_ROW+7,3,s_ctl3)
 TXT(12,22,1,s_fire)
 TXT(0,24,5,s_keys)
 TXT(14,TTL_ROW+10,7,s_best)
 ldy #19
 lda hiscore+2
 jsr pr2y
 lda hiscore+1
 jsr pr2y
 lda hiscore
 jsr pr2y
@wait
 jsr waitframe
 ; colour cycle on the title letters
 lda frame
 lsr
 lsr
 sta tmp0
 ldx #0
@cy cpx #TTL_LEN
 beq @cd
 txa
 clc
 adc tmp0
 and #7
 tay
 lda ttl_cols,y
 sta tmp1
 txa
 clc
 adc #TTL_COL
 tay
 lda tmp1
 sta COLRAM+40*TTL_ROW,y
 sta COLRAM+40*(TTL_ROW+1),y
 inx
 bne @cy
@cd jsr readinput
 bcc @k
 jmp @wait
@k lda joyn
 ora joybn
 and #16
 beq @wait
 jmp newgame

; two BCD digits of A on the best score line at column Y, Y moves on
pr2y
 pha
 lsr
 lsr
 lsr
 lsr
 ora #48
 sta SCR+40*(TTL_ROW+10),y
 iny
 pla
 and #15
 ora #48
 sta SCR+40*(TTL_ROW+10),y
 iny
 rts

newgame
 lda #0
 sta score
 sta score+1
 sta score+2
 lda #GAME_LIVES
 sta lives
 lda #1
 sta level
 jsr g_newgame
newlevel
 jsr cls
 jsr hudlabels
 jsr g_newlevel
playloop
 jsr waitframe
 jsr readinput
 bcc @ok
 jmp title
@ok lda paused
 bne playloop
 jsr hud
 jsr g_frame
 cmp #0
 beq playloop
 cmp #2
 beq cleared
 cmp #3
 beq gameover
 ; a life is lost
 lda #SFX_DIE
 jsr sfx
 ldx #50
 jsr delay
 dec lives
 beq gameover
#ifndef KEEP_SCREEN
 jsr cls
 jsr hudlabels
#endif
 jsr g_respawn
 jmp playloop
cleared
 lda #SFX_LEVEL
 jsr sfx
 ldx #40
 jsr delay
 inc level
 jmp newlevel

delay
 stx tmp5
@d jsr waitframe
 dec tmp5
 bne @d
 rts

gameover
 lda #0
 sta lives
 jsr hud
 ; the best score
 ldx #2
@h lda score,x
 cmp hiscore,x
 bcc @nb
 bne @nw
 dex
 bpl @h
 jmp @nb
@nw lda score
 sta hiscore
 lda score+1
 sta hiscore+1
 lda score+2
 sta hiscore+2
@nb lda #SFX_OVER
 jsr sfx
 TXT(15,11,2,s_over)
 ldx #100
 jsr delay
@wf jsr waitframe
 jsr readinput
 bcs @q
 lda joyn
 ora joybn
 and #16
 beq @wf
@q jmp title

; copy memory - source (tmp0/tmp1), destination (tmp2/tmp3), length (tmp4/tmp5, at least 1)
memcpy
 ldy #0
@l lda (tmp0),y
 sta (tmp2),y
 iny
 bne @n
 inc tmp1
 inc tmp3
@n lda tmp4
 bne @a
 dec tmp5
@a dec tmp4
 lda tmp4
 ora tmp5
 bne @l
 rts

; ---------------------------------------------------------------- tables and variables
rowlo
rowhi = rowlo+25
 .byt <(SCR+0),<(SCR+40),<(SCR+80),<(SCR+120),<(SCR+160),<(SCR+200),<(SCR+240),<(SCR+280),<(SCR+320),<(SCR+360)
 .byt <(SCR+400),<(SCR+440),<(SCR+480),<(SCR+520),<(SCR+560),<(SCR+600),<(SCR+640),<(SCR+680),<(SCR+720),<(SCR+760)
 .byt <(SCR+800),<(SCR+840),<(SCR+880),<(SCR+920),<(SCR+960)
 .byt >(SCR+0),>(SCR+40),>(SCR+80),>(SCR+120),>(SCR+160),>(SCR+200),>(SCR+240),>(SCR+280),>(SCR+320),>(SCR+360)
 .byt >(SCR+400),>(SCR+440),>(SCR+480),>(SCR+520),>(SCR+560),>(SCR+600),>(SCR+640),>(SCR+680),>(SCR+720),>(SCR+760)
 .byt >(SCR+800),>(SCR+840),>(SCR+880),>(SCR+920),>(SCR+960)

sfx_tab
 ; 0 shot      1 hit       2 pickup    3 die       4 jump      5 bonus     6 step      7 level up / over
 .byt $41,$05,$a0,$08,$40,$f0,8,0
 .byt $81,$04,$a0,$08,$30,$fc,8,0
 .byt $41,$05,$a0,$08,$60,$06,10,0
 .byt $81,$0a,$c8,$08,$50,$fe,40,0
 .byt $41,$05,$a0,$08,$30,$04,8,0
 .byt $41,$09,$c0,$08,$50,$05,24,0
 .byt $11,$03,$90,$08,$28,$00,3,0
 .byt $41,$09,$c8,$08,$40,$03,34,0
SFX_SHOT = 0
SFX_HIT = 1
SFX_GET = 2
SFX_DIE = 3
SFX_JUMP = 4
SFX_BONUS = 5
SFX_STEP = 6
SFX_LEVEL = 7
SFX_OVER = 7

s_score .byt 19,3,15,18,5,$ff        ; SCORE
s_hi .byt 8,9,$ff                    ; HI
s_lv .byt 12,22,$ff                  ; LV
s_lives .byt 12,9,22,5,19,$ff        ; LIVES
s_over .byt 7,1,13,5,32,15,22,5,18,$ff
s_fire .byt 16,18,5,19,19,32,6,9,18,5,$ff
s_best .byt 2,5,19,20,32,$ff         ; BEST
s_keys .byt 23,1,19,4,32,15,18,32,10,15,25,19,20,9,3,11,32,45,32,13,32,13,21,19,9,3,32,45,32,16,32,16,1,21,19,5,$ff

; text colours of the title
ttl_cols .byt 1,7,3,5,2,4,1,7

pbuf .dsb 5,0
score .byt 0,0,0
hiscore .byt 0,0,0
lives .byt 0
level .byt 0
tcol .byt 1
mus_on .byt 1
paused .byt 0
mkey .byt 0
pkey .byt 0
sfx_t .byt 0
sfx_c .byt 0
sfx_f .byt 0
sfx_d .byt 0
spx .dsb 8,0
spy .dsb 8,0
spcol .dsb 8,1
sppt .dsb 8,64
spmsb .byt 0
spmc .byt 0
spxe .byt 0
spye .byt 0
sppri .byt 0
spen .byt 0
