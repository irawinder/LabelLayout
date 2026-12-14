# LabelLayout

A [Processing](https://processing.org) sketch that lays out printable A4
mailing-label sheets for the yearly family card mailing. One run produces:

- a sheet of Winder return-address labels
- recipient sheets: friends outside Japan first, then friends in Japan
  (Japanese address order and font), in one continuous run so no sheet is
  left half empty between the two groups

Each sheet is saved as a TIFF sized for A4 at 12 dots per mm.

## Requirements

- macOS. The sketch uses the built-in `sips` command to set each sheet's
  print resolution.
- Processing 4 (the IDE). No libraries needed.
- Python 3 with `openpyxl`, to run `export_addresses.py`, which lives with the
  contact list in the parent folder (`Contacts/Label Printing/`, with
  `FamilyContacts.xlsx` one level above that, in `Contacts/`),
  outside this repo.

## Folder layout

```
LabelLayout/                  sketch folder (name must match the .pde)
  LabelLayout.pde             the sketch
  data/                       pre-built .vlw fonts
  address/<YEAR>/             input address files     (gitignored)
  output/<YEAR>/              generated label sheets  (gitignored)
```

Address data and generated sheets hold real home addresses, so they are never
committed (`.gitignore` excludes `*.csv`, `*.tsv`, `*.tiff` and `output/`).
Back them up some other way.

## Making a new year's labels

### 1. Point the sketch at the new year

At the top of `LabelLayout.pde`, change:

```java
String YEAR = "2026";
```

### 2. Add the address files

From the parent folder of this repo (`Contacts/Label Printing/`), run:

```
python3 export_addresses.py 2026
```

It reads the **All** tab of `Contacts/FamilyContacts.xlsx` (rows with Status `Ready`)
and writes `LabelLayout/address/<YEAR>/` with these three files. It also prints
every line that changed since last year. See `../README.md` (in `Label Printing`) for how the
spreadsheet columns map to label lines and for one-year label changes.

The sketch reads columns by position and has no header-row handling: **every
row prints as a label, so the files must not have a header row.** The export
script writes none. Empty cells are fine.

| File | Source | Columns, in order |
| --- | --- | --- |
| `winder_family.tsv` | Copied from last year by the script; edit by hand, tab-separated, one row | name line 1, name line 2, building, street, city, country |
| `foreign.csv` | `export_addresses.py` (non-Japan rows) | name line 1, name line 2, street, city (with state and zip), country |
| `japan.csv` | `export_addresses.py` (Japan rows) | postcode, address, building, name line 1, name line 2 |

Extra columns after these are ignored. Update `winder_family.tsv` if our own
address has changed. Don't hand-export CSVs from Excel: the script keeps the
UTF-8 encoding and accents that the Excel export can lose.

### 3. Run

Open `LabelLayout/LabelLayout.pde` in Processing and press Run, or run it from
Terminal (after installing `processing-java` once from Tools → Install
"processing-java"):

```
processing-java --sketch="$PWD/LabelLayout" --output=/tmp/labellayout-build --force --run
```

The sketch does all its work in `setup()`, prints `Finished.`, and writes to
`LabelLayout/output/<YEAR>/`:

- `Winder_Address.tiff`: 27 return-address labels (3 × 9, stock 75227)
- `Addresses_1.tiff`, `_2`, …: 12 labels per sheet (2 × 6, stock 72212).
  Foreign labels come first; Japan labels start right after the last one,
  on the same sheet if there's room. Only the final sheet can have blanks.

Each sheet is saved and then stamped with a print resolution of 304.8 dpi
(120 pixels per cm) by `sips`, so it prints at exactly 210 × 297 mm with no
editing. If the Processing console shows a `sips` warning, set that file's
resolution by hand (Photoshop Image Size: 210 × 297 mm, 120 pixels per cm,
no resampling) before printing.

Labels fill down each column, then across. Every run overwrites the
current year's sheets in `output/<YEAR>/`; earlier years' folders are left
alone. If a run makes fewer sheets than the
last one, delete the leftover higher-numbered files by hand.

To check alignment against the label stock, uncomment the `rect(...)` border
lines in the sketch, run, and print a test page on plain paper.

### 4. Print

- Paper size A4, scale 100%.
- Load label sheets into the Brother printer's **main front tray, face down,
  top of the page toward the printer** (bottom edge facing you).

## Changing the layout

- Label stocks are defined in `setup()` as `LabelSheet` objects: rows,
  columns, sheet margins, label size and gaps in millimetres, plus a name font
  and an address font. Measure a new stock and add another `LabelSheet`.
- Text position within each label is set by the `translate(...)` and
  `text(...)` offsets: the return-address pass in `setup()`, and
  `drawForeignLabel()` / `drawJapanLabel()` for recipient labels.
- Recipient label lines are drawn with `fitText()`: a line too wide for the
  label is drawn in a smaller font so it ends at least `RIGHT_PAD_MM` (4 mm)
  inside the label's right edge, and the Processing console prints
  `Shrunk to fit label: ...`. Lines that fit are drawn at normal size.
- Fonts in `data/` are made in Processing with Tools → Create Font. Japan
  labels use `Courier-48.vlw` (`japanFont`) because it includes the Japanese
  characters.
- The canvas is `size(2520, 3564)`, which is A4 at `DOTS_PER_MM = 12`. If you
  change the resolution, update `size()` by hand; the print resolution set by
  `saveSheet()` follows `DOTS_PER_MM` automatically.
- Label text comes straight from the spreadsheet; fix names there (or in
  `export_addresses.py`'s one-year overrides), not in the sketch.
