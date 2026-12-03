# COBOL SYSTEM — Getting Started (beta)

COBOL SYSTEM is a complete COBOL programming system for the enhanced Apple IIe. One disk holds everything:

- an 80-column editor;
- a two-pass compiler and an interpreter that runs what it compiles;
- designers for data-entry screens, queries and printed reports;
- a set of file utilities.

All of it is reached from one menu.

This guide takes you from starting the disk to running your first program. Then it shows the four sample programs on the disk, ready to compile and run. `COMMANDS.md` lists every menu option, key and prompt. `REFERENCE.html` describes the COBOL language this system accepts.

Thank you for testing it. Every problem you report makes the finished system better. **Reporting a problem** near the end of this guide says what to send.

---

## What you need

| | |
|---|---|
| Computer | An **enhanced Apple IIe** (65C02 processor) with **128K**: an 80-column extended text card. A RamWorks-type memory card is used automatically if present. Or the AppleWin emulator on Windows, set up as below. |
| Display | 80 columns. |
| Disk | The beta disk image, `COBOL800PD.po`: an 800K ProDOS volume named `/COBOL`. On a real IIe it goes on a 3.5-inch disk or any ProDOS block device the machine can boot from. |
| Clock | Optional. Without one the system asks for the date when it starts. |
| Printer | Optional. Utilities sets the slot. |

### In AppleWin

AppleWin has no 3.5-inch drive, so the 800K image is attached as a **hard disk in slot 7**. The machine boots from it because slot 7 is the first one the IIe tries.

1. In AppleWin's configuration, choose the **Enhanced Apple //e**.
2. Turn on the **hard disk controller in slot 7**.
3. Choose `COBOL800PD.po` as **hard disk 1**.
4. Leave the 5.25-inch drives empty and restart the machine.

Or start AppleWin from a command prompt in its folder. This is the setup the system is tested with: an enhanced IIe with an 8 MB RamWorks card and the disk in slot 7.

```
AppleWin.exe -model apple2ee -r 128 -s7 hdc -h1 COBOL800PD.po
```

**The two Apple keys.** In AppleWin the **left Alt** key is **Open-Apple** and the **right Alt** key is **Solid-Apple** (Option). This guide writes them **OA-** and **SA-**: OA-S means "hold Open-Apple and press S." On the Apple's screen they appear as the two little apple symbols.

---

## Starting the system

Start the computer with the disk. ProDOS loads `COBOL.SYSTEM`, which checks the machine and loads its library. If something is wrong it says so and waits for a key:

| Message | Meaning |
|---|---|
| `Requires a 65C02 processor - press a key` | The IIe is not an enhanced one. |
| `Requires a 128K Apple - press a key` | There is no 80-column extended text card. |
| `Cannot load COBOL.LIB - press a key` | A system file is missing or damaged. Make a fresh copy of the disk image. |
| `Cannot load COBOL.AUX - press a key` | The same. |

If there is a clock the system says `Clock found - dates on.` If not, it asks:

```
No clock.  MM/DD/YY?
Time      HH:MM?
```

Type the date with slashes, for example `12/01/26`, and press RETURN. Then type the time in 24-hour form, such as `14:30`, and press RETURN. Pressing RETURN alone skips the date. Files you save carry the date you give.

Then the main menu appears:

```
                               COBOL SYSTEM v1.0

                 1) EDIT a New or Existing Program or Template
                 2) FORMAT a Screen for Data Entry or Menu
                 3) Create a QUERY File
                 4) Create a REPORT File

                 5) COMPILE a COBOL Program
                 6) RUN a COBOL Program

                 7) VIEW a Data File
                 8) Utilities
                 9) Exit to ProDOS

                 Choice?
```

Press a number; no RETURN is needed. Each option comes back to this menu when it is finished.

---

## Keys used everywhere

| Key | What it does |
|---|---|
| **RETURN** | Answers a question. |
| **ESC** | Cancels a question, or leaves the screen you are on. ESC never deletes or saves anything. |
| **←** or **DELETE** | While typing an answer, erases the last character. |
| **↑ ↓** | At a question that asks for an existing file, show the files one at a time. |
| **OA-** *letter* | A command, such as OA-S to save or OA-O to open. Each screen lists its commands along the bottom. |

