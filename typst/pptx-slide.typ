#let ink = rgb("#282522")
#let muted = rgb("#554F48")
#let faint = rgb("#A49C93")
#let grid-color = rgb("#E3DDD4")
#let surface = rgb("#FAF7F2")

#let terracotta = rgb("#B6634B")
#let sage = rgb("#527967")
#let indigo = rgb("#49687E")
#let plum = rgb("#80647A")
#let ochre = rgb("#B08443")

#let edge = 8mm
#let figure-height = 86mm

#let body-size = 15.2pt
#let note-size = 10.6pt

#let accent-stroke = 1.2pt
#let hairline = 0.5pt
#let highlight-tint = 82%
#let stroke-tint = 12%

#set page(paper: "presentation-16-9", margin: edge, fill: white)
#set text(size: body-size, fill: ink, top-edge: "ascender", font: "Georgia")
#set par(leading: 0.85em, spacing: 1.42em, justify: true)
#set block(spacing: 1.3em)

#set highlight(fill: ochre.lighten(highlight-tint))
#set underline(stroke: accent-stroke + sage.lighten(stroke-tint), offset: 2.8pt, evade: true)
#set strike(stroke: accent-stroke + plum.lighten(stroke-tint))
#set quote(block: true, quotes: true)

#show quote.where(block: true): set text(fill: muted)

