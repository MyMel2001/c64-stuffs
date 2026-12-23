; ===========================================================================
; HUD (hires text rows 18..24) and text helpers
; ===========================================================================
sptr   = $B4               ; source pointer (2)
dptr   = $B6               ; destination pointer (2)
cptr   = $B8               ; colour destination pointer (2)
msgnew = $BA
msgshown = $BB
HUD    = SCREEN+720        ; row 18
HUDC   = COLRAM+720

; puts: (sptr) -> (dptr), zero terminated, ASCII -> screen codes.  Y = length printed
puts
 .(
 ldy #0
pl
 lda (sptr),y
 beq done
 and #$3f
 sta (dptr),y
 iny
 bne pl
done
 rts
 .)

; setd: dptr = SCREEN + A:X ... helpers take an absolute address in A (low) / Y (high)
setd
 sta dptr
 sty dptr+1
 rts

; pnum3: A = value 0..255 printed as 3 digits (leading blanks) at (dptr)+0..2
pnum3
 .(
 ldx #0
h
 cmp #100
 bcc hd
 sbc #100
 inx
 bne h
hd
 stx t0
 ldx #0
t
 cmp #10
 bcc td
 sbc #10
 inx
 bne t
td
 sta t1
 stx t2
 lda t0
 beq h0
 ora #$30
 bne hs
h0
 lda #32
hs
 ldy #0
 sta (dptr),y
 lda t2
 ora t0
 bne t1v
 lda #32
 bne ts
t1v
 lda t2
 ora #$30
ts
 ldy #1
 sta (dptr),y
 lda t1
 ora #$30
 ldy #2
 sta (dptr),y
 rts
 .)

; setmsg: A = low, Y = high of a zero terminated message
setmsg
 sta msgp
 sty msgp+1
 lda #50
 sta msgt
 lda #1
 sta msgnew
 rts

; fillrow: A = char, X = count, dptr = start
fillrow
 .(
 ldy #0
f
 sta (dptr),y
 iny
 dex
 bne f
 rts
 .)

hudinit
 .(
 ; separator bar
 lda #<HUD
 ldy #>HUD
 jsr setd
 lda #CH_LINE_B
 ldx #40
 jsr fillrow
 ldx #0
 lda #6
bar
 sta HUDC,x
 inx
 cpx #40
 bne bar
 ; clear the rest of the panel
 lda #<(HUD+40)
 ldy #>(HUD+40)
 jsr setd
 lda #32
 ldx #0
cl
 sta HUD+40,x
 inx
 bne cl
 lda #<(HUD+40+256)
 ldy #>(HUD+40+256)
 jsr setd
 lda #32
 ldx #0
cl2
 sta HUD+40+256,x
 inx
 cpx #24
 bne cl2
 ; labels
 lda #<l_health
 sta sptr
 lda #>l_health
 sta sptr+1
 lda #<(HUD+40+2)
 ldy #>(HUD+40+2)
 jsr setd
 jsr puts
 lda #<l_armor
 sta sptr
 lda #>l_armor
 sta sptr+1
 lda #<(HUD+40+12)
 ldy #>(HUD+40+12)
 jsr setd
 jsr puts
 lda #<l_ammo
 sta sptr
 lda #>l_ammo
 sta sptr+1
 lda #<(HUD+40+28)
 ldy #>(HUD+40+28)
 jsr setd
 jsr puts
 lda #<l_keys
 sta sptr
 lda #>l_keys
 sta sptr+1
 lda #<(HUD+40+34)
 ldy #>(HUD+40+34)
 jsr setd
 jsr puts
 lda #<l_arms
 sta sptr
 lda #>l_arms
 sta sptr+1
 lda #<(HUD+40*4+2)
 ldy #>(HUD+40*4+2)
 jsr setd
 jsr puts
 ; label colours (cyan)
 ldx #0
lc
 lda #3
 sta HUDC+40+2,x
 sta HUDC+40+12,x
 sta HUDC+40+28,x
 inx
 cpx #6
 bne lc
 lda #3
 sta HUDC+40+34
 sta HUDC+40+35
 sta HUDC+40+36
 sta HUDC+40+37
 ; level title on the bottom row
 lda #<(HUD+40*6+1)
 ldy #>(HUD+40*6+1)
 jsr setd
 ldx lvl
 lda lvlname_lo,x
 sta sptr
 lda lvlname_hi,x
 sta sptr+1
 jsr puts
 lda #7
 ldx #0
tc
 sta HUDC+40*6+1,x
 inx
 cpx #24
 bne tc
 lda #1
 sta msgnew
 lda #0
 sta msgt
 rts
 .)

