# Technical documentation of Uranai Sensation (Konami, 1988, MSX2)

These notes come from the Spanish translation (October 2026) and the English one (December 2026). They help to understand the patch and to disassemble the game: where each item is on the disk, how it loads, how the text works and what traps there are.

All addresses are hexadecimal. "Disk" is the byte offset in the 720 KB .dsk image.

## 1. Source image

| Item | Value |
|---|---|
| Game | Konami's Uranai Sensation (Fortune Teller), Konami 1988, MSX2, Japanese disk |
| SHA-1 of the original .dsk | `f9499b9797c3bfe57623d5f82b578eb04787b364` |
| Variants | dumps [a], [a2], [a3] and "(ja)" exist; the notes are for the original above |
| Test machine | openMSX with Sony HB-F900 (MSX2) |

All the notes refer to that image. With another dump, the offsets can change.

## 2. Disk layout and loading

- The disk has no useful file system. The game reads loose sectors.
- The boot sector reads 8 sectors from sector 234 (disk `1D400h`) to `8200h`. That block is the **resident**.
  - To go from a resident address to the disk: `disk = address + 1D400h - 8200h`.
- The game loads the rest by sectors with BDOS 1Ah/2Fh, through routine `8908h` (with `8926h`).
- The disk is almost full: the original has only 6 free sectors.
- The game uses 64 KB of RAM. It does not touch the mapper ports and has almost no free RAM (`E600h-EAFFh` and little more).

### Screen modules

Each screen loads its code at `9200h`/`9800h`/`9C00h`. In the table, R is the constant to add to the RAM address to get the disk offset.

| Module | Loads at | Disk | R (disk = address + R) |
|---|---|---|---|
| Resident | 8200h | 1D400h | 1D400h − 8200h |
| List of people (64h) | 9800h | C400h | 2C00h |
| Registration (6Fh) | 9C00h | DE00h | 4200h |
| DISPLAY (7Dh) | 9C00h | FA00h | 5E00h |
| Affinity / blood type (AAh) | 9800h | 15400h | 15400h − 9800h |
| Affinity advice box | 9800h | 16000h | 16000h − 9800h |
| Horoscope, ascendant (B8h) | 9800h | 17000h | 17000h − 9800h |
| Horoscope, menu (BCh) | 9800h | 17800h | 17800h − 9800h |
| Palmistry, line screen | 9200h… | 1A000h… | 10E00h |
| Palmistry, results | 9800h | 1A600h | 1A600h − 9800h |
| Palmistry, questions | 9800h | — | 10200h (e.g. 98ACh → 19AACh) |
| Omikuji | — | — | 8200h |

## 3. Resident routines

| Address | Function |
|---|---|
| 8221h | HL += A (table index) |
| 8275h / 827Bh | Single message: `[x][y] text FF` |
| 827Eh | Draws one text character; calls 8BEAh and copies with the VDP |
| 82AEh → 8DA0h | Sends 1bpp glyphs to the VRAM |
| 82CCh → 8FC6h | Unpacks RLE fonts. IX points to a list of 5-byte entries: `80, source (2), first code, colour`; a 0 ends the list |
| 8ED2h | Labels made of consecutive glyphs of the font: `[n][first code]` |
| 8B42h | Printer of interface texts (menus, labels) |
| 8834h / 8841h | Input read |
| 8908h / 8926h | Disk sector read |

## 4. Input

The bits of the input byte are: 0 up, 1 down, 2 left, 3 right, 4 space, 5 M, 6 RETURN, 7 ESC.

- `D1C9h` holds the keys that are down now.
- `D1C8h` holds the keys that went down in this frame.

## 5. Text

### Font

- The font is 8×8 and is in VRAM page 1 (y = 256…319), with 256 slots.
  - Code c is at x = (c & 1Fh) × 8, y = 256 + (c >> 5) × 8.
- The game copies the glyphs with HMMM, 8 px wide and with background.
  - **x must be even**: the VDP ignores the low bit.
