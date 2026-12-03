 IDENTIFICATION DIVISION.
 PROGRAM-ID. EDITOR.
*
* EDIT, the system's editor, written in its own COBOL.
*
* THE KEYS are EDIT's.  CRT STATUS is what makes that
* possible: after each key KEY-IS holds two characters
* saying which it was.  OA-S is "3S", SA-D is "4D", an
* arrow is "6" and < > ^ or v, and SPACES means a letter
* that KEYHIT has.  QUICKREF.md has the whole list.
*
* THE FIRST RUN makes EDITOR.WRK and asks for RETURN and
* DELETE, because a program cannot write those two codes
* as literals.  It asks again if the machine was turned
* off with the editor running.
*
* THE FILE it saves has 81-byte records: 80 columns and
* a RETURN.  EDIT and COMPILE read that as it is.  A file
* EDIT saved has no record length; it cannot be opened.
*
* THE TEXT is in EDITOR.WRK, one line to a record, with
* the numbers of the records before and after it.  Lines
* go in and out by changing those numbers; no text moves.
*
* It nearly fills the compiler's 4,864 bytes of code and
* a 128K machine's 512 lines, so short statements share
* a line, and common values have names: comparing with
* ONE is five bytes shorter than comparing with 1.
*
 ENVIRONMENT DIVISION.
 CONFIGURATION SECTION.
 SPECIAL-NAMES.
     INPUT CASE IS ANYCASE
     CRT STATUS IS KEY-IS.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT WORK-FILE ASSIGN TO "EDITOR.WRK"
         ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS WK-KEY FILE STATUS IS WK-STAT.
     SELECT DOC-FILE ASSIGN TO DOC-NAME
         ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS DC-KEY FILE STATUS IS DC-STAT.
*
 DATA DIVISION.
 FILE SECTION.
* 128 bytes, four lines to a disk block
 FD  WORK-FILE.
 01  WK-REC.
     05  WK-NEXT PIC 9(5) COMP.    05  WK-PREV PIC 9(5) COMP.
     05  WK-TEXT PIC X(80).        05  FILLER  PIC X(32).
 FD  DOC-FILE.
 01  DC-REC.
     05  DC-TEXT PIC X(80).        05  DC-CR   PIC X.
*
 WORKING-STORAGE SECTION.
* Record 1 of the work file: the text's first and last
* records and how many lines; the first unused record;
* the highest used; the clipboard's first, last and how
* many; a RETURN and a DELETE; the program's name;
* COBEDIT1, or COBEDIT0 while the editor is running; and
* Y when there are changes not saved.
 01  HD-REC.
     05  HD-FIRST PIC 9(5) COMP.   05  HD-LAST  PIC 9(5) COMP.
     05  HD-TOTAL PIC 9(5) COMP.   05  HD-FREE  PIC 9(5) COMP.
     05  HD-HIGH  PIC 9(5) COMP.   05  HD-CLIP  PIC 9(5) COMP.
     05  HD-CLEND PIC 9(5) COMP.   05  HD-CLNUM PIC 9(5) COMP.
     05  FILLER   PIC X(3).        05  K-RET    PIC X.
     05  FILLER   PIC X(3).        05  K-DEL    PIC X.
     05  HD-NAME  PIC X(40).
     05  HD-MARK  PIC X(8).        05  CHANGED  PIC X.
     05  FILLER   PIC X(7).
* The cursor's line, written back when the cursor
* leaves it; SHOWN is a line going somewhere else.  Each
* is also ten pieces of eight, to copy it faster.
 01  CUR-LINE PIC X(80).
 01  FILLER REDEFINES CUR-LINE.    05  L-C PIC X OCCURS 80.
 01  FILLER REDEFINES CUR-LINE.    05  L-W PIC X(8) OCCURS 10.
 01  SHOWN PIC X(80).
 01  FILLER REDEFINES SHOWN.       05  S-C PIC X OCCURS 80.
 01  FILLER REDEFINES SHOWN.       05  S-W PIC X(8) OCCURS 10.
