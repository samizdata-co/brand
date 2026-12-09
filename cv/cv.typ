// Nicu Calcea's CV in the SAMIZDATA identity.
//
// Facts come from /data/cv.json, colours from /_brand.yml, icons from icons/
// (see fetch-icons.py), and the choice of entries, links and Romanian text
// from cv.yml. Build with ./build.sh, or:
//   typst compile --root .. --font-path fonts --input lang=ro cv.typ

#let lang = sys.inputs.at("lang", default: "en")
#let data = json("/data/cv.json")
#let conf = yaml("cv.yml")
#let palette = yaml("/_brand.yml").color.palette
#let icons = json("icons/index.json")
#let t = conf.at(lang)
#let label = t.labels

#let colour = (
  surface: rgb(palette.surface-light),
  tile: rgb(palette.surface-container-light),
  ink: rgb(palette.ink-light),
  muted: rgb(palette.muted-light),
  accent: rgb(palette.accent-text-light),
  primary: rgb(palette.primary-light),
  rule: rgb(palette.surface-dim-light),
)
#let display = "Space Grotesk"
#let body = "Work Sans"

// ---- Data helpers -----------------------------------------------------------

// A field in the current language, falling back to the English value.
#let localised(base, extra, field) = {
  let ro = if extra == none { none } else { extra.at("ro", default: none) }
  if lang != "en" and ro != none and field in ro { ro.at(field) } else { base.at(field, default: none) }
}

#let place(value) = {
  if value == none or value == "" { return none }
  t.at("places", default: (:)).at(value, default: value)
}

#let month-year(value) = {
  if value == none or value == "" { return label.present }
  let parts = value.split("-")
  label.months.at(int(parts.at(1)) - 1) + " " + parts.at(0)
}

#let publishers = data.publications.map(p => p.at("publisher", default: none)).dedup()

#let byline-url(publisher) = {
  if publisher not in publishers {
    panic("cv.yml links to bylines in \"" + publisher + "\", which isn't a publisher in cv.json")
  }
  "https://nicu.md/work?publication=" + publisher.replace("&", "%26").replace("/", "%2F").replace(" ", "+")
}

#let resolve(target) = if target.contains("://") or target.starts-with("mailto:") { target } else { byline-url(target) }

// Turn a plain summary into content: link each configured phrase once and
// set publication names in italics wherever they appear.
#let enrich(text, links, italic) = {
  let marks = links.pairs().map(((phrase, target)) => (phrase, resolve(target)))
  for phrase in marks.map(m => m.at(0)) {
    if not text.contains(phrase) { panic("cv.yml links \"" + phrase + "\", which isn't in: " + text) }
  }
  marks += italic.map(phrase => (phrase, none))
  let out = []
  let rest = text
  while true {
    let best = none
    for mark in marks {
      let at = rest.position(mark.at(0))
      if at != none and (best == none or at < best.at(0)) { best = (at, mark) }
    }
    if best == none { break }
    let (at, (phrase, url)) = best
    out += rest.slice(0, at)
    if url == none { out += emph(phrase) } else {
      out += link(url, phrase)
      marks = marks.filter(m => m.at(0) != phrase)
    }
    rest = rest.slice(at + phrase.len())
  }
  out + rest
}

// The entries nicu.md shows: those marked featured, newest start first, and
// for the same start the current one first, then the later end.
#let featured(entries) = (
  entries
    .filter(e => e.at("featured", default: false) == true)
    .sorted(key: e => e.startDate + "|" + if e.endDate in (none, "") { "9999" } else { e.endDate })
    .rev()
)

// Every cv.yml role must match exactly one role in cv.json, to catch typos.
#for item in conf.work {
  let start = str(item.at("start", default: ""))
  let found = data.work.filter(w => w.name == item.name and w.startDate.starts-with(start))
  if found.len() != 1 { panic("cv.yml role \"" + item.name + "\" matches " + str(found.len()) + " roles in cv.json") }
}

// A role's links, display name and Romanian text from cv.yml, if any.
#let work-extra(role) = {
  let found = conf.work.filter(item => (
    item.name == role.name and role.startDate.starts-with(str(item.at("start", default: "")))
  ))
  let extra = if found.len() > 0 { found.first() } else { none }
  if lang != "en" and (extra == none or "summary" not in extra.at("ro", default: (:))) {
    panic("cv.json role \"" + role.name + "\" (" + role.startDate + ") has no " + lang + " summary in cv.yml")
  }
  extra
}

#let education-extra(entry) = {
  let found = conf.education.filter(e => (
    e.institution == entry.institution and entry.startDate.starts-with(str(e.at("start", default: "")))
  ))
  if found.len() > 0 { found.first() } else { none }
}

#let project(item) = {
  if type(item) == dictionary { return item }
  let found = (data.projects + data.volunteer.map(v => (name: v.organization, url: v.url))).filter(p => p.name == item)
  if found.len() == 0 { panic("cv.yml project \"" + item + "\" isn't in cv.json; give it a url") }
  found.first()
}

// The saved favicon for a URL's domain, or the briefcase, as on nicu.md.
#let favicon(url, size) = {
  let domain = if url == none { "" } else { url.split("://").last().split("/").first() }
  image("icons/" + icons.at(domain, default: "_fallback.svg"), width: size, height: size, fit: "contain")
}

// ---- Typography and building blocks ----------------------------------------

