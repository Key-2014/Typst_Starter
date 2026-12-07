// utils.typ

// --- External Packages (Private Imports — Wrapped Below) ---
#import "@preview/unify:0.8.1": num as _unify-num, qty as _unify-qty, unit as _unify-unit
#import "@preview/whalogen:0.3.0": ce as _whalogen-ce
#import "@preview/showybox:2.0.4": showybox as _showybox

// --- Thin Wrappers for External Packages ---
#let num(..args) = _unify-num(..args)
#let qty(..args) = _unify-qty(..args)
#let unit(..args) = _unify-unit(..args)
#let ce(formula, ..args) = _whalogen-ce(formula, ..args)
#let showybox(..args) = _showybox(..args)

// --- Utils ---
#let bk = h(1em)
#let qed = h(1fr) + $qed$
#let rhs = [(右辺)]
#let lhs = [(左辺)]
#let pm = sym.plus.minus
#let mp = sym.minus.plus

// Format datetime values according to document language while passing strings/content through
#let _format-date(date, lang) = {
  if type(date) == datetime {
    if lang == "ja" {
      date.display("[year]年[month padding:none]月[day padding:none]日")
    } else {
      date.display("[month repr:long] [day padding:none], [year]")
    }
  } else {
    date
  }
}

// Render numbered headings with configurable number-to-title gap and hanging indent for multi-line titles
#let _render-heading(it, gap: 0.8em) = {
  show math.equation: math.bold
  if it.numbering == none {
    it
  } else {
    block(width: 100%, sticky: true, {
      set par(first-line-indent: 0pt, justify: false, leading: 0.6em)
      grid(
        columns: (auto, 1fr),
        column-gutter: gap,
        align: (left + top, left + top),
        counter(heading).display(it.numbering),
        it.body,
      )
    })
  }
}

// --- Shared AST Helpers (Ref-CJK Space Normalization & Equation Indent) ---
#let _seq-func = [].func()
#let _styled-func = [#set text(fill: black)].func()
#let _cjk-char = "[\u{3001}-\u{30FF}\u{3400}-\u{4DBF}\u{4E00}-\u{9FFF}\u{F900}-\u{FAFF}\u{FF01}-\u{FF60}]"
#let _starts-cjk-re = regex("^" + _cjk-char)
#let _ends-cjk-re = regex(_cjk-char + "$")
#let _cjk-word-char = "[\u{3005}-\u{3007}\u{3041}-\u{309F}\u{30A1}-\u{30FA}\u{30FC}-\u{30FF}\u{3400}-\u{4DBF}\u{4E00}-\u{9FFF}\u{F900}-\u{FAFF}]"
#let _cjk-punct-char = "[\u{2014}\u{2015}\u{2026}\u{3001}-\u{3002}\u{3008}-\u{301F}\u{30FB}\u{FF01}-\u{FF0F}\u{FF1A}-\u{FF20}\u{FF3B}-\u{FF40}\u{FF5B}-\u{FF60}]"
#let _starts-cjk-word-re = regex("^" + _cjk-word-char)
#let _ends-cjk-word-re = regex(_cjk-word-char + "$")
#let _starts-cjk-punct-re = regex("^" + _cjk-punct-char)
#let _ends-cjk-punct-re = regex(_cjk-punct-char + "$")
#let _math-cjk-gap = h(0.25em, weak: true)

#let _is-inline-math(node) = {
  type(node) == content and node.func() == math.equation and not node.at("block", default: false)
}

// Convert string or content (e.g., [Typst 太郎]) into plain text for PDF metadata
#let _to-plain-str(val) = {
  if type(val) == str { return val }
  if type(val) != content { return "" }
  let f = val.func()
  if f == text { return val.text }
  if val == [ ] { return " " }
  if f == linebreak { return " " }
  if f == _seq-func { return val.children.map(_to-plain-str).join(default: "") }
  if f == _styled-func { return _to-plain-str(val.child) }
  if val.has("body") { return _to-plain-str(val.body) }
  ""
}

