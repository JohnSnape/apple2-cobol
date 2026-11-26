 IDENTIFICATION DIVISION.
 PROGRAM-ID. BIG1.
* 2026-11-25, DECISIONS 8.20: records and items to
* 1,024 bytes.  A 1,000-byte record is written and
* read back, with fields past byte 512; 600-byte
* items and groups are moved, compared and tested,
* one difference sitting at byte 501.
* Expected:
*   W 00 / R 00 / TAIL [ZZTAIL] / MID [MIDDLE]
*   EQ Y / NE Y / GE Y / AL Y / AN Y / SP Y / K Y
*   then a 300-byte group: START, spaces, -END-
*   DONE
* (leaves BIG.DAT - cp2 delete it)
 ENVIRONMENT DIVISION.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT BF ASSIGN TO "BIG.DAT"
         ORGANIZATION IS RELATIVE
         ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS BK
         FILE STATUS IS BS.
 DATA DIVISION.
 FILE SECTION.
 FD  BF.
 01  BR.
     05  BR-HEAD PIC X(10).
     05  BR-BODY PIC X(600).
     05  BR-MID  PIC X(6).
     05  BR-PAD  PIC X(378).
     05  BR-TAIL PIC X(6).
 WORKING-STORAGE SECTION.
 01  BK PIC 9(4).
 01  BS PIC XX.
 01  W1 PIC X(600).
 01  W2 PIC X(600).
 01  WK PIC X(1024).
 01  G1.
     05  G1-A PIC X(500).
     05  G1-B PIC X(100).
 01  G2.
     05  G2-A PIC X(500).
     05  G2-B PIC X(100).
 01  D3.
     05  D3-A PIC X(5) VALUE "START".
     05  D3-B PIC X(290).
     05  D3-C PIC X(5) VALUE "-END-".
 01  FLAG PIC X.
 PROCEDURE DIVISION.
 MAIN.
     OPEN OUTPUT BF.
     MOVE SPACES TO BR.
     MOVE "HEAD" TO BR-HEAD.
     MOVE "MIDDLE" TO BR-MID.
     MOVE "ZZTAIL" TO BR-TAIL.
     MOVE 1 TO BK.
     WRITE BR INVALID KEY DISPLAY "BAD WRITE"
     END-WRITE.
     DISPLAY "W " BS.
     CLOSE BF.
     MOVE SPACES TO BR.
     OPEN INPUT BF.
     MOVE 1 TO BK.
     READ BF INVALID KEY DISPLAY "BAD READ"
     END-READ.
     DISPLAY "R " BS.
     DISPLAY "TAIL [" BR-TAIL "]".
     DISPLAY "MID [" BR-MID "]".
     CLOSE BF.
* a 600-byte move and compare
     MOVE "ABC" TO W1.
     MOVE W1 TO W2.
     MOVE "N" TO FLAG.
     IF W1 = W2 MOVE "Y" TO FLAG END-IF.
     DISPLAY "EQ " FLAG.
* groups that differ only at byte 501
     MOVE SPACES TO G1.
     MOVE SPACES TO G2.
     MOVE "Q" TO G2-B.
     MOVE "N" TO FLAG.
     IF G1 NOT = G2 MOVE "Y" TO FLAG END-IF.
     DISPLAY "NE " FLAG.
     MOVE "N" TO FLAG.
     IF G2 > G1 MOVE "Y" TO FLAG END-IF.
     DISPLAY "GE " FLAG.
* a class test whose failure is past byte 255
     MOVE "N" TO FLAG.
     IF W1 IS ALPHABETIC MOVE "Y" TO FLAG END-IF.
     DISPLAY "AL " FLAG.
     MOVE "7" TO G1-B.
     MOVE G1 TO W1.
     MOVE "N" TO FLAG.
     IF W1 IS NOT ALPHABETIC MOVE "Y" TO FLAG END-IF.
     DISPLAY "AN " FLAG.
* a figurative into a long item, then compared
     MOVE SPACES TO W1.
     MOVE "N" TO FLAG.
     IF W1 = SPACES MOVE "Y" TO FLAG END-IF.
     DISPLAY "SP " FLAG.
* the longest item there is
     MOVE "K" TO WK.
     MOVE "N" TO FLAG.
     IF WK = "K" MOVE "Y" TO FLAG END-IF.
     DISPLAY "K " FLAG.
     DISPLAY D3.
     DISPLAY "DONE".
     STOP RUN.
