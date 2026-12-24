; TOXIC WASTE - C64 demo by CLAUDE+MEL, machine code

#define BAR2 1
BARN = 161
BARG = 11
NBARS = 8
BARBG = 0
BIGLEN = 288
BIGW = 22
TITLEROW = 9
TITLECOL = 9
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
 .byt $5d,$5f,$61,$63,$64,$66,$68,$69,$6b,$6c,$6d,$6f,$70,$71,$72,$73
 .byt $74,$75,$76,$77,$78,$78,$79,$79,$7a,$7a,$7b,$7b,$7b,$7b,$7b,$7b
 .byt $7b,$7b,$7b,$7b,$7b,$7b,$7a,$7a,$7a,$79,$79,$79,$78,$78,$77,$76
 .byt $76,$75,$75,$74,$73,$73,$72,$72,$71,$70,$70,$6f,$6e,$6e,$6d,$6c
 .byt $6c,$6b,$6b,$6a,$6a,$69,$69,$68,$68,$67,$67,$66,$66,$66,$65,$65
 .byt $65,$65,$64,$64,$64,$64,$64,$64,$64,$63,$63,$63,$63,$63,$63,$63
 .byt $63,$63,$63,$63,$63,$63,$63,$63,$64,$64,$64,$64,$63,$63,$63,$63
 .byt $63,$63,$63,$63,$63,$62,$62,$62,$61,$61,$61,$60,$60,$5f,$5f,$5e
 .byt $5d,$5d,$5c,$5b,$5a,$59,$58,$57,$56,$55,$54,$53,$52,$50,$4f,$4e
 .byt $4c,$4b,$49,$48,$46,$45,$43,$42,$40,$3e,$3c,$3b,$39,$37,$35,$34
 .byt $32,$30,$2e,$2c,$2a,$29,$27,$25,$23,$21,$20,$1e,$1c,$1a,$19,$17
 .byt $16,$14,$13,$11,$10,$0e,$0d,$0c,$0b,$09,$08,$07,$07,$06,$05,$04
 .byt $04,$03,$03,$02,$02,$02,$01,$01,$01,$01,$02,$02,$02,$03,$03,$04
 .byt $04,$05,$06,$07,$08,$09,$0a,$0b,$0d,$0e,$10,$11,$13,$14,$16,$18
 .byt $1a,$1b,$1d,$1f,$21,$23,$25,$27,$2a,$2c,$2e,$30,$32,$35,$37,$39
 .byt $3b,$3e,$40,$42,$44,$47,$49,$4b,$4d,$4f,$51,$53,$55,$57,$59,$5b

bar_grad
 .byt 0,5,13,13,7,1,7,13,13,5,0,0,6,14,3,3
 .byt 1,3,3,14,6,0,0,4,10,10,15,1,15,10,10,4
 .byt 0

bar_goff
 .byt 0,11,22

bar_ph0
 .byt 168,178,90,34,188,76,224,151

bar_sp
 .byt 4,5,6,4,5,6,4,5

bar_gr
 .byt 0,1,2,0,1,2,0,1

bar_ph .dsb 8,0
bar2_buf .dsb 161,0
bar2_sin
 .byt $5b,$59,$57,$55,$53,$51,$4f,$4d,$4b,$49,$47,$44,$42,$40,$3e,$3b
 .byt $39,$37,$35,$32,$30,$2e,$2c,$2a,$27,$25,$23,$21,$1f,$1d,$1b,$1a
 .byt $18,$16,$14,$13,$11,$10,$0e,$0d,$0b,$0a,$09,$08,$07,$06,$05,$04
 .byt $04,$03,$03,$02,$02,$02,$01,$01,$01,$01,$02,$02,$02,$03,$03,$04
 .byt $04,$05,$06,$07,$07,$08,$09,$0b,$0c,$0d,$0e,$10,$11,$13,$14,$16
 .byt $17,$19,$1a,$1c,$1e,$20,$21,$23,$25,$27,$29,$2a,$2c,$2e,$30,$32
 .byt $34,$35,$37,$39,$3b,$3c,$3e,$40,$42,$43,$45,$46,$48,$49,$4b,$4c
 .byt $4e,$4f,$50,$52,$53,$54,$55,$56,$57,$58,$59,$5a,$5b,$5c,$5d,$5d
 .byt $5e,$5f,$5f,$60,$60,$61,$61,$61,$62,$62,$62,$63,$63,$63,$63,$63
 .byt $63,$63,$63,$63,$64,$64,$64,$64,$63,$63,$63,$63,$63,$63,$63,$63
 .byt $63,$63,$63,$63,$63,$63,$63,$64,$64,$64,$64,$64,$64,$64,$65,$65
 .byt $65,$65,$66,$66,$66,$67,$67,$68,$68,$69,$69,$6a,$6a,$6b,$6b,$6c
 .byt $6c,$6d,$6e,$6e,$6f,$70,$70,$71,$72,$72,$73,$73,$74,$75,$75,$76
 .byt $76,$77,$78,$78,$79,$79,$79,$7a,$7a,$7a,$7b,$7b,$7b,$7b,$7b,$7b
 .byt $7b,$7b,$7b,$7b,$7b,$7b,$7a,$7a,$79,$79,$78,$78,$77,$76,$75,$74
 .byt $73,$72,$71,$70,$6f,$6d,$6c,$6b,$69,$68,$66,$64,$63,$61,$5f,$5d