* 81 bytes, to shift a line one column with two MOVEs
 01  SHIFTER.  05  FILLER PIC X.   05  SH-REST PIC X(80).
 01  HELD   PIC X(80).
 01  BLANKS PIC X(79) VALUE SPACES.
* ten lines of the screen, and all twenty's records
 01  HALF.     05  HL PIC X(80) OCCURS 10.
 01  FILLER.   05  RR PIC 9(5) COMP OCCURS 20.
 01  DOC-NAME  PIC X(40) VALUE SPACES.
 01  WK-KEY  PIC 9(5) COMP.        01  DC-KEY  PIC 9(5) COMP.
 01  WK-STAT PIC XX.
 01  CANNOT.
     05  FILLER PIC X(20) VALUE "Cannot: file status ".
     05  DC-STAT PIC XX.
* the key and what kind it was; Y when it is time to go
 01  KEY-IS.   05  KEY-HOW PIC X.  05  FILLER  PIC X.
 01  KEYHIT  PIC X.                01  LEAVING PIC X VALUE "N".
* yes or no: a selection is on, the cursor's line has
* changed, the disk is full, insert and not overtype
 01  MARKED  PIC X VALUE "N".      01  DIRTY     PIC X VALUE "N".
 01  DISK-FULL PIC X VALUE "N".    01  INS-MODE PIC X VALUE "N".
 01  GOOD PIC XX VALUE "00".       01  RETURNED PIC XX VALUE "0 ".
 01  TWENTY PIC 99 VALUE 20.
 01  YES PIC X VALUE "Y".          01  NOPE PIC X VALUE "N".
 01  NIL PIC 9 VALUE 0.            01  ONE  PIC 9 VALUE 1.
* the cursor's row and column, how many lines are above
* the page, and the cursor's line number and record
 01  CROW  PIC 99 VALUE 1.         01  CCOL  PIC 99 VALUE 1.
 01  ABOVE PIC 9(5) VALUE 0.       01  CNUM  PIC 9(5) VALUE 1.
 01  CREC  PIC 9(5).
* a selection: its start, first, last, and how many
 01  ANCHOR PIC 9(5).              01  MLO PIC 9(5).
 01  MHI PIC 9(5).                 01  CNT PIC 9(5).
* a line wanted, and a line reached
 01  TGT PIC 9(5).                 01  SN PIC 9(5).
* record numbers: FR found, NR new, NF and NL a chain's
* first and last, PV before NL, LP and LN either side
 01  FR PIC 9(5).  01  NR PIC 9(5).  01  NF PIC 9(5).
 01  NL PIC 9(5).  01  PV PIC 9(5).  01  LP PIC 9(5).
 01  LN PIC 9(5).
 01  I PIC 99.  01  J PIC 99.  01  K PIC S9(3).  01  N PIC S9(5).
 01  R-NUM PIC ZZZZ9.
*
 PROCEDURE DIVISION.
 MAIN-PARA.
     OPEN I-O WORK-FILE. DISPLAY ERASE.
     IF WK-STAT = GOOD MOVE ONE TO FR PERFORM GET-FR MOVE WK-REC TO HD-REC.
     IF HD-MARK NOT = "COBEDIT1" PERFORM MAKE-WORK.
     MOVE "COBEDIT0" TO HD-MARK. PERFORM PUT-HEADER.
     PERFORM SHOW-BAR. PERFORM SHOW-TITLE. PERFORM FROM-TOP.
     PERFORM UNTIL LEAVING = YES
         PERFORM SHOW-CURSOR ACCEPT KEYHIT FROM KEY
         IF KEY-IS = SPACES PERFORM TYPE-CHAR ELSE PERFORM DO-COMMAND END-IF
     END-PERFORM.
     PERFORM FLUSH-LINE. MOVE "COBEDIT1" TO HD-MARK.
     PERFORM PUT-HEADER. CLOSE WORK-FILE. DISPLAY ERASE. STOP RUN.
