; TILE MAZE - C64 demo by CLAUDE+MEL, machine code

#define ART_STRIP 1
#define ART_WOB 0
#define ART_BAR 0
SCRROW = 24
SCRNORM = $08
SCRSPD = 2
irq_cnt = 3

#include "defs.s"
#include "core.s"
irq_ln .byt 226,242,252
irq_hb .byt 0,0,0
irq_al .byt <h_split,<scr_h1,<h_bot
irq_ah .byt >h_split,>scr_h1,>h_bot
irq_vl .byt <irq_entry,<irq_entry,<irq_entry
irq_vh .byt >irq_entry,>irq_entry,>irq_entry

#include "fx_art.s"
#include "scroll.s"
art_title .byt 20,9,12,5,32,13,1,26,5,0
art_sub .byt 1,32,3,54,52,32,4,5,13,15,32,2,25,32,3,12,1,21,4,5,32,1,14,4,32,13,5,12,0
scr_msg .byt 32,32,32,20,9,12,5,32,13,1,26,5,32,32,32,32,32,32,46,46,46,32,32,32,20,8,5,32,54,53,49,48,32,18,21,14,19,32,1,20,32,10,21,19,20,32,21,14,4,5,18,32,15,14,5,32,13,5,7,1,8,5,18,20,26,32,32,32,46,46,46,32,32,32,19,8,15,21,20,19,32,20,15,32,20,8,5,32,11,5,25,2,15,1,18,4,32,23,1,18,18,9,15,18,19,32,15,6,32,20,8,5,32,19,3,5,14,5,32,32,32,46,46,46,32,32,32,15,14,5,32,6,18,1,13,5,32,15,14,32,1,32,16,1,12,32,3,54,52,32,9,19,32,49,57,54,53,54,32,3,25,3,12,5,19,32,32,32,46,46,46,32,32,32,5,14,10,15,25,32,20,8,5,32,19,8,15,23,32,32,32,46,46,46,32,32,32,32,32,32,0
scr_col .byt 6,14,3,1,3,14,6,11,2,10,7,1,7,10,2,11,5,13,1,13,5,11,4,10,1,10,4,11,9,8,7,8
#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
art_data .bin 0,0,"art.bin"
