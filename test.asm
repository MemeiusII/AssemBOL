; -- load A immediate --
LDA #$02
; -- load A zero page --
LDA $01
; -- load A indexed by X --
LDA $0400 X
; -- load A zero page indexed by X --
LDA $04 X
; -- store A --
STA  $D020
; -- return from subroutine --
RTS
