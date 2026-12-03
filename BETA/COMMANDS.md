# COBOL SYSTEM — Command Reference (beta)

Every menu option, key and question in the system, tool by tool. `GET-STARTED.md` is the place to begin. `REFERENCE.html` covers the COBOL language itself.

**OA-** is Open-Apple and **SA-** is Solid-Apple (Option): hold the Apple key and press the letter or arrow. In AppleWin, Open-Apple is the **left Alt** key and Solid-Apple the **right Alt** key. On the Apple's screen the two keys show as the outlined and the filled apple.

Letters may be typed in either case: OA-s and OA-S are the same command.

---

## 1. Answering a question

Every question that takes a typed answer works the same way. These include file names, line numbers, field names and the Utilities questions.

| Key | What it does |
|---|---|
| **RETURN** | Takes the answer. An empty answer to a file-name question is the same as ESC. |
| **ESC** | Cancels. Nothing is opened, saved, deleted or changed. |
| **←** | Erases the last character. |
| **DELETE** | Erases the last character, the same as ←. |
| other control keys, → ↑ ↓ | Ignored, except where the question asks for an existing file (below). |

The questions on the bottom line of FORMAT, QUERY and REPORT take two more keys:

| Key | What it does |
|---|---|
| **SA-D** | Erases the whole answer and asks again. |
| **SA-C** | Shows the COBOL the design will generate, then comes back to the half-typed answer. FORMAT and REPORT only. |

**File names.** A name may be typed without its suffix; the tool adds the one it needs, so `CUST` means `CUST.DCT` to FORMAT. Utilities takes names exactly as written. A name may start with a prefix name: `1/CUST.DAT` is `CUST.DAT` in prefix 1 (see 10, *Prefixes*). A name that breaks ProDOS's rules is refused with `Bad file name`.

**Yes/no questions** take Y or N. **Pick-one questions** such as `Place F)ormat, Q)uery, R)eport or P)rocedure?` take the letter before the `)`, and ESC cancels them.

### Choosing a file with the arrow keys

Where a question asks for a file that is already on the disk, the arrows show what is there, **one name at a time**. The name can still be typed.

| Key | What it does |
|---|---|
| **↓ / ↑** | The next or the previous name. Folders come first and end with a `/`, then the files the question is about. After the last name comes the first. |
| **RETURN** | On a file, takes it. On a folder, goes into it. |
| **←** | While browsing, or with nothing typed, goes up a folder. At the top of the disk it rings the bell. Once you have typed a character it erases, as usual. |
| **DELETE** | Erases the last character, so a name found with the arrows can be changed. |
| **ESC** | Cancels. |

| Question | What the arrows show |
|---|---|
| `Program to compile?` | `.COB` |
| `Program to run?`, `Program for the turnkey disk?` | `.OBJ` |
| `Open?` in EDIT | `.COB` and `.SNP` |
| `Open?` in FORMAT | `.DCT` and `.MNU` |
| `Open?` in QUERY and in REPORT | `.QRY`; `.RPT` |
| `Dictionary?`, `Its dictionary (.DCT)?` | `.DCT` |
| `Query (.QRY) name?` | `.QRY` |
| `Format (.SNP) to place?`, `Report (.SNP) to place?` | `.SNP` |
| `Procedure (.SNP) to place?` | `.SNP`, starting in the `PROCS` folder |
| `Data file to view?` | data files |
| `Copy which?`, `Delete which?`, `Rename which?` | every file |

Questions that ask for a **new** name, such as `Save as?`, `Export as?` and `New name?`, are always typed.

Choosing a file in another folder does not change the prefix. A name too long for the question rings the bell.

---

## 2. The main menu

| Key | Option |
|---|---|
| **1** | EDIT a program (3) |
| **2** | FORMAT a screen, a record layout or a menu (7) |
| **3** | Create a QUERY (8) |
| **4** | Create a REPORT layout (9) |
| **5** | COMPILE a program (4) |
| **6** | RUN a program (5). **R** does the same. |
| **7** | VIEW a data file (6) |
| **8** | Utilities (10) |
| **9** | Exit to ProDOS |

