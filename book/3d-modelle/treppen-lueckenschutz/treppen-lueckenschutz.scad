// Lückenschutz für offene Treppen (Kinderschutz)
//
// Zwischen zwei Trittstufen wird ein kleines Geländer eingespannt:
// Sechskant-Pfosten mit Innengewinde an beiden Enden, waagerechte Rundstäbe
// dazwischen und Stellfüße (Schrauben mit Sechskantkopf), die man so weit
// herausdreht, bis der Pfosten fest zwischen den Stufen klemmt.
// Kein Bohren, kein Kleben.
//
// Ein Satz: 4 Pfosten (2 × Ende, 2 × Mitte), 3 Stäbe, 8 Stellfüße,
//          8 Kontermuttern.
//
// Druck: Pfosten stehend, Stäbe liegend (flache Seite aufs Bett),
//        Stellfüße mit dem Kopf nach unten, Muttern flach. Keine Stützen nötig.
//        Material: PETG oder ASA (PLA gibt unter Dauerlast nach).
//        Füße und Muttern mit 100 % Infill, Stäbe mit Brim.
// Montage: Stäbe in die Pfosten stecken (die flache Seite zeigt dabei nach
//        oben), Kontermuttern auf die Stellfüße drehen, Füße eindrehen,
//        Satz einsetzen und die Füße gegeneinander herausdrehen, bis alles
//        fest sitzt. Zum Schluss die Muttern gegen den Pfosten kontern.
//        Filzgleiter unter die Köpfe schützen das Holz.
//
// Koordinaten der Montage: x entlang der Stufe, z nach oben,
//                          z = 0 = Oberseite der unteren Stufe.

include <BOSL2/std.scad>
include <BOSL2/threading.scad>

/* [Ansicht] */
teil = "montage"; // [montage, platte_satz, platte_pfosten, platte_staebe, pfosten_ende, pfosten_mitte, stab, fuss, mutter]
// Nummer des Stabs (für teil = "stab"), beginnt bei 1
stab_nr = 1;

/* [Treppe – bitte nachmessen!] */
// Lichter Abstand zwischen Oberseite der unteren und Unterseite der oberen Stufe
spalt_h = 150;
// Abstände der Pfosten (Mitte zu Mitte), ein Wert je Stab
abstaende = [260, 260, 260];
// Höhe der Stabmitte über der unteren Stufe (0 = mittig)
stab_hoehe = 0;

/* [Drucker] */
// Druckbett (Prusa Core One INDX: 248 × 205 mm, 270 mm hoch;
// Core One ohne INDX: 250 × 220 mm)
bett = [248, 205];
bett_hoehe = 270;
// Abstand zum Bettrand
bett_rand = 5;

/* [Pfosten] */
// Schlüsselweite des Sechskants
pfosten_sw = 28;
// Fase an den Pfostenenden
pfosten_fase = 1.5;
// Wie weit jeder Stellfuß im Normalfall herausschaut (Rest = Verstellweg)
fuss_raus = 14;

/* [Stäbe] */
stab_d = 14;
// Einstecktiefe der Stäbe in den Pfosten
steck_tiefe = 10;
// Spiel zwischen Stab und Aufnahme (größer = lockerer)
steck_spiel = 0.2;

/* [Stellfüße / Gewinde] */
gewinde_d = 16;
gewinde_steigung = 2.5;
// Gewindetiefe im Pfosten (= nutzbare Schraubenlänge + 1)
gewinde_tiefe = 35;
// Spiel des Gewindes ($slop)
gewinde_spiel = 0.15;
// Schlüsselweite des Fußkopfs
kopf_sw = 20;
kopf_h = 8;
// Kegeliger Kragen zwischen Kopf und Gewinde (entlastet die Schichtgrenze)
kragen_h = 2;
// Mulde für einen Filzgleiter unter dem Kopf (0 = ohne)
filz_d = 16;
filz_t = 0;

/* [Kontermuttern] */
mutter_sw = 24;
mutter_h = 6;

$fn = 64;

// ---------- abgeleitete Maße ----------
fuss_l = gewinde_tiefe - 1;                         // Gewindeschaft
pfosten_l = spalt_h - 2 * kopf_h - 2 * fuss_raus;
stab_z = stab_hoehe == 0 ? spalt_h / 2 : stab_hoehe; // Stabmitte über unterer Stufe
stab_zp = stab_z - kopf_h - fuss_raus;               // Stabmitte im Pfosten (von unten)
kragen_d = stab_d + 6;                               // Bereich um die Aufnahme ohne Gewinde
max_raus = fuss_l - 10;                              // mind. 10 mm Gewinde im Eingriff
min_raus = kragen_h + mutter_h;                      // Kragen + Kontermutter
posx = [0, each cumsum(abstaende)];                  // Pfostenmitten

