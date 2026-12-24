; TURBO COBRA - C64 game by CLAUDE+MEL, machine code
BORDERCOL = 2
BGCOLOR0 = 0
BGCOLOR1 = 9
BGCOLOR2 = 2
SPRMC1 = 7
SPRMC2 = 1
GAME_LIVES = 3
TTL_LEN = 22
TTL_COL = 9
TTL_ROW = 4
T_WALL = 64
T_BODY = 65
T_HEAD = 66
T_FOOD = 70
T_BONUS = 71
T_POISON = 72
SN_DELAY0 = 5
SN_MINDELAY = 2
SN_EVERYMASK = 3
SN_GROW = 2
SN_FOODS = 16
SN_OBST = 0
SN_OBSTINC = 0
SN_POISON = 0
SN_NMAPS = 2
SPRBYTES = 64
#include "g_core.s"
#include "ge_snake.s"
sn_map0
 .byt 255

sn_map1
 .byt 20,5,12,1,20,19,12,1,6,8,1,3,6,15,1,3
 .byt 255

sn_maplo .byt <sn_map0,<sn_map1
sn_maphi .byt >sn_map0,>sn_map1

title_top
 .byt 192,193,196,197,200,201,204,205,208,209,32,32,212,213,208,209
 .byt 204,205,200,201,216,217

title_bot
 .byt 194,195,198,199,202,203,206,207,210,211,32,32,214,215,210,211
 .byt 206,207,202,203,218,219

s_tag
 .byt 20,8,5,32,6,1,19,20,5,19,20,32,19,14,1,11
 .byt 5,32,9,14,32,20,15,23,14,255

s_ctl1
 .byt 19,20,5,5,18,32,20,8,5,32,19,14,1,11,5,32
 .byt 23,9,20,8,32,20,8,5,32,10,15,25,19,20,9,3
 .byt 11,255

s_ctl2
 .byt 15,18,32,23,32,1,32,19,32,4,46,32,5,1,20,32
 .byt 1,14,4,32,7,18,15,23,46,255

s_ctl3
 .byt 20,8,9,19,32,15,14,5,32,9,19,32,6,1,19,20
 .byt 46,255

tilecol
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 15,10,15,15,15,15,11,9,12,1,1,1,1,1,1,1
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
