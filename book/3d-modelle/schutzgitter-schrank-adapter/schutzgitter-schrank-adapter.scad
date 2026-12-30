// Rad-Stopper für ein Schutzgitter am Küchenschrank – ohne Bohren, ohne Kleben
//
// Das Rad am Ende des Gitters steht in einer Tasche auf dem Boden und kann
// weder vor noch zurück rollen. Zum Öffnen hebt man das Gitter an.
//
// Befestigung (alles im zurückgesetzten Sockelbereich unter der Tür):
//  * Eine U-Klammer greift um die Vorderkante der Seitenwand
//    (oberhalb der Edelstahl-Fußkappe).
//  * Eine Säule im Sockelrücksprung wird mit einer M8-Schraube zwischen
//    Fußboden und Unterseite der Bodenplatte verspannt.
//
// Teile:   stopper  – Grundkörper (Radtasche + Klammer + Säule)
//          teller   – Druckteller, nimmt den Schraubenkopf auf
//          rad      – Rändelrad mit eingelegter M8-Mutter
// Kaufteile: M8-Sechskantschraube 50 mm, M8-Mutter, Filz für den Teller.
//
// Koordinaten: x nach rechts (x=0 = Außenseite der Seitenwand),
//              y nach hinten (y=0 = Vorderkante der Seitenwand), z nach oben.

/* [Ansicht] */
teil = "montage"; // [montage, alle, stopper, teller, rad]

/* [Schrank – bitte nachmessen!] */
// Dicke der Seitenwand
seite_d = 19;
// Höhe der Edelstahl-Fußkappe
kappe_h = 22;
// Überstand der Fußkappe über die Wand (seitlich und vorne)
kappe_ueber = 1;
// Höhe Fußboden bis Unterkante Tür
tuer_unten = 90;
// Höhe Fußboden bis Unterseite Bodenplatte
boden_unten = 90;
// Abstand Vorderkante Seitenwand bis Vorderkante Bodenplatte (bei einliegender Tür ca. Türstärke)
boden_vorne = 20;
// Abstand Vorderkante Seitenwand bis Sockelblende (Tiefe des Rücksprungs)
sockel_rueck = 55;

/* [Rad des Gitters – bitte nachmessen!] */
// Innenmaß der Tasche quer zur Rollrichtung (Radbreite + Luft)
tasche_x = 22;
// Innenmaß der Tasche in Rollrichtung (Raddurchmesser 40 mm + Luft; bei Lenkrolle = tasche_x wählen)
tasche_y = 44;
// Höhe der Taschenwände = so weit muss man das Gitter anheben
tasche_h = 14;
// Abstand Radmitte links neben der Seitenwand
rad_x = 22;
// Lage der Radmitte nach hinten (negativ = vor der Schrankfront)
rad_y = 0;

/* [Druckteile] */
wand = 4;
// Spiel der U-Klammer um die Seitenwand
klemm_spiel = 0.3;
// Breite der Säule im Sockelrücksprung
saeule_b = 34;
boden_d = 3;
teller_h = 16;
// Verstellweg des Tellers nach oben
hub = 6;
rad_d = 24;
rad_h = 10;

/* [Schraube M8] */
m8_loch = 8.8;
m8_mutter_sw = 13.2;
m8_mutter_h = 6.8;
m8_kopf_sw = 13.3;
m8_kopf_h = 5.6;

$fn = 64;

// ---------- abgeleitete Maße ----------
x_in = seite_d + klemm_spiel;                  // Innenseite der Seitenwand + Spiel
x_s = x_in + saeule_b;                          // rechte Kante der Säule
y_s = sockel_rueck - 1;                         // Rückseite der Säule
tel_s = min(26, y_s - wand - boden_vorne - 1);  // Kantenlänge des Tellers
bx = x_in + saeule_b / 2;                       // Schraubenachse
by = y_s - wand - tel_s / 2;
z_top = boden_unten - hub;                      // Oberkante Säule
tasche_tiefe = teller_h - 2;                    // Teller steht unten 2 mm über
z_fen_o = z_top - tasche_tiefe - 3;             // Fenster für das Rändelrad
z_fen_u = z_fen_o - rad_h - 1;
z1 = kappe_h + 2;                               // Klammer unten
z2 = min(tuer_unten, boden_unten) - 3;          // Klammer oben

assert(y_s - by >= rad_d / 2 + 1 + wand, "Rändelrad zu groß für die Säule");
assert(tel_s >= 18, "Sockelrücksprung zu flach für den Teller – sockel_rueck/boden_vorne prüfen");
assert(z_fen_u > boden_d + 12, "Zu wenig Höhe unter der Bodenplatte");
assert(rad_x - tasche_x / 2 - wand > kappe_ueber + 0.6, "Radtasche kollidiert mit der Fußkappe – rad_x vergrößern");
echo(str("Schraube: M8 x ", ceil((tasche_tiefe + 3 + rad_h + 1 + hub + 10) / 5) * 5, " mm (Sechskant)"));

module box(p, s) translate(p) cube(s);
module hex(sw, h) cylinder(d = sw / cos(30), h = h, $fn = 6);

