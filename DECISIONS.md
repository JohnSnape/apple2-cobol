# Decisions, trade-offs and compromises

Started 2026-11-11, at the user's request, for the build guide. Every entry
says what was decided, why, what it cost, what was turned down, and where to
look in the source. Students should see that almost nothing here is "the
right answer" in general. Each one is the answer that fit a 128K Apple IIe
with two floppies and ProDOS 8.

Entries marked **(user)** were the user's call; the others were engineering
decisions made while building. Dates are when the decision was made or last
changed. `MEMMAP.txt` is the authority on addresses; this file is about the
reasons.

---

## 1. The machine

### 1.1 The target is a 128K enhanced IIe, 65C02, ProDOS 8, 80 columns
- **Why.** The enhanced IIe is the most common serious Apple II. 128K gives
  a second 64K bank for the source and the data; 80 columns are what a
  business program needs. The 65C02 adds `STZ`, `BRA`, `PHX`, `(zp)` and
  `JMP (abs,X)`, which the whole system leans on.
- **Cost.** A 64K II+, an unenhanced IIe and a 6502 are refused at boot
  (CHK128, CHK65 in SYSBOOT.S).
- **Turned down.** The IIGS (a separate 16-bit port, `COBOL16`, is a
  different project) and the IIc as stated targets.

### 1.2 No graphics anywhere
- **Why.** With no hi-res, everything above the two text pages is ours. That
  single choice is where most of the room in this system comes from.
- **Cost.** No charts, no graphic screens. Menus and forms are text.

### 1.3 /RAM is disconnected at boot
- **Why.** ProDOS's /RAM disk lives in the auxiliary 64K, which this system
  needs for the source, data records, and the cards' code.
- **Cost.** The student loses the RAM disk while the system runs; the book
  says not to keep files on it.

---

## 2. Memory

### 2.1 COBOL.SYSTEM stays at $2000; the tools are overlays called by `JSR`
- **Why.** ProDOS 8 has no "quit back to the caller", so there is no clean
  way to chain programs. One resident dispatcher that loads a tool into the
  overlay band and calls it as a subroutine is simple and fast.
- **Cost.** Only one tool is in memory at a time; switching tools reads a
  file from disk.
- **Turned down.** Chaining SYS programs through QUIT with a parameter file
  (the early design).

### 2.2 The shared runtime is a file, COBOL.LIB, with a frozen jump table
- **Why.** Every tool and every compiled program uses the same screen, file,
  number and record code. One copy at `$3000`, reached through a jump table
  whose base never moves, means a compiled program keeps working when the
  library is rebuilt. New services go on the end of the table.
- **Cost.** The table can never be reordered, and the library is now nearly
  full (18 bytes left), so new runtime code goes on the aux card instead.

### 2.3 The auxiliary language card holds code, behind a gate
- **Why.** The aux card's 16K at `$D000-$FFFF` was unused. BCD arithmetic,
  PICTURE editing, the error messages, the prefix table and (since
  2026-11-11) the compiler's symbol table moved there, giving main memory
  back to the programs.
- **Cost.** Every call crosses a gate (GATE.S) that swaps zero page, the
  stack and the card in and out: about 200 cycles a call. Code up there may
  not call ProDOS or the ROM, and anything a caller reads afterwards has to
  be left in main memory. The symbol table's code must also sit above
  `$E000`, because it switches the card's `$D000` bank to reach the names.
- **Turned down.** Running code from the 48K auxiliary bank through the
  firmware's XFER; that bank holds data only.

### 2.4 The source lives in auxiliary memory as fixed 80-byte records
- **Why.** EDIT and the compiler share it with no disk in between: compiling
  needs no disk once the source is loaded, and a syntax error costs nothing
  to run again. Fixed records make line *n* a multiply, not a search.
- **Cost.** A short line still costs 80 bytes. EDIT puts 512 records in a
  64K bank, so a program is capped at 512 lines on a plain 128K machine
  (each RamWorks bank adds 512 more).
- **Turned down.** Compressed or variable-length lines (slower to edit and
  to address).

### 2.5 Compile-time tables borrow memory nothing is using at that moment
- **Why.** While the compiler runs, nothing displays text page 2, opens a
  second file, or catalogues a disk. So:
  - the descriptors (128 x 8 bytes) are built on text page 2, `$0800-$0BFF`;
  - the literal pool (2,048 bytes) is in the second and third ProDOS file
    buffers, `$B400-$BBFF`;
  - a COPY book's lines go into the aux records after the program's.
- **Cost.** Each borrow is an invariant someone must not break later. They
  are written down in CMPCON.S and MEMMAP.txt for that reason.

---

## 3. The compiler

### 3.1 Compile to p-code, run it on an interpreter
- **Why.** On a machine this size the deciding argument is object size: a
  compiled program has to fit beside its own data, and p-code is far
  smaller than 65C02 code for the same statements. A much simpler code
  generator is the second prize. Prior art: UCSD Pascal, Abacus COBOL 64.
- **Cost.** Programs run slower than native code would. The interpreter
  spends most of its time on the screen and the disk, so for business
  programs it rarely shows.

### 3.2 Two passes, which are really one read split in two
- **Why.** The whole compiler does not fit in memory at once. Pass one reads
  everything up to `PROCEDURE DIVISION` (the data); pass two carries on from
  that line and writes the object. Each pass is an overlay; what pass two
  needs from pass one survives in memory the menu does not touch.
- **Cost.** The `PROCEDURE DIVISION` header has to be the last thing on its
  line, because pass two resumes at the *next* line.
- **Turned down.** Two reads of the PROCEDURE DIVISION (two parsers that
  must agree). Forward references are handled the way one-pass assemblers
  do it: a chain of fix-ups through the code, patched when the paragraph is
  found.

### 3.3 No third pass; stream the menu file instead (user, 2026-11-11)
- **The problem.** Pass two had 608 bytes left, and every remaining COBOL
  feature lands in pass two.
- **Options weighed.**
  - A third pass that only writes the object file: about 400 bytes freed,
    one more overlay load per compile.
  - A lexing pass that turns the source into tokens first: about 1.4K freed
    from both passes, but the tokens would need aux memory that the source
    already uses, roughly halving the longest program on a 128K machine.
  - Loading statement parsers on demand: too slow from a floppy.
- **Chosen.** `ACCEPT ... FROM MENU` used to load the whole `.MNU` into a 2K
  buffer at `$9C00`, and that buffer was what capped pass two. It now reads
  the file 81 bytes at a time and emits as it goes. Pass two can grow to
  `$A500`: 2,867 bytes free, with no extra pass and no slower compiles.

### 3.4 The first error stops the compile
- **Why.** Recovering from an error and carrying on means guessing what the
  programmer meant, and that guessing costs code the compiler cannot spare.
- **Cost.** One error at a time. Each message names the line, and an error
  inside a COPY book names the book's line as well.

### 3.5 Names: from 10 characters and 64, to 30 and 128 (user, 2026-11-11)
- **The principle.** A name exists only while compiling. The finished
  program refers to every item by number; no name is in the object. So a
  long name costs the running program nothing, and the limit is purely
  where the compiler can keep its table.
- **Before.** 64 names of 10 characters, 16 bytes an entry, in the 1K at
  `$1000` that both passes could reach. Names were compared on their first
  10 characters, and two that agreed there were reported as a duplicate,
  never silently merged.
- **Now.** 30 characters (the COBOL standard's maximum; the user chose 30
  over 32), all significant, and 128 names. The table moved to the aux
  card: the names in the card's spare `$D000` bank, the rest in arrays
  beside the code. A name longer than 30 is refused (error 48), never cut
  short. Lookup stays linear: 128 names is still nothing.
- **Bonus.** The lookup code left both passes, which gave pass two back 112
  bytes.

### 3.6 128 data items
- **Why.** Each item needs an 8-byte descriptor in the object, which the
  interpreter uses at run time. The descriptors took 512 bytes of text page
  2; once the literal pool left that page they could have all of it.
- **Cost.** Unlike names, items do cost the running program: 128 items is
  1K of the roughly 8K a program and its data share.

### 3.7 Numbers are 14-digit BCD
- **Why.** Business arithmetic must be exact to the cent. BCD avoids the
  binary fractions that make 0.10 inexact.
- **Cost.** Every numeric item and every numeric literal is a 9-byte NUM8
  cell, so 2,048 bytes of literal pool hold about 220 numeric literals.

### 3.8 A full stop closes every open IF (COBOL-74 style)
- **Why.** It matches how most older COBOL is written, and it costs nothing
  to support beside `END-IF`.
- **Cost.** A stray full stop inside an IF ends it early, which is standard
  but surprises newcomers. An IF, inline PERFORM or EVALUATE still open at a
  paragraph or the end is an error.

### 3.9 ON SIZE ERROR with no clause stops the run (user)
- **Why.** A result that does not fit its PICTURE is wrong money. Stopping
  is safer than printing a truncated figure.
- **Cost.** Stricter than the standard, which leaves the result undefined.

---

### 3.10 A program and its data must fit in 7,680 bytes, checked twice (2026-11-12)
- **The problem.** A compiled program is loaded at `$9200` and the VM puts
  WORKING-STORAGE straight after the code. The first ProDOS file buffer
  starts at `$B000`. Nothing checked that the two stayed apart, so a large
  enough program ran with its data on top of the buffers and gave no error.
  The 2,048-byte literal pool and 128 items made this more likely.
