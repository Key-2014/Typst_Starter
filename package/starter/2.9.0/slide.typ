// slide.typ
// Custom Modern Academic slide template built directly on Touying 0.8.0 core

// --- Shared Packages, Labels & Macros ---
#import "common.typ": *
#import "fonts.typ": *
#import "utils.typ": *

// --- Slide/Touying Core & Diagram Packages ---
#import "@preview/touying:0.8.0": *
#import "@preview/fletcher:0.5.8" as fletcher
#import fletcher: edge, node
#import "@preview/numbly:0.1.0": numbly
#import "@preview/theorion:0.6.0": *

// --- Specialized Reducers for Slides ---
#let fletcher-diagram = touying-reducer.with(
  reduce: fletcher.diagram,
  cover: fletcher.hide,
)
#let cetz-canvas = touying-reducer.with(
  reduce: canvas,
  cover: draw.hide.with(bounds: true),
)

// --- Internal Helpers ---
#let _is-empty(val) = {
  val == none or val == [] or val == ""
}

#let _format-two-digit(n) = {
  if n < 10 { "0" + str(n) } else { str(n) }
}

#let _section-index(sec) = {
  if sec == none { return none }
  let sections = query(heading.where(level: 1)).filter(h => h.outlined)
  let idx = sections.position(h => h.location() == sec.location())
  if idx == none { none } else { idx + 1 }
}

#let _accent-rule(
  accent-width: 3em,
  accent-height: 2pt,
  rule-color: rgb("#CBD5E1"),
  accent-color: rgb("#3B8EA5"),
) = {
  block(width: 100%, height: accent-height, above: 0pt, below: 0pt, {
    place(left + bottom, line(length: 100%, stroke: 0.75pt + rule-color))
    place(left + bottom, rect(width: accent-width, height: accent-height, fill: accent-color))
  })
}

#let _left-accent-rail(primary-color, tertiary-color) = {
  place(left + top, rect(width: 10pt, height: 100%, fill: primary-color))
  place(left + top, dx: 13pt, rect(width: 2.5pt, height: 100%, fill: tertiary-color))
}

#let _slide-section-prefix-at(loc) = {
  let n = query(selector(heading.where(level: 1)).before(loc, inclusive: true)).filter(h => h.outlined).len()
  if n > 0 { str(n) + "." } else { "" }
}

// --- Built-In Slide Layouts ---

/// Standard content slide with subtle progress bar, section breadcrumb,
/// accented title rule, and minimal 3-column hairline footer.
#let _content-slide(
  title: auto,
  align: auto,
  config: (:),
  repeat: auto,
  setting: body => body,
  composer: auto,
  ..bodies,
) = touying-slide-wrapper(self => {
  if align != auto {
    self.store.align = align
  }

  let header(self) = {
    set std.align(top)
    stack(
      dir: ttb,
      spacing: 0pt,
      if self.store.progress-bar {
        components.progress-bar(
          height: 2.8pt,
          self.colors.tertiary,
          self.colors.primary-light,
        )
      },
      pad(x: 2.2em, top: 0.72em, bottom: 0.25em, {
        context {
          let sec = utils.current-heading(level: 1)
          let right-raw = if type(self.store.header-right) == function {
            (self.store.header-right)(self)
          } else {
            self.store.header-right
          }
          let has-right = not _is-empty(right-raw)

          if sec != none or has-right {
            components.left-and-right(
              {
                if sec != none {
                  let sec-idx = _section-index(sec)
                  if sec-idx != none {
                    text(
                      size: 0.68em,
                      weight: "bold",
                      fill: self.colors.tertiary,
                      _format-two-digit(sec-idx),
                    )
                    h(0.45em)
                  }
                  show math.equation: math.bold
                  text(
                    size: 0.68em,
                    weight: "medium",
                    fill: self.colors.secondary,
                    sec.body,
                  )
                }
              },
              if has-right { right-raw },
            )
            v(0.18em)
          }

          let slide-title = if title != auto {
            title
          } else {
            utils.call-or-display(self, self.store.header)
          }

          utils.fit-to-width(grow: false, 100%, {
            show math.equation: math.bold
            text(
              size: 1.35em,
              weight: "bold",
              fill: self.colors.primary,
              slide-title,
            )
          })
          v(0.28em)
          _accent-rule(
            accent-width: 3.0em,
            accent-height: 2.2pt,
            rule-color: self.colors.neutral-light,
            accent-color: self.colors.tertiary,
          )
        }
      }),
    )
  }

  let footer(self) = {
    set std.align(bottom)
    pad(x: 2.2em, bottom: 0.65em, {
      line(length: 100%, stroke: 0.6pt + self.colors.neutral-light)
      v(0.32em)
      set text(size: 0.65em, fill: self.colors.neutral)
      grid(
        columns: self.store.footer-columns,
        align: (left + horizon, center + horizon, right + horizon),
        utils.call-or-display(self, self.store.footer-a),
        utils.call-or-display(self, self.store.footer-b),
        utils.call-or-display(self, self.store.footer-c),
      )
    })
  }

  let self = utils.merge-dicts(
    self,
    config-page(
      fill: self.colors.neutral-lightest,
      header: header,
      footer: footer,
    ),
  )

  let new-setting = body => {
    show: std.align.with(self.store.align)
    set text(fill: self.colors.neutral-darkest)
    show: setting
    body
  }

  touying-slide(
    self: self,
    config: config,
    repeat: repeat,
    setting: new-setting,
    composer: composer,
    ..bodies,
  )
})

