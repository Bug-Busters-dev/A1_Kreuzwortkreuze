
// Einstellungen
#let cell-size = 1.4cm
#let bg = rgb("#ffdc55")
#let blue = rgb("#00a9ed")
#let pink = rgb("#ed1680")

// Normales Feld
#let cell(letter) = box(
  width: cell-size,
  height: cell-size,
  fill: bg,
  stroke: 0.8pt + black,
  inset: 0pt,
  align(center + horizon)[
    #text(size: 20pt, weight: "bold", fill: blue)[#letter]
  ]
)

// Feld mit zwei diagonalen Buchstaben

#let split(top-letter, bottom-letter) = box(
  width: cell-size,
  height: cell-size,
  fill: bg,
  stroke: 0.8pt + black,
  inset: 0pt,
)[
  #place(
    alignment.top + alignment.left,
    dx: 5pt,
    dy: 3pt,
  )[
    #text(size: 18pt, weight: "bold", fill: pink)[#top-letter]
  ]

  #place(
    alignment.bottom + alignment.right,
    dx: -5pt,
    dy: -3pt,
  )[
    #text(size: 18pt, weight: "bold", fill: blue)[#bottom-letter]
  ]

  #place(
    line(
      start: (0%, 100%),
      end: (100%, 0%),
      stroke: 0.8pt + black,
    )
  )
]