// Build a dictionary of valid set-document arguments from title/author/date
#let _build-doc-meta(title: "", author: "", date: none) = {
  let args = (:)
  let title-str = _to-plain-str(title).trim()
  if title-str != "" { args.title = title-str }
  if type(author) == array {
    let authors = author.map(a => _to-plain-str(a).trim()).filter(a => a != "")
    if authors.len() > 0 { args.author = authors }
  } else {
    let author-str = _to-plain-str(author).trim()
    if author-str != "" { args.author = author-str }
  }
  if type(date) == datetime { args.date = date }
  args
}

#let _first-text(node) = {
  if type(node) != content { return none }
  let f = node.func()
  if f == text { return node.text }
  if f == _seq-func {
    for c in node.children {
      let t = _first-text(c)
      if t != none { return t }
    }
    return none
  }
  if f == _styled-func { return _first-text(node.child) }
  if f in (strong, emph, underline, strike, overline, highlight) { return _first-text(node.body) }
  none
}

#let _last-text(node) = {
  if type(node) != content { return none }
  let f = node.func()
  if f == text { return node.text }
  if f == _seq-func {
    for c in node.children.rev() {
      let t = _last-text(c)
      if t != none { return t }
    }
    return none
  }
  if f == _styled-func { return _last-text(node.child) }
  if f in (strong, emph, underline, strike, overline, highlight) { return _last-text(node.body) }
  none
}

#let _is-normal-ref(node) = {
  type(node) == std.content and node.func() == ref and node.at("form", default: "normal") == "normal"
}

#let _is-cite(node) = {
  type(node) == std.content and node.func() == cite
}

// Keep LaTeX-like 0.25em spacing around bibliography citations (@key), whose targets are not queryable labels
#let _ref-cjk-gap(target) = context {
  if query(target).len() == 0 {
    _math-cjk-gap
  }
}

