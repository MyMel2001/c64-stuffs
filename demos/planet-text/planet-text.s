; PLANET TEXT - C64 demo by CLAUDE+MEL, machine code

#define TAB_C 1
#define TAB_OP eor l2r,y
#define TAB_PAL 2
TAB_FG = 1
SPA = 2
SPB = 0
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
scr_msg .byt 32,32,32,16,12,1,14,5,20,32,20,5,24,20,32,32,32,32,32,32,46,46,46,32,32,32,15,14,5,32,6,18,1,13,5,32,15,14,32,1,32,16,1,12,32,3,54,52,32,9,19,32,49,57,54,53,54,32,3,25,3,12,5,19,32,32,32,46,46,46,32,32,32,8,9,32,20,15,32,5,22,5,18,25,15,14,5,32,23,8,15,32,20,25,16,5,4,32,9,14,32,12,9,19,20,9,14,7,19,32,6,18,15,13,32,13,1,7,1,26,9,14,5,19,32,32,32,46,46,46,32,32,32,20,8,5,32,23,8,15,12,5,32,19,3,18,5,5,14,32,9,19,32,2,21,9,12,20,32,6,18,15,13,32,49,48,48,48,32,3,8,1,18,1,3,20,5,18,19,32,32,32,46,46,46,32,32,32,16,18,5,19,19,32,19,16,1,3,5,32,20,15,32,12,5,1,22,5,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 1,1,15,12,15,1,7,1,15,12,11,12,15,1,1,15,3,1,3,15,1,7,15,12,15,1,5,13,1,13,5,1
tab_theme_tab
 .byt 0,2,10,1,0,9,7,1

#include "tables.s"
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
