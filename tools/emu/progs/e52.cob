 IDENTIFICATION DIVISION.
 PROGRAM-ID. E52.
* 2026-11-25, DECISIONS 8.20: error 33 for a GROUP of
* 1,030 bytes, each of its items within the limit.
* Expected: error 33, ITEM OR RECORD OVER 1024
* BYTES, as G closes.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01  G.
     05  G-A PIC X(1000).
     05  G-B PIC X(30).
 01  W PIC X.
 PROCEDURE DIVISION.
 MAIN.
     STOP RUN.
