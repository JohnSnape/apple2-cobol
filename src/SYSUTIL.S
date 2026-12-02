* SYSUTIL.S  what COBOL.SYSTEM keeps of Utilities
* PUT from COBOLSYS.S - no ORG, not assembled
* alone.  One symbol table spans every PUT.
*
* UTILITIES IS AN OVERLAY NOW (UTIL, UTIL.S and
* UTILD.S, 2026-11-11).  It was resident because
* every utility was "a prompt and one MLI call";
* then COPY and the turnkey copier came, and it was
* 1,947 of COBOL.SYSTEM's 4,096 bytes, with ten to
* spare - and the prefixes wanted five hundred more.
* What stays here is what the menu and the boot
* need without loading anything:
*   UNAME, UPROMPT  the RUN prompt uses them
*   TKRUN           a turnkey disk starts here
*   RAMOFF          the boot takes /RAM away
*   TOSYS, TOWRK    the boot prefix in force for a
*                   moment, and back - LOADF, and
*                   the turnkey copier in UTIL
*   PXINIT, LDSET   the prefixes and COBOL.SETTINGS
*                   at boot
* UTILD.S has its own copies of UNAME and UPROMPT:
* an overlay assembled apart cannot reach these by
* name, and eighty bytes in the overlay is cheaper
* than a vector for each.

* ---- UNAME: prompt, read, build a pathname ------
* out: FNBUF1 = length-prefixed, HIGH BIT CLEAR
*      C=1 if ESC was pressed or nothing was typed
* ProDOS wants a pathname with the high bit off.
* GETLN80 already strips it on the way in - the mask
* here is belt and braces, and cheap enough to keep:
* a pathname with the top bit set is error $40 and
* nothing about the message says why.
UNAME JSR UPROMPT
* ESC cancels even after a name is typed.  GETLN80
* hands back C=1 with Y = the length, so testing Y
* alone took ESC for RETURN, and DELETE a file
* then destroyed the file named (user, 2026-11-25)
 BCS UNX
 CPY #0
 BEQ UNX
 STY FNBUF1
 LDX #0
UN1 CPX FNBUF1
 BCS UN2
 LDA UBUF,X
 AND #$7F
 STA FNBUF1+1,X
 INX
 JMP UN1
UN2 CLC
 RTS
UNX SEC
 RTS

* ---- UPROMPT: draw STRPTR, read a line ----------
* out: Y = length typed, C=1 if ESC
* row 14 at column 1 on the Utilities screen; the
* main menu moves it below itself for RUN
* RUN and COMPILE are the only questions asked from
* here, and both name a file that is already there,
* so the answer is read by the file browser (GETFN,
* below - DECISIONS 8.24): the arrows walk the .OBJ
* files for RUN and the .COB files for COMPILE.
* UPT1 is the type; each sets it before it asks.
UPROMPT LDA UPROW
 STA SCRROW
 LDA UPCOL
 STA SCRCOL
 STZ SCRATR
 JSR PUTS
 LDA #<UBUF
 STA ZPT2
 LDA #>UBUF
 STA ZPT2+1
 LDX UPT1
 LDY #0
 LDA #40
 JMP GETFN


* ---- TKRUN: the boot of a turnkey disk ----------
* COLD comes here when TKNAME is set.  The program
* runs exactly as menu option 6 runs it, and ProDOS
* QUIT follows - after STOP RUN, or after a message
* if it would not load.
TKRUN LDX #15
TKR1 LDA TKNAME,X
 STA FNBUF1,X
 DEX
 BPL TKR1
 JSR DORUN2
 JMP DOQUIT


* where UPROMPT asks - DORUN moves it
UPROW DFB 14
UPCOL DFB 1
* the file type UPROMPT's browser lists
UPT1 DFB 0
UBUF DS 48

* ---- RAMOFF: disconnect /RAM --------------------
* ProDOS makes a RAM disk, /RAM, of the auxiliary
* 64K - which this system uses for itself: the
* editor's lines, the language card's COBOL.AUX.
* /RAM goes unnoticed until a pathname names some
* OTHER volume: ProDOS then searches every online
* volume for it, /RAM included, and its driver runs
* (out of page 2) over memory it no longer owns.
* The turnkey copier's /NEWDISK/PRODOS was the first
* such name, and crashed at $021E (2026-11-08).
* Apple's ProDOS Technical Note #8 is the cure:
* take slot 3 drive 2 out of the device list and
* point its vector at NODEV.
RDEV32 EQU $BF26
RNODEV EQU $BF10
RDVCNT EQU $BF31
RDVLST EQU $BF32
RAMOFF LDA RDEV32
 CMP RNODEV
 BNE RMO1
 LDA RDEV32+1
 CMP RNODEV+1
 BEQ RMOX
