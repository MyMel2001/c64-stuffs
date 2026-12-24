; TEXT TUNNEL - C64 demo by CLAUDE+MEL, machine code

#define TAB_C 1
#define TAB_OP eor l2r,y
#define TAB_PAL 2
TAB_FG = 7
SPA = 254
SPB = 252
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
scr_msg .byt 32,32,32,20,5,24,20,32,20,21,14,14,5,12,32,32,32,32,32,32,46,46,46,32,32,32,20,8,5,32,54,53,49,48,32,18,21,14,19,32,1,20,32,10,21,19,20,32,21,14,4,5,18,32,15,14,5,32,13,5,7,1,8,5,18,20,26,32,32,32,46,46,46,32,32,32,12,15,22,5,32,20,15,32,5,22,5,18,25,32,4,5,13,15,32,3,15,4,5,18,32,16,1,19,20,32,1,14,4,32,16,18,5,19,5,14,20,32,32,32,46,46,46,32,32,32,1,32,2,1,4,32,12,9,14,5,32,19,20,5,1,12,19,32,52,51,32,3,25,3,12,5,19,32,6,18,15,13,32,20,8,5,32,3,16,21,32,32,32,46,46,46,32,32,32,20,8,1,14,11,19,32,6,15,18,32,23,1,20,3,8,9,14,7,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
tab_theme_tab
 .byt 0,2,8,7,0,11,5,7

#include "tables.s"
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