#let polar-spiral(height: figure-height) = layout(available => {
  let width = available.width
  let center = (width / 2, height / 2)
  let max-radius = calc.min(width, height) * 0.44
  let ring-step = max-radius / 4
  let horizontal-reach = width * 0.41
  let vertical-reach = max-radius * 1.03

  let growth = 2 / calc.pi * calc.ln((1 + calc.sqrt(5)) / 2)
  let base-radius = max-radius * 0.068

  let polar(radius, angle) = (
    center.at(0) + radius * calc.cos(angle),
    center.at(1) - radius * calc.sin(angle),
  )
  let spiral(angle) = polar(base-radius * calc.exp(growth * angle), angle)

  let samples = range(181).map(step => spiral((-0.35 + 3.11 * step / 180) * calc.pi))
  let nodes = (
    (0.25, sage),
    (1.05, indigo),
    (1.60, plum),
    (2.15, ochre),
    (2.70, terracotta),
  )

  let patch = (
    range(17).map(step => polar(ring-step * 2, (1.12 + 0.20 * step / 16) * calc.pi))
      + range(17).map(step => polar(ring-step * 3, (1.32 - 0.20 * step / 16) * calc.pi))
  )
  let sector = (center,) + range(31).map(step => spiral((2.15 + 0.55 * step / 30) * calc.pi))
  let arc = range(21).map(step => polar(ring-step * 1.25, 0.70 * calc.pi * step / 20))

  let outer = spiral(2.70 * calc.pi)
  let tangent-angle = 1.60 * calc.pi
  let tangent-origin = spiral(tangent-angle)
  let delta-x = growth * calc.cos(tangent-angle) - calc.sin(tangent-angle)
  let delta-y = -(growth * calc.sin(tangent-angle) + calc.cos(tangent-angle))
  let norm = calc.sqrt(delta-x * delta-x + delta-y * delta-y)
  let (unit-x, unit-y) = (delta-x / norm, delta-y / norm)
  let tangent-length = ring-step * 1.7
  let arrow-length = tangent-length * 0.18
  let arrow-half = arrow-length * 0.5
  let tip = (
    tangent-origin.at(0) + unit-x * tangent-length,
    tangent-origin.at(1) + unit-y * tangent-length,
  )
  let wing-left = (
    tip.at(0) - unit-x * arrow-length + unit-y * arrow-half,
    tip.at(1) - unit-y * arrow-length - unit-x * arrow-half,
  )
  let wing-right = (
    tip.at(0) - unit-x * arrow-length - unit-y * arrow-half,
    tip.at(1) - unit-y * arrow-length + unit-x * arrow-half,
  )

  let node-radius = 3.8pt
  let halo-radius = node-radius * 1.75
  let origin-radius = node-radius * 0.5

  rect(width: width, height: height, fill: surface, stroke: none, inset: 0pt)[
    #set text(size: note-size)
    #place(
      dx: center.at(0) - max-radius,
      dy: center.at(1) - max-radius,
      circle(radius: max-radius, fill: gradient.radial(
        ochre.transparentize(86%),
        indigo.transparentize(93%),
        surface.transparentize(100%),
      )),
    )

    #for index in (1, 2, 3, 4) {
      let radius = ring-step * index
      place(
        dx: center.at(0) - radius,
        dy: center.at(1) - radius,
        circle(radius: radius, stroke: (paint: grid-color, thickness: hairline, dash: "densely-dotted")),
      )
    }

    #place(line(
      start: (center.at(0) - horizontal-reach, center.at(1)),
      end: (center.at(0) + horizontal-reach, center.at(1)),
      stroke: hairline + grid-color,
    ))
    #for degrees in (45, 90, 135) {
      let radians = degrees * calc.pi / 180
      place(line(
        start: polar(-vertical-reach, radians),
        end: polar(vertical-reach, radians),
        stroke: hairline + grid-color,
      ))
    }

    #place(dx: center.at(0) + horizontal-reach + 2mm, dy: center.at(1) - note-size / 2, text(fill: faint)[$0$])
    #place(dx: center.at(0) - horizontal-reach - 6.5mm, dy: center.at(1) - note-size / 2, text(fill: faint)[$pi$])

    #place(curve(
      fill: indigo.transparentize(highlight-tint),
      stroke: accent-stroke * 0.75 + indigo.lighten(stroke-tint),
      curve.move(patch.first()),
      ..patch.slice(1).map(curve.line),
      curve.close(),
    ))
    #let patch-label = polar(ring-step * 3.55, 1.22 * calc.pi)
    #place(dx: patch-label.at(0) - 34pt, dy: patch-label.at(1) - 1pt, text(fill: indigo)[$r dif r dif theta$])

    #place(curve(
      fill: gradient.radial(ochre.transparentize(85%), terracotta.transparentize(93%)),
      curve.move(sector.first()),
      ..sector.slice(1).map(curve.line),
      curve.close(),
    ))

    #place(curve(
      stroke: accent-stroke * 0.75 + ochre.lighten(stroke-tint),
      curve.move(arc.first()),
      ..arc.slice(1).map(curve.line),
    ))
    #place(dx: center.at(0) + ring-step * 0.7, dy: center.at(1) - ring-step * 1.5, text(
      fill: ochre.darken(stroke-tint),
    )[$theta$])

    #place(line(
      start: center,
      end: outer,
      stroke: (paint: terracotta.lighten(stroke-tint), thickness: accent-stroke * 0.85, dash: "dashed"),
    ))
    #place(
      dx: (center.at(0) + outer.at(0)) / 2 - 14pt,
      dy: (center.at(1) + outer.at(1)) / 2 - 5pt,
      text(fill: terracotta)[$r$],
    )

    #place(line(start: tangent-origin, end: tip, stroke: accent-stroke + plum))
    #place(polygon(fill: plum, tip, wing-left, wing-right))
    #place(dx: tip.at(0) + 3.5pt, dy: tip.at(1) - note-size / 2, text(fill: plum)[$dif s$])

    #place(curve(
      stroke: stroke(
        paint: gradient.linear(
          indigo.transparentize(80%),
          sage.transparentize(80%),
          ochre.transparentize(80%),
          terracotta.transparentize(80%),
          angle: 35deg,
        ),
        thickness: accent-stroke * 4.5,
        cap: "round",
        join: "round",
      ),
      curve.move(samples.first()),
      ..samples.slice(1).map(curve.line),
    ))
    #place(curve(
      stroke: stroke(
        paint: gradient.linear(indigo, sage, ochre, terracotta, angle: 35deg),
        thickness: accent-stroke * 1.75,
        cap: "round",
        join: "round",
      ),
      curve.move(samples.first()),
      ..samples.slice(1).map(curve.line),
    ))

    #place(dx: center.at(0) - origin-radius, dy: center.at(1) - origin-radius, circle(
      radius: origin-radius,
      fill: muted,
    ))
    #place(dx: center.at(0) + 4pt, dy: center.at(1) + 5.5pt, text(fill: faint)[$(0, 0)$])

    #for (turn, color) in nodes {
      let point = spiral(turn * calc.pi)
      place(dx: point.at(0) - halo-radius, dy: point.at(1) - halo-radius, circle(
        radius: halo-radius,
        fill: color.transparentize(80%),
      ))
      place(dx: point.at(0) - node-radius, dy: point.at(1) - node-radius, circle(
        radius: node-radius,
        fill: color,
        stroke: accent-stroke * 0.75 + white,
      ))
    }

    #place(dx: outer.at(0) - 32pt, dy: outer.at(1) - 15pt, text(fill: terracotta)[$r -> infinity$])
  ]
})

