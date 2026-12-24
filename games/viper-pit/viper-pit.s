; VIPER PIT - C64 game by CLAUDE+MEL, machine code
BORDERCOL = 11
BGCOLOR0 = 0
BGCOLOR1 = 5
BGCOLOR2 = 13
SPRMC1 = 13
SPRMC2 = 7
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
SN_FOODS = 12
SN_OBST = 0
SN_OBSTINC = 0
SN_POISON = 0
SN_NMAPS = 4
SPRBYTES = 64
#include "g_core.s"
#include "ge_snake.s"
sn_map0
 .byt 255

sn_map1
 .byt 10,6,3,3,27,6,3,3,10,17,3,3,27,17,3,3
 .byt 255

sn_map2
 .byt 20,5,12,1,20,19,12,1,6,8,1,3,6,15,1,3
 .byt 255

sn_map3
 .byt 18,8,14,1,18,17,14,1,31,8,1,10,255

sn_maplo .byt <sn_map0,<sn_map1,<sn_map2,<sn_map3
sn_maphi .byt >sn_map0,>sn_map1,>sn_map2,>sn_map3

title_top
 .byt 192,193,196,197,200,201,204,205,208,209,32,32,200,201,196,197
 .byt 212,213

title_bot
 .byt 194,195,198,199,202,203,206,207,210,211,32,32,202,203,198,199
 .byt 214,215

s_tag
 .byt 1,32,3,12,1,19,19,9,3,32,19,14,1,11,5,32
 .byt 23,9,20,8,32,18,15,15,13,19,32,20,15,32,14,1
 .byt 22,9,7,1,20,5,255

s_ctl1
 .byt 19,20,5,5,18,32,20,8,5,32,19,14,1,11,5,32
 .byt 23,9,20,8,32,20,8,5,32,10,15,25,19,20,9,3
 .byt 11,255

s_ctl2
 .byt 15,18,32,23,32,1,32,19,32,4,46,32,5,1,20,32
 .byt 1,14,4,32,7,18,15,23,46,255

s_ctl3
 .byt 4,15,32,14,15,20,32,3,18,1,19,8,46,255

tilecol
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
 .byt 14,13,13,13,13,13,10,15,12,1,1,1,1,1,1,1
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
