 IDENTIFICATION DIVISION.
 PROGRAM-ID. CRT1.
* The CRT STATUS item after every kind of ACCEPT.
* Q at the FROM KEY prompt goes on to the fields.
 ENVIRONMENT DIVISION.
 CONFIGURATION SECTION.
 SPECIAL-NAMES.
     ANYCASE
     CRT STATUS IS KEY-STATUS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01  KEY-STATUS.
     05  KEY-HOW   PIC X.
         88  ESCAPED  VALUE "1".
     05  KEY-CHAR  PIC X.
 77  K PIC X.
 77  T PIC X(8) VALUE "before".
 77  N PIC 9(4).
 PROCEDURE DIVISION.
 MAIN-PARA.
     DISPLAY "C0 [" KEY-STATUS "] press keys, Q ends".
     PERFORM UNTIL K = "Q"
         ACCEPT K FROM KEY
         DISPLAY "[" KEY-STATUS "]"
         EVALUATE KEY-STATUS
             WHEN "3S" DISPLAY "   OA-S"
             WHEN "4D" DISPLAY "   SA-D"
             WHEN "3^" DISPLAY "   OA-UP"
             WHEN "4v" DISPLAY "   SA-DOWN"
             WHEN "6<" DISPLAY "   LEFT"
             WHEN "6-" DISPLAY "   DELETE"
             WHEN "6A" DISPLAY "   CONTROL-A"
         END-EVALUATE
     END-PERFORM.
     DISPLAY ERASE.
     PERFORM 6 TIMES
         DISPLAY "Text? " ACCEPT T
         DISPLAY "C1 [" KEY-STATUS "] [" T "]"
         IF ESCAPED DISPLAY "   escaped" END-IF
     END-PERFORM.
     DISPLAY "Number? " ACCEPT N.
     DISPLAY "C2 [" KEY-STATUS "] " N.
     PERFORM 3 TIMES
         ACCEPT T AT LINE 22 COLUMN 10
         DISPLAY "C3 [" KEY-STATUS "] [" T "]" AT LINE 23 COLUMN 1
         ACCEPT K FROM KEY
     END-PERFORM.
     STOP RUN.