- **Chosen.** Pass two adds up the header, descriptors, literal pool, code and
  data, and refuses anything over 7,680 bytes: error 49, PROGRAM AND DATA OVER
  7,680 BYTES. The VM checks again before it runs anything ("Program too big
  to run"), for objects built before the check existed.
- **Cost.** About 80 bytes in pass two and 30 in the VM.
- **Turned down.** Moving the file buffers or the object. Every address there
  is already spoken for; the limit is real, and the fix is to report it.

### 3.11 A word pass one does not know is an error, not skipped (2026-11-12)
- **The problem.** Pass one used to skip any word it did not recognise. That
  kept the sample programs compiling, but it also let `LINKAGE SECTION`,
  `ORGANIZATION INDEXED`, `RECORD KEY`, `COMP-1`, `JUSTIFIED RIGHT`,
  `BLANK WHEN ZERO`, `CURRENCY SIGN` and level 66 compile. The program then
  did something other than what it said, and nothing told the student.
- **Chosen.** Every place pass one reads words now has a list of the words it
  takes. Anything else is error 50, NOT PART OF THIS COBOL, at its line. The
  lists are in `CMPENV.S`, with a comment saying why each word is taken or
  left out.
- **Kept, because they change nothing here.** `COMP-3`, `BINARY`, `COMP-4` and
  the rest of the COMP family (every number is a NUM8 cell anyway); `USAGE`,
  `DISPLAY`, `SIGN ... SEPARATE`, `SYNC`; FD clauses such as `LABEL RECORDS`
  and `RECORD CONTAINS`; `SOURCE-COMPUTER` and `OBJECT-COMPUTER`.
- **Refused for now, wanted later.** `CURRENCY SIGN` and `DECIMAL-POINT IS
  COMMA`. Accepting them before they work would print dollars and points in a
  program that asked for pounds and commas.
- **The IDENTIFICATION DIVISION stays free text.** Everything in it is skipped,
  numbers included, until `ENVIRONMENT DIVISION` or `DATA DIVISION`.
- **Bugs this found.** A date in the IDENTIFICATION DIVISION was read as a
  level number: `DATE-WRITTEN. 11 NOV 2026.` made an item called NOV at
  level 11. The count in `RECORD CONTAINS 40 CHARACTERS` became a level 40.
  SELECT knew its words by first letter and length, so `ACCESS` was read as
  `ASSIGN` and `RECORD KEY` as the relative key. Key and status names were
  still cut to 10 characters after names went to 30.

### 3.12 UPPERCASE ONLY is the default; ANYCASE is asked for (user, 2026-11-12)
- **What it controls.** What ACCEPT does with a letter the operator types. It
  does not affect the source: keywords and names are folded to capitals as
  they always were, and text in quotes is kept as written.
- **Written.** In the ENVIRONMENT DIVISION, normally under `SPECIAL-NAMES`:
  `UPPERCASE ONLY.` or `ANYCASE.`, with `INPUT`, `CASE` and `IS` allowed
  as noise words (`INPUT CASE IS ANYCASE.`).
- **The default is UPPERCASE ONLY (user).** This matches the feel of classic
  Apple II programs, and `IF ANSWER = "Y"` works whatever the operator types.
  ANYCASE keeps input exactly as typed.
- **How.** A new p-code instruction, `$8F CASE`, sets a flag in the VM. The
  VM starts every run at UPPERCASE ONLY, so only ANYCASE has to be compiled
  in; writing UPPERCASE ONLY emits it anyway, so the object matches the
  source. All three ACCEPT forms follow the flag: the console line, the field
  at `AT LINE / COLUMN`, and `FROM KEY`. `FROM MENU` always matches keys
  without regard to case.
- **Cost.** The library had 18 bytes free and this took 17. CONGETLN uses bit 7
  of its length byte to mean "fold". Every existing caller passes 80 or less,
  so none of them changes, but a console `ACCEPT` now reads at most 127
  characters. To save two bytes, the fold also turns `{|}~` into `[]^`, as
  on an Apple II with no lower case.

## 4. COPY (2026-11-11)

### 4.1 The lexer carries COPY out; neither pass knows it exists
- **Why.** Done in the lexer, both passes get it with no parser changes at
  all.
- **Cost.** About 790 bytes in each pass's lexer, against the 250 first
  estimated: the open, staging the book into aux memory, the `.SNP` pieces,
  the library search and five error messages.

### 4.2 The book is copied into aux memory and the file closed at once
- **Why.** Nothing stays open while the parser works, so a statement inside
  a book that needs a file of its own (a menu) still has the file buffer.
- **Cost.** A book uses aux records after the program's; a very large
  program plus a large book can run out (error 46).

### 4.3 One deep, and COPY ends its line
- **Why.** Nesting would need another place to keep a position, and the
  books FORMAT and REPORT write never contain COPY.
- **Cost.** A copybook may not contain COPY (error 45), and anything after
  the full stop on a COPY line is ignored.

### 4.4 A `.SNP` is copied by division (user)
- **Why.** FORMAT, REPORT and the procedure library write one `.SNP` in
  pieces (notes, then data, then paragraphs), the same pieces the editor's
  PLACE uses. Taking the data in the DATA DIVISION and the paragraphs in
  the PROCEDURE DIVISION lets the same file serve both.
- **Cost.** It is not standard COBOL: the same `COPY CUSTSCR.` is written
  twice and does different things in each place. A file with no lone `*`
  line is copied whole, as the standard does.
- **Turned down.** Copying the whole file always, which would have needed
  FORMAT and REPORT to export two files each.

### 4.5 A bare name looks in `0/`, then `*/PROCS/` (user)
- **Why.** `COPY DATES.` should find the procedure library without a path.
- **Cost.** A program's own `DATES.SNP` hides the library's.

### 4.6 `OF` / `IN` library and `REPLACING` are refused
- **Why.** A prefix name or a path does the job of `OF`, and `REPLACING`
  only pays when one book is copied twice under different names, which a
  generated screen or report never is.
- **Cost.** Error 44 for either. They can be added if a real program needs
  them.

---

## 5. Menus (2026-11-11)

### 5.1 FORMAT designs them and saves a `.MNU` (user)
- **Why.** The user wanted menus drawn the way forms are, saved as their own
  file type so the compiler knows one when it sees it, and optionally
  centred on the screen.
- **Cost.** Room in FORMAT, which now has 251 bytes left.

### 5.2 The menu is compiled into the program (user)
- **Why.** `ACCEPT x FROM MENU "MAIN"` reads `MAIN.MNU` at compile time, so
  the finished program needs no file to show it and a turnkey disk carries
  nothing extra.
- **Cost.** Changing a menu means recompiling.

### 5.3 The keys come from the text (user)
- **Why.** A line written `1) Add a contact` answers to `1`; `Q) Quit`
  answers to `Q`. Nothing to set up separately.
- **Cost.** Two lines with the same key can't be told apart, so FORMAT
  refuses the second (`Key already used`), and the compiler refuses a menu
  file that has one (error 42), since a `.MNU` can come from anywhere.

---

## 6. Files, prefixes and settings

### 6.1 The suffix stays in the ProDOS name (2026-11-07)
- **Why.** The type was first carried only in ProDOS's type byte, so
  `LEADS.COB`, `LEADS.OBJ` and `LEADS.DAT` were all the file `LEADS`, and
  running a sample overwrote its own source. ProDOS cannot hold two files
  of one name in a directory.
- **Cost.** Names lose four of ProDOS's fifteen characters to the suffix.

### 6.2 Relative files only, searched in order
- **Why.** Fixed-length records addressed by number are simple and fast on a
  floppy. Indexed files (ISAM, B-trees) were deferred to an advanced
  chapter.
- **Cost.** No `INDEXED` files; a search reads records in order.

### 6.3 Two files open at once
- **Why.** Each open ProDOS file needs a 1K buffer in main memory, and the
  system keeps three: two for a program's own files (RECMAN), and one for
  the system, so a program with two files open can still list a directory
  or load a query.
- **Cost.** A program that needs three files must close one first.

### 6.4 Prefixes in the ProDOS 16 style (user)
- **Why.** `*/` the boot directory, `0/` the program's directory, `1/`-`9/`
  the program's data directories, so a program never hard-codes a disk
  name.
- **Cost.** ProDOS 8 knows only one prefix, so the other ten are kept by
  this system (in the aux card) and expanded in every file name it handles.
  Prefixes a program sets last for the session; Utilities saves them.

### 6.5 `*/` cannot be changed (user)
- **Why.** The system loads its own overlays from `*/`; moving it would leave
  it unable to find itself.

### 6.6 The Utilities overlay is a file called UTILITIES
- **Why.** It moved out of COBOL.SYSTEM to make room, and the obvious name,
  `UTIL`, was already a directory on the disk.

---

## 7. The screen and the printer

### 7.1 The screen can stand in for the printer (user)
- **Why.** `SET PRINTER TO SCREEN` lets a program show a report a page at a
  time with the same code that prints it, switched at run time.
- **Cost.** Blank lines are held back and dropped at a new page, so a report
  laid out for paper looks right on the screen.

---

## 8. The toolchain and how it was tested

### 8.1 Merlin 8 is the assembler of record; Merlin32 stands in
- **Why.** The book's readers will use Merlin 8 on the machine. Merlin32 on
  the PC builds the same source in seconds, and its objects have matched
  Merlin 8's byte for byte every time they were compared.
- **Cost.** The source obeys Merlin 8's limits, which shape the code:
  - lines kept to 60 columns (Merlin 8 rejects long operands);
  - every PUT file under 24K, which is why several modules are split into
    numbered pieces (CMPPROC, CMPPROC2, CMPPROC3, CMPPROC4);
  - no forward-referenced EQUs (they assemble to garbage silently);
  - no `#'a'` constants (the editor upper-cases them), so hex is used;
  - no label as a `DS` fill value.
- **Decided (user, 2026-11-11).** The Merlin 8 builds for the book wait
  until the system is complete; Merlin32 plus the emulator verify it
  meanwhile.

### 8.2 Testing by driving the emulator
- **Why.** Every change is assembled, copied onto the disk image, and run in
  AppleWin by script, with screenshots compared against expected results
  (`tools/emu/`). Most bugs since 2026-11-07 were found this way.
- **Static checks** run on every build: sizes against ceilings, branch range,
  undefined names, registers used after a library call that does not keep
  them, branches into subroutines, and Merlin 8's forward-reference rules.

### 8.3 Documentation waits for the system (user, 2026-11-11)
- No more reference-manual chapters until the system is complete; the user
  will write the tutorial.
- **Gather, don't write (user, 2026-11-20).** `MANUALS-MAP.md` maps every
  planned chapter of the tutorial, the user's manual and the reference manual
  to the files that feed it, and lists the material that exists only in the
  source (the error list in `ERRMSG.S`, the run-time stops in `VMTAIL.S`).
  It writes no chapter text, so §8.3 stands.
- **Cost.** The map goes stale as the system grows; its line numbers are a
  snapshot. The split of `MANUAL/` into a user's manual (Ch 1, 2, 7, 8) and a
  reference manual (Ch 3–6, appendices) is shown, not decided.
- **A generated reference page (user, 2026-11-22).** `REFERENCE.html` is one
  long page in the shape of the GnuCOBOL Programmer's Guide, built by
  `node tools/refpage.js`. It holds only what can be generated: QUICKREF as
  the language chapters, and appendices read out of the source — the limits
  (each from its EQU, with file:line), compiler errors 1–51 (`ERRMSG.S`, with
  the test that raises each), the run-time messages (`VMTAIL.S`, with every
  place that raises them) and the ProDOS error codes. The statement entries
  (general format, rules, a tested example per verb) are a placeholder that
  cites this section. **Why:** these were MANUALS-MAP §4 gaps 1–3, and a
  table read from the source cannot drift from it. **Cost:** a missing
  symbol shows as a red "?" and a warning, not a failed build; the "when"
  line for each run-time message is written in `refpage.js` and must follow
  the interpreter by hand. **Turned down:** writing the statement entries
  now (§8.3), and copying the GnuCOBOL guide's text (theirs; only the shape
  is borrowed).

### 8.4 A deleted record cannot be rewritten or deleted (2026-11-20)
- **Decided.** `REWRITE` or `DELETE` of a record whose first byte is the
  `$FF` deletion mark is FILE STATUS `"23"` and takes `INVALID KEY`, as the
  standard says and as `READ` already did (FIXLIST A20). RECMAN reads one
  byte (`RMGONE`) before it writes.
