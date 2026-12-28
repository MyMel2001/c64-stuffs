; AIRMOUSE - the C64 side of c64-airmouse, machine code
;
; Reads the keyboard matrix 60 times a second and sends every key press AND
; release, so the PC sees CTRL, C= and SHIFT and knows how long keys are held.
; Uses the Ultimate's network interface at $DF1C, or else a SwiftLink with a
; Hayes modem at $DE00.
;
; build:  xa -XCA65 -o airmouse.prg airmouse.s
;
; To the PC:    $02 pin CR   log in as this program
;               $80+key      key down   (key = column * 8 + row, 0-63)
;               $40+key      key up
;               $01          still here
; From the PC:  $06 / $15    pin right / wrong
;               $80+bits     1 mouse mode, 2 ctrl, 4 alt, 8 shift, 16 meta,
;                            32 caps lock. sent at least once a second
;               "q"          bye

CHROUT = $ffd2
GETIN = $ffe4
PLOT = $fff0
JIFFY = $a2
NDX = $c6               ; length of the keyboard buffer
MODE = $0291            ; bit 7: C= and SHIFT do not swap the character set

U_CTL = $df1c           ; Ultimate command interface
U_CMD = $df1d
U_DATA = $df1e
U_STAT = $df1f

A_DATA = $de00          ; SwiftLink
A_STAT = $de01
A_CMD = $de02
A_CTL = $de03

ptr = $fb
ptr2 = $fd

HOSTMAX = 63
PORTMAX = 5
PINMAX = 32
STATROW = 5

 .word $0801
 * = $0801
 .word basend, 2026
 .byt $9e, "2061", 0
basend .word 0

 jmp start

; c64remote.py --push finds this by its name and fills it in
 .byt "AIRMOUSE"
host .dsb HOSTMAX+1, 0
port .dsb PORTMAX+1, 0
pin .dsb PINMAX+1, 0

start
 cld
 lda #$80
 sta MODE
 lda #0
 sta $d020
 sta $d021
 lda port
 bne haveport
 ldx #4
defport
 lda port6400,x
 sta port,x
 dex
 bpl defport
haveport
 jsr title
 jsr detect
 bcs havenet
 lda #<m_nonet
 ldy #>m_nonet
 jsr print
 rts                    ; back to BASIC

havenet
 lda host
 beq ask
 lda pin
 beq ask
 jmp dial

; ---------------------------------------------------------------- settings
ask
 lda #<m_host
 ldy #>m_host
 jsr print
 lda #<host
 ldy #>host
 ldx #HOSTMAX
 jsr input
 lda host
 beq ask
 lda #<m_port
 ldy #>m_port
 jsr print
 lda #<port
 ldy #>port
 ldx #PORTMAX
 jsr input
askpin
 lda #<m_pin
 ldy #>m_pin
 jsr print
 lda #<pin
 ldy #>pin
 ldx #PINMAX
 jsr input
 lda pin
 beq askpin

; ---------------------------------------------------------------- connect
dial
 lda #<m_dial
 ldy #>m_dial
 jsr print
 lda #0
 sta dead
 sta rxlen
 sta rxpos
 sta txlen
 jsr connect
 bcs dialled
failed
 jsr hangup
 lda #<m_fail
 ldy #>m_fail
 jsr print
 jmp ask

dialled
 lda #<1200             ; 20 seconds for the server's greeting
 ldx #>1200
 jsr settimer
 lda #"("               ; "PRESS DEL (BACKSPACE)": no modem reply has a (
 jsr waitfor
 bcc failed
 lda #2
 jsr put
 ldx #0
sendpin
 lda pin,x
 beq pinsent
 stx tmpx
 jsr put
 ldx tmpx
 inx
 bne sendpin
pinsent
 lda #13
 jsr put
 jsr flush
 lda #<600
 ldx #>600
 jsr settimer
