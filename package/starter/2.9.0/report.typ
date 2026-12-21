// report.typ
// Standard document and report template

#import "common.typ": *
#import "fonts.typ": *
#import "utils.typ": *

// --- Main Template Setup (General Purpose & Reports) ---
// Configures global document rules such as margins, fonts, paragraphs, heading hierarchy, and academic styling.
#let report(
  lang: "ja",
  supplement-lang: "ja",
  font-size: 10.5pt,
  ja-scale: 0.94,
  heading-font: "gothic",
  strong-font: "gothic",
  caption-style: "mincho",
  punctuation: auto,
  table-style: "booktabs",
  table-breakable: false,
  float-figures: none,
  cite-style: "physics",
  bib-full: false,
  footnote-style: auto,
  color-links: false,
  line-numbers: false,
  paper: "a4",
  margin: (top: 26mm, bottom: 30mm, x: 28mm),
  heading-numbering: none,
  equation-numbering: none,
  figure-numbering: "1",
  indent: false,
  title: "",
  subtitle: "",
  affiliation: "",
  author: "",
  student-id: "",
  date: none,
  abstract: none,
  body,
) = {
  // Select labels dynamically based on the language
  let labels = supplement-labels.at(supplement-lang, default: supplement-labels.ja)
  in-appendix.update(false)

  // --- Page & Document Properties ---
  set document(.._build-doc-meta(title: title, author: author, date: date))
  set page(
    paper: paper,
    margin: margin,
    numbering: "1",
  )

  set par(
    justify: true,
    first-line-indent: (
      amount: if indent { 1em } else { 0em },
      all: indent,
    ),
    leading: 0.72em,
    spacing: if indent { 0.72em } else { 1.15em },
  )

  // Configure fallback fonts depending on the language (with latin-in-cjk isolation)
  let font-family = _report-font-family(lang)
  let math-font-family = _report-math-font-family(lang)
  let heading-font-family = _report-heading-font-family(lang, heading-font)

  set text(
    font: font-family,
    size: font-size,
    lang: lang,
    region: if lang == "ja" { "jp" } else { none },
    ..if lang == "ja" { (top-edge: 0.88em, bottom-edge: -0.12em) } else { (:) },
  )

  // --- Bibliography Configuration ---
  set bibliography(
    title: labels.citation,
    style: _resolve-cite-style(cite-style),
    full: bib-full,
  )

  // --- Typography Rules for Math ---
  show math.equation: set text(
    font: math-font-family,
    weight: "regular",
  )

  // Use horizontal style for inline fractions
  show math.equation.where(block: false): set math.frac(style: "horizontal")

  // Allow block equations to break across pages and unify vertical spacing
  show math.equation.where(block: true): set block(breakable: true, above: 1.2em, below: 1.2em)

  // --- Heading Configuration (with Appendix Support & jlreq Spacing Rhythm) ---
  let _format-report-heading(app, ..nums) = {
    let n = nums.pos()
    if app {
      if n.len() == 1 {
        if lang == "ja" { "付録" + numbering("A", n.at(0)) } else { "Appendix " + numbering("A", n.at(0)) }
      } else {
        numbering("A", n.at(0)) + "." + n.slice(1).map(str).join(".")
      }
    } else if type(heading-numbering) == function {
      (heading-numbering)(..n)
    } else {
      numbering(heading-numbering, ..n)
    }
  }

  let format-heading-at(loc, ..nums) = _format-report-heading(in-appendix.at(loc), ..nums)
  let target-heading-numbering = if heading-numbering != none {
    (..nums) => _format-report-heading(in-appendix.get(), ..nums)
  } else {
    none
  }

  set heading(numbering: target-heading-numbering)

  // LaTeX jsarticle-aligned heading scale derived from font-size (avoids em double-scaling in nested heading rules)
  let h1-size = font-size * 1.44
  let h2-size = font-size * 1.2
  let h3-size = font-size
  let h4-size = font-size
  let title-size = font-size * 1.728
  let subtitle-size = font-size * 1.05

  // Keep headings attached to the following paragraph (sticky: true) and bold math inside headings
  show heading: set text(font: heading-font-family)
  show heading: it => _render-heading(it, gap: 0.8em)
  show heading.where(level: 1): set text(size: h1-size, weight: "bold")
  show heading.where(level: 1): set block(above: 2.0em, below: 0.75em, sticky: true)
  show heading.where(level: 2): set text(size: h2-size, weight: "bold")
  show heading.where(level: 2): set block(above: 1.55em, below: 0.6em, sticky: true)
  show heading.where(level: 3): set text(size: h3-size, weight: "bold")
  show heading.where(level: 3): set block(above: 1.25em, below: 0.45em, sticky: true)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: h4-size, weight: "bold")
  show heading.where(level: 4): set block(above: 1.0em, below: 0.35em, sticky: true)

  // --- Equation & Figure Numbering Logic ---
  // Reset equation and figure/table counters at level-1 headings when section-linked numbering ("1.1") is enabled
  show heading.where(level: 1): it => {
    let app = in-appendix.get()
    if app or heading-numbering != none {
      if app or equation-numbering == "1.1" {
        counter(math.equation).update(0)
      }
      if app or figure-numbering == "1.1" {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
      }
    }
    it
  }

  let _eq-prefix(app, h) = {
    if app {
      let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
      numbering("A", ch) + "."
    } else if equation-numbering == "1.1" and h.len() > 0 and h.at(0) != 0 and heading-numbering != none {
      str(h.at(0)) + "."
    } else {
      ""
    }
  }

  // Format equation numbers (e.g., "(1)", "(1.1)", "(A.1)")
  let format-at = if equation-numbering in ("1", "1.1") {
    (loc, ..nums) => "(" + _eq-prefix(in-appendix.at(loc), counter(heading).at(loc)) + numbering("1", ..nums) + ")"
  } else {
    none
  }

  let target-numbering = if equation-numbering in ("1", "1.1") {
    (..nums) => "(" + _eq-prefix(in-appendix.get(), counter(heading).get()) + numbering("1", ..nums) + ")"
  } else {
    equation-numbering
  }

  set math.equation(
    numbering: target-numbering,
    supplement: labels.eq,
  )

  // --- Tables & Figures ---
  let _fig-prefix(app, h) = {
    if app {
      let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
      numbering("A", ch) + "."
    } else if figure-numbering == "1.1" and h.len() > 0 and h.at(0) != 0 and heading-numbering != none {
      str(h.at(0)) + "."
    } else {
      ""
    }
  }

  let format-fig-at = if figure-numbering in ("1", "1.1") {
    (loc, ..nums) => _fig-prefix(in-appendix.at(loc), counter(heading).at(loc)) + numbering("1", ..nums)
  } else {
    none
  }

  let target-fig-numbering = if figure-numbering in ("1", "1.1") {
    (..nums) => _fig-prefix(in-appendix.get(), counter(heading).get()) + numbering("1", ..nums)
  } else {
    figure-numbering
  }

  set figure(
    numbering: target-fig-numbering,
    supplement: labels.fig,
  )
  // Treat source code blocks in figures as standard figures (unified numbering & bottom caption)
  show figure.where(kind: raw): set figure(kind: image)
  show figure.where(kind: table): set figure(supplement: labels.tab)
  show figure.where(kind: table): set figure.caption(position: top)

  // Clean outline styling for reports (dot leaders, bold level-1 headings without dots)
  set outline.entry(fill: box(width: 1fr, repeat[#h(0.25em).#h(0.25em)]))
  show outline.entry: it => {
    let el = it.element
    if el.func() == heading and it.level == 1 {
      v(0.75em, weak: true)
      text(weight: "bold")[
        #show math.equation: math.bold
        #link(el.location(), it.indented(it.prefix(), it.inner()))
      ]
    } else {
      it
    }
  }

  // --- Document-Wide Academic Styling, Typography, Ref & Caption Setup ---
  // Applied before the report header so page-level containers (e.g., Page 1 footnotes) inherit all show rules.
  let has-report-header = (
    title != "" or subtitle != "" or affiliation != "" or student-id != "" or author != "" or date != none
  )
  show: _apply-academic-styling.with(
    lang: lang,
    ja-scale: ja-scale,
    table-style: table-style,
    table-breakable: table-breakable,
    float-figures: float-figures,
    footnote-style: footnote-style,
    strong-font: strong-font,
    color-links: color-links,
    line-numbers: line-numbers,
    bib-heading-size: h1-size,
    is-thesis: false,
    has-report-title: has-report-header,
  )
  show: setup-typography.with(
    default-numbering: target-numbering,
    format-at: format-at,
    default-fig-numbering: target-fig-numbering,
    format-fig-at: format-fig-at,
    default-heading-numbering: target-heading-numbering,
    format-heading-at: format-heading-at,
    in-appendix-state: in-appendix,
    is-thesis: false,
    lang: lang,
    supplement-lang: supplement-lang,
    punctuation: punctuation,
    caption-style: caption-style,
    cite-style: cite-style,
    color-links: color-links,
    heading-font-family: heading-font-family,
  )

  // --- Layout Component: Report Header & Optional Abstract ---
  let formatted-date = _format-date(date, lang)
  let clean-text = it => if lang == "ja" {
    _strip-ref-cjk-spaces(it, tight-cite: _is-sup-cite-style(cite-style))
  } else { it }
  let formatted-title = clean-text(title)
  let formatted-subtitle = clean-text(subtitle)
  let has-meta = (
    affiliation != "" or student-id != "" or author != "" or (formatted-date != none and formatted-date != "")
  )
  if title != "" or subtitle != "" or has-meta {
    block(width: 100%, above: 0pt, below: 1.6em, {
      set par(first-line-indent: 0pt)
      set par.line(numbering: none)
      if title != "" [
        #align(center)[
          #text(title-size, weight: "bold", font: heading-font-family)[#formatted-title]
          #if subtitle != "" [
            #v(0.45em)
            #text(subtitle-size, weight: "regular", fill: luma(65))[--- #formatted-subtitle ---]
          ]
          #v(0.9em)
        ]
      ]
      if has-meta [
        #align(center)[
          #let meta-parts = ()
          #if affiliation != "" { meta-parts.push([#affiliation]) }
          #if student-id != "" { meta-parts.push([#student-id]) }
          #if author != "" { meta-parts.push([#author]) }
          #if meta-parts.len() > 0 [ #meta-parts.intersperse(h(1.6em)).join() ]
          #if meta-parts.len() > 0 and (formatted-date != none and formatted-date != "") [ \ ]
          #if formatted-date != none and formatted-date != "" [#formatted-date]
        ]
      ]
    })
  }

  if abstract != none and abstract != [] {
    align(center, block(
      width: 92%,
      above: 0pt,
      below: 1.8em,
      inset: (x: 1em, y: 0.75em),
      stroke: (y: 0.5pt + luma(180)),
      align(left)[
        #set text(size: 9.5pt)
        #set par(first-line-indent: 1em, leading: 0.68em, spacing: 0.68em)
        #set par.line(numbering: none)
        #noindent#text(font: heading-font-family, weight: "bold")[#labels.abstract] #h(0.8em)
        #suppress-eq-indent(clean-text(abstract))
      ],
    ))
  }

  // --- Main Content ---
  if indent {
    suppress-eq-indent(body)
  } else {
    body
  }
}

// Starter 互換エイリアス
#let project = report

// Starter 互換: スタンドアロンのヘッダー関数
#let report-header(
  title: "",
  author: "",
  student-id: "",
  date: none,
  lang: "ja",
  heading-font: "gothic",
) = {
  let heading-font-family = _report-heading-font-family(lang, heading-font)
  let formatted-date = _format-date(date, lang)
  let formatted-title = if lang == "ja" { _strip-ref-cjk-spaces(title) } else { title }
  if title != "" [
    #align(center)[#text(17pt, weight: "bold", font: heading-font-family)[#formatted-title] #v(1em)]
  ]
  if student-id != "" or author != "" or (formatted-date != none and formatted-date != "") [
    #align(center)[
      #if student-id != "" [ #student-id ]
      #if student-id != "" and author != "" [ #h(2em) ]
      #if author != "" [ #author ]
      #if (student-id != "" or author != "") and (formatted-date != none and formatted-date != "") [ \ ]
      #if formatted-date != none and formatted-date != "" [#formatted-date]
    ]
  ]
  if title != "" or author != "" or student-id != "" or (formatted-date != none and formatted-date != "") {
    v(2em)
  }
}
