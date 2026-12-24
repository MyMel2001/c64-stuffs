; BONUS BOA - C64 game by CLAUDE+MEL, machine code
BORDERCOL = 4
BGCOLOR0 = 0
BGCOLOR1 = 4
BGCOLOR2 = 10
SPRMC1 = 10
SPRMC2 = 1
GAME_LIVES = 3
TTL_LEN = 18
TTL_COL = 11
TTL_ROW = 4
T_WALL = 64
T_BODY = 65
T_HEAD = 66
T_FOOD = 70
T_BONUS = 71
T_POISON = 72
SN_DELAY0 = 9
SN_MINDELAY = 3
SN_EVERYMASK = 1
SN_GROW = 3
SN_FOODS = 15
SN_OBST = 0
SN_OBSTINC = 0
SN_POISON = 0
SN_NMAPS = 3
#define SN_BONUS 1
SPRBYTES = 64
#include "g_core.s"
#include "ge_snake.s"
sn_map0
 .byt 20,4,3,1,23,6,3,1,26,8,3,1,20,20,3,1
 .byt 23,18,3,1,26,16,3,1,33,10,1,5,255

sn_map1
 .byt 18,2,1,8,18,15,1,9,28,5,1,9,28,18,1,6
 .byt 255

sn_map2
 .byt 255

sn_maplo .byt <sn_map0,<sn_map1,<sn_map2
sn_maphi .byt >sn_map0,>sn_map1,>sn_map2

title_top
 .byt 192,193,196,197,200,201,204,205,208,209,32,32,192,193,196,197
 .byt 212,213

title_bot
 .byt 194,195,198,199,202,203,206,207,210,211,32,32,194,195,198,199
 .byt 214,215

s_tag
 .byt 3,1,20,3,8,32,20,8,5,32,19,20,1,18,19,32
 .byt 6,15,18,32,1,32,2,9,7,32,19,3,15,18,5,255

s_ctl1
 .byt 19,20,5,5,18,32,20,8,5,32,19,14,1,11,5,32
 .byt 23,9,20,8,32,20,8,5,32,10,15,25,19,20,9,3
 .byt 11,255

s_ctl2
 .byt 15,18,32,23,32,1,32,19,32,4,46,32,5,1,20,32
 .byt 1,14,4,32,7,18,15,23,46,255

s_ctl3
 .byt 19,20,1,18,19,32,7,9,22,5,32,2,15,14,21,19
 .byt 32,16,15,9,14,20,19,46,255

tilecol
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 12,11,11,11,11,11,10,15,13,1,1,1,1,1,1,1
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
