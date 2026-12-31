# Lessons from the translation of Uranai Sensation

What this Japanese MSX2 disk taught, useful for other games. The details of the game are in the [technical documentation](DOCUMENTATION.md).

## How to set up a translation
- **Always build from the untouched original.** The script (`build.py`) checks the old bytes before each patch with `pt(offset, old, new)`. Each version is reproducible, and a wrong patch fails in the build, not in the game.
- **Keep the texts out of the code.** Use one file per kind of text, with lines `OFFSET|text` and `@x,y:` to move a line. Changes from testers (shorten, move) then need no assembler.
- **Full disk and little RAM.** The text did not fit, so byte pairs in the mapper (128 KB) hold it. This is a new requirement: say so in the README.
- **Gaps.** Before you put a routine in a gap of a module, check that the gap held text that you already replaced. One routine covered a menu descriptor and hung the registration.

## A second language on the same engine
- **Translate from the original, not from the first translation.** Meaning lost in the first one does not come back.
- **Shorter text can also break the game.** A text that fits goes in its original place, and there it covered code that used the gap of the longer Spanish text. Make the build check that no patch covers a text.
- **Review each highlight and cursor.** Their widths depend on the words. Put the words and the widths in the same table.
- **Free codes for new signs.** `&`, `'` and `-` took the codes of letters that English does not use.
- **Repeated tiles.** The same tile can be on the disk several times. To find the right copy, take the one that follows the tile on its left.

## Screen and font
- **HMMM ignores the low bit of x.** Glyphs must be at an even x, or they shift.
- **Glyphs with background.** An 8 px glyph with background loses 2 px on the right if the next one comes 6 px later (it happened with the ♥). Draw it apart, 2 px to the left, and move the cursor arrows by the same amount.
- **Margin in the boxes.** The black background of the text must not touch the frame. When you shorten or move a text, also adjust the cursor table and the highlight table (usually rows, width, y, x per option).
- **Boxes of fixed size.** It is easier to shorten the text than to enlarge the box.
- **A shorter text in the same place leaves remains.** Pad it with spaces (`Male  ` covers `Female`).
- **Names of people.** Count them at their maximum length in the word wrap. If not, the line with the name does not fit.

## Tests and debugging in openMSX
- **.omr replays from the tester** are the best way to reproduce their bugs.
  - openMSX 20 cannot open a replay made with openMSX 21.
  - The disk must be in the pool with the same SHA-1. Also ask for the tester's .dsk, which holds the saved data.
  - Any key or loadstate of yours stops the replay: load it again.
- **To find variables**, dump the 64 KB, press a key, dump again and compare. A `write_mem` watchpoint that logs `[reg pc]` then gives the routine that writes them.
- **Save states keep the old build.** If the engine or the text is in RAM, make the states again after each build. If not, the screen shows the wrong texts.
- **Always compare with the Japanese original in the same state.** The palmistry bug (← on an unmarked line) was in the original. This changes the fix and how to explain it.
- **Sample data on the disk.** Before you clear a sample record with FF, check which values the game expects. The original had zeros, and FF showed the hidden bug.