assert(len(abstaende) >= 1, "Mindestens ein Stab");
assert(fuss_raus >= min_raus && fuss_raus <= max_raus,
       str("fuss_raus muss zwischen ", min_raus, " und ", max_raus, " mm liegen"));
assert(pfosten_l > 2 * gewinde_tiefe + kragen_d + 4,
       "Spalt zu niedrig – gewinde_tiefe oder fuss_raus verkleinern");
assert(stab_zp - kragen_d / 2 > gewinde_tiefe + 2 &&
       stab_zp - stab_d / 2 - steck_spiel > gewinde_tiefe + gewinde_d / 2 + 1 &&
       stab_zp + kragen_d / 2 < pfosten_l - gewinde_tiefe - 2,
       "Stab liegt im Gewindebereich – stab_hoehe anpassen");
assert(2 * steck_tiefe < pfosten_sw - 4, "steck_tiefe zu groß für die Pfostenbreite");
assert(stab_d + 2 < pfosten_sw / sqrt(3) * 1.2, "Stab zu dick für den Pfosten");

// längster Stab, der diagonal aufs Bett passt
stab_max = norm(bett - [2, 2] * bett_rand) - stab_d;
assert(pfosten_l <= bett_hoehe, "Pfosten zu hoch für den Drucker");
for (a = abstaende)
  assert(stab_len(a) <= stab_max,
         str("Stab ", stab_len(a), " mm zu lang für das Druckbett (max. ", floor(stab_max), " mm) – Pfostenabstand verkleinern"));

echo(str("Pfostenlänge: ", pfosten_l, " mm"));
echo(str("Passt für Spalthöhen von ", spalt_h - 2 * (fuss_raus - min_raus), " bis ",
         spalt_h + 2 * (max_raus - fuss_raus), " mm"));
for (i = idx(abstaende))
  echo(str("Stab ", i + 1, ": ", stab_len(abstaende[i]), " mm"));

function stab_len(a) = a - pfosten_sw + 2 * steck_tiefe - 1;

// Querschnitt von Stab und Aufnahme: Tropfenform mit abgeflachter Spitze.
// Spitze zeigt nach +Y (2D) – so druckt sich die Aufnahme im stehenden
// Pfosten ohne Stützen und der liegende Stab hat eine flache Unterseite.
// Kappe auf Höhe des Radius: breiteste mögliche Auflagefläche des Stabs.
kappe = 0.5;
module profil(d) teardrop2d(d = d, ang = 45, cap_h = d * kappe);

// Prisma entlang +X, Spitze des Profils zeigt nach +Z
module prisma_x(d, l) rotate([90, 0, 90]) linear_extrude(l) profil(d);

// ---------- Pfosten ----------
// seiten: [links, rechts] – ob auf der Seite ein Stab steckt
module pfosten(seiten = [true, true]) {
  ue = pfosten_sw / 2;
  difference() {
    // durchgehend gleicher Sechskant, nur die Enden angefast
    cyl(d = pfosten_sw / cos(30), h = pfosten_l, $fn = 6, spin = 30,
        chamfer = pfosten_fase, anchor = BOT);
    // Stabaufnahmen
    for (s = [0, 1]) if (seiten[s])
      translate([0, 0, stab_zp]) mirror([s == 0 ? 1 : 0, 0, 0])
        translate([ue - steck_tiefe, 0, 0]) prisma_x(stab_d + 2 * steck_spiel, steck_tiefe + 1);
    // Innengewinde oben und unten, mit Einführfase. Der Pfosten bleibt in
    // der Mitte geschlossen, damit die Stäbe am Grund der Aufnahme anschlagen.
    for (z = [0, pfosten_l]) translate([0, 0, z]) {
      threaded_rod(d = gewinde_d, pitch = gewinde_steigung, l = 2 * gewinde_tiefe,
                   internal = true, $slop = gewinde_spiel, $fn = 48);
      cyl(d1 = gewinde_d + 2, d2 = gewinde_d - 2, h = 4, anchor = CENTER,
          orient = z == 0 ? UP : DOWN);
    }
    // Die untere Bohrung endet in einer 45°-Kegelspitze statt einer flachen
    // Decke – im stehenden Pfosten druckt sich das ohne Überhang/Brücke.
    translate([0, 0, gewinde_tiefe - 0.5])
      cyl(d1 = gewinde_d + 1, d2 = 0, h = (gewinde_d + 1) / 2, anchor = BOT);
  }
}