**Choosing a file instead of typing its name.** When a question asks for a file that is already on the disk, such as `Open?` or `Program to run?`, press **↓** or **↑**. The names appear one at a time, folders first, and RETURN takes the one showing. COMMANDS.md, section 1, has the details.

Letters may be typed in either case. Commands, file names and one-letter answers are all treated as capitals.

---

## Your first program

### 1. Type it

Choose **1** from the menu. The editor opens with an empty program called `UNTITLED`. The cursor sits at the top left, and the editor's commands are listed on the bottom two lines.

Type the program below exactly as shown, pressing RETURN at the end of each line. Every line begins with **one space**. The statements under `MAIN-PARA.` begin with **five spaces**, and the `ADD` line with nine. Spaces matter here; the next section explains why.

```cobol
 IDENTIFICATION DIVISION.
 PROGRAM-ID. HELLO.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01  I   PIC 99.
 01  S   PIC 9(4).
 PROCEDURE DIVISION.
 MAIN-PARA.
     DISPLAY "HELLO FROM THE 800K DISK".
     MOVE 0 TO S.
     PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
         ADD I TO S
     END-PERFORM.
     DISPLAY "SUM OF 1 TO 10 = " S.
     STOP RUN.
```

If you make a mistake, the arrow keys move the cursor and DELETE rubs out the character to its left. SA-D deletes the whole line the cursor is on.

### 2. Save it

Press **OA-S**. The editor asks `Save as?`. Type `HELLO` and press RETURN; the `.COB` is added for you. The editor says `Saved - press a key`. Press a key.

**Save before you leave the editor.** Each time you choose option 1 the editor starts empty. A program you never saved is gone once you leave, except that COMPILE can still use it, as the next step shows.

### 3. Compile it

Press **ESC** to go back to the menu, then **5**. The compiler reads the program straight from the editor's memory, so it compiles exactly what you last saw, saved or not. After a few seconds this appears under the menu:

```
Compiled.  bytes: 85
```

The compiler has written `HELLO.OBJ`, the program in a form the interpreter can run.

### 4. Run it

Press **6**. The system asks `Program to run?`. Type `HELLO` and press RETURN. The screen clears and the program runs:

```
HELLO FROM THE 800K DISK
SUM OF 1 TO 10 = 0055

STOP RUN. (Press a Key)
```

Press a key to return to the menu. You have written, compiled and run a COBOL program.

### 5. Make a mistake on purpose

Choose **1** again. The editor is empty, so press **OA-O**, type `HELLO` and press RETURN to open your program. Move the cursor to the `ADD` line and change `S` to `T`, a name the program never declared. Press ESC, then **5**:

```
PROCEDURE DIVISION error 15 UNKNOWN DATA NAME
at line  12
```

The compiler stops at the first error and gives the division, the error number, what is wrong and the line. To fix it, choose **1** and open the program with OA-O. Press **OA-G**, answer `Go to line?` with `12`, and correct the line. Then save it with OA-S, press ESC, and compile again.

**Compiling a program from the disk.** If the editor has no program in it, option 5 asks `Program to compile?`. Type the name and the program is read from the disk and compiled.

---

## How a line is laid out

A COBOL line uses the screen's columns. Column *n* on the screen is column *n* of the program.

| Columns | Called | What goes there |
|---|---|---|
| 1 | Indicator | `*` makes the whole line a comment. Otherwise leave it blank. |
| 2–5 | Area A | Division and section names, paragraph names, `FD`, and the level numbers `01` and `77`. |
| 6–80 | Area B | Everything else: statements, and the entries under an `01`. |

The editor's **TAB** key moves to columns 5, 9, 13 and so on, so two TABs from the start of a line put a statement in Area B. The rule under the editor's top line shows the cursor's line (`L`) and column (`C`).

---

## Files and their names

Every file the system writes has a three-letter suffix that also sets its ProDOS file type. When the system asks for a name, the suffix may be left off: `PAYROLL` and `PAYROLL.COB` are the same program. The exception is Utilities, which takes names exactly as they are on the disk.