RMO1 LDX RDVCNT
RMO2 LDA RDVLST,X
 AND #$F0
 CMP #$B0
 BEQ RMO3
 DEX
 BPL RMO2
 BMI RMOV
* close the gap: entries X+1 .. DEVCNT move down one
RMO3 LDA RDVLST+1,X
 STA RDVLST,X
 CPX RDVCNT
 BEQ RMO4
 INX
 BNE RMO3
RMO4 DEC RDVCNT
RMOV LDA RNODEV
 STA RDEV32
 LDA RNODEV+1
 STA RDEV32+1
RMOX RTS


* ================= THE PREFIXES ==================
* PREFIX.S (in the aux card) has the scheme: */ the
* boot prefix, 0/ ProDOS's own prefix - the program
* directory - and 1/-9/ for data.

* ---- PXINIT: the table, at boot ------------------
* Every prefix empty, then */ = SYSPFX, which SETPFX
* has just read from ProDOS (or made from the boot
* volume's name when there was none).
PXINIT LDX #3
 JSR PXSVC
 LDA #<SYSPFX
 STA ZPT1
 LDA #>SYSPFX
 STA ZPT1+1
 LDY #0
 LDX #2
 JMP PXSVC

* ---- TOSYS / TOWRK: */ in force, and back --------
* The system's own files - the overlays, COBOL.LIB,
* the run-time a turnkey disk is made from - are
* opened by bare name, and a bare name is looked up
* in ProDOS's prefix, which is 0/ and may be a work
* directory on another disk.  So for the length of
* an OPEN the prefix is */, and then it is put back.
* Before the boot has read */ (SYSPFX is cleared at
* COLD) there is nothing to switch to, and nothing
* is switched: LOADLIB and LOADAUX run on the prefix
* ProDOS started us with, which is */ anyway.
TOSYS STZ TSON
 LDA SYSPFX
 BEQ TSX
 JSR MLI
 DFB $C7
 DA TSGP
 BCS TSX
 JSR MLI
 DFB $C6
 DA TSSP
 BCS TSX
 INC TSON
TSX RTS
TOWRK LDA TSON
 BEQ TWX
 STZ TSON
 JSR MLI
 DFB $C6
 DA TSGP
TWX RTS
TSGP DFB 1
 DA WRKPFX
TSSP DFB 1
 DA SYSPFX
TSON DFB 0

* ---- LDSET: */COBOL.SETTINGS, at boot ------------
* Missing, unreadable or not ours: the defaults
* stand - no printer, no prefixes, 0/ = */.  The
* layout is in EQUATES2 (SETBUF).  0/ is put in
* force with SET_PREFIX; if its disk is not in the
* drive that fails, and 0/ stays the boot prefix,
* which is the right answer for a missing disk.
LDSET LDA #<SETNAM
 STA FNAMP
 LDA #>SETNAM
 STA FNAMP+1
 LDA #<SETBUF
 STA FADDR
 LDA #>SETBUF
 STA FADDR+1
 LDA #<SETLEN
 STA FLEN
 LDA #>SETLEN
 STA FLEN+1
 JSR FLOAD
 BCS LSX
 LDA SETBUF
 CMP #$53
 BNE LSX
 LDA SETBUF+4
 STA PRSLOT
 LDA SETBUF+5
 STA PRMODE
* 1/ to 9/, 64 bytes apart from SETBUF+8
 LDA #<SETBUF+8
 STA ZPT1
 LDA #>SETBUF+8
 STA ZPT1+1
 LDA #1
 STA LSN
LS1 LDY LSN
 LDX #2
 JSR PXSVC
 CLC
 LDA ZPT1
 ADC #64
 STA ZPT1
 BCC LS2
 INC ZPT1+1
LS2 INC LSN
 LDA LSN
 CMP #10
 BCC LS1
* and 0/, where ZPT1 has arrived: SETBUF+584
 LDA (ZPT1)
 BEQ LSX
 LDA ZPT1
 STA LSSP+1
 LDA ZPT1+1
 STA LSSP+2
 JSR MLI
 DFB $C6
 DA LSSP
LSX RTS
LSSP DFB 1
 DA 0
LSN DFB 0
* */ in front: the file is the system's, wherever
* 0/ points - and at boot */ is all there is
SETNAM DFB 16
 ASC '*/COBOL.SETTINGS'

* ================= GETFN: THE FILE BROWSER =======
* Every prompt that names a file that is ALREADY
* there - EDIT's Open, RUN, COMPILE, the Place and
* Dictionary questions, FORMAT, QUERY and REPORT's
* Open, Utilities' Copy, Delete, Rename and turnkey
* - reads its answer here (DECISIONS 8.24, the
* user, 2026-12-01).  The design is the word
* processor's Open (WRITER's WPDIR.S) and its
* folders exercise: ONE NAME AT A TIME, in the
* answer field, so whatever was on the screen stays
* there behind the question.
*   type          the name, as GETLN80 always took
*   DOWN / UP     the next / previous entry: the
*                 folders first, shown NAME/, then
*                 the files of the caller's types;
*                 round and round
*   RETURN        on a folder: go into it.  On a
*                 file, or a typed name: the answer
*   LEFT ARROW    browsing, or nothing typed: up one
*                 folder.  Once a letter is typed it
*                 erases, as it always has - on many
*                 //e keyboards it is the only key
*                 that can (the user's call)
*   DELETE        always erases; a browsed name
*                 becomes typed text to edit
*   ESC           cancels
*
* WHY COBOL.SYSTEM.  The library is full - it ends
* at $5FFE and EDIT loads at $6000 - and the aux
* card cannot call ProDOS (GATE.S).  This program
* sits at $2000 under every overlay, so an overlay
* reaches it through the vectors at $2019 and $201C
* (COBOLSYS.S, EQUATES2 XGETFN / XGETFD).
*
* THE CONTRACT IS GETLN80's, so a prompt changes one
* JSR and two loads:
*  in:  SCRROW / SCRCOL = where the answer goes
*       A = the most characters the caller's buffer
*           takes; ZPT2 -> that buffer
*       X = a ProDOS file type to list, 0 = every
*           file;  Y = a second type, 0 = none
*  out: Y = the length, C=1 if ESC.  RETURN on
*       nothing is Y=0 with C=0, as GETLN80 says it
*  GETFND also takes ZPT1 -> a length-prefixed
*  FULL pathname to start in - EDIT's Place starts
*  in */PROCS.  GETFN starts in ProDOS's prefix, 0/.
*
* THE ANSWER IS A PATHNAME, AND THE PREFIX IS NEVER
* CHANGED.  Picked in the folder it started in, it
* is the bare name, exactly what a typist would have
* typed.  Picked in a folder below that, it is a
* partial name - LETTERS/BUDGET.COB - which ProDOS
* puts the prefix in front of by itself.  Anywhere
* else it is the full name.  Nothing else in the
* system has to know the browser moved: Save, the
* object's name and RUN all go on as before.
*
* THE DIRECTORY IS RE-READ ON EVERY ARROW: two or
* three block reads, about a tenth of a second, and
* a disk swapped between keys is noticed instead of
* remembered wrong.  It is read through IOBUF3, the
* third file buffer, and only our own reference
* number is closed - a tool with a file open keeps
* it.  The blocks land in CATBLK; nothing catalogs
* while a name is being asked for.
*
* WHERE THINGS ARE.  The folder being shown is in
* CATPATH ($0E00), length-prefixed, no trailing
* slash; where it started is in GFST.  ZPT2 walks
* the directory entries, so the caller's ZPT2 is
* kept in GFSAV and put back before the answer is
* written through it.

* ---- the browser's variables: TEXT PAGE 2 -------
* Not DS: 236 bytes of buffers would grow this file
* past $2E00, which the COBOL.OS build must end
* under (ERRBUF and the prefixes are there), and
* there is no reason to load empty bytes off a disk.
* $0B00-$0BED is the top of RECBIG - VIEW's records
* and a run's QUERY OF a file - and the compiler's
* staging; none of them is in use while a name is
* being asked for, and none keeps anything there
* from one use to the next.  EQUs, so they come
* BEFORE the code that names them.
GFV EQU $0B00
GFMAX EQU GFV+0
GFT1 EQU GFV+1
GFT2 EQU GFV+2
GFROW EQU GFV+3
GFCOL EQU GFV+4
GFLEN EQU GFV+5
GFIDX EQU GFV+6
GFCNT EQU GFV+7
GFKIND EQU GFV+8
GFGOT EQU GFV+9
GFWANT EQU GFV+10
GFSEL EQU GFV+11
GFWCNT EQU GFV+12
GFFND EQU GFV+13
GFN EQU GFV+14
GFPL EQU GFV+15
GFQ EQU GFV+16
GFTOT EQU GFV+17
GFSKP EQU GFV+18
GFI EQU GFV+19
GFXS EQU GFV+20
GFCUR EQU GFV+21
GFANS EQU GFV+22
GFSAV EQU GFV+23
GFRAW EQU GFV+25
GFST EQU GFV+41
GFPFX EQU GFV+105
GFNAM EQU GFV+171
* GFV+237 is the end

GETFND STA GFMAX
 STX GFT1
 STY GFT2
* the start directory, ZPT1's - refused if it is
* too long to hold, and then 0/ is used instead
 LDA (ZPT1)
 CMP #64
 BCS GFPX
 TAY
GFD1 LDA (ZPT1),Y
 AND #$7F
 STA CATPATH,Y
 DEY
 BPL GFD1
 BRA GFGO

GETFN STA GFMAX
 STX GFT1
 STY GFT2
* ProDOS's prefix.  If there is none the arrows
* simply find nothing: typing still works
GFPX JSR MLI
 DFB $C7
 DA GFGPP
 BCC GFGO
 STZ CATPATH
GFGO LDA ZPT2
 STA GFSAV
 LDA ZPT2+1
 STA GFSAV+1
 LDA SCRROW
 STA GFROW
 LDA SCRCOL
 STA GFCOL
* GET_PREFIX ends in a slash and OPEN will not
* take one
 LDY CATPATH
 BEQ GFG1
 LDA CATPATH,Y
 CMP #$2F
 BNE GFG1
 DEC CATPATH
GFG1 LDY CATPATH
GFG2 LDA CATPATH,Y
 STA GFST,Y
 DEY
 BPL GFG2
 JSR GFRST

* ---- the key loop --------------------------------
GFLOOP JSR GFDRW
 JSR WAITKEY
 AND #$7F
 CMP #$0D
 BNE GFK1
 JMP GFRET
GFK1 CMP #$1B
 BNE GFK2
 JMP GFESC
GFK2 CMP #$0B
 BNE GFK3
 JSR GFPREV
 BRA GFLOOP
GFK3 CMP #$0A
 BNE GFK4
 JSR GFNEXT
 BRA GFLOOP
* LEFT ARROW: erases what was TYPED; otherwise -
* a browsed name showing, or nothing at all - it
* goes up a folder (the user's call, 2026-12-01)
GFK4 CMP #$08
 BNE GFK5
 LDA GFIDX
 CMP #$FF
 BNE GFUPK
 LDA GFLEN
 BEQ GFUPK
 DEC GFLEN
 BRA GFLOOP
GFUPK JSR GFUP
 BRA GFLOOP
* DELETE always erases.  A browsed name stops
* being browsed and becomes typed text, so the
* operator can pick a name and then change it
GFK5 CMP #$7F
 BNE GFK6
 LDA GFLEN
 BEQ GFK5X
 DEC GFLEN
 LDA #$FF
 STA GFIDX
 STZ GFKIND
GFK5X JMP GFLOOP
GFK6 CMP #$20
 BCC GFK5X
* a character.  Over a browsed name it starts a
* fresh name: the operator has stopped browsing
* and started naming
 PHA
 LDA GFIDX
 CMP #$FF
 BEQ GFK7
 STZ GFLEN
 LDA #$FF
 STA GFIDX
 STZ GFKIND
* the folder shown in front counts against the
* caller's buffer too
GFK7 LDA GFPL
 CLC
 ADC GFLEN
 CMP GFMAX
 PLA
 BCS GFFULL
 LDY GFLEN
 STA GFNAM,Y
 INC GFLEN
 JMP GFLOOP
GFFULL JSR BELL
 JMP GFLOOP

* ---- RETURN --------------------------------------
* A browsed folder is not an answer: go into it and
* ask again there.
GFRET LDA GFIDX
 CMP #$FF
 BEQ GFR1
 LDA GFKIND
 BEQ GFR1
 JSR GFDOWN
 JMP GFLOOP
GFR1 LDA GFLEN
 BNE GFR2
* nothing: GETLN80's empty answer, Y=0 and C=0 -
* every caller already reads that as "never mind"
 JSR GFDRW0
 JSR GFZP
 LDY #0
 CLC
 RTS
* The folder goes in front, unless the name typed
* has a slash of its own - 1/CUST, /HD/WORK/X -
* which is a pathname already and is the operator's
* to mean.
GFR2 LDX GFPL
 LDY #0
GFR3 CPY GFLEN
 BCS GFR4
 LDA GFNAM,Y
 INY
 CMP #$2F
 BNE GFR3
 LDX #0
GFR4 STX GFQ
 TXA
 CLC
 ADC GFLEN
* longer than the caller can hold: say so with the
* bell and stay - better than a name cut short
 BCS GFR4X
 CMP GFMAX
 BEQ GFR5
 BCC GFR5
GFR4X JSR BELL
 JMP GFLOOP
GFR5 STA GFANS
 JSR GFDRW0
 JSR GFZP
 LDY #0
GFR6 CPY GFQ
 BCS GFR7
 LDA GFPFX,Y
 STA (ZPT2),Y
 INY
 BRA GFR6
GFR7 LDX #0
GFR8 CPX GFLEN
 BCS GFR9
 LDA GFNAM,X
 STA (ZPT2),Y
 INY
 INX
 BRA GFR8
GFR9 LDY GFANS
 CLC
 RTS

* ---- ESC -----------------------------------------
GFESC JSR GFDRW0
 JSR GFZP
 LDY GFLEN
 SEC
 RTS

* ---- GFZP: the caller's ZPT2 back ----------------
GFZP LDA GFSAV
 STA ZPT2
 LDA GFSAV+1
 STA ZPT2+1
 RTS

* ---- GFRST: a fresh, empty answer ----------------
* after a move to another folder, and at the start
GFRST STZ GFLEN
 LDA #$FF
 STA GFIDX
 STZ GFKIND
* and fall into GFMKP: the folder has changed

* ---- GFMKP: the folder shown in front ------------
* -> GFPFX, GFPL characters:
*   in the start folder       nothing
*   below it                  SUB/ or SUB/SUB2/
*   anywhere else             /VOL/DIR/ in full
GFMKP LDA CATPATH
 BEQ GFMZ
 CMP GFST
 BCC GFMF
 BNE GFM2
* the same length: the same folder?
 TAY
GFM1 LDA CATPATH,Y
 CMP GFST,Y
 BNE GFMF
 DEY
 BNE GFM1
GFMZ STZ GFPL
 RTS
* longer: below the start if it begins with the
* start and a slash comes next
GFM2 LDY GFST
 BEQ GFMF
GFM3 LDA CATPATH,Y
 CMP GFST,Y
 BNE GFMF
 DEY
 BNE GFM3
 LDY GFST
 INY
 LDA CATPATH,Y
 CMP #$2F
 BNE GFMF
 INY
 BRA GFM4S
* full: from the leading slash
GFMF LDY #1
GFM4S LDX #0
GFM4 CPY CATPATH
 BEQ GFM4A
 BCS GFM5
GFM4A LDA CATPATH,Y
 STA GFPFX,X
 INX
 INY
 BRA GFM4
GFM5 LDA #$2F
 STA GFPFX,X
 INX
 STX GFPL
 RTS

* ---- GFUP: up one folder -------------------------
* /VOL/LETTERS becomes /VOL: back over the last
* name to the slash before it.  At /VOL there is no
* higher folder to show, and the bell says so.
GFUP LDY CATPATH
GFU1 CPY #2
 BCC GFUX
 LDA CATPATH,Y
 CMP #$2F
 BEQ GFU2
 DEY
 BRA GFU1
GFU2 DEY
 STY CATPATH
 JMP GFRST
GFUX JMP BELL

* ---- GFDOWN: into the folder showing -------------
* GFNAM is NAME/ - the slash it is shown with goes
* on the front instead.  63 characters is the most
* CATPATH holds; a folder that would pass that is
* refused with the bell.
GFDOWN LDA CATPATH
 CLC
 ADC GFLEN
 CMP #64
 BCS GFDNX
 LDY CATPATH
 INY
 LDA #$2F
 STA CATPATH,Y
 LDX #0
GFDN1 LDA GFNAM,X
 CMP #$2F
 BEQ GFDN2
 INY
 STA CATPATH,Y
 INX
 BRA GFDN1
GFDN2 STY CATPATH
 JMP GFRST
GFDNX JMP BELL

* ---- GFNEXT / GFPREV: the next entry -------------
* Both wrap round: a list that stops at either end
* makes the operator count.  GFIDX $FF is "nothing
* chosen" - the question starts that way, and
* typing puts it back.
GFNEXT INC GFIDX
 JSR GFGET
 BCC GFN9
 STZ GFIDX
 JSR GFGET
 BCC GFN9
* an empty folder: nothing to show
 LDA #$FF
 STA GFIDX
GFN9 RTS

GFPREV LDA GFIDX
 BEQ GFPV1
 CMP #$FF
 BNE GFPV2
* at the top, or nothing shown: count them with an
* index that cannot match, then take the last
GFPV1 LDA #$FF
 STA GFIDX
 JSR GFGET
 LDA GFCNT
 BEQ GFPV9
 SEC
 SBC #1
 STA GFIDX
 JMP GFGET
GFPV2 DEC GFIDX
 JMP GFGET
GFPV9 RTS

* ---- GFGET: entry GFIDX -> GFNAM -----------------
* out: C=0 if there was one; GFKIND 1 a folder, 0 a
*      file; GFCNT = how many entries in all
* THE INDEX SPANS TWO GROUPS, folders then files,
* so the directory is walked twice - one pass meets
* them in the order the directory happens to hold
* them, and a folder between two files reads as an
* accident.  Each pass is asked for the index less
* the entries before it (GFOFS).
GFGET STZ GFCNT
 STZ GFGOT
 JSR GFOFS
 LDA #1
 STA GFWANT
 JSR GFWALK
 BCS GFEX
 LDA GFFND
 BEQ GFE3
 LDA #1
 STA GFKIND
 STA GFGOT
 JSR GFCPN
 LDY GFLEN
 LDA #$2F
 STA GFNAM,Y
 INC GFLEN
GFE3 LDA GFCNT
 CLC
 ADC GFWCNT
 STA GFCNT
 JSR GFOFS
 STZ GFWANT
 JSR GFWALK
 BCS GFEX
 LDA GFFND
 BEQ GFE4
 LDA GFGOT
 BNE GFE4
 STZ GFKIND
 INC GFGOT
 JSR GFCPN
GFE4 LDA GFCNT
 CLC
 ADC GFWCNT
 STA GFCNT
 LDA GFGOT
 BEQ GFEX
 CLC
 RTS
GFEX SEC
 RTS

* ---- GFOFS: which match of THIS pass -------------
* A borrow means the entry was in an earlier group;
* $FF is the index that never matches.
GFOFS SEC
 LDA GFIDX
 SBC GFCNT
 BCS GFOF1
 LDA #$FF
GFOF1 STA GFSEL
 RTS

* ---- GFCPN: GFRAW -> GFNAM, GFLEN ----------------
GFCPN LDX #0
GFC1 CPX GFRAW
 BCS GFC2
 LDA GFRAW+1,X
 STA GFNAM,X
 INX
 BRA GFC1
GFC2 STX GFLEN
 RTS

* ---- GFWALK: one pass over the folder ------------
* in:  GFWANT 1 folders, 0 files of the types
*      GFSEL  which match to take
* out: C=1 if the folder would not open;
*      GFWCNT how many matched; GFFND 1 if GFSEL
*      was reached, its name in GFRAW
* Four bytes of block links, then thirteen entries
* of thirty-nine - the same walk as CATALOG's.
GFWALK STZ GFWCNT
 STZ GFFND
 LDA CATPATH
 BEQ GFWX
 JSR MLI
 DFB $C8
 DA GFOPP
 BCS GFWX
 LDA GFOPP+5
 STA GFRDP+1
 STA GFCLP+1
GFW1 JSR MLI
 DFB $CA
 DA GFRDP
 BCS GFWD
 LDA GFRDP+6
 ORA GFRDP+7
 BEQ GFWD
 LDA #<CATBLK
 CLC
 ADC #4
 STA ZPT2
 LDA #>CATBLK
 ADC #0
 STA ZPT2+1
 LDA #13
 STA GFN
GFW2 JSR GFONE
 CLC
 LDA ZPT2
 ADC #39
 STA ZPT2
 LDA ZPT2+1
 ADC #0
 STA ZPT2+1
 DEC GFN
 BNE GFW2
 BRA GFW1
GFWD JSR MLI
 DFB $CC
 DA GFCLP
 CLC
 RTS
GFWX SEC
 RTS

* ---- GFONE: the entry at ZPT2 --------------------
* Byte 0: the storage type in the high nibble, the
* name's length in the low.  0 is a deleted entry,
* $E and $F the two headers, $D a folder.  The file
* type is byte $10.
GFONE LDA (ZPT2)
 BEQ GFO9
 AND #$F0
 CMP #$E0
 BCS GFO9
 CMP #$D0
 BNE GFOF
 LDA GFWANT
 BEQ GFO9
 BRA GFOM
GFOF LDA GFWANT
 BNE GFO9
 LDA GFT1
 BEQ GFOM
 LDY #$10
 LDA (ZPT2),Y
 CMP GFT1
 BEQ GFOM
 LDX GFT2
 BEQ GFO9
 CMP GFT2
 BNE GFO9
GFOM LDA GFWCNT
 CMP GFSEL
 BNE GFO8
 LDA (ZPT2)
 AND #$0F
 STA GFRAW
 TAY
 BEQ GFO8
GFO1 LDA (ZPT2),Y
 STA GFRAW,Y
 DEY
 BNE GFO1
 LDA #1
 STA GFFND
GFO8 INC GFWCNT
GFO9 RTS

* ---- GFDRW: the answer field ---------------------
* GFDRW with the cursor, GFDRW0 without (on the way
* out, so no stray _ is left).  The folder in front
* and the name, then spaces to the caller's width -
* the whole field each time, as GETLN80 does, so
* nothing needs erasing.  A path longer than the
* field shows its right-hand end: the name being
* chosen is the part that matters.
GFDRW LDA #1
 STA GFCUR
 BRA GFDR0
GFDRW0 STZ GFCUR
GFDR0 LDX GFROW
 JSR SCRADDR
 LDA GFCOL
 STA SCRCOL
 LDA GFPL
 CLC
 ADC GFLEN
 STA GFTOT
 STZ GFSKP
 CMP GFMAX
 BCC GFDR1
 SEC
 SBC GFMAX
 CLC
 ADC #1
 STA GFSKP
GFDR1 LDX GFSKP
 STZ GFI
GFDR2 CPX GFTOT
 BCS GFDR5
 CPX GFPL
 BCS GFDR3
 LDA GFPFX,X
 BRA GFDR4
GFDR3 TXA
 SEC
 SBC GFPL
 TAY
 LDA GFNAM,Y
GFDR4 STX GFXS
 JSR CONV
 JSR PUTC
 LDX GFXS
 INX
 INC GFI
 BRA GFDR2
GFDR5 LDA GFI
 CMP GFMAX
 BCS GFDR6
 LDA #$20
 JSR CONV
 JSR PUTC
 INC GFI
 BRA GFDR5
GFDR6 LDA GFCUR
 BEQ GFDR7
 LDA GFTOT
 SEC
 SBC GFSKP
 CMP GFMAX
 BCC GFDR8
GFDR7 RTS
* the cursor goes just after the last character
GFDR8 CLC
 ADC GFCOL
 STA CCOL
 LDA #$5F
 JSR CONV
 JMP PUTAT

* ---- MLI parameters ------------------------------
GFGPP DFB 1
 DA CATPATH
GFOPP DFB 3
 DA CATPATH
 DA IOBUF3
 DFB 0
GFRDP DFB 4
 DFB 0
 DA CATBLK
 DA 512
 DA 0
GFCLP DFB 1
 DFB 0