* A new work file: record 1, and a program of one blank
* line.  LOW-VALUES makes every number in HD-REC zero.
 MAKE-WORK.
     DISPLAY "EDITOR.WRK was missing, or left open.".
     DISPLAY "It starts empty.  Press RETURN, DELETE.".
     MOVE LOW-VALUES TO HD-REC. MOVE SPACES TO HD-NAME.
     PERFORM UNTIL KEY-IS = RETURNED ACCEPT K-RET FROM KEY END-PERFORM.
     PERFORM UNTIL KEY-IS = "6-" ACCEPT K-DEL FROM KEY END-PERFORM.
     CLOSE WORK-FILE. OPEN OUTPUT WORK-FILE. CLOSE WORK-FILE.
     OPEN I-O WORK-FILE. MOVE ONE TO HD-HIGH.
     PERFORM PUT-HEADER. PERFORM FIRST-BLANK.
* OA and an up or down arrow stretch a selection, and
* Copy and Cut use it; every other key ends it first.
 DO-COMMAND.
     MOVE ZERO TO N.
     EVALUATE KEY-IS
         WHEN "6C" PERFORM PICK-LINES MOVE MLO TO TGT PERFORM FIND-REC
             PERFORM COPY-CHAIN IF DISK-FULL NOT = YES PERFORM TO-CLIP END-IF
             PERFORM UNMARK
         WHEN "6X" PERFORM TAKE-OUT PERFORM TO-CLIP
         WHEN "1 " IF MARKED = YES PERFORM UNMARK
             ELSE MOVE YES TO LEAVING END-IF
         WHEN OTHER
             IF KEY-IS = "3v" OR KEY-IS = "3^" MOVE "6" TO KEY-HOW
                 IF MARKED NOT = YES MOVE YES TO MARKED MOVE CNUM TO ANCHOR
                     MOVE CNUM TO MLO MOVE CNUM TO MHI END-IF
             ELSE PERFORM UNMARK END-IF
             PERFORM MORE-KEYS
     END-EVALUATE.
     IF N > NIL PERFORM GO-LINE.
*
 MORE-KEYS.
     EVALUATE KEY-IS
         WHEN "6v" COMPUTE N = CNUM + ONE
         WHEN "6^" COMPUTE N = CNUM - ONE
         WHEN "4v" COMPUTE N = CNUM + TWENTY
         WHEN "4^" COMPUTE N = CNUM - TWENTY
             IF N < ONE MOVE ONE TO N END-IF
         WHEN "3G" PERFORM CLEAR-BAR MOVE ZERO TO CNT
             DISPLAY "Go to line?" AT LINE 23 COLUMN 2
             ACCEPT CNT AT LINE 23 COLUMN 14 PERFORM SHOW-BAR
             IF KEY-IS = RETURNED MOVE CNT TO N END-IF
         WHEN RETURNED PERFORM NEW-BELOW
         WHEN "6<" IF CCOL > ONE SUBTRACT ONE FROM CCOL END-IF
         WHEN "6>" PERFORM STEP-RIGHT
         WHEN "6-" IF CCOL > ONE SUBTRACT ONE FROM CCOL
                 MOVE CUR-LINE TO SHOWN MOVE CUR-LINE TO SHIFTER
                 MOVE SH-REST TO CUR-LINE PERFORM PUT-BACK END-IF
         WHEN "2 " COMPUTE J = (CCOL - ONE) / 4
             COMPUTE CCOL = J * 4 + 5 IF CCOL > 80 MOVE 80 TO CCOL END-IF
         WHEN "4<" MOVE ONE TO CCOL
         WHEN "4>" MOVE ONE TO CCOL IF CUR-LINE NOT = SPACES MOVE 80 TO CCOL
                 PERFORM UNTIL L-C(CCOL) NOT = SPACE
                     SUBTRACT ONE FROM CCOL END-PERFORM
                 PERFORM STEP-RIGHT END-IF
         WHEN "4K" IF INS-MODE = YES MOVE NOPE TO INS-MODE
             ELSE MOVE YES TO INS-MODE END-IF
         WHEN "4I" PERFORM BLANK-CHAIN PERFORM LINK-ABOVE
         WHEN "4D" PERFORM TAKE-OUT PERFORM FREE-CHAIN
         WHEN "6P" IF HD-CLNUM > NIL
                 MOVE HD-CLNUM TO CNT MOVE HD-CLIP TO FR
                 PERFORM COPY-CHAIN PERFORM LINK-ABOVE END-IF
         WHEN "3S" PERFORM SAVE-DOC
         WHEN "3O" PERFORM ASK-LOSE IF KEYHIT = YES PERFORM OPEN-DOC END-IF
         WHEN "3N" PERFORM ASK-LOSE IF KEYHIT = YES
                 PERFORM EMPTY-DOC MOVE SPACES TO HD-NAME
                 PERFORM FIRST-BLANK PERFORM CLEAN-DOC END-IF
     END-EVALUATE.
