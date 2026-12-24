; ===========================================================================
; Shared definitions for the machine code demos and games
; Memory map (all RAM, I/O at $D000 - $01 = $35, the Kernal and BASIC are off)
;   $0801 BASIC stub    $0810.. code and data
;   VIC bank 1 ($4000-$7FFF) -
;     $4000 screen A   $4400 screen B   $4800 character set (2K)
;     $5000 sprite blocks (pointer 64..127)   $6000 bitmap (8K)
; ===========================================================================
SCRA     = $4000
SCRB     = $4400
CHARS    = $4800
SPRDATA  = $5000
BITMAP   = $6000
COLRAM   = $d800

VIC      = $d000
SPRX     = $d000          ; x,y pairs
SPRXMSB  = $d010
VCTL1    = $d011
RASTER   = $d012
SPREN    = $d015
VCTL2    = $d016
SPRYEX   = $d017
VMEM     = $d018
VIRQ     = $d019
VIRQEN   = $d01a
SPRPRI   = $d01b
SPRMC    = $d01c
SPRXEX   = $d01d
BORDER   = $d020
BGCOL    = $d021
BG1      = $d022
BG2      = $d023
BG3      = $d024
SPRMC0   = $d025
SPRMC1   = $d026
SPRCOL   = $d027
SIDBASE  = $d400
CIA1PA   = $dc00
CIA1PB   = $dc01
CIA2PA   = $dd00

; zero page - core uses $02-$1f, music $10-$1f, effects use $20 and up
frame    = $02
irq_i    = $03
scrx     = $04            ; scroller fine position
scrflag  = $05
msgp     = $06            ; 2 bytes
tmp0     = $08
tmp1     = $09
tmp2     = $0a
tmp3     = $0b
tmp4     = $0c
tmp5     = $0d
rnd      = $0e            ; 2 bytes
zp0      = $10            ; music scratch
zp1      = $11
zp2      = $12
zp3      = $13

; ---- macros --------------------------------------------------------------
#define WAITLINE(l) lda #l:cmp RASTER:bne *-3
#define SETW(a,v) lda #<(v):sta a:lda #>(v):sta a+1
#define INCW(a) inc a:bne *+4:inc a+1
