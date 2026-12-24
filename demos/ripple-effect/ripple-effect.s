; RIPPLE EFFECT - C64 demo by CLAUDE+MEL, machine code

#define TAB_C 0
#define TAB_OP clc:adc l2r,y
#define TAB_PAL 2
TAB_FG = 7
SPA = 252
SPB = 5
SCRROW = 24
SCRNORM = $18
SCRSPD = 2
irq_cnt = 2

#include "defs.s"
#include "core.s"
irq_ln .byt 242,252
irq_hb .byt 0,0
irq_al .byt <scr_h1,<h_bot
irq_ah .byt >scr_h1,>h_bot
irq_vl .byt <irq_entry,<irq_entry
irq_vh .byt >irq_entry,>irq_entry

#include "fx_tab.s"
#include "scroll.s"
#include "ramp.s"
scr_msg .byt 32,32,32,18,9,16,16,12,5,32,5,6,6,5,3,20,32,32,32,32,32,32,46,46,46,32,32,32,20,8,5,32,23,8,15,12,5,32,19,3,18,5,5,14,32,9,19,32,2,21,9,12,20,32,6,18,15,13,32,49,48,48,48,32,3,8,1,18,1,3,20,5,18,19,32,32,32,46,46,46,32,32,32,19,8,15,21,20,19,32,20,15,32,20,8,5,32,11,5,25,2,15,1,18,4,32,23,1,18,18,9,15,18,19,32,15,6,32,20,8,5,32,19,3,5,14,5,32,32,32,46,46,46,32,32,32,5,22,5,18,25,32,18,1,19,20,5,18,32,12,9,14,5,32,20,1,11,5,19,32,5,24,1,3,20,12,25,32,54,51,32,3,25,3,12,5,19,32,32,32,46,46,46,32,32,32,13,15,18,5,32,4,5,13,15,19,32,9,14,32,20,8,5,32,19,1,13,5,32,6,15,12,4,5,18,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
tab_theme_tab
 .byt 0,9,8,7,6,4,2,7

#include "tables.s"
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