// Uppercase tracked "data label" voice.
#let data-label(content, size: 6.9pt, fill: colour.muted) = text(
  font: display, weight: 700, size: size, tracking: 0.12em, fill: fill, upper(content),
)

#let section(title) = block(above: 30pt, below: 18pt, sticky: true, grid(
  columns: (auto, 1fr),
  column-gutter: 10pt,
  align: horizon,
  data-label(title, size: 8.2pt, fill: colour.accent),
  line(length: 100%, stroke: 0.6pt + colour.rule),
))

#let tile-size = 8.5mm
#let gap = 4.5mm

// An entry: favicon tile, then name and position, a dates line, the summary.
#let entry(url, name, position, start, end, where, summary: none, stacked: false) = block(below: 19pt, grid(
  columns: (tile-size, 1fr),
  column-gutter: gap,
  box(width: tile-size, height: tile-size, fill: colour.tile, inset: 0.8mm, favicon(url, 100%)),
  {
    // Name, position and dates stay together and with the summary's start.
    block(sticky: true, below: 0pt, {
      block(below: 5pt, {
      text(font: display, weight: 700, size: 10.8pt, fill: colour.ink, name)
      if stacked {
        linebreak()
        text(size: 9.6pt, fill: colour.ink, emph(position))
      } else {
        text(size: 10.2pt, fill: colour.ink)[ — #emph(position)]
      }
    })
      data-label({
        month-year(start) + " – " + month-year(end)
        if where != none { "  ·  " + where }
      })
    })
    if summary != none {
      block(above: 8pt, summary)
    }
  },
))

// Separators never start a line: a no-break space ties each dot to the item before it.
#let dotted(items) = items.map(i => box(i)).join(text(fill: colour.accent)[~#sym.dot.c ])

#let side-block(title, content) = block(breakable: false, {
  block(below: 9pt, data-label(title, size: 7.4pt, fill: colour.accent))
  content
})

// ---- Document ---------------------------------------------------------------

#let basics = data.basics
#set document(title: basics.name + " — CV", author: basics.name)
#set text(font: body, size: 9pt, fill: colour.muted, lang: lang, hyphenate: false, fallback: false)
#set par(leading: 0.78em, spacing: 1em, justify: false)
#show link: it => underline(offset: 1.8pt, stroke: 0.5pt + colour.accent, text(fill: colour.accent, weight: 500, it))

#set page(
  paper: "a4",
  margin: (top: 22mm, bottom: 20mm, x: 22mm),
  fill: colour.surface,
)

// Header: name and tagline, contact details on the right.
#grid(
  columns: (1fr, auto),
  column-gutter: 14mm,
  align: (left + bottom, right + bottom),
  {
    // A small bar in the identity's raspberry, echoing the mark's middle bar.
    block(below: 11pt, rect(width: 14mm, height: 2.6pt, fill: colour.primary))
    block(below: 12pt, text(font: display, weight: 700, size: 34pt, tracking: -0.04em, fill: colour.ink, basics.name))
    block(width: 100%, par(leading: 0.62em, text(size: 10.6pt, weight: 500, fill: colour.ink, t.tagline)))
  },
  {
    set par(leading: 0.7em, spacing: 0.7em)
    set text(size: 8.6pt)
    t.location
    linebreak()
    for phone in conf.contact.phones {
      text(fill: colour.ink, phone)
      linebreak()
    }
    link(conf.contact.web, conf.contact.web.replace("https://", "").trim("/"))
    linebreak()
    link("mailto:" + conf.contact.email, conf.contact.email)
  },
)

#section(label.experience)
#for role in featured(data.work) {
  let item = work-extra(role)
  let item = if item == none { (:) } else { item }
  let links = if lang == "en" { item.at("links", default: (:)) } else {
    item.at("ro", default: (:)).at("links", default: (:))
  }
  entry(
    role.url,
    item.at("title", default: role.name),
    localised(role, item, "position"),
    role.startDate,
    role.endDate,
    place(role.at("location", default: none)),
    summary: enrich(localised(role, item, "summary"), links, t.italic),
  )
}

#section(label.education)
#grid(columns: (1fr, 1fr), column-gutter: 9mm, row-gutter: 19pt, ..featured(data.education).map(school => {
  let extra = education-extra(school)
  entry(
    school.url,
    localised(school, extra, "institution"),
    localised(school, extra, "area") + " (" + localised(school, extra, "studyType") + ")",
    school.startDate,
    school.endDate,
    place(school.at("location", default: none)),
    stacked: true,
  )
}))

#block(above: 26pt, below: 20pt, line(length: 100%, stroke: 0.6pt + colour.rule))
#let languages = {
  set par(spacing: 7pt)
  for l in data.languages [
    #text(fill: colour.ink, t.at("languages", default: (:)).at(l.language, default: l.language)) #text(size: 7.6pt)[· #t.at("fluency", default: (:)).at(l.fluency, default: lower(l.fluency))]

  ]
}
#grid(
  columns: (1fr, 1fr, 1fr),
  column-gutter: 9mm,
  row-gutter: 20pt,
  side-block(label.bylines, dotted(conf.bylines.map(p => link(byline-url(p), p)))),
  side-block(label.projects, dotted(conf.projects.map(project).map(p => link(p.url, p.name)))),
  side-block(label.skills, dotted(conf.skills)),
  grid.cell(colspan: 2, side-block(label.certificates, dotted(data.certificates.map(c => {
    link(c.url, c.name)
    text(size: 7.6pt)[ (#c.issuer)]
  })))),
  side-block(label.languages, languages),
)
