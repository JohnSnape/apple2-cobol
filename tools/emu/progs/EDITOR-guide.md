### EDITOR, an editor written in COBOL

`EDITOR` is a copy of the system's own editor, written in the COBOL this disk compiles. It shows how far the language goes: Apple-key commands, full-screen display, and lines kept in a relative file as a linked list. It is 475 lines, so its listing is not printed here. Open `EDITOR.COB` in the system's editor to read it.

It is already compiled. Choose **6** and run `EDITOR`. The first time, it makes its work file, `EDITOR.WRK`, and says:

```
EDITOR.WRK was missing, or left open.
It starts empty.  Press RETURN, DELETE.
```

Press RETURN, then DELETE. It does this because a COBOL program cannot write those two characters for itself. After that it starts straight away.

The keys are EDIT's own:

| Key | What it does |
|---|---|
| **OA-N**, **OA-O**, **OA-S** | New, Open, Save |
| **OA-G** | Go to a line |
| **OA-↑ / OA-↓** | Select lines; `>` in column 1 marks them |
| **SA-I** | Insert a blank line above |
| **SA-D** | Delete the line |
| **SA-K** | Insert or overtype |
| **SA-↑ / SA-↓** | Page up, page down |
| **SA-← / SA-→** | Start of the line, end of the line |
| **Ctrl-C**, **Ctrl-X**, **Ctrl-P** | Copy, Cut, Paste whole lines |
| Arrows, **TAB**, **RETURN**, **DELETE** | The same as in EDIT |
| **ESC** | Cancels a question, ends a selection, or leaves |

How it differs from EDIT:

- **It is slower.** Pause a moment after RETURN while it redraws the screen, or the first letters of the next line are lost.
- **Type the whole file name,** such as `MYPROG.COB`. EDITOR does not add the `.COB`, and the arrow keys do not list files.
- **It opens only files it saved itself.** EDIT's files have lines of different lengths, and a COBOL program can read only records of one length. EDITOR says `Cannot: file status 37` for one of those. Going the other way works: EDIT opens, and COMPILE compiles, what EDITOR saves.
- **Leaving does not lose your work.** The text and the clipboard stay in `EDITOR.WRK`, and the next run carries on from there. If the computer is turned off while EDITOR is running, the text in it is lost, and the next run starts empty with the message above.
- **RETURN alone at `Save as?`** uses the name the program already has.
- **It cannot** print, or place a procedure, query or report.
- **If it says `The disk is full` while opening a file,** do not save. Delete some files to make room, then open the file again.