#let _rebuild-with-body(node, ctor, new-body) = {
  let fields = node.fields()
  let lbl = fields.remove("label", default: none)
  let _ = fields.remove("body", default: none)
  let rebuilt = ctor(..fields, new-body)
  if lbl != none { [#rebuilt#lbl] } else { rebuilt }
}

// Normalize Japanese boundary spacing around @ref, source newlines, and inline math/units/chemicals
#let _strip-ref-cjk-spaces(node) = {
  if type(node) != content { return node }
  let f = node.func()
  if f == _styled-func {
    let nc = _strip-ref-cjk-spaces(node.child)
    if nc == node.child { node } else { _styled-func(nc, node.styles) }
  } else if f == _seq-func {
    let raw-children = node.children
    let children = raw-children.map(_strip-ref-cjk-spaces)
    let n = children.len()
    let changed = range(n).any(i => children.at(i) != raw-children.at(i))
    let out = ()
    for i in range(n) {
      let cur = children.at(i)
      if cur == [ ] {
        let prev = if i > 0 { children.at(i - 1) } else { none }
        let next = if i + 1 < n { children.at(i + 1) } else { none }
        let replacement = cur
        if _is-normal-ref(prev) and next != none {
          let nt = _first-text(next)
          if nt != none and nt.match(_starts-cjk-word-re) != none {
            replacement = _ref-cjk-gap(prev.target)
          } else if nt != none and nt.match(_starts-cjk-re) != none {
            replacement = none
          }
        }
        if replacement == cur and _is-normal-ref(next) and prev != none {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            replacement = _ref-cjk-gap(next.target)
          } else if pt != none and pt.match(_ends-cjk-re) != none {
            replacement = none
          }
        }
        if replacement == cur and prev != none and next != none and prev.func() == text and next.func() == text {
          if prev.text.match(_ends-cjk-re) != none and next.text.match(_starts-cjk-re) != none {
            replacement = none
          }
        }
        if replacement == cur and (_is-inline-math(prev) or _is-cite(prev)) and next != none {
          let nt = _first-text(next)
          if nt != none and nt.match(_starts-cjk-word-re) != none {
            replacement = _math-cjk-gap
          } else if nt != none and nt.match(_starts-cjk-punct-re) != none {
            replacement = none
          }
        }
        if replacement == cur and (_is-inline-math(next) or _is-cite(next)) and prev != none {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            replacement = _math-cjk-gap
          } else if pt != none and pt.match(_ends-cjk-punct-re) != none {
            replacement = none
          }
        }
        if replacement == none {
          changed = true
        } else if replacement != cur {
          out.push(replacement)
          changed = true
        } else {
          out.push(cur)
        }
      } else {
        let prev = if out.len() > 0 { out.last() } else { none }
        if _is-inline-math(prev) or _is-cite(prev) {
          if cur != _math-cjk-gap {
            let nt = _first-text(cur)
            if nt != none and nt.match(_starts-cjk-word-re) != none {
              out.push(_math-cjk-gap)
              changed = true
            }
          }
        } else if _is-normal-ref(prev) and cur != _math-cjk-gap {
          let nt = _first-text(cur)
          if nt != none and nt.match(_starts-cjk-word-re) != none {
            out.push(_ref-cjk-gap(prev.target))
            changed = true
          }
        } else if (_is-inline-math(cur) or _is-cite(cur)) and prev != none and prev != [ ] and prev != _math-cjk-gap {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            out.push(_math-cjk-gap)
            changed = true
          }
        } else if _is-normal-ref(cur) and prev != none and prev != [ ] and prev != _math-cjk-gap {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            out.push(_ref-cjk-gap(cur.target))
            changed = true
          }
        }
        out.push(cur)
      }
    }
    if changed { out.join() } else { node }
  } else if f in (list.item, footnote, quote, strong, emph, underline, strike, overline, highlight, heading) {
    let cleaned = _strip-ref-cjk-spaces(node.body)
    if cleaned == node.body { node } else { _rebuild-with-body(node, f, cleaned) }
  } else if f == enum.item {
    let cleaned = _strip-ref-cjk-spaces(node.body)
    if cleaned == node.body {
      node
    } else if node.at("number", default: auto) != auto {
      enum.item(node.number, cleaned)
    } else {
      enum.item(cleaned)
    }
  } else if f == terms.item {
    let ct = _strip-ref-cjk-spaces(node.term)
    let cd = _strip-ref-cjk-spaces(node.description)
    if ct == node.term and cd == node.description { node } else { terms.item(ct, cd) }
  } else {
    node
  }
}

// --- Math Notations ---
#let combination(n, r) = math.attach(math.upright("C"), bl: n, br: r)
#let permutation(n, r) = math.attach(math.upright("P"), bl: n, br: r)
#let hcombination(n, r) = math.attach(math.upright("H"), bl: n, br: r)

// --- Boxes ---
#let _slide-box-theme = state("__starter_slide_box_theme", none)

// Centered rectangle
#let crect(body) = context {
  let theme = _slide-box-theme.get()
  let content-body = if text.lang == "ja" { _strip-ref-cjk-spaces(body) } else { body }
  if theme != none {
    align(center, block(
      stroke: 1.1pt + theme.accent,
      fill: theme.body-bg,
      inset: (x: 14pt, y: 12pt),
      radius: 5pt,
      above: 0.9em,
      below: 0.9em,
      align(left, content-body),
    ))
  } else {
    align(center, block(
      stroke: 1pt,
      inset: 10pt,
      radius: 4pt,
      above: 1.2em,
      below: 1.2em,
      align(left, content-body),
    ))
  }
}

// Full-width rectangle
#let frect(body) = context {
  let theme = _slide-box-theme.get()
  let content-body = if text.lang == "ja" { _strip-ref-cjk-spaces(body) } else { body }
  if theme != none {
    block(
      width: 100%,
      stroke: 1.1pt + theme.accent,
      fill: theme.body-bg,
      inset: (x: 14pt, y: 12pt),
      radius: 5pt,
      above: 0.9em,
      below: 0.9em,
      align(left, content-body),
    )
  } else {
    block(
      width: 100%,
      stroke: 1pt,
      inset: 10pt,
      radius: 4pt,
      above: 1.2em,
      below: 1.2em,
      align(left, content-body),
    )
  }
}

