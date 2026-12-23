; ===========================================================================
; title, menu, story pages, intermission, death, game flow
; ===========================================================================
sec_l  = tmpa              ; scratch for time maths
sec_h  = tmpb
rowoffl
 .byt <(0*40),<(1*40),<(2*40),<(3*40),<(4*40),<(5*40),<(6*40),<(7*40),<(8*40),<(9*40)
 .byt <(10*40),<(11*40),<(12*40),<(13*40),<(14*40),<(15*40),<(16*40),<(17*40),<(18*40),<(19*40)
 .byt <(20*40),<(21*40),<(22*40),<(23*40),<(24*40)
rowoffh
 .byt >(0*40),>(1*40),>(2*40),>(3*40),>(4*40),>(5*40),>(6*40),>(7*40),>(8*40),>(9*40)
 .byt >(10*40),>(11*40),>(12*40),>(13*40),>(14*40),>(15*40),>(16*40),>(17*40),>(18*40),>(19*40)
 .byt >(20*40),>(21*40),>(22*40),>(23*40),>(24*40)

; cls: A = text colour. Clears screen + colour RAM, sprites off, black border/background.
cls
 .(
 sta tmpc
 lda #0
 sta $D015
 sta BORDER
 sta BGCOL0
 ldx #0
c
 lda #32
 sta SCREEN,x
 sta SCREEN+256,x
 sta SCREEN+512,x
 sta SCREEN+768,x
 lda tmpc
 sta COLRAM,x
 sta COLRAM+256,x
 sta COLRAM+512,x
 sta COLRAM+768,x
 inx
 bne c
 rts
 .)

; at: A = row, X = column  ->  dptr (screen), cptr (colour RAM)
at
 .(
 stx tmpd
 tay
 clc
 lda rowoffl,y
 adc tmpd
 sta dptr
 sta cptr
 lda rowoffh,y
 adc #0
 pha
 clc
 adc #>SCREEN
 sta dptr+1
 pla
 clc
 adc #>COLRAM
 sta cptr+1
 rts
 .)

; prt: sptr = string, A = row, X = column, Y = colour.  Prints through new lines (13).
prt
 .(
 sty tmpc
 sta tmpa
 stx tmpb
 jsr at
nl
 ldy #0
ch
 lda (sptr),y
 beq end
 cmp #13
 beq newl
 and #$3f
 sta (dptr),y
 lda tmpc
 sta (cptr),y
 iny
 bne ch
newl
 iny
 tya
 clc
 adc sptr
 sta sptr
 bcc n1
 inc sptr+1
n1
 inc tmpa
 lda tmpa
 ldx tmpb
 jsr at
 jmp nl
end
 rts
 .)

; say: inline arguments  jsr say : .word text : .byt row, col, colour
ip = $BF
say
 .(
 pla
 sta ip
 pla
 sta ip+1
 ldy #1
 lda (ip),y
 sta sptr
 iny
 lda (ip),y
 sta sptr+1
 iny
 lda (ip),y
 sta x1
 iny
 lda (ip),y
 sta x2
 iny
 lda (ip),y
 sta x3
 clc
 lda ip
 adc #5
 sta ip
 bcc k
 inc ip+1
k
 lda ip+1
 pha
 lda ip
 pha
 ldy x3
 lda x1
 ldx x2
 jmp prt
 .)
x1 = $BC
x2 = $BD
x3 = $BE
tmpe = $C1
tmpf = $C2
tmpg = $C3
tmph = $C4

; ---- wait for a fresh press of fire or use ---------------------------------------------------
waitfire
 .(
w
 jsr scrhook
 jsr vwait
 jsr scan
 lda kedge
 and #(KB_FIRE|KB_USE)
 beq w
 rts
 .)

; ---- big letters ----------------------------------------------------------------------------
glyphs
 .byt %11110,%10001,%10001,%10001,%11110     ; D
 .byt %11111,%10000,%11110,%10000,%11111     ; E
 .byt %10001,%11011,%10101,%10001,%10001     ; M
 .byt %01110,%10001,%10001,%10001,%01110     ; O
logoseq .byt 0,1,2,3,3,0
logocol .byt 2,2,7,7,1

drawlogo
 .(
 lda #0
 sta tmpe
lt
 ldx tmpe
 lda logoseq,x
 sta tmpf
 asl
 asl
 clc
 adc tmpf                ; * 5
 sta tmpf
 txa
 asl
 sta tmpg
 asl
 clc
 adc tmpg
 adc #2
 sta tmpg                ; first column of this letter
 lda #0
 sta tmph
rw
 clc
 lda #3
 adc tmph
 ldx tmpg
 jsr at
 ldx tmph
 lda logocol,x
 sta tmpc
 clc
 lda tmpf
 adc tmph
 tax
 lda glyphs,x
 sta tmpd
 ldy #0
bt
 lda tmpd
 and #$10
 beq nb
 lda #CH_FULL
 sta (dptr),y
 lda tmpc
 sta (cptr),y
nb
 asl tmpd
 iny
 cpy #5
 bne bt
 inc tmph
 lda tmph
 cmp #5
 bne rw
 inc tmpe
 lda tmpe
 cmp #6
 bne lt
 rts
 .)

