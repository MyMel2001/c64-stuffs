; ===========================================================================
; messages and names
; ===========================================================================
msgkey      .byt "YOU NEED THE RIGHT KEYCARD",0
msgsecret   .byt "YOU FOUND A SECRET!",0
msgmed      .byt "MEDKIT: +25 HEALTH",0
msgstim     .byt "STIM: +10 HEALTH",0
msgarm      .byt "PICKED UP A BODY VEST",0
msgkeyr     .byt "RED KEYCARD",0
msgkeyb     .byt "BLUE KEYCARD",0
msgkeyy     .byt "YELLOW KEYCARD",0
msgwshot    .byt "YOU GOT THE PUMP GUN!",0
msgwchain   .byt "YOU GOT THE RATTLER!",0
msgwlob     .byt "YOU GOT THE LOBBER!",0
msgwarc     .byt "YOU GOT THE ARC RIFLE!",0
msgsuper    .byt "OVERCHARGE: HEALTH AND VEST!",0
msgicon     .byt "THE ICON FALLS SILENT",0
msggate     .byt "A GATE GRINDS OPEN",0
msgwake     .byt "THE ICON AWAKENS. IT SEES YOU.",0
msgclaude   .byt "HI. I'M CLAUDE. I WROTE THIS. CAREFUL!",0
msgpinch    .byt "PINCH! CLAUDE'S CLAW GETS YOU",0
msgammo0    .byt "PICKED UP A CLIP",0
msgammo1    .byt "PICKED UP A BOX OF BULLETS",0
msgammo2    .byt "PICKED UP 4 SHELLS",0
msgammo3    .byt "PICKED UP A BOX OF SHELLS",0
msgammo4    .byt "PICKED UP A ROCKET",0
msgammo5    .byt "PICKED UP A CRATE OF ROCKETS",0
msgammo6    .byt "PICKED UP A CELL",0
msgammo7    .byt "PICKED UP A CELL PACK",0
ammomsg_lo
 .byt <msgammo0,<msgammo1,<msgammo2,<msgammo3,<msgammo4,<msgammo5,<msgammo6,<msgammo7
ammomsg_hi
 .byt >msgammo0,>msgammo1,>msgammo2,>msgammo3,>msgammo4,>msgammo5,>msgammo6,>msgammo7

wn0 .byt "KNUCKLES",0
wn1 .byt "SIDEARM",0
wn2 .byt "PUMP GUN",0
wn3 .byt "RATTLER",0
wn4 .byt "LOBBER",0
wn5 .byt "ARC RIFLE",0
wname_lo .byt <wn0,<wn1,<wn2,<wn3,<wn4,<wn5
wname_hi .byt >wn0,>wn1,>wn2,>wn3,>wn4,>wn5
