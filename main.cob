       IDENTIFICATION DIVISION.
       PROGRAM-ID. AssemBOL.
       AUTHOR. Ethan Bilbrey.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT InputFile ASSIGN TO InputFileName
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS InputFileStatus.
           SELECT OutputFile ASSIGN TO OutputFileName
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS OutputFileStatus.
       DATA DIVISION.
       FILE SECTION.
       FD  InputFile.
       01  InputLine            PIC X(256).
       FD  OutputFile.
       01  OutputBytes          PIC XX.
       WORKING-STORAGE SECTION.
      * --- Input File ----
       01  InputFileName        PIC X(100).
       01  InputFileStatus      PIC XX.
      * --- Output File ----
       01  OutputFileName       PIC X(100) VALUE "a.out".
       01  OutputFileStatus     PIC XX.
      * --- Tokenizer
       01  EofFlag              PIC X(1) VALUE 'N'.
           88  Eof                       VALUE 'Y'.
       01  LinePointer          PIC 9(4).
       01  LineLength           PIC 9(3).
       01  TokenCount           PIC 9.
       01  CurrentToken         PIC X(9).
       01  ConvertedToken       PIC X(2).
       01  Operation.
           05  OpCode           PIC X(3).
           05  Operand1         PIC X(9).
           05  Operand2         PIC X(9).

       PROCEDURE DIVISION.
       Begin.
           ACCEPT InputFileName FROM COMMAND-LINE.
           OPEN INPUT InputFile
           OPEN OUTPUT OutputFile
           PERFORM UNTIL Eof
               READ InputFile
                   AT END
                       SET Eof TO TRUE
                   NOT AT END
                       MOVE SPACES TO OpCode, Operand1, Operand2
                       PERFORM TokenizeLine
                       DISPLAY OpCode " " Operand1 " " Operand2
               END-READ
           END-PERFORM
           CLOSE InputFile
           CLOSE OutputFile
           STOP RUN.

       TokenizeLine.
           MOVE 1 TO LinePointer
           MOVE 0 TO TokenCount
           MOVE FUNCTION LENGTH(FUNCTION TRIM(InputLine TRAILING)) 
             TO LineLength

           PERFORM UNTIL LinePointer > LineLength
               MOVE SPACES TO CurrentToken
               UNSTRING InputLine
                   DELIMITED BY ALL SPACES
                   INTO CurrentToken
                   WITH POINTER LinePointer
               END-UNSTRING

               IF CurrentToken = SPACES
                   DISPLAY "UKNOWN TOKEN"
                   STOP RUN
               End-IF
               ADD 1 TO TokenCount
               EVALUATE TokenCount
                   WHEN 1
                       MOVE CurrentToken TO OpCode
                   WHEN 2
                       MOVE CurrentToken TO Operand1
                   WHEN 3
                       MOVE CurrentToken TO Operand2
                   WHEN OTHER
                       STOP RUN
               END-EVALUATE
           END-PERFORM.