; ---- strings ---------------------------------------------------------------------------------
s_tag    .byt "HALF TECH DEMO, HALF SERIOUS GAME",0
s_sub    .byt "A RAYCASTER FOR THE COMMODORE 64",0
s_choose .byt "CHOOSE YOUR DIFFICULTY",0
s_by     .byt "CODE, ART AND STORY BY CLAUDE",0
s_keys   .byt "W/S OR CURSORS: CHOOSE   FIRE: GO",0
skn1 .byt "TOURIST",0
skn2 .byt "ROOKIE",0
skn3 .byt "VETERAN",0
skn4 .byt "HARDENED",0
skn5 .byt "MAYHEM",0
skn_lo .byt <skn1,<skn2,<skn3,<skn4,<skn5
skn_hi .byt >skn1,>skn2,>skn3,>skn4,>skn5
s_dead   .byt "YOU DIED",0
s_dead2  .byt "THE ICON KEEPS ITS MOON.",0
s_fire   .byt "PRESS FIRE",0
s_done   .byt "LEVEL COMPLETE",0
s_kills  .byt "KILLS",0
s_items  .byt "ITEMS",0
s_secr   .byt "SECRETS",0
s_time   .byt "TIME",0
s_par    .byt "PAR",0
s_slash  .byt "/",0

; ---- title and difficulty menu ---------------------------------------------------------------
title
 .(
 lda #1
 jsr cls
 jsr drawlogo
 jsr say
 .word s_tag
 .byt 10,3,5
 jsr say
 .word s_sub
 .byt 11,4,3
 jsr say
 .word s_choose
 .byt 14,9,1
 jsr say
 .word s_by
 .byt 22,5,4
 jsr say
 .word s_keys
 .byt 24,3,6
 lda #3
 sta menusel
draw
 ldx #0
mrow
 stx tmpg
 txa
 clc
 adc #16
 ldx #12
 jsr at
 ldy #0
 lda #32
mc
 sta (dptr),y
 iny
 cpy #16
 bne mc
 ldx tmpg
 lda skn_lo,x
 sta sptr
 lda skn_hi,x
 sta sptr+1
 lda #7
 sta tmpc
 txa
 clc
 adc #1
 cmp menusel
 bne notsel
 lda #1
 sta tmpc
notsel
 lda tmpg
 clc
 adc #16
 ldx #15
 ldy tmpc
 jsr prt
 lda tmpg
 clc
 adc #1
 cmp menusel
 bne nocur
 lda tmpg
 clc
 adc #16
 ldx #13
 jsr at
 ldy #0
 lda #$3e
 sta (dptr),y
 lda #7
 sta (cptr),y
nocur
 ldx tmpg
 inx
 cpx #5
 bne mrow
loop
 jsr scrhook
 jsr vwait
 jsr scan
 lda kedge
 and #KB_FWD
 beq nu
 lda menusel
 cmp #1
 beq nu
 dec menusel
 jmp draw
nu
 lda kedge
 and #KB_BACK
 beq nd
 lda menusel
 cmp #5
 beq nd
 inc menusel
 jmp draw
nd
 lda kedge
 and #(KB_FIRE|KB_USE)
 beq loop
 lda menusel
 sta skill
 rts
 .)
menusel = $C5

; ---- a story page: A = page number -------------------------------------------------------------
storypage
 .(
 pha
 lda #1
 jsr cls
 pla
 tax
 lda pg_lo,x
 sta sptr
 lda pg_hi,x
 sta sptr+1
 lda #3
 ldx #3
 ldy #1
 jsr prt
 jsr say
 .word s_fire
 .byt 23,15,6
 jmp waitfire
 .)

; ---- print a 3 digit number at row A, column X in colour Y --------------------------------------
num3at
 .(
 sty tmpc
 pha
 txa
 tay
 pla
 stx tmpd
 jsr at          ; A = row, X = column
 lda tmpe
 jsr pnum3
 ldy #0
cc
 lda tmpc
 sta (cptr),y
 iny
 cpy #3
 bne cc
 rts
 .)

; ---- seconds -> minutes:seconds printed at (dptr) ------------------------------------------------
; input sec_l/sec_h, output "M:SS" (4 chars) at (dptr)
pmmss
 .(
 ldx #0                  ; minutes
mm
 lda sec_h
 bne sub
 lda sec_l
 cmp #60
 bcc dn
sub
 sec
 lda sec_l
 sbc #60
 sta sec_l
 lda sec_h
 sbc #0
 sta sec_h
 inx
 jmp mm
dn
 txa
 cmp #10
 bcc m1
 lda #9
m1
 ora #$30
 ldy #0
 sta (dptr),y
 lda #$3a
 iny
 sta (dptr),y
 lda sec_l
 ldx #0
tn
 cmp #10
 bcc tdn
 sbc #10
 inx
 bne tn
tdn
 pha
 txa
 ora #$30
 ldy #2
 sta (dptr),y
 pla
 ora #$30
 iny
 sta (dptr),y
 rts
 .)