* Insert: the whole line goes right one column, then
* the part before the cursor is put back.
 TYPE-CHAR.
     PERFORM UNMARK.
     IF INS-MODE = YES MOVE CUR-LINE TO SHOWN MOVE CUR-LINE TO SH-REST
         MOVE SHIFTER TO CUR-LINE PERFORM PUT-BACK.
     MOVE KEYHIT TO L-C(CCOL). MOVE YES TO DIRTY. PERFORM STEP-RIGHT.
 STEP-RIGHT.
     IF CCOL < 80 ADD ONE TO CCOL.
* the columns before the cursor, from SHOWN: eight at a
* time while eight are left
 PUT-BACK.
     MOVE YES TO DIRTY. MOVE ONE TO I. MOVE ZERO TO K.
     COMPUTE J = CCOL - ONE. COMPUTE N = J - 7.
     PERFORM UNTIL K NOT < N
         MOVE S-W(I) TO L-W(I) ADD ONE TO I ADD 8 TO K END-PERFORM.
     PERFORM UNTIL K NOT < J ADD ONE TO K MOVE S-C(K) TO L-C(K) END-PERFORM.
     MOVE ZERO TO N.
* N is the line wanted.  If it is on the screen only
* the cursor moves; if not, the page moves just far
* enough to show it.
 GO-LINE.
     IF N > HD-TOTAL MOVE HD-TOTAL TO N.
     MOVE N TO TGT. MOVE ANCHOR TO MLO. MOVE N TO MHI.
     IF MLO > MHI MOVE N TO MLO MOVE ANCHOR TO MHI.
     PERFORM LEAVE-LINE. COMPUTE N = TGT - ABOVE.
     IF N > NIL AND N NOT > TWENTY
         MOVE N TO CROW IF MARKED = YES PERFORM REDRAW END-IF
     ELSE
         MOVE ONE TO CROW
         IF N > TWENTY COMPUTE TGT = TGT - 19 MOVE TWENTY TO CROW END-IF
         PERFORM FIND-REC COMPUTE ABOVE = TGT - ONE
         MOVE ONE TO J PERFORM FILL-PAGE
     END-IF.
     PERFORM LOAD-LINE.
* FR = the record of line TGT: from the page if it is on
* it, otherwise along the chain from the page
 FIND-REC.
     COMPUTE N = TGT - ABOVE.
     IF N < ONE MOVE ONE TO N.
     IF N > TWENTY MOVE TWENTY TO N.
     MOVE RR(N) TO FR. COMPUTE SN = ABOVE + N.
     IF TGT = ONE MOVE ONE TO SN MOVE HD-FIRST TO FR.
     PERFORM UNTIL SN = TGT
         PERFORM GET-FR IF SN < TGT ADD ONE TO SN MOVE WK-NEXT TO FR
         ELSE SUBTRACT ONE FROM SN MOVE WK-PREV TO FR END-IF END-PERFORM.