#stack(
  dir: ltr,
  spacing: edge,
  box(width: 50% - edge / 2, height: 100%)[
    #text(lang: "zh")[
      此虽免乎行，犹有所待者也。若夫乘天地之正，#highlight(fill: terracotta.lighten(highlight-tint))[而御六气之辩]，以游无穷者，彼且恶乎待哉？
      // 蜩与学鸠笑之曰：“#highlight(fill: terracotta.lighten(highlight-tint))[我决起而飞，抢榆枋而止]，时则不至，而控于地而已矣，奚以之九万里而南为？”适莽苍者，三餐而反，腹犹果然；适百里者，宿舂粮；适千里者，三月聚粮。之二虫又何知！
      // 北冥有鱼，其名为鲲；化而为鸟，其名为鹏。鹏之徙于南冥也，水击三千里，#highlight(fill: terracotta.lighten(highlight-tint))[抟扶摇而上者九万里]，去以六月息者也。天之苍苍，其正色邪？其远而无所至极邪？
    ]

    #text(lang: "en")[
      #quote(attribution: [William Blake])[
        #smallcaps[To see a] #highlight(fill: sage.lighten(highlight-tint))[World] in a Grain of Sand, and a Heaven in a Wild Flower, hold #underline[Infinity] in the palm of your hand, and #emph[Eternity] in an hour.
      ]
    ]

    #text(lang: "ja")[
      ゆく河の流れは#underline(stroke: accent-stroke + plum.lighten(stroke-tint))[絶えずして]、しかも#strike[もとの水]にあらず。よどみに浮かぶうたかたは、#highlight(fill: plum.lighten(highlight-tint))[かつ消えかつ結びて]、久しくとどまりたるためしなし。
    ]

    #text(lang: "fr")[
      L’homme n’est qu’un roseau, le plus faible de la nature ; mais c’est un #highlight(fill: indigo.lighten(highlight-tint))[roseau pensant] : quand l’univers l’écraserait, toute notre #strong[dignité] consiste en la pensée.
    ]

    #text(lang: "de")[
      Zwei #highlight[Seelen] wohnen, ach! in meiner Brust, die eine will sich von der andern trennen ; wer immer strebend sich bemüht, den können wir #underline[erlösen].
    ]
  ],
  box(width: 50% - edge / 2, height: 100%)[
    #polar-spiral()

    $
      integral.double_(RR^2) e^(-(x^2 + y^2)) dif x dif y
      space = space integral_0^(2pi) integral_0^infinity e^(-#text(fill: terracotta)[$r$]^2) #text(fill: terracotta)[$r$] dif #text(fill: terracotta)[$r$] dif #text(fill: ochre)[$theta$]
      space = space #text(fill: indigo)[$pi$]
    $

    #text(lang: "it")[
      #emph[Considerate la vostra semenza : fatti non foste a viver come bruti, ma per seguir #underline(stroke: accent-stroke + terracotta.lighten(stroke-tint))[virtute e canoscenza].]
    ]

    #text(lang: "es")[
      #highlight[La libertad], Sancho, es uno de los más preciosos dones que dieron los cielos ; el #strike(stroke: accent-stroke + ochre.lighten(stroke-tint))[cautiverio] es el mayor mal.
    ]
  ],
)