| Suffix | Holds | Made by |
|---|---|---|
| `.COB` | a COBOL program | EDIT |
| `.OBJ` | a compiled program | COMPILE |
| `.DAT` | a data file your program writes | your programs |
| `.DCT` | a screen and record layout, called a *dictionary* | FORMAT |
| `.SNP` | COBOL generated for you to place in a program | FORMAT and REPORT |
| `.QRY` | a query: which records, in what order | QUERY |
| `.RPT` | a report layout | REPORT |
| `.MNU` | a menu screen | FORMAT |

A ProDOS name is at most fifteen characters, including the suffix. It starts with a letter and uses only letters, digits and periods. Utilities option 1 lists what is on the disk.

---

## Where to go next

- **The sample programs** at the end of this guide. Compile and run each one, then open it in the editor and change it.
- **COMMANDS.md**, every option, key and prompt in the system.
- **REFERENCE.html**, the COBOL language: every statement and clause, with its limits, the compiler's error messages and the run-time messages.
- **The Apple keys in your own programs.** `CRT STATUS IS` tells a program which key ended an `ACCEPT`, including OA- and SA- commands and the arrows. See *The Apple command keys* in REFERENCE.html.
- **The procedure library.** In the editor, SA-P and then P places ready-made paragraphs for dates, text, screens, money and amounts in words. COMMANDS.md lists them.

---

## Not finished yet

This is a beta. These are known gaps; you do not need to report them.

**In the language.** The compiler rejects these with an error, usually error 12 or error 50:

- `INITIALIZE`, `SET ... TO TRUE`, `MOVE ALL`, `GO TO ... DEPENDING`;
- `NOT AT END`, `NOT INVALID KEY`, `NOT ON SIZE ERROR`, `ACCEPT ... ON EXCEPTION`;
- `PERFORM ... VARYING ... AFTER`, `WITH TEST AFTER`;
- `STRING`, `UNSTRING`, `INSPECT`;
- `CURRENCY SIGN`, `DECIMAL-POINT IS COMMA`;
- an `88` level with more than one value, and an `EVALUATE` `WHEN` with more than one value;
- continuation lines, and literals over 40 characters.

Some things are left out by design, such as indexed files, `CALL`, the `SORT` verb and floating point. REFERENCE.html explains why.

**In the tools.**

- FORMAT keeps field names to ten characters and cannot give a number field decimal places.
- A running program cannot be stopped from the keyboard. If one never ends, restart the computer.
- Printers and clocks have so far been tried only in the emulator.

---

## Reporting a problem

Send reports to the person who sent you the beta disk.

For each problem, please send:

1. **What you did**, key by key from the main menu, as far as you can remember.
2. **What you expected**, and **what happened instead**.
3. **The exact words on the screen**, or a photo or screenshot of it.
4. **The program**, if it was compiling or running one. Send the `.COB` file, or copy the program out of the editor.
5. **Your setup.** Say whether it was a real Apple IIe (with its memory card and disk drive) or AppleWin (with its version), and whether you set the date or have a clock.

A problem you can make happen twice is worth twice as much as one that happened once. If you find a way to repeat it, say so.

---

## The sample programs

The disk holds four sample programs. Each one compiles and runs as it is. Open one in the editor with OA-O to read it, or compile it straight from the menu: choose **5** with the editor empty, and type the name or find it with ↓.

| Program | What it is | Data file |
|---|---|---|
| `SKEL` | The smallest complete program. A starting point for your own: open it, change it, and save it under a new name. | none |
| `MEDIA` | A catalogue of books, records and films. | `MEDIA.DAT` |
| `LEADS` | A contact list for sales leads, with a status and a dollar value for each, and the total value still open. | `LEADS.DAT` |
| `FINANCE` | A cheque register. It shows deposits, payments, a running balance and a total for any one category. | `REGISTER.DAT` |

MEDIA, LEADS and FINANCE share one shape: a relative data file, a menu, and paragraphs to add and list records. Each creates its data file the first time it runs, and each menu takes a number followed by RETURN.

- **Dollar amounts** are typed with their decimal point: `1500.00`, `725.50`.
- **FINANCE's dates** are six digits, month, day and year: `120126` for 1 December 2026.
- **FINANCE's entry kind** is `D` for a deposit or `P` for a payment.

Here is what a short session with each looks like:

- **MEDIA:** add *THE HOBBIT*, *TOLKIEN*, *BOOK*, *1937*, *A1*, then choose 2:

  ```
     1 THE HOBBIT
       TOLKIEN              BOOK   1937
  ```

