# Uranai Sensation in English (MSX2)

English translation of **Konami's Uranai Sensation** (コナミの占いセンセーション, Konami, 1988) for MSX2. It is a fortune-telling program with four arts: blood type affinity, omikuji (fortune slips from a shrine), Western horoscope and palmistry. You register each person with a name, date, time and place of birth, blood type and sex, and the game tells their fortune.

The release is an **IPS patch** for the disk image. No disk is included: you need your own copy of the original game.

![Title screen](images/title.png)

## What the translation has

* **All the text in English**, translated from the Japanese: list of people, registration, affinity, omikuji, horoscope, palmistry (questions, summary and results) and printer output.
* **Its own 6-pixel Latin font**. The name keyboard also has accented letters and Ñ.
* **Redrawn graphics where the original had Japanese labels**: omikuji tablets and scrolls, calendar, horoscope buttons and title, affinity sign, balloons, palmistry chart and headers, and the birthplace map.
* The summary of palm lines and the results menu, which were in vertical columns, are now **lists**.
* Dates use **years 19xx** instead of the Showa era.
* **A bug of the original is fixed**: on the palm line screen, ← with a new person filled the screen with garbage.
* The text is compressed in the extra RAM, so **an MSX2 with 128 KB is necessary**. With 64 KB, the game shows a message and stops.

| | |
|---|---|
| ![Main menu](images/menu.png) | ![Omikuji](images/omikuji.png) |
| ![Horoscope](images/horoscope.png) | ![Affinity](images/affinity.png) |
| ![Palmistry chart](images/palmistry_chart.png) | ![Palmistry](images/palmistry.png) |

## Downloads

In [`releases/`](releases/):

| File | Contents |
|---|---|
| `UranaiSensation_EN_v1.0.ips` | IPS patch for the main dump. SHA-1 `65e761b6b491a2a9df20ebaf6d18f355bead3d23`. |
| `UranaiSensation_EN_v1.0alt.ips` | IPS patch for the alternative dump "(ja)". SHA-1 `7452dd4feb9661f36672e9c2bea6a6d0f0d21b48`. |

Each patch works **only** with its own image. Both give the same translated disk:

| Disk | Patch | Size | SHA-1 |
|---|---|---|---|
| `Konami's Uranai Sensation. Fortune Teller (1988)(Konami)(JP).dsk` | `v1.0` | 720 KB | `f9499b9797c3bfe57623d5f82b578eb04787b364` |
| `Uranai Sensation. Fortune Teller (1988)(Konami)(ja).dsk` | `v1.0alt` | 720 KB | `ed476ec5e77b39a2d9ba4df3b5eca50938131a48` |
| Result with either patch | | 720 KB | `0a552173c785b35e6b5e08b5c655f159ab68f778` |

The two dumps differ only in the two sectors of the list of people (59Eh-59Fh). The main dump has a sample record there. The "(ja)" dump has them empty, as after a format (all E5h). The alternative patch also writes those two sectors, with the empty list of the translation.

Any IPS patcher works, for example [Floating IPS](https://www.smwcentral.net/?p=section&a=details&id=11474) (`flips --apply UranaiSensation_EN_v1.0.ips original.dsk translated.dsk`) or Lunar IPS. Check the SHA-1 of the disk before and after: other dumps do not work.

The game saves the list of people on the disk, so the disk must not be write-protected.

Tested in openMSX with the Sony HB-F900 (MSX2 with 128 KB), through all the sections. Not tested: printer output and real hardware.

## How to play

* **Cursor keys** to move, **SPACE** to choose and to advance the text.
* Icons of the list: **MENU** opens the fortune-telling arts, **INPUT** registers a new person, **DISPLAY** shows a person's data and **DELETE** removes a person.
* Names have up to **5 letters**, so that they fit in the box of the list.
* The logo of the title screen, the red characters that appear over some screens and the 手相 sign on the palmistry table stay in Japanese: they are decorative.

## How to build

You need **Python 3** and **sjasmplus** in the PATH (checked with sjasmplus 1.24.0). The repository contains no part of the game: the build reads the code and the data from **your own disk**.

```sh
# 1. Copy your original disk as orig.dsk next to build.py (check the SHA-1 above)
#    (or set another path in the URANAI_ORIG variable; for sjasmplus, use SJASMPLUS)
# 2. Build the translated disk: uranai_en.dsk (and uranai_en_test.dsk, with two test people)
python3 build.py
# 3. Make the patch: the result is the same IPS as in releases/
python3 tools/ips.py
# Patch for the "(ja)" dump: copy that disk as orig_alt.dsk (or use URANAI_ALT)
python3 tools/ips.py --alt
```

The build always starts from the main dump. The alternative patch goes from its own dump to the same disk.

## Repository contents

| Folder | Contents |
|---|---|
| `text/` | The English texts: interface and menus (`ui.txt`), affinity (`blood_type.txt`), omikuji, horoscope and palmistry. |
| `src/` | `eng.asm`: the new loader, the compressed text engine and the code patches. `gender.asm`: gender endings, from the Spanish version. |
| `tools/` | Character set and Latin font, compression, word wrap, name keyboard, reading of the original disk and patch creation. |
| `gfx/` | The redrawn graphics. |
| `build.py` | Builds the disk from your `orig.dsk`. |
| `docs/` | Technical documentation and lessons. |
| `images/` | Screenshots. |
| `releases/` | The IPS patches. |

## Documentation

* [Technical documentation](docs/DOCUMENTATION.md): disk layout, modules, routines, text and record formats, how the translation works and the bug of the original.
* [Lessons](docs/LESSONS.md): what this project taught, useful to translate other MSX games.

There is also a [Spanish version](https://github.com/araubi/Konami-s_Uranai_Sensation_Castellano).

## Credits

* **Konami's Uranai Sensation** (1988): Konami.
* **English translation** (2026): direction, araubi.
* Reverse engineering, translation, code, redrawn graphics, tests and documentation: developed with Claude (Anthropic).
* No third-party disassembly or earlier translation was used.
* Tools: sjasmplus and openMSX.

## License and notices

* **Original code and tools** (`build.py`, `src/`, `tools/`): MIT license, see [LICENSE](LICENSE).
* **Translation, documentation, Latin font and graphic edits** (`text/`, `docs/`, this README, `tools/font6.txt`, `gfx/`): CC BY-NC-SA 4.0, see [LICENSE-CC](LICENSE-CC).
* **These licenses do not cover the original game.** Uranai Sensation, its code, graphics, music and texts belong to Konami and its authors. The graphics in `gfx/` are edits of the originals: the changes are ours, the base is Konami's. The screenshots in `images/` show the game and are not covered either.
* This is a non-profit tribute. The repository contains no disk, original or translated, and no dump of the game. If a rights holder asks, it will be removed.
