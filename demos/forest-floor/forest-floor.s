; FOREST FLOOR - C64 demo by CLAUDE+MEL, machine code

#define BAR2 1
BARN = 161
BARG = 11
NBARS = 5
BARBG = 0
BIGLEN = 224
BIGW = 24
TITLEROW = 9
TITLECOL = 8
SUBROW = 12
SCRROW = 24
SCRNORM = $08
SCRSPD = 2
STABX = 8
irq_cnt = 3

#include "defs.s"
#include "core.s"
irq_ln .byt 61,242,252
irq_hb .byt 0,0,0
irq_al .byt <stab_dummy,<scr_h1,<h_bot
irq_ah .byt >stab_dummy,>scr_h1,>h_bot
irq_vl .byt <stab1,<irq_entry,<irq_entry
irq_vh .byt >stab1,>irq_entry,>irq_entry

#include "fx_bars.s"
#include "scroll.s"
#include "stable.s"
stab_dummy rts
stab_go
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
kernel_run
 lda bar_buf+0
 sta $d021
 lda bar2_buf+0
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+1
 sta $d021
 lda bar2_buf+1
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+2
 sta $d021
 lda bar2_buf+2
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+3
 sta $d021
 lda bar2_buf+3
 sta $d020
 nop
 nop
 lda bar_buf+4
 sta $d021
 lda bar2_buf+4
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+5
 sta $d021
 lda bar2_buf+5
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+6
 sta $d021
 lda bar2_buf+6
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+7
 sta $d021
 lda bar2_buf+7
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+8
 sta $d021
 lda bar2_buf+8
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+9
 sta $d021
 lda bar2_buf+9
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+10
 sta $d021
 lda bar2_buf+10
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+11
 sta $d021
 lda bar2_buf+11
 sta $d020
 nop
 nop
 lda bar_buf+12
 sta $d021
 lda bar2_buf+12
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+13
 sta $d021
 lda bar2_buf+13
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+14
 sta $d021
 lda bar2_buf+14
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+15
 sta $d021
 lda bar2_buf+15
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+16
 sta $d021
 lda bar2_buf+16
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+17
 sta $d021
 lda bar2_buf+17
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+18
 sta $d021
 lda bar2_buf+18
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+19
 sta $d021
 lda bar2_buf+19
 sta $d020
 nop
 nop
 lda bar_buf+20
 sta $d021
 lda bar2_buf+20
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+21
 sta $d021
 lda bar2_buf+21
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+22
 sta $d021
 lda bar2_buf+22
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+23
 sta $d021
 lda bar2_buf+23
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+24
 sta $d021
 lda bar2_buf+24
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+25
 sta $d021
 lda bar2_buf+25
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+26
 sta $d021
 lda bar2_buf+26
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+27
 sta $d021
 lda bar2_buf+27
 sta $d020
 nop
 nop
 lda bar_buf+28
 sta $d021
 lda bar2_buf+28
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+29
 sta $d021
 lda bar2_buf+29
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+30
 sta $d021
 lda bar2_buf+30
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+31
 sta $d021
 lda bar2_buf+31
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+32
 sta $d021
 lda bar2_buf+32
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+33
 sta $d021
 lda bar2_buf+33
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+34
 sta $d021
 lda bar2_buf+34
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+35
 sta $d021
 lda bar2_buf+35
 sta $d020
 nop
 nop
 lda bar_buf+36
 sta $d021
 lda bar2_buf+36
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+37
 sta $d021
 lda bar2_buf+37
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+38
 sta $d021
 lda bar2_buf+38
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+39
 sta $d021
 lda bar2_buf+39
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+40
 sta $d021
 lda bar2_buf+40
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+41
 sta $d021
 lda bar2_buf+41
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+42
 sta $d021
 lda bar2_buf+42
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+43
 sta $d021
 lda bar2_buf+43
 sta $d020
 nop
 nop
 lda bar_buf+44
 sta $d021
 lda bar2_buf+44
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+45
 sta $d021
 lda bar2_buf+45
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+46
 sta $d021
 lda bar2_buf+46
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+47
 sta $d021
 lda bar2_buf+47
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+48
 sta $d021
 lda bar2_buf+48
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+49
 sta $d021
 lda bar2_buf+49
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+50
 sta $d021
 lda bar2_buf+50
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+51
 sta $d021
 lda bar2_buf+51
 sta $d020
 nop
 nop
 lda bar_buf+52
 sta $d021
 lda bar2_buf+52
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+53
 sta $d021
 lda bar2_buf+53
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+54
 sta $d021
 lda bar2_buf+54
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+55
 sta $d021
 lda bar2_buf+55
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+56
 sta $d021
 lda bar2_buf+56
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+57
 sta $d021
 lda bar2_buf+57
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+58
 sta $d021
 lda bar2_buf+58
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+59
 sta $d021
 lda bar2_buf+59
 sta $d020
 nop
 nop
 lda bar_buf+60
 sta $d021
 lda bar2_buf+60
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+61
 sta $d021
 lda bar2_buf+61
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+62
 sta $d021
 lda bar2_buf+62
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+63
 sta $d021
 lda bar2_buf+63
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+64
 sta $d021
 lda bar2_buf+64
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+65
 sta $d021
 lda bar2_buf+65
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+66
 sta $d021
 lda bar2_buf+66
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+67
 sta $d021
 lda bar2_buf+67
 sta $d020
 nop
 nop
 lda bar_buf+68
 sta $d021
 lda bar2_buf+68
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+69
 sta $d021
 lda bar2_buf+69
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+70
 sta $d021
 lda bar2_buf+70
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+71
 sta $d021
 lda bar2_buf+71
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+72
 sta $d021
 lda bar2_buf+72
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+73
 sta $d021
 lda bar2_buf+73
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+74
 sta $d021
 lda bar2_buf+74
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+75
 sta $d021
 lda bar2_buf+75
 sta $d020
 nop
 nop
 lda bar_buf+76
 sta $d021
 lda bar2_buf+76
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+77
 sta $d021
 lda bar2_buf+77
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+78
 sta $d021
 lda bar2_buf+78
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+79
 sta $d021
 lda bar2_buf+79
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+80
 sta $d021
 lda bar2_buf+80
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+81
 sta $d021
 lda bar2_buf+81
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+82
 sta $d021
 lda bar2_buf+82
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+83
 sta $d021
 lda bar2_buf+83
 sta $d020
 nop
 nop
 lda bar_buf+84
 sta $d021
 lda bar2_buf+84
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+85
 sta $d021
 lda bar2_buf+85
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+86
 sta $d021
 lda bar2_buf+86
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+87
 sta $d021
 lda bar2_buf+87
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+88
 sta $d021
 lda bar2_buf+88
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+89
 sta $d021
 lda bar2_buf+89
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+90
 sta $d021
 lda bar2_buf+90
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+91
 sta $d021
 lda bar2_buf+91
 sta $d020
 nop
 nop
 lda bar_buf+92
 sta $d021
 lda bar2_buf+92
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+93
 sta $d021
 lda bar2_buf+93
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+94
 sta $d021
 lda bar2_buf+94
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+95
 sta $d021
 lda bar2_buf+95
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+96
 sta $d021
 lda bar2_buf+96
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+97
 sta $d021
 lda bar2_buf+97
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+98
 sta $d021
 lda bar2_buf+98
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+99
 sta $d021
 lda bar2_buf+99
 sta $d020
 nop
 nop
 lda bar_buf+100
 sta $d021
 lda bar2_buf+100
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+101
 sta $d021
 lda bar2_buf+101
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+102
 sta $d021
 lda bar2_buf+102
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+103
 sta $d021
 lda bar2_buf+103
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+104
 sta $d021
 lda bar2_buf+104
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+105
 sta $d021
 lda bar2_buf+105
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+106
 sta $d021
 lda bar2_buf+106
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+107
 sta $d021
 lda bar2_buf+107
 sta $d020
 nop
 nop
 lda bar_buf+108
 sta $d021
 lda bar2_buf+108
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+109
 sta $d021
 lda bar2_buf+109
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+110
 sta $d021
 lda bar2_buf+110
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+111
 sta $d021
 lda bar2_buf+111
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+112
 sta $d021
 lda bar2_buf+112
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+113
 sta $d021
 lda bar2_buf+113
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+114
 sta $d021
 lda bar2_buf+114
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+115
 sta $d021
 lda bar2_buf+115
 sta $d020
 nop
 nop
 lda bar_buf+116
 sta $d021
 lda bar2_buf+116
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+117
 sta $d021
 lda bar2_buf+117
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+118
 sta $d021
 lda bar2_buf+118
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+119
 sta $d021
 lda bar2_buf+119
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+120
 sta $d021
 lda bar2_buf+120
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+121
 sta $d021
 lda bar2_buf+121
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+122
 sta $d021
 lda bar2_buf+122
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+123
 sta $d021
 lda bar2_buf+123
 sta $d020
 nop
 nop
 lda bar_buf+124
 sta $d021
 lda bar2_buf+124
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+125
 sta $d021
 lda bar2_buf+125
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+126
 sta $d021
 lda bar2_buf+126
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+127
 sta $d021
 lda bar2_buf+127
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+128
 sta $d021
 lda bar2_buf+128
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+129
 sta $d021
 lda bar2_buf+129
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+130
 sta $d021
 lda bar2_buf+130
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+131
 sta $d021
 lda bar2_buf+131
 sta $d020
 nop
 nop
 lda bar_buf+132
 sta $d021
 lda bar2_buf+132
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+133
 sta $d021
 lda bar2_buf+133
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+134
 sta $d021
 lda bar2_buf+134
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+135
 sta $d021
 lda bar2_buf+135
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+136
 sta $d021
 lda bar2_buf+136
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+137
 sta $d021
 lda bar2_buf+137
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+138
 sta $d021
 lda bar2_buf+138
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+139
 sta $d021
 lda bar2_buf+139
 sta $d020
 nop
 nop
 lda bar_buf+140
 sta $d021
 lda bar2_buf+140
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+141
 sta $d021
 lda bar2_buf+141
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+142
 sta $d021
 lda bar2_buf+142
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+143
 sta $d021
 lda bar2_buf+143
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+144
 sta $d021
 lda bar2_buf+144
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+145
 sta $d021
 lda bar2_buf+145
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+146
 sta $d021
 lda bar2_buf+146
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+147
 sta $d021
 lda bar2_buf+147
 sta $d020
 nop
 nop
 lda bar_buf+148
 sta $d021
 lda bar2_buf+148
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+149
 sta $d021
 lda bar2_buf+149
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+150
 sta $d021
 lda bar2_buf+150
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+151
 sta $d021
 lda bar2_buf+151
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+152
 sta $d021
 lda bar2_buf+152
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+153
 sta $d021
 lda bar2_buf+153
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+154
 sta $d021
 lda bar2_buf+154
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+155
 sta $d021
 lda bar2_buf+155
 sta $d020
 nop
 nop
 lda bar_buf+156
 sta $d021
 lda bar2_buf+156
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+157
 sta $d021
 lda bar2_buf+157
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+158
 sta $d021
 lda bar2_buf+158
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+159
 sta $d021
 lda bar2_buf+159
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+160
 sta $d021
 lda bar2_buf+160
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop

 rts