// Titled framed box (package-agnostic wrapper around showybox)
#let tbox(
  title: "",
  color: auto,
  body-color: auto,
  breakable: true,
  footer: "",
  ..body,
) = context {
  let theme = _slide-box-theme.get()
  let clean = it => if text.lang == "ja" { _strip-ref-cjk-spaces(it) } else { it }
  let resolved-body-color = if body-color != auto {
    body-color
  } else if theme != none {
    theme.body-bg
  } else {
    white
  }
  let (border-col, title-bg, title-fg, rad, thick, ins) = if theme != none and color == auto {
    (theme.accent, theme.surface, theme.primary, 5pt, 1.1pt, (x: 14pt, y: 10pt))
  } else if theme != none {
    (color, color.lighten(88%), color.darken(30%), 5pt, 1.1pt, (x: 14pt, y: 10pt))
  } else {
    let base-col = if color == auto { luma(60) } else { color }
    (base-col, base-col.lighten(88%), base-col.darken(30%), 4pt, 1pt, (x: 10pt, y: 8pt))
  }
  _showybox(
    title: clean(title),
    footer: clean(footer),
    breakable: breakable,
    frame: (
      border-color: border-col,
      title-color: title-bg,
      body-color: resolved-body-color,
      radius: rad,
      thickness: thick,
      inset: ins,
    ),
    title-style: (
      color: title-fg,
      weight: "bold",
      sep-thickness: 0.75pt,
    ),
    ..body.named(),
    ..body.pos().map(clean),
  )
}

// Answer box
#let ans(body) = box(
  stroke: 1pt,
  inset: (x: 5pt, y: 5pt),
  outset: (y: 3pt),
  radius: 2pt,
  baseline: 20%,
  if type(body) == str { body } else { $#body$ },
)

// Normalize common unit aliases (e.g., degC, °C, ℃ -> dC, degF -> dF)
#let normalize-unit(s) = {
  s
    .replace("℃", "dC")
    .replace("°C", "dC")
    .replace("℉", "dF")
    .replace("°F", "dF")
    .replace(regex("(?i)\bdeg(?:ree)?\s*c\b"), "dC")
    .replace(regex("(?i)\bdeg(?:ree)?\s*f\b"), "dF")
}

// Format unit with support for dot notation (e.g., "MeV dot s", "kg*m/s", "N·m")
#let format-unit(unit-str) = {
  let parts = unit-str.split(regex("\s*(?:\bdot\b|[·⋅*])\s*")).filter(p => p.trim() != "")
  if parts.len() > 1 {
    let formatted-parts = parts.map(p => _unify-unit(p.trim()))
    $#formatted-parts.intersperse(math.dot).join()$
  } else if parts.len() == 1 {
    _unify-unit(parts.at(0).trim())
  } else {
    math.dot
  }
}

// Unit formatter
#let u(unit-str, b: false) = {
  let trimmed = unit-str.trim()
  let has-brackets = b
  let clean-str = trimmed
  if clean-str.starts-with("[") and clean-str.ends-with("]") {
    has-brackets = true
    clean-str = clean-str.slice(1, -1).trim()
  }

  clean-str = normalize-unit(clean-str)

  let m = clean-str.match(regex("^([+-]?\\d+(?:\\.\\d+)?(?:[eE][+-]?\\d+)?)\\s*([^\\d.\\s/].*)$"))
  let has-dot = clean-str.match(regex("\bdot\b|[·⋅*]")) != none

  let inner = if m != none {
    // When both a numerical value and a unit are provided (e.g., "9.81 m/s^2", "9.8m/s", "100 MeV dot s")
    let num-part = m.captures.at(0)
    let unit-part = m.captures.at(1)
    if has-dot {
      let u-body = format-unit(unit-part)
      $#_unify-num(num-part)#h(0.16667em)#u-body$
    } else {
      _unify-qty(num-part, unit-part)
    }
  } else {
    // Parse and format complex units using unit from the unify package and support dot notation
    format-unit(clean-str)
  }

  let res = if has-brackets { $[#inner]$ } else { inner }
  if type(res) == std.content and res.func() == math.equation and not res.block {
    res
  } else {
    math.equation(block: false, res)
  }
}

// Manually tag a specific equation without affecting the global equation counter
#let eqtag(content, tag) = {
  let inner-body = if type(content) == std.content and content.func() == math.equation {
    content.body
  } else {
    content
  }
  let tag-str = str(tag)
  math.equation(
    inner-body + counter(math.equation).update(n => calc.max(0, n - 1)),
    block: true,
    numbering: _ => "(" + tag-str + ")",
  )
}

