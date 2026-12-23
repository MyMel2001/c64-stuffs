; ===========================================================================
; wall kinds: style*6 (which char set family) and colour RAM value (8 + colour)
; kinds 1..15 are plain walls, 16.. are doors
; ===========================================================================
kstyle6
 .byt 0, 0, 6, 0, 0, 6, 0, 6, 0, 6, 0, 0, 6, 0, 6, 6
 .byt 6, 6, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
kcol
 .byt 9, 9, 9, 13, 10, 10, 14, 14, 12, 12, 11, 15, 13, 9, 11, 10
 .byt 11, 10, 14, 15, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9
; offset of the bottom edge char for k floor lines (k = 0 is the full wall char)
btab
 .byt 0, 8, 9, 10, 11, 12, 13, 14
