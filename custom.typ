// Custom Typst template for Edward Elgar / Academic Book Chapter format (169mm x 244mm)

// Standard Typst variables expected by Quarto Pandoc writer
#let equation-numbering = "(1)"
#let section-numbering = "1.1"

// Pandoc syntax highlighting definitions for Typst
#let NormalTok(x) = x
#let KeywordTok(x) = text(fill: rgb("000080"), weight: "bold", x)
#let DataTypeTok(x) = text(fill: rgb("800000"), x)
#let DecValTok(x) = text(fill: rgb("0000FF"), x)
#let BaseNTok(x) = text(fill: rgb("0000FF"), x)
#let FloatTok(x) = text(fill: rgb("0000FF"), x)
#let CharTok(x) = text(fill: rgb("008000"), x)
#let StringTok(x) = text(fill: rgb("008000"), x)
#let CommentTok(x) = text(fill: rgb("808080"), style: "italic", x)
#let OtherTok(x) = x
#let AlertTok(x) = text(fill: rgb("FF0000"), weight: "bold", x)
#let ErrorTok(x) = text(fill: rgb("FF0000"), weight: "bold", x)
#let AttributeTok(x) = text(fill: rgb("1e70bf"), x)

#let conf(
  title: none,
  authors: (),
  abstract: none,
  margin: (x: 19mm, y: 25.5mm),
  pagenumbering: "1",
  doc,
) = {
  // Configure Royal Octavo / Academic Book Chapter page dimensions (169 x 244 mm)
  set page(
    width: 169mm,
    height: 244mm,
    margin: margin,
    numbering: pagenumbering,
  )

  set text(size: 11pt, font: "Times New Roman")
  set par(justify: true, leading: 0.65em)

  // Title section
  if title != none {
    align(center)[
      #block(inset: (bottom: 1.5em))[
        #text(weight: "bold", size: 1.5em)[#title]
      ]
    ]
  }

  // Authors grid section
  if authors.len() > 0 {
    let ncols = calc.min(authors.len(), 3)
    grid(
      columns: (1fr,) * ncols,
      row-gutter: 1.5em,
      column-gutter: 1em,
      ..authors.map(author =>
          align(center)[
            #text(weight: "semibold")[#author.name] \
            #text(style: "italic", size: 0.9em)[#author.affiliation] \
            #text(size: 0.85em)[#author.email]
          ]
      )
    )
  }

  // Abstract section
  if abstract != none {
    v(1em)
    block(
      fill: rgb("f8f9fa"),
      inset: 1.2em,
      radius: 4pt,
      stroke: 0.5pt + rgb("e9ecef")
    )[
      #text(weight: "bold")[Abstract] \
      #v(0.4em)
      #text(size: 0.95em, style: "italic")[#abstract]
    ]
    v(1em)
  }

  doc
}

#show: doc => conf(
$if(title)$
  title: [$title$],
$endif$
$if(by-author)$
  authors: (
$for(by-author)$
    ( name: [$it.name.literal$], affiliation: [$for(it.affiliations)$$it.name$$sep$, $endfor$], email: [$it.email$] ),
$endfor$
  ),
$endif$
  abstract: [$abstract$],
  doc,
)

$body$