* The page from row J down, whose record is FR.  A table
* shown AT a place runs on from row to row, so ten lines
* are one DISPLAY, and drawing starts at row 1 or 11.
 FILL-PAGE.
     MOVE ONE TO I. MOVE ONE TO K. IF J > 10 MOVE 11 TO I.
     IF J > I MOVE RR(I) TO FR.
     PERFORM UNTIL I > TWENTY MOVE FR TO RR(I) MOVE SPACES TO SHOWN
         IF FR > NIL
             PERFORM GET-FR MOVE WK-TEXT TO SHOWN
             MOVE WK-NEXT TO FR PERFORM MARK-ROW
         END-IF
         MOVE SHOWN TO HL(K) ADD ONE TO I ADD ONE TO K
         IF I = 11 DISPLAY HALF AT LINE 3 COLUMN 1 MOVE ONE TO K END-IF
     END-PERFORM.
     DISPLAY HALF AT LINE 13 COLUMN 1.
 REDRAW.
     MOVE RR(1) TO FR. MOVE ONE TO J. PERFORM FILL-PAGE.
* SHOWN is row I.  There is no inverse in DISPLAY, so a
* selected line shows > in column 1.
 MARK-ROW.
     IF MARKED = YES COMPUTE N = ABOVE + I
         IF N NOT < MLO AND N NOT > MHI MOVE ">" TO S-C(1).
* The cursor is a character in the line: an underline
* for insert, as EDIT's is, and a block for overtype.
* The ruler shows the character that is under it.
 SHOW-CURSOR.
     COMPUTE CNUM = ABOVE + CROW. MOVE CUR-LINE TO SHOWN.
     MOVE CROW TO I. PERFORM MARK-ROW. MOVE K-DEL TO S-C(CCOL).
     IF INS-MODE = YES MOVE "_" TO S-C(CCOL).
     PERFORM DRAW-ROW. MOVE CNUM TO R-NUM.
     DISPLAY "[" L-C(CCOL) "] Line" R-NUM AT LINE 2 COLUMN 50.
     MOVE HD-TOTAL TO R-NUM.
     DISPLAY " of" R-NUM " Col " CCOL AT LINE 2 COLUMN 63.
* AT LINE takes a number, not a data name.  But AT holds
* the place, an empty DISPLAY goes down one row, and the
* line shown then lands on row CROW.
 DRAW-ROW.
     DISPLAY "-" AT LINE 2 COLUMN 1. PERFORM CROW TIMES DISPLAY "" END-PERFORM.
     DISPLAY SHOWN.
* the line written back if it changed, and drawn without
* its cursor
 LEAVE-LINE.
     PERFORM FLUSH-LINE. MOVE CUR-LINE TO SHOWN.
     MOVE CROW TO I. PERFORM MARK-ROW. PERFORM DRAW-ROW.
 FLUSH-LINE.
     IF DIRTY = YES MOVE CREC TO FR PERFORM GET-FR MOVE CUR-LINE TO WK-TEXT
         WRITE WK-REC MOVE NOPE TO DIRTY MOVE YES TO CHANGED.
 LOAD-LINE.
     MOVE RR(CROW) TO CREC. MOVE CREC TO FR. PERFORM GET-FR.
     MOVE WK-TEXT TO CUR-LINE. MOVE ZERO TO N.
*
 SHOW-TITLE.
     DISPLAY "EDITOR   " HD-NAME AT LINE 1 COLUMN 1.
     DISPLAY "----------------------------------------"
         AT LINE 2 COLUMN 1.
 SHOW-BAR.
     PERFORM CLEAR-BAR.
     DISPLAY "OA-N New    OA-O Open   OA-S Save   "
         "OA-G Go to  SA-K Ins/Ovr  ESC Exit" AT LINE 23 COLUMN 2.
     DISPLAY "SA-I Insert SA-D Delete OA-arrow Select "
         "^C Copy ^X Cut ^P Paste" AT LINE 24 COLUMN 2.
 CLEAR-BAR.
     DISPLAY BLANKS AT LINE 23 COLUMN 1. DISPLAY BLANKS AT LINE 24 COLUMN 1.