pinwait
 jsr get
 bcc pinnone
 cmp #6
 beq online
 cmp #$15
 bne pinwait
 jsr hangup
 lda #0
 sta pin
 lda #<m_badpin
 ldy #>m_badpin
 jsr print
 jmp askpin
pinnone
 lda dead
 bne failed
 jsr timeup
 bcc pinwait
 bcs failed

; ---------------------------------------------------------------- online
online
 jsr title
 lda #<m_help
 ldy #>m_help
 jsr print
 lda #0
 sta frame
 sta silent
 sta silent+1
 sta status
nokeys
 jsr scan               ; the RETURN still held down is not for the PC
 bcc nokeys
 ldx #7
seed
 lda new,x
 sta old,x
 dex
 bpl seed

loop
 lda JIFFY
waitj
 cmp JIFFY
 beq waitj
 lda #0
 sta NDX
 jsr scan
 bcc noscan             ; a joystick is in the way
 jsr unghost
 jsr changes
noscan
 inc frame
 lda frame
 and #31
 bne nobeat
 lda #1
 jsr put
nobeat
 jsr flush
 lda frame
 and #15                ; old Ultimate firmware blocks 40 ms in each read
 beq listen
 lda uci
 bne listened
listen
 jsr get
 bcc listened
 cmp #"q"
 beq bye
 cmp #$80
 bcc listen
 ldx #0
 stx silent
 stx silent+1
 cmp status
 beq listen
 sta status
 jsr showstat
 jmp listen
listened
 lda dead
 bne lost
 inc silent
 bne quiet
 inc silent+1
quiet
 lda silent+1
 cmp #2                 ; 512 frames without a word
 bcc loop
lost                    ; a goodbye may still be waiting to be read
 jsr get
 bcc nobye
 cmp #"q"
 beq bye
 bne lost
nobye
 lda #<m_lost
 ldy #>m_lost
 jmp ended
bye
 lda #<m_bye
 ldy #>m_bye
ended
 pha
 tya
 pha
 jsr hangup
 jsr title
 pla
 tay
 pla
 jsr print
 lda #<m_again
 ldy #>m_again
 jsr print
 lda #0
 sta NDX
again
 jsr GETIN
 cmp #3                 ; RUN/STOP
 beq tobasic
 cmp #13
 bne again
 jmp dial
tobasic
 rts

; ---------------------------------------------------------------- keyboard
; new,x = the keys held in column x, 1 = down. carry clear: not readable
scan
 sei
 lda #$ff
 sta $dc00
 lda $dc01
 and $dc00
 cmp #$ff
 bne joystick
 ldx #7
scancol
 lda colbit,x
 sta $dc00
settle
 lda $dc01
 sta tmp
 lda $dc01
 cmp tmp
 bne settle
 eor #$ff
 sta new,x
 dex
 bpl scancol
 lda #$7f
 sta $dc00
 cli
 sec
 rts
joystick
 lda #$7f
 sta $dc00
 cli
 clc
 rts

; Three keys on the corners of a rectangle in the matrix make the fourth look
; pressed too. CTRL and C= share a column, so holding both turns A into A and S.
; Keys in such a rectangle keep the state they had until it is clear again.
unghost
 ldx #7
 lda #0
clramb
 sta amb,x
 dex
 bpl clramb
 ldx #6
ghi
 stx tmpx
 ldy #7
ghj
 lda new,x
 and new,y
 sta tmp
 beq ghnext
 sec
 sbc #1
 and tmp
 beq ghnext             ; only one row in common
 lda amb,x
 ora tmp
 sta amb,x
 lda amb,y
 ora tmp
 sta amb,y
ghnext
 dey
 cpy tmpx
 bne ghj
 dex
 bpl ghi
 ldx #7
ghfix
 lda new,x
 eor old,x
 and amb,x
 eor new,x
 sta new,x
 dex
 bpl ghfix
 rts

; Send what changed: keys let go first, then CTRL, C= and SHIFT, then keys
; pressed. So keys that arrive in the same 1/60 second still combine.
changes
 ldx #7
