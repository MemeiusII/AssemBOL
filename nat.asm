; --------------------------------
; C64 HEART MESSAGE
; Screen memory: $0400
; Heart character: $53
; Clear screen: CHROUT ($FFD2)
; --------------------------------

; Clear screen
LDA #$93
JSR $FFD2

; -------------------------
; TOP TEXT
; I REALLY LIKE YOU,
; -------------------------

LDA #$09
STA $0484

LDA #$20
STA $0485

LDA #$12
STA $0486
LDA #$05
STA $0487
LDA #$01
STA $0488
LDA #$0C
STA $0489
STA $048A
LDA #$19
STA $048B

LDA #$20
STA $048C

LDA #$0C
STA $048D
LDA #$09
STA $048E
LDA #$0B
STA $048F
LDA #$05
STA $0490

LDA #$20
STA $0491

LDA #$19
STA $0492
LDA #$0F
STA $0493
LDA #$15
STA $0494
LDA #$2C
STA $0495

; -------------------------
; HEART - ROW 8
; -------------------------

LDA #$53
STA $0526
STA $0527
STA $0528
STA $0529
STA $052E
STA $052F
STA $0530
STA $0531

; -------------------------
; HEART - ROW 9
; -------------------------

LDA #$53
STA $054D
STA $054E
STA $054F
STA $0550
STA $0551
STA $0552
STA $0555
STA $0556
STA $0557
STA $0558
STA $0559
STA $055A

; -------------------------
; HEART - ROW 10
; -------------------------

LDA #$53
STA $0574
STA $0575
STA $0576
STA $0577
STA $0578
STA $0579
STA $057A
STA $057B
STA $057C
STA $057D
STA $057E
STA $057F
STA $0580
STA $0581
STA $0582
STA $0583

; -------------------------
; HEART - ROW 11
; -------------------------

LDA #$53
STA $059C
STA $059D
STA $059E
STA $059F
STA $05A0
STA $05A1
STA $05A2
STA $05A3
STA $05A4
STA $05A5
STA $05A6
STA $05A7
STA $05A8
STA $05A9
STA $05AA
STA $05AB

; -------------------------
; HEART - ROW 12
; -------------------------

LDA #$53
STA $05C5
STA $05C6
STA $05C7
STA $05C8
STA $05C9
STA $05CA
STA $05CB
STA $05CC
STA $05CD
STA $05CE
STA $05CF
STA $05D0
STA $05D1
STA $05D2

; -------------------------
; E + N - ROW 12
; -------------------------

; E
LDA #$05
STA $05CB

; Plus sign
LDA #$2B
STA $05CC

; N
LDA #$0E
STA $05CD

; -------------------------
; HEART - ROW 13
; -------------------------

LDA #$53
STA $05EE
STA $05EF
STA $05F0
STA $05F1
STA $05F2
STA $05F3
STA $05F4
STA $05F5
STA $05F6
STA $05F7
STA $05F8
STA $05F9

; -------------------------
; HEART - ROW 14
; -------------------------

LDA #$53
STA $0617
STA $0618
STA $0619
STA $061A
STA $061B
STA $061C
STA $061D
STA $061E
STA $061F
STA $0620

; -------------------------
; HEART - ROW 15
; -------------------------

LDA #$53
STA $0640
STA $0641
STA $0642
STA $0643
STA $0644
STA $0645
STA $0646
STA $0647

; -------------------------
; HEART - ROW 16
; -------------------------

LDA #$53
STA $0669
STA $066A
STA $066B
STA $066C
STA $066D
STA $066E

; -------------------------
; HEART - ROW 17
; -------------------------

LDA #$53
STA $0692
STA $0693
STA $0694
STA $0695

; -------------------------
; HEART - ROW 18
; -------------------------

LDA #$53
STA $06BB
STA $06BC

; -------------------------
; BOTTOM TEXT
; OR WHATEVER...
; -------------------------

LDA #$0F
STA $0705

LDA #$12
STA $0706

LDA #$20
STA $0707

LDA #$17
STA $0708

LDA #$08
STA $0709

LDA #$01
STA $070A

LDA #$14
STA $070B

LDA #$05
STA $070C

LDA #$16
STA $070D

LDA #$05
STA $070E

LDA #$12
STA $070F

LDA #$2E
STA $0710
STA $0711
STA $0712

RTS