- Codes common to all the game (00h-52h):

| Code | Contents |
|---|---|
| 00 | space |
| 01-35 | hiragana |
| 36-3F | digits |
| 40-42 | A, B, O (blood types) |
| 43 / 44 | ゛ / ゜ |
| 45 / 46 | 、 / 。 |
| 48 / 49 | 「 / 」 |
| 4B | ー |
| 4F | ♥ |
| 50 | ↵ |
| 51 / 52 | ? / ! |

- Codes 53h-FAh are kanji and katakana of each scene: each screen loads its own.

### Control codes

| Code | Function |
|---|---|
| FF | end of text |
| FE | new line |
| FD | toggles "direct" mode (katakana: the code is the font slot as it is) |
| FC | name of the person |
| FB | not identified |

Out of direct mode:

- BEh-D1h are kana with ゛ (table at `919Fh`). The ゛ mark goes on the line above.
- D2h-D6h are kana with ゜.
- D7h-FAh are pairs such as きゃ (table at `91B8h`).

### The four kinds of text

1. Long texts, with an interpreter in each module that calls `827Eh`.
2. Single messages with `8275h`/`827Bh`, in the format `[x][y] text FF`.
3. Labels made of consecutive glyphs of the font (`8ED2h`). One example is the menu 血液型相性占い / おみくじ / 西洋占星術 / 手相占い.
4. Graphics: omikuji tablets and scrolls, horoscope buttons, palm chart, map of Japan, name grid, Showa era dates…

### Where each block of text is (disk)

| Block | Disk | Notes |
|---|---|---|
| Omikuji | 76B00h-79FFFh | 422 sentences in fixed 32-byte slots, 2 lines of about 14 letters |
| Horoscope (12 signs × 4 topics) | 2CF8Eh-2FBF6h | loads at D300h in 2-sector chunks |
| Blood type | 3FC92h-4539Fh and 1F800h-1FBFFh | affinity, parents and children, work, general |
| Palmistry, questions | 1AFFFh-1B421h | there is another copy at 15E00h |
| Palmistry, results | 24000h-24FFFh | 4 chunks of 2 sectors to D300h. Each record: 3 header bytes + text + FF. Its own font is in sector 333 |
| Printer messages | 1F000h | with copies in several modules (sectors 15, 17, 19, 76, 145, 172, 190, 214) |

## 6. Records of people

- The records are in RAM at `D700h + 48 × i` and on the disk from `B3C00h` (sector 59Eh).
- Record format:

| Offset | Contents |
|---|---|
| +00h | name |
| +16h | sex: 0 male, 1 female |
| +1Ch | palmistry: 19 bytes, the variant chosen for each palm line. FFh = not marked |
| +2Fh | not identified |

- The original disk has a sample record in slot 1 (name ああああ), with zeros in the palm data. The other slots hold FFh.

## 7. Palmistry, line screen

| Address | Use |
|---|---|
| 9219h | current line |
| 921Bh-922Dh | variant chosen for each line; 9A71h/9A7Ah copy it from the record (+1Ch) |
| 9231h | variant on the screen (FFh = none) |
| 9232h | number of variants of the current line |
| 9CA1h | pointer to the variant of the current line |

- Right (`9C72h`) adds 1 and wraps to 0.
- Left is at `9C88h`.
- The interpreter of the screen is around `9340h-9410h`.

### Bug of the original

Left does `SUB 1` and wraps only on carry. If the line is not marked (FFh), the result is FEh. The game then tries to write the text of variant FEh and fills the screen with garbage.

- It occurs in the Japanese original with any person registered in an empty slot.
- To reproduce it, enter palmistry with a new person and press ← on the line screen.
- Fix in the translation, at disk `1AA88h` (`9C88h`):

