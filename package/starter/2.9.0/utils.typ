// utils.typ

// --- External Packages (Private Imports — Wrapped Below) ---
#import "@preview/unify:0.8.1": num as _unify-num, qty as _unify-qty, unit as _unify-unit
#import "@preview/whalogen:0.3.0": ce as _whalogen-ce
#import "@preview/showybox:2.0.4": showybox as _showybox
#import "fonts.typ": *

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
  type(node) == std.content and node.func() == cite and node.at("form", default: "normal") != none
}

#let _is-inline-code(node) = {
  type(node) == std.content and node.func() == raw and not node.at("block", default: false) and not (
    node.at("lang", default: none) == "typc" and node.text.match(regex("^<.+>$")) != none
  )
}

#let _tight-cite = state("__starter_tight_cite", false)

// Keep LaTeX-like 0.25em spacing around bibliography citations (@key), whose targets are not queryable labels
// (suppressed when using superscript citation styles such as sup-bracket / aip)
#let _ref-cjk-gap(target, tight-cite: false) = context {
  if not tight-cite and query(target).len() == 0 {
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

// Normalize Japanese boundary spacing around @ref, source newlines, inline code, and inline math/units/chemicals
#let _strip-ref-cjk-spaces(node, tight-cite: false) = {
  if type(node) != std.content { return node }
  let f = node.func()
  if f == _styled-func {
    let nc = _strip-ref-cjk-spaces(node.child, tight-cite: tight-cite)
    if nc == node.child { node } else { _styled-func(nc, node.styles) }
  } else if f == _seq-func {
    let raw-children = node.children
    let children = raw-children.map(c => _strip-ref-cjk-spaces(c, tight-cite: tight-cite))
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
            replacement = _ref-cjk-gap(prev.target, tight-cite: tight-cite)
          } else if nt != none and nt.match(_starts-cjk-re) != none {
            replacement = none
          }
        }
        if replacement == cur and _is-normal-ref(next) and prev != none {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            replacement = _ref-cjk-gap(next.target, tight-cite: tight-cite)
          } else if pt != none and pt.match(_ends-cjk-re) != none {
            replacement = none
          }
        }
        if replacement == cur and prev != none and next != none and prev.func() == text and next.func() == text {
          if prev.text.match(_ends-cjk-re) != none and next.text.match(_starts-cjk-re) != none {
            replacement = none
          }
        }
        if replacement == cur and _is-cite(prev) and next != none {
          let nt = _first-text(next)
          if tight-cite and nt != none and nt.match(_starts-cjk-re) != none {
            replacement = none
          } else if nt != none and nt.match(_starts-cjk-word-re) != none {
            replacement = _math-cjk-gap
          } else if nt != none and nt.match(_starts-cjk-punct-re) != none {
            replacement = none
          }
        }
        if replacement == cur and _is-cite(next) and prev != none {
          let pt = _last-text(prev)
          if tight-cite and pt != none and pt.match(_ends-cjk-re) != none {
            replacement = none
          } else if pt != none and pt.match(_ends-cjk-word-re) != none {
            replacement = _math-cjk-gap
          } else if pt != none and pt.match(_ends-cjk-punct-re) != none {
            replacement = none
          }
        }
        if replacement == cur and (_is-inline-math(prev) or _is-inline-code(prev)) and next != none {
          let nt = _first-text(next)
          if nt != none and nt.match(_starts-cjk-word-re) != none {
            replacement = _math-cjk-gap
          } else if nt != none and nt.match(_starts-cjk-punct-re) != none {
            replacement = none
          }
        }
        if replacement == cur and (_is-inline-math(next) or _is-inline-code(next)) and prev != none {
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
        if _is-inline-math(prev) or _is-inline-code(prev) or (not tight-cite and _is-cite(prev)) {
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
            out.push(_ref-cjk-gap(prev.target, tight-cite: tight-cite))
            changed = true
          }
        } else if (_is-inline-math(cur) or _is-inline-code(cur) or (not tight-cite and _is-cite(cur))) and prev != none and prev != [ ] and prev != _math-cjk-gap {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            out.push(_math-cjk-gap)
            changed = true
          }
        } else if _is-normal-ref(cur) and prev != none and prev != [ ] and prev != _math-cjk-gap {
          let pt = _last-text(prev)
          if pt != none and pt.match(_ends-cjk-word-re) != none {
            out.push(_ref-cjk-gap(cur.target, tight-cite: tight-cite))
            changed = true
          }
        }
        out.push(cur)
      }
    }
    if changed { out.join() } else { node }
  } else if f in (list.item, footnote, quote, strong, emph, underline, strike, overline, highlight, heading) {
    let cleaned = _strip-ref-cjk-spaces(node.body, tight-cite: tight-cite)
    if cleaned == node.body { node } else { _rebuild-with-body(node, f, cleaned) }
  } else if f == enum.item {
    let cleaned = _strip-ref-cjk-spaces(node.body, tight-cite: tight-cite)
    if cleaned == node.body {
      node
    } else if node.at("number", default: auto) != auto {
      enum.item(node.number, cleaned)
    } else {
      enum.item(cleaned)
    }
  } else if f == terms.item {
    let ct = _strip-ref-cjk-spaces(node.term, tight-cite: tight-cite)
    let cd = _strip-ref-cjk-spaces(node.description, tight-cite: tight-cite)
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
  let tight = _tight-cite.get()
  let content-body = if text.lang == "ja" { _strip-ref-cjk-spaces(body, tight-cite: tight) } else { body }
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
  let tight = _tight-cite.get()
  let content-body = if text.lang == "ja" { _strip-ref-cjk-spaces(body, tight-cite: tight) } else { body }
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
  let tight = _tight-cite.get()
  let clean = it => if text.lang == "ja" { _strip-ref-cjk-spaces(it, tight-cite: tight) } else { it }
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

// --- Shared Template States, Appendix Mode, Captions & Academic Styling ---
#let in-appendix = state("thesis-in-appendix", false)
#let _in-outline = state("__starter_in_outline", false)
#let _float-placement = state("__starter_float_placement", auto)
#let _thesis-lang = state("__starter_thesis_lang", "ja")
#let _ja-run-pattern = "[\u{2014}\u{2015}\u{2026}\u{3000}-\u{30FF}\u{3400}-\u{4DBF}\u{4E00}-\u{9FFF}\u{F900}-\u{FAFF}\u{FF01}-\u{FF60}]+"
#let _ja-run-re = regex(_ja-run-pattern)

// Switch to Appendix Mode (shared across thesis and report): Appendix A, A.1, Eq. (A.1), Fig. A.1
#let start-appendix() = {
  in-appendix.update(true)
  counter(heading).update(0)
  counter(math.equation).update(0)
  counter(figure.where(kind: image)).update(0)
  counter(figure.where(kind: table)).update(0)
}

