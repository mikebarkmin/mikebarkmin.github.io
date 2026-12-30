// Lampenschirm in Buntglas-Optik (Tiffany-Imitat)
//
// Ersatzschirm für Pendelleuchten mit E14-Fassung und Schraubring.
// Schwarze "Bleiruten" und drei transparente Farben = 4 Werkzeuge.
//
// NUR MIT LED-LEUCHTMITTEL VERWENDEN (Kunststoff wird durch Hitze weich!)
//
// Druck: Kragen nach unten, Öffnung nach oben, ohne Stützen. Damit das geht,
//        läuft die Halbkugel oben in einen 45°-Kegel aus.
//
// Koordinaten: z = 0 ist der untere Rand, +z zeigt zur Fassung.
//        Alle Muster werden vom Kugelmittelpunkt aus nach außen projiziert.

include <BOSL2/std.scad>
include <BOSL2/rounding.scad>

/* [Ansicht] */
teil = "montage"; // [montage, druck, blei, farbe1, farbe2, farbe3, passring]
muster = "bluete"; // [bluete, mosaik, weihnacht]

/* [Fassung - bitte nachmessen!] */
// Durchmesser des Lochs, durch das die Fassung gesteckt wird
loch_d = 29;
// Außendurchmesser der ebenen Auflagefläche
kragen_d = 42;
// Dicke der Auflagefläche (wie das Glas, damit der Schraubring greift)
kragen_dicke = 2.4;

/* [Schirm] */
// Außendurchmesser (ohne Randwulst)
schirm_d = 140;
// Dicke der "Glas"-Flächen
glas = 1.6;
// Breite der Bleiruten
rute_b = 2.4;
// Wie weit die Bleiruten außen vorstehen
rute_h = 0.8;

/* [Blüte] */
blaetter = 8;

/* [Weihnacht] */
// Anzahl Tannenbäume (und Sterne)
baeume = 6;

/* [Mosaik] */
// Anzahl Scherben auf der ganzen Kugel (etwa die Hälfte ist sichtbar)
scherben = 90;
zufall = 7;

/* [Farben der Vorschau] */
f_blei = "#1a1a1a";
f1 = "#d6337c";
f2 = "#f5a623";
f3 = "#1fa8a0";
// Weihnacht: Hintergrund, Tannen, Sterne (Gelb oder Weiß)
w1 = "#c8202c";
w2 = "#1c8a3c";
w3 = "#ffd23a";

/* [Hidden] */
// Die Montage ist nur eine Ansicht: gröber, damit sie im Browser schnell genug
// fertig wird. Alle Druckteile bleiben fein.
grob = teil == "montage";
$fn = grob ? 72 : 144;
R = schirm_d / 2;
H = sqrt(2) * R - kragen_d / 2; // Gesamthöhe
weit = 2 * R;
sektor = 360 / blaetter;
eps = 0.01;

assert(loch_d < kragen_d - 6, "Kragen zu schmal für das Loch");
assert(kragen_d < schirm_d / 2, "Kragen zu groß für den Schirm");
echo(str("Schirm: Durchmesser ", schirm_d + 2 * rand_v, " mm, Höhe ", H, " mm"));

// ---------- Grundform ----------

rand_v = 1.6; // Überstand des Randwulstes
rand_h = 3;

// Gefüllter Körper: Kugel mit tangentialem 45°-Kegel, um "off" versetzt
module koerper(off, oben) {
  r = R + off;
  rotate_extrude()
    polygon(concat(
      [[0, -eps * (off < 0 ? 1 : 0)], [r, -eps * (off < 0 ? 1 : 0)]],
      [for (a = [0:3:45]) r * [cos(a), sin(a)]],
      [[sqrt(2) * r - oben, oben], [0, oben]]));
}

module schale(off = 0) {
  difference() {
    koerper(off, H);
    koerper(-glas, H - kragen_dicke);
    cylinder(d = loch_d, h = 3 * H, center = true);
  }
}

