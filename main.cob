       IDENTIFICATION DIVISION.
       PROGRAM-ID. AssemBOL.
       AUTHOR. Ethan Bilbrey.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT InputFile ASSIGN TO "input.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  InputFile.
       01  InputLine            PIC X(256).

       WORKING-STORAGE SECTION.
       01  EofFlag              PIC X(1) VALUE 'N'.
           88  Eof                      VALUE 'Y'.
       01  LinePointer          PIC 9(4).
       01  LineLength           PIC 9(4).
      * Whenever using this variable, call FUNCTION TRIM first,
      * otherwise COBOL fills in the rest of the token with spaces.
       01  CurrentToken         PIC X(50).

       PROCEDURE DIVISION.
       Begin.
           OPEN INPUT InputFile
           PERFORM UNTIL Eof
               READ InputFile
                   AT END
                       SET Eof TO TRUE
                   NOT AT END
                       PERFORM TokenizeLine
               END-READ
           END-PERFORM
           CLOSE InputFile
           STOP RUN.

       TokenizeLine.
           MOVE 1 TO LinePointer
      *    Calculate trimed line length
           MOVE FUNCTION LENGTH(FUNCTION TRIM(InputLine TRAILING)) 
             TO LineLength

           PERFORM UNTIL LinePointer > LineLength
               MOVE SPACES TO CurrentToken
               UNSTRING InputLine
                   DELIMITED BY ALL SPACES
                   INTO CurrentToken
                   WITH POINTER LinePointer
               END-UNSTRING

               IF CurrentToken NOT = SPACES
                   DISPLAY "Token: " FUNCTION TRIM(CurrentToken)
               END-IF
           END-PERFORM.

