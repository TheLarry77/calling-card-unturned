// ============================================================
//  Halterung / Ständer für die Calling Card (OpenSCAD)
//  Platte 100 x 40 mm, durch den Faktor S = 2 am Ende 200 x 80 mm. Die Card steht mit dem Schaft in einer Wiege
//  und mit der Trommel in einer Mulde. Ein Text ist vorne auf die Platte graviert, ein zweiter in die vordere Seitenfläche.
//  Einheiten: mm  |  X = Länge, Y = Breite (Textseite vorne = -Y), Z = Höhe
//  Die Card-Maße unten müssen zu calling_card15.scad passen.
// ============================================================

$fn = 48;

// ---------- Gesamtgröße ----------
S           = 2;      // Alles wird mit diesem Faktor vergrößert (2 = doppelt so groß)

// ---------- Platte ----------
plat_l      = 100;    // Länge (X) = 20 cm
plat_w      = 40;     // Breite (Y) = 8 cm
plat_t      = 8;      // Dicke der Platte (Z)
plat_r      = 6;      // Radius der Ecken

// ---------- Gravur-Text (vorne auf der Platte) ----------

// ---------- Gravur-Text an der vorderen Seitenfläche der Platte (Kante) ----------
side_text   = "Calling Card - Unturned Great Kina 2026";
side_size   = 3.5;    // Schrifthöhe (halbe Plattendicke)
side_depth  = 0.5;           // Gravurtiefe in die Seitenfläche
side_x      = plat_l / 2;    // Mitte des Textes (X)
side_z      = plat_t / 2;    // Höhe der Textmitte (Z)

// ---------- Passung ----------
fit_y       = 0.5 / S;    // seitliches Spiel des Schafts in der Wiege
fit_x       = 0.5 / S;    // Spiel hinten (Schaftende zur Rückwand)
drum_clr    = 0.5 / S;    // Spiel der Trommel in der Mulde
cradle_wall = 2;      // Wandstärke der Wiege
rear_h      = 12.5;     // Höhe der Wiege über der Platte (Z)
rear_x0     = 57;     // Wo die Wiege beginnt (X, in Card-Koordinaten)
lug_len     = 1.8;    // kleine Blöcke an den Trommelseiten: Länge (X)
lug_w       = 5;      // Breite (Y)
lug_h       = 4;      // Höhe (Z)

// ---------- Card-Maße (aus calling_card15.scad) ----------
card_len    = 92;     // Länge der Card (X)
foot_z      = 6;      // tiefster Punkt der Card (Schaftende)
stock_w     = 9;      // Breite des Schafts (Y)
body_w      = 7;      // Breite des Korpus (Y)
drum_x      = 28;     // Trommelmitte (X)
drum_z      = 18.3;   // Trommelmitte (Z)
drum_r      = 9.75;   // Radius der Trommel
drum_t      = 12.5;   // Dicke der Trommel (X)

// Card wird mittig auf der Platte platziert
card_x0     = (plat_l - card_len) / 2;
card_z0     = plat_t - foot_z;    // Card-Z=6 liegt auf der Plattenoberfläche

// Vorschau: Card als Geisterbild anzeigen (wird beim Export/STL nicht mitgedruckt)
show_ghost  = true;

// ---------- Hilfsmodul: 2D-Profil (X/Z) in Y-Richtung ausziehen ----------
module profile_extrude(width, pts) {
    rotate([90, 0, 0])
        linear_extrude(height = width, center = true)
            polygon(pts);
}

// ---------- Platte mit gerundeten Ecken ----------
module platform() {
    hull()
        for (x = [plat_r, plat_l - plat_r], y = [-plat_w / 2 + plat_r, plat_w / 2 - plat_r])
            translate([x, y, 0])
                cylinder(r = plat_r, h = plat_t);
}

// ---------- Wiege für den Schaft ----------
// Block unter dem Schaft; der Schaft (etwas breiter) wird herausgeschnitten,
// so passt die Wiege genau zur schrägen Unterkante und hält die Card seitlich und hinten.
module rear_cradle() {
    slot_pts = [
        [37.5,            33],
        [52.5,            33],
        [60,              29],
        [67,              30.5],
        [card_len + fit_x, 25],
        [card_len + fit_x, foot_z],
        [59,              13],
        [52,              21.5],
        [37.5,            26]
    ];
    difference() {
        translate([card_x0 + rear_x0,
                   -(stock_w / 2 + fit_y + cradle_wall),
                   0])
            cube([card_len - rear_x0 + fit_x + cradle_wall,
                  stock_w + 2 * (fit_y + cradle_wall),
                  plat_t + rear_h]);
        translate([card_x0, 0, card_z0])
            profile_extrude(stock_w + 2 * fit_y, slot_pts);
    }
}

// ---------- Mulde für die Trommel ----------
// Halbe Rundung (bis zur Trommelmitte) mit Wänden vorne und hinten.
module drum_cradle() {
    zc = card_z0 + drum_z;        // Trommelmitte (Z) auf der Platte
    difference() {
        translate([card_x0 + drum_x - drum_t / 2 - cradle_wall,
                   -(drum_r + cradle_wall),
                   0])
            cube([drum_t + 2 * cradle_wall,
                  2 * (drum_r + cradle_wall),
                  zc]);
        translate([card_x0 + drum_x, 0, zc])
            rotate([0, 90, 0])
                cylinder(r = drum_r + drum_clr,
                         h = drum_t + 2 * drum_clr,
                         center = true);
        // Taschen für die kleinen Blöcke an Vorder- und Rückseite der Trommel
        translate([card_x0 + drum_x + drum_t / 2 - drum_clr,
                   -(lug_w / 2 + drum_clr), zc - lug_h / 2 - drum_clr])
            cube([lug_len + 2 * drum_clr, lug_w + 2 * drum_clr, lug_h + 2 * drum_clr + 1]);
        translate([card_x0 + drum_x - drum_t / 2 - lug_len - drum_clr,
                   -(lug_w / 2 + drum_clr), zc - lug_h / 2 - drum_clr])
            cube([lug_len + 2 * drum_clr, lug_w + 2 * drum_clr, lug_h + 2 * drum_clr + 1]);
    }
}

// ---------- Geisterbild der Card (nur Vorschau) ----------
module card_ghost() {
    translate([card_x0, 0, card_z0]) {
        profile_extrude(body_w, [[0, 35], [51, 35], [51, 26], [37.5, 26], [1.8, 28.5]]);
        profile_extrude(stock_w, [
            [37.5, 33], [52.5, 33], [60, 29], [67, 30.5],
            [92, 25], [92, 6], [59, 13], [52, 21.5], [37.5, 26]
        ]);
        translate([drum_x, 0, drum_z])
            rotate([0, 90, 0])
                cylinder(r = drum_r, h = drum_t, center = true);
    }
}

// ---------- Zusammenbau ----------
module halterung() {
    union() {
        difference() {
            platform();
            
            // Text an der vorderen Seitenfläche eingravieren (liest sich von vorne, links -> rechts)
            translate([side_x, -plat_w / 2 + side_depth, side_z])
                rotate([90, 0, 0])
                    linear_extrude(height = side_depth + 0.5)
                        text(side_text, size = side_size, font = text_font,
                             halign = "center", valign = "center");
        }
        rear_cradle();
        drum_cradle();
    }
}

// alles zusammen um den Faktor S vergrößern
scale(S) {
    halterung();
    if (show_ghost) %card_ghost();
}
