      * TODO: If Operand1 is 4 numbers long, we need to split it
      * into 2 and 2 and place the first half in Operand1 and the 
      * second half in Operand2.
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
      * Converted tokenized line to hex
       01  HexOperation.
           05  Bytes1           PIC XX.
           05  Bytes2           PIC XX.
           05  Bytes3           PIC XX.
       WORKING-STORAGE SECTION.
      * --- Input File ----
       01  InputFileName        PIC X(100).
       01  InputFileStatus      PIC XX.
      * --- Output File ---
       01  OutputFileName       PIC X(100) VALUE "a.prg".
       01  OutputFileStatus     PIC XX.
      * --- Tokenizer ---
       01  EofFlag              PIC X(1) VALUE 'N'.
           88  Eof                       VALUE 'Y'.
       01  IsImmediate          PIC 9 VALUE ZERO.
       01  IsZeroPage           PIC 9 VALUE ZERO.
       01  IsComment            PIC 9 VALUE ZERO.
       01  LinePointer          PIC 9(4).
       01  LineLength           PIC 9(3).
       01  LineNumber           PIC 9(10).
       01  TokenCount           PIC 9.
       01  CurrentToken         PIC X(9).
       01  ConvertedToken       PIC X(2).
      * Tokenized line
       01  Operation.
           05  OpCode           PIC X(3).
           05  Operand1         PIC X(9).
           05  Operand2         PIC X(9).
       01  OperandPrefix        PIC X VALUE SPACE.

       PROCEDURE DIVISION.
       Begin.
           ACCEPT InputFileName FROM COMMAND-LINE.
           OPEN INPUT InputFile
           OPEN OUTPUT OutputFile.
           MOVE 1 TO LineNumber.
           
           PERFORM WriteHeader.

           PERFORM UNTIL Eof
               READ InputFile
                   AT END
                       SET Eof TO TRUE
                   NOT AT END
                       MOVE SPACES TO OpCode, Operand1, Operand2
                       PERFORM TokenizeLine
                       IF IsComment NOT = 1
                           DISPLAY OpCode " " Operand1 " " Operand2
                           PERFORM ConvertOpToHex
                           WRITE HexOperation
                           MOVE ZEROS to HexOperation
                       ELSE
                           MOVE ZERO TO IsComment
                       END-IF
                       ADD 1 To LineNumber
               END-READ
           END-PERFORM
           CLOSE InputFile
           CLOSE OutputFile
           STOP RUN.
      * Write first two bytes for where program should be loaded
      * By default here we load it to address $C000
       WriteHeader.
           MOVE "00" TO Bytes1
           MOVE "C0" TO Bytes2
           MOVE SPACES TO Bytes3
           WRITE HexOperation.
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
                   DISPLAY "LINE " LineNumber ": Empty token"
                   STOP RUN
               End-IF
      *        ; is the marker for a comment
               IF CurrentToken(1:1) = ";"
                   MOVE 1 TO IsComment
                   EXIT PERFORM
               ELSE
                   ADD 1 TO TokenCount
                   EVALUATE TokenCount
                       WHEN 1
                           MOVE CurrentToken TO OpCode
                       WHEN 2
                           MOVE CurrentToken TO Operand1
                       WHEN 3
                           MOVE CurrentToken TO Operand2
                       WHEN OTHER
                           DISPLAY "LINE " LineNumber ": Too many args"
                           STOP RUN
                   END-EVALUATE
               END-IF
           END-PERFORM.
       ConvertOpToHex.
           MOVE SPACES TO Bytes1, Bytes2, Bytes3.
      *    Evaluate Operand 1:
           IF Operand1 NOT = SPACES
               MOVE Operand1(1:1) TO OperandPrefix
      *        Remove '#$' with substring
               MOVE Operand1(3:) TO Operand1
               MOVE FUNCTION LENGTH(FUNCTION TRIM(Operand1 TRAILING))
                 TO LineLength
               EVALUATE OperandPrefix
                   WHEN "#"
                       MOVE 1 TO IsImmediate
               END-EVALUATE
               EVALUATE LineLength
                   WHEN 4
      *                Split number into two groups of bytes
      *                and arrange in little-endian form.
                       MOVE Operand1(1:2) TO Bytes3
                       MOVE Operand1(3:2) TO Bytes2
                   WHEN 2 
      *                TODO: Zero page logic
                       MOVE Operand1 TO Bytes2
                   WHEN OTHER
                       MOVE Operand1 TO Bytes2
               END-EVALUATE
               MOVE SPACE TO OperandPrefix
           END-IF
      *    Evaluate Operand 2:
      *    If there's a second operand, then swap positions of
      *    Bytes2 and Bytes3 for Little-Endian representation.
           IF Operand2 NOT = SPACES
               MOVE Operand2(1:1) TO OperandPrefix
               MOVE Bytes2 TO Bytes3
               EVALUATE OperandPrefix
                   WHEN "#"
                       MOVE 1 TO IsImmediate
      *                Remove '#' with substring
                       MOVE Operand2(2:) TO Bytes2
               END-EVALUATE
               MOVE SPACE TO OperandPrefix
           END-IF
      *    Evaluate OpCode
           EVALUATE OpCode
               WHEN "LDA"
                   MOVE "A9" TO Bytes1
               WHEN "STA"
                   MOVE "8D" TO Bytes1
               WHEN "RTS"
                   MOVE "60" TO Bytes1
               WHEN OTHER
                   DISPLAY "LINE " LineNumber ": Unkown OpCode"
                   STOP RUN
           END-EVALUATE
           MOVE 0 TO IsImmediate.
