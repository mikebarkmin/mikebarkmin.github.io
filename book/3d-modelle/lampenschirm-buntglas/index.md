---
title: Lampenschirm in Buntglas-Optik
---

# Lampenschirm in Buntglas-Optik

Ein farbiger Ersatzschirm für kleine Pendelleuchten mit E14-Fassung und Schraubring, im Stil einer Tiffany-Lampe: schwarze „Bleiruten“ und drei transparente Farben.

**Nur mit LED-Leuchtmittel verwenden!** Glüh- und Halogenlampen werden so heiß, dass der Kunststoff weich wird oder schmilzt. Das Leuchtmittel darf den Schirm nicht berühren. Nach dem ersten Einbau die Temperatur am Kragen nach einer Stunde prüfen. Vor dem Schirmwechsel den Strom abschalten.

**Muster:** `bluete` (zwei Reihen Blütenblätter), `mosaik` (zufällige Scherben, mit `zufall` ändert sich die Anordnung) oder `weihnacht` (Tannen mit Christbaumkugeln und Sternen; `farbe1` rot, `farbe2` grün, `farbe3` gelb oder weiß).

**Vor dem Drucken** am alten Schirm `loch_d`, `kragen_d` und `kragen_dicke` nachmessen und zuerst den `passring` drucken. Er zeigt in wenigen Minuten, ob die Fassung passt und der Schraubring greift.

**Drucken** (4 Werkzeuge, z. B. Prusa Core One INDX):

- `blei`, `farbe1`, `farbe2` und `farbe3` einzeln als STL exportieren
- alle vier Dateien gleichzeitig in den PrusaSlicer laden und als **ein Objekt mit mehreren Teilen** importieren, dann jedem Teil sein Werkzeug zuweisen
- Kragen nach unten, keine Stützen, Brim empfohlen
- PETG: Schwarz deckend, die drei Farben transparent (kein PLA, es wird schon ab etwa 55 °C weich)
- 100 % Infill, damit die Scheiben gleichmäßig leuchten

Die Kuppel läuft oben in einen 45°-Kegel aus, damit sie ohne Stützen druckbar ist. Sie ist dadurch etwas spitzer als eine Halbkugel.

:::codebude{id="42c65e29c8933d6a4c8a4dbee7ce75f5d4f05207ec4c023405931da8fa6953b6" type="openscad"}
::file{path="main.scad" src="./lampenschirm-buntglas.scad"}
:::
