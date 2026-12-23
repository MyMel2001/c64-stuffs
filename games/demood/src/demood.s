; ===========================================================================
; DEMOOD - a DOOM-like raycaster for the Commodore 64
; ===========================================================================
 .word $0801
 *=$0801
 .word basicend
 .word 10
 .byt $9e,"2064",0
basicend
 .word 0
 .dsb $0810-*, 0
 *=$0810

#include "defs.s"
#include "consts.s"
#include "types.s"

 jmp start
#include "main.s"
#include "math.s"
#include "cast.s"
#include "data.s"
#include "vars.s"
#include "sprtab.s"
#include "game.s"
#include "ent.s"
#include "mon.s"
#include "spr.s"
#include "hud.s"
#include "stubs.s"
testhook
 jmp testhook
codeend
 .assert codeend < $4000, "code overflows into the charset"

 .dsb $4000-*, 0
 *=$4000
 .bin 0,0,"gen/charset.bin"
 *=$4800
 .dsb $400, 0           ; screen
 *=$4c00
 .bin 0,0,"gen/sprites.bin"
spriteend
#include "levels_a.s"
levels_a_end
 .assert levels_a_end <= $8000, "level data segment a overflows"
 .dsb $8000-*, 0
 *=$8000
#include "tables.s"
#include "gtables.s"
#include "draw.s"
#include "blk.s"
#include "dup.s"
#include "levels_b.s"
#include "levels.s"
dataend
 .assert dataend <= $b000, "main data block overflows into the second code block"
 .dsb $b000-*, 0
 *=$b000
#include "text.s"
#include "snd.s"
#include "screens.s"
#include "story.s"
code2end
#include "levels_c.s"
levels_c_end
 .assert levels_c_end <= $d000, "level data segment c overflows into the I/O area"
 .assert code2end < $e000, "second code block overflows into the map"
