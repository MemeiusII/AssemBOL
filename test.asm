
; =========================================
; AssemBOL Test Suite
; Tests all currently implemented opcodes
; =========================================

.orig 00 C0

; --- LDA ---
LDA #$10
LDA #$FF
LDA $10
LDA $FF
LDA $1000
LDA $FFFF
LDA $10 X
LDA $FF X
LDA $1000 X
LDA $FFFF X
LDA $10 Y
LDA $FF Y
LDA $1000 Y
LDA $FFFF Y
LDA 'A'
LDA 'B' X
LDA 'A' Y

; --- LDX ---
LDX #$10
LDX #$FF
LDX $10
LDX $FF
LDX $1000
LDX $FFFF
LDX $10 Y
LDX $FF Y
LDX $1000 Y
LDX $FFFF Y
LDX 'A'
LDX 'B' Y


; --- LDY ---
LDY #$10
LDY #$FF
LDY $10
LDY $FF
LDY $1000
LDY $FFFF
LDY $10 X
LDY $FF X
LDY $1000 X
LDY $FFFF X
LDY 'A'
LDY 'B' X

; --- STA ---
STA $1000

; --- JSR ---
JSR $1000

; --- RTS ---
RTS

