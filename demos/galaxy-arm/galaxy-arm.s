; GALAXY ARM - C64 demo by CLAUDE+MEL, machine code

#define TAB_C 0
#define TAB_OP clc:adc l2r,y
#define TAB_PAL 2
TAB_FG = 3
SPA = 3
SPB = 4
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
scr_msg .byt 32,32,32,7,1,12,1,24,25,32,1,18,13,32,32,32,32,32,32,46,46,46,32,32,32,20,8,5,32,3,54,52,32,8,1,19,32,54,52,32,11,9,12,15,2,25,20,5,19,32,15,6,32,18,1,13,32,1,14,4,32,1,32,19,9,4,32,3,8,9,16,32,23,9,20,8,32,20,8,18,5,5,32,22,15,9,3,5,19,32,32,32,46,46,46,32,32,32,12,15,22,5,32,20,15,32,5,22,5,18,25,32,4,5,13,15,32,3,15,4,5,18,32,16,1,19,20,32,1,14,4,32,16,18,5,19,5,14,20,32,32,32,46,46,46,32,32,32,1,32,13,21,12,20,9,3,15,12,15,21,18,32,16,9,24,5,12,32,9,19,32,20,23,15,32,8,9,18,5,19,32,16,9,24,5,12,19,32,23,9,4,5,32,32,32,46,46,46,32,32,32,20,21,18,14,32,9,20,32,21,16,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
tab_theme_tab
 .byt 0,6,14,3,0,11,6,3

#include "tables.s"
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
