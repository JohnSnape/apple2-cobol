 IDENTIFICATION DIVISION.
 PROGRAM-ID. E53.
* 2026-11-25, DECISIONS 8.20: error 33 for a TABLE of
* 300 entries of 4 bytes - 1,200 in all - and not a
* table of 300 mod 256 = 44, which is what OCCURS 300
* used to become.  Expected: error 33 at the OCCURS.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01  T.
     05  T-E PIC X(4) OCCURS 300.
 PROCEDURE DIVISION.
 MAIN.
     STOP RUN.
