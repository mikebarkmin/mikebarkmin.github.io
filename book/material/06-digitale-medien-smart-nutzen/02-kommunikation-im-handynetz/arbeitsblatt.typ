# Arbeitsblatt: Wie wird ein Foto von einem Handy zum anderen geschickt?

```typ
#set page(paper: "a4", margin: 1.5cm)

#let grafik(width, height, content) = {
  let scale = width / content.width()
  let h = content.height() * scale
  let pad = 20pt
  box(
    width: width,
    image(scale: scale, content),
    stroke: silver,
  )
}

#let pfeil(p) = {
  let w = 1cm
  let h = 0.5cm
  path(
    (0, 0) -- (w, 0) -- (w, -h) -- (w + h, 0) -- (w, h) -- (w, 0) -- cycle,
    fill: p.color,
  )
}

#let beschriftung(text, p) = {
  text(size: 10pt, fill: black, text)
}

#let netzwerk = {
  let m1 = image("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100' height='100'%3E%3Ccircle cx='50' cy='50' r='20' fill='%234CAF50'/%3E%3Ctext x='50' y='55' text-anchor='middle' font-family='sans-serif' font-size='12' fill='white'%3EM1%3C/text%3E%3C/svg%3E")
  let m2 = image("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100' height='100'%3E%3Ccircle cx='50' cy='50' r='20' fill='%232196F3'/%3E%3Ctext x='50' y='55' text-anchor='middle' font-family='sans-serif' font-size='12' fill='white'%3EM2%3C/text%3E%3C/svg%3E")
  let m3 = image("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100' height='100'%3E%3Ccircle cx='50' cy='50' r='20' fill='%23FF9800'/%3E%3Ctext x='50' y='55' text-anchor='middle' font-family='sans-serif' font-size='12' fill='white'%3EM3%3C/text%3E%3C/svg%3E")
  let mast = image("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='100' height='150'%3E%3Crect x='40' y='0' width='20' height='150' fill='%23795548'/%3E%3Crect x='30' y='130' width='40' height='20' fill='%23795548'/%3E%3C/svg%3E")

  let netz = (
    m1.at(50, 50),
    m2.at(50, 50),
    m3.at(50, 50),
    mast.at(50, 75),
  )

  let verbindungen = (
    (m1.at(50, 70) -> mast.at(50, 70)),
    (m2.at(50, 70) -> mast.at(50, 70)),
    (m3.at(50, 70) -> mast.at(50, 70)),
  )

  (netz, verbindungen)
}

#let [netz, verbindungen] = netzwerk

#grid(
  columns: (1fr, 1fr),
  gutter: 1cm,
  [
    #align(center, 
      beschriftung("Handy M1", (0,0))
      + grafik(4cm, 4cm, netz)
    ),
    #align(center,
      beschriftung("Handy M2", (0,0))
      + grafik(4cm, 4cm, netz)
    ),
  ],
  [
    #align(center,
      beschriftung("Handy M3", (0,0))
      + grafik(4cm, 4cm, netz)
    ),
    #align(center,
      beschriftung("Mobilfunkmast", (0,0))
      + grafik(4cm, 6cm, mast)
    ),
  ],
)

#v(1cm)

#box(
  width: 16cm,
  fill: rgb("#f5f5f5"),
  stroke: rgb("#ddd"),
  pad(1cm),
  text(size: 12pt, weight: "bold", "Aufgabe:") +
  text(size: 12pt, "
    Zeichne mit Pfeilen ein, wie das Foto von Handy M1 zu Handy M2 kommt.
    Beschrifte die Pfeile mit den Begriffen:
    - Mobilfunkmast
    - Funkzelle
    - Internet
    - Mobilfunknetz
  "),
)