// ---------- Projektion ----------

// Richtung aus Azimut und Winkel zur Achse (0 = Fassung, 90 = Rand)
function richt(az, t) = [sin(t) * cos(az), sin(t) * sin(az), cos(t)];

module strahl(d)
  multmatrix(rot(from = UP, to = d)) up(R / 4) cylinder(d = rute_b, h = weit, $fn = grob ? 6 : 12);

module rute(pfad)
  for (i = [0:len(pfad) - 2]) hull() { strahl(pfad[i]); strahl(pfad[i + 1]); }

// ---------- Muster "Blüte" ----------

// Glatte Kurve durch die Stützpunkte, Breite höchstens bis zum Nachbarblatt
function glatt(p) = [for (q = smooth_path([for (a = p) [a[0], 20 * a[1]]],
    relsize = .3, splinesteps = grob ? 1 : 3)) [q[0], max(0, min(1, q[1] / 20))]];

// Stützpunkte [Winkel zur Achse, halbe Breite als Anteil des halben Sektors]
innen_p = glatt([[8, .55], [16, .60], [24, .72], [32, .82], [40, .84], [48, .74],
           [55, .54], [61, .29], [66, 0]]);
aussen_p = concat([[8, 1]], glatt([[54, 1], [60, .96], [66, .82], [72, .58], [77, .31], [81, 0]]));

module blatt(p, az) {
  w = sektor / 2;
  for (i = [0:len(p) - 2])
    hull() polyhedron_punkte(concat([[0, 0, 0]],
      [for (q = [p[i], p[i + 1]], s = [-1, 1]) weit * richt(az + s * w * q[1], q[0])]));
}

module polyhedron_punkte(pts) {
  // Punktwolke als winzige Würfel, hull() macht daraus den Körper
  for (p = pts) translate(p) cube(eps, center = true);
}

module blatt_rand(p, az)
  for (s = [-1, 1]) rute([for (q = p) richt(az + s * sektor / 2 * q[1], q[0])]);

module innen_blaetter() for (i = [0:blaetter - 1]) blatt(innen_p, i * sektor);
module aussen_blaetter() for (i = [0:blaetter - 1]) blatt(aussen_p, (i + .5) * sektor);

module bluete_ruten() {
  for (i = [0:blaetter - 1]) {
    blatt_rand(innen_p, i * sektor);
    // Mittelader der inneren Blätter
    rute([for (t = [8, 22, 36, 46]) richt(i * sektor, t)]);
    // Spitze der äußeren Blätter bis zum Rand
    rute([richt((i + .5) * sektor, 81), richt((i + .5) * sektor, 92)]);
    // Zwischen den äußeren Blättern bis zum Rand
    rute([for (t = [66, 78, 92]) richt(i * sektor, t)]);
  }
  difference() {
    for (i = [0:blaetter - 1]) blatt_rand(aussen_p, (i + .5) * sektor);
    innen_blaetter();
  }
}

// ---------- Muster "Mosaik" (Voronoi auf der Kugel) ----------

rnd = rands(-1, 1, 3 * scherben, zufall);
m_pkt = [for (i = [0:scherben - 1])
  let (z = 1 - (2 * i + 1) / scherben, a = i * 137.508)
  unit([sqrt(1 - z * z) * cos(a), sqrt(1 - z * z) * sin(a), z]
       + 1.1 / sqrt(scherben) * [rnd[3 * i], rnd[3 * i + 1], rnd[3 * i + 2]])];
m_fl = muster == "mosaik" ? hull3d_faces(m_pkt) : [];
// Ecken der Scherben = Normalen der Hüllflächen
m_eck = [for (f = m_fl)
  let (n = unit(cross(m_pkt[f[1]] - m_pkt[f[0]], m_pkt[f[2]] - m_pkt[f[0]])))
  n * m_pkt[f[0]] < 0 ? -n : n];
m_zelle = [for (i = [0:1:scherben - 1])
  [for (k = [0:1:len(m_fl) - 1]) if (in_list(i, m_fl[k])) k]];
