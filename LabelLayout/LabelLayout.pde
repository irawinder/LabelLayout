/**
 * Written by Ira on 2024.12.16
 *
 * Directions:
 *
 * 1. Address Data 
 *   
 * Run "python3 export_addresses.py <YEAR>" in the "Label Printing" folder (two levels up).
 * It writes address/<YEAR>/ from Contacts/FamilyContacts.xlsx:
 *
 * winder_family.tsv - is manually typed .. copied from last year; update our home address as necessary
 * foreign.csv       - non-Japanese addresses ("All" tab, Status = Ready)
 * japan.csv         - Japanese addresses ("All" tab, Status = Ready)
 * 
 * 2. Run & Process
 * 
 * - New sheets are saved in the "output/<YEAR>" folder. These are overwritten each time.
 * - Recipient labels run continuously: foreign addresses first, then Japan
 *   addresses, so the two never leave half-empty sheets (Addresses_1.tiff, ...).
 * - Each sheet's print resolution is set automatically with macOS "sips" (120 dots per cm),
 *   so it prints at exactly 210mm x 297mm. No Photoshop step needed.
 *
 * 3. Printing
 *
 * - Make sure paper size is A4, and scale is 100%.
 * - Label sheets go in the Brother printer's main front tray, face down,
 *   top of the page toward the printer (bottom edge facing you)
 */

String YEAR = "2026";
float DOTS_PER_MM = 12;
// Smallest gap kept between recipient label text and the label's right edge;
// longer lines are shrunk to fit (see fitText).
float RIGHT_PAD_MM = 4;
float A4_W_MM = 210;
float A4_H_MM = 297;

LabelSheet sheet_72212, sheet_75227;

Table familyAddress, japanAddresses, foreignAddresses;

// Font with Japanese characters, used for every part of a Japan label
PFont japanFont;