```
original: ED 5B A1 9C  1A  D6 01  30 04  3A 32 92  3D  12  18 E8
fix     : ED 5B A1 9C  1A  3D  FE FE  38 04  3A 32 92  3D  18 E7
          LD DE,(9CA1h) / LD A,(DE) / DEC A / CP FEh / JR C,+4 /
          LD A,(9232h) / DEC A / JR 9C7Fh   (9C7Fh = LD (DE),A of the Right routine)
```

## 8. Other useful tables (in RAM, in the loaded module)

| Address | Contents |
|---|---|
| A953h | Main menu: pink highlight. 4-byte entries: rows, width, y, x |
| D517h | Main menu: cursors (disk offset) |
| A9EEh | List: positions of the names |
| EEEDh | Registration: cursor table that the menus share (disk offset). Entries `y, x, 0` |
| 9936h / 9987h / 99D2h | Affinity: structures of the balloon menus: cursor pointer, text pointer, D234h, rows, columns |
| 9B5Bh | Affinity: highlight per option (rows, width, y, x) |
| A47Eh | Omikuji: copy of the text box to the screen (16×32 in the original) |
| A408h | Omikuji: table of tiles that go to the VRAM |

## 9. How the translation works

`build.py` always starts from the untouched original disk. It applies the changes with `pt(offset, old, new)`, which checks the original bytes before it writes. If the disk is not the expected one, the build fails.

- **Latin font** (`tools/font6.txt`, 6×8): it uses codes 01h-52h, which no scene overwrites (the scenes load their glyphs from 53h). The table is in `tools/charset.py`. The advance of the interface printer (8B42h) becomes 6 px. The English version takes three codes of the Spanish one for `&`, `'` and `-`.
- **Texts** (`text/`): lines `OFFSET|text`. `/` breaks the line, `@XX,YY:` places a line and `{N}` is the name of the person.
- **Compression and mapper**: the Latin text does not fit on the disk or in the 64 KB of the original. Byte pair encoding packs the long texts (`tools/bpe.py`, tokens 5Eh-EFh), which go to mapper segments 4-6. A new loader (`src/eng.asm`, in sector 251) copies the new resident code to 8003h-81FFh and the text to the extra RAM. "Virtual chunks", unpacked at DB00h, replace the reads of the Japanese text. For this reason, **an MSX2 with 128 KB is necessary**.
- **Gender** (`src/gender.asm`, at 7FA0h of each text segment): the Spanish version uses it for the endings `{o}`/`{a}`. The English texts do not have these marks. The routine stays so that both versions share the same engine.
- **Graphics** (`gfx/`): edits per pixel (`offset:nibble → colour`). In `gfx/raw/`: the omikuji scrolls, the palmistry chart, the headers of its questions and two entries of the tile map of the horoscope title.
- **Gaps**: a short text goes in the place of the original one, and a long text leaves a 3-byte stub (`F0` + part number) and a gap. Some gaps hold new code. `NOINPLACE` in `build.py` lists the texts that must always use a stub. The build shows `OVERWRITTEN` if a later patch covers a text.

## 10. How it was tested

- **openMSX through its control socket**: a Python script sends Tcl commands. It presses keys (`keymatrixdown/up`), takes screenshots (`screenshot -raw`) and saves or loads states. The emulation is paused between steps, so the result does not depend on the speed of the computer.
- **Source of each pixel**: a comparison of the VRAM of the Japanese game with the disk, tile by tile (8×8, 32 bytes), gives the disk offset of each pixel on the screen.
- **Useful Tcl commands**:
  - To find what writes a variable: `debug set_watchpoint write_mem {921Bh 922Dh} {} {lappend ::wl [format %04x [reg pc]]}`.
  - To find the variables of a screen: dump the 64 KB before and after a key press, and compare.
  - To map what each screen loads: log the sector reads at 8908h.
- **Save states**: the compressed text is in RAM from boot. After each new build, make the save states again.

## 11. Credits

- Game: © Konami 1988.
- English translation: direction, araubi. Reverse engineering, translation and code: developed with Claude (Anthropic).

Documentation under CC BY-NC-SA 4.0 (see LICENSE-CC).
