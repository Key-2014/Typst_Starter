// report.typ
// Standard document and report template

#import "common.typ": *
#import "fonts.typ": *
#import "utils.typ": *

// --- Main Template Setup (General Purpose & Reports) ---
// Configures global document rules such as margins, fonts, paragraphs, and heading spacing.
#let report(
  lang: "ja",
  supplement-lang: "ja",
  heading-font: "gothic",
  punctuation: auto,
  table-style: "booktabs",
  cite-style: "ieee",
  footnote-style: auto,
  heading-numbering: none,
  equation-numbering: none,
  figure-numbering: "1",
  indent: false,
  title: "",
  author: "",
  student-id: "",
  date: none,
  body,
) = {
  // Select labels dynamically based on the language
  let labels = supplement-labels.at(supplement-lang, default: supplement-labels.ja)

  // --- Page & Document Properties ---
  set document(.._build-doc-meta(title: title, author: author, date: date))
  set page(
    paper: "a4",
    margin: (x: 25mm, y: 30mm),
    numbering: "1",
  )

  set par(
    justify: true,
    first-line-indent: (
      amount: if indent { 1em } else { 0em },
      all: indent,
    ),
    leading: 0.8em,
    spacing: if indent { 0.8em } else { 1.2em },
  )

  // Configure fallback fonts depending on the language
  let font-family = _report-font-family(lang)
  let math-font-family = _report-math-font-family(lang)
  let heading-font-family = _report-heading-font-family(lang, heading-font)

  set text(
    font: font-family,
    size: 11pt,
    lang: lang,
    region: if lang == "ja" { "jp" } else { none },
  )

  // --- Bibliography Configuration ---
  set bibliography(
    title: labels.citation,
    style: _resolve-cite-style(cite-style),
  )
  show bibliography: set text(lang: "en", region: none)

  // --- Typography Rules for Math ---
  show math.equation: set text(
    font: math-font-family,
    weight: "regular",
  )

  // Use horizontal style for inline fractions
  show math.equation.where(block: false): set math.frac(style: "horizontal")

  // Allow block equations to break across pages and unify vertical spacing
  show math.equation.where(block: true): set block(breakable: true, above: 1.2em, below: 1.2em)

  // --- Heading Configuration ---
  set heading(
    numbering: heading-numbering,
  )

  // Keep headings attached to the following paragraph (sticky: true) and apply spacing & bold math
  show heading: set text(font: heading-font-family)
  show heading: set block(above: 1.5em, below: 0.9em, sticky: true)
  show heading: it => _render-heading(it, gap: 0.8em)

  // --- Equation & Figure Numbering Logic ---
  // Reset equation and figure/table counters at level-1 headings when section-linked numbering ("1.1") is enabled
  show heading.where(level: 1): it => {
    if heading-numbering != none {
      if equation-numbering == "1.1" {
        counter(math.equation).update(0)
      }
      if figure-numbering == "1.1" {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
      }
    }
    it
  }

  // Format equation numbers (e.g., "(1)" or "(1.1)")
  let format-at = if equation-numbering == "1" {
    (loc, ..nums) => "(" + numbering("1", ..nums) + ")"
  } else if equation-numbering == "1.1" {
    (loc, ..nums) => {
      let h = counter(heading).at(loc)
      let prefix = if h.len() > 0 and h.at(0) != 0 and heading-numbering != none {
        str(h.at(0)) + "."
      } else {
        ""
      }
      "(" + prefix + numbering("1", ..nums) + ")"
    }
  } else {
    none
  }

  let target-numbering = if equation-numbering == "1" {
    "(1)"
  } else if equation-numbering == "1.1" {
    (..nums) => {
      let h = counter(heading).get()
      let prefix = if h.len() > 0 and h.at(0) != 0 and heading-numbering != none {
        str(h.at(0)) + "."
      } else {
        ""
      }
      "(" + prefix + numbering("1", ..nums) + ")"
    }
  } else {
    equation-numbering
  }

  set math.equation(
    numbering: target-numbering,
    supplement: labels.eq,
  )

  // --- Tables & Figures ---
  // Format figure & table numbers (e.g., "1", "2" or "1.1", "2.1")
  let format-fig-at = if figure-numbering == "1" {
    (loc, ..nums) => numbering("1", ..nums)
  } else if figure-numbering == "1.1" {
    (loc, ..nums) => {
      let h = counter(heading).at(loc)
      let prefix = if h.len() > 0 and h.at(0) != 0 and heading-numbering != none {
        str(h.at(0)) + "."
      } else {
        ""
      }
      prefix + numbering("1", ..nums)
    }
  } else {
    none
  }

  let target-fig-numbering = if figure-numbering == "1" {
    "1"
  } else if figure-numbering == "1.1" {
    (..nums) => {
      let h = counter(heading).get()
      let prefix = if h.len() > 0 and h.at(0) != 0 and heading-numbering != none {
        str(h.at(0)) + "."
      } else {
        ""
      }
      prefix + numbering("1", ..nums)
    }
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

  // --- Document-Wide Academic Styling, Typography, Ref, & Caption Setup ---
  // Applied before the report header so page-level containers (e.g., Page 1 footnotes) inherit all show rules.
  show: _apply-academic-styling.with(
    lang: lang,
    table-style: table-style,
    footnote-style: footnote-style,
    raw-fonts: _raw-font-family(lang),
  )
  show: setup-typography.with(
    default-numbering: target-numbering,
    format-at: format-at,
    default-fig-numbering: target-fig-numbering,
    format-fig-at: format-fig-at,
    lang: lang,
    supplement-lang: supplement-lang,
    punctuation: punctuation,
  )

  // --- Layout Component: Report Header ---
  let formatted-date = _format-date(date, lang)
  let formatted-title = if lang == "ja" { _strip-ref-cjk-spaces(title) } else { title }
  if title != "" or author != "" or student-id != "" or (formatted-date != none and formatted-date != "") {
    if title != "" [
      #align(center)[
        #text(17pt, weight: "bold", font: heading-font-family)[#formatted-title]
        #v(1em)
      ]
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
    v(2em)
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
