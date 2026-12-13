# LabelLayout

A [Processing](https://processing.org) sketch that lays out printable A4
mailing-label sheets for the yearly family card mailing. One run produces:

- a sheet of Winder return-address labels
- recipient sheets for friends outside Japan
- recipient sheets for friends in Japan (Japanese address order and font)

Each sheet is saved as a TIFF sized for A4 at 12 dots per mm.

## Requirements

- Processing 4 (the IDE). No libraries needed.
- Excel, for exporting the contact list (`FamilyContacts.xlsx`, kept outside
  this repo).
- Photoshop or another editor that can set an image's print resolution.

## Folder layout

```
LabelLayout/                  sketch folder (name must match the .pde)
  LabelLayout.pde             the sketch
  data/                       pre-built .vlw fonts
  address/<YEAR>/             input address files   (gitignored)
  save/<YEAR>/                output of the last run (gitignored)
  keep/<YEAR>/                sheets you chose to print (gitignored)
```

Address data and generated sheets hold real home addresses, so they are never
committed (`.gitignore` excludes `*.csv`, `*.tsv`, `*.tiff`, `save/` and
`keep/`). Back them up some other way.

## Making a new year's labels

### 1. Point the sketch at the new year

At the top of `LabelLayout.pde`, change:

```java
String YEAR = "2026";
```

### 2. Add the address files

Create `LabelLayout/address/<YEAR>/` with these three files. The easiest start
is to copy last year's folder and replace the contents.

**Export CSVs from Excel with UTF-8 enabled** ("CSV UTF-8"), or the Japanese
text and accented names will be garbled.

The sketch reads columns by position and has no header-row handling: **every
row prints as a label, so the files must not have a header row.** Empty cells
are fine.

| File | Source | Columns, in order |
| --- | --- | --- |
| `winder_family.tsv` | Typed by hand, tab-separated, one row | name line 1, name line 2, building, street, city, country |
| `foreign.csv` | "Export - Other" tab of `FamilyContacts.xlsx` | name line 1, name line 2, street, city (with state and zip), country |
| `japan.csv` | "Export - Japan" tab of `FamilyContacts.xlsx` | postcode, address, building, name line 1, name line 2 |

Extra columns after these are ignored. Update `winder_family.tsv` if our own
address has changed.

### 3. Run

Open `LabelLayout/LabelLayout.pde` in Processing and press Run. The sketch
does all its work in `setup()` and writes to `LabelLayout/save/<YEAR>/`:

- `Winder_Address.tiff`: 27 return-address labels (3 × 9, stock 75227)
- `Addresses_Foreign_0.tiff`, `_1`, …: 12 labels per sheet (2 × 6, stock 72212)
- `Addresses_Japan_0.tiff`, `_1`, …: 12 labels per sheet (2 × 6, stock 72212)

Labels fill down each column, then across. The files in `save/` are
overwritten on every run.

To check alignment against the label stock, uncomment the `rect(...)` border
lines in the sketch, run, and print a test page on plain paper.

### 4. Keep the final sheets

When a sheet looks right, move it from `save/<YEAR>/` to `keep/<YEAR>/`.

### 5. Set the print size

Open each kept TIFF in Photoshop and set the image size to **210 × 297 mm at
120 pixels per cm** (Image Size, without resampling). Without this step the
sheet prints at the wrong scale.

### 6. Print

- Paper size A4, scale 100%.
- Label sheets go into the Brother printer **face down**.

## Changing the layout

- Label stocks are defined in `setup()` as `LabelSheet` objects: rows,
  columns, sheet margins, label size and gaps in millimetres, plus a name font
  and an address font. Measure a new stock and add another `LabelSheet`.
- Text position within each label is set by the `translate(...)` and
  `text(...)` offsets in each of the three passes.
- Fonts in `data/` are made in Processing with Tools → Create Font. The Japan
  pass uses `Courier-48.vlw` because it includes the Japanese characters.
- The canvas is `size(2520, 3564)`, which is A4 at `DOTS_PER_MM = 12`. If you
  change the resolution, update `size()` by hand and use the matching
  pixels-per-cm in step 5.
- A few name fixes (e.g. restoring accents that Excel's export drops) are
  hard-coded in the foreign-address loop.
