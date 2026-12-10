; -- load A immediate --
LDA #$FF
; -- load A zero page --
LDA $FF
; -- load A indexed by X --
LDA $FFEE X
; -- load A zero page indexed by X --
LDA $FF X
; -- store A --
STA  $FFEE
; -- return from subroutine --
RTS
; -- jump sub routine absolute --
JSR $FFEE