- **LEADS:** add two contacts worth 2500.00 and 1200.50, mark the first one sold with option 4, then choose 5:

  ```
  OPEN PIPELINE:  $1,200.50
  ```

- **FINANCE:** add a 1500.00 deposit on 120126 and a 725.50 payment on 120226 in the category HOUSING, then choose 2:

  ```
     1 12/01/26 PAYCHEQUE
       INCOME      $1,500.00       $1,500.00
     2 12/02/26 LANDLORD
       HOUSING       $725.50         $774.50
  ```

VIEW (menu option 7) can show these data files. They have no dictionary, so each record appears as raw bytes rather than in columns.

### SKEL.COB

The smallest complete program. 12 lines.

```cobol
 IDENTIFICATION DIVISION.
 PROGRAM-ID. SKELETON.
*
 ENVIRONMENT DIVISION.
*
 DATA DIVISION.
 WORKING-STORAGE SECTION.
*
 PROCEDURE DIVISION.
 MAIN-PARA.
     DISPLAY "HELLO, WORLD".
     STOP RUN.
```

### MEDIA.COB

A media catalogue. Data file MEDIA.DAT. 146 lines.

```cobol
 IDENTIFICATION DIVISION.
 PROGRAM-ID. MEDIA.
*
* A minimal media catalogue - books, records,
* films.  One relative file, one record per item.
* Deliberately bare: add fields and validation as
* you like.  The shape is the lesson.
*
 ENVIRONMENT DIVISION.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT MEDIA-FILE ASSIGN TO "MEDIA.DAT"
         ORGANIZATION IS RELATIVE
         ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS MEDIA-KEY
         FILE STATUS IS FILE-STAT.
*
 DATA DIVISION.
 FILE SECTION.
 FD  MEDIA-FILE.
 01  MEDIA-REC.
     05  MR-TITLE        PIC X(30).
     05  MR-CREATOR      PIC X(20).
     05  MR-KIND         PIC X(6).
     05  MR-YEAR         PIC 9(4).
     05  MR-SHELF        PIC X(8).
*
 WORKING-STORAGE SECTION.
 01  MEDIA-KEY           PIC 9(4) COMP.
 01  FILE-STAT           PIC XX.
     88  STAT-OK         VALUE "00".
 01  WS-CHOICE           PIC X.
 01  WS-DONE             PIC X VALUE "N".
     88  ALL-DONE        VALUE "Y".
 01  WS-EOF              PIC X VALUE "N".
     88  END-OF-FILE     VALUE "Y".
 01  WS-LAST             PIC 9(4) COMP VALUE 0.
 01  WS-SHOWN            PIC ZZZ9.
*
 PROCEDURE DIVISION.
 MAIN-PARA.
     PERFORM OPEN-FILE.
     PERFORM COUNT-RECS.
     PERFORM UNTIL ALL-DONE
         PERFORM SHOW-MENU
         PERFORM GET-CHOICE
         EVALUATE WS-CHOICE
             WHEN "1" PERFORM ADD-ITEM
             WHEN "2" PERFORM LIST-ALL
             WHEN "3" PERFORM FIND-ONE
             WHEN "9" MOVE "Y" TO WS-DONE
         END-EVALUATE
     END-PERFORM.
     CLOSE MEDIA-FILE.
     STOP RUN.
*
* Open I-O; if the file is not there yet, create
* it with OPEN OUTPUT and reopen.
 OPEN-FILE.
     OPEN I-O MEDIA-FILE.
     IF NOT STAT-OK
         OPEN OUTPUT MEDIA-FILE
         CLOSE MEDIA-FILE
         OPEN I-O MEDIA-FILE
     END-IF.
*
* Find the highest key in use, so that adding an
* item after a restart appends instead of
* overwriting record 1.
 COUNT-RECS.
     MOVE "N" TO WS-EOF.
     MOVE 0 TO WS-LAST.
     MOVE 1 TO MEDIA-KEY.
     START MEDIA-FILE KEY NOT LESS THAN MEDIA-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ MEDIA-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             MOVE MEDIA-KEY TO WS-LAST
         END-IF
     END-PERFORM.
*
 SHOW-MENU.
     DISPLAY " ".
     DISPLAY "MEDIA CATALOGUE".
     DISPLAY " ".
     DISPLAY "1) ADD AN ITEM".
     DISPLAY "2) LIST EVERYTHING".
     DISPLAY "3) FIND BY NUMBER".
     DISPLAY "9) QUIT".
     DISPLAY " ".
*
 GET-CHOICE.
     DISPLAY "CHOICE? ".
     ACCEPT WS-CHOICE.
*
 ADD-ITEM.
     MOVE SPACE TO MEDIA-REC.
     DISPLAY "TITLE?   ".
     ACCEPT MR-TITLE.
     DISPLAY "CREATOR? ".
     ACCEPT MR-CREATOR.
     DISPLAY "KIND?    ".
     ACCEPT MR-KIND.
     DISPLAY "YEAR?    ".
     ACCEPT MR-YEAR.
     DISPLAY "SHELF?   ".
     ACCEPT MR-SHELF.
     ADD 1 TO WS-LAST.
     MOVE WS-LAST TO MEDIA-KEY.
     WRITE MEDIA-REC
         INVALID KEY DISPLAY "COULD NOT WRITE"
     END-WRITE.
*
 LIST-ALL.
     MOVE "N" TO WS-EOF.
     MOVE 1 TO MEDIA-KEY.
     START MEDIA-FILE KEY NOT LESS THAN MEDIA-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ MEDIA-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             PERFORM SHOW-REC
         END-IF
     END-PERFORM.
*
 FIND-ONE.
     DISPLAY "ITEM NUMBER? ".
     ACCEPT MEDIA-KEY.
     READ MEDIA-FILE
         INVALID KEY DISPLAY "NO SUCH ITEM"
     END-READ.
     IF STAT-OK
         PERFORM SHOW-REC
     END-IF.
*
 SHOW-REC.
     MOVE MEDIA-KEY TO WS-SHOWN.
     DISPLAY WS-SHOWN " " MR-TITLE.
     DISPLAY "     " MR-CREATOR " " MR-KIND " " MR-YEAR.
```