// Dual caption helper: displays `short` inside TOC/LOF/LOT and `long` in the document body
#let flex-caption(short, long) = context {
  if _in-outline.get() { short } else { long }
}

// --- Academic Styling Helpers (Tables, Lists, Footnotes, Code, Quotes, Links, Line Numbers) ---
#let _tbl-sentinel = (x, y) => none
#let _tbl-style = state("__starter_table_style", "booktabs")

#let _link-ref-color = rgb("#1B4965")
#let _link-cite-color = rgb("#1E6049")
#let _link-url-color = rgb("#1D4ED8")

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

#let _resolve-float-placement(val) = {
  if val in ("auto", auto) {
    auto
  } else if val in ("top", top) {
    top
  } else if val in ("bottom", bottom) {
    bottom
  } else if val in (none, false, "none") {
    none
  } else {
    panic("Invalid float-figures: " + repr(val) + ". Expected \"auto\", \"top\", \"bottom\", or none.")
  }
}

// Toggle page-breakability per table (default table-breakable: false + float-figures: none keeps tables intact inline; inherits float-figures placement when breakable is false, or pass true for longtable splitting)
#let with-table-break(breakable, placement: auto, body) = {
  if breakable {
    show figure.where(kind: table): set block(breakable: true)
    show figure.where(kind: table): set figure(placement: none)
    body
  } else {
    context {
      let resolved-pl = if placement == auto { _float-placement.get() } else { _resolve-float-placement(placement) }
      show figure.where(kind: table): set block(breakable: false)
      show figure.where(kind: table): set figure(placement: resolved-pl)
      body
    }
  }
}