// ---------- Stab ----------
// Einbaulage: Achse auf der x-Achse, flache Seite oben
module stab_roh(l) {
  fase = 0.8;
  intersection() {
      prisma_x(stab_d, l);
      // Enden leicht anfasen, damit sie sich leicht einstecken lassen
      hull() {
        translate([fase, 0, 0]) prisma_x(stab_d, l - 2 * fase);
        prisma_x(stab_d - 2 * fase, l);
      }
  }
}

// Druckposition: flache Seite unten auf dem Bett
module stab(l) translate([0, 0, stab_d * kappe]) rotate([180, 0, 0]) stab_roh(l);

// ---------- Stellfuß ----------
// Kopf unten, Gewinde nach oben (Druckposition)
module fuss() {
  difference() {
    union() {
      cyl(d = kopf_sw / cos(30), h = kopf_h, $fn = 6, chamfer = 1, anchor = BOT);
      // 45°-Kragen: kein scharfer Absatz an der Schichtgrenze Kopf/Gewinde
      translate([0, 0, kopf_h - 0.01])
        cyl(d1 = gewinde_d + 2 * kragen_h, d2 = gewinde_d, h = kragen_h, anchor = BOT);
      translate([0, 0, kopf_h - 0.01])
        threaded_rod(d = gewinde_d, pitch = gewinde_steigung, l = fuss_l,
                     bevel2 = true, anchor = BOT, $slop = gewinde_spiel, $fn = 48);
    }
    if (filz_t > 0) translate([0, 0, -0.01]) cyl(d = filz_d, h = filz_t, anchor = BOT);
  }
}

// ---------- Kontermutter ----------
module mutter() {
  difference() {
    cyl(d = mutter_sw / cos(30), h = mutter_h, $fn = 6, chamfer = 0.8, anchor = BOT);
    translate([0, 0, mutter_h / 2])
      threaded_rod(d = gewinde_d, pitch = gewinde_steigung, l = mutter_h + 1,
                   internal = true, $slop = gewinde_spiel, $fn = 48);
    for (z = [0, mutter_h]) translate([0, 0, z])
      cyl(d1 = gewinde_d + 2, d2 = gewinde_d - 2, h = 4, anchor = CENTER,
          orient = z == 0 ? UP : DOWN);
  }
}

// ---------- Darstellung ----------
module stufen() {
  b = last(posx) + 200;
  %color("peru") {
    translate([-100, -60, -40]) cube([b, 260, 40]);
    translate([-100, -200, spalt_h]) cube([b, 260, 40]);
  }
}

module montage() {
  n = len(posx);
  stufen();
  for (i = [0 : n - 1]) translate([posx[i], 0, kopf_h + fuss_raus]) {
    color("ivory") pfosten([i > 0, i < n - 1]);
    // Stellfüße
    color("gainsboro") {
      translate([0, 0, -fuss_raus - kopf_h]) fuss();
      translate([0, 0, pfosten_l + fuss_raus + kopf_h]) mirror([0, 0, 1]) fuss();
    }
    // Kontermuttern direkt am Pfosten
    color("silver") {
      translate([0, 0, -mutter_h]) mutter();
      translate([0, 0, pfosten_l]) mutter();
    }
  }
  for (i = idx(abstaende))
    color("white")
      translate([posx[i] + pfosten_sw / 2 - steck_tiefe + 0.5, 0, stab_z])
        stab_roh(stab_len(abstaende[i]));
}

// Ganzer Satz auf einer Platte: Stäbe diagonal an der unteren rechten Ecke,
// Pfosten und Stellfüße im freien Dreieck oben links.
module platte_satz() {
  n = len(abstaende);
  lmax = max([for (a = abstaende) stab_len(a)]);
  innen = bett - [2, 2] * bett_rand;
  w = (n - 1) * (stab_d + 4) + stab_d;        // Breite des Stabbündels
  p = pfosten_sw / cos(30) + 5;               // Rasterabstand für Pfosten/Füße
  r = p / 2;
  // Lage des Bündels beim Winkel t: Startpunkt und Normalenrichtung
  function u(t) = [cos(t), sin(t)];
  function nv(t) = [-sin(t), cos(t)];
  function ecken(t) = [[0, 0], lmax * u(t), lmax * u(t) + w * nv(t), w * nv(t)];
  function start(t) = let(e = ecken(t))
    [innen.x - max([for (q = e) q.x]), -min([for (q = e) q.y])];
  function passt(t) = let(e = ecken(t))
    max([for (q = e) q.x]) - min([for (q = e) q.x]) <= innen.x &&
    max([for (q = e) q.y]) - min([for (q = e) q.y]) <= innen.y;
  function zellen(t) = let(o = start(t) + w * nv(t))
    [for (j = [0 : 10]) for (i = [0 : 10])
       let(c = [r + i * p, innen.y - r - j * p])
       if (c.x <= innen.x - r && c.y >= r && (c - o) * nv(t) > r + 1) c];
  winkel = [for (t = [0 : 0.5 : 60]) if (passt(t) && len(zellen(t)) >= 20) t];
  assert(len(winkel) > 0,
         "Satz passt nicht auf eine Platte – platte_pfosten und platte_staebe einzeln drucken");
  t = len(winkel) > 0 ? winkel[0] : 0;
  z = zellen(t);
  translate([-bett.x / 2 + bett_rand, -bett.y / 2 + bett_rand, 0]) {
    for (i = [0 : n - 1])
      translate(start(t) + (stab_d / 2 + i * (stab_d + 4)) * nv(t)) rotate(t)
        stab(stab_len(abstaende[i]));
    for (i = [0 : 3]) translate(z[i]) pfosten(i < 2 ? [false, true] : [true, true]);
    for (i = [4 : 11]) translate(z[i]) fuss();
    for (i = [12 : 19]) translate(z[i]) mutter();
  }
  %bettrahmen();
}