// ---------- Grundkörper ----------
module stopper() {
  tx0 = -rad_x - tasche_x / 2 - wand;
  tx1 = -rad_x + tasche_x / 2 + wand;
  ty0 = rad_y - tasche_y / 2 - wand;
  ty1 = rad_y + tasche_y / 2 + wand;
  y_v = min(ty0, -kappe_ueber - 0.6 - wand);     // Vorderkante Querverbindung
  difference() {
    union() {
      // Radtasche
      box([tx0, ty0, 0], [tx1 - tx0, ty1 - ty0, boden_d + tasche_h]);
      // Querverbindung vor der Wandkante am Boden
      box([tx0, y_v, 0], [x_s - tx0, -kappe_ueber - 0.6 - y_v, boden_d + tasche_h]);
      // Steg vor der Wandkante (U-Klammer)
      box([tx1 - wand, -wand, 0], [x_in - tx1 + wand, wand, z2]);
      // Säule im Sockelrücksprung (= innere Klammerbacke)
      box([x_in, y_v, 0], [saeule_b, y_s - y_v, z_top]);
    }
    // Radtasche
    translate([-rad_x - tasche_x / 2, rad_y - tasche_y / 2, boden_d])
      cube([tasche_x, tasche_y, 100]);
    // Seitenwand + Fußkappe
    box([-0.01, 0, -1], [seite_d + klemm_spiel, 1000, 1000]);
    box([-kappe_ueber - 0.6, -kappe_ueber - 0.6, -1],
        [seite_d + 2 * kappe_ueber + 1.2, 1000, kappe_h + 2 + 1]);
    // Steg nur oberhalb der Fußkappe
    box([-kappe_ueber - 0.6, -wand - 1, -1], [x_in + kappe_ueber + 0.6, wand + 2, z1 + 1]);
    // Teller-Führung
    translate([bx - tel_s / 2 - 0.3, by - tel_s / 2 - 0.3, z_top - tasche_tiefe])
      cube([tel_s + 0.6, tel_s + 0.6, 100]);
    // Fenster für das Rändelrad, nach rechts und vorne offen
    translate([bx - rad_d / 2 - 1, y_v - 1, z_fen_u])
      cube([100, by + rad_d / 2 + 1 - y_v + 1, rad_h + 1]);
    // Schraubenkanal
    translate([bx, by, boden_d]) cylinder(d = m8_loch + 1, h = 200);
    // Einführschräge hinten an der Säule
    translate([x_in, y_s, -1]) rotate(45) cube([3, 3, 200]);
  }
}

// ---------- Teller ----------
module teller() {
  difference() {
    translate([-tel_s / 2, -tel_s / 2, 0]) cube([tel_s, tel_s, teller_h]);
    translate([0, 0, -1]) cylinder(d = m8_loch, h = teller_h + 2);
    translate([0, 0, -0.01]) hex(m8_kopf_sw, m8_kopf_h + 0.5);
  }
}

// ---------- Rändelrad ----------
module rad() {
  difference() {
    union() {
      cylinder(d = rad_d - 4, h = rad_h - 0.6);
      for (a = [0 : 360 / 16 : 359])
        rotate(a) translate([rad_d / 2 - 2.5, 0, 0]) cylinder(d = 5, h = rad_h - 0.6);
    }
    translate([0, 0, -1]) cylinder(d = m8_loch, h = rad_h + 2);
    translate([0, 0, 1.2]) hex(m8_mutter_sw, m8_mutter_h + 10);
  }
}

// ---------- Darstellung ----------
module schrank() {
  color("white", 0.35) {
    box([0, 0, 0], [seite_d, 560, 700]);                                 // Seitenwand
    box([seite_d, sockel_rueck, 0], [400, seite_d, boden_unten]);        // Sockelblende
    box([seite_d, boden_vorne, boden_unten], [400, 540, seite_d]);       // Bodenplatte
    box([seite_d + 2.5, 0, tuer_unten], [400, boden_vorne, 600]);        // Tür (einliegend)
  }
  color("silver", 0.7) box([-kappe_ueber, -kappe_ueber, 0], [seite_d + 2 * kappe_ueber, 80, kappe_h]);
}

module montage() {
  schrank();
  color("orange") stopper();
  color("red") translate([bx, by, z_top - tasche_tiefe + hub - 1]) teller();
  color("dodgerblue") translate([bx, by, z_fen_u]) rad();
  color("gray") translate([0, 0, 0]) {
    // Gitter-Rad (Ø 40)
    translate([-rad_x - 9, rad_y, boden_d + 20]) rotate([0, 90, 0]) cylinder(d = 40, h = 18);
  }
}

if (teil == "montage") montage();
else if (teil == "stopper") translate([0, 0, wand]) rotate([90, 0, 0]) stopper();
else if (teil == "teller") translate([0, 0, teller_h]) rotate([180, 0, 0]) teller();
else if (teil == "rad") rad();
else if (teil == "alle") {
  translate([0, 0, wand]) rotate([90, 0, 0]) stopper();
  translate([90, 30, teller_h]) rotate([180, 0, 0]) teller();
  translate([90, -20, 0]) rad();
}