hudframe
 .(
 ; health
 lda #<(HUD+40*2+2)
 ldy #>(HUD+40*2+2)
 jsr setd
 lda phealth
 jsr pnum3
 ldy #3
 lda #$25                  ; '%'
 sta (dptr),y
 lda #1
 ldx phealth
 cpx #50
 bcs hc
 lda #7
 cpx #25
 bcs hc
 lda #2
hc
 sta HUDC+40*2+2
 sta HUDC+40*2+3
 sta HUDC+40*2+4
 sta HUDC+40*2+5
 ; armour
 lda #<(HUD+40*2+12)
 ldy #>(HUD+40*2+12)
 jsr setd
 lda parm
 jsr pnum3
 ldy #3
 lda #$25
 sta (dptr),y
 lda #5
 sta HUDC+40*2+12
 sta HUDC+40*2+13
 sta HUDC+40*2+14
 sta HUDC+40*2+15
 ; ammo of the current weapon
 lda #<(HUD+40*2+28)
 ldy #>(HUD+40*2+28)
 jsr setd
 ldx wsel
 ldy wammot,x
 cpy #255
 bne hasammo
 lda #$2d
 ldy #1
 sta (dptr),y
 lda #32
 ldy #0
 sta (dptr),y
 ldy #2
 sta (dptr),y
 jmp keysd
hasammo
 lda pammo,y
 jsr pnum3
keysd
 lda #7
 sta HUDC+40*2+28
 sta HUDC+40*2+29
 sta HUDC+40*2+30
 ; keys: red, blue, yellow
 lda pkeys
 and #1
 beq k1
 lda #CH_FULL
 sta HUD+40*2+34
 lda #2
 sta HUDC+40*2+34
 jmp k2
k1
 lda #CH_DOT
 sta HUD+40*2+34
 lda #6
 sta HUDC+40*2+34
k2
 lda pkeys
 and #2
 beq k3
 lda #CH_FULL
 sta HUD+40*2+36
 lda #6
 sta HUDC+40*2+36
 jmp k4
k3
 lda #CH_DOT
 sta HUD+40*2+36
 lda #6
 sta HUDC+40*2+36
k4
 lda pkeys
 and #4
 beq k5
 lda #CH_FULL
 sta HUD+40*2+38
 lda #7
 sta HUDC+40*2+38
 jmp k6
k5
 lda #CH_DOT
 sta HUD+40*2+38
 lda #6
 sta HUDC+40*2+38
k6
 ; weapon slots 1..6
 ldx #0
ws
 lda wbit,x
 and pwpn
 beq nown
 txa
 clc
 adc #$31
 sta HUD+40*4+8,x
 lda #1
 cpx wsel
 bne wc
 lda #7
wc
 sta HUDC+40*4+8,x
 jmp wn
nown
 lda #CH_DOT
 sta HUD+40*4+8,x
 lda #6
 sta HUDC+40*4+8,x
wn
 inx
 cpx #6
 bne ws
 ; weapon name
 lda #<(HUD+40*4+28)
 ldy #>(HUD+40*4+28)
 jsr setd
 ldx wsel
 lda wname_lo,x
 sta sptr
 lda wname_hi,x
 sta sptr+1
 jsr puts
 ; pad to 9 chars
 lda #32
 sta (dptr),y
 iny
 sta (dptr),y
 lda #7
 ldx #0
wcl
 sta HUDC+40*4+28,x
 inx
 cpx #9
 bne wcl
 ; kills on the bottom row
 lda #<(HUD+40*6+27)
 ldy #>(HUD+40*6+27)
 jsr setd
 lda #<l_kills
 sta sptr
 lda #>l_kills
 sta sptr+1
 jsr puts
 lda #<(HUD+40*6+32)
 ldy #>(HUD+40*6+32)
 jsr setd
 lda nkill
 jsr pnum3
 lda #$2f
 ldy #3
 sta (dptr),y
 lda #<(HUD+40*6+36)
 ldy #>(HUD+40*6+36)
 jsr setd
 lda nmon
 jsr pnum3
 ldx #0
kc
 lda #3
 sta HUDC+40*6+27,x
 inx
 cpx #13
 bne kc
 ; message line
 lda msgt
 beq nomsg
 lda msgnew
 beq msgdone
 lda #0
 sta msgnew
 lda #1
 sta msgshown
 lda #<(HUD+40*5)
 ldy #>(HUD+40*5)
 jsr setd
 lda #32
 ldx #40
 jsr fillrow
 lda msgp
 sta sptr
 lda msgp+1
 sta sptr+1
 lda #<(HUD+40*5+1)
 ldy #>(HUD+40*5+1)
 jsr setd
 jsr puts
 ldx #0
mcl
 lda #7
 sta HUDC+40*5,x
 inx
 cpx #40
 bne mcl
 jmp msgdone
nomsg
 lda msgshown
 beq msgdone
 lda #0
 sta msgshown
 lda #<(HUD+40*5)
 ldy #>(HUD+40*5)
 jsr setd
 lda #32
 ldx #40
 jsr fillrow
msgdone
 rts
 .)

l_health .byt "HEALTH",0
l_armor  .byt "ARMOR",0
l_ammo   .byt "AMMO",0
l_keys   .byt "KEYS",0
l_arms   .byt "ARMS",0
l_kills  .byt "KILLS",0