kernel jmp kernel_run
#include "bars.s"
; ===========================================================================
; Bar drawing into a per-line colour buffer (the stable raster kernel reads it)
; Needs BARN (lines in the buffer), BARG (gradient length), NBARS, and the data
;   bar2_buf  BARN bytes    bar2_sin  256 bytes, line offset 0..BARN-BARG
;   bar2_ph0 bar2_sp bar2_gr (per bar - start phase, speed, gradient number), bar2_grad (gradients)
;   BARBG    the colour between the bars
; bar2_draw clears the buffer, moves every bar and draws it.
; ===========================================================================
bar2_clear
 ldx #0
 lda #BARBG
@c sta bar2_buf,x
 inx
 cpx #BARN
 bne @c
 rts

bar2_draw
 jsr bar2_clear
 ldx #0
@b lda bar2_ph,x
 clc
 adc bar2_sp,x
 sta bar2_ph,x
 tay
 lda bar2_sin,y
 sta tmp0               ; first line
 lda bar2_gr,x
 tay
 lda bar2_goff,y         ; offset of the gradient in bar2_grad
 sta tmp1
 stx tmp2
 ldx tmp0
 ldy tmp1
 lda #BARG
 sta tmp3
@d lda bar2_grad,y
 beq @s                 ; colour 0 in a gradient means transparent
 sta bar2_buf,x
