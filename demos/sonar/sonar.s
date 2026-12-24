; SONAR - C64 demo by CLAUDE+MEL, machine code

#define TAB_C 0
#define TAB_OP clc:adc l2r,y
#define TAB_PAL 3
TAB_FG = 7
SPA = 252
SPB = 251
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
scr_msg .byt 32,32,32,19,15,14,1,18,32,32,32,32,32,32,46,46,46,32,32,32,20,8,5,32,23,8,15,12,5,32,19,3,18,5,5,14,32,9,19,32,2,21,9,12,20,32,6,18,15,13,32,49,48,48,48,32,3,8,1,18,1,3,20,5,18,19,32,32,32,46,46,46,32,32,32,1,32,2,9,7,32,23,1,22,5,32,20,15,32,1,12,12,32,19,9,4,32,3,15,13,16,15,19,5,18,19,32,32,32,46,46,46,32,32,32,15,14,5,32,6,18,1,13,5,32,15,14,32,1,32,16,1,12,32,3,54,52,32,9,19,32,49,57,54,53,54,32,3,25,3,12,5,19,32,32,32,46,46,46,32,32,32,14,15,23,32,7,15,32,1,14,4,32,23,18,9,20,5,32,25,15,21,18,32,15,23,14,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
tab_theme_tab
 .byt 9,8,5,7,0,9,8,7,0,11,5,7

#include "tables.s"
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