void setup() {
  
  sheet_75227 = new LabelSheet();
  sheet_75227.ROWS = 9;
  sheet_75227.COLS = 3;
  sheet_75227.MARGIN_W_MM = 9;
  sheet_75227.MARGIN_H_MM = 9;
  sheet_75227.LABEL_W_MM = 62;
  sheet_75227.LABEL_H_MM = 31;
  sheet_75227.LABEL_GAP_W_MM = 3;
  sheet_75227.LABEL_GAP_H_MM = 0;
  sheet_75227.nameFont = loadFont("HannotateSC-W5-48.vlw");
  sheet_75227.addressFont = loadFont("HannotateSC-W5-36.vlw");
  
  sheet_72212 = new LabelSheet();
  sheet_72212.ROWS = 6;
  sheet_72212.COLS = 2;
  sheet_72212.MARGIN_W_MM = 18.6;
  sheet_72212.MARGIN_H_MM = 21.2;
  sheet_72212.LABEL_W_MM = 86.4;
  sheet_72212.LABEL_H_MM = 42.3;
  sheet_72212.LABEL_GAP_W_MM = 0;
  sheet_72212.LABEL_GAP_H_MM = 0;
  sheet_72212.nameFont = loadFont("HannotateSC-W5-60.vlw");
  sheet_72212.addressFont = loadFont("HannotateSC-W5-48.vlw");
  
  japanFont = loadFont("Courier-48.vlw");
  
  familyAddress = loadTable("address/" + YEAR + "/winder_family.tsv");
  foreignAddresses = loadTable("address/" + YEAR + "/foreign.csv");
  japanAddresses = loadTable("address/" + YEAR + "/japan.csv");
  
  // Need to calculate dots manually ...
  size(2520, 3564);
  
  // Text always aligned to top left
  textAlign(LEFT, TOP);
  
  LabelSheet sheet;
  
  /** ----------------------------------
   * Generate for Ira & Miwa's address
   */
   
  sheet = sheet_75227;
  
  // White Background
  background(255);
  
  pushMatrix();
  translate((int)sheet.marginW(), sheet.marginH());
  
  for (int u=0; u<sheet.COLS; u++) {
    for (int v=0; v<sheet.ROWS; v++) {
      
      pushMatrix();
      int dU = (int)(u*(sheet.labelW() + sheet.gapW()));
      int dV = (int)(v*(sheet.labelH() + sheet.gapH()));
      translate(dU, dV);
      
      // Border
      //stroke(200); noFill();
      //rect(0, 0, sheet.labelW(), sheet.labelH());
      
      int labelMargin = (int) sheet.labelMargin(0.08);
      translate(2 * labelMargin, labelMargin);
      
      // Address
      String name1 = familyAddress.getString(0, 0);
      String name2 = familyAddress.getString(0, 1);
      String building = familyAddress.getString(0, 2);
      String street = familyAddress.getString(0, 3);
      String city = familyAddress.getString(0, 4);
      String country = familyAddress.getString(0, 5);
      
      fill(0); noStroke();
      
      textFont(sheet.nameFont);
      text(name1, 0, 0);
      
      textFont(sheet.addressFont);
      text(name2 + "\n\n" + building + "\n" + street + "\n" + city + ", " + country, 0, DOTS_PER_MM * 5);
      
      popMatrix();
    }
  }
  
  saveSheet("output/" + YEAR + "/Winder_Address.tiff");
  popMatrix();
  
  
  /** ----------------------------------
   * Generate recipient labels: foreign addresses first, then Japan addresses,
   * on one continuous run of sheets so no labels are wasted between the two.
   * Each label is drawn in its own format (Latin layout vs. Japanese layout).
   */
  
  sheet = sheet_72212;
  
  int foreignCount = foreignAddresses.getRowCount();
  int totalCount = foreignCount + japanAddresses.getRowCount();
  int perSheet = sheet.ROWS * sheet.COLS;
  int sheetCount = ceil(totalCount / (float) perSheet);
  int addressCounter = 0;
  
  for (int sheetCounter = 0; sheetCounter < sheetCount; sheetCounter++) {
    
    // White Background
    background(255);
    
    pushMatrix();
    translate((int)sheet.marginW(), sheet.marginH());
    
    // Fill down each column, then across
    for (int u=0; u<sheet.COLS; u++) {
      for (int v=0; v<sheet.ROWS; v++) {
        
        if (addressCounter >= totalCount) break;
        
        pushMatrix();
        int dU = (int)(u*(sheet.labelW() + sheet.gapW()));
        int dV = (int)(v*(sheet.labelH() + sheet.gapH()));
        translate(dU, dV);
        
        // Border
        //stroke(200); noFill();
        //rect(0, 0, sheet.labelW(), sheet.labelH());
        
        fill(0); noStroke();
        
        if (addressCounter < foreignCount) {
          drawForeignLabel(sheet, addressCounter);
        } else {
          drawJapanLabel(sheet, addressCounter - foreignCount);
        }
        addressCounter++;
        
        popMatrix();
      }
    }
    
    saveSheet("output/" + YEAR + "/Addresses_" + (sheetCounter + 1) + ".tiff");
    popMatrix();
  }
}

/**
 * One foreign (Latin-script) label, drawn at the current label's top-left corner.
 */
void drawForeignLabel(LabelSheet sheet, int row) {
  String name1 = foreignAddresses.getString(row, 0);
  String name2 = foreignAddresses.getString(row, 1);
  String street = foreignAddresses.getString(row, 2);
  String city = foreignAddresses.getString(row, 3);
  String country = foreignAddresses.getString(row, 4);
  
  int margin = (int) sheet.labelMargin(0.1);
  translate(margin, margin);
  float maxW = sheet.labelW() - margin - DOTS_PER_MM * RIGHT_PAD_MM;
  
  textFont(sheet.nameFont);
  fitText(name1 + "\n" + name2, 0, 0, maxW);
  
  textFont(sheet.addressFont);
  fitText(street + "\n" + city + "\n" + country, 0, DOTS_PER_MM * 15, maxW);
}

