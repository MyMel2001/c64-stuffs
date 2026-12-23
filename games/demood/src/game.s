; ===========================================================================
; game state: new game, level start, logic tic
; ===========================================================================
gameinit
 .(
 lda #100
 sta phealth
 lda #0
 sta parm
 sta pkeys
 lda #3
 sta pwpn
 lda #1
 sta wsel
 lda #50
 sta pammo
 lda #0
 sta pammo+1
 sta pammo+2
 sta pammo+3
 sta wcool
 sta wflash
 sta grin
 rts
 .)

; levelinit: after loadlevel
levelinit
 .(
 lda #0
 sta pkeys
 sta exitf
 sta noisef
 sta msgt
 sta hurt
 lda ticfr
 cmp #4
 bne ntsc
 lda #<212
 sta clawtim
 lda #>212
 sta clawtim+1
 jmp cl
ntsc
 lda #<204
 sta clawtim
 lda #>204
 sta clawtim+1
cl
 lda #0
 sta claw
 sta clawh
 jsr hudinit
 jsr screeninit
 jsr hudinit
 rts
 .)

gamelogic
 .(
 lda tacc
 clc
 adc dtf
 sta tacc
gl
 lda tacc
 cmp ticfr
 bcc done
 sec
 sbc ticfr
 sta tacc
 jsr logictic
 jmp gl
done
 rts
 .)

logictic
 .(
 inc gtime
 bne g1
 inc gtimeh
g1
 jsr doortic
 jsr enttic
 lda msgt
 beq m1
 dec msgt
m1
 rts
 .)
