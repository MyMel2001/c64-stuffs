; RAINBOW BRIDGE - C64 demo by CLAUDE+MEL, machine code

#define BAR2 0
BARN = 189
BARG = 11
NBARS = 5
BARBG = 0
BIGLEN = 320
BIGW = 28
TITLEROW = 9
TITLECOL = 6
SUBROW = 12
SCRROW = 24
SCRNORM = $08
SCRSPD = 2
STABX = 8
irq_cnt = 3

#include "defs.s"
#include "core.s"
irq_ln .byt 39,242,252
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+4
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+10
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+12
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+18
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+20
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+26
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+28
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+34
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+36
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+42
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+44
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+50
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+52
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+58
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+60
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+66
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+68
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+74
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+76
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+82
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+84
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+90
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+92
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+98
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+100
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+106
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+108
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+114
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+116
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+122
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+124
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+130
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+132
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+138
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+140
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+146
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+148
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+154
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+156
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+161
 sta $d021
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+162
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+163
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+164
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+165
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+166
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+167
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+168
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+169
 sta $d021
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+170
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+171
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+172
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+173
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+174
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+175
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+176
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+177
 sta $d021
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+178
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+179
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+180
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+181
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+182
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+183
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+184
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+185
 sta $d021
 sta $d020
 nop
 nop
 nop
 nop
 lda bar_buf+186
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+187
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 lda bar_buf+188
 sta $d021
 sta $d020
 bit $ea
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
 nop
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
bar_buf .dsb 189,0
bar_sin
 .byt $00,$01,$03,$04,$06,$07,$08,$0a,$0b,$0c,$0e,$0f,$11,$12,$13,$15
 .byt $16,$18,$19,$1a,$1c,$1d,$1e,$20,$21,$23,$24,$25,$27,$28,$29,$2b
 .byt $2c,$2e,$2f,$30,$32,$33,$35,$36,$37,$39,$3a,$3b,$3d,$3e,$40,$41
 .byt $42,$44,$45,$47,$48,$49,$4b,$4c,$4d,$4f,$50,$52,$53,$54,$56,$57
 .byt $58,$5a,$5b,$5d,$5e,$5f,$61,$62,$64,$65,$66,$68,$69,$6a,$6c,$6d
 .byt $6f,$70,$71,$73,$74,$76,$77,$78,$7a,$7b,$7c,$7e,$7f,$81,$82,$83
 .byt $85,$86,$88,$89,$8a,$8c,$8d,$8e,$90,$91,$93,$94,$95,$97,$98,$99
 .byt $9b,$9c,$9e,$9f,$a0,$a2,$a3,$a5,$a6,$a7,$a9,$aa,$ab,$ad,$ae,$b0
 .byt $b1,$b0,$ae,$ad,$ab,$aa,$a9,$a7,$a6,$a5,$a3,$a2,$a0,$9f,$9e,$9c
 .byt $9b,$99,$98,$97,$95,$94,$93,$91,$90,$8e,$8d,$8c,$8a,$89,$88,$86
 .byt $85,$83,$82,$81,$7f,$7e,$7c,$7b,$7a,$78,$77,$76,$74,$73,$71,$70
 .byt $6f,$6d,$6c,$6a,$69,$68,$66,$65,$64,$62,$61,$5f,$5e,$5d,$5b,$5a
 .byt $58,$57,$56,$54,$53,$52,$50,$4f,$4d,$4c,$4b,$49,$48,$47,$45,$44
 .byt $42,$41,$40,$3e,$3d,$3b,$3a,$39,$37,$36,$35,$33,$32,$30,$2f,$2e
 .byt $2c,$2b,$29,$28,$27,$25,$24,$23,$21,$20,$1e,$1d,$1c,$1a,$19,$18
 .byt $16,$15,$13,$12,$11,$0f,$0e,$0c,$0b,$0a,$08,$07,$06,$04,$03,$01

bar_grad
 .byt 0,9,8,2,7,1,7,2,8,9,0,0,6,4,10,15
 .byt 1,15,10,4,6,0,0,5,13,13,7,1,7,13,13,5
 .byt 0

bar_goff
 .byt 0,11,22

bar_ph0
 .byt 0,51,102,153,204

bar_sp
 .byt 2,3,4,2,3

bar_gr
 .byt 0,1,2,0,1