- **Why.** Before, REWRITE wrote straight over the mark and so un-deleted the
  record with a `"00"`; a program that tested INVALID KEY to mean "not on
  file" was told the opposite.
- **Cost.** One extra ProDOS READ (one byte) and SET_MARK per REWRITE and
  DELETE. 36 bytes of COBOL.LIB, paid for by sharing the one-byte MLI block
  with DELETE (`RM1BYT`); 22 bytes remain below `$5FFF`.
- **Turned down.** Letting REWRITE revive a deleted record, as a cheap
  "undelete": it is not standard, and WRITE to that key already does it.

### 8.5 Groups nest sixteen deep; a seventeenth is error 51 (2026-11-22)
- **Decided.** A 17th group open at once is compile error 51, OVER 16
  GROUP LEVELS NESTED, at its own line (`DDPUSH`, CMPDATA.S; FIXLIST A21).
  It is a new number rather than error 8 or 33, whose texts would point the
  programmer at the wrong thing.
- **Why.** The push used to be skipped without a word: the group was never
  measured, kept a length of 0, and showed as nothing - a wrong result with
  no error, the class this system exists to not have.
- **Cost.** 6 bytes of COMPILE1 and a 28-byte message in COBOL.AUX (4,113
  spare). Every error list that said 1–50 is now 1–51.
- **Turned down.** A deeper stack, to the 49 levels the standard allows: it
  lives in 80 bytes of OVLWORK with PDPNAM straight after it, and sixteen
  nested groups is far past any record a program here will describe.