* a message, HELD, until a key is pressed
 SAY-HELD.
     PERFORM CLEAR-BAR. DISPLAY HELD AT LINE 23 COLUMN 2.
     ACCEPT KEYHIT FROM KEY. PERFORM SHOW-BAR.
 GET-FR.
     MOVE FR TO WK-KEY. READ WORK-FILE.
 PUT-HEADER.
     MOVE ONE TO WK-KEY. MOVE HD-REC TO WK-REC. WRITE WK-REC.
* A CHAIN is lines joined to each other and to nothing
* else.  Start it with NL = 0, APPEND the line in SHOWN
* as often as needed, then END-CHAIN.  A line is held
* until the next one's record is known.  That is one
* given back, or a new one at the end of the file.
 APPEND.
     IF HD-FREE = NIL ADD ONE TO HD-HIGH MOVE HD-HIGH TO NR
     ELSE MOVE HD-FREE TO NR MOVE NR TO WK-KEY READ WORK-FILE
         MOVE WK-NEXT TO HD-FREE
     END-IF.
     IF NL = NIL MOVE NR TO NF MOVE NOPE TO DISK-FULL ELSE PERFORM PUT-HELD.
     MOVE NL TO PV. MOVE NR TO NL. MOVE SHOWN TO HELD.
 END-CHAIN.
     MOVE ZERO TO NR. PERFORM PUT-HELD.
 PUT-HELD.
     MOVE NR TO WK-NEXT. MOVE PV TO WK-PREV. MOVE HELD TO WK-TEXT.
     MOVE NL TO WK-KEY. WRITE WK-REC.
     IF WK-STAT NOT = GOOD AND DISK-FULL NOT = YES
         MOVE YES TO DISK-FULL MOVE "The disk is full" TO HELD PERFORM SAY-HELD.
*
 BLANK-CHAIN.
     PERFORM FLUSH-LINE. MOVE ZERO TO NL. MOVE SPACES TO SHOWN.
     PERFORM APPEND. PERFORM END-CHAIN. MOVE ONE TO CNT.
* a copy of the CNT lines from record FR
 COPY-CHAIN.
     MOVE ZERO TO NL. MOVE FR TO LN.
     PERFORM CNT TIMES MOVE LN TO FR PERFORM GET-FR MOVE WK-TEXT TO SHOWN
         MOVE WK-NEXT TO LN PERFORM APPEND END-PERFORM.
     PERFORM END-CHAIN.
* The chain NF to NL, CNT lines, goes between records LP
* and LN.  Either may be 0: the start or the end.
 LINK-CHAIN.
     MOVE NF TO NR. PERFORM AFTER-LP. MOVE NL TO NR. PERFORM BEFORE-LN.
     MOVE LP TO PV. MOVE LN TO SN.
     MOVE LP TO NR. MOVE NF TO LN. PERFORM BEFORE-LN.
     MOVE SN TO NR. MOVE NL TO LP. PERFORM AFTER-LP.
     ADD CNT TO HD-TOTAL. MOVE YES TO CHANGED. MOVE ONE TO CCOL.
* NR becomes the record after LP, or before LN
 AFTER-LP.
     IF LP = NIL MOVE NR TO HD-FIRST
     ELSE MOVE LP TO FR PERFORM GET-FR MOVE NR TO WK-NEXT WRITE WK-REC.
 BEFORE-LN.
     IF LN = NIL MOVE NR TO HD-LAST
     ELSE MOVE LN TO FR PERFORM GET-FR MOVE NR TO WK-PREV WRITE WK-REC.