@s inx
 iny
 dec tmp3
 bne @d
 ldx tmp2
 inx
 cpx #NBARS
 bne @b
 rts

; the phases advance by themselves, bar2_ph starts out as bar2_ph0
bar2_init
 ldx #NBARS-1
@i lda bar2_ph0,x
 sta bar2_ph,x
 dex
 bpl @i
 rts

bar_buf .dsb 161,0
bar_sin
 .byt $00,$01,$02,$03,$05,$06,$07,$08,$09,$0a,$0c,$0d,$0e,$0f,$10,$11
 .byt $13,$14,$15,$16,$17,$18,$1a,$1b,$1c,$1d,$1e,$1f,$21,$22,$23,$24
 .byt $25,$26,$28,$29,$2a,$2b,$2c,$2d,$2f,$30,$31,$32,$33,$34,$36,$37
 .byt $38,$39,$3a,$3b,$3d,$3e,$3f,$40,$41,$42,$44,$45,$46,$47,$48,$49
 .byt $4a,$4c,$4d,$4e,$4f,$50,$51,$53,$54,$55,$56,$57,$58,$5a,$5b,$5c
 .byt $5d,$5e,$5f,$61,$62,$63,$64,$65,$66,$68,$69,$6a,$6b,$6c,$6d,$6f
 .byt $70,$71,$72,$73,$74,$76,$77,$78,$79,$7a,$7b,$7d,$7e,$7f,$80,$81
 .byt $82,$84,$85,$86,$87,$88,$89,$8b,$8c,$8d,$8e,$8f,$90,$92,$93,$94
 .byt $95,$94,$93,$92,$90,$8f,$8e,$8d,$8c,$8b,$89,$88,$87,$86,$85,$84
 .byt $82,$81,$80,$7f,$7e,$7d,$7b,$7a,$79,$78,$77,$76,$74,$73,$72,$71
 .byt $70,$6f,$6d,$6c,$6b,$6a,$69,$68,$66,$65,$64,$63,$62,$61,$5f,$5e
 .byt $5d,$5c,$5b,$5a,$58,$57,$56,$55,$54,$53,$51,$50,$4f,$4e,$4d,$4c
 .byt $4a,$49,$48,$47,$46,$45,$44,$42,$41,$40,$3f,$3e,$3d,$3b,$3a,$39
 .byt $38,$37,$36,$34,$33,$32,$31,$30,$2f,$2d,$2c,$2b,$2a,$29,$28,$26
 .byt $25,$24,$23,$22,$21,$1f,$1e,$1d,$1c,$1b,$1a,$18,$17,$16,$15,$14
 .byt $13,$11,$10,$0f,$0e,$0d,$0c,$0a,$09,$08,$07,$06,$05,$03,$02,$01

