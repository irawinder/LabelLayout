# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A single-file Processing (Java) sketch, `LabelLayout/LabelLayout.pde`, that renders
printable A4 mailing-label sheets as TIFF images for the yearly family card
mailing: a sheet of our own return-address labels, plus recipient sheets for
friends abroad and friends in Japan (one continuous run, foreign first).
There is no build system, no tests and no linter.

## Running

- Open `LabelLayout/LabelLayout.pde` in the Processing IDE (4.x, installed at
  `/Applications/Processing.app`) and press Run. Everything happens once in
  `setup()`; the window just shows the last sheet drawn.
- `processing-java` is not on PATH. It can be installed from the IDE
  (Tools → Install "processing-java"), after which
  `processing-java --sketch="$PWD/LabelLayout" --run` runs it headless-ish.
- The sketch folder must stay named `LabelLayout` to match the `.pde` file.
- Verify changes by running the sketch and looking at the TIFFs in
  `LabelLayout/output/<YEAR>/`; there is no other check.

## Yearly workflow

`README.md` has the full yearly steps: set `String YEAR`, add
`address/<YEAR>/` inputs, run (sheets go to `output/<YEAR>/`, overwriting
that year's previous run), print. Keep it up to date when the workflow
changes.

Address inputs are generated, not hand-made: `../export_addresses.py <YEAR>`
(in the parent `Contacts` folder, outside this repo) reads the "All" tab of
`../FamilyContacts.xlsx` and writes `LabelLayout/address/<YEAR>/`. Fix label
text in the spreadsheet or that script, not in the sketch.

Points that matter when editing code:
- Address files are read with `loadTable()` without the `"header"` option, so
  every row becomes a label; the exports must have no header row.
- All address data and outputs are gitignored (`*.csv`, `*.tsv`, `*.tiff`,
  `output/`). They hold real people's home addresses: don't print them,
  commit them, or send them anywhere.

## How the sketch is laid out

- Units: everything is specified in millimetres and converted with
  `DOTS_PER_MM = 12`. The canvas is `size(2520, 3564)` = A4 at 12 dots/mm;
  `size()` takes literals, so it must be updated by hand if `DOTS_PER_MM`
  changes.
- `LabelSheet` holds one label-stock geometry (rows, cols, sheet margins,
  label size, gaps, two `PFont`s) and converts mm to dots. Two stocks are
  configured, named after their product numbers:
  - `sheet_75227`: 3 × 9 small labels, used for the return-address sheet.
  - `sheet_72212`: 2 × 6 larger labels, used for the recipient labels.
- `setup()` runs two passes, each the same pattern: white background,
  translate to the sheet margin, loop columns then rows (so labels fill
  column-major, top to bottom), translate into each label cell, draw text,
  then `saveSheet()` one TIFF per page (`save()` plus a `sips` call that
  stamps `DOTS_PER_MM * 25.4` dpi; without it the TIFF is 1 dpi and prints at
  the wrong scale, which is why this is macOS-only). The recipient
  pass treats foreign then Japan rows as one sequence (`addressCounter` runs
  over both; rows past `foreignCount` are Japan) so Japan labels continue on
  the last foreign sheet. Each cell calls `drawForeignLabel()` or
  `drawJapanLabel()`, which set their own font and offsets. Sheets are saved
  as `Addresses_<n>.tiff`, numbered from 1.
- Column order is positional (`getString(row, index)`), so it is coupled to
  the spreadsheet export:
  - family: name1, name2, building, street, city, country
  - foreign: name1, name2, street, city, country
  - japan: postcode, address, building, name1, name2
- Fonts are pre-built `.vlw` files in `LabelLayout/data/` (made with
  Tools → Create Font). HannotateSC is used for Latin-script labels; Japan
  labels use `japanFont` (`Courier-48.vlw`), which is the one containing the
  Japanese glyphs (hence its ~93 MB size). A new size or font needs a new
  `.vlw` generated in the IDE.
- Commented-out `rect()` blocks draw label borders; uncomment them to check
  alignment against the label stock.