#let _build-physics-csl(superscript: false) = {
  let cite-layout = if superscript {
    "<layout vertical-align=\"sup\" prefix=\"[\" suffix=\"]\" delimiter=\",\">"
  } else {
    "<layout prefix=\"[\" suffix=\"]\" delimiter=\", \">"
  }
  bytes("<?xml version=\"1.0\" encoding=\"utf-8\"?>
<style xmlns=\"http://purl.org/net/xbiblio/csl\" class=\"in-text\" version=\"1.0\" demote-non-dropping-particle=\"sort-only\" default-locale=\"en-US\">
  <info>
    <title>Physics (APS/JPSJ-aligned)</title>
    <id>http://typst.local/physics</id>
    <updated>2026-12-14T00:00:00+00:00</updated>
  </info>
  <macro name=\"author\">
    <names variable=\"author\">
      <name and=\"text\" initialize-with=\". \" delimiter=\", \" delimiter-precedes-last=\"contextual\"/>
      <substitute>
        <names variable=\"editor\"/>
        <text variable=\"authority\"/>
        <text variable=\"publisher\"/>
      </substitute>
    </names>
  </macro>
  <macro name=\"editor\">
    <names variable=\"editor\">
      <label form=\"verb\" text-case=\"lowercase\" suffix=\" \"/>
      <name and=\"text\" initialize-with=\". \" delimiter=\", \" delimiter-precedes-last=\"contextual\"/>
    </names>
  </macro>
  <macro name=\"edition\">
    <choose>
      <if is-numeric=\"edition\">
        <group delimiter=\" \">
          <number variable=\"edition\" form=\"ordinal\"/>
          <text term=\"edition\" form=\"short\"/>
        </group>
      </if>
      <else>
        <text variable=\"edition\"/>
      </else>
    </choose>
  </macro>
  <macro name=\"year\">
    <date variable=\"issued\">
      <date-part name=\"year\"/>
    </date>
  </macro>
  <macro name=\"publisher-year\">
    <group prefix=\"(\" suffix=\")\" delimiter=\", \">
      <text variable=\"publisher\"/>
      <text variable=\"publisher-place\"/>
      <text macro=\"year\"/>
    </group>
  </macro>
  <macro name=\"authority-or-publisher\">
    <choose>
      <if variable=\"authority\">
        <text variable=\"authority\"/>
      </if>
      <else>
        <text variable=\"publisher\"/>
      </else>
    </choose>
  </macro>
  <citation collapse=\"citation-number\">
    <sort><key variable=\"citation-number\"/></sort>
    " + cite-layout + "
      <text variable=\"citation-number\"/>
    </layout>
  </citation>
  <bibliography entry-spacing=\"0\" second-field-align=\"flush\">
    <layout suffix=\".\">
      <text variable=\"citation-number\" prefix=\"[\" suffix=\"]\"/>
      <text macro=\"author\" suffix=\", \"/>
      <choose>
        <if type=\"article-journal\">
          <group delimiter=\", \">
            <text variable=\"title\"/>
            <group delimiter=\" \">
              <text variable=\"container-title\" form=\"short\"/>
              <group delimiter=\", \">
                <text variable=\"volume\" font-weight=\"bold\"/>
                <text variable=\"page-first\"/>
              </group>
              <text macro=\"year\" prefix=\"(\" suffix=\")\"/>
            </group>
          </group>
        </if>
        <else-if type=\"thesis\">
          <group delimiter=\" \">
            <group delimiter=\", \">
              <text variable=\"title\"/>
              <text variable=\"genre\"/>
              <text macro=\"authority-or-publisher\"/>
            </group>
            <text macro=\"year\" prefix=\"(\" suffix=\")\"/>
          </group>
        </else-if>
        <else-if type=\"book\">
          <group delimiter=\" \">
            <group delimiter=\", \">
              <text variable=\"title\" font-style=\"italic\"/>
              <text macro=\"edition\"/>
            </group>
            <text macro=\"publisher-year\"/>
          </group>
        </else-if>
        <else-if type=\"chapter paper-conference\" match=\"any\">
          <group delimiter=\", \">
            <text variable=\"title\"/>
            <group delimiter=\" \">
              <text term=\"in\"/>
              <group delimiter=\", \">
                <text variable=\"container-title\" font-style=\"italic\"/>
                <text macro=\"editor\"/>
              </group>
              <group prefix=\"(\" suffix=\")\" delimiter=\", \">
                <text macro=\"authority-or-publisher\"/>
                <text variable=\"publisher-place\"/>
                <text macro=\"year\"/>
              </group>
            </group>
            <group delimiter=\" \">
              <label variable=\"page\" form=\"short\"/>
              <text variable=\"page\"/>
            </group>
          </group>
        </else-if>
        <else-if type=\"report\">
          <group delimiter=\" \">
            <group delimiter=\", \">
              <text variable=\"title\"/>
              <group delimiter=\" \">
                <text variable=\"genre\"/>
                <text variable=\"number\"/>
              </group>
              <text macro=\"authority-or-publisher\"/>
            </group>
            <text macro=\"year\" prefix=\"(\" suffix=\")\"/>
          </group>
        </else-if>
        <else-if type=\"webpage post-weblog\" match=\"any\">
          <group delimiter=\", \">
            <group delimiter=\" \">
              <text variable=\"title\"/>
              <text macro=\"year\" prefix=\"(\" suffix=\")\"/>
            </group>
            <text variable=\"URL\"/>
          </group>
        </else-if>
        <else>
          <group delimiter=\", \">
            <group delimiter=\" \">
              <text variable=\"title\"/>
              <group prefix=\"(\" suffix=\")\" delimiter=\", \">
                <text variable=\"publisher\"/>
                <text macro=\"year\"/>
              </group>
            </group>
            <text variable=\"URL\"/>
            <text variable=\"note\"/>
          </group>
        </else>
      </choose>
    </layout>
  </bibliography>
</style>")
}