chg1
 lda new,x
 eor #$ff
 and old,x
 and notmod,x
 ldy #$40
 jsr sendbits
 dex
 bpl chg1
 ldx #7
chg2
 lda new,x
 eor #$ff
 and old,x
 jsr butmods
 ldy #$40
 jsr sendbits
 lda old,x
 eor #$ff
 and new,x
 jsr butmods
 ldy #$80
 jsr sendbits
 dex
 bpl chg2
 ldx #7
chg3
 lda old,x
 eor #$ff
 and new,x
 and notmod,x
 ldy #$80
 jsr sendbits
 lda new,x
 sta old,x
 dex
 bpl chg3
 rts

butmods                 ; keep only the modifier keys of column x
 sta tmp
 lda notmod,x
 eor #$ff
 and tmp
 rts

; one byte for each bit set in A: Y + column X * 8 + bit number
sendbits
 sta bits
 stx tmpx
 sty tmp
 txa
 asl
 asl
 asl
 ora tmp
 sta code
sbnext
 lsr bits
 bcc sbskip
 lda code
 jsr put
sbskip
 inc code
 lda bits
 bne sbnext
 ldx tmpx
 rts

colbit .byt $fe,$fd,$fb,$f7,$ef,$df,$bf,$7f
notmod .byt $ff,$7f,$ff,$ff,$ff,$ff,$ef,$db

; ---------------------------------------------------------------- status line
showstat
 clc
 ldx #STATROW
 ldy #0
 jsr PLOT
 lda #<m_keyb
 ldy #>m_keyb
 lsr status             ; bit 0 to carry. put back below
 bcc ssmode
 lda #<m_mouse
 ldy #>m_mouse
ssmode
 rol status
 jsr print
 lda status
 lsr
 sta bits
 ldx #0
ssnext
 lda bits
 and #1
 beq ssoff
 lda #$9e               ; yellow
 bne sscol
ssoff
 lda #$97               ; dark grey
sscol
 jsr CHROUT
 lda modlo,x
 ldy modhi,x
 stx tmpx
 jsr print
 ldx tmpx
 lsr bits
 inx
 cpx #5
 bne ssnext
 lda #$05
 jmp CHROUT

modlo .byt <m_ctrl,<m_alt,<m_shift,<m_meta,<m_caps
modhi .byt >m_ctrl,>m_alt,>m_shift,>m_meta,>m_caps

; ---------------------------------------------------------------- text
title
 lda #<m_title
 ldy #>m_title
; print the ASCII text at A/Y. codes below 32 and above 127 go out unchanged
print
 sta ptr
 sty ptr+1
 ldy #0
prnext
 lda (ptr),y
 beq prdone
 jsr topet
 jsr CHROUT
 iny
 bne prnext
 inc ptr+1
 bne prnext
prdone
 rts

topet
 cmp #"A"
 bcc tpdone
 cmp #"Z"+1
 bcc tpflip
 cmp #"a"
 bcc tpdone
 cmp #"z"+1
 bcs tpdone
 and #$df
 rts
tpflip
 ora #$80
tpdone
 rts

; edit the text at A/Y, at most X characters. RETURN keeps it
input
 sta ptr2
 sty ptr2+1
 stx maxlen
 lda #0
 sta NDX
 ldy #0
inshow
 lda (ptr2),y
 beq inkey
 jsr topet
 jsr CHROUT
 iny
 bne inshow
inkey
 lda #$a4               ; cursor
 jsr CHROUT
 lda #$9d
 jsr CHROUT
inwait
 sty tmp
 jsr GETIN
 ldy tmp
 cmp #0
 beq inwait
 cmp #13
 beq indone
 cmp #20
 beq indel
 and #$7f               ; shifted letters count as plain ones
 cmp #33
 bcc inwait
 cmp #"Z"+1
 bcs inwait
 cpy maxlen
 beq inwait
 pha
 jsr CHROUT
 pla
 cmp #"A"
 bcc instore
 ora #$20               ; to ASCII lower case