* the chain NF to NL goes back to the unused records
 FREE-CHAIN.
     IF NF > NIL MOVE NL TO LP MOVE HD-FREE TO NR PERFORM AFTER-LP
         MOVE NF TO HD-FREE.
* RETURN: a blank line below, and go to it
 NEW-BELOW.
     PERFORM BLANK-CHAIN. PERFORM LEAVE-LINE.
     IF DISK-FULL NOT = YES MOVE CREC TO LP MOVE LP TO FR PERFORM GET-FR
         MOVE WK-NEXT TO LN PERFORM LINK-CHAIN
         MOVE NF TO FR MOVE ONE TO J
         IF CROW < TWENTY ADD ONE TO CROW MOVE CROW TO J
         ELSE ADD ONE TO ABOVE MOVE RR(2) TO FR END-IF
         PERFORM FILL-PAGE PERFORM LOAD-LINE.
* the chain goes in above the cursor's line
 LINK-ABOVE.
     IF DISK-FULL NOT = YES MOVE CREC TO LN MOVE LN TO FR PERFORM GET-FR
         MOVE WK-PREV TO LP PERFORM LINK-CHAIN
         MOVE NF TO FR MOVE CROW TO J PERFORM FILL-PAGE PERFORM LOAD-LINE.
*
 PICK-LINES.
     PERFORM FLUSH-LINE. IF MARKED NOT = YES MOVE CNUM TO MLO MOVE CNUM TO MHI.
     COMPUTE CNT = MHI - MLO + ONE.
* The selected lines, or the cursor's, come out as the
* chain NF to NL.  The cursor goes to the line that
* followed them, or to the last line; taking every line
* leaves one blank one.  The page is found from there.
 TAKE-OUT.
     PERFORM PICK-LINES. MOVE NOPE TO MARKED. MOVE YES TO CHANGED.
     MOVE MLO TO TGT. PERFORM FIND-REC. MOVE FR TO NF.
     PERFORM GET-FR. MOVE WK-PREV TO LP.
     MOVE MHI TO TGT. PERFORM FIND-REC. MOVE FR TO NL.
     PERFORM GET-FR. MOVE WK-NEXT TO LN.
     MOVE LN TO NR. PERFORM AFTER-LP. MOVE LP TO NR. PERFORM BEFORE-LN.
     SUBTRACT CNT FROM HD-TOTAL.
     IF HD-TOTAL = NIL MOVE NF TO LP MOVE NL TO LN MOVE CNT TO ANCHOR
         PERFORM FIRST-BLANK
         MOVE LP TO NF MOVE LN TO NL MOVE ANCHOR TO CNT
     ELSE
         MOVE ONE TO CCOL MOVE MLO TO SN MOVE LN TO FR
         IF LN = NIL MOVE LP TO FR MOVE HD-TOTAL TO SN END-IF
         IF ABOVE NOT < SN COMPUTE ABOVE = SN - ONE END-IF
         COMPUTE CROW = SN - ABOVE MOVE CROW TO J
         IF LN = NIL
             PERFORM UNTIL J = ONE
                 PERFORM GET-FR MOVE WK-PREV TO FR SUBTRACT ONE FROM J
             END-PERFORM
         END-IF
         PERFORM FILL-PAGE PERFORM LOAD-LINE.
* a program of one blank line
 FIRST-BLANK.
     PERFORM BLANK-CHAIN. MOVE NF TO HD-FIRST. MOVE NF TO HD-LAST.
     MOVE ONE TO HD-TOTAL. PERFORM FROM-TOP.
 FROM-TOP.
     MOVE ZERO TO ABOVE. MOVE ONE TO CROW. MOVE ONE TO CCOL.
     MOVE HD-FIRST TO FR. MOVE ONE TO J. PERFORM FILL-PAGE. PERFORM LOAD-LINE.
