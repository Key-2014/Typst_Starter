// thesis.typ
// Dedicated Academic Thesis Template (Bachelor / Master / Ph.D.)
// Fully compatible with Typst 0.15.1 (pure context & here based)

#import "common.typ": *
#import "fonts.typ": *
#import "utils.typ": *

// --- Internal States (in-appendix and start-appendix live in utils.typ) ---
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

#let _resolve-chapter-style(style) = {
  if style in ("block", "inline") {
    style
  } else {
    panic("Invalid chapter-style: " + repr(style) + ". Expected \"block\" or \"inline\".")
  }
}

// --- Main Thesis Setup Rule ---
#let thesis(
  title: "",
  author: "",
  lang: "ja",
  supplement-lang: "ja",
  font-size: 10.5pt,
  ja-scale: 0.94,
  heading-font: "gothic",
  strong-font: "gothic",
  chapter-style: "block",
  caption-style: "mincho",
  punctuation: auto,
  table-style: "booktabs",
  table-breakable: false,
  float-figures: none,
  cite-style: "physics",
  bib-full: false,
  footnote-style: auto,
  color-links: auto,
  line-numbers: false,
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
  let resolved-chapter-style = _resolve-chapter-style(chapter-style)
  let resolved-color-links = if color-links == auto { binding == "digital" } else { color-links }
  let resolved-chapter-start = if chapter-start == auto {
    if binding == "twoside" { "odd" } else { "any" }
  } else if chapter-start in ("any", "odd", "even") {
    chapter-start
  } else {
    panic("Invalid chapter-start: " + repr(chapter-start) + ". Expected auto, \"any\", \"odd\", or \"even\".")
  }

  in-appendix.update(false)
  _thesis-lang.update(lang)
  _thesis-chapter-start.update(resolved-chapter-start)

  // Resolve page margins based on the binding mode (top <= bottom book center of gravity; physics horizontal/gutter widths preserved)
  let resolved-margin = if margin != auto {
    margin
  } else if binding == "digital" {
    // Digital mode: Symmetric 25mm horizontal margins optimized for screen reading (160mm text width)
    (top: 26mm, bottom: 30mm, left: 25mm, right: 25mm)
  } else if binding == "oneside" {
    // One-sided print mode: Extra gutter (+5mm) on the left side for binding
    (top: 26mm, bottom: 30mm, left: 30mm, right: 25mm)
  } else if binding == "twoside" {
    // Two-sided print mode: Inner binding gutter (inside: 30mm, outside: 25mm)
    (top: 26mm, bottom: 30mm, inside: 30mm, outside: 25mm)
  } else {
    // Fallback: Default symmetric margins
    (top: 26mm, bottom: 30mm, left: 25mm, right: 25mm)
  }

  let font-family = _report-font-family(lang)
  let math-font-family = _report-math-font-family(lang)
  let heading-font-family = _report-heading-font-family(lang, heading-font)

  // --- Page & Document Settings ---
  set document(.._build-doc-meta(title: title, author: author))
  set text(
    font: font-family,
    size: font-size,
    lang: lang,
    region: if lang == "ja" { "jp" } else { none },
    ..if lang == "ja" { (top-edge: 0.88em, bottom-edge: -0.12em) } else { (:) },
  )

  set page(
    paper: paper,
    margin: resolved-margin,
    numbering: "1",
    header: context {
      let current-physical-page = here().page()
      if _is-blank-page(current-physical-page) or not show-running-header.get() {
        return none
      }
      // Chapter-opening pages use LaTeX `plain` style (no running header; centered footer number)
      let h1-list = query(heading.where(level: 1))
      if h1-list.any(h => h.location().page() == current-physical-page) {
        return none
      }

      let current-page = counter(page).display()
      let active-h1 = none
      for h in h1-list {
        if h.location().page() <= current-physical-page {
          active-h1 = h
        }
      }

      let format-h1-header(hd) = {
        let h-num = counter(heading).at(hd.location())
        let app = in-appendix.at(hd.location())
        let prefix = if hd.numbering == none {
          ""
        } else if app {
          if lang == "ja" { "付録" + numbering("A", h-num.at(0)) } else { "Appendix " + numbering("A", h-num.at(0)) }
        } else if h-num.len() > 0 and h-num.at(0) > 0 {
          if lang == "ja" { "第" + str(h-num.at(0)) + "章" } else { "Chapter " + str(h-num.at(0)) }
        } else {
          ""
        }
        if prefix != "" [#prefix#h(0.8em)#hd.body] else [#hd.body]
      }

      let header-title = if active-h1 != none {
        format-h1-header(active-h1)
      } else {
        title
      }

      set text(font: font-family, size: 9pt, fill: luma(90))

      // Twoside running headers: Verso (even) = Chapter title; Recto (odd) = Active Section (level 2) title or Chapter fallback
      if binding == "twoside" and calc.even(current-physical-page) {
        grid(
          columns: (auto, 1fr),
          align(left)[#current-page], align(right)[#header-title],
        )
      } else if binding == "twoside" and calc.odd(current-physical-page) {
        let sec-title = header-title
        if active-h1 != none {
          let h1-loc = active-h1.location()
          let active-h2 = none
          for h2 in query(heading.where(level: 2)) {
            let p2 = h2.location().page()
            if p2 > h1-loc.page() and p2 <= current-physical-page {
              active-h2 = h2
            } else if p2 == h1-loc.page() and h2.location().position().y >= h1-loc.position().y {
              active-h2 = h2
            }
          }
          if active-h2 != none and active-h2.numbering != none {
            let h2-num = counter(heading).at(active-h2.location())
            let app = in-appendix.at(active-h2.location())
            if h2-num.len() >= 2 {
              let ch-str = if app { numbering("A", h2-num.at(0)) } else { str(h2-num.at(0)) }
              sec-title = [#ch-str.#h2-num.at(1)#h(0.8em)#active-h2.body]
            } else {
              sec-title = [#active-h2.body]
            }
          } else if active-h2 != none {
            sec-title = [#active-h2.body]
          }
        }
        grid(
          columns: (1fr, auto),
          align(left)[#sec-title], align(right)[#current-page],
        )
      } else {
        grid(
          columns: (1fr, auto),
          align(left)[#header-title], align(right)[#current-page],
        )
      }

      v(0.3em)
      line(length: 100%, stroke: 0.5pt + luma(180))
    },
    footer: context {
      let current-physical-page = here().page()
      if _is-blank-page(current-physical-page) {
        return none
      }
      let is-chapter-page = query(heading.where(level: 1)).any(h => h.location().page() == current-physical-page)
      // Show centered page number on front matter and on `plain` chapter-opening pages
      if not show-running-header.get() or is-chapter-page {
        set text(font: font-family)
        align(center)[#counter(page).display()]
      }
    },
  )

  // --- Paragraph & Typography Settings ---
  set par(
    justify: true,
    first-line-indent: (amount: 1em, all: true),
    leading: 0.75em,
    spacing: 0.75em,
  )

  // --- Bibliography Settings ---
  set bibliography(
    title: labels.citation,
    style: _resolve-cite-style(cite-style),
    full: bib-full,
  )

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
        if lang == "ja" { "付録" + numbering("A", n.at(0)) } else { "Appendix " + numbering("A", n.at(0)) }
      } else {
        numbering("A", n.at(0)) + "." + n.slice(1).map(str).join(".")
      }
    } else {
      if n.len() == 1 {
        if lang == "ja" { "第" + str(n.at(0)) + "章" } else { "Chapter " + str(n.at(0)) }
      } else {
        n.map(str).join(".")
      }
    }
  }

  let format-heading-at(loc, ..nums) = _format-heading-nums(in-appendix.at(loc), ..nums)
  let target-heading-numbering = (..nums) => _format-heading-nums(in-appendix.get(), ..nums)

  set heading(numbering: target-heading-numbering)

  show heading.where(level: 1): set heading(supplement: none)

  // LaTeX jlreq/jsbook-aligned heading scale derived from font-size (avoids em double-scaling in nested heading rules)
  let h1-block-prefix-size = font-size * 1.44
  let h1-block-size = font-size * 2.074
  let h1-inline-size = font-size * 1.728
  let h2-size = font-size * 1.44
  let h3-size = font-size * 1.2
  let h4-size = font-size

  show heading: set text(font: heading-font-family)
  show <__starter_thesis_front_title>: set text(font: heading-font-family)
  show heading: set block(sticky: true)
  show heading: it => {
    if it.level == 1 and resolved-chapter-style == "block" {
      let num = counter(heading).at(it.location())
      let app = in-appendix.at(it.location())
      let has-num = it.numbering != none and num.len() > 0
      let prefix = if not has-num {
        ""
      } else if app {
        if lang == "ja" { "付録" + numbering("A", num.at(0)) } else { "Appendix " + numbering("A", num.at(0)) }
      } else {
        if lang == "ja" { "第" + str(num.at(0)) + "章" } else { "Chapter " + str(num.at(0)) }
      }
      block(width: 100%, above: 0pt, below: 2.0em, sticky: true, {
        set par(first-line-indent: 0pt, justify: false)
        set par.line(numbering: none)
        show math.equation: math.bold
        if prefix != "" {
          text(size: h1-block-prefix-size, weight: "bold", fill: luma(60))[#prefix]
          v(0.55em)
        }
        text(size: h1-block-size, weight: "bold")[#it.body]
      })
    } else {
      _render-heading(it, gap: if it.level == 1 { 0.9em } else { 0.8em })
    }
  }
  show heading.where(level: 1): set text(size: h1-inline-size, weight: "bold")
  show heading.where(level: 1): set block(below: 1.7em, sticky: true)
  show heading.where(level: 2): set text(size: h2-size, weight: "bold")
  show heading.where(level: 2): set block(above: 1.7em, below: 0.65em, sticky: true)
  show heading.where(level: 3): set text(size: h3-size, weight: "bold")
  show heading.where(level: 3): set block(above: 1.3em, below: 0.45em, sticky: true)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: h4-size, weight: "bold")
  show heading.where(level: 4): set block(above: 1.0em, below: 0.35em, sticky: true)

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
    v(if resolved-chapter-style == "block" { 2.0em } else { 1.6em })
    it
  }

  let bib-h-size = if resolved-chapter-style == "block" { h1-block-size } else { h1-inline-size }

  show: _apply-academic-styling.with(
    lang: lang,
    ja-scale: ja-scale,
    table-style: table-style,
    table-breakable: table-breakable,
    float-figures: float-figures,
    footnote-style: footnote-style,
    strong-font: strong-font,
    color-links: resolved-color-links,
    line-numbers: line-numbers,
    bib-heading-size: bib-h-size,
    is-thesis: true,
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
    caption-style: caption-style,
    cite-style: cite-style,
    color-links: resolved-color-links,
    heading-font-family: heading-font-family,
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
  lang: auto,
) = {
  set page(
    margin: (top: 35mm, bottom: 35mm, left: 30mm, right: 30mm),
    header: none,
    footer: none,
  )

  set par(first-line-indent: 0pt, leading: 1em)
  set par.line(numbering: none)

  context {
    let resolved-lang = if lang == auto { _thesis-lang.get() } else { lang }
    let resolved-thesis-type = if thesis-type == auto {
      if resolved-lang == "ja" { "卒業論文" } else { "Bachelor's Thesis" }
    } else {
      thesis-type
    }
    let formatted-title = if resolved-lang == "ja" {
      _strip-ref-cjk-spaces(title, tight-cite: _tight-cite.get())
    } else {
      title
    }
    let formatted-date = _format-date(date, resolved-lang)

    align(center)[
      #if academic-year != "" or resolved-thesis-type != "" [
        #text(14pt, weight: "regular")[
          #if academic-year != "" [#academic-year #if resolved-lang == "ja" [年度] else [Academic Year]]
          #h(0.8em)
          #resolved-thesis-type
        ]
      ]

      #v(1fr)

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
              if resolved-lang == "ja" [学生番号] else [Student ID],
              [#student-id],
            )
          } else { () },
          if resolved-lang == "ja" [氏#h(1em)名] else [Author],
          [#author],
          ..if supervisor != "" {
            (
              if resolved-lang == "ja" [指導教員] else [Supervisor],
              [#supervisor],
            )
          } else { () },
        )
      ]

      #v(3em)

      #if formatted-date != "" and formatted-date != none [
        #text(12pt)[#formatted-date]
      ]
    ]
  }
  pagebreak()
  counter(page).update(1)
}

// --- Layout Component: Abstract ---
#let thesis-abstract(
  lang: auto,
  body,
) = {
  set page(numbering: "i")

  context {
    let resolved-lang = if lang == auto { _thesis-lang.get() } else { lang }
    let labels = supplement-labels.at(resolved-lang, default: supplement-labels.ja)
    let clean-body = if resolved-lang == "ja" {
      _strip-ref-cjk-spaces(body, tight-cite: _tight-cite.get())
    } else {
      body
    }

    align(center)[
      #text(1.728em, weight: "bold")[#labels.abstract] <__starter_thesis_front_title>
      #v(1.5em)
    ]

    align(center, block(width: 92%, align(left)[
      #set par(first-line-indent: (amount: 1em, all: true))
      #suppress-eq-indent(clean-body)
    ]))
  }
  pagebreak()
}

// --- Layout Component: Table of Contents & Start of Body ---
#let thesis-toc(
  lang: auto,
  depth: 3,
  include-figures: false,
  include-tables: false,
) = {
  // Front matter uses Roman numerals
  set page(numbering: "i")
  set par(first-line-indent: 0pt)
  set par.line(numbering: none)

  // ドットリーダーの間隔設定（heading level 1 のみ後に個別で非表示化）
  set outline.entry(fill: box(width: 1fr, repeat[#h(0.25em).#h(0.25em)]))

  // it.indented の自動ギャップ(約0.5em)によるズレを防ぐため，
  // 厳密な幅指定で配置するヘルパー関数
  let toc-entry(indent-len, num-width, num-content, inner-content) = {
    block(width: 100%, inset: (left: indent-len))[
      #if num-content != none {
        box(width: num-width)[#num-content]
      }#inner-content
    ]
  }

  context {
    let resolved-lang = if lang == auto { _thesis-lang.get() } else { lang }
    let labels = supplement-labels.at(resolved-lang, default: supplement-labels.ja)

    show outline.entry: it => {
      let el = it.element
      let loc = el.location()

      if el.func() == heading {
        let num = counter(heading).at(loc)
        let app = in-appendix.at(loc)
        let has-num = el.numbering != none and num.len() > 0

        let ch-w = if resolved-lang == "ja" { 4.5em } else { 6.6em }
        let sec-indent = 1.8em
        let sec-w = if resolved-lang == "ja" { 2.7em } else { 4.8em }
        let subsec-indent = if resolved-lang == "ja" { 4.5em } else { 6.6em }
        let subsec-w = 3.2em

        if it.level == 1 {
          v(1.4em, weak: true)
          text(weight: "bold")[
            #show math.equation: math.bold
            #link(loc)[
              #let label-str = if not has-num {
                none
              } else if app {
                if resolved-lang == "ja" {
                  "付録" + numbering("A", num.at(0))
                } else {
                  "Appendix " + numbering("A", num.at(0))
                }
              } else if resolved-lang == "ja" {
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
          #let supp = if el.supplement != auto { el.supplement } else if el.kind == table { labels.tab } else {
            labels.fig
          }
          #let fig-num-str = ch-str + "." + str(fig-num)
          #let is-ja-supp = supp in ([図], [表], "図", "表")
          #let label-str = if is-ja-supp [#supp#fig-num-str] else [#supp #fig-num-str]
          #let fig-w = if is-ja-supp { 4.2em } else if supp in ([Figure], "Figure") { 6.6em } else { 5.4em }
          #toc-entry(0pt, fig-w, label-str, it.inner())
        ]
      } else {
        it
      }
    }

    align(center)[#text(1.728em, weight: "bold")[#labels.toc] <__starter_thesis_front_title>]
    v(1.5em)
    {
      show outline.entry.where(level: 1): set outline.entry(fill: none)
      outline(
        title: none,
        depth: depth,
        indent: 0pt,
      )
    }

    if include-figures {
      pagebreak()
      align(center)[#text(1.728em, weight: "bold")[#labels.lof] <__starter_thesis_front_title>]
      v(1.5em)
      outline(
        title: none,
        target: figure.where(kind: image),
        indent: 0pt,
      )
    }

    if include-tables {
      pagebreak()
      align(center)[#text(1.728em, weight: "bold")[#labels.lot] <__starter_thesis_front_title>]
      v(1.5em)
      outline(
        title: none,
        target: figure.where(kind: table),
        indent: 0pt,
      )
    }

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
  lang: auto,
  title: auto,
  outlined: true,
  body,
) = context {
  let resolved-lang = if lang == auto { _thesis-lang.get() } else { lang }
  let labels = supplement-labels.at(resolved-lang, default: supplement-labels.ja)
  let resolved-title = if title == auto { labels.acknowledgments } else { title }
  let clean-body = if resolved-lang == "ja" {
    _strip-ref-cjk-spaces(body, tight-cite: _tight-cite.get())
  } else {
    body
  }

  heading(level: 1, numbering: none, outlined: outlined)[#resolved-title]
  suppress-eq-indent(clean-body)
}

// British English spelling alias
#let thesis-acknowledgements = thesis-acknowledgments