#let content-slide = _content-slide

/// Architectural title slide with left dual-stripe accent rail, clean
/// typographic hierarchy, and dynamic omission of empty metadata fields.
#let title-slide(
  config: (:),
  extra: none,
  ..args,
) = touying-slide-wrapper(self => {
  let info = self.info + args.named()
  let raw-authors = if "authors" in info {
    info.authors
  } else {
    info.author
  }
  let authors = if type(raw-authors) == array {
    raw-authors.filter(a => not _is-empty(a))
  } else if not _is-empty(raw-authors) {
    (raw-authors,)
  } else {
    ()
  }

  let bg = _left-accent-rail(self.colors.primary, self.colors.tertiary)

  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(
      margin: (left: 3.8em, right: 2.6em, top: 2.2em, bottom: 2.2em),
      header: none,
      footer: none,
      fill: self.colors.neutral-lightest,
      background: bg,
    ),
    config,
  )

  let resolved-date = if _is-empty(info.date) {
    none
  } else {
    utils.display-info-date(self + (info: info))
  }

  let has-institution = not _is-empty(info.institution)
  let has-contact = not _is-empty(info.contact)
  let has-date = resolved-date != none
  let has-extra = not _is-empty(extra)
  let has-meta = authors.len() > 0 or has-institution or has-contact or has-date or has-extra

  let body = {
    if not _is-empty(info.logo) {
      place(top + right, text(fill: self.colors.primary, info.logo))
    }

    std.align(left + horizon, {
      rect(width: 2.6em, height: 3pt, fill: self.colors.tertiary)
      v(0.7em)

      block(breakable: false, width: 100%, {
        set par(leading: 0.58em)
        show math.equation: math.bold
        text(
          size: 1.78em,
          weight: "bold",
          fill: self.colors.primary,
          info.title,
        )
      })

      if not _is-empty(info.subtitle) {
        v(0.55em)
        text(
          size: 1.0em,
          fill: self.colors.neutral-dark,
          info.subtitle,
        )
      }

      if has-meta {
        v(1.1em)
        _accent-rule(
          accent-width: 4.5em,
          accent-height: 2.4pt,
          rule-color: self.colors.neutral-light,
          accent-color: self.colors.tertiary,
        )
        v(1.0em)

        if authors.len() > 0 {
          if authors.len() == 1 {
            text(
              size: 0.95em,
              weight: "bold",
              fill: self.colors.primary,
              authors.at(0),
            )
          } else {
            stack(
              dir: ltr,
              spacing: 1.6em,
              ..authors.map(a => text(
                size: 0.95em,
                weight: "bold",
                fill: self.colors.primary,
                a,
              )),
            )
          }
          v(0.45em)
        }

        if has-institution {
          text(size: 0.85em, fill: self.colors.neutral-dark, info.institution)
          v(0.3em)
        }

        if has-contact {
          text(size: 0.82em, fill: self.colors.neutral, info.contact)
          v(0.25em)
        }

        if has-date {
          text(size: 0.82em, fill: self.colors.neutral, resolved-date)
          v(0.25em)
        }

        if has-extra {
          text(size: 0.82em, fill: self.colors.neutral, extra)
        }
      }
    })
  }

  touying-slide(self: self, body)
})

