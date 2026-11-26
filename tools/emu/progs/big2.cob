 IDENTIFICATION DIVISION.
 PROGRAM-ID. BIG2.
* 2026-11-25, DECISIONS 8.20: tables past 255.  A
* table of 1,000 one-byte entries, reached by a
* literal and by a data name; a table of two 310-byte
* groups (a stride over 255).
* Expected:
*   T1 AYZ
*   T2 FIRST      SECOND
*   T2X SECOND
*   then a stop for subscript 1001, out of range
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01  T1.
     05  T1-E PIC X OCCURS 1000.
 01  T2.
     05  T2-E OCCURS 2.
         10  T2-A PIC X(300).
         10  T2-B PIC X(10).
 01  IX PIC 9(4).
 PROCEDURE DIVISION.
 MAIN.
     MOVE SPACES TO T1.
     MOVE "A" TO T1-E(1).
     MOVE "Z" TO T1-E(1000).
     MOVE 999 TO IX.
     MOVE "Y" TO T1-E(IX).
     DISPLAY "T1 " T1-E(1) T1-E(999) T1-E(1000).
     MOVE SPACES TO T2.
     MOVE "FIRST" TO T2-B(1).
     MOVE "SECOND" TO T2-B(2).
     DISPLAY "T2 " T2-B(1) " " T2-B(2).
     MOVE 2 TO IX.
     DISPLAY "T2X " T2-B(IX).
     MOVE 1001 TO IX.
     DISPLAY T1-E(IX).
     DISPLAY "NOT REACHED".
     STOP RUN.
