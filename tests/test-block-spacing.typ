// typst compile --root . tests/test-block-spacing.typ /tmp/test-block-spacing.pdf
// `above` / `below` apply the same way whatever the layout path: a fixed
// column count, columns: "auto-fit" and a wrap zone. The last two are built
// inside `layout`, a block of its own, where they used to be ignored (the
// default 1.2em block spacing applied instead).
#import "/lib.typ": tasks, tasks-setup

#let items = [
  + Un
  + Deux
]
#let m(b) = measure(block(width: 10cm, b)).height
#let gaps(..args) = {
  let t = tasks(..args, items)
  (above: m([Texte #t]) - m(t) - m([Texte]), below: m([#t Texte]) - m(t) - m([Texte]))
}
#let paths = (
  fixed: (columns: 2),
  auto-fit: (columns: "auto-fit"),
  wrap-zone: (columns: 2, wrap-zone: (width: 1cm, height: 0.1pt)),
)
#context {
  for (above, below) in ((auto, auto), (0pt, 0pt), (2em, 3pt)) {
    let expected = (
      above: if above == auto { 0.5em.to-absolute() } else { above.to-absolute() },
      below: if below == auto { 0.5em.to-absolute() } else { below.to-absolute() },
    )
    for (name, args) in paths {
      let g = gaps(..args, above: above, below: below)
      for key in ("above", "below") {
        assert(calc.abs(g.at(key) - expected.at(key)) < 0.01pt,
          message: name + " " + key + ": " + repr(g.at(key)) + " != " + repr(expected.at(key)))
      }
    }
  }
  [ok]
}