// Platte 1: 4 Pfosten (stehend), 8 Stellfüße, 8 Kontermuttern
// Die Teile werden zeilenweise von oben nach unten aufgefüllt.
module platte_pfosten() {
  innen = bett - [2, 2] * bett_rand;
  a = pfosten_sw / cos(30) + 6;               // Rastermaße
  k = kopf_sw / cos(30) + 6;
  m = mutter_sw / cos(30) + 6;
  // Liste [Typ, Rastermaß] in Druckreihenfolge
  teile = [each repeat([0, a], 4), each repeat([1, k], 8), each repeat([2, m], 8)];
  // Positionen: Zeilen füllen, Zeilenhöhe = größtes Teil der Zeile
  function lege(i = 0, x = 0, y = 0, zh = 0, acc = []) =
    i >= len(teile) ? acc :
    let(d = teile[i][1], neu = x + d > innen.x,
        x0 = neu ? 0 : x, y0 = neu ? y + zh : y, zh0 = neu ? d : max(zh, d))
    lege(i + 1, x0 + d, y0, zh0, concat(acc, [[x0 + d / 2, y0 + d / 2, y0 + d]]));
  pos = lege();
  assert(max([for (q = pos) q[2]]) <= innen.y, "Teile passen nicht auf eine Platte");
  translate([-bett.x / 2 + bett_rand, bett.y / 2 - bett_rand, 0])
    for (i = idx(teile)) translate([pos[i].x, -pos[i].y, 0]) {
      if (teile[i][0] == 0) pfosten(i < 2 ? [false, true] : [true, true]);
      else if (teile[i][0] == 1) fuss();
      else mutter();
    }
  %bettrahmen();
}

// Platte 2: alle Stäbe liegend; lange Stäbe diagonal
module platte_staebe() {
  n = len(abstaende);
  lmax = max([for (a = abstaende) stab_len(a)]);
  innen = bett - [2, 2] * bett_rand;
  w = (n - 1) * (stab_d + 4);                 // Breite des Stabbündels
  // Winkel so wählen, dass das Bündel (Länge lmax, Breite w) ins Bett passt
  ang = lmax + stab_d <= innen.x ? 0 :
        [for (t = [0 : 0.5 : 60])
           if (lmax * cos(t) + (w + stab_d) * sin(t) <= innen.x &&
               lmax * sin(t) + (w + stab_d) * cos(t) <= innen.y) t][0];
  assert(!is_undef(ang), "Stäbe passen nicht gemeinsam aufs Bett – einzeln drucken (teil = stab)");
  rotate(ang)
    for (i = [0 : n - 1])
      translate([-stab_len(abstaende[i]) / 2, (i - (n - 1) / 2) * (stab_d + 4), 0])
        stab(stab_len(abstaende[i]));
  %bettrahmen();
}

module bettrahmen() translate([0, 0, -0.5]) difference() {
  cube([bett.x, bett.y, 1], center = true);
  cube([bett.x - 2, bett.y - 2, 2], center = true);
}

if (teil == "montage") montage();
else if (teil == "platte_satz") platte_satz();
else if (teil == "platte_pfosten") platte_pfosten();
else if (teil == "platte_staebe") platte_staebe();
else if (teil == "pfosten_ende") pfosten([false, true]);
else if (teil == "pfosten_mitte") pfosten([true, true]);
else if (teil == "stab") {
  l = stab_len(abstaende[stab_nr - 1]);
  rotate(l + stab_d > bett.x - 2 * bett_rand ? atan2(bett.y, bett.x) : 0)
    translate([-l / 2, 0, 0]) stab(l);
  %bettrahmen();
}
else if (teil == "fuss") fuss();
else if (teil == "mutter") mutter();