No RETURN is needed. ESC does nothing at the main menu.

---

## 3. EDIT — option 1

```
/COBOL/UNTITLED                                       5,242,720 BYTES AVAILABLE
--------------------------------------------------------------- L    12/  140 C  5--
   (twenty lines of program)
 OA-N New    OA-O Open   SA-I Insert   OA-G Go to   SA-K Ins/Ovr   ESC Exit
 SA-P Place  OA-S Save   SA-D Delete   OA-P Print   TAB Area B
```

- **The top line** shows the prefix and file name, and how much memory is free.
- **The rule** shows `L` (the cursor's line and the number of lines) and `C` (the column).
- **Inverse text** on the bottom line shows whether **Ins** (insert) or **Ovr** (overtype) is on. The editor starts in overtype.
- **A line** is 80 characters. Column 1 is the comment column, Area A is columns 2–5 and Area B is columns 6–80.

**The editor starts empty every time you choose option 1.** ESC keeps the program in memory for COMPILE (option 5), but the next option 1 begins with a blank `UNTITLED`. Save with OA-S before you leave if you want to come back to the program.

### Moving

| Key | What it does |
|---|---|
| **← → ↑ ↓** | Move the cursor. |
| **SA-↑ / SA-↓** | Up or down a screen (twenty lines). |
| **SA-← / SA-→** | To column 1, or to just past the last character of the line. |
| **TAB** | To the next tab stop: columns 5, 9, 13 and so on. |
| **OA-G** | `Go to line?`: type a line number. |

### Typing

| Key | What it does |
|---|---|
| any character | In overtype mode, replaces the character under the cursor. In insert mode, pushes the rest of the line right; a character pushed past column 80 is lost. |
| **DELETE** | Rubs out the character to the left of the cursor. The rest of the line closes up. |
| **RETURN** | Opens a blank line below and moves to its start. It does **not** split the line. |
| **SA-I** | Inserts a blank line above the cursor. |
| **SA-D** | Deletes the line the cursor is on. |
| **SA-K** | Switches between insert and overtype. |

### Selecting, copying and pasting

Whole lines only.

| Key | What it does |
|---|---|
| **OA-↑ / OA-↓** | Select lines, starting from the line the cursor is on. The selection shows in inverse. |
| **Ctrl-C** | Copy the selection, or the cursor's line if nothing is selected. |
| **Ctrl-X** | Cut the same. |
| **Ctrl-P** | Paste above the cursor's line. |
| **ESC** | With a selection showing: drop the selection and stay in the editor. |

Any other key ends a selection and then does its own job. The clipboard is the file `CLIPBOARD.CLP` in the current prefix. It outlives the editor: cut from one program, open another, paste. Pasting an empty clipboard says `The clipboard is empty - press a key`.

### Files

| Key | Question | What it does |
|---|---|---|
| **OA-O** | `Open?` | Reads a program in. A bare name means `.COB`; type `NAME.SNP` for a snippet, or the full name of any text file. |
| **OA-S** | `Save as?` | Saves the program. A bare name means `.COB`. Ends with `Saved - press a key`. |
| **OA-N** | `New program - are you sure?  Y/N` | Clears the editor. |
| **ESC** | | Back to the menu, with nothing saved. |

Saving is safe. The program is first written to a temporary file, `NAME.T`, and the old file is replaced only when that is complete.

Opening a text file from another editor works: lines over 80 characters are cut at 80, a tab moves to the next tab stop, and other control characters are dropped. When memory fills during an open, the editor keeps what it has read and says `Out of memory - press a key`. A disk problem shows as `Disk error $nn - press a key`, where `$nn` is a ProDOS error code (11).

### Printing — OA-P

Prints the program on the printer whose slot is set in Utilities. Each page has the name, date and page number at the top, then sixty numbered lines; the numbers are the ones compiler messages use.

- `Printing - ESC to stop`: ESC stops between lines.
- `Printed - press a key` when it is done.
- `No printer - set its slot in Utilities.  Press a key` if no slot is set.

### Placing generated code — SA-P

SA-P asks `Place F)ormat, Q)uery, R)eport or P)rocedure?` and puts COBOL into the program **above the line the cursor is on**.

| Answer | Then asks | Places |
|---|---|---|
| **F** | `Format (.SNP) to place?`, then `R)ecord, P)aint or A)ccept?` | One piece of a screen FORMAT exported: the `01` record, the paragraph that paints the screen, or the paragraph that accepts its fields. |
| **Q** | `Query (.QRY) name?`, then `Its dictionary (.DCT)?` | The statements that run a query: `QUERY`, `QUERY NEXT`, and a `QUERY FIELD` for every field. Replace `FILE-NAME`, `REC-NUMBER` and `END-FLAG` with your own names. |
| **R** | `Report (.SNP) to place?`, then `D)ata or P)aragraphs?` | One half of a report REPORT exported: the data items, or the printing paragraphs `RPT-BEGIN`, `RPT-DETAIL` and `RPT-END`. |
| **P** | `Procedure (.SNP) to place?`, then `D)ata or P)aragraphs?` | One half of a library procedure from the `PROCS` folder (below). |

**The second question offers a default**, shown as `RETURN = ...`. The default is the piece that fits where the cursor is:

- data or a record above the `PROCEDURE DIVISION`;
- paragraphs or the paint paragraph below it;
- the accept paragraph once the program already has that screen's paint paragraph.

**The procedure library** is five `.SNP` files in `PROCS`. Place each one twice: the data in WORKING-STORAGE, and the paragraphs at the end of the PROCEDURE DIVISION. A name starting with `/` is read from where it says, so a library of your own can live anywhere.

| Name | Paragraphs start | What they do |
|---|---|---|
| `DATES` | `DT-` | check a date, leap years, day numbers, day of the week, add days, today |
| `TEXT` | `TX-` | length, trim, upper and lower case, centre, right-justify |
| `SCREEN` | `SC-` | ask Y/N, press RETURN, a menu choice, a number in a range |
| `MONEY` | `BM-` | percent, simple interest, monthly compounding, loan payment, amortization |
| `WORDS` | `NW-` | an amount in words for a cheque |

Instead of placing them, a program may say `COPY DATES.` in both places, and the compiler reads the library each time.

---

## 4. COMPILE — option 5

**After leaving the editor,** option 5 compiles the program in the editor's memory, saved or not.

**With nothing in the editor,** for example just after starting or after VIEW, it asks `Program to compile?`:

- type a name to compile it from the disk, or find it with the arrows; a bare name means `.COB`;
- ESC goes back to the menu;
- after compiling a program from the disk, the next option 5 asks again.

| Message | Meaning |
|---|---|
| `Compiled.  bytes: nnn` | Done: `NAME.OBJ` has been written, named after the program's file. A program never saved compiles to `UNTITLED.OBJ`. |
| *division* `error` *nn* *description* / `at line` *n* | The first error found. Choose 1, open the program with OA-O, and go to the line with OA-G. REFERENCE.html lists every error number. |
| `The program is empty` | The file has no lines in it. |
| `Disk error $46 - press a key` | No such file. |

---

## 5. RUN — option 6

`Program to run?` takes a program name. `.OBJ` is added for you, so `HELLO`, `HELLO.OBJ` and `HELLO.COB` all run `HELLO.OBJ`. The screen clears and the program runs.

| What you see | Meaning |
|---|---|
| `STOP RUN. (Press a Key)` | The program finished. A key returns to the menu. |
| `Run stopped:` *reason* | The program did something it cannot finish, such as dividing by zero, using a subscript outside its table or running out of memory. A key returns to the menu. |
| `Press a key to go on` | The program's output filled the screen. |

**A running program cannot be stopped from the keyboard.** If one never ends, restart the computer.

---

## 6. VIEW — option 7

`Data file to view?` takes a data file's name. For `CUST`, VIEW opens `CUST.DAT` and lays each record out through the dictionary `CUST.DCT`, one record to a line:

```
RECORD CUST-NAME            CUST-BAL
0002   AMY                   00000050
```

- **Deleted records** are not shown.
- **With no dictionary** of the same name, each record appears as raw bytes, under the heading `(no dictionary - raw bytes)`.
- **A file that will not open** shows `File status nn - press a key`; `35` means not found.

The listing appears in the editor, read-only, with `VIEW - read only, nothing saved` on the bottom line.

- **These work:** the arrows, TAB, the SA-arrows, OA-G, OA-P (print the listing), OA-↑ ↓ to select and Ctrl-C to copy.
- **These are refused:** typing, RETURN, DELETE, Cut, Paste, OA-N, OA-O, OA-S and the other SA- commands.
- **ESC** returns to the menu.

The listing replaces the editor's program, so open your program again before compiling.

---

## 7. FORMAT — option 2

FORMAT designs a data-entry screen. The same design is a **record layout**: the fields in order, each with a COBOL name, type and width. FORMAT saves it as a **dictionary**, `NAME.DCT`, which QUERY and VIEW read, and exports the COBOL as `NAME.SNP`.

The bottom line lists the commands:

```
Design: OA-S Save OA-N New OA-O Open OA-D Del OA-E Export OA-M Menu SA-C Code
Row?
```

### Placing a field

Each field is a series of questions on row 23:

| Question | Answer |
|---|---|
| `Row?` | The screen row, **counting from 0**; rows 0 to 21. |
| `Column?` | The column where the label starts, counting from 0. |
| `Label?` | The text in front of the field, up to 15 characters. May be empty. |
| `Name?` | The field's COBOL name, up to 10 characters. |
| `Length?` | The field's width. |
| `Type A/X/N/B?` | **A** letters and spaces, **X** anything, **N** a number of up to 14 digits, **B** a yes/no flag. One key. |

A screen holds up to fifteen fields. They are numbered from 0 in the order they were placed, and QUERY refers to them by these numbers. Two messages refuse a field: `Field overlaps (key)` and `Bad row/col/size (key)`.

- **An empty RETURN at `Row?`** asks again.
- **ESC at `Row?`** leaves FORMAT.
- **ESC at any later question** drops the half-made field and goes back to `Row?`.
- **The OA- commands** work only at `Row?`. At a later question a command drops the half-made field.

### Commands

| Key | Question | What it does |
|---|---|---|
| **OA-S** | `Save as?` | Saves the dictionary; `.DCT` is added. |
| **OA-O** | `Open?` | Opens a dictionary, or a menu if you type `NAME.MNU`. |
| **OA-N** | `Clear all? Y/N` | Starts a new screen. |
| **OA-D** | `Row?`, `Column?` | Deletes the field at that place. |
| **OA-E** | `Export as?` | Writes the COBOL as `NAME.SNP`; `Snippet saved` or `Export failed`. |
| **OA-M** | | Starts a menu (below). |
| **SA-C** | | Shows the COBOL OA-E would write. ↑ ↓ scroll, OA-↑ ↓ page, ESC or SA-C go back. |
| **ESC** | | At `Row?`, back to the main menu. |

Messages ending `(key)` wait for any key.

### Menus — OA-M

A menu is a screen of lines, each asked as `Row?`, `Column?` and `Text?`; the text may be up to 72 characters. A line written `1) Add a contact` or `A) Add` answers to the key before the `)`; any other line is a title. A key may be used once only, and a second use says `Key already used (key)`.

- **OA-S** saves `NAME.MNU` and asks `Centre it on the screen? Y/N`.
- **OA-D** takes out the lines on a row.
- **OA-O** opens a menu again: type `NAME.MNU`.
- **OA-N** goes back to designing a form.

A program shows a menu with `ACCEPT choice FROM MENU "NAME"`. The menu is read when the program is compiled, so after changing a `.MNU`, compile the program again.

---

## 8. QUERY — option 3

A query picks records from a data file and sorts them. It is built from a dictionary's fields and saved as `NAME.QRY`, and a program runs it with the `QUERY` statement.

```
QUERY                                                          NO DICTIONARY
CONDITIONS
SORT KEYS
OA-A Add  OA-D Del  OA-K Key  OA-R UnKey
OA-I Dict  OA-N New  OA-O Open  OA-S Save  ESC Exit
```

| Key | Questions | What it does |
|---|---|---|
| **OA-I** | `Dictionary?` | Loads a dictionary. Its name shows top right. Nothing else works until one is loaded. |
| **OA-A** | `Field number?`, `Test = # < ( > ) ?`, `Compare with?`, `Join with A)nd or O)r?` | Adds a condition. The test is one key: `=` equal, `#` not equal, `<` less, `(` less or equal, `>` greater, `)` greater or equal. The join is asked for every condition after the first. |
| **OA-D** | | Deletes the selected condition. |
| **OA-K** | `Sort on field number?`, `A)scending or D)escending?` | Adds a sort key. |
| **OA-R** | | Removes the selected sort key. |
| **↑ ↓** | | Moves the selection through the conditions, then the sort keys. |
| **OA-S** | `Save as?` | Saves; `.QRY` is added. |
| **OA-O** | `Open?` | Opens a saved query. |
| **OA-N** | | Clears the screen. |
| **ESC** | | Back to the main menu. |

A query holds up to eight conditions and four sort keys. Fields are numbered from 0 in dictionary order.

- **Number fields** compare as numbers.
- **Text fields** compare as text, padded with spaces.
- **Y/N fields** compare with `Y` or `N`.
- **With no conditions** every record is picked, and **with no sort keys** records come in file order.

---

## 9. REPORT — option 4

REPORT lays out a printed page, 66 lines by 80 columns, and writes the COBOL that prints it.

```
UNTITLED                                                       NO DICTIONARY
-- PAGE LINE 1 OF 66   BAND NONE ------------------------------------------------
 OA-A Add    OA-D Delete   OA-G Go to   OA-B Band    OA-I Dictionary    ESC Exit
 OA-N New    OA-O Open     OA-S Save    OA-E Export  SA-C Code
```

| Key | Questions | What it does |
|---|---|---|
| **↑ ↓** | | Scrolls the page a line. |
| **OA-↑ ↓** | | Scrolls a screen. |
| **OA-G** | `Page line?` | Goes to a page line. |
| **OA-I** | `Dictionary?` | Binds a dictionary. Needed before fields and totals. |
| **OA-A** | `Line?`, `Column?` (both from 1), `Kind L/R/P/D/F/T?` | Adds an entry (below). |
| **OA-D** | `Line?`, `Column?` | Deletes the entry there. |
| **OA-B** | `Band H)eading D)etail F)ooting?`, `First line (RETURN = no band)?`, `Last line?` | Sets a band. RETURN at the first line removes that band. |
| **OA-N** | `Clear the report?  Y/N` | Starts a new report. |
| **OA-O** | `Open?` | Opens a saved report and its dictionary. |
| **OA-S** | `Save as?` | Saves `NAME.RPT`. |
| **OA-E** | `Export as?` | Writes the COBOL as `NAME.SNP`. Each pause takes any key; ESC stops. |
| **SA-C** | | Shows the COBOL a screenful at a time. A report with no detail band says `No detail band - set one with OA-B (key)`. |
| **ESC** | | Back to the main menu. |

**Entry kinds** (one key):

| Kind | Entry | Then asks |
|---|---|---|
| **L** | literal text, up to 32 characters | `Text?` |
| **R** | a rule: one character repeated | `Rule char?` (one key), `Width?` |
| **P** | the page number | `Picture?` (RETURN gives `ZZ9`) |
| **D** | the date, MM/DD/YY | nothing |
| **F** | a field of the dictionary | `Field name?`, and for a number `Picture?` |
| **T** | a running total of a number field | `Field name?`, `Picture?` |

**Bands.** The detail band prints once per record, and a report must have one. Everything above it is the heading, printed at the top of every page. The footing prints at its place on every page and at the end.

**Using the result.** Place the `.SNP` with the editor's SA-P, R. Then perform `RPT-BEGIN` once, `RPT-DETAIL` for each record and `RPT-END` at the end.

---

## 10. Utilities — option 8

```
UTILITIES                                                       Date 12/1/2026
                                                                     Time 19:15
                                                                 Printer Slot 1
1) CATALOG a disk
2) COPY a file
3) DELETE a file
4) RENAME a file
5) Set the DATE and TIME
6) Set the PRINTER slot
7) Create a TURNKEY disk
8) Set the PREFIXES

ESC) Back to the menu
```

| Key | Questions | What it does |
|---|---|---|
| **1** | | Lists the current prefix: name, type and size in blocks. `Press any key ...` after each screenful. |
| **2** | `Copy which?`, `New name?` | Copies a file, keeping its type. The new name may be on another disk: `/BACKUP/CUST.DAT`. |
| **3** | `Delete which?` | Deletes the file. Type the name exactly, suffix included, or find it with the arrows. ESC cancels. |
| **4** | `Rename which?`, `New name?` | Renames a file. |
| **5** | `No clock.  MM/DD/YY?`, `Time      HH:MM?` | Sets the date and time. On a machine with a clock, the clock's time returns at the next disk operation. |
| **6** | `Printer slot (1-7)?` | Sets the printer's slot. 0 means no printer. Saved for the next start. |
| **7** | `Program for the turnkey disk?`, `Volume of the blank disk (/MYDISK)?` | Makes a disk that runs one program by itself (below). |
| **8** | `Which one (0 to 9)?`, `New prefix?` | Sets a prefix (below). |
| **ESC** | | Back to the main menu. |

Each one ends with `Done - press a key`, or with `ProDOS error $nn` (11).

**Prefixes.** A file name may start with a prefix name:

| | |
|---|---|
| `*/` | Where the system's own files are. Set when the system starts; it cannot be changed. |
| `0/` | Where programs and their objects are: ProDOS's current prefix. |
| `1/` to `9/` | For data, or anything else: `1/CUST.DAT`. |

Option 8 shows all ten and saves the ones you set in `COBOL.SETTINGS`, along with the printer slot. They are read again at every start. A program can set one for its own run with `SET PREFIX`.

**A turnkey disk** boots straight into one program, with no menu or tools on it.

1. Format a blank ProDOS disk and note its volume name.
2. Compile the program.
3. Choose option 7 and answer the two questions.

The system copies `PRODOS`, `COBOL.SYSTEM`, `COBOL.LIB`, `COBOL.AUX`, `VM` and the program's `.OBJ`. Data files are not copied; the program makes its own. The turnkey disk asks the date if there is no clock, runs the program, and ends at `STOP RUN. (Press a Key)`.

---

## 11. ProDOS error codes

The commonest codes in `Disk error $nn` and `ProDOS error $nn` messages are below. REFERENCE.html, Appendix D, lists them all.

| Code | Meaning |
|---|---|
| `$27` | The disk could not be read or written. |
| `$2B` | The disk is write-protected. |
| `$40` | The name breaks ProDOS's rules. |
| `$44` | A folder in the name does not exist. |
| `$45` | No disk with that volume name is online. |
| `$46` | No such file. |
| `$47` | A file of that name already exists. |
| `$48` | The disk is full. |
| `$4E` | The file is locked. |

---

## 12. The machine's own keys

| Key | What it does |
|---|---|
| **OA-Ctrl-Reset** | Restarts the computer. Nothing can intercept it. Anything not saved is lost. |
| **Ctrl-Reset** | Not handled by COBOL SYSTEM; what it does depends on ProDOS. To get back to the menu, restart instead. |