; ---- intermission ----------------------------------------------------------------------------
intermission
 .(
 lda #1
 jsr cls
 ; level name
 ldx lvl
 lda lvlname_lo,x
 sta sptr
 lda lvlname_hi,x
 sta sptr+1
 lda #3
 ldx #8
 ldy #7
 jsr prt
 jsr say
 .word s_done
 .byt 5,13,1
 jsr say
 .word s_kills
 .byt 9,6,3
 jsr say
 .word s_items
 .byt 11,6,3
 jsr say
 .word s_secr
 .byt 13,6,3
 jsr say
 .word s_time
 .byt 17,6,3
 jsr say
 .word s_par
 .byt 19,6,3
 ; kills / items / secrets
 lda nkill
 sta tmpe
 lda #9
 ldx #18
 ldy #1
 jsr num3at
 lda nmon
 sta tmpe
 lda #9
 ldx #24
 ldy #5
 jsr num3at
 lda pitems
 sta tmpe
 lda #11
 ldx #18
 ldy #1
 jsr num3at
 lda nitems
 sta tmpe
 lda #11
 ldx #24
 ldy #5
 jsr num3at
 lda nsecfound
 sta tmpe
 lda #13
 ldx #18
 ldy #1
 jsr num3at
 lda nsec
 sta tmpe
 lda #13
 ldx #24
 ldy #5
 jsr num3at
 ; slashes
 jsr say
 .word s_slash
 .byt 9,22,5
 jsr say
 .word s_slash
 .byt 11,22,5
 jsr say
 .word s_slash
 .byt 13,22,5
 ; time: tics / 12 ~ seconds
 lda gtime
 sta sec_l
 lda gtimeh
 sta sec_h
 lda #0
 sta tmpf
 sta tmpg
divl
 lda sec_h
 bne dvs
 lda sec_l
 cmp #12
 bcc dvd
dvs
 sec
 lda sec_l
 sbc #12
 sta sec_l
 lda sec_h
 sbc #0
 sta sec_h
 inc tmpf
 beq tfw
 jmp divl
tfw
 inc tmpg
 jmp divl
dvd
 lda tmpf
 sta sec_l
 lda tmpg
 sta sec_h
 lda #17
 ldx #18
 jsr at
 jsr pmmss
 lda #7
 ldy #0
tc1
 sta (cptr),y
 iny
 cpy #4
 bne tc1
 lda lvparl
 sta sec_l
 lda lvparh
 sta sec_h
 lda #19
 ldx #18
 jsr at
 jsr pmmss
 lda #5
 ldy #0
tc2
 sta (cptr),y
 iny
 cpy #4
 bne tc2
 jsr say
 .word s_fire
 .byt 23,15,6
 jmp waitfire
 .)

; ---- death ---------------------------------------------------------------------------------
deathscreen
 .(
 lda #2
 jsr cls
 jsr say
 .word s_dead
 .byt 10,16,2
 jsr say
 .word s_dead2
 .byt 12,8,1
 jsr say
 .word s_fire
 .byt 23,15,6
 ; a short pause so a held trigger does not skip it
 ldx #50
p
 txa
 pha
 jsr vwait
 jsr scan
 pla
 tax
 dex
 bne p
 jmp waitfire
 .)

; ---- the whole game -------------------------------------------------------------------------
gameflow
 .(
top
 jsr title
 jsr gameinit
 lda #0
 sta lvl
 lda #0
 jsr storypage
nextlvl
 jsr loadlevel
 jsr levelinit
 jsr playlevel
 lda exitf
 cmp #3
 bne notq
 jmp top
notq
 cmp #2
 bne won
 jsr deathscreen
 jmp top
won
 jsr intermission
 ldx lvl
 lda pg_after,x
 beq nopage
 sec
 sbc #1
 jsr storypage
nopage
 inc lvl
 lda lvl
 cmp #NUMLEVELS
 bcc nextlvl
 jmp top
 .)

scrhook
 .(
 lda testflag
 beq no
 jsr vwait
 jsr vwait
 jsr vwait
no
 .)
scrhook2
 rts

; development: show one screen then stop (devscr = 1 title, 2 story, 3 intermission, 4 death)
devscreen
 .(
 lda devlevel
 sta lvl
 jsr gameinit
 jsr loadlevel
 lda devscr
 cmp #1
 bne n1
 jsr title
 jmp testhook
n1
 cmp #2
 bne n2
 lda devpage
 jsr storypage
 jmp testhook
n2
 cmp #3
 bne n3
 lda #37
 sta gtime
 lda #5
 sta nkill
 sta nmon
 sta nitems
 sta pitems
 jsr intermission
 jmp testhook
n3
 jsr deathscreen
 jmp testhook
 .)
devpage .byt 0