bar_grad
 .byt 0,2,2,10,15,1,15,10,2,2,0,0,2,8,8,7
 .byt 1,7,8,8,2,0,0,4,10,10,15,1,15,10,10,4
 .byt 0

bar_goff
 .byt 0,11,22

bar_ph0
 .byt 11,239,141,26,217

bar_sp
 .byt 4,5,6,4,5

bar_gr
 .byt 0,1,2,0,1

bar_ph .dsb 5,0
bar2_buf .dsb 161,0
bar2_sin
 .byt $01,$02,$03,$05,$06,$07,$08,$09,$0a,$0c,$0d,$0e,$0f,$10,$11,$13
 .byt $14,$15,$16,$17,$18,$1a,$1b,$1c,$1d,$1e,$1f,$21,$22,$23,$24,$25
 .byt $26,$28,$29,$2a,$2b,$2c,$2d,$2f,$30,$31,$32,$33,$34,$36,$37,$38
 .byt $39,$3a,$3b,$3d,$3e,$3f,$40,$41,$42,$44,$45,$46,$47,$48,$49,$4a
 .byt $4c,$4d,$4e,$4f,$50,$51,$53,$54,$55,$56,$57,$58,$5a,$5b,$5c,$5d
 .byt $5e,$5f,$61,$62,$63,$64,$65,$66,$68,$69,$6a,$6b,$6c,$6d,$6f,$70
 .byt $71,$72,$73,$74,$76,$77,$78,$79,$7a,$7b,$7d,$7e,$7f,$80,$81,$82
 .byt $84,$85,$86,$87,$88,$89,$8b,$8c,$8d,$8e,$8f,$90,$92,$93,$94,$95
 .byt $94,$93,$92,$90,$8f,$8e,$8d,$8c,$8b,$89,$88,$87,$86,$85,$84,$82
 .byt $81,$80,$7f,$7e,$7d,$7b,$7a,$79,$78,$77,$76,$74,$73,$72,$71,$70
 .byt $6f,$6d,$6c,$6b,$6a,$69,$68,$66,$65,$64,$63,$62,$61,$5f,$5e,$5d
 .byt $5c,$5b,$5a,$58,$57,$56,$55,$54,$53,$51,$50,$4f,$4e,$4d,$4c,$4a
 .byt $49,$48,$47,$46,$45,$44,$42,$41,$40,$3f,$3e,$3d,$3b,$3a,$39,$38
 .byt $37,$36,$34,$33,$32,$31,$30,$2f,$2d,$2c,$2b,$2a,$29,$28,$26,$25
 .byt $24,$23,$22,$21,$1f,$1e,$1d,$1c,$1b,$1a,$18,$17,$16,$15,$14,$13
 .byt $11,$10,$0f,$0e,$0d,$0c,$0a,$09,$08,$07,$06,$05,$03,$02,$01,$00