bar_ph .dsb 5,0
big_font
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$e0,$f8,$78,$3c,$3c,$78,$f8,$e0
 .byt $3f,$3f,$3c,$3c,$3c,$18,$00,$00,$c0,$c0,$e0,$78,$7c,$1c,$00,$00
 .byt $01,$07,$07,$1f,$1c,$3c,$3f,$3f,$80,$e0,$e0,$f8,$38,$3c,$fc,$fc
 .byt $3e,$3c,$3c,$3c,$3c,$18,$00,$00,$7c,$3c,$3c,$3c,$3c,$18,$00,$00
 .byt $0f,$0f,$07,$03,$03,$03,$03,$03,$f0,$f0,$e0,$c0,$c0,$c0,$c0,$c0
 .byt $03,$03,$03,$07,$0f,$0f,$00,$00,$c0,$c0,$c0,$e0,$f0,$f0,$00,$00
 .byt $18,$3e,$3e,$3f,$3f,$3f,$3f,$3f,$18,$3c,$3c,$3c,$fc,$fc,$fc,$fc
 .byt $3c,$3c,$3c,$3c,$3c,$18,$00,$00,$fc,$7c,$7c,$3c,$3c,$18,$00,$00
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$e0,$f8,$78,$3c,$3c,$78,$f0,$f0
 .byt $3e,$3c,$3c,$3e,$3f,$1f,$00,$00,$78,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$3c,$3c,$3c,$e0,$f8,$78,$3c,$3c,$3c,$3c,$3c
 .byt $3c,$3c,$3c,$1e,$1f,$07,$00,$00,$3c,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $18,$3c,$3c,$3c,$3c,$3c,$3c,$3c,$06,$0f,$0f,$0f,$0f,$0f,$cf,$cf
 .byt $3f,$3f,$3f,$3e,$3e,$18,$00,$00,$ff,$ff,$3f,$1f,$1f,$06,$00,$00
 .byt $1f,$3f,$3c,$3c,$3c,$3c,$3c,$3c,$80,$e0,$e0,$78,$78,$3c,$3c,$3c
 .byt $3c,$3c,$3c,$3c,$3f,$1f,$00,$00,$3c,$78,$78,$e0,$e0,$80,$00,$00
 .byt $07,$1f,$1e,$3c,$3c,$3c,$3c,$3c,$e0,$f8,$7c,$1c,$00,$00,$f8,$fc
 .byt $3c,$3c,$3c,$1e,$1f,$07,$00,$00,$7c,$3c,$3c,$78,$f8,$e0,$00,$00
 .byt $1f,$3f,$3e,$3c,$3c,$3e,$3f,$3f,$fc,$fc,$00,$00,$00,$00,$c0,$c0
 .byt $3e,$3c,$3c,$3e,$3f,$1f,$00,$00,$00,$00,$00,$00,$fc,$fc,$00,$00

big_top
 .byt 128,129,132,133,136,137,140,141,144,145,148,149,152,153,32,32
 .byt 144,145,128,129,136,137,156,157,160,161,164,165

big_bot
 .byt 130,131,134,135,138,139,142,143,146,147,150,151,154,155,32,32
 .byt 146,147,130,131,138,139,158,159,162,163,166,167

bar_sub
 .byt 32,32,32,32,32,18,1,19,20,5,18,32,2,1,18,19
 .byt 32,15,14,32,1,32,19,20,1,2,12,5,32,18,1,19
 .byt 20,5,18
 .byt 0
scr_msg .byt 32,32,32,18,1,9,14,2,15,23,32,2,18,9,4,7,5,32,32,32,32,32,32,46,46,46,32,32,32,1,32,2,1,4,32,12,9,14,5,32,19,20,5,1,12,19,32,52,51,32,3,25,3,12,5,19,32,6,18,15,13,32,20,8,5,32,3,16,21,32,32,32,46,46,46,32,32,32,7,18,5,5,20,9,14,7,19,32,20,15,32,5,22,5,18,25,2,15,4,25,32,23,8,15,32,19,20,9,12,12,32,12,15,22,5,19,32,56,32,2,9,20,32,13,1,3,8,9,14,5,19,32,32,32,46,46,46,32,32,32,19,16,18,9,20,5,19,32,1,18,5,32,50,52,32,2,25,32,50,49,32,16,9,24,5,12,19,32,1,14,4,32,20,8,5,18,5,32,1,18,5,32,15,14,12,25,32,5,9,7,8,20,32,15,6,32,20,8,5,13,32,32,32,46,46,46,32,32,32,20,8,9,19,32,19,3,18,15,12,12,5,18,32,23,18,1,16,19,32,1,18,15,21,14,4,32,19,15,32,23,1,9,20,32,6,15,18,32,9,20,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
