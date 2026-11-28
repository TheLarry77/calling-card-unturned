// ============================================================
//  Calling Card - Low-Poly Modell (OpenSCAD)
//  Nach den 4 Referenzbildern: langer Korpus mit 4 Fenstern,
//  abgewinkelter Schaft, Korn vorne, Visier mit Kimme hinten.
//  Die Trommel liegt separat in trommel_schiene.scad (Steckverbindung per Schwalbenschwanz).
//  Einheiten: mm  |  X = Länge (vorne -> hinten), Y = Breite, Z = Höhe
// ============================================================

// ---------- Gesamtgröße ----------
S           = 2;      // Alles wird mit diesem Faktor vergrößert (2 = doppelt so groß)

// ---------- Parameter ----------
body_w      = 7;      // Breite des Korpus (Y)
stock_w     = 9;      // Breite des Schafts (Y) - im Bild etwas dicker

// ---------- Steckverbindung für die Trommel (Schwalbenschwanz-Schiene) ----------
// WICHTIG: Diese Werte müssen in trommel_schiene.scad genauso stehen.
drum_x      = 28;     // Position der Trommelmitte entlang X
drum_z      = 18.3;   // Höhe der Trommelmitte (Z), wenn sie eingesteckt ist
drum_r      = 9.75;   // Radius der Trommel
drum_t      = 12.5;   // Dicke der Trommel (X)
dt_a        = 2.0;    // halbe Breite des Halses der Schiene
dt_h        = 2.0;    // Höhe der Schiene (Z)
dt_angle    = 30;     // Neigung der Schienenflanken (Grad von der Senkrechten)
dt_clr      = 0.2 / S;    // Spiel zwischen Schiene und Nut (mm) - bei Bedarf anpassen
dt_taper    = 0.1 / S;    // Keilpassung: am geschlossenen Ende ist das Spiel um so viel kleiner
dt_wall     = 1.2;    // Wand am geschlossenen Ende der Nut (linke Seite)

// Visierlinie: Spitze des Korns liegt auf dieser Höhe (Z)
// (auf Höhe der höheren Stelle des Visiers)


// Korn (vorne)
front_x     = 1.5;    // Position des Korns (X) - wie im 3MF-Export
front_w     = 1;    // Breite des Korns (Y)
front_t     = 1.6;    // Dicke des Korns (X)
// Balken am Korn (flacher Sockel quer über dem Lauf, ersetzt die Rampen)
balken_x    = front_x - 0;    // Start des Balkens (X): 0,8 mm vor dem Korn
balken_len  = front_t + 0;    // Länge (X)
balken_w    = 5;           // Breite (Y) = ganze Breite des Korpus
balken_h    = 1.2;              // Höhe (Z)

// Mulde oben auf dem Korpus, in der Mitte
mulde_x     = 28;     // Mitte der Mulde (X)
mulde_len   = 7;     // Länge (X)
mulde_w     = 3.5;    // Breite (Y)
mulde_depth = 1;    // Tiefe (Z)

// Visier (hinten) mit Kimme
rear_x      = 43;     // Position des Visiers (X)
rear_t      = 2.5;    // Dicke des Visiers (X)
rear_w      = 6;      // Breite des Visiers (Y)
rear_top    = 38.5;   // Oberkante des Visiers (Z)
notch_w     = 2;    // Breite der Kimme (Y) - etwas schmaler
notch_depth = 1;    // Tiefe der Kimme von oben (Z) - deutlich flacher

// "M" auf der linken Seite des Schafts (aus Sicht des Schützen), eingraviert
mark_text        = "M";
mark_size        = 10;    // Schrifthöhe
mark_x           = 76;    // Mitte des Zeichens (X)
mark_z           = 19.5;  // Mitte des Zeichens (Z)
mark_depth       = 1.0;   // Gravurtiefe (mm)
mark_angle       = 12;    // Neigung parallel zur Schaftkante (Grad)
mark_min_gap     = 1.2;   // Engstellen im M, die schmaler sind, werden aufgefüllt (mm) -> kürzt die spitzen Keile

// Zahl auf der rechten Seite des Schafts (aus Sicht des Schützen), ebenfalls eingraviert
num_text    = "67";
num_size    = 9;      // Schrifthöhe
num_x       = 76;     // Mitte (X)
num_z       = 19;     // Mitte (Z)
num_depth   = 1.0;    // Gravurtiefe (mm)
num6_gap    = 1.6;    // Rundung der Spitze in der Mitte der 6: Engstellen schmaler als dieser Wert werden aufgefüllt (mm)

