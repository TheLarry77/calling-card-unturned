// ============================================================
//  Trommel mit Schwalbenschwanz-Schiene (zum Einschieben in die Card)
//  Passt zu calling_card14.scad. Die dt_*- und drum_-Werte müssen
//  in beiden Dateien gleich sein.
//  Einheiten: mm  |  Achse der Trommel = X
//  Die Trommel steht mittig im Ursprung (X/Y); ihre Mitte liegt bei Z = drum_r.
//  Eingesteckt wird sie von der rechten Seite (+Y) der Card.
// ============================================================

// ---------- Gesamtgröße ----------
S           = 2;      // Alles wird mit diesem Faktor vergrößert (2 = doppelt so groß)

// ---------- Trommel ----------
drum_r      = 9.75;   // Radius der Trommel
drum_t      = 12.5;   // Dicke der Trommel (X)
drum_sides  = 12;     // Low-Poly-Look (mehr = runder)
block_len   = 1.8;    // wie weit die kleinen Blöcke abstehen (X)
block_w     = 5;      // Breite der Blöcke (Y)
block_h     = 4;      // Höhe der Blöcke (Z)

// ---------- Steckverbindung (identisch zu calling_card14.scad) ----------
body_w      = 7;      // Breite des Korpus der Card (Y) = Länge der Schiene
dt_a        = 2.0;    // halbe Breite des Halses der Schiene
dt_h        = 2.0;    // Höhe der Schiene (Z)
dt_angle    = 30;     // Neigung der Schienenflanken (Grad von der Senkrechten)
dt_clr      = 0.2 / S;    // Spiel zwischen Schiene und Nut (mm) - bei Bedarf anpassen
dt_taper    = 0.1 / S;    // Keilpassung: am geschlossenen Ende ist das Spiel um so viel kleiner
dt_wall     = 1.2;    // Wand am geschlossenen Ende der Nut in der Card

peak = 2 * drum_r;    // höchster Punkt der Trommel (Mitte liegt bei Z = drum_r)

// Querschnitt der Schiene (X/Z) für das Spiel c
function head_pts(c) =
    let (t  = tan(dt_angle),
         zc = peak + dt_clr,          // Boden der Nut in der Card
         zb = peak - 0.1,             // Unterkante (taucht leicht in den Sattel ein)
         zt = zc + dt_h - c,          // Oberkante der Schiene
         hb = dt_a + (zb - zc) * t - c,
         ht = dt_a + (zt - zc) * t - c)
    [[-hb, zb], [hb, zb], [ht, zt], [-ht, zt]];

module head_slice(y, c) {
    translate([0, y, 0])
        rotate([90, 0, 0])
            linear_extrude(height = 0.01, center = true)
                polygon(head_pts(c));
}

// Schiene: rechts (Einführseite) mit vollem Spiel, links (Anschlag) mit weniger Spiel
module schiene() {
    hull() {
        head_slice( body_w / 2,                   dt_clr);
        head_slice(-body_w / 2 + dt_wall + 0.1,   dt_clr - dt_taper);
    }
}

// Sattel: füllt die Tasche der Card, so dass die Trommel von außen bündig am Korpus sitzt
module sattel() {
    z0 = drum_r + 7;   // taucht in die Trommel ein
    translate([-drum_t / 2, -body_w / 2, z0])
        cube([drum_t, body_w, peak - z0]);
}

module trommel() {
    // Trommelkörper (Achse entlang X), Mitte bei Z = drum_r
    translate([0, 0, drum_r])
        rotate([0, 90, 0])
            cylinder(h = drum_t, r = drum_r, center = true, $fn = drum_sides);

    // Block an der Rückseite
    translate([drum_t / 2, -block_w / 2, drum_r - block_h / 2])
        cube([block_len, block_w, block_h]);

    // gleicher Block an der Vorderseite
    translate([-drum_t / 2 - block_len, -block_w / 2, drum_r - block_h / 2])
        cube([block_len, block_w, block_h]);

    sattel();
    schiene();
}

scale(S) trommel();