bar2_grad = bar_grad
bar2_goff = bar_goff
bar2_ph0
 .byt 15,24,1,42,194

bar2_sp
 .byt 3,4,5,3,4

bar2_gr
 .byt 2,0,1,2,0

bar2_ph .dsb 5,0
big_font
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$fc,$fc,$00,$00,$00,$00,$c0,$c0
 .byt $3e,$3c,$3c,$3c,$3c,$18,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$3c,$3c,$3c,$e0,$f8,$78,$3c,$3c,$3c,$3c,$3c
 .byt $3c,$3c,$3c,$1e,$1f,$07,$00,$00,$3c,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$e0,$f8,$78,$3c,$3c,$78,$f8,$e0
 .byt $3f,$3f,$3c,$3c,$3c,$18,$00,$00,$c0,$c0,$e0,$78,$7c,$1c,$00,$00
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$fc,$fc,$00,$00,$00,$00,$c0,$c0
 .byt $3e,$3c,$3c,$3e,$3f,$1f,$00,$00,$00,$00,$00,$00,$fc,$fc,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$1e,$1f,$07,$e0,$f8,$7c,$1c,$00,$00,$e0,$f8
 .byt $00,$00,$38,$3e,$1f,$07,$00,$00,$78,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $3f,$3f,$07,$03,$03,$03,$03,$03,$fc,$fc,$e0,$c0,$c0,$c0,$c0,$c0
 .byt $03,$03,$03,$03,$03,$01,$00,$00,$c0,$c0,$c0,$c0,$c0,$80,$00,$00
 .byt $18,$3c,$3c,$3c,$3c,$3c,$3c,$3c,$00,$00,$00,$00,$00,$00,$00,$00
 .byt $3c,$3c,$3c,$3e,$3f,$1f,$00,$00,$00,$00,$00,$00,$fc,$fc,$00,$00

big_top
 .byt 128,129,132,133,136,137,140,141,144,145,148,149,32,32,128,129
 .byt 152,153,132,133,132,133,136,137

big_bot
 .byt 130,131,134,135,138,139,142,143,146,147,150,151,32,32,130,131
 .byt 154,155,134,135,134,135,138,139

bar_sub
 .byt 32,32,32,32,32,18,1,19,20,5,18,32,2,1,18,19
 .byt 32,15,14,32,1,32,19,20,1,2,12,5,32,18,1,19
 .byt 20,5,18
 .byt 0
scr_msg .byt 32,32,32,6,15,18,5,19,20,32,6,12,15,15,18,32,32,32,32,32,32,46,46,46,32,32,32,20,8,5,32,23,8,15,12,5,32,19,3,18,5,5,14,32,9,19,32,2,21,9,12,20,32,6,18,15,13,32,49,48,48,48,32,3,8,1,18,1,3,20,5,18,19,32,32,32,46,46,46,32,32,32,8,9,32,20,15,32,5,22,5,18,25,15,14,5,32,23,8,15,32,20,25,16,5,4,32,9,14,32,12,9,19,20,9,14,7,19,32,6,18,15,13,32,13,1,7,1,26,9,14,5,19,32,32,32,46,46,46,32,32,32,5,22,5,18,25,32,18,1,19,20,5,18,32,12,9,14,5,32,20,1,11,5,19,32,5,24,1,3,20,12,25,32,54,51,32,3,25,3,12,5,19,32,32,32,46,46,46,32,32,32,20,8,1,14,11,19,32,6,15,18,32,23,1,20,3,8,9,14,7,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