/// Section divider slide with subtle neutral-lighter canvas, left accent rail,
/// section number kicker, and presentation progress bar.
#let new-section-slide(
  config: (:),
  level: 1,
  numbered: true,
  body,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-page(
      margin: (left: 4.2em, right: 3.5em, y: 2.5em),
      header: none,
      footer: none,
      fill: self.colors.neutral-lighter,
      background: _left-accent-rail(self.colors.primary, self.colors.tertiary),
    ),
    config,
  )

  let setting(level, numbered, body) = {
    set std.align(left + horizon)
    context {
      let sec = utils.current-heading(level: level)
      let sec-idx = if numbered { _section-index(sec) } else { none }

      if sec-idx != none {
        text(
          size: 0.78em,
          weight: "bold",
          tracking: 0.14em,
          fill: self.colors.secondary,
          [SECTION ],
        )
        text(
          size: 0.84em,
          weight: "bold",
          fill: self.colors.tertiary,
          _format-two-digit(sec-idx),
        )
        v(0.45em)
      }

      block(breakable: false, width: 100%, {
        set par(leading: 0.55em)
        show math.equation: math.bold
        text(
          size: 1.95em,
          weight: "bold",
          fill: self.colors.primary,
          utils.display-current-heading(level: level, numbered: numbered),
        )
      })
    }

    v(0.75em)
    block(
      height: 3.2pt,
      width: 100%,
      spacing: 0pt,
      components.progress-bar(
        height: 3.2pt,
        self.colors.tertiary,
        self.colors.primary-light,
      ),
    )

    if not _is-empty(body) {
      v(0.8em)
      text(size: 0.95em, fill: self.colors.neutral-dark, body)
    }
  }

  touying-slide(
    self: self,
    config: config,
    setting: setting.with(level, numbered),
    body,
  )
})

/// High-contrast focus / key-takeaway slide.
#let focus-slide(
  config: (:),
  background-color: none,
  background-img: none,
  align: horizon + center,
  body,
) = touying-slide-wrapper(self => {
  let resolved-bg-color = if background-img == none and background-color == none {
    self.colors.primary
  } else {
    background-color
  }

  let page-args = (
    margin: 3em,
    header: none,
    footer: none,
  )
  if resolved-bg-color != none {
    page-args.fill = resolved-bg-color
  }
  if background-img != none {
    page-args.background = {
      set image(fit: "stretch", width: 100%, height: 100%)
      background-img
    }
  }

  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(..page-args),
    config,
  )

  touying-slide(
    self: self,
    setting: it => std.align(align, {
      rect(width: 3em, height: 2.5pt, fill: self.colors.tertiary)
      v(0.6em)
      {
        show math.equation: math.bold
        text(
          fill: self.colors.neutral-lightest,
          weight: "bold",
          size: 1.75em,
          it,
        )
      }
      v(0.6em)
      rect(width: 3em, height: 2.5pt, fill: self.colors.tertiary)
    }),
    body,
  )
})

/// Speaker-note panel styled to match the Modern Academic theme.
#let notes(self: none, ..args) = touying-notes(
  self: self,
  header: self => pad(
    x: 32pt,
    y: 16pt,
    text(
      fill: self.colors.neutral-lightest,
      weight: "bold",
      utils.display-current-heading(depth: self.slide-level),
    ),
  ),
  header-fill: self.colors.primary,
  fill: self.colors.neutral-lightest,
  ..args,
)

