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
       01  OutputFileName       PIC X(100) VALUE "a.prg".
       01  OutputFileStatus     PIC XX.
      * --- Tokenizer ---
       01  EofFlag              PIC X(1) VALUE 'N'.
           88  Eof                       VALUE 'Y'.
       01  IsImmediate          PIC 9 VALUE ZERO.
       01  IsZeroPage           PIC 9 VALUE ZERO.
       01  IsComment            PIC 9 VALUE ZERO.
       01  WriteFlags.
           05  WriteByte2       PIC 9 VALUE ZERO.
           05  WriteByte3       PIC 9 VALUE ZERO.
       01  LinePointer          PIC 9(4).
       01  LineLength           PIC 9(3).
       01  LineNumber           PIC 9(10).
       01  TokenCount           PIC 9.
       01  CurrentToken         PIC X(9).
       01  ConvertedToken       PIC X(2).
      * Tokenized input line
       01  Operation.
           05  OpCode           PIC X(3).
           05  Operand1         PIC X(9).
           05  Operand2         PIC X(9).
       01  OperandPrefix        PIC X VALUE SPACE.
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
      *********************************************************************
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
                       MOVE SPACES TO Operation
                       MOVE SPACES TO HexBytes
                       MOVE SPACES TO BinBytes
                       MOVE ZEROS TO WriteFlags
                       PERFORM TokenizeLine
                       IF IsComment NOT = 1
                           DISPLAY OpCode " " Operand1 " " Operand2
                           PERFORM ConvertOpToHex THRU WriteBytes
                       END-IF
                       MOVE ZERO TO IsComment
                       ADD 1 To LineNumber
               END-READ
           END-PERFORM
           CLOSE InputFile
           CLOSE OutputFile
           STOP RUN.
      *====================================================================
      * WriteHeader                                                       
      * Desc: Write first two bytes for where program should be loaded.
      *       By default here we load it to address $C000.
      * Side-effects: None
      *====================================================================
       WriteHeader.
           MOVE "00" TO HexBytes1
           MOVE "C0" TO HexBytes2
           MOVE SPACE TO HexBytes3
           MOVE 10 TO WriteFlags
           PERFORM ConvertHexToBin THRU WriteBytes.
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
                           MOVE 10 TO WriteFlags
                       WHEN 3
                           MOVE 11 TO WriteFlags
                           MOVE CurrentToken TO Operand2
                       WHEN OTHER
                           DISPLAY "LINE " LineNumber ": Too many args"
                           STOP RUN
                   END-EVALUATE
               END-IF
           END-PERFORM.
      *====================================================================
      * ConvertOpToHex                                                       
      * Desc: Evaluates Operation and converts it to a hexadecimal
      *       representation. The operands are evaluated first due to
      *       how many bytes and address is, among other things,
      *       changes the hex used to represent the 'same' instruction
      *       e.g. LDA $FF vs LDA $FFFF.
      * Side-effects: OpCode, Operand1, Operand2,
      *               HexBytes2, HexBytes3,
      *               IsImmediate, IsZeroPage
      *====================================================================
       ConvertOpToHex.
      *    Evaluate Operand 1:
           IF Operand1 NOT = SPACES
               MOVE Operand1(1:1) TO OperandPrefix
               MOVE Operand1(2:) TO Operand1
               MOVE FUNCTION LENGTH(FUNCTION TRIM(Operand1 TRAILING))
                 TO LineLength
               EVALUATE OperandPrefix
                   WHEN "#"
                       MOVE 1 TO IsImmediate
               END-EVALUATE
               EVALUATE LineLength
                   WHEN 2 
      *                TODO: Zero page logic
                       MOVE Operand1 TO HexBytes2
                   WHEN 4
      *                Split number into two groups of bytes
      *                and arrange in little-endian form.
                       MOVE Operand1(1:2) TO HexBytes3
                       MOVE Operand1(3:2) TO HexBytes2
      *                DON"T FORGET THIS IS HERE, lowkey mild voodoo
                       MOVE 1 TO WriteByte3
                   WHEN OTHER
                       MOVE Operand1 TO HexBytes2
               END-EVALUATE
               MOVE SPACE TO OperandPrefix
           END-IF
      *    If there's a second operand, then swap positions of
      *    HexBytes2 and HexBytes3 for Little-Endian representation.
           IF Operand2 NOT = SPACES
               MOVE Operand2(1:1) TO OperandPrefix
               MOVE HexBytes2 TO HexBytes3
               EVALUATE OperandPrefix
                   WHEN "#"
      *				   TODO: Create seperate IsImmediate's for Operands
                       MOVE 1 TO IsImmediate
      *                Remove '#' with substring
                       MOVE Operand2(2:) TO HexBytes2
               END-EVALUATE
               MOVE SPACE TO OperandPrefix
           END-IF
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
                   MOVE "A9" TO HexBytes1
               WHEN "STA"
                   MOVE "8D" TO HexBytes1
               WHEN "RTS"
                   MOVE "60" TO HexBytes1
               WHEN OTHER
                   DISPLAY "LINE " LineNumber ": Unkown OpCode"
                   STOP RUN
           END-EVALUATE
           MOVE 0 TO IsImmediate.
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
           MOVE BinBytes1 TO OutputByte
           WRITE OutputByte
           IF WriteByte2 = 1
               MOVE BinBytes2 TO OutputByte
               WRITE OutputByte
           IF WriteByte3 = 1
               MOVE BinBytes3 TO OutputByte
               WRITE OutputByte
           END-IF.