/**
 * One Japan label (postcode, address, building, names), drawn at the current
 * label's top-left corner in the font that has Japanese characters.
 */
void drawJapanLabel(LabelSheet sheet, int row) {
  String postcode = japanAddresses.getString(row, 0);
  String address = japanAddresses.getString(row, 1);
  String building = japanAddresses.getString(row, 2);
  String name1 = japanAddresses.getString(row, 3);
  String name2 = japanAddresses.getString(row, 4);
  
  // Two name lines: start a little higher so everything fits
  float ratio = name2.equals("") ? 0.1 : 0.08;
  int margin = (int) sheet.labelMargin(ratio);
  translate(margin, margin);
  float indent = DOTS_PER_MM * 4;
  float maxW = sheet.labelW() - margin - DOTS_PER_MM * RIGHT_PAD_MM;
  
  textFont(japanFont);
  fitText(postcode, 0, 0, maxW);
  fitText(address + "\n" + building, indent, DOTS_PER_MM * 10, maxW - indent);
  fitText(name1 + "\n" + name2, indent, DOTS_PER_MM * 22, maxW - indent);
}

/**
 * Draw text (one or more lines) at x, y in the current font. Any line wider
 * than maxW is drawn at a smaller size so it ends inside the label; lines that
 * fit are drawn exactly as text() would draw them, at the same positions.
 */
void fitText(String s, float x, float y, float maxW) {
  float size = g.textSize;
  float leading = g.textLeading;
  String[] lines = split(s, '\n');
  for (int i = 0; i < lines.length; i++) {
    textSize(size);
    float w = textWidth(lines[i]);
    if (w > maxW) {
      textSize(size * maxW / w);
      println("Shrunk to fit label: " + lines[i]);
    }
    text(lines[i], x, y + i * leading);
  }
  textSize(size);
  textLeading(leading);
}

/**
 * Save the canvas as a TIFF, then embed its print resolution with macOS "sips"
 * so it prints at true A4 size (DOTS_PER_MM * 25.4 dots per inch; 304.8 at 12/mm).
 * Processing's save() alone writes 1 dpi, which prints at the wrong scale.
 */
void saveSheet(String path) {
  save(path);
  String dpi = nf(DOTS_PER_MM * 25.4, 0, 1);
  try {
    Process p = new ProcessBuilder("sips", "-s", "dpiWidth", dpi, "-s", "dpiHeight", dpi, sketchPath(path))
      .redirectOutput(ProcessBuilder.Redirect.DISCARD)
      .redirectError(ProcessBuilder.Redirect.INHERIT)
      .start();
    if (p.waitFor() != 0) {
      println("WARNING: sips failed for " + path + "; set the print resolution by hand before printing.");
    }
  } catch (Exception e) {
    println("WARNING: could not run sips for " + path + " (" + e + "); set the print resolution by hand before printing.");
  }
}

class LabelSheet {
  
  PFont nameFont, addressFont;
  
  int ROWS, COLS;
  float MARGIN_W_MM;
  float MARGIN_H_MM;
  float LABEL_W_MM;
  float LABEL_H_MM;
  float LABEL_GAP_W_MM;
  float LABEL_GAP_H_MM;

  LabelSheet() {
    
  }
  
  float marginW() {
    return DOTS_PER_MM * MARGIN_W_MM;
  }
  
  float marginH() {
    return DOTS_PER_MM * MARGIN_H_MM;
  }
  
  float labelW() {
    return DOTS_PER_MM * LABEL_W_MM;
  }
  
  float labelH() {
    return DOTS_PER_MM * LABEL_H_MM;
  }
  
  float gapW() {
    return DOTS_PER_MM * LABEL_GAP_W_MM;
  }
  
  float gapH() {
    return DOTS_PER_MM * LABEL_GAP_H_MM;
  }
  
  float labelMargin(float ratio) {
    return ratio * labelW();
  }
}