function m_nachbar(i, j) = len([for (k = m_zelle[i]) if (in_list(k, m_zelle[j])) k]) >= 2;
// Jede Scherbe bekommt die Farbe, die bei ihren Nachbarn am seltensten ist
function m_faerben(i = 0, c = []) = i >= len(m_pkt) ? c :
  let (n = [for (f = [0:2]) len([for (j = [0:1:i - 1]) if (c[j] == f && m_nachbar(i, j)) 1])],
       best = [for (f = [0:2]) if (n[f] == min(n)) f])
  m_faerben(i + 1, concat(c, [best[floor(abs(rnd[i]) * .999 * len(best))]]));
m_farbe = muster == "mosaik" ? m_faerben() : [];

module mosaik_zellen(f)
  for (i = [0:scherben - 1]) if (m_farbe[i] == f && m_pkt[i].z > -.5)
    hull() polyhedron_punkte(concat([[0, 0, 0]], [for (k = m_zelle[i]) weit * m_eck[k]]));

module mosaik_ruten()
  for (a = [0:1:len(m_fl) - 2], b = [a + 1:1:len(m_fl) - 1])
    if (max(m_eck[a].z, m_eck[b].z) > -.1
        && len([for (p = m_fl[a]) if (in_list(p, m_fl[b])) 1]) >= 2)
      rute([m_eck[a], m_eck[b]]);

// ---------- Muster "Weihnacht" ----------

// Umriss der Tanne: [Winkel zur Achse, halbe Breite in mm], Spitze zuerst
tanne_p = [[34, 0], [51, 13], [51, 6], [66, 19], [66, 10], [80, 25], [80, 4]];
stamm_p = [[80, 4], [92, 4]];
// Christbaumkugeln: [Winkel, seitlicher Versatz in mm, Farbe 1 oder 3]
kugeln = [[59, 0, 3], [73, -10, 1], [74, 8, 1]];
kugel_r = 4.6;
stern_t = 43; // Winkel der Sternmitte
stern_r = [14, 6.2]; // Spitzen, Kerben

// Richtung aus Azimut, Winkel und seitlichem Versatz in mm
function versatz(az, t, x) = richt(az + x / (R * sin(t)) * 180 / PI, t);
// Punkt einer kleinen ebenen Figur um die Richtung (az, t), +y zur Fassung
function lokal(az, t, p) = unit(R * richt(az, t)
  + p[0] * [-sin(az), cos(az), 0] - p[1] * richt(az, t + 90));

function stern_pfad(az) = [for (i = [0:10])
  lokal(az, stern_t, stern_r[i % 2] * [sin(36 * i), cos(36 * i)])];
function kugel_pfad(az, k) = [for (a = [0:22.5:360])
  lokal(az + k[1] / (R * sin(k[0])) * 180 / PI, k[0], kugel_r * [cos(a), sin(a)])];

module kegel(dirs)
  hull() polyhedron_punkte(concat([[0, 0, 0]], [for (d = dirs) weit * d]));

module w_streifen(p, az)
  for (i = [0:len(p) - 2]) if (p[i][0] != p[i + 1][0])
    for (k = [-1:.5:.5]) // schmal geteilt, damit die Kanten der Wölbung folgen
      kegel([for (q = [p[i], p[i + 1]], s = [k, k + .5]) versatz(az, q[0], s * q[1])]);

module je_baum() for (i = [0:baeume - 1]) zrot(i * 360 / baeume) children();

module w_kugeln(f) je_baum() for (k = kugeln) if (k[2] == f) kegel(kugel_pfad(0, k));

module w_tannen() difference() {
  je_baum() w_streifen(tanne_p, 0);
  w_kugeln(1);
  w_kugeln(3);
}

module w_gelb() {
  je_baum() w_streifen(stamm_p, 0);
  w_kugeln(3);
  az = 180 / baeume;
  je_baum() let (p = stern_pfad(az)) for (i = [0:9])
    kegel([richt(az, stern_t), p[i], p[i + 1]]);
}

