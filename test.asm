
; =========================================
; AssemBOL Test Suite
; Tests all currently implemented opcodes
; =========================================

.orig $C000

; --- LDA ---
LDA #$10
LDA #$FF
LDA $10
LDA $FF
LDA $FF AA
LDA $1000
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
LDX $FF AA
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
LDY $FF AA
LDY $10 X
LDY $FF X
LDY $1000 X
LDY $FFFF X
LDY 'A'
LDY 'B' X

; --- STA ---
STA $1000
STA $10 00

; --- JSR ---
JSR $1000

; --- RTS ---
RTS