#let _physics-csl = _build-physics-csl(superscript: false)
#let _sup-bracket-csl = _build-physics-csl(superscript: true)

#let _resolve-cite-style(style) = {
  if style == "physics" {
    _physics-csl
  } else if style == "aps" {
    "american-physics-society"
  } else if style == "aip" {
    "american-institute-of-physics"
  } else if style == "sup-bracket" {
    _sup-bracket-csl
  } else {
    style
  }
}

#let _bib-in-link = state("__starter_bib_in_link", false)

// Apply physics-grade bibliography typography, CJK/EN localization, and optional sub/superscripts
#let _apply-bibliography-styling(
  lang: "ja",
  bib-heading-size: none,
  font-size: 9.5pt,
  emph-font: auto,
  body,
) = {
  show bibliography: set text(lang: "en", region: none, ..if font-size != none { (size: font-size) } else { (:) })
  let body = if font-size != none {
    show bibliography: set par(leading: 0.65em, spacing: 0.65em, first-line-indent: 0pt)
    body
  } else {
    body
  }
  show bibliography: it => {
    show heading: set text(
      lang: lang,
      region: if lang == "ja" { "jp" } else { none },
      ..if bib-heading-size != none { (size: bib-heading-size) } else { (:) },
    )
    let body-it = if emph-font != none {
      let ef = if emph-font == auto { _report-font-family(lang) } else { emph-font }
      show emph: set text(font: ef, weight: "regular")
      it
    } else {
      it
    }
    show grid: set grid(row-gutter: 0.55em, column-gutter: 0.55em)
    show link: lk => {
      _bib-in-link.update(true)
      lk
      _bib-in-link.update(false)
    }
    // Order: general fallback first, then sub/superscripts (skipping URLs), then CJK-specific rules
    show "Doctoral dissertation": "Ph.D. thesis"
    show regex("([A-Za-z)\\]])_([0-9]+[+-]?)"): m => context if _bib-in-link.get() { m } else {
      let parts = m.text.split("_")
      [#parts.at(0)#sub(parts.at(1))]
    }
    show regex("\\^([0-9]+[+-]?|[+-])"): m => context if _bib-in-link.get() { m } else {
      super(m.text.slice(1))
    }
    show regex("_\\{([^}]+)\\}"): m => context if _bib-in-link.get() { m } else {
      sub(m.text.slice(2, -1))
    }
    show regex("\\^\\{([^}]+)\\}"): m => context if _bib-in-link.get() { m } else {
      super(m.text.slice(2, -1))
    }
    show regex("<sub>([^<]+)</sub>"): m => context if _bib-in-link.get() { m } else {
      sub(m.text.slice(5, -6))
    }
    show regex("<sup>([^<]+)</sup>"): m => context if _bib-in-link.get() { m } else {
      super(m.text.slice(5, -6))
    }
    show regex("\\\\(?:mathrm|text)\\{([^}]+)\\}"): m => context if _bib-in-link.get() { m } else {
      m.text.replace(regex("^\\\\(?:mathrm|text)\\{"), "").slice(0, -1)
    }
    show regex("\\\\url\\{([^}]+)\\}"): m => {
      let url-str = m.text.slice(5, -1)
      link(url-str, url-str)
    }
    show regex(_ja-run-pattern + "[, ”]*Doctoral dissertation"): m => m.text.replace("Doctoral dissertation", "博士論文")
    show regex("Doctoral dissertation, " + _ja-run-pattern): m => m.text.replace("Doctoral dissertation", "博士論文")
    show regex(_ja-run-pattern + "[, ”]*Master's thesis"): m => m.text.replace("Master's thesis", "修士論文")
    show regex("Master's thesis, " + _ja-run-pattern): m => m.text.replace("Master's thesis", "修士論文")
    show regex(_ja-run-pattern + ",? and " + _ja-run-pattern): m => m.text.replace(regex(",? and "), ", ")
    show regex("版\\s*ed\\."): "版"
    body-it
  }
  body
}

#let _is-sup-cite-style(style) = {
  style in ("sup-bracket", "aip", "american-institute-of-physics", "nature")
}

