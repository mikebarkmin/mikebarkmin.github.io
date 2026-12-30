---
title: Lückenschutz für offene Treppen
---

# Lückenschutz für offene Treppen

Ein kleines Geländer, das die Lücke zwischen zwei Stufen einer offenen Treppe schließt, damit Kinder nicht hindurchrutschen können. **Ohne Bohren und ohne Kleben.**

Sechskant-Pfosten werden mit Stellfüßen zwischen der unteren und der oberen Stufe eingespannt. Waagerechte Rundstäbe verbinden die Pfosten. Dreht man die Füße heraus, wird der Pfosten länger und klemmt fest.

**Ein Satz:** 4 Pfosten (2 × Ende, 2 × Mitte), 3 Stäbe, 8 Stellfüße, 8 Kontermuttern.

**Drucken** (Prusa Core One INDX, 248 × 205 × 270 mm – für die Core One ohne INDX `bett = [250, 220]` eintragen):

- `platte_pfosten`: 4 Pfosten stehend, 8 Stellfüße mit dem Kopf nach unten, 8 Kontermuttern flach
- `platte_staebe`: 3 Stäbe liegend, diagonal
- `platte_satz`: alles auf einer Platte – nur bei kürzeren Pfostenabständen möglich

Alle Teile werden ohne Stützen gedruckt. Die Stäbe haben einen tropfenförmigen Querschnitt mit flacher Seite. Beim Einstecken zeigt die flache Seite nach oben, so wie die Aufnahme im Pfosten.

**Empfohlene Einstellungen:** PETG oder ASA (PLA gibt unter Dauerlast nach und die Klemmung lässt nach). Stellfüße und Muttern mit 100 % Infill drucken, die Pfosten mit mindestens 4 Perimetern. Die Stäbe liegen nur auf einem schmalen Streifen auf – Brim verwenden.

**Vor dem Drucken** die Spalthöhe zwischen den Stufen (`spalt_h`) und die gewünschten Pfostenabstände (`abstaende`) eintragen. Die Konsole zeigt, welche Spalthöhen mit den Füßen erreicht werden. Ein Filzgleiter unter jedem Fußkopf schont das Holz.

**Montage:** Kontermuttern auf die Stellfüße drehen, Füße in die Pfosten eindrehen, Satz einsetzen und die Füße herausdrehen, bis alles fest klemmt. Dann die Muttern gegen den Pfosten kontern, damit sich die Füße nicht von selbst lockern. Den festen Sitz regelmäßig prüfen – das Geländer hält nur durch Klemmung und ist kein geprüftes Kinderschutzprodukt.

:::codebude{id="8c1f4e7a2b9d6035e1a4c7f02d8b5e3916a0c4f7b2e8d5a1093c6f4e7b2a8d51" type="openscad"}
::file{path="main.scad" src="./treppen-lueckenschutz.scad"}
:::