### LEADS.COB

Contacts and sales leads. Data file LEADS.DAT. 195 lines.

```cobol
 IDENTIFICATION DIVISION.
 PROGRAM-ID. LEADS.
*
* A phone book that knows about sales leads.
* Same shape as MEDIA - one relative file, a menu,
* add / list / find - with a status code and a
* packed-decimal value per contact.
*
* The status field shows why 88 levels earn their
* keep: LS-SOLD reads better than IF LR-STATUS =
* "S", and the test is the same p-code either way.
*
 ENVIRONMENT DIVISION.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT LEAD-FILE ASSIGN TO "LEADS.DAT"
         ORGANIZATION IS RELATIVE
         ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS LEAD-KEY
         FILE STATUS IS FILE-STAT.
*
 DATA DIVISION.
 FILE SECTION.
 FD  LEAD-FILE.
 01  LEAD-REC.
     05  LR-NAME         PIC X(24).
     05  LR-COMPANY      PIC X(24).
     05  LR-PHONE        PIC X(14).
     05  LR-STATUS       PIC X.
         88  LS-LEAD     VALUE "L".
         88  LS-CALLED   VALUE "C".
         88  LS-SOLD     VALUE "S".
     05  LR-VALUE        PIC S9(5)V99 COMP-3.
*
 WORKING-STORAGE SECTION.
 01  LEAD-KEY            PIC 9(4) COMP.
 01  FILE-STAT           PIC XX.
     88  STAT-OK         VALUE "00".
 01  WS-CHOICE           PIC X.
 01  WS-DONE             PIC X VALUE "N".
     88  ALL-DONE        VALUE "Y".
 01  WS-EOF              PIC X VALUE "N".
     88  END-OF-FILE     VALUE "Y".
 01  WS-LAST             PIC 9(4) COMP VALUE 0.
 01  WS-PIPELINE         PIC S9(7)V99 COMP-3 VALUE 0.
 01  WS-SHOWN            PIC ZZZ9.
 01  WS-MONEY            PIC $$$,$$9.99.
 01  WS-WORD             PIC X(9).
*
 PROCEDURE DIVISION.
 MAIN-PARA.
     PERFORM OPEN-FILE.
     PERFORM COUNT-RECS.
     PERFORM UNTIL ALL-DONE
         PERFORM SHOW-MENU
         PERFORM GET-CHOICE
         EVALUATE WS-CHOICE
             WHEN "1" PERFORM ADD-LEAD
             WHEN "2" PERFORM LIST-ALL
             WHEN "3" PERFORM FIND-ONE
             WHEN "4" PERFORM MARK-SOLD
             WHEN "5" PERFORM SHOW-PIPELINE
             WHEN "9" MOVE "Y" TO WS-DONE
         END-EVALUATE
     END-PERFORM.
     CLOSE LEAD-FILE.
     STOP RUN.
*
 OPEN-FILE.
     OPEN I-O LEAD-FILE.
     IF NOT STAT-OK
         OPEN OUTPUT LEAD-FILE
         CLOSE LEAD-FILE
         OPEN I-O LEAD-FILE
     END-IF.
*
 COUNT-RECS.
     MOVE "N" TO WS-EOF.
     MOVE 0 TO WS-LAST.
     MOVE 1 TO LEAD-KEY.
     START LEAD-FILE KEY NOT LESS THAN LEAD-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ LEAD-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             MOVE LEAD-KEY TO WS-LAST
         END-IF
     END-PERFORM.
*
 SHOW-MENU.
     DISPLAY " ".
     DISPLAY "CONTACTS AND LEADS".
     DISPLAY " ".
     DISPLAY "1) ADD A CONTACT".
     DISPLAY "2) LIST EVERYONE".
     DISPLAY "3) FIND BY NUMBER".
     DISPLAY "4) MARK ONE SOLD".
     DISPLAY "5) OPEN PIPELINE".
     DISPLAY "9) QUIT".
     DISPLAY " ".
*
 GET-CHOICE.
     DISPLAY "CHOICE? ".
     ACCEPT WS-CHOICE.
*
 ADD-LEAD.
     MOVE SPACE TO LEAD-REC.
     MOVE 0 TO LR-VALUE.
     DISPLAY "NAME?    ".
     ACCEPT LR-NAME.
     DISPLAY "COMPANY? ".
     ACCEPT LR-COMPANY.
     DISPLAY "PHONE?   ".
     ACCEPT LR-PHONE.
     DISPLAY "VALUE?   ".
     ACCEPT LR-VALUE.
     MOVE "L" TO LR-STATUS.
     ADD 1 TO WS-LAST.
     MOVE WS-LAST TO LEAD-KEY.
     WRITE LEAD-REC
         INVALID KEY DISPLAY "COULD NOT WRITE"
     END-WRITE.
*
 LIST-ALL.
     MOVE "N" TO WS-EOF.
     MOVE 1 TO LEAD-KEY.
     START LEAD-FILE KEY NOT LESS THAN LEAD-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ LEAD-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             PERFORM SHOW-REC
         END-IF
     END-PERFORM.
*
 FIND-ONE.
     DISPLAY "CONTACT NUMBER? ".
     ACCEPT LEAD-KEY.
     READ LEAD-FILE
         INVALID KEY DISPLAY "NO SUCH CONTACT"
     END-READ.
     IF STAT-OK
         PERFORM SHOW-REC
     END-IF.
*
 MARK-SOLD.
     DISPLAY "CONTACT NUMBER? ".
     ACCEPT LEAD-KEY.
     READ LEAD-FILE
         INVALID KEY DISPLAY "NO SUCH CONTACT"
     END-READ.
     IF STAT-OK
         MOVE "S" TO LR-STATUS
         REWRITE LEAD-REC
             INVALID KEY DISPLAY "COULD NOT UPDATE"
         END-REWRITE
     END-IF.
*
* Everything not yet sold, added up.  This is the
* BCD pack doing the work: COMP-3 in, COMP-3 out,
* no rounding surprises.
 SHOW-PIPELINE.
     MOVE 0 TO WS-PIPELINE.
     MOVE "N" TO WS-EOF.
     MOVE 1 TO LEAD-KEY.
     START LEAD-FILE KEY NOT LESS THAN LEAD-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ LEAD-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE AND NOT LS-SOLD
             ADD LR-VALUE TO WS-PIPELINE
         END-IF
     END-PERFORM.
     MOVE WS-PIPELINE TO WS-MONEY.
     DISPLAY "OPEN PIPELINE: " WS-MONEY.
*
 SHOW-REC.
     MOVE LEAD-KEY TO WS-SHOWN.
     MOVE LR-VALUE TO WS-MONEY.
     EVALUATE TRUE
         WHEN LS-SOLD     MOVE "SOLD" TO WS-WORD
         WHEN LS-CALLED   MOVE "CONTACTED" TO WS-WORD
         WHEN OTHER       MOVE "LEAD" TO WS-WORD
     END-EVALUATE.
     DISPLAY WS-SHOWN " " LR-NAME " " LR-PHONE.
     DISPLAY "     " LR-COMPANY " " WS-WORD " " WS-MONEY.
```