// --- Main Template Setup ---
#let slides(
  lang: "ja",
  supplement-lang: "ja",
  punctuation: auto,
  cite-style: "physics",
  bib-full: false,
  color-links: false,
  line-numbers: false,
  title: [],
  short-title: auto,
  subtitle: [],
  author: [],
  date: none,
  institution: [],
  contact: none,
  logo: none,
  aspect-ratio: "16-9",
  handout: false,
  equation-numbering: none,
  font-size: 20pt,
  primary: rgb("#142D45"),
  secondary: auto,
  tertiary: auto,
  align: top,
  progress-bar: true,
  header-right: self => self.info.logo,
  footer-columns: (1fr, auto, 1fr),
  footer-a: auto,
  footer-b: auto,
  footer-c: auto,
  ..args,
  body,
) = {
  // Select labels dynamically based on the language
  let labels = supplement-labels.at(supplement-lang, default: supplement-labels.ja)

  // Resolve palette harmonized with primary
  let default-primary = rgb("#142D45")
  let resolved-secondary = if secondary != auto {
    secondary
  } else if primary == default-primary {
    rgb("#286478")
  } else {
    primary.lighten(18%)
  }
  let resolved-tertiary = if tertiary != auto {
    tertiary
  } else if primary == default-primary {
    rgb("#39869B")
  } else {
    primary.lighten(38%)
  }
  let resolved-primary-light = if primary == default-primary {
    rgb("#E8EFF3")
  } else {
    primary.lighten(86%)
  }

  let neutral-lightest = rgb("#FFFFFF")
  let neutral-lighter = rgb("#F4F6F9")
  let neutral-light = rgb("#C5D2DC")
  let neutral = rgb("#4A5560")
  let neutral-dark = rgb("#2D3A46")
  let neutral-darkest = rgb("#1A2634")

  // Resolve default footers when auto
  let resolved-footer-a = if footer-a == auto {
    self => if type(self.info.author) == array {
      self.info.author.filter(a => not _is-empty(a)).join(", ")
    } else if not _is-empty(self.info.author) {
      self.info.author
    }
  } else {
    footer-a
  }
  let resolved-footer-b = if footer-b == auto {
    self => {
      let t = if self.info.short-title == auto {
        self.info.title
      } else {
        self.info.short-title
      }
      if not _is-empty(t) { t }
    }
  } else {
    footer-b
  }
  let resolved-footer-c = if footer-c == auto {
    self => context {
      text(fill: self.colors.primary, weight: "bold", utils.slide-counter.display())
      text(fill: self.colors.neutral, " / " + utils.last-slide-number)
    }
  } else {
    footer-c
  }

  // Configure fallback fonts depending on the language
  let font-family = _slide-font-family(lang)
  let math-font-family = _slide-math-font-family(lang)

  // Configure Japanese Gothic fonts and base typography before touying-slides
  set text(
    font: font-family,
    size: font-size,
    lang: lang,
    region: if lang == "ja" { "jp" } else { none },
    fill: neutral-darkest,
  )

  set par(
    leading: 0.72em,
    spacing: 0.85em,
  )

  set bibliography(
    title: labels.citation,
    style: _resolve-cite-style(cite-style),
    full: bib-full,
  )

  // Follow math font of original template
  show math.equation: set text(
    font: math-font-family,
    size: font-size,
  )

  // Use horizontal style for inline fractions
  show math.equation.where(block: false): set math.frac(style: "horizontal")

  // Allow block equations to break across pages
  show math.equation.where(block: true): set block(breakable: true)

  // --- Equation Numbering Logic ---
  // Format equation numbers (e.g., "(1)", "(1.1)")
  let format-eq-at = if equation-numbering == "1" {
    (loc, ..nums) => "(" + numbering("1", ..nums) + ")"
  } else if equation-numbering == "1.1" {
    (loc, ..nums) => "(" + _slide-section-prefix-at(loc) + numbering("1", ..nums) + ")"
  } else {
    none
  }

  let target-eq-numbering = if equation-numbering == "1" {
    "(1)"
  } else if equation-numbering == "1.1" {
    (..nums) => "(" + _slide-section-prefix-at(here()) + numbering("1", ..nums) + ")"
  } else {
    equation-numbering
  }

  set math.equation(
    numbering: target-eq-numbering,
    supplement: labels.eq,
  )

  // --- Tables & Figures ---
  set figure(supplement: labels.fig)
  show figure.where(kind: raw): set figure(kind: image)
  show figure.where(kind: table): set figure(supplement: labels.tab)
  show figure.where(kind: table): set figure.caption(position: top)

  // Configure theorion theorems/environments
  show: show-theorion

  // Configure Touying core with custom Modern Academic theme
  show: touying-slides.with(
    config-page(
      ..utils.page-args-from-aspect-ratio(aspect-ratio),
      header-ascent: 0em,
      footer-descent: 0em,
      margin: (top: 4.55em, bottom: 2.3em, x: 2.2em),
    ),
    config-common(
      handout: handout,
      slide-fn: _content-slide,
      notes-fn: notes,
      new-section-slide-fn: new-section-slide,
      frozen-counters: (theorem-counter,),
      default-subslide-preamble: self => {
        if equation-numbering == "1.1" and self.at("headings", default: ()).any(h => h.depth == 1 and h.at("outlined", default: true) and not (h.has("label") and str(h.label) in ("touying:hidden", "touying:unoutlined"))) {
          counter(math.equation).update(0)
        }
      },
    ),
    config-info(
      title: title,
      short-title: short-title,
      subtitle: subtitle,
      author: author,
      date: date,
      institution: institution,
      contact: contact,
      logo: logo,
    ),
    config-colors(
      primary: primary,
      primary-light: resolved-primary-light,
      secondary: resolved-secondary,
      tertiary: resolved-tertiary,
      neutral-lightest: neutral-lightest,
      neutral-lighter: neutral-lighter,
      neutral-light: neutral-light,
      neutral: neutral,
      neutral-dark: neutral-dark,
      neutral-darkest: neutral-darkest,
    ),
    config-methods(
      init: (self: none, body) => {
        // Scope slide theme colors to utils.typ box macros (crect / frect / tbox)
        _slide-box-theme.update((
          primary: self.colors.primary,
          accent: self.colors.tertiary,
          surface: self.colors.primary-light,
          body-bg: self.colors.neutral-lightest,
        ))

        // Headings inside slides (exclude level 3-4 from slide outline to avoid subslide duplicates)
        show heading.where(level: 3): set heading(outlined: false)
        show heading.where(level: 4): set heading(outlined: false)
        show heading.where(level: 3): it => {
          show math.equation: math.bold
          text(fill: self.colors.primary, weight: "bold", size: 1.05em, it)
        }
        show heading.where(level: 4): it => {
          show math.equation: math.bold
          text(fill: self.colors.secondary, weight: "bold", it)
        }

        // Clean list & enum markers
        set list(
          indent: 0.4em,
          body-indent: 0.55em,
          spacing: 0.65em,
          marker: (
            text(fill: self.colors.tertiary, size: 0.72em)[▪],
            text(fill: self.colors.secondary, size: 0.72em)[◦],
            text(fill: self.colors.neutral)[–],
          ),
        )
        set enum(
          indent: 0.4em,
          body-indent: 0.55em,
          spacing: 0.65em,
          numbering: n => text(fill: self.colors.primary, weight: "bold", [#n.]),
        )

        // Captions, footnotes, and code blocks / inline code pills
        show figure.caption: set text(size: 0.85em, fill: self.colors.neutral-dark)
        show footnote.entry: set text(size: 0.72em, fill: self.colors.neutral)
        show raw.where(block: false): it => box(
          fill: self.colors.primary-light,
          inset: (x: 0.28em, y: 0.08em),
          outset: (y: 0.12em),
          radius: 3pt,
          text(size: 0.88em, fill: self.colors.primary, it),
        )
        show raw.where(block: true): it => block(
          width: 100%,
          fill: self.colors.neutral-lighter,
          stroke: 0.75pt + self.colors.neutral-light,
          inset: 0.75em,
          radius: 4pt,
          text(size: 0.85em, it),
        )

        // Tailored outline entries with generous vertical breathing room
        show outline: it => pad(top: 0.55em, it)
        set outline.entry(
          fill: box(
            width: 1fr,
            inset: (x: 0.55em),
            repeat(text(fill: self.colors.neutral-light)[· #h(0.25em)]),
          ),
        )
        show outline.entry.where(level: 1): it => {
          v(0.85em, weak: true)
          text(size: 1.06em, weight: "bold", fill: self.colors.primary, it)
        }
        show outline.entry.where(level: 2): it => {
          v(0.38em, weak: true)
          text(size: 0.94em, weight: "regular", fill: self.colors.neutral-dark, it)
        }

        let slide-line-step = _resolve-line-step(line-numbers)
        let body = if color-links {
          show link: it => if type(it.dest) == str { text(fill: _link-url-color, it) } else { it }
          show cite: it => if it.form == none { it } else { text(fill: _link-cite-color, it) }
          body
        } else {
          body
        }
        let body = if slide-line-step != none {
          set par.line(
            numbering: n => if calc.rem(n, slide-line-step) == 0 {
              text(size: 0.6em, fill: self.colors.neutral)[#n]
            } else {
              none
            },
            number-clearance: 0.5em,
          )
          show heading: set par.line(numbering: none)
          show table: set par.line(numbering: none)
          show figure: set par.line(numbering: none)
          show figure.caption: set par.line(numbering: none)
          show footnote.entry: set par.line(numbering: none)
          show raw.where(block: true): set par.line(numbering: none)
          show outline: set par.line(numbering: none)
          show bibliography: set par.line(numbering: none)
          body
        } else {
          body
        }

        show: setup-typography.with(
          default-numbering: target-eq-numbering,
          format-at: format-eq-at,
          lang: lang,
          supplement-lang: supplement-lang,
          punctuation: punctuation,
          caption-style: "colon",
          cite-style: cite-style,
          color-links: color-links,
        )
        show: _apply-bibliography-styling.with(
          lang: lang,
          bib-heading-size: none,
          font-size: none,
          emph-font: none,
        )

        body
      },
      alert: (self: none, body) => text(
        fill: self.colors.primary,
        weight: "bold",
        body,
      ),
    ),
    config-store(
      align: align,
      progress-bar: progress-bar,
      header: utils.display-current-heading(level: 2, style: auto),
      header-right: header-right,
      footer-columns: footer-columns,
      footer-a: resolved-footer-a,
      footer-b: resolved-footer-b,
      footer-c: resolved-footer-c,
    ),
    ..args,
  )

  body
}

// Starter 互換エイリアス
#let slide = slides
