 IDENTIFICATION DIVISION.
 PROGRAM-ID. BIG4.
* 2026-11-25, DECISIONS 8.20: QUERY ... OF a file of
* 1,000-byte records, its fields at bytes 600 and
* 900.  qfile.cob over again with the record spread
* out: LONG.DCT is CUST.DCT with those offsets and a
* reclen of 1000, LBAL.QRY is BIGBAL.QRY with the
* reclen.  Expected: what qfile shows -
*   D 00 / A 00 3, then BOB, ZED and EVE's rows, or
*   whichever three BIGBAL selects - the same as
*   rg-qfile-run.png
* (leaves LONG.DAT, which VIEW then shows)
 ENVIRONMENT DIVISION.
 CONFIGURATION SECTION.
 SPECIAL-NAMES.
     QUERY STATUS IS WS-QSTAT.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT LF ASSIGN TO "LONG.DAT"
         ORGANIZATION IS RELATIVE
         ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS L-KEY
         FILE STATUS IS FILE-STAT.
 DATA DIVISION.
 FILE SECTION.
 FD  LF.
 01  LREC.
     05  L-PAD1  PIC X(600).
     05  L-NAME  PIC X(20).
     05  L-PAD2  PIC X(280).
     05  L-BAL   PIC 9(8).
     05  L-PAD3  PIC X(92).
 WORKING-STORAGE SECTION.
 01  L-KEY       PIC 9(4) COMP.
 01  FILE-STAT   PIC XX.
 01  WS-QSTAT    PIC 99.
 01  WS-HITS     PIC 9(4).
 01  WS-REC      PIC 9(4).
 01  WS-NAME     PIC X(20).
 01  WS-BAL      PIC 9(6)V99.
 01  WS-SHOW     PIC ZZZ,ZZ9.99.
 01  WS-EOF      PIC X VALUE "N".
 PROCEDURE DIVISION.
 MAIN-PARA.
     OPEN OUTPUT LF.
     MOVE SPACES TO LREC.
     MOVE 1 TO L-KEY.
     MOVE "ZED" TO L-NAME.
     MOVE 150 TO L-BAL.
     WRITE LREC.
     MOVE 2 TO L-KEY.
     MOVE "AMY" TO L-NAME.
     MOVE 50 TO L-BAL.
     WRITE LREC.
     MOVE 3 TO L-KEY.
     MOVE "EVE" TO L-NAME.
     MOVE 1000 TO L-BAL.
     WRITE LREC.
     MOVE 4 TO L-KEY.
     MOVE "CAL" TO L-NAME.
     MOVE 99 TO L-BAL.
     WRITE LREC.
     MOVE 5 TO L-KEY.
     MOVE "BOB" TO L-NAME.
     MOVE 101 TO L-BAL.
     WRITE LREC.
     CLOSE LF.
     OPEN I-O LF.
     MOVE 1 TO L-KEY.
     DELETE LF.
     DISPLAY "D " FILE-STAT.
     QUERY "LBAL" USING "LONG" OF LF
         GIVING WS-HITS
         ON ERROR DISPLAY "E1 " WS-QSTAT.
     DISPLAY "A " WS-QSTAT " " WS-HITS.
     PERFORM UNTIL WS-EOF = "Y"
         QUERY NEXT GIVING WS-REC AT END MOVE "Y" TO WS-EOF
         IF WS-EOF = "N"
             QUERY FIELD 0 INTO WS-NAME
             QUERY FIELD 1 INTO WS-BAL
             MOVE WS-BAL TO WS-SHOW
             DISPLAY WS-REC " " WS-NAME WS-SHOW
         END-IF
     END-PERFORM.
     CLOSE LF.
     STOP RUN.
