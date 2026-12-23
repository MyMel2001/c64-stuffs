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
 .dsb $8000-*, 0
 *=$8000
#include "tables.s"
#include "gtables.s"
#include "draw.s"
#include "blk.s"
#include "dup.s"
#include "levels.s"
dataend
 .dsb $b000-*, 0
 *=$b000
#include "text.s"
#include "snd.s"
#include "screens.s"
#include "story.s"
code2end
 .assert code2end < $e000, "second code block overflows into the map"