// Lauf: viereckiger, durchgehender Kanal von vorne nach hinten
bore_size   = 2.6;    // Kantenlänge des Quadrats (Y und Z)
bore_z      = 31.5;   // Höhe der Kanalmitte (Z)
bore_end    = 20;     // Ende des Kanals (X) = hinteres Ende des Korpus

hole_size   = [3.5, 2.6];          // Fenster (X, Z) - breiter als vorher (3), Höhe unverändert
hole_pos_x  = [3.0, 8.2, 13.4, 18.6];   // X-Start der 4 Fenster (Mitten wie vorher, nur breiter)
hole_z      = 30.2;              // Unterkante der Fenster

// ---------- Hilfsmodul: 2D-Profil (X/Z) in Y-Richtung ausziehen ----------
module profile_extrude(width, pts) {
    rotate([90, 0, 0])
        linear_extrude(height = width, center = true)
            polygon(pts);
}

// ---------- Korpus mit 4 Fenstern ----------
module body() {
    difference() {
        profile_extrude(body_w, [
            [0,    35],
            [51,   35],
            [51,   26],
            [37.5, 26],
            [1.8,  28.5]
        ]);
        for (x = hole_pos_x)
            translate([x, -body_w, hole_z])
                cube([hole_size[0], body_w * 2, hole_size[1]]);
    }
}

// ---------- Schaft (abgewinkelt) ----------
module stock() {
    profile_extrude(stock_w, [
        [37.5, 33],
        [52.5, 33],
        [60,   29],
        [67,   30.5],
        [92,   25],
        [92,   6],
        [59,   13],
        [52,   21.5],
        [37.5, 26]
    ]);
}

// ---------- Visier hinten mit Kimme (Rille) ----------
// Die Unterkante der Kimme liegt unter sight_z, damit die Spitze
// des Korns durch die Kimme sichtbar ist.
module rear_sight() {
    difference() {
        translate([rear_x, -rear_w / 2, 35 - 0.1])
            cube([rear_t, rear_w, rear_top - 35 + 0.1]);
        translate([rear_x - 1, -notch_w / 2, rear_top - notch_depth])
            cube([rear_t + 2, notch_w, notch_depth + 1]);
    }
}

// ---------- Korn vorne (einfacher Pfosten) ----------
/*module front_sight() {
    translate([front_x, -front_w / 0, 35 - 0.1])
        cube([front_t, front_w,2]);
}

*/


// extra ding vorne bei der sight (:
module extra_korn() {
    translate([front_x, -front_w / 2, 35 - 0.1])
        cube([front_t, 1,3.6]);
}

// ---------- Balken am Korn (statt der Rampen) ----------
// Flacher Balken quer über dem Korpus, auf dem das Korn steht. Er stabilisiert das Korn
// und bleibt weit unter der Kornspitze und unter dem Kimmenboden, stört also das Zielen nicht.
module front_balken() {
    translate([balken_x, -balken_w / 2, 35 - 0.1])
        cube([balken_len, balken_w, balken_h + 0.1]);
}

// ---------- Mulde oben auf dem Korpus (wird abgezogen) ----------
module top_mulde_cut() {
    translate([mulde_x - mulde_len / 2, -mulde_w / 2, 35 - mulde_depth])
        cube([mulde_len, mulde_w, mulde_depth + 1]);
}

// ---------- Gravur links: "M" in normaler Schrift, parallel zur Schaftkante ----------
// Linke Seite des Schützen = -Y (Mündung bei X=0, Schaftende bei X=92).
// Von links betrachtet läuft die Schaftkante nach hinten abwärts, darum -mark_angle.
module stock_mark_cut() {
    translate([mark_x, -stock_w / 2 + mark_depth, mark_z])
        rotate([90, 0, 0])
            linear_extrude(height = mark_depth + 0.5)
                rotate(-mark_angle)
                    // erst aufweiten, dann um denselben Wert zurücknehmen:
                    // alle Lücken im M, die schmaler als mark_min_gap sind, werden gefüllt,
                    // die spitzen Keile enden dadurch stumpf und sind druckbar
                    offset(r = -mark_min_gap / 2, $fn = 32)
                        offset(r = mark_min_gap / 2, $fn = 32)
                            text(mark_text, size = mark_size,
                                 font = "Liberation Sans:style=Bold",
                                 halign = "center", valign = "center");
}

