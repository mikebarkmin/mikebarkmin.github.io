---
title: Abdeckung für Antennen- und Netzwerkdose
---

# Abdeckung für Antennen- und Netzwerkdose

Eine Abdeckung für eine Wanddose mit zwei Antennenbuchsen und einer Netzwerkbuchse. **Ohne Bohren und ohne Kleben an der Wand.**

Ein Magnet (4 x 2 mm) auf der Rückseite hält die Abdeckung an der Stahlschraube der Dose. Zwei lose Führungen in den Antennenbuchsen halten sie gerade. Zum Abnehmen greift man mit dem Fingernagel in die Kerbe an der Unterkante.

**Vor dem Drucken** die Vertiefung der Dose nachmessen und `recess_width` und `recess_height` eintragen. Die voreingestellten Werte sind aus Fotos geschätzt, auf etwa einen halben Millimeter genau. Danach zuerst mit `part = "fit_test"` das kleine Teststück drucken. Es zeigt in wenigen Minuten, ob die Führungen und der Magnet passen.

**Drucken:** Vorderseite nach unten, keine Stützen, 3 Perimeter, 25 % Infill, PLA.

**Magnet einsetzen:** Die Tasche ist tiefer als der Magnet, damit die Schraube ihn beim Aufsetzen auf die richtige Tiefe drückt.

:::codebude{id="d7cd4e8c7d10a793b880d8065816f92df4d673bc799d9ed3335fa08e13c003b6" type="openscad"}
::file{path="main.scad" src="./wall-socket-cover.scad"}
:::
