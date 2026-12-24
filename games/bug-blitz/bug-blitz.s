; BUG BLITZ - C64 game by CLAUDE+MEL, machine code
BORDERCOL = 5
BGCOLOR0 = 0
BGCOLOR1 = 11
BGCOLOR2 = 5
SPRMC1 = 13
SPRMC2 = 7
GAME_LIVES = 3
TTL_LEN = 18
TTL_COL = 11
TTL_ROW = 4
T_WALL = 64
T_AL = 65
T_SH = 77
IV_ROWS = 6
IV_COLS = 7
IV_FIRE = 45
IV_SPEED = 26
IV_MIN = 2
IV_NSH = 3
IV_SHROW = 19
PY = 226
IV_PY0 = 214
IV_COOL = 14
IV_BSPEED = 3
IV_UFOWAIT = 250
SP_SHIP = 64
SP_BUL = 65
SP_BOMB = 66
SP_UFO = 67
#define IV_UFO 1
#define KEEP_SCREEN 1
SPRBYTES = 256
#include "g_core.s"
#include "ge_invaders.s"
iv_shx .byt 6,18,30
iv_type .byt 0,1,1,2,2,2

title_top
 .byt 192,193,196,197,200,201,32,32,192,193,204,205,208,209,212,213
 .byt 216,217

title_bot
 .byt 194,195,198,199,202,203,32,32,194,195,206,207,210,211,214,215
 .byt 218,219

s_tag
 .byt 1,32,19,23,1,18,13,32,15,6,32,7,12,15,23,9
 .byt 14,7,32,2,21,7,19,255

s_ctl1
 .byt 12,5,6,20,32,18,9,7,8,20,32,13,15,22,5,46
 .byt 32,6,9,18,5,32,19,8,15,15,20,19,46,255

s_ctl2
 .byt 19,8,15,15,20,32,20,8,5,32,1,12,9,5,14,19
 .byt 32,2,5,6,15,18,5,32,20,8,5,25,32,12,1,14
 .byt 4,46,255

s_ctl3
 .byt 8,9,4,5,32,2,5,8,9,14,4,32,20,8,5,32
 .byt 19,8,9,5,12,4,19,46,255

tilecol
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 9,13,13,13,13,15,15,15,15,11,11,11,11,13,13,13
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1

#include "music.s"
#include "ftab.s"
#include "song.s"
mus_vars
charset_data .bin 0,0,"chars.bin"
sprite_data .bin 0,0,"sprites.bin"