### FINANCE.COB

A cheque register. Data file REGISTER.DAT. 202 lines.

```cobol
 IDENTIFICATION DIVISION.
 PROGRAM-ID. FINANCE.
*
* A personal cheque register.  Same shape again -
* relative file, menu, add / list - but this one
* exists to exercise money.
*
* Every amount is COMP-3 packed decimal, and every
* amount shown on screen goes through an edited
* PICTURE.  Those are the two halves of the system
* this program is really testing: the BCD pack
* that adds without error, and the PICTURE engine
* that makes the result readable.
*
 ENVIRONMENT DIVISION.
 INPUT-OUTPUT SECTION.
 FILE-CONTROL.
     SELECT REG-FILE ASSIGN TO "REGISTER.DAT"
         ORGANIZATION IS RELATIVE
         ACCESS MODE IS DYNAMIC
         RELATIVE KEY IS REG-KEY
         FILE STATUS IS FILE-STAT.
*
 DATA DIVISION.
 FILE SECTION.
 FD  REG-FILE.
 01  REG-REC.
     05  RR-DATE         PIC 9(6).
     05  RR-PAYEE        PIC X(24).
     05  RR-CATEGORY     PIC X(10).
     05  RR-KIND         PIC X.
         88  RK-DEPOSIT  VALUE "D".
         88  RK-PAYMENT  VALUE "P".
     05  RR-AMOUNT       PIC S9(6)V99 COMP-3.
*
 WORKING-STORAGE SECTION.
 01  REG-KEY             PIC 9(4) COMP.
 01  FILE-STAT           PIC XX.
     88  STAT-OK         VALUE "00".
 01  WS-CHOICE           PIC X.
 01  WS-DONE             PIC X VALUE "N".
     88  ALL-DONE        VALUE "Y".
 01  WS-EOF              PIC X VALUE "N".
     88  END-OF-FILE     VALUE "Y".
 01  WS-LAST             PIC 9(4) COMP VALUE 0.
 01  WS-BALANCE          PIC S9(7)V99 COMP-3 VALUE 0.
 01  WS-CAT-TOTAL        PIC S9(7)V99 COMP-3 VALUE 0.
 01  WS-WANTED           PIC X(10).
 01  WS-SHOWN            PIC ZZZ9.
 01  WS-DATE-OUT         PIC 99/99/99.
 01  WS-MONEY            PIC $$$,$$9.99CR.
 01  WS-RUNNING          PIC $$,$$$,$$9.99CR.
*
 PROCEDURE DIVISION.
 MAIN-PARA.
     PERFORM OPEN-FILE.
     PERFORM COUNT-RECS.
     PERFORM UNTIL ALL-DONE
         PERFORM SHOW-MENU
         PERFORM GET-CHOICE
         EVALUATE WS-CHOICE
             WHEN "1" PERFORM ADD-ENTRY
             WHEN "2" PERFORM LIST-ALL
             WHEN "3" PERFORM SHOW-BALANCE
             WHEN "4" PERFORM CATEGORY-TOTAL
             WHEN "9" MOVE "Y" TO WS-DONE
         END-EVALUATE
     END-PERFORM.
     CLOSE REG-FILE.
     STOP RUN.
*
 OPEN-FILE.
     OPEN I-O REG-FILE.
     IF NOT STAT-OK
         OPEN OUTPUT REG-FILE
         CLOSE REG-FILE
         OPEN I-O REG-FILE
     END-IF.
*
 COUNT-RECS.
     MOVE "N" TO WS-EOF.
     MOVE 0 TO WS-LAST.
     MOVE 1 TO REG-KEY.
     START REG-FILE KEY NOT LESS THAN REG-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ REG-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             MOVE REG-KEY TO WS-LAST
         END-IF
     END-PERFORM.
*
 SHOW-MENU.
     DISPLAY " ".
     DISPLAY "CHEQUE REGISTER".
     DISPLAY " ".
     DISPLAY "1) ADD AN ENTRY".
     DISPLAY "2) LIST THE REGISTER".
     DISPLAY "3) CURRENT BALANCE".
     DISPLAY "4) TOTAL ONE CATEGORY".
     DISPLAY "9) QUIT".
     DISPLAY " ".
*
 GET-CHOICE.
     DISPLAY "CHOICE? ".
     ACCEPT WS-CHOICE.
*
 ADD-ENTRY.
     MOVE SPACE TO REG-REC.
     MOVE 0 TO RR-AMOUNT.
     DISPLAY "DATE MMDDYY? ".
     ACCEPT RR-DATE.
     DISPLAY "PAYEE?       ".
     ACCEPT RR-PAYEE.
     DISPLAY "CATEGORY?    ".
     ACCEPT RR-CATEGORY.
     DISPLAY "D=DEPOSIT P=PAYMENT? ".
     ACCEPT RR-KIND.
     DISPLAY "AMOUNT?      ".
     ACCEPT RR-AMOUNT.
     ADD 1 TO WS-LAST.
     MOVE WS-LAST TO REG-KEY.
     WRITE REG-REC
         INVALID KEY DISPLAY "COULD NOT WRITE"
     END-WRITE.
*
* A payment reduces the balance, a deposit adds to
* it.  Nothing here is subtle, which is the point:
* the arithmetic is exact because it never leaves
* packed decimal.
 LIST-ALL.
     MOVE 0 TO WS-BALANCE.
     MOVE "N" TO WS-EOF.
     MOVE 1 TO REG-KEY.
     START REG-FILE KEY NOT LESS THAN REG-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ REG-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             PERFORM POST-ONE
             PERFORM SHOW-REC
         END-IF
     END-PERFORM.
*
 POST-ONE.
     IF RK-PAYMENT
         SUBTRACT RR-AMOUNT FROM WS-BALANCE
     ELSE
         ADD RR-AMOUNT TO WS-BALANCE
     END-IF.
*
 SHOW-BALANCE.
     MOVE 0 TO WS-BALANCE.
     MOVE "N" TO WS-EOF.
     MOVE 1 TO REG-KEY.
     START REG-FILE KEY NOT LESS THAN REG-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ REG-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE
             PERFORM POST-ONE
         END-IF
     END-PERFORM.
     MOVE WS-BALANCE TO WS-RUNNING.
     DISPLAY "BALANCE: " WS-RUNNING.
*
 CATEGORY-TOTAL.
     DISPLAY "CATEGORY? ".
     ACCEPT WS-WANTED.
     MOVE 0 TO WS-CAT-TOTAL.
     MOVE "N" TO WS-EOF.
     MOVE 1 TO REG-KEY.
     START REG-FILE KEY NOT LESS THAN REG-KEY
         INVALID KEY MOVE "Y" TO WS-EOF
     END-START.
     PERFORM UNTIL END-OF-FILE
         READ REG-FILE NEXT RECORD
             AT END MOVE "Y" TO WS-EOF
         END-READ
         IF NOT END-OF-FILE AND RR-CATEGORY = WS-WANTED
             ADD RR-AMOUNT TO WS-CAT-TOTAL
         END-IF
     END-PERFORM.
     MOVE WS-CAT-TOTAL TO WS-MONEY.
     DISPLAY "TOTAL FOR " WS-WANTED ": " WS-MONEY.
*
 SHOW-REC.
     MOVE REG-KEY TO WS-SHOWN.
     MOVE RR-DATE TO WS-DATE-OUT.
     MOVE RR-AMOUNT TO WS-MONEY.
     MOVE WS-BALANCE TO WS-RUNNING.
     DISPLAY WS-SHOWN " " WS-DATE-OUT " " RR-PAYEE.
     DISPLAY "     " RR-CATEGORY " " WS-MONEY " " WS-RUNNING.
```