### 8.6 ASSIGN TO a data name (user, 2026-11-22)
- **Decided (user).** `SELECT f ASSIGN TO WS-NAME` names the file by a data
  item, read at every `OPEN`, so one program can keep one database for the
  east coast and one for the west (the user's example). The quoted form
  stays; `TO` is optional.
- **How.** The compiler parks the name as text beside the key and status
  (a third slot, CMPFILE.S) and FCRES makes it an item number; FLFLG bit 2
  becomes bit 2 of OPEN's ctl byte, which was unused. VMFILE then copies the
  item into a 65-byte buffer with the trailing spaces off and the letters
  upper-cased, and hands RECMAN that as the length-prefixed name a literal
  would have been. Prefixes (`1/EAST.DAT`) work as before.
- **Also refused now.** An undeclared ASSIGN name is error 15; a `SELECT`
  with no `ASSIGN` is error 18. Both used to compile and fail at run time
  with `"42"` (FIXLIST A24).
- **Cost.** VM +158 bytes, COMPILE1 +169 (60 of them the third name slot),
  COMPILE2 +11. No new opcode. A numeric item as the name is not refused;
  it would open whatever its eight bytes spell.
- **Turned down.** Choosing the folder only (`SET PREFIX` with a fixed
  name): it works today, but every database needs a folder made outside
  COBOL. And `ASSIGN USING`, a vendor spelling of the same thing.
- **CMPDATA.S was split** the same day: FILE-CONTROL went to CMPFILE.S,
  because this and the A21 notes took CMPDATA.S past Merlin 8's 24K
  PUT-file limit (check.js warned). Nothing in the moved code changed.

### 8.7 Every operand of DISPLAY ... UPON PRINTER goes to the printer (2026-11-22)
- **Decided.** Two opcodes, `$97 DISPPN` and `$98 DISPPLN`: an item or a
  literal to the printer without ending the line. The compiler still emits
  the screen forms first, because it meets `UPON` only after the operands,
  and patches them in place when it does - they are the same three bytes
  (FIXLIST A22).
- **Why.** Before, only the last operand reached the printer and the rest
  went to the screen. `SALESDB` option 5 showed it; REPORT's code prints one
  item per DISPLAY and never did.
- **Cost.** COMPILE2 +142 bytes, VM +148; at most sixteen operands before
  the last, and more is error 13 rather than a line split between screen and
  paper. Under `SET PRINTER TO SCREEN` a line of several operands is never
  held back as blank, even if every operand is spaces; the hold is for the
  one-item blank lines REPORT pads its pages with.
- **Turned down.** Reading ahead for `UPON` before emitting anything: the
  lexer hands back one token, not a statement.

### 8.8 Room for bigger programs (user, 2026-11-22)
- **Decided (user: "we need space for our users").** Two changes, both
  invisible to a program:
  1. **Programs load at `$8000`, not `$9200`.** The interpreter is 7,051
     bytes and ends at `$7B8A`; the 5.7K above it was unused. Object and
     WORKING-STORAGE together may now be **12,288 bytes** (was 7,680);
     error 49's text says so. Objects already on a disk run unchanged:
     nothing in one holds an address (PCODE.md 2).
  2. **The compiler builds the p-code in auxiliary memory**, at `$AC00-$BEFF`
     in bank 0: **4,864 bytes** of code (was 2,816 at `$A500` in main). The
     source's 512 records of 80 bytes end at `$AC00`, and QUERY's cursor
     uses the top of the bank only while a program runs. Every write, patch
     and read goes through EMXMOV (CMPEMIT.S) and the library's AXPUT/AXGET;
     the object writer and the DISPLAY ... AT shift copy through `$A500`,
     which is now a staging area and room for COMPILE2 to grow.
- **Why.** SALESDB, a seven-item menu program, filled the old code buffer
  four lines from the end. The limits came from where things sat in main
  memory, not from the machine.
- **Cost.** The interpreter has 1,141 bytes left to grow below `$8000`
  (it had 5.7K, most of it never going to be used). Each byte the compiler
  emits is one AUXMOVE, about two hundred cycles: a 4K program costs about a
  second more to compile. The literal pool (2,048) and the descriptors (128
  items) are unchanged and are now the next limits a big program meets,
  with the source itself: 512 lines on a 128K machine.
- **Not broken.** MEMMAP's "aux holds data, never code": the code in aux is
  data while it is being compiled; nothing ever runs from aux.
- **Turned down.** Paging p-code from aux at run time (MEMMAP, decision 7).
  Chaining programs is the answer past 12K, and is not decided.

### 8.9 The missing keywords, in three batches (user, 2026-11-22)
- **Decided (user).** Build the keywords QUICKREF marks ✘ that are not
  excluded on purpose - **all three batches, one batch at a time**, "so we
  don't break something then have to figure out how to fix it". Each batch
  is built, tested in AppleWin with its own programs, regression-run and
  baselined before the next one starts.
  1. `JUSTIFIED RIGHT`, `BLANK WHEN ZERO`, `CURRENCY SIGN IS`,
     `DECIMAL-POINT IS COMMA`, `MOVE ALL`, `INITIALIZE`, `SET ... TO TRUE`,
     `NOT AT END` / `NOT INVALID KEY` / `NOT ON SIZE ERROR`, `ACCEPT ...
     FROM DAY`, `GO TO ... DEPENDING ON`, `PERFORM VARYING ... AFTER`,
     `EVALUATE` `THRU` / `ALSO`, 88s with several values or `THRU`.
  2. `STRING`, `UNSTRING`, `INSPECT` (built second: the biggest gain).
  3. `CRT STATUS`, `ACCEPT ... ON EXCEPTION`, continuation lines and
     literals over 40, `CLASS`, `COPY ... REPLACING`, `START`'s relation.
- **Stays out, on purpose:** `ALTER`, debug declaratives, segmentation,
  `COMP-1`/`COMP-2`, `LINKAGE`/`CALL`, the `SORT`/`MERGE` verbs,
  `SCREEN SECTION`, Report Writer, `ORGANIZATION INDEXED`.
- **Where the code goes.** New run-time code on the aux card (about 4K
  free) through the gate, as BCD and PICTURE are; VM has 1,141 bytes and
  COBOL.LIB 22. If batch 2 does not fit, RUNBASE moves up a page or two.
- **Order.** After the size work (§8.8) is tested and the customer/ledger
  example is built.

### 8.10 Bad file names are refused, not converted (user, 2026-11-22)
- **Decided (user: "Check and refuse").** A name that breaks ProDOS's rules -
  each part 1-15 characters, starting with a letter, then letters, digits
  and periods; 64 characters in all - is refused with a clear answer:
  FILE STATUS **"31"** ("bad file name", GnuCOBOL's code for an
  inconsistent file name) in a program, and **"Bad file name"** in the tools.
  Until now ProDOS's own `$40` came back as "30" on OPEN OUTPUT, as a wrong
  "35" (not on the disk) on OPEN INPUT and I-O, and as "ProDOS error $40" in
  the tools.
- **Turned down: converting the name** (`MY DATABASE!.DAT` to
  `MY.DATABASE..DAT`). Two names can become one file (`EAST COAST` and
  `EAST!COAST`), and a leading digit or a sixteenth character cannot be
  fixed by swapping characters. A program that wants to convert does it
  where the user can see it - `INSPECT ... REPLACING` once keyword batch 2
  is built.
- **Also:** a pathname over 64 characters is cut short today (PREFIX.S
  PXBLD) and could open a different file; it becomes a bad name too.
- **Order.** Built and tested on its own, after the size work (§8.8) passes
  and before the customer/ledger example.
- **Built 2026-11-22.** The check is in ONE place, the prefix service's
  EXPAND (PREFIX.S PXCHK), which every load, save and OPEN already goes
  through. A bad name goes on to ProDOS as `!`, which it can only refuse
  (`$40`), and the public byte NAMBAD (`$0E7C`) is set. RECMAN turns `$40`
  into "31"; EDIT, Utilities and RUN turn it into "Bad file name"; FORMAT,
  QUERY and REPORT, whose messages are fixed text, read NAMBAD. Chosen over
  a check at every prompt because the suffix (.DCT, .OBJ) is added after
  the prompt, and over following ProDOS's error code through each tool
  because several of them no longer hold it when they report.
- **Over 64 is refused in three places:** PXBLD (an expanded name),
  VMFILE's VFNAM (an `ASSIGN TO` item, which was cut to 64 BEFORE its
  spaces were trimmed) and SET PREFIX (Utilities says "Bad file name"; a
  program's `SET PREFIX` is left unchanged, as before - it has no status).
- **A prefix that is not set** (`2/X.DAT` with 2/ empty) is a bad name
  too, as ProDOS's `$40` already made it.
- **Not changed:** FISFX still shortens a name to make room for its
  suffix (FORMAT's `ABCDEFGHIJKLMN` saves as `ABCDEFGHIJK.DCT`) - that is
  the tools choosing the file's name, not a mend of a bad one.
- Tests: `progs/badnm.cob` (B1-B10) and `badnames.ps1` (every tool).

### 8.11 An ACCEPT into a file name takes 64 characters and warns (user, 2026-11-22)

Built 2026-11-22 at the user's request; tested and deployed 2026-11-25
(8.19).
- **What it does:** an `ACCEPT` into an item that a `SELECT` names in
  `ASSIGN TO` takes at most 64 characters, ProDOS's whole pathname,
  however wide the item. It beeps on each of the last seven, so the
  operator hears the name getting long. At 64 the keys stop taking;
  RETURN, ESC and DELETE still work. A narrower item keeps its own
  width, and the beep is on its last seven. `ACCEPT ... AT` gets the
  64 cap but no beep. Any other `ACCEPT` is unchanged.
- **The trigger is the `ASSIGN TO` item (my choice).** The compiler
  knows which items name files, so the program needs no new syntax.
- **How:**
  - the compiler puts a new opcode, `$99 FNAME`, in front of such an
    `ACCEPT` (CMPPROC4 `PDAFN`);
  - the VM takes it at the start of both ACCEPT handlers and clears it,
    so it can't be left over for a later ACCEPT;
  - CONGETLN beeps past `CGWARN` (`$0E7D`), which the VM sets for the
    one line and clears after.
- **Changed:** CONSOLE.S, EQUATES2.S, VMSCRN.S, VMTAIL.S, CMPCON.S,
  CMPPROC4.S, `tools/pdis.js` and PCODE.md. COBOL.LIB has 2 bytes left
  below `$6000`.
- **The test** (`progs/fnacc.cob`, on `COBOL32.po`, 2026-11-25):
  - 70 characters typed into a file name kept the first 64;
  - 70 typed into another item kept all 70;
  - `3/FN3.DAT`, a prefix name, opened with "00";
  - `/cobol/fn3.dat`, a full path in lower case, read back "00 HELLO";
  - `9/X.DAT`, an unset prefix, gave "31" (8.10).

  **The beep was not heard:** the test reads the screen.
- **Found at the deploy, fixed the same day (the user's yes): `CGWARN`
  was not cleared when a run started.**
  - `VFINIT` cleared the record-manager slots `$0E50`–`$0E6F` but not
    `$0E7D`, and a plain ACCEPT leaves the flag as it finds it. So until
    the first file-name ACCEPT, a leftover value there made a plain
    ACCEPT beep on its last characters. It was only a beep; the cap is
    set separately each time.
  - `VFINIT` now starts with `STZ CGWARN` (VMLOOP.S), and VM is 3 bytes
    longer, with 1,065 to spare. VMLOOP.S is identical in both trees,
    and both builds' VM objects are the same.
  - It was deployed with `deploy.ps1 -Src VMLOOP -Obj VM`. The
    `COBOL32.po` test of 8.19 was run again with the same results, and
    both 800K disks were rebuilt. No test can hear the beep, so the
    clear is proved by the code: VMCORE calls `VFINIT` before every run.

### 8.12 An offshoot on an OS of our own (user, 2026-11-22)

The user wants a COBOL offshoot running on our own OS in the language
card, the way ProDOS sits there. The user chose a new small kernel
(not SWA), ProDOS-format volumes, a fork in `P:\COBOLOS`, and to
design it now. The kernel supplies the 16 ProDOS calls this system
makes, with ProDOS's numbers, parameter blocks and error codes, so
these binaries run on it unchanged. This tree stays the ProDOS build.
The plan is `P:\COBOLOS\DESIGN.md`; its decisions are logged in
`P:\COBOLOS\DECISIONS.md`.

### 8.13 This build refuses to start under COBOL.OS (user, 2026-11-24)

The user decided on two builds of COBOL: this one for ProDOS, and the
one in `P:\COBOLOS\cobol` for COBOL.OS. Each refuses to run on the
other system. The user's reason: once COBOL ships with its own OS,
someone will start it under the wrong one, and a build that expects
the other system overwrites part of it. This build keeps ERRBUF and
the prefixes at `$BD00`, and that is COBOL.OS's block buffer.

- **The test:** COLD's first instruction reads `$BFFF`, the kernel
  version byte. It is small under ProDOS (`$24` for 2.4.x) and `$C0`
  or more under COBOL.OS. If it is `$C0` or more, MERRQ prints two
  lines, waits for a key and QUITs:
  - "This COBOL needs ProDOS, not COBOL.OS."
  - "Start it from ProDOS - press a key"
- **What changed:** SYSBOOT.S and EQUATES2.S (`KVERS EQU $BFFF`).
  Only COBOL.SYSTEM changed, from 2,201 to 2,293 bytes.
- **The COBOL.OS build** has the mirror-image test (its DECISIONS
  6.1, 6.7).
- **Deployed 2026-11-25 (8.19)**, inside the same COBOL.SYSTEM as
  8.17.
- **Tested 2026-11-24/25:** it refuses on COBOL.OS disks, on 32 MB and
  on 800K (COBOLOS DECISIONS 6.14, 6.15), and it lets the ProDOS build
  start on `COBOL32.po`.


### 8.14 DELETE erases in every one-line input (user, 2026-11-24)

EDIT always took DELETE (`$7F`) as erase-left. The five routines
that read one typed line threw it away:
- `TDGETLN` (`GETLN80`);
- `CONGETLN`;
- `DSACC`;
- SCRINP's `EDITFLD`;
- PROMPT's `LINEIN`.

The //e's DELETE key is where a typist reaches to fix a slip. The
user asked for it to erase there too, the same as the left arrow, in
both builds.

- **The change costs no bytes.** Each routine has the key at seven
  bits before it tests, so its `CMP #$7F / BCS ignore` was only ever
  true for DELETE. That `BCS ignore` is now `BEQ erase`.
  - Two bytes change at each of seven places: four in COBOL.LIB,
    and PROMPT's copy in FORMAT, QUERY and REPORT.
  - Every object keeps its size, and LIB still ends below `$6000`.
- **Why not a separate test for `$7F`.** Adding `CMP #$7F / BEQ` to
  each routine was tried first, in the COBOL.OS build. It put LIB 15
  bytes into `LOWBASE`.
- **The COBOL.OS build** made the same change first (its DECISIONS
  6.12). These five source files are now identical in both trees.
- **Deployed and taken back the same day.** `deploy.ps1 -Src TEXTDRV,
  CONSOLE,DSCREEN,SCRINP,PROMPT -Obj LIB,FORMAT,QUERY,REPORT` put it on
  `COBOL32.po`. FORMAT, QUERY and REPORT differed from the disk only by
  the DELETE bytes. COBOL.LIB did not: it also carried 8.11's CGWARN
  beep in CONGETLN, whose VM half was not on the disk. Nothing zeroes
  `$0E7D` at start-up, so a plain ACCEPT could have beeped at random.
  - At the user's word the disk was restored from
    `COBOL32.before-delete.po`, and it is byte-identical to the disk
    before the deploy.
  - **DELETE goes onto the disk with 8.11**, once `progs/fnacc.cob`
    has tested it. That deploy is 8.11's list plus
    `-Src TEXTDRV,DSCREEN,SCRINP,PROMPT -Obj FORMAT,QUERY,REPORT`.
  - The lesson: before deploying LIB, compare the disk's COBOL.LIB
    with the build from before the change. If they differ, the build
    is carrying something else.
- **Deployed with 8.11 on 2026-11-25 (8.19)**, and run under ProDOS on
  `COBOL32.po`. DELETE erased in FORMAT, at Utilities' "Rename which?",
  and in both kinds of ACCEPT.

### 8.15 Command letters are folded everywhere (user, 2026-11-24)

KEYS.md §9 was rewritten from the code. That showed five places that
tested a command letter without folding it to a capital, so with Caps
Lock up they did nothing:
- PROMPT's `LINEIN` command walk: all of FORMAT's Open-Apple commands.
- `LINEIN`'s SA-D and SA-C.
- FORMAT's field-type answer, A/X/N/B, and its SA-D.
- REPORT's OA-G, OA-A and OA-D. Its other letters were already folded.

Most dispatchers already folded with `AND #$DF`. The user said fix them.

- **The change:**
  - **`LINEIN`** folds the letter into `CMDCH` and walks `CMDLIST` against
    that. The old `LDA CHKEY / STA CMDCH` at `LICK` goes, so the
    overlays read the capital.
  - **`LISA`** and FORMAT's **`GETTYPE`** get an `AND #$DF`. ESC is `$1B`,
    which survives it.
  - **`RPTENT`** folds once at `RPKOA`. The fold that used to sit at
    `RPKO3` is gone, so it is the same size.
- **Sizes:** FORMAT +8, QUERY +4, REPORT +4. `check.js` says they all fit;
  FORMAT has 331 bytes to spare below `$B000`. LIB and EDIT are
  unchanged.
- **The COBOL.OS build:** the same change, made there first (its
  DECISIONS 6.13). PROMPT.S, FORMATD.S and RPTENT.S are identical in
  both trees.
- **The test** is the COBOL.OS suite's `deltest.ps1` step 2b: a pasted
  lowercase `a` at FORMAT's type question must add the field.
  - **Not tested:** the lowercase Open-Apple commands. AppleWin sends
    Alt-letter as a capital while its Caps Lock is down, which is how
    the tests run.
- **Deployed 2026-11-25 (8.19).** On `COBOL32.po`, a lowercase `a` at
  FORMAT's type question added the field.

### 8.16 The system on 800K disks **(user)**

COBOLOS DECISIONS 6.14 has the detail.
- **The disk:** `COBOL800PD.po` is this build on a fresh 800K volume named
  COBOL, made by `P:\COBOLOS\tools\emu\mk800.ps1`. It has 1,329 blocks
  free. The source stays on `COBOL32.po`.
- **The test:** in AppleWin on 2026-11-24 it booted, catalogued, and ran
  FORMAT. DELETE erased in FORMAT and in an ACCEPT, and FINANCE compiled,
  ran and wrote its file.
- **8.11 was on it before it was tested.** This build's LIB and COMPILE2
  include 8.11. It has been tested and is on `COBOL32.po` since
  2026-11-25 (8.19).

### 8.17 ESC cancels a typed name **(user)**

COBOLOS DECISIONS 6.15 and 6.16 have the detail.
- **The bug:** `UNAME`, in both `SYSUTIL.S` and `UTILD.S`, tested only
  whether anything was typed. It ignored GETLN80's C=1 for ESC, so ESC
  after a typed name acted as RETURN:
  - DELETE a file destroyed the file;
  - RENAME and COPY went on to the second name;
  - the turnkey copier went on;
  - RUN ran the program.

  It has been on `COBOL32.po` all along.
- **The fix (the user said yes, 2026-11-25):** `BCS UNX` after
  `JSR UPROMPT` in both copies. COBOL.SYSTEM is now 2,295 bytes and
  UTILITIES 2,778, both +2 and both under their ceilings.
- **The test:** on `COBOL800PD.po`, ESC kept the file in DELETE, left
  RENAME and RUN without going on, and RETURN still deleted.
- **Deployed 2026-11-25 (8.19).** On `COBOL32.po`, ESC at "Rename
  which?" went back to Utilities without asking "New name?".

### 8.18 On GitHub as JohnSnape/apple2-cobol **(user)**

The user asked on 2026-11-25 for this tree to go on GitHub, as SP COBOL
had, and made these four calls:
- **Only this tree.** COBOL.OS was to stay private for now. **Changed
  the same day:** the user asked for the kernel to have a repository of
  its own, so that others can use it in their own projects. It is
  `JohnSnape/cobol-os`, kernel only (COBOLOS DECISIONS 6.17). The
  COBOL.OS build of this system is still not published.
- **Code and manuals only.** The source, the tools, `MANUAL/` and the
  design documents are public. These stay private through `.gitignore`:
  - the book: `chapters/`, `GETTING-STARTED/`, the InDesign files,
    `OUTLINE`, `CHAPTER-NOTES` and `MANUALS-MAP`;
  - the working notes `HANDOFF` and `STATUS`;
  - `BBASIC`;
  - the internal `README`.
- **No disk images.** There is no release. Anyone who wants it builds it
  and supplies ProDOS 8 themselves.
- **The licence is MIT.**

How it is set up:
- **The public README is `.github/README.md`.** GitHub shows it in place
  of the internal one, which is left alone.
- **`.gitattributes` sets `* -text`**, so every byte is kept, including
  the sample programs' CR endings.
- **These are left out too:** `build/`, the test screenshots and the
  stage folders, the root `.txt` copies (except `MEMMAP.txt`), and every
  disk image.
- **Commits are by "John Snape"**, through the GitHub noreply address,
  as for SP COBOL.
- **The folder is now a git repo**, with `main` tracking `origin`.
- **New work is not public until it is committed and pushed.** Neither
  is `COBOL32.po`.

### 8.19 Deployed: 8.11, 8.13, 8.14, 8.15 and 8.17 **(user)**

On 2026-11-25 the user said to deploy 8.11, 8.14, 8.15 and 8.17 to
`COBOL32.po`. 8.13, the start-up guard, went with them: it lives in the
same COBOL.SYSTEM as 8.17, and it had been tested.
- **Backups:**
  - `COBOL32.before-8.11.po` is the disk as it was before;
  - `deploy.ps1` also refreshed `COBOL32.backup.po`.
- **The deploy:**
  - **Sources:** `-Src VMSCRN,VMTAIL,CMPCON,CMPPROC4,EQUATES2,SYSBOOT,
    TEXTDRV,CONSOLE,DSCREEN,SCRINP,PROMPT,FORMATD,RPTENT,SYSUTIL,UTILD`.
    That is every source changed since the 8.10 deploy, checked against
    the file dates.
  - **Objects:** `-Obj LIB,VM,COMPILE2,FORMAT,QUERY,REPORT,COBOLSYS,UTIL`.
    These are the eight objects that differed from the build. COBOL.AUX,
    EDIT and COMPILE1 were already the same.
  - **Afterwards:** all eleven system files on the disk match
    `build/obj` byte for byte, and cp2's `test` finds no failures.
- **The test, in AppleWin on `COBOL32.po`:**
  - it booted to the menu, "9) Exit to ProDOS" (8.13);
  - FORMAT: "1X" then DELETE left "1" (8.14), and a lowercase "a" at the
    type question added the field (8.15);
  - Utilities 4: "SKEL.COBX" then DELETE left "SKEL.COB", and ESC
    cancelled (8.14, 8.17);
  - `caseup.cob`: DELETE in ACCEPT and ACCEPT ... AT, ending
    `C2 [ABC  ] [DEF  ] [Q]` (8.14);
  - `fnacc.cob`: everything 8.11 lists.

  The test files were deleted afterwards, leaving the disk as deployed.
- **Not run again:** the full regression (`suite.ps1`, `a26run.ps1`).
  The COBOL.OS suite ran the same sources overnight on 2026-11-24/25.

### 8.20 Records and items up to 1,024 bytes **(user)**

On 2026-11-25 the user chose this as the first thing to fix from the
list of what's missing (FIXLIST B, "16-bit item lengths"). Today a
record, a text item, a group item and a whole table are each capped at
255 bytes (error 33, FIXLIST A10).

A read-only survey of the tree on the same day found the limit in four
places, and found the file layer already 16-bit:
- **The limit is in:**
  - the compiler's length arithmetic;
  - the descriptor's one length byte (`DLEN`);
  - the VM's loops that count with Y;
  - the library's `MOVALP`, `CMPALP` and `FILLCH`, with their one-byte
    `ALEN` and `BLEN`.
- **Already 16-bit:** RECMAN's record length (`RFLEN`, the file's aux
  type), its record position (16×16 into 24 bits), the `.DCT` and `.QRY`
  formats, SCRINP and FORMAT's record total.

**The user's four calls:**
1. **The new limit is 1,024 bytes**, a fixed cap, for a record, a text
   or group item, and a whole table. Error 33 says so.
2. **VIEW and `QUERY ... OF` a file go to 1,024 too, now.** Today they
   read a record whole into a 512-byte buffer and refuse anything
   longer.
3. **A record-length mismatch is status 39 at OPEN.** Today READ moves
   the file's record length into the program's record area, so a file
   with longer records than the program declares overruns memory. OPEN
   now compares the file's record length with the program's and refuses
   with "39", as standard COBOL does.
4. **Tables are fully 16-bit:** an entry can be over 255 bytes, and
   OCCURS can be over 255, within the 1,024 total. The user accepted
   that the subscript instruction grows. Today OCCURS 300 silently
   becomes 44; that becomes either right or an error.

**My calls, for the build:**
- **The high length byte goes in the descriptor's decimals byte (`DDEC`)
  for text and group items.** They always write 0 there today, and every
  run-time reader of `DDEC` acts on a numeric item. Descriptors stay 8
  bytes, so nothing that multiplies by 8 changes, and old objects read
  as before.
  - Edited items (at most 39 bytes, and they use `DDEC`) and numeric
    items (always 8) keep a one-byte length.
  - The VM gets one type-aware "item length" routine. The compiler's
    three `DDECV` readers that can see a text or group item get a type
    guard.
- **The library routines stay compatible.** `MOVALP`, `CMPALP` and
  `FILLCH` keep their one-byte contract for every existing caller. A
  16-bit length comes in through new high bytes that each caller sets,
  or through new entry points; that is settled when it is built,
  whichever costs the 22 bytes left in COBOL.LIB least.
- **Old objects keep running if it costs little:** a new subscript
  opcode beside `$18 SUBS`, rather than a changed `$18`.
- **DISPLAY shows a long item whole**, wrapping as the console does.
  **ACCEPT keeps its caps:** 127 on the console, and the screen for
  `ACCEPT ... AT`.
- **Both builds get it.** The COBOL.OS build carries the same sources.
- **Testing:** new programs for long records, long groups, big tables,
  status 39, VIEW and QUERY on long records; then the full regression,
  on both builds. Deploying to `COBOL32.po` waits for the user's
  go-ahead.

**Built 2026-11-25:**
- **Library:**
  - `MOVALP`, `CMPALP` and `FILLCH` (BCD.S, on the aux card) walk a page at
    a time with 16-bit ends.
  - The new `ALENH`/`BLENH` (`$0E7E`/`$0E7F`) carry the high bytes, and
    the routines zero them after use. So `SELECT2`, which never sets them,
    keeps its one-byte lengths. COBOL.SYSTEM's cold start and `VFINIT`
    clear them as well.
  - BFILL with a length of 0 used to fill 256 bytes; it now fills
    nothing.
  - COBOL.LIB is unchanged in size, and the aux card grew 122 bytes.
- **Compiler:**
  - PICTURE counts and repeat counts are 16-bit, capped at 1,024. Only
    text may pass 255.
  - `DDNUM` is 16-bit, so OCCURS 300 and level 300 no longer wrap.
  - A group's high byte goes into its descriptor (`EMDLEN` takes A/X).
    `EMALLOC` adds the high byte for text and groups.
  - The table list is 6 bytes an entry, and `DDTGRW` multiplies 16 × 16
    with the 1,024 cap.
  - Subscripts emit `$19 SUBSW`.
  - `DDSCL` keeps a high byte from ever being read as a VALUE's scale.
  - Error 33 now reads "ITEM OR RECORD OVER 1024 BYTES".
- **VM:**
  - `VLN1`/`VLN2` give an item's length, and every handler that used
    `DLEN` goes through them.
  - MOVE, compare, figurative fill and INITIALIZE pass 16-bit lengths.
  - `VCLASS` gives `CLASS`, whose length is a byte in the full library,
    255 bytes at a time.
  - DISPLAY and the printer's blank test walk pages.
  - ACCEPT and the ACCEPT FROM forms fill the rest of a long item through
    `VSPRST`.
  - `$19 SUBSW` multiplies by shift and add; `$18` still runs old objects.
  - OPEN gives "39" when the record lengths differ.
  - The VM has 686 bytes to spare.
- **VIEW and `QUERY ... OF`** read a record into `RECBIG`, main text page 2
  (`$0800`–`$0BFF`), which only FORMAT's preview ever shows. In SELECT.S
  only constants changed, so COBOL.LIB is the same size.
- **Not bumped:** the object version. Old objects run unchanged, and a new
  object on an old VM stops at `$19` with "bad opcode".

**Tested 2026-11-25** on `BIGREC.po`, a copy of `COBOL32.po` with this build
(scratchpad `bigtest.ps1`):
- **`big1.cob`:**
  - a 1,000-byte record was written and read back, with fields at bytes
    610 and 994 intact;
  - 600-byte moves and compares were right, including one that differs
    only at byte 501;
  - a class test failing past byte 255 failed;
  - a 1,024-byte item worked;
  - a 300-byte group was displayed whole, over four lines.
- **`big2.cob`:**
  - `OCCURS 1000` was reached by a literal 1,000 and a data name of 999;
  - entries of 310 bytes (a stride past 255) worked both ways;
  - subscript 1,001 stopped the run, "Subscript out of range".
- **`big3.cob`:** a second SELECT declaring 120 bytes for a 100-byte file
  got "39"; the first opened and read it.
- **`big4.cob`:** `QUERY ... OF` a file of 1,000-byte records, its fields at
  600 and 900 (`LONG.DCT`, `LBAL.QRY`), gave the same two rows as
  `qfile.cob`. VIEW of `LONG` showed all four records' fields.
- **`e51`–`e53`:** `X(1024)` is accepted; `X(1025)`, a 1,030-byte group
  and `OCCURS 300` of 4 bytes are each error 33 at the right line.
- **The first run of big3 and big4 failed with "42":** the copy's root
  directory was at 51 entries, the limit in 5.11 of COBOLOS's DECISIONS.
  Three old test leftovers were deleted from the copy, and both then
  passed.
- **The COBOL.OS build passed the same tests**, on `BIGRECOS.po`, a copy
  booted by our kernel (COBOLOS DECISIONS 6.19). Every run screen and VIEW
  is pixel-identical to the ProDOS build's. The compile screens differ only
  by the menu's item 9, as always.
- **Still to run:** the full regression on both builds (about 3 hours each).
  Deploying to `COBOL32.po` waits for the user.

### 8.21 Text page 2 is switched on for a IIGS **(user)**

On 2026-11-25 the system was tried in GSPemu, an Apple IIGS emulator (a
GSport fork, ROM 03), booted from a copy of `COBOL32.po` with nothing
changed. Menu, EDIT, both compiler passes, RUN and a relative file all
worked. **FORMAT's SA-C preview did not:** the screen filled with
inverse `@` instead of the generated code.

**Why.** A IIGS shows the video memory in banks `$E0`/`$E1`, and only
the parts of banks `$00`/`$01` that are *shadowed* reach it. Bit 5 of
the shadow register `$C035` turns text page 2 shadowing off. A ROM 03
sets it during boot: the Monitor read `$C035` as `$28`, where the
emulator powers up at `$08`. So page 2 writes never reached the screen,
and the preview showed whatever the video memory held. This is the real
machine's behaviour, not the emulator's.

**The user's call: fix it in COBOL.SYSTEM.** `GSPG2` (SYSBOOT.S) runs
once at cold start, right after `CHK65`, while ProDOS still has the ROM
in. It does `SEC`, `JSR $FE1F` (`GSID`), and only if the carry comes
back clear - a IIGS - clears bit 5 of `$C035` (`GSSHAD`).

**Turned down:**
- **Touching `$C035` without asking first.** On a IIe every `$C03x`
  access clicks the speaker. `$FE1F` is an `RTS` on a IIe and IIc, so
  there the carry stays set and nothing else runs.
- **Setting it in the emulator.** A real IIGS would still show garbage.
- **Turning it on only around the preview.** One write at boot costs
  18 bytes, and nothing else in the system depends on page 2 being
  hidden. The compiler's use of page 2 as working memory (OBDESC) is
  unaffected: shadowing only copies writes, it never changes what a
  read returns.

**Built 2026-11-25** with Merlin32: COBOL.SYSTEM 2,301 to 2,319 bytes
(ends `$290F`, ceiling `$3000`); every other object byte-identical;
`fwdref.js` clean. `XTOSYS`/`XTOWRK` at `$2013`/`$2016` are before the
new code and unchanged.

**Tested 2026-11-25 in GSPemu** on a scratch copy of `BIGREC.po` (which
holds exactly the 8.20 build) with only COBOL.SYSTEM replaced: the SA-C
preview of CUST shows its 15 lines of generated code, ESC returns to the
form intact, and MEDIA compiles (816 bytes) and runs.

**Not yet:** a Merlin 8 build; a run on the IIe in AppleWin (the IIe
path is one `SEC`, one `JSR` to an `RTS` and one `BCS`); deploying to
`COBOL32.po`, which waits for the user along with 8.20; and carrying the
change into COBOL.OS's fork (`tools/forkdiff.sh up` there lists it).

### 8.22 COMPILE asks for a file when the editor has nothing **(user)**

**The user's call (2026-11-25):** if there is nothing in the editor, or
its line count is 0, option 5 asks for a file name and compiles that
file. The system must not rely on anything left in memory after a boot.

**Before.** Option 5 compiled whatever EDIT had published in `SRCXFR`
(`$1F20`). With nothing published it said `Nothing to compile - EDIT
first` and went back to the menu. SYSBOOT already cleared the `SR`
signature, so a fresh boot never compiled a program left in RAM by an
earlier session. It now clears the line count as well.

**Now.**
- `SRCOK` (SYSMENU.S) asks whether `SRCXFR` has `SR` and at least one
  line. If it does, the compile runs as before.
- If not, `MNAME` asks `Program to compile?` under the menu, on the row
  RUN uses (RUN now shares `MNAME`). ESC goes back to the menu. A bare
  name gets `.COB` through `SETSFX`, as EDIT's Open does.
- The menu loads EDIT and enters it at a third door, `LOWBASE+6`
  (`EDCOMP`, EDITIO.S). `EDCOMP` runs `EDINIT`, then the editor's own
  Open from `DOP0A` (after the prompt), then `EDPUB`. The editor's key
  loop never runs. C=1 back means ESC, a file that could not be read
  (`EDERR` has shown `Disk error $46 - press a key` or the like) or a
  file too big for memory (`MFULL`); the menu comes back and nothing is
  compiled. A partly loaded program is not compiled: its errors would
  be about a program that is not the one on the disk.
- `EOPOK` (EDITVAR.S) is set at the end of a successful Open, so
  `EDCOMP` can tell success from failure.
- **A program loaded by name is not kept.** After the compile the menu
  clears `SRCSIG`, so the next option 5 asks again rather than quietly
  recompiling the same file from memory.
- **One blank line is no program.** The editor never holds fewer than
  one line, so leaving it empty used to publish one line of spaces, and
  option 5 then compiled it to error 6. `EDPUB` now publishes 0 lines
  when the only line is all spaces, so option 5 asks for a file.
- `COMPILE1`'s own check stays. What reaches it now is a file with no
  lines, so its message became `The program is empty`.

**Found while testing: a stale console shadow.** The compiler writes
through the console (CONSOLE.S), which keeps a shadow of the 24 rows
and repaints from it when it scrolls. The editor's screen never went
through the console, so after `EDCOMP` the shadow was stale, the
compiler's first message started low enough to scroll, and the screen
filled with garbage. The menu now calls `CONCLR` before a by-name
compile, which blanks screen and shadow together; the compiler's
messages start at the top of a clean screen. The ordinary path (EDIT,
ESC, 5) is unchanged: there the menu leaves the cursor high enough that
a successful compile never scrolls. **Not checked:** whether a compile
from that path that prints enough lines to scroll shows the same
garbage. It would need more than three lines of compiler output under
the menu.

**Turned down:**
- **Asking inside COMPILE1.** It would need a second copy of a file
  reader. EDIT's Open already reads a program into aux correctly, line
  by line across banks, and has been tested with every sample.
- **Asking in the editor's own screen** (`Open?` on row 22). The menu
  already asks RUN's question under itself, and this is the same kind
  of question.
- **Keeping a by-name program for the next compile.** It is not in the
  editor, so by the user's rule the next compile asks.

**Built 2026-11-25** with Merlin32, in both trees: COBOL.SYSTEM 2,319
to 2,442 bytes (ProDOS build; 2,419 in COBOL.OS's); EDIT 10,092 to
10,163 (ends `$87B3`, ceiling `$9800`); COMPILE1 8,936 to 8,925. Every
other object is unchanged. `check.js` and `fwdref.js` report nothing
new.

**Tested 2026-11-25 in AppleWin, both builds**, on scratch copies of
`BIGREC.po` with `EMPTY.COB` (0 bytes) added:
- Option 5 after boot asks `Program to compile?`; ESC goes back.
- `NOSUCH` gives `Disk error $46 - press a key`, then the menu.
- `EMPTY` gives `The program is empty`.
- `SKEL` compiles (`Compiled.  bytes: 16` on a clean screen), and the
  next option 5 asks again. RUN `SKEL` prints `HELLO, WORLD`.
- EDIT, ESC with nothing typed, then 5: asks.
- EDIT, `⌥-O SKEL`, ESC, then 5: compiles without asking.

The COBOL.OS screens match the ProDOS build's except the menu's item 9.

**Not yet:** a Merlin 8 build; the full regression; deploying to
`COBOL32.po`, which waits for the user along with 8.20 and 8.21.
GETTING-STARTED/CH04.md still says option 5 answers `Nothing to compile
- EDIT first`; that book is the user's to change.

### 8.23 The compiler's file count is cleared **(user)**

**Found 2026-12-01** while checking the four sample programs for the beta
guide. In one session, MEDIA and LEADS (one `SELECT` each) compiled clean.
FINANCE, compiled next, stopped at its only `SELECT` with
`DATA DIVISION error 17 TOO MANY FILES (2 MAXIMUM)`. Compiled first after
a boot, FINANCE was fine. After any two programs with a file, every later
one failed until the machine was restarted.

**Why.** `NFILES` is in the handover block (`CMPXFR+17`, `$1F17`), so it
outlives the compile that set it, and `FCSEL` (CMPFILE.S) counts up from
whatever it holds. `EMINIT` clears the other counts at the start of a
compile but never this one, and nothing else did.

**The user's call (2026-12-01):** clear it to 0 when the system starts.

**Now.**
- SYSBOOT clears `NFILES` beside `SRCSIG` and `SRCLIN`, because RAM survives
  a reboot (the user's request).
- COMPILE1 clears it at `C1S1`, the start of every compile, beside
  `STZ CMPPHS`. The boot clear alone would not have helped: the failure
  needs no reboot, only a third compile. Pass two only reads `NFILES`, so
  pass one, which counts, is where it starts again.

**Built 2026-12-01** with Merlin32 in both trees: COMPILE1 8,925 to 8,928
bytes. COBOL.SYSTEM gained 3 bytes; its size also includes the file browser
(8.24), built in the same run. `check.js` and `fwdref.js` report nothing new.

**Tested 2026-12-01 in AppleWin, ProDOS build,** on a scratch copy of
`COBOL800PD.po` with the new objects: MEDIA, LEADS and FINANCE compiled one
after another in a single session, and all three `.OBJ` files were written.
Before the fix the third always stopped with error 17. **The run was
disturbed:** another session started its own AppleWin part way through.
`aw.ps1` attaches to the first copy it finds, so some keystrokes and
screenshots went to that emulator. The three `.OBJ` files on the test disk
are the evidence. A clean rerun on both builds is still owed, as is a test
of the boot clear on its own.

**Not yet:** deploying to `COBOL32.po` and the 800K disks, which waits for
the user.

**Clean rerun 2026-12-02, both builds,** with nothing else typing: on the
ProDOS build MEDIA, LEADS and FINANCE compiled in one session; on COBOL.OS
those three, then EDITAID and EDITOR (two files). A deliberate mistake after
them gave error 15 at its own line, not error 17. The boot clear has still
not been tested on its own.

### 8.24 Choosing a file with the arrow keys **(user)**

**The user's call (2026-12-01):** the word processor's Open prompt (WRITER,
`WPDIR.S`, and the folders exercise in its chapter 21) goes on every COBOL
prompt that names a file. It shows **one name at a time**. The arrows walk
the files and folders in the current folder, RETURN opens the one showing,
the left arrow goes up a level, and the name can still be typed. The user's
answers to the three questions it raised:
- **Left arrow:** while browsing, or with nothing typed, it goes up a
  folder. Once a character is typed it erases, as it always has: on many
  //e keyboards it is the only key that can. DELETE always erases, and a
  browsed name becomes typed text to edit.
- **Which prompts:** every one that names a file that is already there.
  Not Save as, Export as, New name, New prefix, the blank disk's volume or
  the printer slot.
- **Both builds,** tested on both.

**The prompts and what their arrows show:**

| Prompt | Where | Types |
|---|---|---|
| `Program to compile?` | menu 5 (SYSMENU, UPROMPT) | `.COB` |
| `Program to run?` | menu 6 | `.OBJ` |
| `Open?` | EDIT ⌥-O (DOPEN) | `.COB`, `.SNP` |
| `Data file to view?` | menu 7 (EDITVW) | `$04` data |
| `Format/Report (.SNP) to place?` | EDIT ●-P F, R | `.SNP` |
| `Procedure (.SNP) to place?` | EDIT ●-P P | `.SNP`, starting in `*/PROCS` |
| `Query (.QRY) name?`, `Its dictionary (.DCT)?` | EDIT ●-P Q | `.QRY`; `.DCT` |
| `Open?` | FORMAT ⌥-O (DOOPEN) | `.DCT`, `.MNU` |
| `Open?`, `Dictionary?` | QUERY ⌥-O, ⌥-I | `.QRY`; `.DCT` |
| `Open?`, `Dictionary?` | REPORT ⌥-O, ⌥-I | `.RPT`; `.DCT` |
| `Copy which?`, `Delete which?`, `Rename which?` | Utilities 2, 3, 4 | every file |
| `Program for the turnkey disk?` | Utilities 7 | `.OBJ` |

The second question of a Copy or a Rename is a new name and is typed as
before.

**Where it lives: COBOL.SYSTEM.** `GETFN` and `GETFND` are at the end of
SYSUTIL.S, entered at `$2019` and `$201C` (COBOLSYS.S, after `TOSYS` and
`TOWRK`). EQUATES2 names them `XGETFN` and `XGETFD` for the overlays.
- The library is full: it ends at `$5FFE` and EDIT loads at `$6000`.
- The aux card cannot call ProDOS (GATE.S).
- COBOL.SYSTEM sits at `$2000` under every overlay. Its vector table was
  already the way an overlay calls it.
- It went into SYSUTIL.S rather than a new file because check.js lists
  COBOL.SYSTEM's files, and P:\COBOL's tools are not edited.

**The contract is GETLN80's,** so each prompt changes one call and two
loads:
- SCRROW and SCRCOL say where to ask, A is the most the caller's buffer
  holds, and ZPT2 points at that buffer.
- X is a file type to list (0 = every file) and Y is a second type
  (0 = none).
- It answers Y = the length, with C=1 for ESC. RETURN on nothing is Y=0
  with C=0, which every caller already reads as "never mind".
- GETFND also takes ZPT1 pointing at a full pathname to start in. Only
  EDIT's Place uses it, to start a procedure in `*/PROCS`.

Callers:
- COBOL.SYSTEM's UPROMPT takes a type in `UPT1`.
- Utilities' copy adds `UNAMEF`, where `$FF` in `UPT1` means "type it".
- EDIT adds `EPROMF` and `EPROMD`; EDIT's `EPROMP` is still the typed
  Save as.
- PROMPT.S adds `LINEFN` beside `LINEIN` for FORMAT, QUERY and REPORT.
- REPORT adds `RPASKF`.

**The answer is a pathname, and the prefix never changes:**
- A file picked in the folder the question started in is its bare name,
  exactly what a typist would have typed.
- A file picked below that folder is a partial name (`WORK/HELLO.COB`),
  which ProDOS puts the prefix in front of by itself.
- Anywhere else it is the full name.
- A typed name that has a slash of its own (`1/CUST`, `/HD/X`) is taken as
  typed.

Nothing else had to learn that the browser moved: Save, the object's name
and RUN go on as before. The folder is drawn in front of the name, so the
operator sees the whole answer. A path longer than the field shows its
right-hand end.

Changing the prefix was turned down. Every later Save and every data file
a program opened would quietly go somewhere else.

**How it reads the disk:**
- The directory is read again on every arrow, two or three blocks, so a
  disk swapped between keys is noticed rather than remembered wrong.
- It reads through `IOBUF3` and closes only its own reference number, so
  a tool with a file open keeps it.
- Blocks go to `CATBLK`.
- The folder being shown is in `CATPATH`.
- The list is folders first, shown `NAME/`, then the files of the
  caller's types. A folder between two files reads as an accident, so the
  directory is walked twice, once per group.
- The left arrow at a volume's top (`/COBOL`) rings the bell. Listing the
  online volumes was not asked for.

**Its variables live on text page 2, at `$0B00`-`$0BED`, not in the
file.** As `DS` they made COBOL.SYSTEM 3,810 bytes. That fit the ProDOS
build's `$3000` ceiling, but in the COBOL.OS build COBOL.SYSTEM must end
below `$2E00`, where ERRBUF and the prefixes are, and it came out at
`$2ECB`. Page 2's top is RECBIG (VIEW's records, a run's `QUERY ... OF`)
and the compiler's staging. None of those is in use while a name is being
asked for, and none keeps anything there from one use to the next.

**Buffers that had to grow, or be respected:**
- **EDIT's `NAMBUF`** held a length byte and fifteen characters. It and
  `ETMPNB` (the safe save's name plus `.T`) moved above `PLLINE`, to
  `EDHIGH+400` (66 bytes) and `EDHIGH+320` (67 bytes). EDIT's browsing
  prompts take 64.
- **Place's query and dictionary names** are written into the program
  (`PLQNM`, `PLDNM`, 16 bytes). Those two prompts take 15, and a longer
  pick rings the bell.
- **REPORT's `RFNAME`** keeps fifteen, so its Open takes 15
  (`RPASKF` sets `LIMAX` round the call).
- **REPORT's dictionary** is kept as twelve characters, and `.DCT` is put
  on afterwards. A picked `CUSTOMERS.DCT` has its suffix taken off first
  (`RPNODC`), so it fits as a typed `CUSTOMERS` does.
- The browser never writes more than the caller says it can hold. Too
  long is the bell, not a cut-short name.

**Built 2026-12-01** with Merlin32, in both trees, with 8.23's change in
the same build:
- COBOL.SYSTEM is 3,576 bytes (ends `$2DF8`, ceiling `$3000`), and
  3,553 in COBOL.OS's (ends `$2DE1`, 31 bytes under its `$2E00` guard).
- EDIT is 10,163 → 10,342. FORMAT is 11,957 → 12,017, ending `$AEF1`
  with 271 to spare under `$B000`. QUERY is 4,613 → 4,677, REPORT
  8,092 → 8,225, and UTIL 2,778 → 2,809.
- `check.js` and `fwdref.js` show only what was there before: the SYMAUX
  forward reference, and EQUATES2 near Merlin 8's limit (22,879 bytes
  here, 23,470 in COBOL.OS's).
- In the COBOL.OS tree, Utilities' UTILD.S is 23,994 bytes, six under
  the 24,000 `check.js` allows a Merlin 8 PUT file. Its new comments are
  therefore one line each, and the next change to it should split the
  file first.

**Tested 2026-12-01 in AppleWin, both builds,** on two new 800K disks
(the system, PROCS and samples from `SUITEPD.po`, plus a `WORK` folder
holding `HELLO.COB`, `CUST2.DCT`, `NOTES.RPT`, `BIG.QRY` and
`DEEP/DEEP.COB`). 57 screens each.
- **COMPILE after boot:**
  - ↓ gives `PROCS/`, `WORK/`, `SKEL.COB`, then `PROCS/` again.
  - ↑ from the start gives the last entry.
  - RETURN on `WORK/` shows `WORK/` in front, and ↓ gives `WORK/DEEP/`
    then `WORK/HELLO.COB`.
  - ← goes back to the start. `SK` then ← leaves `S`.
  - DELETE on a picked `SKEL.COB` leaves `SKEL.CO`. ESC goes back to the
    menu.
- **Compiling and running from WORK:** picking `WORK/HELLO.COB` compiles
  it (`Compiled.  bytes: 16`, into `WORK/HELLO.OBJ`). RUN, by browsing to
  `WORK/HELLO.OBJ`, prints `HELLO FROM WORK`.
- **Typed names still work:** `WORK/DEEP/DEEP` compiles, and `RPTT`
  runs.
- **EDIT:**
  - ⌥-O lists `SKEL.COB` then `CUSTSCR.SNP`, and opens `SKEL.COB` and
    `WORK/HELLO.COB`; the header shows `/COBOL/WORK/HELLO.COB`.
  - Place Procedure starts in `/COBOL/PROCS`: ↓ gives `DATES.SNP`.
  - Place Query picks `BIGBAL.QRY` and `CUST.DCT` and places the
    lines.
- **VIEW** picks and lists `CUST.DAT`.
- **FORMAT** opens `CUST.DCT`.
- **QUERY** binds `CUST.DCT` and opens `BIGBAL.QRY`.
- **REPORT** opens `LIST.RPT` and binds `WORK/CUST2.DCT`, shown as
  `WORK/CUST2`.
- **Utilities:**
  - Delete and Rename list every file, folders first, and reach
    `WORK/BIG.QRY`. ESC cancels, and Rename's `New name?` is typed.
  - The turnkey question gives `RPTT.OBJ`; Copy lists every file.

Every EDIT, FORMAT, QUERY and REPORT screen of the COBOL.OS run matches
the ProDOS run's pixel for pixel. The menu differs only in its item 9,
and Utilities in COBOL.OS's own screen and the clock.

**Found by the test and fixed:** Place Procedure printed `/COBOL/PROCS/`
in place of its question. The folder is expanded through ZPT1, which is
STRPTR, and that was done after the question had been chosen. PLFMT now
builds the folder first. The three `(.SNP) to place?` questions also got
two spaces after the `?`: a picked name touched it.

**Not changed, seen in the test:** a program compiled from a name longer
than sixteen characters (`WORK/DEEP/DEEP.COB`) gets its object in the
program prefix (`DEEP.OBJ`), by ESETNM's rule (EDITIO.S, 2026-11-11). So
RUN `WORK/DEEP/DEEP` says `Overlay load failed`, while
`WORK/HELLO.COB`'s object lands in `WORK`. Browsing makes such names
easy to pick, so the rule may want a look. That is the user's call.

**Turned down:**
- **A list of names on the screen:** the user asked for one at a time,
  and the screen behind the question stays as it was.
- **Changing the ProDOS prefix as the operator browses** (above).
- **Hiding folders that hold none of the wanted type:** that needs a walk
  of every folder on every arrow.

**Not yet:** a Merlin 8 build; the full regression; deploying to
`COBOL32.po` and the 800K disks, which waits for the user.

### 8.25 EDIT, written in its own COBOL **(user)**

**2026-12-02, rewritten 2026-12-03.** The user asked for a COBOL program that
replicates EDIT. The first version turned the Apple keys into Control keys.
The user then pointed at KEYS.md, which had `CRT STATUS` designed but not
built, and said to build it (8.26). `EDITOR.cob` now has **EDIT's own keys**:
475 lines, 4,858 of the 4,864 bytes of p-code, in `tools/emu/progs`.

**Design, and why:**
- **The text is a linked list in a relative file,** `EDITOR.WRK`, one line
  to a 128-byte record. Tables are limited to eight of 1,024 bytes each, so
  a program of any length cannot be held in memory. Inserting or deleting
  changes a few record numbers and moves no text. Unused records and the
  clipboard are chains in the same file, so the clipboard and the text last
  from one run to the next.
- **Saved files are 81-byte records,** 80 columns and a RETURN. EDIT and
  COMPILE read that unchanged.
- **The keys are one `EVALUATE`** on the `CRT STATUS` item: `"3S"`, `"4D"`,
  `"6^"`. This replaced the first version's packed-decimal trick for making
  control characters, and **EDITAID**, the companion program that learned
  eight keys. EDITAID is gone.
- **Two characters are still learned,** RETURN (to end a saved line) and
  DELETE (the checkerboard that marks the cursor), because a literal cannot
  hold them. EDITOR asks for both when it makes `EDITOR.WRK`, on its first run
  or after the machine was turned off with it running.
- **A variable row.** `AT LINE` takes a number, not a data name. EDITOR
  displays at line 2, then does an empty `DISPLAY` for each row down.
- **Constants as data items** (`ONE`, `NIL`, `YES`): a test against an item
  is 8 bytes of p-code and against a literal 13.
- **475 lines,** because a plain 128K machine's editor and compiler take 512.
  Short statements share a line, which also saves the 3-byte `LINE` each
  source line costs.

**Trade-offs taken:** no Print, no Place, no VIEW, no file browser. A selected
line shows `>` in column 1 since DISPLAY has no inverse. There are 6 bytes of
code left, so nothing can be added without taking something out.

**It cannot open what EDIT saves.** Those files have record length 0 (file
status 37). The user asked whether `.COB` files should be fixed at 80. That
would fix it, and needs EDIT to write 81-byte records; a program takes
about twice the disk space (the first EDITOR.COB: 20,985 bytes against
40,662). **The user's call; EDIT is not changed.**

**Tested in AppleWin:** every key; keys that mean nothing, which are ignored;
select, copy, cut and paste across pages; paging; Go to line, and cancelling
it; Save, cancelling it, and Open; errors 35 and 37; New with its question;
leaving and resuming; recovery after a power-off. EDITOR opened its own
source, cut and pasted lines back, saved it under another name, and the copy
was byte for byte the same and compiled to the same object. EDIT opened that
copy.

**Known weaknesses:**
- When the disk fills during Open, the text ends in a line that was never
  written. Copy and Save on a full disk report it and lose nothing.
- Turning the machine off with EDITOR running can leave blocks marked used
  that belong to no file (120 in the test, after a 475-line program). ProDOS
  updates a file's entry only when the file is closed.

**Put on the beta disk 2026-12-03, and taken off the same day** (both the
user's call; see the end of this entry). It was there as `.COB` and `.OBJ`.
`COBOL800PD.po` got all eleven system files of this build at the same time, so
it also has 8.23 and 8.24. EDITAID came off it. The disk was made on a copy
that was never booted; `EDITOR.OBJ` was compiled on a second copy. The four
samples, the guide's sample sessions, its first program and the file browser
were checked on that second copy. The disk before this is
`COBOL800PD-before-crtstatus-2026-12-03.po`. The BETA guides describe the new
disk. `COBOL32.po` is unchanged. The
COBOL.OS 800K disk got its own build later that day (COBOLOS DECISIONS 6.23).

**Seen in that test:** keys typed while EDITOR redraws after RETURN are lost,
because the machine holds one key. The guide said to pause.

**Off the beta disk for now, later on 2026-12-03 (user).** `EDITOR.COB` and
`EDITOR.OBJ` were deleted from `COBOL800PD.po`. Nothing else on it changed, so
the new system files and `CRT STATUS` stay. The guide's EDITOR section came out
with it and is kept in `tools/emu/progs/EDITOR-guide.md`, beside the source, for
when it goes back. The disk with EDITOR on it is
`COBOL800PD-with-editor-2026-12-03.po`. The guide the
testers get now gives an address for problem reports. The copy on GitHub
leaves it out (the user's call): a Git filter in this clone's own
configuration, `no-address`, changes that one line on the way in.

### 8.26 `CRT STATUS IS`: the Apple keys reach a program **(user)**

**2026-12-03.** KEYS.md designed this in August and built the library's half.
Nothing in the language could turn it on. Now `SPECIAL-NAMES. CRT STATUS IS
item.` does, in both builds. KEYS.md section 6 is the contract.

**Design, and why:**
- **One new opcode, `$9A KEYST item`,** at the front of the program. It keeps
  the item's address in the VM and sets `KEYCMD`. The design had put it in the
  `ENTER` prologue; an opcode of its own costs 3 bytes only in a program that
  has the clause, and changes no object already compiled.
- **It comes after the VALUE clauses,** so the item keeps its own VALUE until
  the first `ACCEPT`.
- **`QUERY STATUS` and `CRT STATUS` share one routine** in the compiler
  (`QSCL`), with a name slot each.
- **Error 52, `CRT STATUS NEEDS A PIC XX ITEM`.** The VM stores two bytes
  without looking, so an item of another size would have its neighbour
  overwritten. Like `QUERY STATUS`'s, this error and 15 (not declared) are
  reported at the PROCEDURE DIVISION line, where the item is looked up.
- **`FROM KEY` and `FROM MENU` fill it too.** The design said `ACCEPT` only. A
  full-screen program reads single keys, and without this it could not tell
  OA-S from S. There is no field to end, so the first character needed two
  more values: `6` for a key that types nothing, a space for one that does.
- **The arrows and DELETE become `<` `>` `^` `v` `-`** in the second
  character. A COBOL literal cannot hold `$0B`. The small `v` cannot be a
  letter, because letters are always capitals there.
- **An `ACCEPT` ended by ESC or an Apple key keeps what was typed.** KEYS.md
  said "nothing accepted", but that is the library's carry flag; the VM had
  always stored the text after ESC. Changing it would have changed programs
  already written.

**Trade-offs taken:** 177 bytes of VM for every program, used or not (7,685 now,
with 509 spare). `ON EXCEPTION` is still not built, since testing the item does the
same. Other control keys with an Apple key (OA-RETURN, OA-TAB) put their own
code in the second character, which a program cannot write as a literal.

**A bug found on the way: `KEYCMD` was never cleared.** Memory is not zero at
power-on, and nothing set it. It has only ever been right by luck. It is now
cleared at startup, before each run, at STOP RUN and on a run-time error, so
one program's clause cannot change the next program or the system's prompts.

**Tested in AppleWin, both builds** (`crt1.cob`): every kind of `ACCEPT` with
RETURN, ESC, TAB, the arrows, DELETE, Control letters and each Apple key.
**On the ProDOS build also:** `crt2.cob` (numbers, a menu, a run-time error, after
which OA-T at the menu's prompt is a plain t), `crt3.cob` (no clause: OA-S types
S), errors 15, 50 and 52, and `qverb`, `conds`, `caseup`, `money` and `envok`
again. **Not tested:** a real machine, a Merlin 8 build, the full regression, a
joystick with its buttons held, and the boot-time clear on its own.

**A new test driver, `tools/emu/awq.ps1`,** posts keys to AppleWin's own window.
It needs neither the focus nor the clipboard, so it can run while the user is
working. `aw.ps1` needs both.

### 8.27 Six ways to lose data, closed (2026-12-05)

Found while the two books were being written, each by reading the source, and
fixed at the user's request ("fix the data-loss bugs").

- **COPY onto itself erased the file** (UTILD `UFCOPY`). It destroyed the
  target, then created it, then read the source, which by then was the empty
  new file. `0/` and `/COBOL/...` spellings of the same name did the same.
  COPY now opens the source, then tries to open the target's name as well.
  ProDOS refuses to open a file twice with `$50`, which is how the same file
  is told apart from a different one under any spelling. It then says
  `That is the same file - nothing done`, and nothing is touched. Only then
  is the old target destroyed. Costs nothing per copy: the second OPEN is
  closed again at once.
- **A turnkey disk made onto the system disk itself** (volume `/COBOL`) went
  through the same COPY. It now stops at the first file, `PRODOS`, with the
  same message.
- **A run-time stop left the program's files open** (`VMDIE`). The next run's
  `VFINIT` forgot them, so what ProDOS still held in their buffers never
  reached the disk. `VMDIE` now runs `VFCLALL` before it shows the message (the
  message pointer is kept in `VMDMSG` while it does), and `VMRUN` calls
  `VFINIT` before the object's header check rather than after `CONCLR`, so the
  table is always this run's.
- **FORMAT's delete moved the names off their fields** (`DELIDX`). Every table
  shifted except `ENAMES`, so the field after the deleted one took the deleted
  one's name. The new `SHIFTN` shifts the 10-byte names too.
- **QUERY saved AND/OR one condition late** (`QOPAND`/`QOPOR`). The save
  writes a condition's connector after it (postfix); the reader put each one at
  `QNCOND`, which by then counted that condition, so `A AND B OR C` came back as
  `A AND B AND C`. Now `QNCOND-1`.
- **EDIT kept half a program after a disk fault during Open** (`DOP1`). The
  lines read had replaced the start of the old program, and its tail was still
  behind them, under its name. Once any line is stored, a fault now leaves the
  editor empty and UNTITLED (`ENEWP`, DNEW's work without the question). A fault
  before the first line leaves the old program alone.
- **A record past 16M overwrote record 1** (RECMAN `RMPOS`). The product
  `(key-1) x length` lost its top byte, so key 16,385 of 1,024-byte records
  was written at mark 0. The multiply now runs from the top bit of the key
  down, where every overflow shows as a carry, and a record starting at or
  past `$FF0000` is refused. A WRITE there gets INVALID KEY with status 23.

**Trade-offs taken:** COBOL.LIB has 19 bytes spare now. The first version of the
RMPOS check (a fourth byte on both numbers) put it 48 over; the top-down
multiply is shorter than the original. A file can no longer grow into the last
64K of what a ProDOS mark holds, which no 32M volume could fill in one file
anyway.

**Tested in AppleWin** (ProDOS build, a copy of `COBOL800PD.po`): COPY onto itself
by the same name, by `/COBOL/...`, and by a relative name, all refused; a normal
COPY still works; a turnkey disk to `/COBOL` stops at `PRODOS` and the disk is
intact; a program that writes three records then stops with `Subscript out of
range`, and a second program reads record 3 back; key 16,385 refused with 23 and
record 1 unchanged (`BIG.DAT` stays 1,024 bytes); FORMAT: three fields, delete
the middle one, the export names `F-ONE` and `F-THREE` with the right labels and
lengths; QUERY: `A AND B OR C` saved, cleared, reopened as `A AND B OR C`; EDIT
opens MEDIA and OA-N still resets; FINANCE compiles and runs. **Not tested:** the
EDIT disk-fault path itself (no way to make ProDOS fail a READ half way through
a file in the emulator), a real machine, a Merlin 8 build, and the full regression.
The COBOL.OS fork had the same bugs; its DECISIONS 6.24 (the same day)
carries these fixes there and tests them under COBOL.OS.

**Later the same day:** `fwdref.js` found `UESAME EQU $FE` below
`URESULT`, its first use, which Merlin 8 refuses (Merlin32 does not). The
EQU now sits above `URESULT`; the object is byte for byte the same, so the
beta disk needed nothing.

**On the beta disk:** `COBOL800PD.po` got all eleven system files of this build
on 2026-12-05. The disk before is `COBOL800PD-before-dataloss-2026-12-05.po`.
`COBOL32.po` and the COBOL.OS disks are unchanged.
