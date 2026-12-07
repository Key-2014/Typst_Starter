// thesis.typ
// Dedicated Academic Thesis Template (Bachelor / Master / Ph.D.)
// Fully compatible with Typst 0.15.1 (pure context & here based)

#import "common.typ": *
#import "fonts.typ": *
#import "utils.typ": *

// --- Internal States ---
#let in-appendix = state("thesis-in-appendix", false)
#let show-running-header = state("thesis-show-running-header", false)
#let _thesis-chapter-start = state("__starter_thesis_chapter_start", "any")

#let _is-blank-page(p) = {
  let befores = query(<__starter_blank_before>)
  let afters = query(<__starter_blank_after>)
  let n = calc.min(befores.len(), afters.len())
  range(n).any(i => {
    let bp = befores.at(i).location().page()
    let ap = afters.at(i).location().page()
    bp < p and p < ap
  })
}

// --- Switch to Appendix Mode ---
// Call this function before appendix chapters to switch numbering to Appendix A, A.1, Eq. (A.1), Fig. A.1, etc.
#let start-appendix() = {
  in-appendix.update(true)
  counter(heading).update(0)
  counter(math.equation).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
}

// --- Main Thesis Setup Rule ---
#let thesis(
  title: "",
  author: "",
  lang: "ja",
  supplement-lang: "ja",
  heading-font: "gothic",
  punctuation: auto,
  table-style: "booktabs",
  cite-style: "ieee",
  footnote-style: auto,
  paper: "a4",
  // Binding mode: "digital" (electronic submission), "oneside" (single-sided print), or "twoside" (double-sided print)
  binding: "digital",
  // Chapter start page parity: auto ("odd" when binding == "twoside", else "any"), "any", "odd", or "even"
  chapter-start: auto,
  // Explicit margin override (set to auto to automatically resolve margins from binding mode)
  margin: auto,
  body,
) = {
  let labels = supplement-labels.at(supplement-lang, default: supplement-labels.ja)
  let resolved-chapter-start = if chapter-start == auto {
    if binding == "twoside" { "odd" } else { "any" }
  } else if chapter-start in ("any", "odd", "even") {
    chapter-start
  } else {
    panic("Invalid chapter-start: " + repr(chapter-start) + ". Expected auto, \"any\", \"odd\", or \"even\".")
  }
  _thesis-chapter-start.update(resolved-chapter-start)

  // Resolve page margins based on the binding mode
  let resolved-margin = if margin != auto {
    margin
  } else if binding == "digital" {
    // Digital mode: Symmetric 25mm margins optimized for screen reading (160mm text width)
    (top: 30mm, bottom: 25mm, left: 25mm, right: 25mm)
  } else if binding == "oneside" {
    // One-sided print mode: Extra gutter (+5mm) on the left side for binding
    (top: 30mm, bottom: 25mm, left: 30mm, right: 25mm)
  } else if binding == "twoside" {
    // Two-sided print mode: Inner binding gutter (inside: 30mm, outside: 25mm)
    (top: 30mm, bottom: 25mm, inside: 30mm, outside: 25mm)
  } else {
    // Fallback: Default symmetric margins
    (top: 30mm, bottom: 25mm, left: 25mm, right: 25mm)
  }

  // --- Page & Document Settings ---
  set document(.._build-doc-meta(title: title, author: author))
  set page(
    paper: paper,
    margin: resolved-margin,
    numbering: "1",
    header: context {
      if _is-blank-page(here().page()) or not show-running-header.get() {
        return none
      }
      let current-physical-page = here().page()
      let current-page = counter(page).display()
      // Query heading of the current section
      let h1-list = query(heading.where(level: 1))
      let active-h1 = none
      for h in h1-list {
        if h.location().page() <= current-physical-page {
          active-h1 = h
        }
      }

      let header-title = if active-h1 != none {
        let h-num = counter(heading).at(active-h1.location())
        let app = in-appendix.at(active-h1.location())
        let prefix = if active-h1.numbering == none {
          ""
        } else if app {
          if lang == "ja" {
            "付録" + numbering("A", h-num.at(0))
          } else {
            "Appendix " + numbering("A", h-num.at(0))
          }
        } else if h-num.len() > 0 and h-num.at(0) > 0 {
          if lang == "ja" {
            "第" + str(h-num.at(0)) + "章"
          } else {
            "Chapter " + str(h-num.at(0))
          }
        } else {
          ""
        }
        if prefix != "" [#prefix#h(0.8em)#active-h1.body] else [#active-h1.body]
      } else {
        title
      }

      set text(size: 9pt, fill: luma(90))

      // Alternate running header positions on even/odd pages for two-sided printing
      if binding == "twoside" and calc.even(current-physical-page) {
        // Even page (verso / left): Page number on the left, chapter title on the right
        grid(
          columns: (auto, 1fr),
          align(left)[#current-page], align(right)[#header-title],
        )
      } else {
        // Odd page (recto / right) or single-sided / digital: Chapter title on the left, page number on the right
        grid(
          columns: (1fr, auto),
          align(left)[#header-title], align(right)[#current-page],
        )
      }

      v(0.3em)
      line(length: 100%, stroke: 0.5pt + luma(180))
    },
    footer: context {
      if _is-blank-page(here().page()) {
        return none
      }
      // Show page number only when running header is disabled (e.g., front matter)
      if not show-running-header.get() {
        align(center)[#counter(page).display()]
      }
    },
  )

  // --- Paragraph & Typography Settings ---
  set par(
    justify: true,
    first-line-indent: (amount: 1em, all: true),
    leading: 0.85em,
    spacing: 0.85em,
  )

  let font-family = _report-font-family(lang)
  let math-font-family = _report-math-font-family(lang)
  let heading-font-family = _report-heading-font-family(lang, heading-font)

  set text(
    font: font-family,
    size: 11pt,
    lang: lang,
    region: if lang == "ja" { "jp" } else { none },
  )

  // --- Bibliography Settings ---
  set bibliography(
    title: labels.citation,
    style: _resolve-cite-style(cite-style),
  )
  show bibliography: set text(lang: "en", region: none)

  // --- Math Styling ---
  show math.equation: set text(font: math-font-family, weight: "regular")
  show math.equation.where(block: false): set math.frac(style: "horizontal")
  show math.equation.where(block: true): set block(breakable: true, above: 1.2em, below: 1.2em)

  // --- Chapter-Linked Equation Numbering: (1.1) or (A.1) ---
  let format-eq-at(loc, ..nums) = {
    let app = in-appendix.at(loc)
    let h = counter(heading).at(loc)
    let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
    let ch-str = if app { numbering("A", ch) } else { str(ch) }
    "(" + ch-str + "." + numbering("1", ..nums) + ")"
  }

  let target-eq-numbering = (..nums) => {
    let app = in-appendix.get()
    let h = counter(heading).get()
    let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
    let ch-str = if app { numbering("A", ch) } else { str(ch) }
    "(" + ch-str + "." + numbering("1", ..nums) + ")"
  }

  set math.equation(
    numbering: target-eq-numbering,
    supplement: labels.eq,
  )

  // --- Chapter-Linked Figure & Table Numbering: Fig. 1.1, Table 1.1 ---
  let format-fig-at(loc, ..nums) = {
    let app = in-appendix.at(loc)
    let h = counter(heading).at(loc)
    let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
    let ch-str = if app { numbering("A", ch) } else { str(ch) }
    ch-str + "." + numbering("1", ..nums)
  }

  let target-fig-numbering = (..nums) => {
    let app = in-appendix.get()
    let h = counter(heading).get()
    let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
    let ch-str = if app { numbering("A", ch) } else { str(ch) }
    ch-str + "." + numbering("1", ..nums)
  }

  set figure(
    numbering: target-fig-numbering,
    supplement: labels.fig,
  )
  // Treat source code blocks in figures as standard figures (Physics convention: unified Fig. numbering & LOF entry)
  show figure.where(kind: raw): set figure(kind: image)
  show figure.where(kind: table): set figure(supplement: labels.tab)
  show figure.where(kind: table): set figure.caption(position: top)

  // --- Heading Numbering & Chapter Break ---
  let _format-heading-nums(app, ..nums) = {
    let n = nums.pos()
    if app {
      if n.len() == 1 {
        if lang == "ja" {
          "付録" + numbering("A", n.at(0))
        } else {
          "Appendix " + numbering("A", n.at(0))
        }
      } else {
        numbering("A", n.at(0)) + "." + n.slice(1).map(str).join(".")
      }
    } else {
      if n.len() == 1 {
        if lang == "ja" {
          "第" + str(n.at(0)) + "章"
        } else {
          "Chapter " + str(n.at(0))
        }
      } else {
        n.map(str).join(".")
      }
    }
  }

  let format-heading-at(loc, ..nums) = _format-heading-nums(in-appendix.at(loc), ..nums)
  let target-heading-numbering = (..nums) => _format-heading-nums(in-appendix.get(), ..nums)

  set heading(numbering: target-heading-numbering)

  show heading.where(level: 1): set heading(supplement: none)

  show heading: set text(font: heading-font-family)
  show <__tpl_thesis_front_title>: set text(font: heading-font-family)
  show heading: set block(sticky: true)
  show heading: it => _render-heading(it, gap: 0.8em)
  show heading.where(level: 1): set text(size: 18pt, weight: "bold")
  show heading.where(level: 1): set block(below: 1.5em, sticky: true)
  show heading.where(level: 2): set text(size: 14pt, weight: "bold")
  show heading.where(level: 2): set block(above: 1.6em, below: 0.9em, sticky: true)
  show heading.where(level: 3): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set block(above: 1.3em, below: 0.7em, sticky: true)

  // Reset equation and figure counters at each level-1 heading (Chapter)
  show heading.where(level: 1): it => {
    counter(math.equation).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)

    if resolved-chapter-start in ("odd", "even") [
      #metadata(none) <__starter_blank_before>
      #pagebreak(weak: true, to: resolved-chapter-start)
      #metadata(none) <__starter_blank_after>
    ] else {
      pagebreak(weak: true)
    }
    v(2em)
    it
  }

  show: _apply-academic-styling.with(
    lang: lang,
    table-style: table-style,
    footnote-style: footnote-style,
    raw-fonts: _raw-font-family(lang),
  )
  show: setup-typography.with(
    default-numbering: target-eq-numbering,
    format-at: format-eq-at,
    default-fig-numbering: target-fig-numbering,
    format-fig-at: format-fig-at,
    default-heading-numbering: target-heading-numbering,
    format-heading-at: format-heading-at,
    in-appendix-state: in-appendix,
    is-thesis: true,
    lang: lang,
    supplement-lang: supplement-lang,
    punctuation: punctuation,
  )

  suppress-eq-indent(body)
}

// --- Layout Component: Thesis Cover Page ---
#let thesis-cover(
  academic-year: "",
  thesis-type: auto,
  title: "",
  subtitle: "",
  affiliation: "",
  student-id: "",
  author: "",
  supervisor: "",
  date: "",
  lang: "ja",
) = {
  let resolved-thesis-type = if thesis-type == auto {
    if lang == "ja" { "卒業論文" } else { "Bachelor's Thesis" }
  } else {
    thesis-type
  }

  set page(
    margin: (top: 35mm, bottom: 35mm, left: 30mm, right: 30mm),
    header: none,
    footer: none,
  )

  set par(first-line-indent: 0pt, leading: 1em)

  align(center)[
    #if academic-year != "" or resolved-thesis-type != "" [
      #text(14pt, weight: "regular")[
        #if academic-year != "" [#academic-year #if lang == "ja" [年度] else [Academic Year]]
        #h(0.8em)
        #resolved-thesis-type
      ]
    ]

    #v(1fr)

    #let formatted-title = if lang == "ja" { _strip-ref-cjk-spaces(title) } else { title }
    #block(width: 90%)[
      #set par(leading: 0.7em)
      #text(20pt, weight: "bold")[#formatted-title]
      #if subtitle != "" [
        #v(0.8em)
        #text(14pt, weight: "regular")[--- #subtitle ---]
      ]
    ]

    #v(1.8fr)

    #if affiliation != "" [
      #text(13pt)[#affiliation]
      #v(2.5em)
    ]

    #text(13pt)[
      #grid(
        columns: (auto, auto),
        column-gutter: 1.5em,
        row-gutter: 1.2em,
        align: (right + horizon, left + horizon),
        ..if student-id != "" {
          (
            if lang == "ja" [学生番号] else [Student ID],
            [#student-id],
          )
        } else { () },
        if lang == "ja" [氏#h(1em)名] else [Author],
        [#author],
        ..if supervisor != "" {
          (
            if lang == "ja" [指導教員] else [Supervisor],
            [#supervisor],
          )
        } else { () },
      )
    ]

    #v(3em)

    #let formatted-date = _format-date(date, lang)
    #if formatted-date != "" and formatted-date != none [
      #text(12pt)[#formatted-date]
    ]
  ]
  pagebreak()
  counter(page).update(1)
}