module weihnacht_ruten() {
  az = 180 / baeume;
  st = stern_pfad(az);
  je_baum() {
    for (p = [tanne_p, stamm_p], s = [-1, 1])
      rute([for (q = p) versatz(0, q[0], s * q[1])]);
    // Trennlinien zwischen den Stufen der Tanne und über dem Stamm
    for (i = [2, 4, 6])
      rute([for (s = [-1:.5:1]) versatz(0, tanne_p[i][0], s * tanne_p[i][1])]);
    for (k = kugeln) rute(kugel_pfad(0, k));
    rute(st);
    // Trennlinien des Hintergrunds
    rute([richt(0, 8), richt(0, tanne_p[0][0])]);
    rute([richt(az, 8), st[0]]);
    rute([st[8], richt(0, tanne_p[0][0])]);
    zrot(-360 / baeume) rute([st[2], richt(360 / baeume, tanne_p[0][0])]);
    rute([st[5], richt(az, 70), richt(az, 92)]);
  }
}

// ---------- Teile ----------

module ruten_roh() {
  if (muster == "bluete") bluete_ruten();
  else if (muster == "weihnacht") weihnacht_ruten();
  else mosaik_ruten();
  // Kragen und Rand sind immer ganz schwarz
  up(H - 3) cylinder(d = schirm_d, h = 10);
  down(10) cylinder(d = 2 * schirm_d, h = 10 + rand_h);
}

module blei() {
  intersection() { schale(rute_h); ruten_roh(); }
  // Randwulst, zur Kuppel hin 45° abgeschrägt (im Druck stützenfrei)
  rotate_extrude()
    polygon([[R - glas / 2, 0], [R + rand_v, 0], [R + rand_v, rand_h - rand_v],
             [R, rand_h], [R - glas / 2, rand_h]]);
}

module glas_farbe(f) {
  difference() {
    intersection() {
      schale();
      if (muster == "mosaik") mosaik_zellen(f - 1);
      else if (muster == "weihnacht" && f == 2) w_tannen();
      else if (muster == "weihnacht" && f == 3) w_gelb();
      else if (muster == "weihnacht") cylinder(r = weit, h = weit);
      else if (f == 1) innen_blaetter();
      else if (f == 2) aussen_blaetter();
      else cylinder(r = weit, h = weit);
    }
    if (muster == "bluete" && f >= 2) innen_blaetter();
    if (muster == "bluete" && f == 3) aussen_blaetter();
    if (muster == "weihnacht" && f == 1) { w_tannen(); w_gelb(); }
    // Rohform statt blei(): vermeidet deckungsgleiche Flächen
    ruten_roh();
  }
}

module schirm() {
  // render(): sonst bricht die Vorschau (F5) mit "Normalized tree is growing
  // past 200000 elements" ab
  color(f_blei) render() blei();
  color(muster == "weihnacht" ? w1 : f1, .75) render() glas_farbe(1);
  color(muster == "weihnacht" ? w2 : f2, .75) render() glas_farbe(2);
  color(muster == "weihnacht" ? w3 : f3, .75) render() glas_farbe(3);
}

// Drucklage: Kragen auf dem Bett. Für alle Teile gleich, damit sie im Slicer
// als ein Objekt zusammenpassen.
module drucklage() up(H) xrot(180) children();

if (teil == "montage") schirm();
else if (teil == "druck") drucklage() schirm();
else if (teil == "blei") drucklage() render() blei();
else if (teil == "farbe1") drucklage() render() glas_farbe(1);
else if (teil == "farbe2") drucklage() render() glas_farbe(2);
else if (teil == "farbe3") drucklage() render() glas_farbe(3);
else if (teil == "passring") difference() {
  cylinder(d = kragen_d, h = kragen_dicke);
  cylinder(d = loch_d, h = 3 * kragen_dicke, center = true);
}