// --- Academic Styling Helpers (Tables, Figures, Lists, Footnotes, Code, Quotes) ---
#let _tbl-sentinel = (x, y) => none
#let _tbl-style = state("__starter_table_style", "booktabs")

#let _resolve-table-style(style) = {
  if style in ("booktabs", "aps", "grid") {
    style
  } else {
    panic("Invalid table-style: " + repr(style) + ". Expected \"booktabs\", \"aps\", or \"grid\".")
  }
}

#let with-table-style(style, body) = {
  let resolved = _resolve-table-style(style)
  context {
    let prev = _tbl-style.get()
    _tbl-style.update(resolved)
    body
    _tbl-style.update(prev)
  }
}

#let _resolve-cite-style(style) = {
  if style == "aps" { "american-physics-society" } else { style }
}

#let _resolve-footnote-style(style, lang) = {
  if style == auto {
    if lang == "ja" { "paren" } else { "super" }
  } else if style in ("paren", "super") {
    style
  } else {
    panic("Invalid footnote-style: " + repr(style) + ". Expected auto, \"paren\", or \"super\".")
  }
}

#let _apply-academic-styling(
  lang: "ja",
  table-style: "booktabs",
  footnote-style: auto,
  raw-fonts: ("DejaVu Sans Mono", "Consolas", "Harano Aji Gothic"),
  body,
) = {
  let resolved-tbl = _resolve-table-style(table-style)
  let resolved-fn = _resolve-footnote-style(footnote-style, lang)
  _tbl-style.update(resolved-tbl)

  // Tables: disable paragraph justification/indent inside cells and apply physics rule presets
  set table(stroke: _tbl-sentinel, inset: (x: 0.6em, y: 0.48em))
  show table: it => context {
    set par(justify: false, first-line-indent: 0pt, leading: 0.65em)
    if it.stroke != _tbl-sentinel {
      return it
    }
    let st = _tbl-style.get()
    let fields = it.fields()
    let lbl = fields.remove("label", default: none)
    let children = fields.remove("children", default: ())
    let _ = fields.remove("stroke", default: none)

    let rendered = if st == "grid" {
      table(..fields, stroke: 0.5pt + black, ..children)
    } else {
      let mid = if st == "aps" { 0.45pt + black } else { 0.5pt + black }
      let hdr-idx = children.position(c => c.func() == table.header)
      let (new-stroke, new-children) = if hdr-idx != none {
        let next-is-hline = hdr-idx + 1 < children.len() and children.at(hdr-idx + 1).func() == table.hline
        let updated = children.enumerate().map(((i, c)) => {
          if i == hdr-idx {
            let hf = c.fields()
            let hc = hf.remove("children", default: ())
            if next-is-hline or (hc.len() > 0 and hc.last().func() == table.hline) {
              c
            } else {
              table.header(..hf, ..hc, table.hline(stroke: mid))
            }
          } else {
            c
          }
        })
        (none, updated)
      } else {
        (((x, y) => if y == 0 { (bottom: mid) } else { none }), children)
      }
      let inner = table(..fields, stroke: new-stroke, ..new-children)
      if st == "aps" {
        block(
          stroke: (top: 0.45pt + black, bottom: 0.45pt + black),
          inset: (y: 1.4pt),
          block(stroke: (top: 0.45pt + black, bottom: 0.45pt + black), inner),
        )
      } else {
        block(stroke: (top: 1.0pt + black, bottom: 1.0pt + black), inner)
      }
    }
    if lbl != none { [#rendered#lbl] } else { rendered }
  }

  // Figures & captions: LaTeX-like vertical separation and compact 10pt regular captions
  set figure(gap: 0.8em)
  show figure: set block(above: 1.6em, below: 1.6em)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(leading: 0.65em)

  // Lists & enums: clean 0.5em indent
  set list(indent: 0.5em, body-indent: 0.5em)
  set enum(indent: 0.5em, body-indent: 0.5em)

  // Footnotes: hanging indent, compact leading, selectable marker ("1)" default for ja, superscript for en)
  set footnote(numbering: if resolved-fn == "paren" { "1)" } else { "1" })
  set footnote.entry(
    indent: 0pt,
    gap: 0.45em,
    separator: line(length: 35%, stroke: 0.45pt + luma(100)),
  )
  show footnote.entry: it => {
    let loc = it.note.location()
    let num = numbering(it.note.numbering, ..counter(footnote).at(loc))
    let marker = if resolved-fn == "paren" { [#num] } else { [#super(num)] }
    set text(size: 9pt)
    set par(first-line-indent: 0pt, leading: 0.65em, justify: true)
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.45em,
      align: (left + top, left + top),
      marker,
      it.note.body,
    )
  }

  // Code blocks & inline code: consistent monospace + Japanese Gothic fallback
  show raw: set text(font: raw-fonts, size: 0.9em)
  show raw.where(block: false): it => box(
    fill: luma(244),
    inset: (x: 0.3em, y: 0.04em),
    outset: (y: 0.14em),
    radius: 2.5pt,
    it,
  )
  show raw.where(block: true): it => block(
    width: 100%,
    fill: luma(248),
    stroke: 0.6pt + luma(210),
    inset: (x: 0.9em, y: 0.7em),
    radius: 3pt,
    {
      set par(leading: 0.55em, first-line-indent: 0pt, justify: false)
      it
    },
  )

  // Block quotes: subtle left rule, no indent, right-aligned attribution
  show quote.where(block: true): it => block(
    width: 100%,
    inset: (left: 0.9em, right: 0.5em, y: 0.25em),
    stroke: (left: 2pt + luma(165)),
    above: 1.0em,
    below: 1.0em,
    {
      set par(first-line-indent: 0pt, leading: 0.7em)
      set text(size: 0.95em, fill: luma(45))
      it.body
      if it.attribution != none {
        v(0.3em, weak: true)
        align(right, text(size: 0.9em, fill: luma(90))[--- #it.attribution])
      }
    },
  )

  body
}

// --- Japanese Punctuation Normalization (Raw-Protected) ---
#let _punct-skip = state("__starter_punct_skip", false)

#let _resolve-punctuation(style) = {
  if style == auto or style == none {
    none
  } else if style in ("，．", "comma-period", "zenkaku") {
    ("，", "．")
  } else if style in ("、。", "touten-kuten", "ja") {
    ("、", "。")
  } else if style in ("，。", "comma-kuten", "mixed") {
    ("，", "。")
  } else if style in ("、．", "touten-period") {
    ("、", "．")
  } else {
    panic("Invalid punctuation style: " + repr(style) + ". Expected auto, none, \"，．\", \"、。\", \"，。\", or \"、．\".")
  }
}

#let _apply-punctuation(punctuation, body) = {
  let pair = _resolve-punctuation(punctuation)
  if pair == none {
    return body
  }
  let (comma, period) = pair
  show raw: it => {
    _punct-skip.update(true)
    it
    _punct-skip.update(false)
  }
  let body = if comma == "、" {
    show "，": it => context if _punct-skip.get() { it } else { "、" }
    body
  } else {
    show "、": it => context if _punct-skip.get() { it } else { "，" }
    body
  }
  if period == "。" {
    show "．": it => context if _punct-skip.get() { it } else { "。" }
    body
  } else {
    show "。": it => context if _punct-skip.get() { it } else { "．" }
    body
  }
}

// Document-level typography setup for cross-chapter refs, localized spacing, hanging captions, and punctuation
#let setup-typography(
  default-numbering: none,
  format-at: none,
  default-fig-numbering: none,
  format-fig-at: none,
  default-heading-numbering: none,
  format-heading-at: none,
  in-appendix-state: none,
  is-thesis: false,
  lang: "ja",
  supplement-lang: "ja",
  punctuation: auto,
  body,
) = {
  show: _apply-punctuation.with(punctuation)

  let _resolve-supp(it, el) = {
    if it.supplement == auto {
      el.supplement
    } else if type(it.supplement) == function {
      (it.supplement)(el)
    } else {
      it.supplement
    }
  }
  let _ja-postfix-supps = ([節], [章], [項], "節", "章", "項")

  let _format-eq-ref(loc, it, el, num-str) = {
    let supp = _resolve-supp(it, el)
    if supp in ([], none) {
      link(loc, [#num-str])
    } else if (supplement-lang == "ja" and it.supplement == auto) or supp in ([式], "式") {
      link(loc, [#supp#num-str])
    } else {
      link(loc, [#supp~#num-str])
    }
  }

  show ref: it => {
    if it.form != "normal" { return it }
    let el = it.element
    if el == none { return it }

    if el.func() == math.equation {
      if el.numbering == none { return it }
      let loc = el.location()
      let nums = counter(math.equation).at(loc)
      let num-str = if format-at != none and el.numbering == default-numbering {
        format-at(loc, ..nums)
      } else {
        numbering(el.numbering, ..nums)
      }

      _format-eq-ref(loc, it, el, num-str)
    } else if el.func() == figure {
      if el.numbering == none { return it }
      let loc = el.location()
      let nums = counter(figure.where(kind: el.kind)).at(loc)
      let num-str = if format-fig-at != none and el.numbering == default-fig-numbering {
        format-fig-at(loc, ..nums)
      } else {
        numbering(el.numbering, ..nums)
      }
      let supp = _resolve-supp(it, el)
      if supp in ([], none) {
        link(loc, [#num-str])
      } else if (supplement-lang == "ja" and it.supplement == auto) or supp in ([図], [表], "図", "表") {
        link(loc, [#supp#num-str])
      } else {
        link(loc, [#supp~#num-str])
      }
    } else if el.func() == heading {
      if el.numbering == none { return it }
      let loc = el.location()
      let nums = counter(heading).at(loc)
      let app = if in-appendix-state != none { in-appendix-state.at(loc) } else { false }
      let num-str = if format-heading-at != none and el.numbering == default-heading-numbering {
        format-heading-at(loc, ..nums)
      } else {
        numbering(el.numbering, ..nums)
      }

      if is-thesis and el.level == 1 {
        if it.supplement == auto {
          link(loc, [#num-str])
        } else {
          let bare = if app { numbering("A", nums.at(0)) } else { str(nums.at(0)) }
          let supp = _resolve-supp(it, el)
          if supp in ([], none) {
            link(loc, [#bare])
          } else if supp in _ja-postfix-supps {
            link(loc, [#bare#supp])
          } else if lang == "ja" {
            link(loc, [#supp#bare])
          } else {
            link(loc, [#supp~#bare])
          }
        }
      } else {
        if it.supplement == auto {
          if is-thesis and app {
            if lang == "ja" {
              link(loc, [付録#num-str])
            } else {
              link(loc, [Appendix~#num-str])
            }
          } else {
            if lang == "ja" {
              if el.level == 1 {
                link(loc, [#num-str] + [章])
              } else {
                link(loc, [#num-str] + [節])
              }
            } else {
              link(loc, [Section~#num-str])
            }
          }
        } else {
          let supp = _resolve-supp(it, el)
          if supp in ([], none) {
            link(loc, [#num-str])
          } else if supp in _ja-postfix-supps {
            link(loc, [#num-str#supp])
          } else if lang == "ja" {
            link(loc, [#supp#num-str])
          } else {
            link(loc, [#supp~#num-str])
          }
        }
      }
    } else {
      it
    }
  }

  show figure.caption: it => context {
    let cap-body = if lang == "ja" { _strip-ref-cjk-spaces(it.body) } else { it.body }
    set par(first-line-indent: 0pt)
    if it.numbering == none {
      cap-body
    } else {
      let num = it.counter.display(it.numbering)
      let prefix = if supplement-lang == "ja" {
        [#it.supplement#num#it.separator]
      } else {
        [#it.supplement #num#it.separator]
      }
      let full = [#prefix#cap-body]
      layout(avail => {
        let pref-size = measure(prefix)
        let full-size = measure(full)
        if full-size.width <= avail.width and full-size.height <= pref-size.height * 1.4 {
          align(center, full)
        } else {
          grid(
            columns: (auto, 1fr),
            align: (left + top, left + top),
            prefix,
            cap-body,
          )
        }
      })
    }
  }

  show table.cell: it => {
    if lang == "ja" {
      let cleaned = _strip-ref-cjk-spaces(it.body)
      if cleaned == it.body { it } else { _rebuild-with-body(it, table.cell, cleaned) }
    } else {
      it
    }
  }

  show grid.cell: it => {
    if lang == "ja" {
      let cleaned = _strip-ref-cjk-spaces(it.body)
      if cleaned == it.body { it } else { _rebuild-with-body(it, grid.cell, cleaned) }
    } else {
      it
    }
  }

  if lang == "ja" {
    _strip-ref-cjk-spaces(body)
  } else {
    body
  }
}

// Suppress first-line indentation for the current paragraph
#let noindent = context {
  let indent = par.first-line-indent
  if type(indent) == dictionary {
    if indent.at("amount", default: 0pt) != 0pt {
      h(-indent.amount)
    }
  } else if type(indent) == length and indent != 0pt {
    h(-indent)
  }
}

// --- Internal Helpers for Block Equation Continuation Indentation ---
#let _counter-update-func = counter(heading).update(0).func()
#let _state-update-func = state("_noop", none).update(none).func()

#let _transparent-funcs = (
  metadata,
  _counter-update-func,
  _state-update-func,
)

#let _block-or-break-funcs = (
  parbreak,
  linebreak,
  pagebreak,
  colbreak,
  heading,
  figure,
  block,
  rect,
  square,
  ellipse,
  circle,
  polygon,
  curve,
  line,
  path,
  table,
  grid,
  stack,
  columns,
  list,
  list.item,
  enum,
  enum.item,
  terms,
  terms.item,
  v,
  align,
  pad,
  place,
  move,
  scale,
  rotate,
  skew,
  hide,
  bibliography,
  outline,
  par,
)

#let _eq-continuation-noindent = context {
  let indent = par.first-line-indent
  if type(indent) == dictionary and indent.at("all", default: false) and indent.at("amount", default: 0pt) != 0pt {
    h(-indent.amount)
  }
}

#let _walk-eq-indent(node, after-eq: false) = {
  let f = node.func()
  if f == _seq-func {
    let result = ()
    let state-after = after-eq
    for child in node.children {
      let (new-child, next-after) = _walk-eq-indent(child, after-eq: state-after)
      result.push(new-child)
      state-after = next-after
    }
    (result.join(), state-after)
  } else if f == _styled-func {
    let (new-child, next-after) = _walk-eq-indent(node.child, after-eq: after-eq)
    (_styled-func(new-child, node.styles), next-after)
  } else if f == math.equation and node.block {
    (node, true)
  } else if after-eq {
    if node == [ ] or f in _transparent-funcs {
      (node, true)
    } else if f in _block-or-break-funcs or (f == raw and node.block) {
      (node, false)
    } else {
      (_eq-continuation-noindent + node, false)
    }
  } else {
    (node, false)
  }
}

// Automatically suppress first-line indentation on lines immediately following a block equation
// when no blank line (parbreak) separates the equation and the continuation text.
#let suppress-eq-indent(body) = {
  let (transformed, _) = _walk-eq-indent(body, after-eq: false)
  transformed
}