// Include uncited bibliography entries without rendering in-text citation markers (LaTeX \nocite equivalent)
#let nocite(..keys) = {
  for raw-key in keys.pos() {
    let items = if type(raw-key) == array { raw-key } else { (raw-key,) }
    for k in items {
      let lbl = if type(k) == label {
        k
      } else if type(k) == str {
        label(k)
      } else {
        panic("Invalid nocite key: " + repr(k) + ". Expected a label (e.g., <key>) or string (e.g., \"key\").")
      }
      cite(lbl, form: none)
    }
  }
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

#let _resolve-caption-style(style) = {
  if style in ("mincho", "gothic", "colon") {
    style
  } else {
    panic("Invalid caption-style: " + repr(style) + ". Expected \"mincho\", \"gothic\", or \"colon\".")
  }
}

#let _resolve-strong-font(style) = {
  if style in ("gothic", "mincho") {
    style
  } else {
    panic("Invalid strong-font: " + repr(style) + ". Expected \"gothic\" or \"mincho\".")
  }
}

#let _resolve-line-step(line-numbers) = {
  if line-numbers == false or line-numbers == none or line-numbers == 0 {
    none
  } else if line-numbers == true {
    5
  } else if type(line-numbers) == int and line-numbers > 0 {
    line-numbers
  } else {
    panic("Invalid line-numbers: " + repr(line-numbers) + ". Expected false, true, or a positive integer.")
  }
}