instore
 sta (ptr2),y
 iny
 lda #0
 sta (ptr2),y
 jmp inkey
indel
 cpy #0
 beq inwait
 lda #32
 jsr CHROUT
 lda #$9d
 jsr CHROUT
 jsr CHROUT
 dey
 lda #0
 sta (ptr2),y
 jmp inkey
indone
 lda #32
 jsr CHROUT
 lda #13
 jmp CHROUT

; ---------------------------------------------------------------- time
settimer                ; A/X = low/high of a time in 1/60 seconds
 sta timer
 stx timer+1
 lda JIFFY
 sta tlast
 rts
timeup                  ; carry set when it has passed
 lda JIFFY
 cmp tlast
 beq tunot
 sta tlast
 lda timer
 bne tulow
 lda timer+1
 beq tuyes
 dec timer+1
tulow
 dec timer
tunot
 clc
 rts
tuyes
 sec
 rts

waitfor                 ; wait for the byte in A. carry clear: gave up
 sta want
wfnext
 jsr get
 bcc wfnone
 cmp want
 bne wfnext
 sec
 rts
wfnone
 lda dead
 bne wffail
 jsr timeup
 bcc wfnext
wffail
 clc
 rts

; ---------------------------------------------------------------- network
detect                  ; carry set: found something to talk through
 lda #1
 sta uci
 lda U_CMD
 and #$7f               ; bit 7 is an interrupt flag
 cmp #$49
 bne nouci
 lda #4                 ; drop what an earlier program left behind
 sta U_CTL
 lda #60
 ldx #0
 jsr settimer
dtabort
 lda U_CTL
 and #$34
 beq dtyes
 lda #2
 sta U_CTL
 jsr timeup
 bcc dtabort
nouci
 lda #0
 sta uci
 sta A_STAT             ; reset
 lda #$1f               ; 38400 baud, 8 bits, 1 stop bit
 sta A_CTL
 lda #$0b               ; DTR and RTS on, no interrupts
 sta A_CMD
 lda A_CTL
 cmp #$1f
 bne dtno
 lda A_CMD
 cmp #$0b
 bne dtno
dtyes
 sec
 rts
dtno
 clc
 rts

connect                 ; carry set: connected, or at least dialled
 lda uci
 beq dialmodem
 jsr parseport
 lda #7                 ; open tcp
 jsr ucmd
 lda portnum
 sta U_CMD
 lda portnum+1
 sta U_CMD
 ldx #$ff
cnhost
 inx
 lda host,x
 sta U_CMD
 bne cnhost
 jsr upush
 ldy #0
cndata
 bit U_CTL
 bpl cnstat
 lda U_DATA
 sta sock
 iny
 bne cndata
cnstat
 jsr ustatus
 cpy #1                 ; exactly the socket's number
 bne cnbad
 lda ustat
 cmp #"0"
 bne cnbad
 lda ustat+1
 cmp #"0"
 bne cnbad
 sec
 rts
cnbad
 clc
 rts

dialmodem
 lda #$0b
 sta A_CMD
 lda #60                ; time to notice DTR
 ldx #0
 jsr settimer
dmwait
 jsr timeup
 bcc dmwait
 lda A_DATA
 lda #<m_atdt
 ldy #>m_atdt
 jsr puts
 lda #<host
 ldy #>host
 jsr puts
 lda #":"
 jsr put
 lda #<port
 ldy #>port
 jsr puts
 lda #13
 jsr put
 jsr flush
 lda dead
 bne cnbad
 sec
 rts

puts
 sta ptr
 sty ptr+1
 ldy #0
ptnext
 lda (ptr),y
 beq ptdone
 jsr put
 iny
 bne ptnext
ptdone
 rts

hangup
 lda uci
 bne huclose
 lda #$0a               ; DTR off
 sta A_CMD
 rts
