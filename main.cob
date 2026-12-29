       IDENTIFICATION DIVISION.
       PROGRAM-ID. AssemBOL.
       AUTHOR. Ethan Bilbrey.
      *********************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT InputFile ASSIGN TO InputFileName
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS InputFileStatus.
           SELECT OutputFile ASSIGN TO OutputFileName
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS OutputFileStatus.
      *********************************************************************
       DATA DIVISION.
       FILE SECTION.
       FD  InputFile.
       01  InputLine            PIC X(256).

       FD  OutputFile.
       01  OutputByte           PIC X.
       WORKING-STORAGE SECTION.
      * --- Input File ----
       01  InputFileName        PIC X(100).
       01  InputFileStatus      PIC XX.
      * --- Output File ---
       01  OutputFileName       PIC X(100)  VALUE "a.prg".
       01  OutputFileStatus     PIC XX.
       01  IsHeaderWritten      PIC 9       VALUE ZERO.
      * --- System Variables ---
       01  TimeProfile.
           05  StartTime.
           10  StartTime_HH     PIC 99      VALUE ZEROS.
           10  StartTime_MM     PIC 99      VALUE ZEROS.
           10  StartTime_SS     PIC 99      VALUE ZEROS.
           10  StartTime_ds     PIC 99      VALUE ZEROS.
           05  StartTime_Total  PIC 9(8)    VALUE ZEROS.
           05  FinishTime.
           10  FinishTime_HH    PIC 99      VALUE ZEROS.
           10  FinishTime_MM    PIC 99      VALUE ZEROS.
           10  FinishTime_SS    PIC 99      VALUE ZEROS.
           10  FinishTime_ds    PIC 99      VALUE ZEROS.
           05  FinishTime_Total PIC 9(8)    VALUE ZEROS.
           05  ResultTime.
           10  ResultTime_HH    PIC 99      VALUE ZEROS.
           10  ResultTime_MM    PIC 99      VALUE ZEROS.
           10  ResultTime_SS    PIC 99      VALUE ZEROS.
           10  ResultTime_ds    PIC 99      VALUE ZEROS.
           10  ResultTime_Diff  PIC 9(8)    VALUE ZEROS.
           10  ResultTime_Whole PIC 9(6)    VALUE ZEROS.
      * --- Tokenizer ---
       01  EofFlag              PIC X(1)    VALUE 'N'.
           88  Eof                          VALUE 'Y'.
      *    Immediate conditionals for Operands 1&2
       01  IsImmediate1         PIC 9  VALUE ZERO.
       01  IsImmediate2         PIC 9  VALUE ZERO.
       01  IsLiteral            PIC 9  VALUE ZERO.
       01  IsZeroPage           PIC 9  VALUE ZERO.
       01  IsComment            PIC 9  VALUE ZERO.
       01  IsDirective          PIC 9  VALUE ZERO.
       01  IsLabel              PIC 9  VALUE ZERO.
       01  IsIndexed.
           05  IsIndexedBy_X    PIC 9  VALUE ZERO.
           05  IsIndexedBy_Y    PIC 9  VALUE ZERO.
       01  IndexRegister        PIC A  VALUE SPACE.
       01  LiteralValue         PIC 99 VALUE ZEROS COMP-5.
       01  CurrentLabel         PIC X(9).

       01  WriteFlags.
           05  WriteByte2       PIC 9 VALUE ZERO.
           05  WriteByte3       PIC 9 VALUE ZERO.

       01  LinePointer          PIC 9(4).
       01  LineLength           PIC 9(3).
       01  LineNumber           PIC 9(10) VALUE ZERO COMP-5.

      * Numeric byte values (for calculation)
       01  OriginHighValue      PIC 9(3) COMP-5.
       01  OriginLowValue       PIC 9(3) COMP-5.
       01  OriginAddress        PIC 9(9) COMP-5.

       01  TokenCount           PIC 9.
       01  CurrentToken.
           05  TokenPrefix1     PIC X.
           05  TokenPrefix2     PIC X.
           05  TokenBody        PIC X(9).
      * Tokenized input line
       01  Operation.
           05  OpCode           PIC X(9).
           05  Operand1.
           10  Operand1_Prefix  PIC X(1).
           10  Operand1_Body    PIC X(9).
           05  Operand2.
           10  Operand2_Prefix  PIC X(1).
           10  Operand2_Body    PIC X(9).
      * Hexadecimal representation of Operation
       01  HexBytes.
           05  HexBytes1        PIC XX.
           05  HexBytes2        PIC XX.
           05  HexBytes3        PIC XX.
      * Binary representation of Operation
       01  BinBytes.
           05  BinBytes1        PIC X.
           05  BinBytes2        PIC X.
           05  BinBytes3        PIC X.
       01  BytesWritten         PIC 9(38) VALUE 0.
      *********************************************************************
       PROCEDURE DIVISION.
       Begin.
           ACCEPT StartTime     FROM TIME
           ACCEPT InputFileName FROM COMMAND-LINE.
           OPEN INPUT InputFile
           OPEN OUTPUT OutputFile.
           MOVE 1 TO LineNumber.
           
           PERFORM UNTIL Eof
               READ InputFile
                   AT END
                       SET Eof TO TRUE
                       IF IsHeaderWritten NOT = 1
                           DISPLAY "Try adding '.orig C0 00' at the top 
      -    "of your file."
                       END-IF
                   NOT AT END
                       PERFORM TokenizeLine

                       IF IsComment      NOT = 1 
                        AND IsDirective  NOT = 1
                        AND IsLabel      NOT = 1
                        AND InputLine    NOT = SPACES
                           PERFORM EvaluateOperand1 THRU WriteBytes
                           ADD 1 TO LineNumber
                       ELSE IF IsDirective = 1
                           PERFORM HandleDirective
                       ELSE IF IsLabel = 1
                           MOVE OpCode TO CurrentLabel
                           DISPLAY CurrentLabel
                       ELSE
                           MOVE ZERO TO IsComment
                       END-IF
               END-READ
           END-PERFORM

           DISPLAY "Bytes written: " BytesWritten

           CLOSE InputFile
           CLOSE OutputFile
           ACCEPT FinishTime   FROM TIME

           COMPUTE StartTime_Total = (StartTime_HH * 360000)
                                   + (StartTime_MM * 6000)
                                   + (StartTime_SS * 100)
                                   +  StartTime_ds
           COMPUTE FinishTime_Total= (FinishTime_HH * 360000)
                                   + (FinishTime_MM * 6000)
                                   + (FinishTime_SS * 100)
                                   +  FinishTime_ds
      *    Handle midnight rollover
           IF FinishTime_Total < StartTime_Total
               ADD 8640000 TO FinishTime_Total
           END-IF
      *    Get total run time
           SUBTRACT StartTime_Total FROM FinishTime_Total
               GIVING ResultTime_Diff
      *    Unpack time
           DIVIDE ResultTime_Diff BY 100 GIVING ResultTime_Whole
                                      REMAINDER ResultTime_ds
           DIVIDE ResultTime_Whole BY 3600 GIVING ResultTime_HH
                                        REMAINDER ResultTime_Whole
           DIVIDE ResultTime_Whole BY 60   GIVING ResultTime_MM
                                        REMAINDER ResultTime_SS

           DISPLAY "AssemBOL'd in "
                   ResultTime_HH "H "
                   ResultTime_MM "m "
                   ResultTime_SS "s "
                   ResultTime_ds "ds"

           STOP RUN.
      *====================================================================
      * WriteHeader                                                       
      * Desc: Write first two bytes for where program should be loaded.
      *       By default here we load it to address $C000.
      * Side-effects: None
      *====================================================================
       WriteHeader.
           IF IsHeaderWritten NOT = 1
               MOVE 1 TO IsHeaderWritten

               PERFORM EvaluateOperand1 
               PERFORM EvaluateOperand2
      *        OpCode doesn't get populated during eval, so shift over
      *        operands to be written properly.
      *        TODO: Maybe update write bytes to include a write
      *        byte flag for the first position HexBytes1 to avoid this
      *        shift
               MOVE HexBytes2 TO HexBytes1
               MOVE HexBytes3 TO HexBytes2
               MOVE SPACES    TO HexBytes3
               MOVE 10        TO WriteFlags

               PERFORM ConvertHexToBin

      * Calculate and populate origin address
               COMPUTE OriginHighValue =
                   FUNCTION ORD(BinBytes2) - 1
               COMPUTE OriginLowValue =
                   FUNCTION ORD(BinBytes1) - 1
               COMPUTE OriginAddress = 
                   (OriginHighValue * 256) + OriginLowValue
               PERFORM WriteBytes
           ELSE
               DISPLAY "LINE: " LineNumber "origin already defined"
               STOP RUN
           END-IF.
           
      *    TODO
      *====================================================================
      * HandleDirective                                                       
      * Desc: 
      * Side-effects: 
      *              
      *====================================================================
       HandleDirective.
           EVALUATE OpCode
               WHEN ".orig"
                   PERFORM WriteHeader
               WHEN OTHER
                   DISPLAY "Directive not implemented: " OpCode
           END-EVALUATE
           MOVE ZERO TO IsDirective.
      *====================================================================
      * TokenizeLine                                                       
      * Desc: Parses Single line of text from input file.
      *       Sets Operation from parsed tokens.
      * Side-effects: OpCode, Operand1, Operand2,
      *               IsComment
      *====================================================================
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

      *        ; is the marker for a comment
               IF TokenPrefix1 = ";"
                   MOVE 1 TO IsComment
                   EXIT PERFORM
               ELSE IF CurrentToken = SPACE 
                   EXIT PERFORM
               ELSE
                   ADD 1 TO TokenCount
                   EVALUATE TokenCount
                       WHEN 1
                           MOVE CurrentToken TO OpCode
                           MOVE ZEROS TO WriteFlags
                           IF TokenPrefix1 = "."
                               MOVE 1 TO IsDirective
                           ELSE IF TokenPrefix1 = "@"
                               MOVE 1 TO IsLabel
                           END-IF
                       WHEN 2
                           MOVE CurrentToken TO Operand1
                           MOVE 10 TO WriteFlags
                       WHEN 3
                           MOVE CurrentToken TO Operand2
                       WHEN OTHER
                           DISPLAY "LINE " LineNumber ": Too many args"
                           STOP RUN
                   END-EVALUATE
               END-IF
           END-PERFORM.

       EvaluateOperand1.
           IF Operand1 NOT = SPACES
               MOVE 
                 FUNCTION LENGTH(FUNCTION TRIM(Operand1_Body TRAILING))
                 TO LineLength
               EVALUATE Operand1_Prefix
                   WHEN "#"
                       MOVE 1 TO IsImmediate1
                       MOVE Operand1(2:) TO Operand1
                       SUBTRACT 1 FROM LineLength
                    WHEN "'"
                       MOVE 1 TO IsLiteral
                       IF Operand1(3:1) NOT = "'"
                           DISPLAY "LINE: " LineNumber ": Literal not cl
      -                    "osed"
                           STOP RUN
                       ELSE IF Operand1(2:1) IS NOT ALPHABETIC
                           DISPLAY "LINE: " LineNumber ": Literal must b
      -                    "e alphabetic."
                           STOP RUN
                       END-IF
               END-EVALUATE
               IF IsLiteral NOT = 1 AND Operand1_Prefix NOT = "$" 
                   DISPLAY "LINE: " LineNumber " Missing $"
                   STOP RUN
               END-IF
               EVALUATE LineLength
                   WHEN 2 
                       IF IsImmediate1 NOT = 1 AND IsLiteral NOT = 1
                           IF Operand2 NOT = SPACES
                               MOVE 1 TO IsZeroPage
                           END-IF
                           MOVE Operand1_Body TO HexBytes2
                           MOVE 10 TO WriteFlags
                       ELSE IF IsLiteral = 1
      *                    Convert char to decimal, then finally to hex
      *                    Thank you GnuCOBOL for this voodoo
                           COMPUTE LiteralValue =
                               FUNCTION ORD(Operand1_Body(1:1))
                               - FUNCTION ORD("A") + 1
                           MOVE FUNCTION HEX-OF(LiteralValue)
                               TO HexBytes2
                       ELSE
                           MOVE Operand1_Body TO HexBytes2
                       END-IF
                   WHEN 4
      *                Split number into two groups of bytes
      *                and arrange in little-endian form.
                       MOVE Operand1_Body(1:2) TO HexBytes3
                       MOVE Operand1_Body(3:2) TO HexBytes2
                       MOVE 1 TO WriteByte3
                   WHEN OTHER
                       MOVE Operand1_Body TO HexBytes2
               END-EVALUATE
           END-IF.

       EvaluateOperand2.
           IF Operand2 NOT = SPACES
               EVALUATE TRUE
      *            Immediate mode case
                   WHEN Operand2_Prefix = "#"
                       MOVE 1 TO IsImmediate2
                       MOVE Operand2(2:) TO Operand2
                       MOVE 1 TO WriteByte3
      *            Indexed mode case
                   WHEN OTHER
                       IF Operand2_Prefix = "X"
                       OR Operand2_Prefix = "Y"
                           MOVE Operand2 TO IndexRegister
                       ELSE
      *                    Address is absolute so arrange in
      *                    bytes little-endian
                       MOVE Operand2 TO HexBytes2
                       MOVE Operand1_Body TO HexBytes3
                       MOVE 1 TO WriteByte3
                       END-IF
               END-EVALUATE
           END-IF.

       EvaluateIndex.
           IF IndexRegister NOT = SPACE
               EVALUATE IndexRegister
                   WHEN "X"
                       MOVE 1 TO IsIndexedBy_X
                   WHEN "Y"
                       MOVE 1 TO IsIndexedBy_Y
                   WHEN OTHER
                       DISPLAY "LINE " LineNumber 
                               ": Unknown index: " IndexRegister
                       STOP RUN
               END-EVALUATE
           END-IF.
      *====================================================================
      * EvaluateOpCode
      * Desc: Reads the OpCode in Operation and uses the flags IsImmedi-
      *		  ate and IsZeroPage to determine what hexadecimal value
      *		  should be used to represent the OpCode.
      * Side-effects: HexBytes1
      *====================================================================
       EvaluateOpCode.
           EVALUATE OpCode
               WHEN "LDA"
                   IF IsIndexedBy_X = 1
                       IF IsZeroPage = 1
                           MOVE "B5" TO HexBytes1
                       ELSE
                           MOVE "BD" TO HexBytes1
                       END-IF
                   ELSE IF IsIndexedBy_Y = 1
                       IF IsZeroPage = 1
                           MOVE "B4" TO HexBytes1
                       ELSE
                           MOVE "BC" TO HexBytes1
                       END-IF
                   ELSE IF IsImmediate1 = 1
                    OR IsLiteral = 1
                       MOVE "A9" TO HexBytes1
                   ELSE IF IsZeroPage = 1
                       MOVE "A5" TO HexBytes1
                   ELSE
                       MOVE "AD" TO HexBytes1
                   END-IF
               WHEN "LDX"
                   IF IsIndexedBy_X = 1
                       DISPLAY "LINE: " LineNumber "Cannot LDX indexed
      -                "by X"
                       STOP RUN
                   ELSE IF IsIndexedBy_Y = 1
                       IF IsZeroPage = 1
                           MOVE "B6" TO HexBytes1
                       ELSE
                           MOVE "BE" TO HexBytes1
                       END-IF
                   ELSE IF IsImmediate1 = 1
                    OR IsLiteral = 1
                       MOVE "A2" TO HexBytes1
                   ELSE IF IsZeroPage = 1
                       MOVE "A6" TO HexBytes1
                   ELSE
                       MOVE "AE" TO HexBytes1
                   END-IF
               WHEN "LDY"
                   IF IsIndexedBy_X = 1
                       IF IsZeroPage = 1
                           MOVE "B1" TO HexBytes1
                       ELSE
                           MOVE "BC" TO HexBytes1
                       END-IF
                   ELSE IF IsIndexedBy_Y = 1
                       DISPLAY "LINE: " LineNumber "Cannot LDY indexed
      -                "by Y"
                       STOP RUN
                   ELSE IF IsImmediate1 = 1
                    OR IsLiteral = 1
                       MOVE "A0" TO HexBytes1
                   ELSE IF IsZeroPage = 1
                       MOVE "A4" TO HexBytes1
                   ELSE
                       MOVE "AC" TO HexBytes1
                   END-IF
               WHEN "STA"
                   MOVE "8D" TO HexBytes1
               WHEN "RTS"
                   MOVE "60" TO HexBytes1
               WHEN "JSR"
                   MOVE "20" TO HexBytes1
               WHEN OTHER
                   DISPLAY "LINE " LineNumber ": Unkown OpCode"
                   STOP RUN
           END-EVALUATE
           MOVE 0 TO IsImmediate1
           MOVE 0 TO IsImmediate2
           MOVE 0 TO IsLiteral
           MOVE 0 TO IsZeroPage.
      *====================================================================
      * ConvertHexToBin                                                       
      * Desc: Converts hexadecimal representation of Operation and turns
      *       it into the binary representation. 
      * Side-effects: BinBytes1, BinBytes2, BinBytes3
      *====================================================================
       ConvertHexToBin.
           MOVE FUNCTION HEX-TO-CHAR(HexBytes1) TO BinBytes1
           MOVE FUNCTION HEX-TO-CHAR(HexBytes2) TO BinBytes2
           MOVE FUNCTION HEX-TO-CHAR(HexBytes3) TO BinBytes3.
      *====================================================================
      * WriteBytes                                                       
      * Desc: Writes the binary representation of one full instruction
      *       to the output file.The flags WriteByte2, and WriteByte3 
      *       determine whether the second and third bytes are written 
      *       at all. Some instructions only require a single byte.
      * Side-effects: BinBytes1, BinBytes2, BinBytes3
      *====================================================================
       WriteBytes.
           IF IsHeaderWritten = 1
               MOVE BinBytes1 TO OutputByte
               WRITE OutputByte
               ADD 1 TO BytesWritten
               IF WriteByte2 = 1
                   MOVE BinBytes2 TO OutputByte
                   WRITE OutputByte
                   ADD 1 TO BytesWritten
               IF WriteByte3 = 1
                   MOVE BinBytes3 TO OutputByte
                   WRITE OutputByte
                   ADD 1 TO BytesWritten
               END-IF
               MOVE SPACE TO IndexRegister
               MOVE SPACES TO Operation
               MOVE SPACES TO HexBytes
               MOVE SPACES TO BinBytes
               MOVE ZEROS TO IsIndexed
               MOVE ZEROS TO WriteFlags
           ELSE IF IsHeaderWritten NOT = 1
            AND IsComment NOT = 1
               DISPLAY "LINE: "LineNumber "Header must be written."
               STOP RUN
           END-IF.