*
 UNMARK.
     MOVE ZERO TO N.
     IF MARKED = YES MOVE NOPE TO MARKED PERFORM FLUSH-LINE PERFORM REDRAW.
* The clipboard is a chain too, so it lasts from one
* program, or one run of the editor, to the next.
 TO-CLIP.
     MOVE NF TO TGT. MOVE NL TO ANCHOR.
     MOVE HD-CLIP TO NF. MOVE HD-CLEND TO NL. PERFORM FREE-CHAIN.
     MOVE TGT TO HD-CLIP. MOVE ANCHOR TO HD-CLEND. MOVE CNT TO HD-CLNUM.
* KEYHIT = Y: what is here may be thrown away
 ASK-LOSE.
     PERFORM FLUSH-LINE. MOVE YES TO KEYHIT.
     IF CHANGED = YES
         MOVE "Not saved - are you sure?  Y/N" TO HELD PERFORM SAY-HELD
         IF KEYHIT = "y" MOVE YES TO KEYHIT.
*
 EMPTY-DOC.
     MOVE HD-FIRST TO NF. MOVE HD-LAST TO NL. PERFORM FREE-CHAIN.
 CLEAN-DOC.
     MOVE NOPE TO CHANGED. PERFORM SHOW-TITLE.
*
 ASK-NAME.
* any key but RETURN takes the question back
     PERFORM CLEAR-BAR. DISPLAY HELD AT LINE 23 COLUMN 2.
     MOVE SPACES TO DOC-NAME. ACCEPT DOC-NAME AT LINE 24 COLUMN 2.
     PERFORM SHOW-BAR. IF KEY-IS NOT = RETURNED MOVE SPACES TO DOC-NAME.
* 35 is no such file, 37 a file with no record length
* (one EDIT saved), 39 records that are not 81 bytes
 OPEN-DOC.
     MOVE "Open which file?" TO HELD. PERFORM ASK-NAME.
     IF DOC-NAME NOT = SPACES OPEN INPUT DOC-FILE
         IF DC-STAT NOT = GOOD MOVE CANNOT TO HELD PERFORM SAY-HELD
         ELSE PERFORM EMPTY-DOC MOVE ZERO TO NL MOVE ZERO TO CNT
             READ DOC-FILE NEXT RECORD
             PERFORM UNTIL DC-STAT NOT = GOOD
                 MOVE DC-TEXT TO SHOWN PERFORM APPEND
                 ADD ONE TO CNT READ DOC-FILE NEXT RECORD END-PERFORM
             CLOSE DOC-FILE
             IF CNT = NIL PERFORM BLANK-CHAIN ELSE PERFORM END-CHAIN END-IF
             MOVE NF TO HD-FIRST MOVE NL TO HD-LAST MOVE CNT TO HD-TOTAL
             MOVE DOC-NAME TO HD-NAME PERFORM CLEAN-DOC PERFORM FROM-TOP.
* RETURN alone saves under the name it has; ESC saves
* nothing
 SAVE-DOC.
     PERFORM FLUSH-LINE. MOVE "Save as?  RETURN for the same name" TO HELD.
     PERFORM ASK-NAME.
     IF DOC-NAME = SPACES AND KEY-IS = RETURNED MOVE HD-NAME TO DOC-NAME.
     IF DOC-NAME NOT = SPACES OPEN OUTPUT DOC-FILE MOVE HD-FIRST TO FR
         MOVE ZERO TO DC-KEY MOVE K-RET TO DC-CR
         PERFORM UNTIL FR = NIL OR DC-STAT NOT = GOOD
             PERFORM GET-FR MOVE WK-TEXT TO DC-TEXT MOVE WK-NEXT TO FR
             ADD ONE TO DC-KEY WRITE DC-REC
         END-PERFORM
         IF DC-STAT = GOOD MOVE DOC-NAME TO HD-NAME PERFORM CLEAN-DOC
         ELSE MOVE CANNOT TO HELD PERFORM SAY-HELD END-IF CLOSE DOC-FILE.