// --- Layout Component: Abstract ---
#let thesis-abstract(
  lang: "ja",
  body,
) = {
  let labels = supplement-labels.at(lang, default: supplement-labels.ja)
  set page(numbering: "i")

  align(center)[
    #text(16pt, weight: "bold")[#labels.abstract] <__tpl_thesis_front_title>
    #v(1.5em)
  ]

  block(width: 92%, align(left)[
    #set par(first-line-indent: (amount: 1em, all: true))
    #suppress-eq-indent(if lang == "ja" { _strip-ref-cjk-spaces(body) } else { body })
  ])
  pagebreak()
}

// --- Layout Component: Table of Contents & Start of Body ---
#let thesis-toc(
  lang: "ja",
  depth: 3,
  include-figures: false,
  include-tables: false,
) = {
  let labels = supplement-labels.at(lang, default: supplement-labels.ja)

  // Front matter uses Roman numerals
  set page(numbering: "i")
  set par(first-line-indent: 0pt)

  // ドットリーダーの間隔設定
  set outline.entry(fill: box(width: 1fr, repeat[#h(0.25em).#h(0.25em)]))
  show outline.entry.where(level: 1): set outline.entry(fill: none)

  // it.indented の自動ギャップ(約0.5em)によるズレを防ぐため，
  // 厳密な幅指定で配置するヘルパー関数
  let toc-entry(indent-len, num-width, num-content, inner-content) = {
    block(width: 100%, inset: (left: indent-len))[
      #if num-content != none {
        box(width: num-width)[#num-content]
      }#inner-content
    ]
  }

  show outline.entry: it => {
    let el = it.element
    let loc = el.location()

    if el.func() == heading {
      let num = counter(heading).at(loc)
      let app = in-appendix.at(loc)
      let has-num = el.numbering != none and num.len() > 0

      // 基準幅の設定（単位を正確に一致させるため明示的なemリテラルで定義）
      let ch-w = if lang == "ja" { 4.5em } else { 6.6em }
      let sec-indent = 1.8em
      let sec-w = if lang == "ja" { 2.7em } else { 4.8em }
      let subsec-indent = if lang == "ja" { 4.5em } else { 6.6em }
      let subsec-w = 3.2em

      if it.level == 1 {
        v(1.4em, weak: true)
        text(weight: "bold")[
          #show math.equation: math.bold
          #link(loc)[
            #let label-str = if not has-num {
              none
            } else if app {
              if lang == "ja" {
                "付録" + numbering("A", num.at(0))
              } else {
                "Appendix " + numbering("A", num.at(0))
              }
            } else if lang == "ja" {
              "第" + str(num.at(0)) + "章"
            } else {
              "Chapter " + str(num.at(0))
            }
            #toc-entry(0pt, ch-w, label-str, it.inner())
          ]
        ]
      } else if it.level == 2 {
        v(0.55em, weak: true)
        link(loc)[
          #let label-str = if has-num and num.len() >= 2 {
            let ch-str = if app { numbering("A", num.at(0)) } else { str(num.at(0)) }
            ch-str + "." + str(num.at(1))
          } else {
            none
          }
          #toc-entry(sec-indent, sec-w, label-str, it.inner())
        ]
      } else if it.level == 3 {
        v(0.45em, weak: true)
        link(loc)[
          #let label-str = if has-num and num.len() >= 3 {
            let ch-str = if app { numbering("A", num.at(0)) } else { str(num.at(0)) }
            ch-str + "." + str(num.at(1)) + "." + str(num.at(2))
          } else {
            none
          }
          #toc-entry(subsec-indent, subsec-w, label-str, it.inner())
        ]
      } else {
        it
      }
    } else if el.func() == figure {
      v(0.55em, weak: true)
      link(loc)[
        #let app = in-appendix.at(loc)
        #let h = counter(heading).at(loc)
        #let ch = if h.len() > 0 and h.at(0) > 0 { h.at(0) } else { 1 }
        #let ch-str = if app { numbering("A", ch) } else { str(ch) }
        #let fig-num = counter(figure.where(kind: el.kind)).at(loc).at(0)
        #let supp = if el.supplement != auto { el.supplement } else if el.kind == table { labels.tab } else { labels.fig }
        #let fig-num-str = ch-str + "." + str(fig-num)
        #let label-str = if supp in ([図], [表], "図", "表") [#supp#fig-num-str] else [#supp #fig-num-str]
        #toc-entry(0pt, 4.5em, label-str, it.inner())
      ]
    } else {
      it
    }
  }

  align(center)[#text(16pt, weight: "bold")[#labels.toc] <__tpl_thesis_front_title>]
  v(1.5em)
  outline(
    title: none,
    depth: depth,
    indent: 0pt,
  )

  if include-figures {
    pagebreak()
    align(center)[#text(16pt, weight: "bold")[#labels.lof] <__tpl_thesis_front_title>]
    v(1.5em)
    outline(
      title: none,
      target: figure.where(kind: image),
      indent: 0pt,
    )
  }

  if include-tables {
    pagebreak()
    align(center)[#text(16pt, weight: "bold")[#labels.lot] <__tpl_thesis_front_title>]
    v(1.5em)
    outline(
      title: none,
      target: figure.where(kind: table),
      indent: 0pt,
    )
  }

  context {
    let cs = _thesis-chapter-start.get()
    if cs in ("odd", "even") [
      #metadata(none) <__starter_blank_before>
      #pagebreak(to: cs)
      #metadata(none) <__starter_blank_after>
    ] else {
      pagebreak()
    }
  }
  // Switch to body pages: Arabic numerals and running headers enabled
  show-running-header.update(true)
  counter(page).update(1)
}

// --- Layout Component: Acknowledgments ---
// Renders an unnumbered chapter-level Acknowledgments section that appears in the TOC and running header.
#let thesis-acknowledgments(
  lang: "ja",
  title: auto,
  outlined: true,
  body,
) = {
  let labels = supplement-labels.at(lang, default: supplement-labels.ja)
  let resolved-title = if title == auto { labels.acknowledgments } else { title }

  heading(level: 1, numbering: none, outlined: outlined)[#resolved-title]
  suppress-eq-indent(if lang == "ja" { _strip-ref-cjk-spaces(body) } else { body })
}

// British English spelling alias
#let thesis-acknowledgements = thesis-acknowledgments