// ---------- Ziffern "67": Spitze in der Mitte der 6 abgerundet ----------
module num_glyphs() {
    text(num_text, size = num_size,
         font = "Liberation Sans:style=Bold",
         halign = "center", valign = "center");
}

// Die enge Spitze zwischen Bogen und Bauch der 6 wird aufgefüllt und endet rund.
// Das gilt nur für die linke Hälfte der linken Ziffer (6): Die Öffnung der 6 rechts
// und die 7 bleiben genau wie vorher.
module num_with_round6() {
    adv = 0.556 * 100 / 72 * num_size;   // Breite einer Ziffer (Liberation Sans Bold)
    num_glyphs();
    intersection() {
        // nur links von der Mitte der 6 übernehmen
        translate([-adv - 1, -num_size * 2])
            square([adv / 2 + 1, num_size * 4]);
        // nur die 6 (links von der Mitte des Textes) aufweiten und zurücknehmen
        offset(r = -num6_gap / 2, $fn = 32)
            offset(r = num6_gap / 2, $fn = 32)
                intersection() {
                    translate([-num_size * 3, -num_size * 2])
                        square([num_size * 3, num_size * 4]);
                    num_glyphs();
                }
    }
}

// ---------- Gravur rechts: "67" in normaler Schrift, parallel zur Schaftkante ----------
// Rechte Seite des Schützen = +Y. Von rechts betrachtet liegt die Mündung rechts,
// die Schrift ist dort gespiegelt zur linken Seite aufgebaut (liest sich normal),
// die Neigung ist +mark_angle.
module stock_number_cut() {
    translate([num_x, stock_w / 2 - num_depth, num_z])
        rotate([0, 0, 180])
            rotate([90, 0, 0])
                linear_extrude(height = num_depth + 0.5)
                    rotate(mark_angle)
                        num_with_round6();
}

// ---------- Aufnahme für die Trommel: Tasche + Schienennut ----------
// Die Trommel wird von rechts (+Y) eingeschoben und stoppt an der Wand links (-Y).
// Die Tasche ist durchgehend in Y und so breit wie die Trommel (Sattel der Trommel füllt sie),
// die Nut darüber ist ein Schwalbenschwanz, der die Trommel nach unten hin sichert.
module drum_mount_cut() {
    peak = drum_z + drum_r;           // höchster Punkt der Trommel
    zc   = peak + dt_clr;             // Decke der Tasche = Boden der Nut
    t    = tan(dt_angle);
    y0   = -body_w / 2 + dt_wall;     // geschlossenes Ende der Nut (links)

    // Tasche
    translate([drum_x - drum_t / 2 - dt_clr, -body_w, zc - 10])
        cube([drum_t + 2 * dt_clr, body_w * 2, 10]);

    // Schienennut (nach oben breiter werdend), offen zur rechten Seite
    translate([drum_x, body_w / 2 + 1, 0])
        rotate([90, 0, 0])
            linear_extrude(height = body_w / 2 + 1 - y0)
                polygon([
                    [-dt_a,            zc - 0.05],
                    [ dt_a,            zc - 0.05],
                    [ dt_a + dt_h * t, zc + dt_h],
                    [-dt_a - dt_h * t, zc + dt_h]
                ]);
}

// ---------- Zusammenbau ----------
module calling_card() {
    difference() {
        union() {
            body();
            stock();
            rear_sight();
     //       front_sight();
            front_balken();
        }
        // M links und "67" rechts eingravieren (Vertiefung statt Erhöhung)
        stock_mark_cut();
        stock_number_cut();
        // Mulde oben in der Mitte
        top_mulde_cut();
        // Aufnahme für die Trommel (Tasche + Schwalbenschwanz-Nut)
        drum_mount_cut();
        // viereckiger Kanal durch den Lauf (nach dem Zusammenbau,
        // damit der Schaft ihn nicht wieder auffüllt)
        translate([-1, -bore_size / 2, bore_z - bore_size / 2])
            cube([bore_end + 1, bore_size, bore_size]);
    }
}

// alles zusammen um den Faktor S vergrößern
scale(S) {
    calling_card();
    extra_korn();
}