#let _apply-academic-styling(
  lang: "ja",
  ja-scale: 0.94,
  table-style: "booktabs",
  table-breakable: false,
  float-figures: none,
  footnote-style: auto,
  strong-font: "gothic",
  color-links: false,
  line-numbers: false,
  bib-heading-size: 15.12pt,
  is-thesis: false,
  has-report-title: false,
  body,
) = {
  let resolved-tbl = _resolve-table-style(table-style)
  let resolved-fn = _resolve-footnote-style(footnote-style, lang)
  let resolved-float = _resolve-float-placement(float-figures)
  let resolved-strong = _resolve-strong-font(strong-font)
  let line-step = _resolve-line-step(line-numbers)
  _tbl-style.update(resolved-tbl)
  _float-placement.update(resolved-float)

  // Tables: disable paragraph justification/indent inside cells and apply breakable physics rule presets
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
      let top-w = if st == "aps" { 0.45pt + black } else { 1.0pt + black }
      let cols-val = fields.at("columns", default: 1)
      let ncols = if type(cols-val) == int { cols-val } else if type(cols-val) == array { cols-val.len() } else { 1 }
      let has-hdr = children.any(c => c.func() == table.header)
      let has-ftr = children.any(c => c.func() == table.footer)
      let has-trailing-hline = children.len() > 0 and children.last().func() == table.hline

      if has-hdr {
        let updated = children.map(c => {
          if c.func() == table.header {
            let hf = c.fields()
            let hc = hf.remove("children", default: ())
            if "repeat" not in hf { hf.repeat = true }
            let need-top = hc.len() == 0 or hc.first().func() != table.hline
            let need-mid = hc.len() == 0 or hc.last().func() != table.hline
            let top-elems = if not need-top {
              ()
            } else if st == "aps" {
              (table.hline(stroke: top-w), table.cell(colspan: ncols, inset: (y: 0.7pt), none), table.hline(stroke: top-w))
            } else {
              (table.hline(stroke: top-w),)
            }
            let mid-elems = if need-mid { (table.hline(stroke: mid),) } else { () }
            table.header(..hf, ..top-elems, ..hc, ..mid-elems)
          } else {
            c
          }
        })
        let bot-elems = if has-ftr or has-trailing-hline {
          ()
        } else if st == "aps" {
          (table.footer(repeat: false, table.hline(stroke: top-w), table.cell(colspan: ncols, inset: (y: 0.7pt), none), table.hline(stroke: top-w)),)
        } else {
          (table.footer(repeat: false, table.hline(stroke: top-w)),)
        }
        table(..fields, stroke: none, ..updated, ..bot-elems)
      } else if st == "aps" {
        let inner = table(..fields, stroke: (x, y) => if y == 0 { (bottom: mid) } else { none }, ..children)
        block(
          stroke: (top: top-w, bottom: top-w),
          inset: (y: 1.4pt),
          block(stroke: (top: top-w, bottom: top-w), inner),
        )
      } else {
        let bot-elems = if has-ftr or has-trailing-hline {
          ()
        } else {
          (table.footer(repeat: false, table.hline(stroke: top-w)),)
        }
        table(
          ..fields,
          stroke: (x, y) => if y == 0 { (bottom: mid) } else { none },
          table.hline(y: 0, stroke: top-w),
          ..children,
          ..bot-elems,
        )
      }
    }
    if lbl != none { [#rendered#lbl] } else { rendered }
  }

  // Figures & captions: float placement for image/code figures, selectable breakability & float linkage for tables
  // Prevent auto-floats from jumping above chapter headings (thesis) or same-page sections / title (report)
  set figure(gap: 0.8em)
  show figure.where(kind: image): set figure(placement: resolved-float)
  show figure.where(kind: raw): set figure(placement: resolved-float)
  show figure.where(kind: table): set block(breakable: table-breakable)
  show figure.where(kind: table): set figure(placement: if table-breakable { none } else { resolved-float })
  show figure: it => context {
    if it.placement == auto {
      let p = here().page()
      let prior-h1 = query(heading.where(level: 1).before(here()))
      let same-page-h1 = prior-h1.len() > 0 and prior-h1.last().location().page() == p
      let guard = if is-thesis {
        query(heading.where(level: 1)).any(h => h.location().page() == p)
      } else {
        (has-report-title and p == 1) or same-page-h1
      }
      if guard {
        place(center + bottom, float: true, clearance: 1.6em, {
          set figure(placement: none)
          it
        })
      } else {
        it
      }
    } else {
      it
    }
  }
  show figure: set block(above: 1.6em, below: 1.6em)
  show figure.caption: set text(size: 9.5pt)
  show figure.caption: set par(leading: 0.65em, justify: false)

  // Track outline scope for #flex-caption(short, long)
  show outline: it => {
    _in-outline.update(true)
    it
    _in-outline.update(false)
  }

  // Lists, enums & terms: clean 0.5em indent
  set list(indent: 0.5em, body-indent: 0.5em)
  set enum(indent: 0.5em, body-indent: 0.5em)
  set terms(indent: 0.5em, hanging-indent: 1.5em, separator: h(0.8em), spacing: 0.65em)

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
  let raw-fonts = _raw-font-family(lang)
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

  // Hyperlink & citation colors (optional for digital reading PDFs)
  let body = if color-links {
    show link: it => if type(it.dest) == str { text(fill: _link-url-color, it) } else { it }
    show cite: it => if it.form == none { it } else { text(fill: _link-cite-color, it) }
    body
  } else {
    body
  }

  // Line numbers for review / draft annotation
  let body = if line-step != none {
    set par.line(
      numbering: n => if calc.rem(n, line-step) == 0 {
        text(size: 7.5pt, fill: luma(140))[#n]
      } else {
        none
      },
      number-clearance: 10pt,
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

  // Japanese emphasis (*strong* / _emph_): keep math font intact, avoid broken faux-italic Mincho
  let body = if lang == "ja" {
    let gothic = _report-gothic-font-family(lang)
    let math-f = _report-math-font-family(lang)
    show emph: it => {
      show math.equation: set text(font: math-f)
      set text(font: gothic, weight: "regular")
      it
    }
    let body = if resolved-strong == "gothic" {
      show strong: it => {
        show math.equation: set text(font: math-f)
        set text(font: gothic, weight: "bold")
        it
      }
      body
    } else {
      body
    }
    if ja-scale != 1.0 {
      let top-e = calc.round(0.88 / ja-scale, digits: 4) * 1em
      let bot-e = calc.round(-0.12 / ja-scale, digits: 4) * 1em
      let inv-scale = calc.round(1.0 / ja-scale, digits: 4) * 1em
      show _ja-run-re: set text(size: ja-scale * 1em, top-edge: top-e, bottom-edge: bot-e)
      show raw: it => {
        show _ja-run-re: set text(size: inv-scale, top-edge: "bounds", bottom-edge: "bounds")
        it
      }
      body
    } else {
      body
    }
  } else {
    body
  }

  _apply-bibliography-styling(
    lang: lang,
    bib-heading-size: bib-heading-size,
    font-size: 9.5pt,
    emph-font: auto,
    body,
  )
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
  caption-style: "mincho",
  cite-style: "ieee",
  color-links: false,
  heading-font-family: none,
  body,
) = {
  let resolved-cap = _resolve-caption-style(caption-style)
  let tight-cite = _is-sup-cite-style(cite-style)
  _tight-cite.update(tight-cite)
  show: _apply-punctuation.with(punctuation)

  let _paint-ref(content) = if color-links { text(fill: _link-ref-color, content) } else { content }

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
    let out = if supp in ([], none) {
      link(loc, [#num-str])
    } else if (supplement-lang == "ja" and it.supplement == auto) or supp in ([式], "式") {
      link(loc, [#supp#num-str])
    } else {
      link(loc, [#supp~#num-str])
    }
    _paint-ref(out)
  }

  show ref: it => {
    if it.form != "normal" { return it }
    let el = it.element
    if el == none {
      return if color-links { text(fill: _link-cite-color, it) } else { it }
    }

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
      let out = if supp in ([], none) {
        link(loc, [#num-str])
      } else if (supplement-lang == "ja" and it.supplement == auto) or supp in ([図], [表], "図", "表") {
        link(loc, [#supp#num-str])
      } else {
        link(loc, [#supp~#num-str])
      }
      _paint-ref(out)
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

      let out = if (is-thesis or app) and el.level == 1 {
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
          if app {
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
      _paint-ref(out)
    } else {
      it
    }
  }

  let cap-gothic = if heading-font-family != none { heading-font-family } else { _report-gothic-font-family(lang) }
  show figure.caption: it => context {
    let cap-body = if lang == "ja" { _strip-ref-cjk-spaces(it.body, tight-cite: tight-cite) } else { it.body }
    set par(first-line-indent: 0pt, justify: false)
    if it.numbering == none {
      cap-body
    } else {
      let num = it.counter.display(it.numbering)
      let label-part = if supplement-lang == "ja" {
        [#it.supplement#num]
      } else {
        [#it.supplement #num]
      }
      let prefix = if resolved-cap == "colon" {
        if supplement-lang == "ja" { [#label-part#it.separator] } else { [#label-part#it.separator] }
      } else if resolved-cap == "gothic" {
        if supplement-lang == "ja" {
          [#text(font: cap-gothic, weight: "bold", label-part)#h(1em)]
        } else {
          [#text(font: cap-gothic, weight: "bold")[#label-part:]#h(0.5em)]
        }
      } else {
        if supplement-lang == "ja" {
          [#label-part#h(1em)]
        } else {
          [#label-part:#h(0.5em)]
        }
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
      let cleaned = _strip-ref-cjk-spaces(it.body, tight-cite: tight-cite)
      if cleaned == it.body { it } else { _rebuild-with-body(it, table.cell, cleaned) }
    } else {
      it
    }
  }

  show grid.cell: it => {
    if lang == "ja" {
      let cleaned = _strip-ref-cjk-spaces(it.body, tight-cite: tight-cite)
      if cleaned == it.body { it } else { _rebuild-with-body(it, grid.cell, cleaned) }
    } else {
      it
    }
  }

  if lang == "ja" {
    _strip-ref-cjk-spaces(body, tight-cite: tight-cite)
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
  if type(node) != std.content {
    return (node, false)
  }
  let f = node.func()
  if f == _seq-func {
    let result = ()
    let state-after = after-eq
    for child in node.children {
      let (new-child, next-after) = _walk-eq-indent(child, after-eq: state-after)
      result.push(new-child)
      state-after = next-after
    }
    (result.join(default: []), state-after)
  } else if f == _styled-func {
    let (new-child, next-after) = _walk-eq-indent(node.child, after-eq: after-eq)
    (_styled-func(new-child, node.styles), next-after)
  } else if (
    (f == math.equation and node.at("block", default: false))
      or (f == quote and node.at("block", default: false))
      or (f == raw and node.at("block", default: false))
  ) {
    (node, true)
  } else if f == list.item {
    let (new-body, _) = _walk-eq-indent(node.body, after-eq: false)
    let rebuilt = if new-body == node.body { node } else { _rebuild-with-body(node, list.item, new-body) }
    (rebuilt, true)
  } else if f == enum.item {
    let (new-body, _) = _walk-eq-indent(node.body, after-eq: false)
    let rebuilt = if new-body == node.body {
      node
    } else {
      let lbl = node.fields().at("label", default: none)
      let item = if node.at("number", default: auto) != auto {
        enum.item(node.number, new-body)
      } else {
        enum.item(new-body)
      }
      if lbl != none { [#item#lbl] } else { item }
    }
    (rebuilt, true)
  } else if f == terms.item {
    let (new-desc, _) = _walk-eq-indent(node.description, after-eq: false)
    let rebuilt = if new-desc == node.description {
      node
    } else {
      let lbl = node.fields().at("label", default: none)
      let item = terms.item(node.term, new-desc)
      if lbl != none { [#item#lbl] } else { item }
    }
    (rebuilt, true)
  } else if f in (list, enum, terms) {
    let fields = node.fields()
    let lbl = fields.remove("label", default: none)
    let children = fields.remove("children", default: ())
    let new-children = children.map(c => _walk-eq-indent(c, after-eq: false).at(0))
    let rebuilt = if new-children == children {
      node
    } else {
      let elem = f(..fields, ..new-children)
      if lbl != none { [#elem#lbl] } else { elem }
    }
    (rebuilt, true)
  } else if after-eq {
    if node == [ ] or f in _transparent-funcs {
      (node, true)
    } else if node == noindent or node == _eq-continuation-noindent or f in _block-or-break-funcs {
      (node, false)
    } else {
      (_eq-continuation-noindent + node, false)
    }
  } else {
    (node, false)
  }
}

// Automatically suppress first-line indentation on lines immediately following a display block
// (block equations, lists `-`/`+`/`/`, block quotes, or code blocks) when no blank line (`parbreak`) separates them.
#let suppress-eq-indent(body) = {
  let (transformed, _) = _walk-eq-indent(body, after-eq: false)
  transformed
}