bar2_grad = bar_grad
bar2_goff = bar_goff
bar2_ph0
 .byt 71,105,179,56,126,17,40,38

bar2_sp
 .byt 3,4,5,3,4,5,3,4

bar2_gr
 .byt 2,0,1,2,0,1,2,0

bar2_ph .dsb 8,0
big_font
 .byt $3f,$3f,$07,$03,$03,$03,$03,$03,$fc,$fc,$e0,$c0,$c0,$c0,$c0,$c0
 .byt $03,$03,$03,$03,$03,$01,$00,$00,$c0,$c0,$c0,$c0,$c0,$80,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$3c,$3c,$3c,$e0,$f8,$78,$3c,$3c,$3c,$3c,$3c
 .byt $3c,$3c,$3c,$1e,$1f,$07,$00,$00,$3c,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $18,$3c,$3c,$1e,$1f,$07,$03,$03,$18,$3c,$3c,$78,$f8,$e0,$c0,$c0
 .byt $07,$1f,$1e,$3c,$3c,$18,$00,$00,$e0,$f8,$78,$3c,$3c,$18,$00,$00
 .byt $0f,$0f,$07,$03,$03,$03,$03,$03,$f0,$f0,$e0,$c0,$c0,$c0,$c0,$c0
 .byt $03,$03,$03,$07,$0f,$0f,$00,$00,$c0,$c0,$c0,$e0,$f0,$f0,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$3c,$3c,$3c,$e0,$f8,$7c,$1c,$00,$00,$00,$00
 .byt $3c,$3c,$3c,$1e,$1f,$07,$00,$00,$00,$00,$1c,$7c,$f8,$e0,$00,$00
 .byt $18,$3c,$3c,$3c,$3c,$3c,$3c,$3c,$06,$0f,$0f,$0f,$0f,$0f,$cf,$cf
 .byt $3f,$3f,$3f,$3e,$3e,$18,$00,$00,$ff,$ff,$3f,$1f,$1f,$06,$00,$00
 .byt $01,$07,$07,$1f,$1c,$3c,$3f,$3f,$80,$e0,$e0,$f8,$38,$3c,$fc,$fc
 .byt $3e,$3c,$3c,$3c,$3c,$18,$00,$00,$7c,$3c,$3c,$3c,$3c,$18,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$1e,$1f,$07,$e0,$f8,$7c,$1c,$00,$00,$e0,$f8
 .byt $00,$00,$38,$3e,$1f,$07,$00,$00,$78,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$fc,$fc,$00,$00,$00,$00,$c0,$c0
 .byt $3e,$3c,$3c,$3e,$3f,$1f,$00,$00,$00,$00,$00,$00,$fc,$fc,$00,$00

big_top
 .byt 128,129,132,133,136,137,140,141,144,145,32,32,148,149,152,153
 .byt 156,157,128,129,160,161

big_bot
 .byt 130,131,134,135,138,139,142,143,146,147,32,32,150,151,154,155
 .byt 158,159,130,131,162,163

bar_sub
 .byt 32,32,32,32,32,18,1,19,20,5,18,32,2,1,18,19
 .byt 32,15,14,32,1,32,19,20,1,2,12,5,32,18,1,19
 .byt 20,5,18
 .byt 0
scr_msg .byt 32,32,32,20,15,24,9,3,32,23,1,19,20,5,32,32,32,32,32,32,46,46,46,32,32,32,5,22,5,18,25,32,18,1,19,20,5,18,32,12,9,14,5,32,20,1,11,5,19,32,5,24,1,3,20,12,25,32,54,51,32,3,25,3,12,5,19,32,32,32,46,46,46,32,32,32,18,5,19,16,5,3,20,32,20,15,32,20,8,5,32,16,5,15,16,12,5,32,23,8,15,32,11,5,5,16,32,20,8,5,32,15,12,4,32,13,1,3,8,9,14,5,19,32,1,12,9,22,5,32,32,32,46,46,46,32,32,32,20,8,5,32,19,20,1,2,12,5,32,18,1,19,20,5,18,32,8,5,18,5,32,21,19,5,19,32,20,8,5,32,4,15,21,2,12,5,32,9,14,20,5,18,18,21,16,20,32,20,18,9,3,11,32,32,32,46,46,46,32,32,32,14,15,23,32,7,15,32,1,14,4,32,23,18,9,20,5,32,25,15,21,18,32,15,23,14,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