huclose
 lda sock
 bmi hudone             ; none open
 lda #9
 jsr ucmd
 lda sock
 sta U_CMD
 jsr upush
 jsr ustatus
 lda #$ff
 sta sock
hudone
 rts

put                     ; add A to what flush sends. keeps X and Y
 stx putx
 ldx txlen
 sta txbuf,x
 inc txlen
 ldx putx
 rts

flush
 lda txlen
 beq fldone
 lda uci
 beq flmodem
 lda #$11               ; write to the socket
 jsr ucmd
 lda sock
 sta U_CMD
 ldx #0
flnext
 lda txbuf,x
 sta U_CMD
 inx
 cpx txlen
 bne flnext
 jsr upush
 jsr ustatus
 lda ustat
 cmp #"0"
 beq flok
 inc dead
flok
 lda #0
 sta txlen
fldone
 rts
flmodem
 ldx #0
flbyte
 ldy #0
 sty tmp
flbusy
 lda A_STAT
 and #$10               ; room for a byte?
 bne flput
 iny
 bne flbusy
 inc tmp
 bne flbusy
 inc dead
 bne flok
flput
 lda txbuf,x
 sta A_DATA
 inx
 cpx txlen
 bne flbyte
 beq flok

get                     ; carry set: A is the next byte
 lda uci
 beq gtmodem
 ldx rxpos
 cpx rxlen
 bne gthave
 lda #$10               ; read from the socket, 64 bytes at most
 jsr ucmd
 lda sock
 sta U_CMD
 lda #64
 sta U_CMD
 lda #0
 sta U_CMD
 jsr upush
 ldx #0                 ; 2 bytes of length, then the data
gtdata
 bit U_CTL
 bpl gtend
 lda U_DATA
 sta rxbuf,x
 inx
 cpx #66
 bne gtdata
gtend
 stx rxlen
 jsr ustatus
 lda ustat
 cmp #"0"
 bne gtdead
 lda ustat+1
 cmp #"1"               ; closed by the other side
 beq gtdead
 ldx #2
 lda rxlen
 cmp #3
 bcs gthave
gtnone
 lda #0
 sta rxpos
 sta rxlen
 clc
 rts
gtdead
 inc dead
 bne gtnone
gthave
 lda rxbuf,x
 inx
 stx rxpos
 sec
 rts
gtmodem
 lda A_STAT
 and #8
 beq gtno
 lda A_DATA
 sec
 rts
gtno
 clc
 rts

; ---------------------------------------------------------------- UCI
ucmd                    ; start network command A
 pha
ucidle
 lda U_CTL
 and #$30
 bne ucidle
 lda #3
 sta U_CMD
 pla
 sta U_CMD
 rts
upush                   ; send it and wait for the answer
 lda #1
 sta U_CTL
upwait
 lda U_CTL
 and #$20
 beq upwait
 rts
ustatus                 ; first two characters of the status, and finish
 lda #0
 sta ustat
 sta ustat+1
 ldx #0
usnext
 bit U_CTL
 bvc usdone
 lda U_STAT
 cpx #2
 bcs usnext
 sta ustat,x
 inx
 bne usnext
usdone
 lda #2
 sta U_CTL
usack
 lda U_CTL
 and #2
 bne usack
 rts

parseport
 lda #0
 sta portnum
 sta portnum+1
 ldx #0
ppnext
 lda port,x
 beq ppdone
 sec
 sbc #"0"
 cmp #10
 bcs ppdone
 sta tmp
 lda portnum            ; times 10
 ldy portnum+1
 asl portnum
 rol portnum+1
 asl portnum
 rol portnum+1
 clc
 adc portnum
 sta portnum
 tya
 adc portnum+1
 sta portnum+1
 asl portnum
 rol portnum+1
 lda portnum
 clc
 adc tmp
 sta portnum
 bcc ppinc
 inc portnum+1
ppinc
 inx
 bne ppnext
ppdone
 rts

; ---------------------------------------------------------------- messages
port6400 .byt "6400", 0
m_atdt .byt "ATDT", 0
m_title .byt $93, 14, $9e, "AIRMOUSE", $97, "  the C64 as a PC keyboard", 13, 13, $05, 0
m_nonet .byt "No network found.", 13, 13
 .byt "On an Ultimate, turn on one of these", 13
 .byt "in its menu, then RUN again:", 13, 13
 .byt " C64 and Cartridge Settings:", 13
 .byt "   Command Interface = Enabled", 13
 .byt " Modem Settings:", 13
 .byt "   ACIA / SwiftLink at DE00", 13, 0
m_host .byt "PC address: ", 0
m_port .byt "Port: ", 0
m_pin .byt "PIN: ", 0
m_dial .byt 13, "Connecting...", 13, 0
m_fail .byt 13, "No answer. Is c64remote.py running,", 13
 .byt "and does the PC's firewall allow it?", 13, 13, 0
m_badpin .byt 13, "Wrong PIN, or locked for a minute.", 13, 13, 0
m_lost .byt "The connection was lost.", 13, 13, 0
m_bye .byt "Disconnected.", 13, 13, 0
m_again .byt "RETURN connects again, RUN/STOP quits.", 13, 0
m_mouse .byt $9e, 18, " MOUSE    ", $92, " ", 0
m_keyb .byt $9a, 18, " KEYBOARD ", $92, " ", 0
m_ctrl .byt "Ctrl ", 0
m_alt .byt "Alt ", 0
m_shift .byt "Shift ", 0
m_meta .byt "Meta ", 0
m_caps .byt "Caps", 0
m_help .byt "Hold keys as on any keyboard:", 13, 13, 13, 13, 13
 .byt $9e, "CTRL", $05, " Ctrl     ", $9e, "C=", $05, " Meta (Windows/Cmd)", 13
 .byt $9e, "CTRL + C=", $05, " Alt (then one may go)", 13
 .byt $9e, "SHIFT LOCK", $05, " Caps Lock, after a second", 13, 13
 .byt $9e, 95, 95, $05, " mouse/keyboard   ", $9e, 95, "Q", $05, " disconnect", 13
 .byt $9e, 95, "T", $05, " Tab  ", $9e, 95, "E", $05, " Esc  ", $9e, 95, "1-0+*", $05, " F1-F12", 13
 .byt $9e, 95, "C A S G", $05, " lock Ctrl Alt Shift Meta", 13
 .byt $9e, 95, "up/down", $05, " page  ", $9e, 95, "DEL", $05, " delete right", 13
 .byt $9e, 95, "( ", 95, ")", $05, " braces  ", $9e, 95, "!", $05, " bar  ", $9e, 95, "'", $05, " backtick", 13
 .byt $9e, 95, "-", $05, " underscore  ", $9e, 95, "^", $05, " tilde", 13, 13
 .byt $9e, "MOUSE: WASD QEZC cursor", $05, " move", 13
 .byt $9e, "SPACE", $05, " left  ", $9e, "R", $05, " right  ", $9e, "M", $05, " middle", 13
 .byt $9e, "F", $05, " double  ", $9e, "H", $05, " drag  ", $9e, "U N", $05, " scroll", 13
 .byt $9e, "1-9", $05, " speed", 0

; ---------------------------------------------------------------- variables
sock .byt $ff
uci .byt 0
dead .byt 0
frame .byt 0
status .byt 0
silent .word 0
timer .word 0
tlast .byt 0
want .byt 0
tmp .byt 0
tmpx .byt 0
putx .byt 0
bits .byt 0
code .byt 0
maxlen .byt 0
portnum .word 0
ustat .byt 0, 0
txlen .byt 0
rxlen .byt 0
rxpos .byt 0
new .dsb 8, 0
old .dsb 8, 0
amb .dsb 8, 0
rxbuf .dsb 66, 0
txbuf .dsb 256, 0
