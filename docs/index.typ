// Chapter-based numbering for books with appendix support
#let equation-numbering = it => {
  let pattern = if state("appendix-state", none).get() != none { "(A.1)" } else { "(1.1)" }
  numbering(pattern, counter(heading).get().first(), it)
}
#let callout-numbering = it => {
  let pattern = if state("appendix-state", none).get() != none { "A.1" } else { "1.1" }
  numbering(pattern, counter(heading).get().first(), it)
}
#let subfloat-numbering(n-super, subfloat-idx) = {
  let chapter = counter(heading).get().first()
  let pattern = if state("appendix-state", none).get() != none { "A.1a" } else { "1.1a" }
  numbering(pattern, chapter, n-super, subfloat-idx)
}
// Theorem configuration for theorion
// Chapter-based numbering (H1 = chapters)
#let theorem-inherited-levels = 1

// Appendix-aware theorem numbering
#let theorem-numbering(loc) = {
  if state("appendix-state", none).at(loc) != none { "A.1" } else { "1.1" }
}

// Theorem render function
// Note: brand-color is not available at this point in template processing
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  block(
    width: 100%,
    inset: (left: 1em),
    stroke: (left: 2pt + black),
  )[
    #if full-title != "" and full-title != auto and full-title != none {
      strong[#full-title]
      linebreak()
    }
    #body
  ]
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)
        show figure.where(kind: kind): set figure(outlined: false)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}


// syntax highlighting functions from skylighting:
/* Function definitions for syntax highlighting generated by skylighting: */
#let EndLine() = raw("\n")
#let Skylighting(fill: none, number: false, start: 1, sourcelines) = {
   let blocks = []
   let lnum = start - 1
   let bgcolor = rgb("#f1f3f5")
   for ln in sourcelines {
     if number {
       lnum = lnum + 1
       blocks = blocks + box(width: if start + sourcelines.len() > 999 { 30pt } else { 24pt }, text(fill: rgb("#aaaaaa"), [ #lnum ]))
     }
     blocks = blocks + ln + EndLine()
   }
   block(fill: bgcolor, width: 100%, inset: 8pt, radius: 2pt, blocks)
}
#let AlertTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let AnnotationTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let AttributeTok(s) = text(fill: rgb("#657422"),raw(s))
#let BaseNTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let BuiltInTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let CharTok(s) = text(fill: rgb("#20794d"),raw(s))
#let CommentTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let CommentVarTok(s) = text(style: "italic",fill: rgb("#5e5e5e"),raw(s))
#let ConstantTok(s) = text(fill: rgb("#8f5902"),raw(s))
#let ControlFlowTok(s) = text(weight: "bold",fill: rgb("#003b4f"),raw(s))
#let DataTypeTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let DecValTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let DocumentationTok(s) = text(style: "italic",fill: rgb("#5e5e5e"),raw(s))
#let ErrorTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let ExtensionTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let FloatTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let FunctionTok(s) = text(fill: rgb("#4758ab"),raw(s))
#let ImportTok(s) = text(fill: rgb("#00769e"),raw(s))
#let InformationTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let KeywordTok(s) = text(weight: "bold",fill: rgb("#003b4f"),raw(s))
#let NormalTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let OperatorTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let OtherTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let PreprocessorTok(s) = text(fill: rgb("#ad0000"),raw(s))
#let RegionMarkerTok(s) = text(fill: rgb("#003b4f"),raw(s))
#let SpecialCharTok(s) = text(fill: rgb("#5e5e5e"),raw(s))
#let SpecialStringTok(s) = text(fill: rgb("#20794d"),raw(s))
#let StringTok(s) = text(fill: rgb("#20794d"),raw(s))
#let VariableTok(s) = text(fill: rgb("#111111"),raw(s))
#let VerbatimStringTok(s) = text(fill: rgb("#20794d"),raw(s))
#let WarningTok(s) = text(style: "italic",fill: rgb("#5e5e5e"),raw(s))



#let article(
  title: none,
  subtitle: none,
  authors: none,
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  lang: "en",
  region: "US",
  font: none,
  fontsize: 11pt,
  title-size: 1.5em,
  subtitle-size: 1.25em,
  heading-family: none,
  heading-weight: "bold",
  heading-style: "normal",
  heading-color: black,
  heading-line-height: 0.65em,
  mathfont: none,
  codefont: none,
  linestretch: 1,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  lof: false,
  lof-title: none,
  lot: false,
  lot-title: none,
  doc,
) = {
  // Set document metadata for PDF accessibility
  set document(title: title, keywords: keywords)
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()
  set par(
    justify: true,
    leading: linestretch * 0.65em
  )
  set text(lang: lang,
           region: region,
           size: fontsize)
  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none

  set heading(numbering: sectionnumbering)

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else {
      text(this)
    }
   }

  let has-title-block = title != none or (authors != none and authors != ()) or date != none or abstract != none
  if has-title-block {
    place(
      top,
      float: true,
      scope: "parent",
      clearance: 4mm,
      block(below: 1em, width: 100%)[

        #if title != none {
          align(center, block(inset: 2em)[
            #set par(leading: heading-line-height) if heading-line-height != none
            #set text(font: heading-family) if heading-family != none
            #set text(weight: heading-weight)
            #set text(style: heading-style) if heading-style != "normal"
            #set text(fill: heading-color) if heading-color != black

            #text(size: title-size)[#title #if thanks != none {
              footnote(thanks, numbering: "*")
              counter(footnote).update(n => n - 1)
            }]
            #(if subtitle != none {
              parbreak()
              text(size: subtitle-size)[#subtitle]
            })
          ])
        }

        #if authors != none and authors != () {
          let count = authors.len()
          let ncols = calc.min(count, 3)
          grid(
            columns: (1fr,) * ncols,
            row-gutter: 1.5em,
            ..authors.map(author =>
                align(center)[
                  #author.name \
                  #author.affiliation \
                  #author.email
                ]
            )
          )
        }

        #if date != none {
          align(center)[#block(inset: 1em)[
            #date
          ]]
        }

        #if abstract != none {
          block(inset: 2em)[
          #text(weight: "semibold")[#abstract-title] #h(1em) #abstract
          ]
        }
      ]
    )
  }

  if toc {
    let title = if toc_title == none {
      auto
    } else {
      toc_title
    }
    block(above: 0em, below: 2em)[
    #outline(
      title: title,
      depth: toc_depth,
      indent: toc_indent
    );
    ]
  }

  if lof {
    block(above: 0em, below: 2em)[
    #outline(title: lof-title, target: figure.where(kind: "quarto-float-fig"));
    ]
  }

  if lot {
    block(above: 0em, below: 2em)[
    #outline(title: lot-title, target: figure.where(kind: "quarto-float-tbl"));
    ]
  }

  doc
}

#set table(
  inset: 6pt,
  stroke: none
)
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 2.5cm,y: 2.5cm,),
  numbering: "1",
  columns: 1,
)
// Logo is handled by orange-book's cover page, not as a page background
// NOTE: marginalia.setup is called in typst-show.typ AFTER book.with()
// to ensure marginalia's margins override the book format's default margins
#import "@preview/orange-book:0.7.1": book, part, chapter, appendices

#show: book.with(
  title: [Socratic-DB],
  subtitle: [Tutor socratico per la progettazione di basi di dati relazionali],
  author: "Gionata Massi",
  date: "2026-12-23",
  lang: "it",
  main-color: brand-color.at("primary", default: blue),
  logo: {
    let logo-info = brand-logo.at("medium", default: none)
    if logo-info != none { image(logo-info.path, alt: logo-info.at("alt", default: none)) }
  },
  outline-depth: 3,
  supplement-chapter: "Capitolo",
)


// Reset Quarto's custom figure counters at each chapter (level-1 heading).
// Orange-book only resets kind:image and kind:table, but Quarto uses custom kinds.
// This list is generated dynamically from crossref.categories.
#show heading.where(level: 1): it => {
  counter(figure.where(kind: "quarto-float-fig")).update(0)
  counter(figure.where(kind: "quarto-float-tbl")).update(0)
  counter(figure.where(kind: "quarto-float-lst")).update(0)
  counter(figure.where(kind: "quarto-callout-Note")).update(0)
  counter(figure.where(kind: "quarto-callout-Warning")).update(0)
  counter(figure.where(kind: "quarto-callout-Caution")).update(0)
  counter(figure.where(kind: "quarto-callout-Tip")).update(0)
  counter(figure.where(kind: "quarto-callout-Important")).update(0)
  counter(math.equation).update(0)
  it
}

= Introduzione
<introduzione>
#strong[Sommario.]

Questo documento descrive una proposta di strumento e metodologia didattica basata sul metodo socratico, per aiutare gli studenti ad acquisire la capacità di progettare e implementare basi di dati relazionali, dall'analisi concettuale al modello relazionale. Il processo mira a condurre lo studente a produrre una base di dati completa, pertinente, minimale e intelligibile a partire da una descrizione testuale del problema. La costruzione della conoscenza procede come dialogo tra l'arte della domanda, affidata a modelli linguistici, e il rigore della struttura, verificato (quando presente) mediante controlli deterministici. Le abilità di modellazione e di programmazione sono oggetto di esercizio e feedback durante il percorso; la sperimentazione ne valuterà fattibilità, accettabilità e segnali di apprendimento sulla base delle interazioni con il sistema, trattate secondo le regole di protezione dei dati definite nel capitolo normativo (i dati pseudonimizzati restano dati personali).

#strong[Socratic-DB] è un ambiente di apprendimento assistito dall'Intelligenza Artificiale Generativa per la scuola secondaria di secondo grado.

#strong[Destinatari prioritari della sperimentazione presso l'Istituto proponente:] \ studenti dell'#strong[Istituto Tecnico Economico], indirizzo Amministrazione, Finanza e Marketing, articolazione #strong[Sistemi Informativi Aziendali (SIA / ITSI)].

Il percorso può essere adattato, limitando le fasi, anche a classi del Liceo Scientifico opzione Scienze Applicate (solo analisi e modellazione concettuale, senza SQL). Riferimenti ad altri indirizzi (es. ITIA) riguardano la #strong[trasferibilità] dell'esperienza ad altri contesti scolastici e universitari, non la popolazione iniziale di questa sperimentazione.

Il progetto nasce da un principio pedagogico chiaro: #strong[contrastare la delega cognitiva (#emph[cognitive offloading])] legata all'uso acritico degli strumenti di IA generativa. In questa proposta i modelli linguistici agiscono come #strong[tutor socratici]:

+ #strong[Mediazione maieutica affidata all'LLM]: domande, controesempi, livelli di aiuto L0--L4.
+ #strong[Verità tecnica], quando formalizzabile, affidata a controlli deterministici (introdotti progressivamente).
+ #strong[Valutazione] riservata al docente umano; verifica dell'apprendimento tramite #strong[prova di trasferimento su carta], senza dispositivi elettronici.

== Destinatari di questa documentazione
<destinatari-di-questa-documentazione>
- Progettisti della sperimentazione
- Dirigente scolastica
- Docenti di Informatica coinvolti
- DPO
- Amministratori Google Workspace for Education
- Personale e referenti del progetto #link("https://formazione.centropapagiovanni.it/health-school/")[Health School]
- Amministratori dell'infrastruttura informatica e dei servizi di rete

== Piani di verifica della sperimentazione
<piani-di-verifica-della-sperimentazione>
- #strong[Modello linguistico:] tenuta maieutica e rispetto dei livelli L0--L4.
- #strong[Infrastruttura:] progressione dall'avvio senza infrastruttura dedicata (Gemini + Classroom) a soluzioni on-premise e, solo in seguito, a stack più completi.
- #strong[Apprendimento:] pre-test, post-test, prova di trasferimento, questionari di esperienza e gradimento (disegno descrittivo, senza pretese causali: v. cap. 07).
- #strong[Sostenibilità e protocollo:] carico docente, adeguatezza delle fasi al contesto reale, trasferibilità delle buone pratiche.

== Come leggere questo documento
<come-leggere-questo-documento>
Il #strong[corpo principale] è pensato per essere leggibile anche da chi non ha competenze informatiche specialistiche (Dirigente scolastico, DPO, referenti organizzativi, docenti non tecnici). Contiene la pedagogia, il protocollo di sperimentazione, la privacy e la governance.

I #strong[dettagli di infrastruttura e implementazione] (architettura, formati di invio o conservazione dei dati, configurazione di Gem / Skill / Modelfile / Docker) sono raccolti in #strong[appendici tecniche] in calce, destinate a chi realizza o mantiene lo stack.

== Struttura del documento
<struttura-del-documento>
#strong[Corpo principale] (ordine di lettura consigliato, non numerico: letteratura e normativa precedono pedagogia, protocollo e sperimentazione)

- #link("01_stato_dell_arte.md")[Recensione della letteratura]
- #link("06_normativa_e_sicurezza.md")[Normativa rilevante per la sperimentazione]
- #link("02_quadro_pedagogico.md")[Quadro pedagogico]: destinatari (SIA prioritario; adattamento Liceo), prerequisiti, obiettivi, glossario, ruoli
- #link("03_protocollo_didattico.md")[Protocollo didattico]
- #link("07_sperimentazione.md")[Proposta di sperimentazione]: protocollo empirico, metriche, pre/post-test, questionari, criteri di successo, trasferibilità

#strong[Appendici tecniche] (lettura facoltativa per il pubblico non tecnico)

- #link("04_architettura_sistema.md")[Appendice A --- Architettura del sistema e prototipo tecnico]
- #link("05_formati_e_schemi.md")[Appendice B --- Formati, schemi e consegne strutturate]
- #link("08_appendice_realizzazione_tecnica.md")[Appendice C --- Realizzazione tecnica dei piloti (Gem, Skill, Modelfile)]

#strong[Bibliografia]

- #link("riferimenti.bib")[Bibliografia]

#quote(block: true)[
#strong[Nota di stato.] Il presente corpus documentale è, al momento, un #strong[unico insieme di testi in bozza], destinato a più lettori (progettisti, Dirigente scolastico, docenti, DPO, amministratori di piattaforma e di rete, referenti Health School). Eventuali versioni differenziate per destinatario potranno essere prodotte in seguito.
]

= Recensione della letteratura
<sec-stato-arte>
== Introduzione e contesto
<sec-introduzione-contesto>
L'introduzione dei modelli linguistici di grandi dimensioni (#emph[Large Language Models], LLM) nella didattica dell'informatica ha aperto nuove prospettive per la generazione di spiegazioni, l'esplorazione del codice e il feedback personalizzato. Tuttavia, l'adozione di tali strumenti solleva importanti questioni pedagogiche circa l'affidabilità delle risposte, il ruolo attivo dello studente, il rischio di delega cognitiva da parte dello studente e l'effettiva tenuta dei processi di valutazione @becker2023programming@denny2024computing@prather2023robots. Per una rassegna dal punto di vista dell'elaborazione del linguaggio naturale si veda anche #cite(<vajjala2026opportunitieschallengesllmseducation>, form: "prose"). Questi contributi discutono opportunità e criticità dell'IA generativa nell'istruzione informatica; non dimostrano, da soli, che un particolare assetto didattico migliori gli apprendimenti in ogni contesto.

#strong[Metodo di questa recensione.] È una recensione narrativa e selettiva, non sistematica: raccoglie studi e artefatti pertinenti alle scelte di progetto (delega cognitiva, tutoraggio dialogico, ITS e didattica delle basi di dati, metodi di valutazione), privilegiando evidenze empiriche recenti e fonti primarie, con chiusura della ricerca al dicembre 2026. Preprint, documenti di lavoro e artefatti non sottoposti a revisione tra pari sono segnalati come tali nel testo e non sono trattati come evidenza di efficacia. Le cifre riportate sono quelle dichiarate dagli autori e vanno lette con le cautele indicate.

Nel contesto specifico dell'insegnamento delle basi di dati relazionali, la complessità dell'apprendimento non risiede soltanto nella sintassi delle query SQL, ma si estende all'intero ciclo di progettazione: dall'analisi dei requisiti alla modellazione concettuale ed evoluzione verso lo schema relazionale @codd1970relational@chen1976entity, con quest'ultimo ampiamente impiegato nella scuola secondaria di secondo grado. La correttezza di una soluzione va esaminata a più livelli: sintassi, proprietà formali dello schema, comportamento delle query e adeguatezza rispetto ai requisiti; un controllo su un singolo insieme di dati, da solo, non prova la correttezza generale della soluzione. Un supporto didattico efficace deve pertanto combinare il rigore delle verifiche formali con una guida maieutica capace di stimolare il ragionamento autonomo anziché sostituirsi ad esso.

Per collocare teoricamente e metodologicamente la proposta progettuale di #strong[Socratic-DB] --- un'architettura ibrida che integra controlli deterministici, un tutor conversazionale guidato da LLM e la supervisione del docente ---, questo capitolo organizza la letteratura di riferimento secondo una progressione logica articolata nelle seguenti sezioni:

+ #strong[Quadri teorici su apprendimento, IA e psicologia cognitiva] (#ref(<sec-llm-istruzione>, supplement: [Sezione])): si esaminano le opportunità e le criticità dell'IA nella programmazione (#ref(<sec-opportunita-criticita-llm>, supplement: [Sezione])), il fenomeno del #emph[cognitive offloading] e le dinamiche del carico cognitivo (#ref(<sec-cognitive-offloading>, supplement: [Sezione])), le evidenze empiriche recenti sugli effetti dell'IA generativa nell'apprendimento (#ref(<sec-evidenze-empiriche>, supplement: [Sezione])), il tutoraggio dialogico fondato sulla Zona di Sviluppo Prossimale e sulla #emph[self-explanation] (#ref(<sec-tutoraggio-zsp>, supplement: [Sezione])), l'#emph[Assistance Dilemma] e il trattenimento dell'informazione (#ref(<sec-assistance-dilemma>, supplement: [Sezione])\; #ref(<sec-eduardo>, supplement: [Sezione])), un artefatto industriale convergente --- la skill #NormalTok("socratic-tutor"); di Jane Street (#ref(<sec-jane-street-socratic-tutor>, supplement: [Sezione])) ---, l'impatto sul carico cognitivo nell'interazione uomo-macchina (#ref(<sec-carico-cognitivo-hci>, supplement: [Sezione])) e il benessere degli adolescenti (#ref(<sec-ia-benessere>, supplement: [Sezione])).
+ #strong[Sistemi di tutoraggio e didattica delle basi di dati] (#ref(<sec-its-database>, supplement: [Sezione])): si analizza lo stato dell'arte degli #emph[Intelligent Tutoring Systems] (ITS) e del #emph[Constraint-Based Modeling] (CBM) (#ref(<sec-its-cbm>, supplement: [Sezione])), la letteratura su errori, misconcezioni e modelli mentali in SQL (#ref(<sec-errori-misconcezioni-sql>, supplement: [Sezione])), e le esperienze di generazione di esercizi e analisi degli errori (#ref(<sec-generazione-esercizi-errori>, supplement: [Sezione])).
+ #strong[Architettura di Socratic-DB e contributo progettuale] (#ref(<sec-approccio-neuro-simbolico>, supplement: [Sezione]) e #ref(<sec-contributo-questioni-aperte>, supplement: [Sezione])): si definisce la struttura ibrida del sistema formalizzando la ripartizione dei compiti tra controlli deterministici, modello linguistico e docente, con una tabella limiti, conseguenze e scelte di mitigazione e dettagliando le questioni aperte per la sperimentazione.
+ #strong[Metodologia per la valutazione empirica] (#ref(<sec-metodi-valutazione>, supplement: [Sezione])): si delineano i principi metodologici per condurre sperimentazioni didattiche in contesti scolastici reali, approfondendo l'integrazione di metodi quantitativi e qualitativi (#emph[mixed methods]) idonei anche per studi pilota condotti su piccoli campioni.
+ #strong[Sintesi delle lacune e rinvio normativo] (#ref(<sec-sintesi-lacune>, supplement: [Sezione]) e #ref(<sec-quadro-normativo-scuola>, supplement: [Sezione])): si sintetizzano le lacune che motivano la sperimentazione e si rinvia al capitolo normativo per GDPR e AI Act.

#horizontalrule

== Quadri teorici: Apprendimento, IA e Psicologia Cognitiva
<sec-llm-istruzione>
=== Opportunità e criticità nell'istruzione alla programmazione
<sec-opportunita-criticita-llm>
Gli studi sull'IA generativa nell'istruzione alla programmazione discutono opportunità e criticità degli strumenti capaci di produrre direttamente codice o risposte @becker2023programming@denny2024computing@prather2023robots. L'effetto sull'apprendimento dipende dal compito, dal livello dello studente, dal tipo di assistenza e dall'organizzazione dell'attività; non è corretto assumere un effetto uniforme.

Quando un sistema fornisce direttamente una soluzione completa, esiste il rischio che lo studente accetti il risultato senza saperlo spiegare, verificare o trasferire a un problema diverso. Per Socratic-DB questo è un rischio progettuale da affrontare, non un effetto già dimostrato. Per valutarlo si propone di osservare non solo il prodotto finale, ma anche le motivazioni espresse, le revisioni e la capacità di affrontare una traccia nuova senza assistenza (prova di trasferimento; vedi #ref(<sec-disegno-ricerca>, supplement: [Sezione])).

=== Cognitive offloading e psicologia cognitiva
<sec-cognitive-offloading>
Il concetto di #emph[cognitive offloading] descrive l'uso di risorse esterne per ridurre le richieste cognitive interne @risko2016cognitive. Uno studio classico di Sparrow, Liu e Wegner mostra che, quando le persone si aspettano di poter recuperare informazioni tramite un motore di ricerca, ricordano meno il contenuto e più #emph[dove] trovarlo @sparrow2011google. La preoccupazione sulla delega cognitiva non è quindi astratta: con i motori di ricerca si è già osservata una riorganizzazione della memoria verso l'accesso esterno; con l'IA generativa il rischio si estende dal #emph[ricordare] al #emph[pensare] --- o almeno allo sforzo di formalizzare in modo strutturato il proprio ragionamento (modellare, giustificare, verificare).

Nella letteratura recente sull'IA generativa si distingue tra offloading che #emph[sostituisce] il pensiero dello studente e offloading che lo #emph[supporta] come scaffolding, con effetti diversi su motivazione e apprendimento @cash2026ai. Il rischio educativo non è l'uso dello strumento in sé, ma la delega delle operazioni costitutive dell'obiettivo di apprendimento senza una successiva ricostruzione autonoma.

Per Socratic-DB la conseguenza progettuale è esplicita: i livelli di aiuto L0--L4 e il divieto di soluzione completa mirano a favorire un uso dello strumento come #emph[scaffolding] e non come sostituto del ragionamento. La prova di trasferimento senza dispositivi misura se le competenze restano disponibili in assenza del tutor.

=== Evidenze empiriche recenti: senza vincoli al tutor, l'IA può danneggiare l'apprendimento
<sec-evidenze-empiriche>
Studi di campo e sperimentali degli ultimi anni rafforzano la preoccupazione e, al tempo stesso, indicano condizioni in cui un tutor progettato può essere efficace.

#strong[Effetti negativi dell'accesso non vincolato.] #cite(<bastani2025guardrails>, form: "prose") mostrano, in un esperimento randomizzato su quasi mille studenti di matematica della scuola secondaria, che l'accesso a un assistente basato su GPT-4 #emph[senza vincoli] (in inglese #emph[guardrails]) migliora le prestazioni durante la pratica assistita, ma #strong[peggiora] quelle all'esame senza IA (riduzione stimata intorno al 17% rispetto a chi non ha mai avuto accesso); con un tutor vincolato a dare suggerimenti e non soluzioni, il danno si attenua sensibilmente. #cite(<stromberg2026penalty>, form: "prose"), su un ampio panel di oltre 25.000 studenti cinesi di scuola secondaria, documentano una #emph[learning penalty] legata all'adozione autonoma di strumenti generativi: i voti nei compiti migliorano e il tempo dedicato diminuisce, ma i voti agli esami chiusi calano (circa il 20% a sei mesi), con perdite che si consolidano nel tempo e sono più marcate tra chi usa l'IA in modo coerente con la delega dei compiti.

#strong[Programmazione: conta come si usa lo strumento.] Tre studi su corsi di programmazione indicano che l'effetto dipende dall'uso e dall'utente più che dalla sola disponibilità dello strumento. #cite(<lehmann2025classroom>, form: "prose") (preprint) riportano due esperimenti di laboratorio preregistrati e uno studio sul campo: nessun effetto sul risultato complessivo, ma effetti opposti a seconda del comportamento. Chi #emph[sostituisce] le proprie attività con l'LLM (per esempio facendo generare le soluzioni degli esercizi) copre più argomenti ma ne comprende meno ciascuno; chi lo usa per #emph[complementare] lo studio (per esempio chiedendo spiegazioni) non amplia gli argomenti ma comprende meglio. Gli autori osservano inoltre che gli LLM ampliano il divario tra studenti con conoscenze pregresse basse e alte e che la possibilità di copia-incolla favorisce l'uso sostitutivo. #cite(<prather2024widening>, form: "prose"), in 21 sessioni di laboratorio con principianti (osservazione, interviste, eye tracking), rilevano una divisione tra studenti che «accelerano» con lo strumento e studenti in difficoltà: per questi ultimi le difficoltà metacognitive già note persistono, possono essere aggravate dall'IA generativa e si accompagnano a una #emph[illusione di competenza]. #cite(<nie2025gpt>, form: "prose") (preprint), in un RCT su 5.831 studenti di un corso di programmazione online, trovano che offrire un'interfaccia GPT-4 riduce in media la partecipazione a un esame diagnostico facoltativo (circa 4,3 punti percentuali in meno), con effetti eterogenei tra Paesi, e stimano un beneficio di circa 6,8 punti percentuali sul punteggio d'esame per chi ha scelto di usarla; la stima riguarda chi ha adottato lo strumento (adozione contenuta) ed è quindi soggetta ad autoselezione.

#strong[Metacognizione, persistenza e giudizio.] #cite(<fan2025metacognitive>, form: "prose") evidenziano il rischio di #emph[metacognitive laziness]: il supporto generativo può migliorare il prodotto immediato senza guadagni equivalenti in motivazione intrinseca, acquisizione di conoscenza e trasferimento, e può alterare i processi di autoregolazione. #cite(<liu2026persistence>, form: "prose") trovano che l'assistenza IA riduce la #emph[persistenza] e peggiora le prestazioni quando lo strumento non è più disponibile: l'attesa di risposte immediate condiziona lo studente a non affrontare la difficoltà da solo. #cite(<marcoccia2026idontknow>, form: "prose") mostrano che il solo accesso a consigli IA riduce drasticamente la disponibilità a dire «non lo so», anche quando i consigli sono sbagliati e l'accuratezza è incentivata: aumenta la sicurezza soggettiva mentre cala la correttezza.

#strong[Offloading e qualità del ragionamento.] Una rassegna sistematica sul sovra-affidamento ai sistemi di dialogo basati su IA @zhai2024overreliance collega l'uso eccessivo a effetti negativi su decisione, pensiero critico e ragionamento analitico degli studenti. #cite(<stadler2024cognitive>, form: "prose") confrontano, in un compito di indagine scientifica, l'uso di un LLM con la ricerca sul web: l'LLM riduce lo sforzo mentale ma si accompagna a ragionamenti di qualità inferiore. #cite(<lee2025critical>, form: "prose"), in un'indagine su lavoratori della conoscenza (quindi fuori dal contesto scolastico), associano la maggiore fiducia nello strumento a un minore impegno di pensiero critico. Le popolazioni e i compiti sono eterogenei, ma i risultati sono coerenti con l'idea che la riduzione dello sforzo non sia di per sé un beneficio didattico.

#strong[Quando un tutor basato su IA progettato può funzionare.] #cite(<kestin2025aitutoring>, form: "prose") riportano un RCT in cui un tutor basato su IA progettato secondo le stesse buone pratiche pedagogiche della lezione attiva in aula produce guadagni di apprendimento superiori e in meno tempo rispetto all'#emph[active learning] in classe, con maggiore #emph[engagement] dichiarato. Il risultato non contraddice #cite(<bastani2025guardrails>, form: "prose") o #cite(<stromberg2026penalty>, form: "prose"): suggerisce che #strong[il disegno pedagogico del tutor] (vincoli al tutor, livelli di aiuto, trattenimento della soluzione) è la variabile critica, non la mera presenza di un LLM.

#strong[Tutor LLM progettati e allineati pedagogicamente.] Una linea di ricerca interviene sul comportamento del modello. #cite(<dinucujianu2025problem>, form: "prose") propongono un allineamento pedagogico tramite #emph[reinforcement learning] con studenti simulati, formulando il tutoraggio come compromesso tra aumento del successo dello studente e riduzione della #emph[solution leakage]\; è un risultato sul training, non sull'apprendimento di studenti reali, ma mostra che la fuga della soluzione è una grandezza misurabile. #cite(<kargupta2024instruct>, form: "prose") propongono per il debugging del codice una pianificazione multi-turno con domande gerarchiche in stile socratico («istruire, non assistere»). #cite(<daheim2024stepwise>, form: "prose") affrontano la separazione tra verifica e intervento: il tutor verifica i passaggi di ragionamento dello studente e formula poi la correzione, in linea con la scelta di Socratic-DB di tenere la diagnosi distinta dal dialogo. #cite(<laban2026lost>, form: "prose") mostrano, con un titolo che è già un avvertimento, che i modelli tendono a «perdersi» nelle conversazioni multi-turno rispetto a quelle a turno singolo, un limite rilevante per i tutor dialogici lunghi. Questi lavori sono prevalentemente benchmark o esperimenti con studenti simulati e non sostituiscono la verifica con studenti reali.

#strong[Cautele di lettura.] Le implicazioni progettuali (vincolare l'aiuto, favorire l'uso complementare, misurare senza tutor) sono riprese nella sintesi finale di questo capitolo; qui restano due cautele. #strong[Eterogeneità:] studenti con minore metacognizione o minori conoscenze pregresse potrebbero essere penalizzati dall'accesso allo strumento: livelli di aiuto e report di processo servono a individuarli, ma l'efficacia va verificata. #strong[Qualità delle evidenze:] gli studi sono eterogenei per disegno, età, dominio e orizzonte temporale; diversi sono preprint o documenti di lavoro @stromberg2026penalty@lehmann2025classroom@nie2025gpt@liu2026persistence@marcoccia2026idontknow\; riguardano soprattutto matematica e programmazione, non la progettazione di basi di dati; gli effetti sono per lo più a breve termine e le cifre vanno lette come indicative, distinguendo variazioni relative e punti percentuali.

#strong[Quadro culturale italiano.] #cite(<nardelli2026primumnonnocere>, form: "prose"), in un intervento non sottoposto a revisione tra pari nel dibattito su IA e scuola, richiama il principio #emph[primum non nocere]: l'introduzione prematura o non mediata di strumenti generativi può menomare lo sviluppo cognitivo se toglie agli studenti l'occasione di esercitare le competenze che si intende formare. È una formulazione coerente con l'impostazione di Socratic-DB: l'IA a scuola è ammissibile solo se non sostituisce il lavoro cognitivo essenziale e se resta subordinata a valutazione umana e a prove senza dispositivo.

=== Tutoraggio dialogico, Zona di Sviluppo Prossimale e self-explanation
<sec-tutoraggio-zsp>
Bloom discute la differenza tra tutoraggio individuale e istruzione di gruppo e il problema di trasferire i benefici del primo a contesti più ampi @bloom1984two. Vygotskij fornisce il riferimento teorico per l'interazione e la mediazione nell'apprendimento e per la Zona di Sviluppo Prossimale @vygotsky1978mind. Il concetto di #emph[scaffolding] @wood1976role descrive il supporto temporaneo e calibrato che consente di operare entro tale zona. Questi riferimenti offrono un quadro pedagogico generale; non dimostrano che un LLM che pone domande socratiche produca gli stessi effetti di un tutor umano.

La letteratura sul #emph[self-explanation] @chi1989self mostra che far esplicitare allo studente le proprie ragioni favorisce l'apprendimento profondo rispetto alla sola ricezione di spiegazioni. È coerente con la scelta di Socratic-DB di richiedere motivazioni scritte e di strutturare il dialogo intorno a domande e controesempi, piuttosto che intorno alla consegna della soluzione.

Macina et al.~studiano opportunità e limiti dei tutor dialogici neurali in compiti di apprendimento linguistico: le prestazioni sono migliori in scenari vincolati e più deboli in scenari aperti, con errori di ragionamento in una quota significativa delle conversazioni valutate @macina2023opportunities. Il dominio non coincide con le basi di dati, ma il risultato vale come avvertimento metodologico: un LLM non è un tutor affidabile solo perché produce un dialogo plausibile.

Socratic-DB traduce questi riferimenti in ipotesi di progetto: esplicitare il ragionamento, formulare domande circoscritte, proporre controesempi, graduare il livello di aiuto. La fedeltà del dialogo, la qualità delle spiegazioni e l'effetto sugli apprendimenti sono oggetti di verifica distinti.

=== Assistance dilemma: quando l'aiuto nuoce all'apprendimento
<sec-assistance-dilemma>
Koedinger e Aleven formulano l'#emph[assistance dilemma]: quanto e quando fornire assistenza in un ambiente di apprendimento interattivo, e quando invece #emph[trattenere] informazione perché lo studente elabori da sé la risposta @koedinger2007assistance. Troppo poco aiuto può generare frustrazione e stallo; troppo aiuto può impedire l'apprendimento perché il tutor svolge il lavoro cognitivo al posto dello studente. Il dilemma non è risolto una volta per tutte: dipende dal dominio, dal livello dello studente e dal momento dell'attività.

Per un tutor basato su LLM il rischio è asimmetrico. I modelli generativi, ottimizzati per l'utilità immediata percepita, tendono a #emph[dare] la risposta completa piuttosto che a trattenerla: è l'ipotesi di lavoro coerente con le evidenze sulla fuga della soluzione citate in questo capitolo @dinucujianu2025problem@macina2026eduardo, non un dato acquisito su ogni modello. In questo senso l'aiuto in sé può essere deleterio nella formazione: se la soluzione arriva senza elaborazione, si indeboliscono proprio le competenze che si intendeva sviluppare. La progettazione di Socratic-DB assume quindi un vincolo esplicito: il tutor deve #emph[impedire la delega cognitiva], non massimizzare la velocità di completamento del compito. I livelli L0--L4 e il divieto di soluzione completa operano come politiche di trattenimento calibrato dell'aiuto (#emph[withholding]). Inoltre, quando lo studente è bloccato, il tutor non dovrebbe sostituirsi al materiale didattico formale: può rinviare a definizioni, esempi del libro di testo o della lezione, e chiedere di applicarli al caso in esame, piuttosto che produrre al posto dello studente lo schema o la query. In questo modo l'assistenza resta orientata allo studio strutturato e non alla sostituzione del pensiero.

=== Eduardo e l'addestramento di tutor LLM sull'assistance dilemma
<sec-eduardo>
Il dilemma dell'assistenza è tornato centrale nella ricerca sui tutor basati su LLM. Macina, Kapur e Sachan propongono #strong[Eduardo], una ricetta di #emph[reinforcement learning] multi-turno per addestrare modelli a #emph[insegnare] anziché a #emph[dire la soluzione] @macina2026eduardo. Il nome designa il metodo di training e i modelli risultanti (aperti, da 4B a 27B parametri); non è un framework acronimico di decision-making scolastico.

Elementi rilevanti per Socratic-DB:

+ #strong[Near-transfer mascherato come reward.] Dopo il dialogo, lo «studente» simulato affronta una variante del problema #emph[senza] vedere le battute del tutor (mascherate). Il reward cresce solo se lo studente riesce da solo. È l'analogo formale della nostra #strong[prova di trasferimento su carta senza dispositivi]: misura ciò che resta quando l'assistenza non è più disponibile.
+ #strong[Gate binari anti-telling.] Correttezza fattuale delle risposte del tutor e divieto di #emph[solution handover] (non consegnare la soluzione). Corrispondono, in termini di policy, al divieto di soluzione completa e alle soglie di «fuga della soluzione» del protocollo.
+ #strong[Risultato empirico sul training.] Un reward basato solo sul #emph[learning gain] #emph[non] separa insegnare da dire: senza i gate e senza il post-test mascherato, il modello impara a svelare la risposta. Ciò rafforza l'ipotesi di progetto di Socratic-DB: livelli L0--L4 e trattenimento calibrato non emergono spontaneamente da un LLM generico; vanno imposti (prompt, filtri, valutazione umana) o, in scenari di ricerca avanzata, appresi con ricompense disegnate come in Eduardo.
+ #strong[Limiti di trasferibilità.] Eduardo è addestrato e valutato su matematica (dialoghi multi-turno, studenti simulati, benchmark MathDial / MathTutorBench). Non copre la progettazione di basi di dati, non include controlli deterministici su schema/SQL e non sostituisce la supervisione del docente in contesto scolastico regolamentato (GDPR, AI Act, valutazione sommativa umana).

#strong[Confronto sintetico.]

#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Dimensione], [Eduardo (Macina et al., 2026)], [Socratic-DB (questa proposta)],),
  table.hline(),
  [Obiettivo], [Addestrare LLM a insegnare (anti-telling) via RL], [Protocollo didattico scolastico anti-delega cognitiva],
  [Dominio], [Matematica, studenti simulati], [Basi di dati (SIA), studenti reali, secondaria],
  [Meccanismo anti-offloading], [Near-transfer mascherato + gate no-handover], [Livelli L0--L4, divieto soluzione, prova su carta],
  [Controlli di dominio], [Non centrali (focus pedagogico)], [Previsti nei piloti successivi (vincoli, SQL)],
  [Valutazione], [Benchmark automatici / reward model], [Docente + correzione in cieco + trasferimento],
  [Stack attuale], [Modelli RL open-weight], [Pilota 1: Gem + disciplina docente (non ancora ITS)],
)
Eduardo conferma sul piano sperimentale (in un altro dominio) due scelte già assunte qui: (a) misurare l'apprendimento #emph[senza] il tutor in contesto; (b) trattare la consegna della soluzione come fallimento del tutor, non come successo. Non autorizza a presentare Socratic-DB come sistema addestrato con RL, né a importare metriche MathDial come se fossero già valide per la modellazione E/R.

=== Un artefatto industriale convergente: la skill #NormalTok("socratic-tutor"); di Jane Street
<sec-jane-street-socratic-tutor>
Accanto alla letteratura scientifica è utile registrare, con uno statuto epistemico diverso, un artefatto di pratica ingegneristica pubblicato in forma aperta: la skill #NormalTok("socratic-tutor"); nel repository #NormalTok("agent_skills"); di Jane Street @janestreet2026socratictutor. Si tratta di un file #NormalTok("SKILL.md"); --- lo stesso formato di istruzioni riusabili per agenti adottato da Socratic-DB in #NormalTok("skills/socratic-db/SKILL.md"); --- che Jane Street dichiara di aver esportato dal proprio repository interno, dove queste skill sono usate quotidianamente, e di non aver derivato consapevolmente da altre implementazioni. La skill è distribuita con licenza MIT.

#strong[Che cosa fa.] La skill trasforma un LLM in un tutor personale rigoroso su un argomento scelto dall'utente, ma solo quando l'utente chiede esplicitamente di essere istruito, interrogato o portato alla padronanza («teach me», «quiz me», «drill me»): per una domanda occasionale («spiegami X») prescrive di rispondere normalmente, senza avviare il ciclo di tutoraggio, e in caso di ambiguità di chiedere quale dei due modi si desidera. Il percorso prevede: scomposizione dell'argomento in 4--10 sotto-competenze; una diagnosi iniziale di 3--5 domande, dal facile al difficile, senza insegnare nulla prima che sia conclusa; una mappa delle competenze con livelli da 0 («mai sentito») a 5 («sa insegnarlo / gestisce i casi limite»), mostrata a ogni variazione; un ciclo di insegnamento con #strong[una sola domanda alla volta], dopo la quale il tutor si ferma e attende la risposta, senza aggiungere suggerimenti o contenuto didattico; una valutazione finale mista, con almeno una domanda per sotto-competenza e un problema integrativo, prima di dichiarare raggiunta la padronanza.

Le domande privilegiate fanno #strong[prevedere] un esito, #strong[spiegare il perché], #strong[trovare l'errore] in un'affermazione plausibile ma falsa, #strong[applicare] un'idea a un caso nuovo o #strong[collegare] due idee. Se l'utente sbaglia, il tutor non dà la risposta: pone una domanda più ristretta che esponga la contraddizione nel ragionamento, e spiega direttamente solo dopo 2--3 tentativi falliti, ri-verificando subito la stessa idea da un'altra angolazione. Se l'utente ha ragione, il tutor occasionalmente fa l'avvocato del diavolo, perché una risposta corretta va saputa difendere sotto pressione. Brevi spiegazioni sono ammesse solo per materiale genuinamente nuovo e non derivabile. Dove sono disponibili strumenti, la skill prescrive esercizi pratici («scrivi una query che…», «prevedi che cosa stampa questo codice») e di verificare l'#strong[output effettivo] dell'utente, non la sua descrizione dell'output.

Le regole di valutazione sono dichiaratamente severe: i livelli si guadagnano, non si concedono; un livello sale solo su prestazioni dimostrate in almeno due verifiche indipendenti, di cui almeno una di richiamo non sollecitato (non subito dopo che la risposta è stata detta); una risposta vaga o parzialmente corretta non conta come corretta e va approfondita finché non è chiaro se l'utente ha capito davvero, senza attribuirgli intuizioni che non ha espresso; il ripasso spaziato è intercalato senza preavviso e un ripasso fallito abbassa il livello; il livello massimo richiede di gestire un caso limite o una domanda avversaria e di spiegare il concetto abbastanza bene da poterlo insegnare. La skill vieta esplicitamente l'adulazione. L'utente può in ogni momento chiedere di vedere i progressi, regolare la difficoltà, salvare lo stato in un blocco compatto da incollare in una nuova sessione per riprendere da dove si era rimasti --- e può anche dire «just tell me» («dimmelo e basta») per sospendere la modalità socratica sulla domanda corrente.

#strong[Perché è rilevante per Socratic-DB.] Il valore di questo artefatto non è probatorio ma di #strong[convergenza indipendente del disegno]: un'organizzazione che usa agenti LLM nel lavoro quotidiano, in un contesto adulto e professionale e senza alcun legame con la scuola o con le basi di dati, ha codificato in forma esplicita e riusabile le stesse scelte centrali di Socratic-DB --- insegnare ponendo domande anziché spiegando, trattenere la risposta, esporre la contraddizione invece di correggere, verificare l'output reale invece della sua descrizione, esigere prestazioni dimostrate prima di riconoscere una competenza, ri-verificare a distanza ciò che sembrava acquisito. Questa convergenza rafforza la plausibilità ingegneristica del disegno (il comportamento maieutico può essere specificato come istruzioni riusabili e versionabili, non affidato all'improvvisazione del prompt) e fornisce un repertorio di micro-regole operative da cui attingere in modo selettivo. Non fornisce invece alcuna evidenza di efficacia didattica: non è uno studio, non riporta dati di apprendimento, non è sottoposto a revisione tra pari e la dichiarazione d'uso interno non è verificabile dall'esterno. Va quindi citato nello stato dell'arte come #strong[pratica industriale documentata], non alla pari degli studi empirici discussi sopra.

#strong[Convergenze, divergenze e adattamenti.] Il confronto puntuale mostra anche dove Socratic-DB non può importare la skill così com'è, perché il contesto è diverso: studenti minorenni in un percorso curricolare, un dominio formale con controlli deterministici possibili, una valutazione sommativa che resta del docente e vincoli GDPR/AI Act.

#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Dimensione], [#NormalTok("socratic-tutor"); (Jane Street)], [Socratic-DB (questa proposta)],),
  table.hline(),
  [Destinatari e innesco], [Utente adulto autodiretto; si attiva solo su richiesta esplicita di tutoraggio], [Studenti di secondaria in un percorso curricolare; patto formativo concordato con il docente],
  [Ambito], [Qualsiasi argomento, scomposto in sotto-competenze], [Progettazione di basi di dati relazionali in nove fasi e cinque consegne definite (#ref(<sec-percorso-consegne>, supplement: [Sezione]))],
  [Diagnosi iniziale], [3--5 domande prima di insegnare; mappa 0--5 per sotto-competenza], [Pre-test del docente; diagnosi dialogica leggera a inizio fase, senza punteggio],
  [Rappresentazione del progresso], [Livelli numerici 0--5 mostrati all'utente], [Checklist descrittiva per competenza (da lavorare / in sviluppo / acquisito sotto guida), senza voti né punteggi],
  [Trattenimento della risposta], [Domanda più ristretta; spiegazione diretta dopo 2--3 tentativi, poi ri-verifica], [Livelli di aiuto L0--L4; la soluzione completa non è mai fornita, neppure dopo tentativi ripetuti],
  [Deroga su richiesta], [«Just tell me» sospende il modo socratico sulla domanda corrente], [#strong[Non adottata]: alla richiesta della soluzione il tutor rifiuta e resta nella progressione L0--L4 (al massimo il livello successivo, entro il massimo fissato dal docente), perché la deroga riaprirebbe la delega cognitiva che il progetto vuole contrastare],
  [Verifica finale], [Valutazione mista condotta dal tutor stesso], [Prova di trasferimento su carta, senza dispositivi, valutata dal docente; il tutor non valuta],
  [Ripasso spaziato], [Ri-verifiche senza preavviso; il livello scende se falliscono], [Domande di richiamo intercalate sulle fasi precedenti; il punto è marcato «da rivedere» (etichetta temporanea, non stato di checklist), senza penalità],
  [Continuità tra sessioni], [Blocco di stato salvabile e incollabile in una nuova sessione], [Blocco di ripresa pseudonimizzato (fase, checklist, misconcezioni, livello di aiuto massimo), senza dati personali],
  [Controlli di dominio], [Assenti: giudizio interamente linguistico], [Controlli deterministici progressivi (vincoli, forme normali, esecuzione SQL) separati dal dialogo],
  [Tono], [Rigoroso, anti-adulazione, avvocato del diavolo], [Accogliente e rigoroso per studenti di 16--19 anni; difesa della scelta corretta sollecitata con controesempi, non con pressione],
)
Da questo confronto Socratic-DB recepisce, adattandole, le micro-regole compatibili con il proprio quadro: una sola domanda alla volta con arresto dopo la domanda (con eccezione del turno L0, di solo esito sintetico); tipologie di domanda (previsione, perché, errore da trovare, applicazione a caso nuovo, collegamento); ri-verifica immediata da un'altra angolazione dopo una spiegazione L3 o un esempio L4; approfondimento delle risposte vaghe senza attribuire allo studente intuizioni non espresse; riconoscimento degli stati di checklist solo su prestazioni dimostrate, con verifica senza aiuto immediatamente precedente richiesta per «acquisito sotto guida» e non per «in sviluppo»; ripasso intercalato delle fasi precedenti; comandi espliciti per lo studente (mostra i progressi in forma di checklist, più facile/più difficile entro la fase, salva lo stato pseudonimizzato). Non recepisce invece la mappa numerica 0--5 come rappresentazione rivolta allo studente (in tensione con la configurazione non sommativa del sistema), la deroga «dimmelo e basta», la valutazione finale condotta dal tutor e il tono deliberatamente severo. Queste scelte di recepimento e di rifiuto sono rese operative nel protocollo didattico (#ref(<sec-protocollo-didattico>, supplement: [Capitolo])) e nelle istruzioni Gem/Skill (Appendice C), e la loro tenuta effettiva nel dialogo con studenti reali è tra gli oggetti di misura del pilota (#ref(<sec-protocollo-sperimentazione>, supplement: [Capitolo])): la convergenza con una pratica industriale non sostituisce quella verifica.

=== Carico cognitivo e interazione uomo--macchina
<sec-carico-cognitivo-hci>
La #emph[Cognitive Load Theory] @sweller1988cognitive@sweller2011cognitive distingue carico intrinseco, estrinseco e pertinente (#emph[germane load], ricondotto nella formulazione recente alle risorse dedicate al carico intrinseco). Un tutor conversazionale può ridurre il carico estrinseco (orientamento, feedback tempestivo) oppure aumentarlo (dialoghi lunghi, ambigui o ridondanti). La progettazione dei livelli di aiuto e la brevità delle risposte del tutor mirano a contenere il carico estrinseco, lasciando risorse per l'elaborazione delle scelte di modellazione.

Dal punto di vista dell'interazione uomo--macchina, l'uso di sistemi generativi in contesti formativi richiede interfacce e protocolli che rendano trasparente #emph[quando] lo strumento interviene e #emph[con quale tipo di aiuto], per sostenere la metacognizione dello studente e la supervisione del docente. Questo aspetto è ancora poco trattato nella letteratura specifica sulle basi di dati e costituisce un'area di attenzione per la sperimentazione.

=== IA e benessere degli adolescenti
<sec-ia-benessere>
L'American Psychological Association ha pubblicato nel giugno 2025 un #emph[health advisory] dedicato all'intelligenza artificiale e al benessere degli adolescenti, intesi in quel documento come la fascia tra i 10 e i 25 anni, che sintetizza la ricerca disponibile e formula raccomandazioni per sviluppatori, decisori, genitori ed educatori @apa2025aiadolescentwellbeing. Il documento non presenta dati primari nuovi e dichiara esplicitamente che la ricerca sugli effetti dell'IA è ancora in sviluppo: va letto come una sintesi autorevole di un ente professionale, non come una prova sperimentale. Due dei suoi temi toccano direttamente le scelte progettuali di Socratic-DB.

Il primo è il confine tra relazione simulata e relazione umana. Gli adolescenti, secondo l'advisory, sono meno inclini degli adulti a mettere in discussione l'accuratezza e le intenzioni di un agente conversazionale: possono confondere l'empatia simulata di un chatbot con la comprensione genuina, fidarsi più facilmente di un personaggio che si presenta come amico o mentore e, in alcuni casi, sostituire alle relazioni reali una dipendenza da personaggi generati. Per un tutor socratico il rischio è duplice: didattico, perché la fiducia acritica nel tutor è un'altra forma di delega cognitiva; e di benessere, perché la relazione simulata può erodere le relazioni reali. Il vincolo di non far percepire l'IA come persona trova qui una fondazione autonoma, di psicologia dello sviluppo: non è solo una precauzione didattica, ma una salvaguardia. Ne discendono requisiti di progettazione concreti, recepiti nel protocollo e nelle configurazioni del tutor: dichiarare all'apertura e ricordare quando serve che l'interlocutore non è umano, assenza di meccanismi persuasivi pensati per massimizzare il coinvolgimento, supervisione umana sempre disponibile.

Il secondo tema è l'uso che promuove uno sviluppo sano. L'advisory riconosce che l'IA può sostenere l'apprendimento --- domande che stimolano il pensiero critico, scaffolding graduale, feedback adattivo --- ma solo se lo studente mette attivamente in discussione i contenuti generati e usa lo strumento per integrare, non per sostituire, le strategie di studio esistenti; la dipendenza eccessiva ostacola lo sviluppo delle competenze stesse. È la stessa tesi che organizza questo capitolo, formulata dal lato del benessere: un intervento è ammissibile solo se non sostituisce il lavoro cognitivo essenziale. L'advisory aggiunge due dimensioni che il capitolo tratta solo di rinvio: la riservatezza dei dati degli adolescenti --- trasparenza, consenso informato, limiti all'uso dei dati per pubblicità e profilazione --- e l'alfabetizzazione all'IA, inclusa la comprensione dei bias algoritmici, che gli educatori dovrebbero integrare nei curricoli. Entrambe rientrano nelle questioni aperte della sperimentazione e nel quadro normativo (#ref(<sec-quadro-normativo-scuola>, supplement: [Sezione])): il contesto statunitense dell'advisory non è direttamente trasferibile alla scuola italiana, ma le raccomandazioni sono compatibili con GDPR e AI Act e offrono un riferimento per i criteri di sicurezza dei piloti.

#horizontalrule

== Didattica delle basi di dati e sistemi di tutoraggio
<sec-its-database>
=== Intelligent Tutoring Systems e Constraint-Based Modeling
<sec-its-cbm>
Gli #emph[Intelligent Tutoring Systems] (ITS) costituiscono un precedente importante per il feedback automatizzato in domini tecnici. In particolare, SQL-Tutor di Mitrović illustra il #emph[Constraint-Based Modeling] (CBM): il sistema rappresenta la conoscenza del dominio come vincoli, ciascuno con una condizione di rilevanza e una di soddisfazione sullo stato della soluzione dello studente, e restituisce feedback sui vincoli violati @mitrovic1998sql@mitrovic2001cbm: non confronta con una soluzione di riferimento, ed è questo il punto di forza rilevante per Socratic-DB, perché ammette più soluzioni corrette. Questo approccio offre un riferimento per rendere espliciti i criteri di controllo. Non implica, tuttavia, che ogni soluzione semanticamente valida possa essere riconosciuta automaticamente, né che lo stesso modello si trasferisca senza adattamenti a tutte le fasi della progettazione di una base di dati.

Socratic-DB condivide con gli approcci basati su vincoli l'idea di non affidare ogni giudizio tecnico alla sola generazione linguistica. La differenza proposta è l'ambito del percorso: oltre alla formulazione di query, si considerano analisi dei requisiti, modellazione concettuale, schema relazionale, implementazione e interrogazione. I controlli coprono solo proprietà formalizzate; la loro copertura effettiva va misurata. L'esecuzione su un database di prova fornisce evidenza circoscritta: una query corretta su un dataset può fallire su altri dati o non rispettare tutti i requisiti.

Una rassegna di riferimento sul tutoraggio è quella di VanLehn @vanlehn2011relative, che confronta tutoraggio umano, #emph[Intelligent Tutoring Systems] e altre forme di tutoraggio rispetto all'istruzione senza tutor. La rassegna stima un effetto medio del tutoraggio umano intorno a #emph[d] ≈ 0,79 e un effetto degli ITS step-based intorno a #emph[d] ≈ 0,76: valori inferiori al classico «effetto due sigma» attribuito al tutor umano individuale @bloom1984two, ma comunque rilevanti. Il risultato fornisce un meta-contesto: un sistema di tutoraggio ben progettato può avvicinarsi all'efficacia del tutoraggio umano, senza però garantire, da solo, un miglioramento automatico in ogni dominio o con ogni interfaccia conversazionale generativa.

=== Errori, misconcezioni e modelli mentali in SQL
<sec-errori-misconcezioni-sql>
La ricerca sull'apprendimento di SQL analizza difficoltà e misconcezioni dei principianti. Miedema e colleghi studiano il ragionamento attraverso protocolli #emph[think-aloud] @miedema2021misconceptions\; Taipalus e colleghi esaminano errori e complicazioni ricorrenti nella formulazione di query @taipalus2018errors. Il lavoro successivo di Miedema sulla formazione sui sistemi di dati offre contesto per scomporre concetti e difficoltà del dominio @miedema2024learning. Questi risultati motivano diagnosi più specifiche del solo messaggio d'errore del DBMS, ma non vanno trasferiti automaticamente alla modellazione concettuale o alla progettazione relazionale.

Ponzini, Guerrini e Catania propongono una revisione delle tassonomie degli errori SQL orientata alla rilevazione automatizzata @ponzini2026taxonomy. Una classificazione esplicita può rendere le diagnosi confrontabili; non garantisce, da sola, che una diagnosi distingua sempre un errore da una soluzione alternativa valida o che il feedback migliori l'apprendimento.

Miedema et al.~discutono inoltre il concetto di #emph[notional machine] per spiegare i sistemi di dati nell'insegnamento dell'informatica @miedema2026notional. L'apprendimento richiede di costruire e verificare un modello di ciò che query e schema rappresentano. In Socratic-DB una possibile traduzione progettuale consiste nel chiedere allo studente di prevedere il comportamento di una query o di motivare una scelta di schema, e poi confrontare la previsione con l'esecuzione o con un controesempio. L'utilità di questa sequenza resta un'ipotesi da verificare.

=== Generazione di esercizi e uso didattico dell'analisi degli errori
<sec-generazione-esercizi-errori>
I lavori sulla generazione personalizzata di esercizi SQL con LLM e validazione basata su vincoli @ponzini2026sql@catania2027exercises affrontano un problema vicino ma distinto dal tutoraggio dialogico: produrre esercizi e controllarne proprietà non equivale a guidare lo studente nella modellazione o nella giustificazione delle scelte. È disponibile pubblicamente anche il codice sorgente di una piattaforma di esercizi SQL @ponzinisqlexercise. Un esempio di attività didattica correlata è il laboratorio di Guerrini e Ponzini sugli errori frequenti in SQL @guerrini2026sqlerrors, presentato al convegno ITADINFO 2026. Si tratta di antecedenti utili; non costituiscono prova sperimentale dell'efficacia di un tutor LLM sul percorso completo di progettazione.

#horizontalrule

== Architettura ibrida: controlli formali, esecuzione e dialogo
<sec-approccio-neuro-simbolico>
Socratic-DB propone un'architettura ibrida in cui il modello linguistico non è l'unica fonte di giudizio tecnico. I controlli deterministici operano su proprietà formalizzate; l'esecuzione SQL osserva il comportamento su dati specifici; l'LLM sostiene il dialogo; il docente mantiene le decisioni non automatizzabili. «Ibrida» descrive la ripartizione progettuale dei compiti, non una garanzia generale di correttezza.

#strong[Socratic-DB] propone nello specifico un supporto alla progettazione e all'apprendimento delle basi di dati che combina tre componenti con responsabilità distinte:

+ #strong[Controlli formalizzati], per verificare proprietà esprimibili in modo deterministico (vincoli strutturali, alcune proprietà dello schema, risultati dell'esecuzione SQL).
+ #strong[Tutor conversazionale basato su LLM], per porre domande, richiedere motivazioni, proporre controesempi e graduare gli aiuti, senza assumere che il modello rispetti sempre tali vincoli.
+ #strong[Docente], cui restano il giudizio sulle interpretazioni del dominio, la revisione delle diagnosi non deterministiche e le decisioni valutative.

#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Limite], [Conseguenza], [Scelta progettuale],),
  table.hline(),
  [Risposte linguistiche non affidabili], [L'LLM può formulare affermazioni errate o incoerenti con la diagnosi tecnica], [Separare le diagnosi dei controlli deterministici dal testo del tutor; verificare le risposte del tutor],
  [Verifica limitata al comportamento osservato], [Una query può passare sui dati di prova e fallire altrove], [Dati di test progettati per casi significativi; ambito della verifica dichiarato],
  [Comportamento dialogico non garantito], [Il modello può fornire la soluzione troppo presto o assecondare errori], [Livelli di aiuto, registrazione delle interazioni, valutazione di conformità],
  [Controlli incompleti o troppo rigidi], [Proprietà non formalizzate sfuggono; soluzioni valide possono essere respinte], [Documentare l'ambito di ogni controllo; revisione del docente],
  [Separazione tra prodotto e apprendimento], [Una soluzione corretta non prova comprensione o trasferimento], [Valutare prodotto, processo e trasferimento senza tutor],
)
La tabella descrive rischi e decisioni proposte, non risultati sperimentali già ottenuti. I dettagli di implementazione sono nelle appendici tecniche.

#strong[Componenti attive per pilota] (per non leggere come esistente ciò che è progettato): Pilota 1 = Gem di Gemini in Classroom più disciplina del docente, #strong[senza] controlli deterministici né orchestratore; Pilota 2 = modello locale (Ollama); Pilota 3 = controlli deterministici e sandbox SQLite introdotti gradualmente; Pilota 4 = stack completo. Dove questo capitolo parla di controlli deterministici al presente, si riferisce all'architettura a regime, non al Pilota 1.

#horizontalrule

== Contributo della proposta e questioni aperte
<sec-contributo-questioni-aperte>
Il contributo progettuale che Socratic-DB intende esplorare è l'integrazione, in un unico percorso didattico, di:

- analisi dei requisiti e modellazione concettuale;
- traduzione nello schema relazionale e considerazione dei vincoli;
- implementazione, dati di prova e interrogazione (nei percorsi tecnici);
- dialogo guidato da domande, motivazioni e controesempi;
- controlli deterministici per le sole proprietà formalizzate;
- valutazione dell'apprendimento separata dalla valutazione automatica del prodotto.

Non si sostiene che ciascuna componente sia nuova in assoluto. Il valore distintivo da verificare è l'integrazione, con separazione esplicita tra controllo formale, mediazione linguistica e giudizio del docente. Rispetto ai sistemi centrati sulla query, Socratic-DB include le fasi di analisi e progettazione; rispetto agli strumenti di generazione di esercizi, si concentra sul dialogo relativo al tentativo dello studente; rispetto a un LLM usato senza controlli, prevede verifiche deterministiche; rispetto a un sistema interamente deterministico, usa un modello linguistico per l'interazione in linguaggio naturale.

L'integrazione di questi componenti è una scelta progettuale, non una prova preventiva di efficacia. Le domande di ricerca riguardano l'affidabilità dei controlli, la fedeltà del tutor al comportamento atteso, l'apprendimento autonomo e il trasferimento a problemi nuovi. La sperimentazione dovrà distinguere almeno quattro aspetti:

- #strong[Affidabilità tecnica:] cosa rilevano i controlli, quali falsi positivi o negativi producono.
- #strong[Fedeltà del tutor:] rispetto dei livelli di aiuto, pertinenza delle domande, assenza di soluzioni premature.
- #strong[Apprendimento e trasferimento:] miglioramento nella progettazione autonoma e prova su traccia nuova senza tutor.
- #strong[Fattibilità:] tempi, carico di revisione per il docente, usabilità nel contesto scolastico previsto.

Queste domande richiedono evidenze diverse (casi di test, revisione umana delle risposte, pre/post-test e prova di trasferimento, osservazioni di fattibilità). Un miglioramento osservato in un singolo pilota, in assenza di un confronto adeguato, non basta a dimostrare un nesso causale con il tutor. Il protocollo è descritto nel #ref(<sec-protocollo-sperimentazione>, supplement: [Capitolo]).

#horizontalrule

== Metodi per valutare l'efficacia di una sperimentazione didattica
<sec-metodi-valutazione>
Anche quando i primi piloti coinvolgono pochi studenti, la sperimentazione può e deve essere condotta con metodo scientifico: le conclusioni, qualitative e quantitative, vanno ancorate a dati espliciti, a strumenti dichiarati e a limiti di generalizzazione chiari.

Nella ricerca educativa, Creswell offre un quadro consolidato per pianificare, condurre e valutare studi quantitativi, qualitativi e a metodi misti @creswell2012educational. Shadish, Cook e Campbell forniscono il riferimento classico sui disegni sperimentali e quasi-sperimentali e sulla validità delle inferenze causali in contesti non di laboratorio @shadish2002experimental. In assenza di randomizzazione completa --- frequente nella scuola per vincoli etici e organizzativi --- restano disponibili disegni intra-soggetto (pre-test / post-test / trasferimento), confronti descrittivi con classi parallele e analisi di processo, a patto di dichiarare cosa si può e non si può inferire.

Per gli #strong[studi pilota di fattibilità], la letteratura sui #emph[mixed methods] raccomanda di integrare deliberatamente dati quantitativi e qualitativi per esaminare accettabilità, fattibilità operativa e prime indicazioni di effetto, preparando eventuali sperimentazioni di scala maggiore @aschbrenner2022mixed. L'integrazione non è la somma di due report separati: richiede allineamento delle fonti, analisi congiunte e meta-inferenze su cosa il pilota autorizza a concludere.

In un dominio affine, Crichton e Krishnamurthi mostrano che quiz concettuali sul #emph[perché] di un comportamento discriminano meglio degli esiti binari @crichton2024profiling: un sostegno metodologico, in contesto distinto, a misurare motivazioni e trasferimento e non solo il prodotto.

Per Socratic-DB ciò si traduce in scelte già previste nel protocollo:

- #strong[Quantitativo:] pre-test, post-test e prova di trasferimento con rubrica condivisa; indicatori di processo (livelli di aiuto, iterazioni); soglie sulla fuga della soluzione; stime di carico docente.
- #strong[Qualitativo:] trascrizioni dei dialoghi, note di osservazione, questionari aperti di esperienza e gradimento, revisione in cieco tra docenti.
- #strong[Integrazione:] confrontare esiti di prestazione con la tenuta maieutica del tutor e con la sostenibilità operativa; non presentare un miglioramento su un piccolo campione come prova causale definitiva, ma come evidenza situata e replicabile.

La popolazione ridotta del primo pilota (cinque studenti) non autorizza generalizzazioni ampie; autorizza invece a misurare con rigore fattibilità, accettabilità e segnali di apprendimento, e a documentare in modo trasparente i dati su cui poggiano le conclusioni.

#horizontalrule

== Sintesi delle aree ancora aperte nella letteratura
<sec-sintesi-lacune>
Rispetto al profilo di Socratic-DB, la letteratura consultata risulta:

- #strong[solida] su ITS e CBM per SQL, su errori e misconcezioni SQL, su opportunità e rischi degli LLM nella programmazione introduttiva;
- #strong[in rapida crescita] sulle conseguenze dell'IA generativa senza vincoli (#emph[learning penalty], #emph[metacognitive laziness], riduzione della persistenza e della disponibilità a sospendere il giudizio) e, in parallelo, su tutor AI progettati secondo principi pedagogici espliciti;
- #strong[in evoluzione] sull'#emph[assistance dilemma] per tutor LLM (Eduardo: trasferimento prossimo (#emph[near transfer]) mascherato e barriere anti-consegna della soluzione in matematica; da non confondere con la prova di trasferimento su carta di Socratic-DB) @macina2026eduardo, ancora da verificare su progettazione di basi di dati e su studenti reali in secondaria;
- #strong[ancora limitata] su tutor socratici basati su LLM per la #emph[progettazione completa] di basi di dati (dall'analisi dei requisiti allo schema e alle query) nella scuola secondaria; sul piano della pratica ingegneristica, invece, il comportamento maieutico risulta già codificato in skill riusabili anche fuori dalla scuola (Jane Street, #ref(<sec-jane-street-socratic-tutor>, supplement: [Sezione])), il che documenta la fattibilità formale del disegno ma non la sua efficacia con studenti;
- #strong[poco collegata], nel dominio delle basi di dati, alla letteratura di psicologia cognitiva su #emph[cognitive offloading], #emph[self-explanation] e carico cognitivo, e agli studi HCI su trasparenza dell'aiuto e metacognizione.

Le evidenze recenti @bastani2025guardrails@stromberg2026penalty@fan2025metacognitive@liu2026persistence@marcoccia2026idontknow@lehmann2025classroom@prather2024widening rafforzano la scelta di vincoli al tutor, livelli di aiuto e prova di trasferimento senza dispositivi; #cite(<kestin2025aitutoring>, form: "prose") indica che un tutor #emph[ben progettato] può superare anche forme di #emph[active learning] in aula. Restano da verificare, nel dominio specifico delle basi di dati e nel contesto italiano della secondaria, tenuta maieutica, trasferimento e sostenibilità per il docente. Queste lacune motivano la sperimentazione empirica descritta nel protocollo e orientano le scelte di misura (processo, fuga della soluzione, trasferimento senza dispositivi), in continuità concettuale con l'idea di valutare ciò che lo studente sa fare #emph[senza] il tutor.

#horizontalrule

== Quadro normativo (rinvio)
<sec-quadro-normativo-scuola>
L'uso di strumenti di IA in contesti scolastici richiede la valutazione del trattamento dei dati personali e delle finalità del sistema, in coerenza con il GDPR @gdpr2016 e con il regolamento europeo sull'IA @eu_ai_act_2024. In Socratic-DB la scelta progettuale è che il sistema non assegni voti né sostituisca il docente nelle decisioni valutative. L'approfondimento operativo (base giuridica, consenso, DPO, misure di sicurezza, classificazione del sistema rispetto all'AI Act) è trattato nel capitolo sulla normativa e sicurezza.

#horizontalrule

= Specifica pedagogica
<sec-specifica-pedagogica>
== Destinatari
<sec-destinatari>
#strong[Destinatari primari (Istituto proponente e fase iniziale della sperimentazione)] \ Studenti del secondo biennio e del quinto anno dell'#strong[Istituto Tecnico Economico], indirizzo «Amministrazione, Finanza e Marketing», articolazione #strong[«Sistemi Informativi Aziendali» (SIA, codice ITSI)].

#strong[Destinatari in contesti di trasferibilità] \ Il percorso è progettato in modo da poter essere ripreso anche in Istituti Tecnici Tecnologici, indirizzo Informatica e Telecomunicazioni, articolazione Informatica (ITIA), e in corsi universitari introduttivi di basi di dati. Tali contesti non costituiscono la popolazione iniziale della sperimentazione presso l'Istituto proponente.

Il sistema tiene conto dei quadri di riferimento e dei nuclei fondanti della Seconda Prova scritta dell'Esame di Stato per le discipline d'indirizzo (progettazione concettuale, logica e fisica di basi di dati; linguaggi per basi di dati).

#strong[Destinatari secondari / adattati] \ Classi del #strong[Liceo Scientifico opzione Scienze Applicate]. Per queste classi il percorso è limitato alle fasi di analisi dei requisiti e modellazione concettuale Entità-Associazioni (E/R), con eventuale traduzione verso lo schema relazionale e individuazione dei vincoli in termini concettuali. #strong[Non] si prevede la scrittura né l'esecuzione di SQL.

La sperimentazione può inoltre essere estesa e adattata come supporto all'auto-apprendimento guidato in un primo corso universitario di «Basi di Dati».

Il Pilota 1 coinvolge cinque studenti della classe 5A Mod SIA, in modalità individuale (trascrizioni attribuibili, prova di trasferimento individuale). In usi successivi con classi più numerose, il lavoro a coppie richiede una regola esplicita di attribuzione del dialogo e delle motivazioni, da definire prima dell'uso.

== Prerequisiti
<sec-prerequisiti>
- #strong[Matematica e logica di base]:
  - concetti elementari di teoria degli insiemi (rappresentazione, appartenenza, unione, intersezione, differenza/complementazione, prodotto cartesiano e concetto di relazione);
  - fondamenti di logica proposizionale (valori di verità, connettivi #NormalTok("NOT");, #NormalTok("AND");, #NormalTok("OR");, implicazione) e nozione intuitiva di predicato e quantificazione, quanto basta per leggere vincoli e condizioni di selezione.
- #strong[Concetti introduttivi di modellazione e basi di dati]:
  - comprensione intuitiva del modello concettuale (entità, associazione, attributo, cardinalità min/max e concetti base di gerarchia/specializzazione);
  - strutture del modello relazionale: relazione, tupla e attributo (in linguaggio informale tabella, riga e colonna), chiave primaria, chiave esterna e vincoli di integrità fondamentali.
- #strong[Linguaggio SQL di base] (solo per gli indirizzi tecnici):
  - familiarità elementare, in ingresso, con interrogazioni semplici (#NormalTok("SELECT");, #NormalTok("FROM");, #NormalTok("WHERE");) su schemi già dati; scrivere e motivare query proprie, anche con #NormalTok("JOIN");, aggregazioni e sottoquery, è l'obiettivo O7 in uscita, non un prerequisito.
- #strong[Competenze digitali e strumentali]:
  - uso base di un editor di testo o ambiente di sviluppo (IDE);
  - familiarità con gli strumenti di Google Workspace for Education (Classroom, Drive) utilizzati nel Pilota 1.

=== Struttura del glossario dei termini
<struttura-del-glossario-dei-termini>
Il glossario (derivato dall'analisi nomi-verbi, fase 2) adotta la struttura consolidata nell'ingegneria dei requisiti e nella modellazione di basi di dati; il formato di consegna è specificato in Appendice B:

#table(
  columns: (35%, 65%),
  align: (auto,auto,),
  table.header([Campo], [Descrizione],),
  table.hline(),
  [#strong[Termine]], [Nome del concetto],
  [#strong[Definizione]], [Descrizione chiara e contestuale],
  [#strong[Sinonimi]], [Altri nomi usati per lo stesso concetto],
  [#strong[Omonimi / Da non confondere]], [Termini simili ma con significato diverso],
  [#strong[Classificazione]], [Entità / Attributo / Associazione / Scartato (con motivazione)],
  [#strong[Termini correlati]], [Concetti collegati nel dominio],
)
== Obiettivi di apprendimento
<sec-obiettivi-apprendimento>
Al termine lo studente è in grado di, #strong[autonomamente e senza tutor]:

- #strong[O1.] Ricavare da una traccia i dati, le operazioni e i vincoli (espliciti e impliciti), distinguendo ciò che è dichiarato da ciò che è assunto.
- #strong[O2.] Costruire un modello concettuale Entità-Associazioni (E/R) con entità, attributi, associazioni, cardinalità minime e massime, e motivare ogni scelta. La notazione adottata è dichiarata dal docente prima del percorso (per la Seconda Prova conta la coerenza con i quadri di riferimento) e resta la stessa in tutte le consegne.
- #strong[O3.] Distinguere i vincoli rappresentabili nello schema da quelli che richiedono altri meccanismi (#NormalTok("CHECK");, #NormalTok("UNIQUE");, trigger, controllo applicativo).
- #strong[O4.] Tradurre il modello concettuale in schema relazionale scegliendo strategie adeguate per gerarchie, associazioni 1:1 opzionali e obbligatorie, associazioni 1:N e associazioni N:M, trattando i valori nulli e verificando la normalizzazione (1NF, 2NF, 3NF; BCNF se giustificata).
- #strong[O5.] Codificare lo schema usando i costrutti del #emph[Data Definition Language] (DDL) di SQLite, con tipi e vincoli appropriati. #emph[\(Solo indirizzi tecnici)]
- #strong[O6.] Costruire dati di test significativi, inclusi casi limite, nulli e assenza di corrispondenze, codificandoli con istruzioni del #emph[Data Manipulation Language] (DML) di SQLite. #emph[\(Solo indirizzi tecnici)]
- #strong[O7.] Scrivere query SQL corrette, verificarle su dati propri e motivarne la correttezza. #emph[\(Solo indirizzi tecnici)]
- #strong[O8.] Rivedere la propria soluzione a partire da un feedback e giustificare la modifica. Apprendere un modello di sviluppo iterativo in cui la critica di ogni scelta conduce a un modello via via più completo, pertinente, minimale, intelligibile e coerente.

Per il #strong[Liceo Scientifico Scienze Applicate] gli obiettivi si limitano a O1, O2 e a O3 in forma concettuale --- distinguere i vincoli rappresentabili nello schema da quelli che richiedono altri meccanismi, senza nominare costrutti SQL --- e, se ritenuto opportuno, a una versione semplificata di O4. O8 resta trasversale per tutti i percorsi.

== Ruoli
<sec-ruoli>
=== Docente
<docente>
- Sceglie o inserisce la traccia (dal catalogo delle Seconda Prove dell'Esame di Stato, da prove d'Istituto o da tracce revisionate) e valida i requisiti.
- Decide la sequenza, i tempi e i livelli di aiuto massimi consentiti.
- Osserva il lavoro in classe, raccoglie le trascrizioni dei dialoghi e gli elaborati secondo le regole di consenso e protezione dei dati del capitolo normativo (#ref(<sec-normativa-sicurezza>, supplement: [Capitolo])).
- #strong[È l'unico a esprimere valutazioni sommative.] Conduce la prova individuale di trasferimento (su carta, senza dispositivi elettronici), uguale per partecipanti e non partecipanti al pilota.
- Partecipa alla correzione pseudonimizzata insieme a un secondo docente; con cinque studenti il «cieco» è parziale (grafia e stile riconoscibili) e va dichiarato come limite, con procedura di gestione del disaccordo tra correttori.
- Monitora il carico di lavoro proprio e dei colleghi sperimentatori.

=== LLM (tutor socratico)
<llm-tutor-socratico>
- Compito principale: condurre un dialogo maieutico attraverso domande, controesempi ed elicitazione progressiva dei vincoli, rispettando i livelli di aiuto L0--L4.
- Non assegna voti né punteggi, non dichiara «superato/non superato», non fornisce la soluzione completa. La checklist di padronanza è valutazione formativa e va presentata come tale, mai come esito.
- Non esegue SQL né valuta la correttezza formale (questo compito, quando presente, è riservato ai controlli deterministici o al docente).
- Dichiara esplicitamente quando un suo parere (per esempio su una cardinalità) è non vincolante, distinguendo errori oggettivi, decisioni progettuali e correttezza semantica secondo il protocollo (#ref(<sec-errori-decisioni>, supplement: [Sezione])).
- Se incerto, invita lo studente a rivolgersi al docente.

=== Sistema deterministico (quando attivo nei piloti successivi)
<sistema-deterministico-quando-attivo-nei-piloti-successivi>
- Valida formati, esegue controlli strutturali e, nei piloti più avanzati, opera su schema e query in ambiente isolato.
- Produce diagnosi vincolanti #strong[per il tutor linguistico], che non può contraddire, ma sempre ribaltabili dal docente: un controllo può respingere una soluzione valida, e in quel caso prevale il giudizio del docente, con contestazione registrata.
- Non sostituisce mai il giudizio del docente.

== Verifica dell'apprendimento: prodotto, processo, trasferimento
<sec-verifica-apprendimento>
La qualità della soluzione finale non dimostra da sola che lo studente l'abbia compresa. Si raccolgono evidenze distinte:

#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Dimensione], [Evidenza], [Fonte],),
  table.hline(),
  [Qualità progettuale], [Schema corretto, completo, pertinente, minimale], [Lettura del docente (+ eventuali controlli deterministici)],
  [Ragionamento], [Motivazioni di cardinalità, chiavi e vincoli], [Testi prodotti dallo studente + dialogo],
  [Revisione], [Correzione autonoma dopo feedback], [Storia delle revisioni e livelli di aiuto richiesti],
  [Competenza SQL (solo indirizzi tecnici)], [Query corrette su dati significativi], [Elaborati + eventuale esecuzione controllata],
  [#strong[Trasferimento]], [Soluzione di una traccia nuova, #strong[senza assistenza]], [Prova individuale #strong[su carta], senza dispositivi elettronici, valutata dal docente],
)
La prova di trasferimento #strong[entra nella valutazione sommativa]. Gli elaborati intermedi prodotti con il tutor #strong[non entrano] nella valutazione sommativa.

Tempi, criteri di successo per obiettivo e prerequisiti del docente sono definiti nel protocollo didattico e in quello di sperimentazione; qui si fissa solo il quadro. Il dialogo è testuale: per studenti con BES/DSA vanno previsti, con il docente di sostegno e il PDP/PEI, tempi dilatati, lettura ad alta voce o dettatura dove consentite e la stessa prova di trasferimento con le misure compensative previste, senza che il tutor diventi strumento compensativo non dichiarato.

== Rischi didattici e contromisure
<sec-rischi-didattici>
- #strong[Delega cognitiva (#emph[cognitive offloading]).] \ #emph[Contromisura:] livelli di aiuto espliciti L0--L4; obbligo di motivazione scritta; prova di trasferimento su carta senza dispositivi.

- #strong[Tutor come sistema di sblocco.] \ #emph[Contromisura:] nessuna soglia automatica di avanzamento; i punti aperti restano visibili; valutazione esclusivamente umana.

- #strong[Sovraccarico cognitivo o di tempo.] \ #emph[Contromisura:] limitazione iniziale a cinque studenti; monitoraggio dei tempi; adattamento degli obiettivi per il Liceo.

- #strong[Disomogeneità tra indirizzi.] \ #emph[Contromisura:] percorso completo per SIA (e, in trasferibilità, ITIA); percorso ridotto (solo fasi iniziali) per il Liceo Scientifico Scienze Applicate.

= Protocollo didattico
<sec-protocollo-didattico>
== Il percorso: nove fasi in cinque consegne
<sec-percorso-consegne>
Il percorso ha #strong[nove fasi] di verifica, raggruppate in #strong[cinque consegne] per contenere il carico di consegna e di tracciamento. Le prime quattro consegne si svolgono con il tutor; la quinta è individuale e senza tutor. Ogni consegna mantiene file e criteri distinti per ciascuna fase che contiene, così lo stato di padronanza resta per competenza. Il percorso distingue progettazione concettuale e logica, chiarisce i vincoli e introduce verifiche effettive dell'esecuzione SQL.

#table(
  columns: (25%, 25%, 25%, 25%),
  align: (auto,auto,auto,auto,),
  table.header([Consegna], [Fasi], [Contenuto], [Automazione],),
  table.hline(),
  [C1. Requisiti e glossario], [1--2], [File di requisiti e glossario], [Controllo deterministico di copertura rispetto alla checklist validata dal docente (termini e sinonimi attesi, definizioni non circolari); il tutor pone le domande],
  [C2. Progettazione concettuale], [3--4], [Modello E/R e vincoli del dominio, in sezioni distinte (ogni vincolo con tipo e formulazione)], [Validatore e test di scenario; il tutor conduce l'elicitazione dei vincoli],
  [C3. Progettazione logica e normalizzazione], [5], [Modello relazionale e meccanismo previsto per ciascun vincolo], [Calcolo deterministico delle forme normali; il tutor discute le ridondanze],
  [C4. Implementazione e interrogazione SQL], [6--8], [DDL, dati, query], [Ambiente SQLite isolato con esecuzione immediata e diagnosi; i tre punti di verifica restano distinti],
  [C5. Prova di trasferimento], [9], [Traccia nuova], [Nessuna: prova individuale in aula, valutata dal docente],
)
I criteri di ciascuna fase sono i seguenti:

#table(
  columns: (20%, 20%, 20%, 20%, 20%),
  align: (auto,auto,auto,auto,auto,),
  table.header([\#], [Fase], [Attività dello studente], [Criteri verificabili (esempi)], [Controllo],),
  table.hline(),
  [1], [Requisiti], [Elenca dati da memorizzare, operazioni richieste, vincoli espliciti e impliciti, ambiguità da chiarire], [Copertura delle voci della checklist; vincoli impliciti individuati; ambiguità motivate], [Checklist validata dal docente; domande del tutor],
  [2], [Nomi-verbi e glossario], [Estrae concetti candidati e li definisce senza assumere che ogni nome sia entità e ogni verbo associazione], [Ogni voce ha definizione non circolare; sinonimi/omonimi dichiarati; motivazione della classificazione], [Controllo di presenza e di circolarità semplice; tutor sul resto],
  [3], [Modello concettuale E/R], [Entità, attributi, associazioni, cardinalità min/max, identificatori], [Schema valido nel formato; ogni entità ha identificatore; ogni elemento tracciabile a un requisito; cardinalità motivate], [Validatore (struttura); domande e controesempi del tutor sulle cardinalità, non vincolanti],
  [4], [Vincoli del dominio], [Classifica i vincoli: rappresentati nello schema, CHECK/UNIQUE, inter-relazione o temporali (trigger/applicativo)], [Ogni vincolo ha tipo, formulazione non ambigua e meccanismo previsto; i temporali definiscono intervallo, sovrapposizione e concorrenza], [Checklist; tutor conduce l'elicitazione],
  [5], [Modello relazionale], [Applica le regole di traduzione; PK, FK, nullabilità, N:M, gerarchie, 1:1; dipendenze funzionali], [Nessuna FK orfana; PK in ogni tabella; N:M risolte; nulli coerenti con le partecipazioni minime; 1NF/2NF/3NF verificate sulle dipendenze dichiarate], [Validatore + calcolo deterministico delle forme normali],
  [6], [Implementazione SQL (DDL)], [Scrive il DDL SQLite con tipi e vincoli. Se il docente abilita la traduzione automatica, il DDL è generato deterministicamente dal modello relazionale consegnato e lo studente lo analizza e lo commenta], [DDL eseguibile; struttura (#NormalTok("PRAGMA table_info");, #NormalTok("foreign_key_list");) coerente con lo schema relazionale; violazioni attese, derivate dallo schema, rifiutate], [Esecuzione reale + test negativi derivati dallo schema],
  [7], [Popolamento e test], [Scrive INSERT significativi: casi limite, nulli, assenze di corrispondenza. Se il docente abilita la generazione automatica, la LLM propone i dati di test coerenti con lo schema dello studente, che li verifica e li integra con casi propri], [Dati accettati dal DDL; copertura strutturale derivata da cardinalità e vincoli dichiarati (v. sotto); casi invalidi derivati dallo schema rifiutati], [Esecuzione reale + controlli di copertura derivati dallo schema],
  [8], [Query e verifica], [Scrive, esegue e motiva le query; esamina il risultato ottenuto sui dati di test], [Query eseguibile; risultato esaminato e discusso; motivazione della scelta di JOIN/aggregazione; con schema canonico, confronto specificato sotto], [Esecuzione reale + parere non vincolante del tutor sul risultato],
  [9], [Prova di trasferimento], [Affronta una traccia nuova, individualmente e senza tutor], [Rubrica del docente per O1--O7], [Docente],
)
=== Sulla generazione automatica
<sulla-generazione-automatica>
Per impostazione predefinita lo studente scrive DDL e INSERT: sono competenze da acquisire (O5, O6). Il docente può abilitare, per singolo esercizio, due scorciatoie:

- #strong[DDL (fase 6):] generato da un #emph[generatore deterministico] (non dalla LLM) a partire dallo schema relazionale, solo dopo che lo schema ha superato le verifiche indipendenti; la struttura ottenuta è poi confrontata con lo schema.
- #strong[Dati di test (fase 7):] la LLM propone le istruzioni INSERT per lo schema dello studente (valori plausibili, senza dati personali reali). Lo script è accettato solo se supera una #emph[verifica deterministica] derivata dallo schema: esecuzione senza errori sul DDL dello studente con chiavi esterne attive, copertura strutturale derivata da cardinalità e vincoli dichiarati, rifiuto dei casi invalidi. Se la verifica fallisce lo script non è consegnato: si rigenera (fino a un numero massimo di tentativi) oppure si segnala al docente.

Quando una scorciatoia è attiva, la competenza corrispondente non è esercitata in quella consegna e va verificata nella fase 9. Le due scorciatoie sono #strong[generazione assistita abilitata dal docente], non una deroga al divieto di soluzione: il DDL generato si analizza e commenta, gli INSERT proposti si verificano e integrano.

La #strong[copertura dei dati di test si deriva da cardinalità e vincoli dichiarati], non da un elenco fisso: un «genitore senza figli» viola una partecipazione minima 1, valori ripetuti possono violare un UNIQUE, un NULL in colonna nullabile può far passare un CHECK (in SQLite un CHECK su NULL non fallisce). I casi limite attesi sono quindi: partecipazioni minime e massime rispettate ai bordi, nulli solo dove ammessi, valori ripetuti solo dove non vietati, e casi invalidi costruiti per violare ciascun vincolo dichiarato.

#strong[Confronto in fase 8 con schema canonico.] Il confronto deterministico richiede un'#strong[istanza logica comune]: gli stessi dati devono alimentare query dello studente e risultato atteso, altrimenti anche una query corretta risulta «non coerente» (una COUNT sui propri INSERT non è confrontabile con l'atteso su un dataset diverso, e rinominare le colonne non allinea i dati). Il docente definisce quindi l'istanza canonica e un #strong[mapping] dichiarato tra schema canonico e schema dello studente (corrispondenza tabelle e colonne, validata dal sistema): l'istanza viene caricata nello schema dello studente tramite il mapping, la query gira su quei dati e il confronto con l'atteso è insiemistico (duplicati e NULL dichiarati, ordine irrilevante senza ORDER BY; colonne rinominate in forma canonica). Il sistema notifica solo «coerente / non coerente» per operazione, senza mostrare la prima differenza: un oracolo iterativo che rivela progressivamente il risultato atteso sarebbe una fuga della soluzione per tentativi. Se mapping o istanza comune mancano, #strong[non si fa confronto deterministico]: resta il solo parere non vincolante del tutor sui dati di test dello studente.

== Errori oggettivi e decisioni progettuali
<sec-errori-decisioni>
Il sistema distingue due classi di rilievi, con trattamento diverso:

- #strong[Errori oggettivamente verificabili] nei file dello studente: formato non valido, FK verso tabella inesistente, tabella senza PK, N:M non risolta, DDL non eseguibile, violazione di un vincolo dichiarato dallo studente nel proprio schema, query non eseguibile, dipendenza funzionale dichiarata che viola la 3NF. Il tutor li segnala con certezza e li guida a correggerli.
- #strong[Decisioni progettuali con più soluzioni corrette:] attributo o entità, strategia di traduzione di una gerarchia, accorpamento o tabella separata per una 1:1, uso di chiave surrogata. Il tutor non dichiara errore; chiede di motivare, mostra le conseguenze con un controesempio e accetta ogni soluzione coerente con i requisiti.
- #strong[Correttezza semantica rispetto alla traccia] (cardinalità, entità, risultato delle query): non è verificata in modo deterministico, salvo l'uso opzionale di uno schema canonico con query attese. Il tutor formula un parere non vincolante, con domande e controesempi; l'accertamento finale spetta alla prova di trasferimento e al docente.

== Livelli di aiuto progressivi
<sec-livelli-aiuto>
#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Livello], [Forma dell'aiuto], [Quando],),
  table.hline(),
  [L0], [Solo esito dei controlli: area interessata e numero di problemi, senza dettagli], [Primo tentativo],
  [L1], [Domanda mirata sul problema specifico], [Dopo L0 se il problema persiste],
  [L2], [Controesempio dal dominio (dati concreti che violano l'intento)], [Dopo L1 non risolutivo],
  [L3], [Spiegazione del principio applicabile (non della soluzione)], [Dopo L2 o su richiesta],
  [L4], [Esempio svolto parziale su un caso analogo di altro dominio, seguito da un nuovo esercizio autonomo], [Dopo L3 o su richiesta motivata],
)
Regole: l'aiuto sale #strong[di un livello alla volta] anche su richiesta: lo studente può chiedere di salire (L3 su richiesta, L4 su richiesta motivata, cioè dichiarando che cosa ha già provato), ma non saltare da L0 a L3; la richiesta è registrata nello stato, senza penalità. Il docente può fissare per esercizio il livello massimo. Nel Pilota 1, senza controlli deterministici, L0 contiene solo area ed esito sintetico: un numero di problemi è indicato solo se proviene da controlli effettivi, mai stimato dal modello. La soluzione completa non è mai fornita.

== Ciclo di revisione
<sec-ciclo-revisione>
+ Lo studente propone una soluzione e ne spiega il motivo (campo #NormalTok("motivazione");).
+ I controlli deterministici producono le diagnosi; il tutor ne seleziona #emph[una] e pone una domanda mirata.
+ Lo studente rivede la soluzione e giustifica la modifica nel messaggio di commit.
+ Il sistema riesegue i controlli sulla proprietà interessata, con criteri espliciti.
+ Se serve, il tutor passa al livello successivo; al livello L4 propone un esempio parziale e un nuovo esercizio autonomo.
+ Dopo una spiegazione L3 o un esempio L4, il tutor #strong[ri-verifica subito la stessa idea da un'altra angolazione] (caso nuovo o controesempio), senza considerare acquisito ciò che lo studente ha appena sentito spiegare.

=== Micro-regole del dialogo maieutico
<sec-micro-regole-dialogo>
Alcune regole operative del dialogo sono recepite, in forma adattata, dalla pratica delle skill socratiche riusabili documentata nello stato dell'arte (#ref(<sec-jane-street-socratic-tutor>, supplement: [Sezione])); altre sono consapevolmente non recepite, perché incompatibili con un percorso curricolare per minorenni e con la configurazione non sommativa del sistema (valutazione formativa sì, voti no).

Regole recepite:

- #strong[Una sola domanda alla volta.] Nei turni che prevedono una domanda (L1--L4) il messaggio del tutor si chiude con la domanda e attende la risposta: niente suggerimenti, esempi di risposta o contenuto didattico aggiuntivo dopo la domanda, per non diluire il carico cognitivo né anticipare il ragionamento. Il turno #strong[L0] fa eccezione: contiene solo l'esito sintetico, senza domanda.
- #strong[Tipologie di domanda.] Le domande fanno, a seconda del momento: prevedere un esito (per esempio il risultato di una query o l'effetto di una cardinalità), spiegare il perché di una scelta, trovare l'errore in un'affermazione plausibile ma falsa, applicare un principio a un caso nuovo, collegare due fasi (per esempio una cardinalità E/R e la nullabilità della chiave esterna corrispondente).
- #strong[Risposte vaghe approfondite, non accreditate.] Una risposta vaga o parzialmente corretta non è trattata come corretta: il tutor approfondisce, senza attribuire allo studente intuizioni che non ha espresso. Dopo due approfondimenti senza progresso sale di un livello di aiuto; se lo studente è frustrato o bloccato oltre L4, propone una pausa e il rinvio al docente, senza penalità. Simmetricamente, una scelta corretta può essere messa alla prova con un controesempio («regge anche se…?»), perché va saputa difendere, con tono di supporto e non di pressione.
- #strong[Diagnosi leggera a inizio fase.] All'avvio di una consegna il tutor può porre due o tre domande esplorative sulla fase corrente per proporre un punto di partenza; non assegna livelli né punteggi, e docente e studente possono correggere la proposta. La diagnosi formale resta il pre-test del docente.
- #strong[Ripasso intercalato.] Nelle fasi successive il tutor ri-propone senza preavviso, in forma breve, un punto delle fasi precedenti (per esempio una cardinalità durante la progettazione logica). Se il richiamo fallisce, il punto è marcato #strong[«da rivedere»] --- un'etichetta temporanea sul singolo punto, non un quarto stato della checklist --- e viene ripreso, senza penalità e senza abbassare alcun punteggio, che non esiste; lo stato della competenza si aggiorna solo secondo le regole di #ref(<sec-padronanza>, supplement: [Sezione]).
- #strong[Verifica dell'output effettivo.] Dove è possibile eseguire (DDL, dati, query), si verifica ciò che lo studente ha effettivamente prodotto e ottenuto, non la sua descrizione di ciò che avrebbe dovuto accadere; la previsione dichiarata prima dell'esecuzione è confrontata con l'esito.
- #strong[Non-persona.] Il tutor dichiara all'apertura, e ricorda quando il dialogo lo richiede, di non essere umano; non simula amicizia, empatia o continuità affettiva, non usa meccanismi persuasivi per massimizzare il coinvolgimento e rimanda sempre al docente per ciò che esula dal compito (fondazione in #ref(<sec-ia-benessere>, supplement: [Sezione])).
- #strong[Comandi espliciti per lo studente.] «Mostra i progressi» restituisce la checklist descrittiva per competenza (O1--O7), con la fase corrente indicata; «più facile» / «più difficile» regola la difficoltà entro la fase corrente; «salva lo stato» produce un blocco di ripresa pseudonimizzato (fase e consegna correnti, stato della checklist, misconcezioni emerse, livello di aiuto massimo usato, prossimo passo), senza dati personali, da incollare in una nuova sessione per riprendere il percorso.

Regole non recepite:

- #strong[Nessuna deroga «dimmelo e basta».] Alla richiesta esplicita della soluzione il tutor non sospende il modo socratico e non salta i livelli: resta al livello corrente e offre al massimo il passo successivo consentito dalla progressione e dal livello massimo del docente (principio teorico L3 solo se raggiunto per progressione o richiesto da L2; esempio isomorfo L4 solo dopo L3 o su richiesta motivata da L3). Una deroga su richiesta riaprirebbe esattamente la delega cognitiva che il protocollo vuole contrastare.
- #strong[Nessuna mappa numerica delle competenze rivolta allo studente.] Livelli 0--5 e percentuali di padronanza sono sostituiti dalla checklist descrittiva (#ref(<sec-padronanza>, supplement: [Sezione])), coerente con il divieto di voti e punteggi.
- #strong[Nessuna valutazione finale del tutor.] L'accertamento resta la prova di trasferimento su carta, valutata dal docente.

== Padronanza per competenza
<sec-padronanza>
Per ogni competenza (O1--O7) il sistema mostra, non un punteggio, ma lo stato di una checklist di criteri verificabili, con tre stati descrittivi:

- #strong[Da lavorare:] uno o più criteri oggettivi non soddisfatti.
- #strong[In sviluppo:] criteri oggettivi soddisfatti solo con aiuto di livello ≥ L3.
- #strong[Acquisito sotto guida:] criteri soddisfatti con aiuto ≤ L2 e motivazioni presenti.

La checklist è #strong[per competenza] (O1--O7); le fasi sono il luogo in cui la competenza si esercita. Corrispondenza: O1↔fasi 1--2, O2↔fase 3, O3↔fase 4, O4↔fase 5, O5↔fase 6, O6↔fase 7, O7↔fase 8. O8 (revisione argomentata) è trasversale alle fasi 1--8, non ha stato di checklist ed è accertato dalla rubrica del docente e dalla fase 9. Il livello di aiuto massimo usato si registra per competenza.

Transizioni: criteri non soddisfatti → «da lavorare»; criteri soddisfatti solo con aiuto ≥ L3, oppure senza motivazioni → «in sviluppo»; criteri soddisfatti con aiuto ≤ L2 e motivazioni presenti → «acquisito sotto guida», subordinato alla verifica senza aiuto qui sotto. Un successo alla ri-verifica subito dopo L3/L4 conferma «in sviluppo», non basta per «acquisito sotto guida».

Uno stato si aggiorna solo su #strong[prestazioni dimostrate]: in particolare, «acquisito sotto guida» richiede almeno una verifica in cui lo studente applichi il criterio senza aiuto immediatamente precedente (richiamo non sollecitato, caso nuovo o ripasso intercalato riuscito), non la sola ripetizione corretta subito dopo una spiegazione L3 o un esempio L4. Questi stati sono #strong[valutazione formativa] --- indicatori di processo per studente e docente --- non voti né punteggi, e non entrano nella valutazione sommativa. L'acquisizione effettiva è accertata solo dalla fase 9. L'avanzamento è libero: il tutor può consigliare di tornare su un punto aperto, ma l'unico blocco è tecnico (non si può scrivere il DDL senza uno schema relazionale analizzabile sul piano sintattico dal parser e verificabile sul piano semantico dal validatore).

== Precisazioni tecniche incorporate
<sec-precisazioni-tecniche>
- #strong[Nomi e verbi:] euristica, non algoritmo. La classificazione dipende dal significato nel dominio; il tutor non la «corregge», chiede di motivarla.
- #strong[Gerarchie:] l'eliminazione non è regola universale; si valutano accorpamento nella superclasse, nelle sottoclassi o tabelle separate, in base a copertura, disgiunzione e accessi.
- #strong[Relazioni 1:1:] non si accorpano sempre. Si considerano partecipazione obbligatoria, nullabilità, UNIQUE sulla FK e dipendenze.
- #strong[Normalizzazione:] 1NF, 2NF, 3NF sempre; BCNF solo se giustificata dalla traccia. La 4NF non è richiesta salvo previsione curricolare.
- #strong[Valori nulli:] trattati già nella modellazione (partecipazione minima 0 o 1, attributi opzionali), poi tradotti in NOT NULL o in attributi nullabili.
- #strong[Vincoli temporali:] es. «un medico non può visitare due pazienti nella stessa ora» richiede di definire intervallo (inizio/fine, aperto/chiuso), sovrapposizione e concorrenza. Un CHECK SQLite non può verificare vincoli su più righe: servono UNIQUE su slot discreti, trigger o controllo applicativo, e il test deve verificarlo.

== Metriche separate
<sec-metriche-separate>
+ #strong[Qualità del modello]: completezza, minimalità e pertinenza sono giudizi semantici rispetto ai requisiti del docente (parere del tutor su richiesta, lettura del docente su campione), non grandezze calcolate; i controlli deterministici calcolano solo correttezza oggettiva e forme normali sulle dipendenze dichiarate. Nessuna percentuale è mostrata allo studente.
+ #strong[Qualità della spiegazione] (letta dal docente su campione, con rubrica a 3 livelli): la motivazione cita requisiti, conseguenze, alternative scartate.
+ #strong[Padronanza dello studente:] prova di trasferimento e capacità di revisione (dai commit).

Le tre misure non sono sommate in un punteggio unico.

== Sostenibilità per il docente
<sec-sostenibilita-docente>
Il carico di lavoro è un vincolo di progetto: un protocollo che richiede ore di preparazione per ogni traccia non è applicabile in classi numerose e con tempi stretti. L'automazione riduce solo la preparazione e la lettura; la valutazione resta esclusivamente umana.

=== Pacchetto minimo e pacchetto esteso
<pacchetto-minimo-e-pacchetto-esteso>
Il materiale richiesto al docente è ridotto all'essenziale; il resto si deriva dai file dello studente.

#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Elemento], [Pacchetto minimo (predefinito)], [Pacchetto esteso (opzionale)],),
  table.hline(),
  [Traccia], [Sì], [Sì],
  [Checklist dei requisiti (5--10 voci), proposta dallo strumento d'autore e validata], [Sì], [Sì],
  [Test negativi e copertura dei dati], [Derivati dallo schema dello studente], [Derivati dallo schema dello studente],
  [Risultato delle query (fase 8)], [Parere non vincolante del tutor su dati di test dello studente o proposti dal modello linguistico], [Schema canonico, dataset e query attese: controllo deterministico dei risultati, riusabile dal catalogo],
  [Soluzioni alternative e scenari di test], [No], [Solo nel golden set di ricerca],
)
=== Strumento d'autore (AI dietro le quinte)
<strumento-dautore-ai-dietro-le-quinte>
Il docente inserisce la traccia, senza soluzione. Lo strumento propone la checklist dei requisiti e, per il pacchetto esteso, schema canonico, dataset e query attese. Controlli deterministici ne verificano la coerenza interna. Il docente valida o affina il pacchetto, che viene poi congelato e versionato. Il materiale generato da un LLM non è affidabile per sé: la validazione umana è obbligatoria.

=== Catalogo di schemi-tipo
<catalogo-di-schemi-tipo>
Domini ricorrenti (prenotazioni e ticketing, e-commerce, gestione ospedaliera, biblioteca e prestiti) con checklist, errori tipici e, per alcuni domini, schema canonico con dataset e query attese già pronti. Il docente sceglie il modello e lo adatta alla traccia.

=== Tracce iniziali
<tracce-iniziali>
Le prove degli Esami di Stato sono una fonte primaria di tracce; metadati, diritti d'uso e pipeline del catalogo sono in Appendice B (#ref(<sec-catalogo-tracce>, supplement: [Sezione])), che è la sede unica di questi dettagli. Prima dell'uso si verificano note legali e licenza della fonte. Materiali editoriali con soluzione possono servire per esercizi e confronti, mai come traccia inedita o prova di trasferimento. Per la fase 9 non si usano tracce pubbliche di cui circolano soluzioni online (e che un LLM può aver visto in addestramento): si adattano (dominio, requisiti, vincoli) o se ne scrivono di inedite.

#table(
  columns: (12.5%, 12.5%, 12.5%, 12.5%, 12.5%, 12.5%, 12.5%, 12.5%),
  align: (auto,auto,auto,auto,auto,auto,auto,auto,),
  table.header([Indirizzo], [Anno], [Sessione], [Codice], [Disciplina], [Traccia / dominio nel PDF], [Markdown], [PDF e fonte],),
  table.hline(),
  [ITC -- Programmatori], [2007], [Ordinaria], [M733], [Informatica Generale ed Applicazioni Gestionali], [Studio medico associato: medici, visite, pazienti e prestazioni], [#link("../../tracce/mim-2006-07-itc-ordinaria-m733.md")[mim-2006-07-itc-ordinaria-m733.md]], [#link("https://www.istruzione.it/esame_di_stato/Secondo_Ciclo/tracce_prove_scritte/2007/M733.PDF")[Ministero]],
  [ITC -- Programmatori], [2009], [Ordinaria], [M733], [Informatica Generale ed Applicazioni Gestionali], [Casa editrice di riviste specialistiche, abbonati e punti vendita], [#link("../../tracce/mim-2008-09-itc-ordinaria-m733.md")[mim-2008-09-itc-ordinaria-m733.md]], [#link("https://www.istruzione.it/esame_di_stato/Secondo_Ciclo/tracce_prove_scritte/2009/M733.pdf")[Ministero]],
  [ITC -- Programmatori], [2011], [Ordinaria], [M733], [Informatica Generale ed Applicazioni Gestionali], [Agenzia immobiliare e affitti brevi con prenotazioni online], [#link("../../tracce/mim-2010-11-itc-ordinaria-m733.md")[mim-2010-11-itc-ordinaria-m733.md]], [#link("https://www.istruzione.it/esame_di_stato/Secondo_Ciclo/tracce_prove_scritte/2011/M733.pdf")[Ministero]],
  [ITC -- Programmatori], [2013], [Ordinaria], [M733], [Informatica Generale ed Applicazioni Gestionali], [Biglietteria online per un museo e le sue esposizioni], [#link("../../tracce/mim-2012-13-itc-ordinaria-m733.md")[mim-2012-13-itc-ordinaria-m733.md]], [#link("https://www.istruzione.it/esame_di_stato/Secondo_Ciclo/tracce_prove_scritte/2013/allegati/M733.pdf")[Ministero]],
  [ITIA -- Informatica], [2015], [Simulazione / esempio], [M963], [Informatica], [Consorzio caseario: produzione, vendite e caseifici], [#link("../../tracce/mim-2014-15-itia-esempio-m963.md")[mim-2014-15-itia-esempio-m963.md]], [#link("https://www.istruzione.it/esame_di_stato/201415/Istituti%20tecnici/Esempio%20di%20prova/M963_SIM.pdf")[Ministero]],
  [ITIA -- Informatica], [2015], [Ordinaria], [M963], [Informatica], [Web community per condividere e commentare eventi dal vivo], [#link("../../tracce/mim-2014-15-itia-ordinaria-m963.md")[mim-2014-15-itia-ordinaria-m963.md]], [#link("https://www.istruzione.it/esame_di_stato/201415/Istituti%20tecnici/Ordinaria/M963_ORD.pdf")[Ministero]],
  [ITIA -- Informatica], [2015], [Suppletiva], [M963], [Informatica], [Rete di centri e prestito di risorse multimediali], [#link("../../tracce/mim-2014-15-itia-suppletiva-m963.md")[mim-2014-15-itia-suppletiva-m963.md]], [#link("https://www.istruzione.it/esame_di_stato/201415/Istituti%20tecnici/Suppletiva/M963_SUP.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2016], [Esempio di prova], [M967], [Informatica], [Azienda di abbigliamento e tracciamento dei capi nei punti vendita (Gamma)], [#link("../../tracce/mim-2015-16-itsi-esempio-m967.md")[mim-2015-16-itsi-esempio-m967.md]], [#link("https://www.istruzione.it/esame_di_stato/201516/Istituti%20tecnici/Esempio%20di%20prova/M967_SIM16.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2016], [Ordinaria], [M967], [Informatica], [City2City -- Collegamenti passeggeri verso città europee], [#link("../../tracce/mim-2015-16-itsi-ordinaria-m967.md")[mim-2015-16-itsi-ordinaria-m967.md]], [#link("https://www.istruzione.it/esame_di_stato/201516/Istituti%20tecnici/Ordinaria/M967_ORD16.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2016], [Straordinaria], [M967], [Informatica], [Sessione straordinaria 2016], [#link("../../tracce/mim-2015-16-itsi-straordinaria-m967.md")[mim-2015-16-itsi-straordinaria-m967.md]], [#link("https://www.istruzione.it/esame_di_stato/201516/Istituti%20tecnici/Straordinaria/M967_STR16.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2016], [Suppletiva], [M967], [Informatica], [Sessione suppletiva 2016], [#link("../../tracce/mim-2015-16-itsi-suppletiva-m967.md")[mim-2015-16-itsi-suppletiva-m967.md]], [#link("https://www.istruzione.it/esame_di_stato/201516/Istituti%20tecnici/Suppletiva/M967_SUP16.pdf")[Ministero]],
  [ITIA -- Informatica], [2017], [Ordinaria], [I044], [Informatica], [Seconda prova ITIA 2017 ordinaria], [#link("../../tracce/mim-2016-17-itia-ordinaria-i044.md")[mim-2016-17-itia-ordinaria-i044.md]], [#link("https://www.istruzione.it/esame_di_stato/201617/Istituti%20tecnici/Ordinaria/I044_ORD17.pdf")[Ministero]],
  [ITIA -- Informatica], [2017], [Straordinaria], [I044], [Informatica], [Seconda prova ITIA 2017 straordinaria], [#link("../../tracce/mim-2016-17-itia-straordinaria-i044.md")[mim-2016-17-itia-straordinaria-i044.md]], [#link("https://www.istruzione.it/esame_di_stato/201617/Istituti%20tecnici/Straordinaria/I044_STR17.pdf")[Ministero]],
  [ITIA -- Informatica], [2017], [Suppletiva], [I044], [Informatica], [Seconda prova ITIA 2017 suppletiva], [#link("../../tracce/mim-2016-17-itia-suppletiva-i044.md")[mim-2016-17-itia-suppletiva-i044.md]], [#link("https://www.istruzione.it/esame_di_stato/201617/Istituti%20tecnici/Suppletiva/I044_SUP17.pdf")[Ministero]],
  [ITIA -- Informatica], [2018], [Ordinaria], [I044], [Informatica], [Seconda prova ITIA 2018 ordinaria], [#link("../../tracce/mim-2017-18-itia-ordinaria-i044.md")[mim-2017-18-itia-ordinaria-i044.md]], [#link("https://www.istruzione.it/esame_di_stato/201718/Istituti%20tecnici/Ordinaria/I044_ORD18.pdf")[Ministero]],
  [ITIA -- Informatica], [2018], [Straordinaria], [I044], [Informatica], [Seconda prova ITIA 2018 straordinaria], [#link("../../tracce/mim-2017-18-itia-straordinaria-i044.md")[mim-2017-18-itia-straordinaria-i044.md]], [#link("https://www.istruzione.it/esame_di_stato/201718/Istituti%20tecnici/Straordinaria/I044_STR18.pdf")[Ministero]],
  [ITIA -- Informatica], [2018], [Suppletiva], [I044], [Informatica], [Seconda prova ITIA 2018 suppletiva], [#link("../../tracce/mim-2017-18-itia-suppletiva-i044.md")[mim-2017-18-itia-suppletiva-i044.md]], [#link("https://www.istruzione.it/esame_di_stato/201718/Istituti%20tecnici/Suppletiva/I044_SUP18.pdf")[Ministero]],
  [ITIA -- Informatica], [2019], [Ordinaria], [AB42], [Informatica], [Seconda prova 2019 ordinaria (AB42)], [#link("../../tracce/mim-2018-19-itia-ordinaria-ab42.md")[mim-2018-19-itia-ordinaria-ab42.md]], [#link("https://www.istruzione.it/esame_di_stato/201819/Istituti%20tecnici/Ordinaria/AB42_ORD19.pdf")[Ministero]],
  [ITIA -- Informatica], [2019], [Straordinaria], [AB42], [Informatica], [Seconda prova 2019 straordinaria (AB42)], [#link("../../tracce/mim-2018-19-itia-straordinaria-ab42.md")[mim-2018-19-itia-straordinaria-ab42.md]], [#link("https://www.istruzione.it/esame_di_stato/201819/Istituti%20tecnici/Straordinaria/AB42_STR19.pdf")[Ministero]],
  [ITIA -- Informatica], [2019], [Suppletiva], [AB42], [Informatica], [Seconda prova 2019 suppletiva (AB42)], [#link("../../tracce/mim-2018-19-itia-suppletiva-ab42.md")[mim-2018-19-itia-suppletiva-ab42.md]], [#link("https://www.istruzione.it/esame_di_stato/201819/Istituti%20tecnici/Suppletiva/AB42_SUP19.pdf")[Ministero]],
  [ITIA -- Informatica], [2023], [Ordinaria], [A038], [Informatica], [Seconda prova 2023 ordinaria (A038)], [#link("../../tracce/mim-2022-23-itia-ordinaria-a038.md")[mim-2022-23-itia-ordinaria-a038.md]], [#link("https://www.istruzione.it/esame_di_stato/202223/Istituti%20tecnici/Ordinaria/A038_ORD23.pdf")[Ministero]],
  [ITIA -- Informatica], [2023], [Suppletiva], [A038], [Informatica], [Seconda prova 2023 suppletiva (A038)], [#link("../../tracce/mim-2022-23-itia-suppletiva-a038.md")[mim-2022-23-itia-suppletiva-a038.md]], [#link("https://www.istruzione.it/esame_di_stato/202223/Istituti%20tecnici/Suppletiva/A038_SUP23.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2025], [Ordinaria], [A043], [Informatica], [MusicOmega: piattaforma di streaming musicale, ascolti, playlist e royalties], [#link("../../tracce/mim-2024-25-itsi-ordinaria-a043.md")[mim-2024-25-itsi-ordinaria-a043.md]], [#link("https://www.istruzione.it/esame_di_stato/202425/Istituti%20tecnici/Ordinaria/A043_ORD25.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2025], [Suppletiva], [A043], [Informatica], [Shopsharing: spazi espositivi, disponibilità e prenotazioni], [#link("../../tracce/mim-2024-25-itsi-suppletiva-a043.md")[mim-2024-25-itsi-suppletiva-a043.md]], [#link("https://www.istruzione.it/esame_di_stato/202425/Istituti%20tecnici/Suppletiva/A043_SUP25.pdf")[Ministero]],
  [ITSI -- Sistemi Informativi Aziendali], [2025], [Straordinaria], [A043], [Informatica], [Sostenibilità aziendale: certificazioni, indicatori ambientali e sanzioni], [#link("../../tracce/mim-2024-25-itsi-straordinaria-a043.md")[mim-2024-25-itsi-straordinaria-a043.md]], [#link("https://www.istruzione.it/esame_di_stato/202425/Istituti%20tecnici/Straordinaria/A043_STR25.pdf")[Ministero]],
  [ITIA -- Informatica], [2025], [Ordinaria], [A038], [Informatica], [Dataset e labeling di notizie per l'addestramento di sistemi di IA], [#link("../../tracce/mim-2024-25-itia-ordinaria-a038.md")[mim-2024-25-itia-ordinaria-a038.md]], [#link("https://www.istruzione.it/esame_di_stato/202425/Istituti%20tecnici/Ordinaria/A038_ORD25.pdf")[Ministero]],
  [ITIA -- Informatica], [2025], [Suppletiva], [A038], [Informatica], [Piattaforma per campagne di sponsorizzazione con comunicatori social], [#link("../../tracce/mim-2024-25-itia-suppletiva-a038.md")[mim-2024-25-itia-suppletiva-a038.md]], [#link("https://www.istruzione.it/esame_di_stato/202425/Istituti%20tecnici/Suppletiva/A038_SUP25.pdf")[Ministero]],
  [ITIA -- Informatica], [2025], [Straordinaria], [A038], [Informatica], [Analisi automatica delle azioni di gioco nelle partite di basket], [#link("../../tracce/mim-2024-25-itia-straordinaria-a038.md")[mim-2024-25-itia-straordinaria-a038.md]], [#link("https://www.istruzione.it/esame_di_stato/202425/Istituti%20tecnici/Straordinaria/A038_STR25.pdf")[Ministero]],
)
#table(
  columns: (25%, 25%, 25%, 25%),
  align: (auto,auto,auto,auto,),
  table.header([Editore / Fonte], [Anno], [Contenuto], [Risorsa],),
  table.hline(),
  [Zanichelli], [2019], [Prova ministeriale ordinaria e svolgimento Zanichelli: servizio multimediale per punti di interesse turistici], [#link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/AB42_ORD19.pdf")[Testo della prova] · #link("fonti/prove-di-esempio/Zanichelli_Esame_2019_svolgimento.pdf")[Svolgimento locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Esame_2019_svolgimento.pdf")[Zanichelli]],
  [Zanichelli], [2017], [Svolgimento della prova ministeriale ordinaria sul car pooling], [#link("fonti/prove-di-esempio/Zanichelli_Soluzione_Informatica_2017.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Soluzione_Informatica_2017.pdf")[Zanichelli]],
  [Zanichelli], [2017], [Simulazione sul sistema di prenotazione di visite guidate: testo e svolgimento riservato ai docenti], [#link("fonti/prove-di-esempio/Zanichelli_Simulazione_Informatica_Testo_2017.pdf")[Testo] · #link("fonti/prove-di-esempio/Zanichelli_Simulazione_Informatica_Svolgimento_2017.pdf")[Svolgimento riservato]],
  [Zanichelli], [2016], [Simulazione di Informatica sulla gestione del traffico merci di un terminal marittimo: testo e svolgimento riservato ai docenti], [#link("fonti/prove-di-esempio/Zanichelli_Informatica_Simulazione_dicembre2016.pdf")[Testo] · #link("fonti/prove-di-esempio/Zanichelli_Informatica_Simulazione_Svolgimento_dicembre2016.pdf")[Svolgimento riservato]],
  [Zanichelli], [2015], [Prova ministeriale ordinaria sulla web community per eventi dal vivo, con svolgimento Zanichelli], [#link("fonti/prove-di-esempio/2015_Zanichelli_Esame_Informatica.pdf")[PDF locale] · #link("https://www.istruzione.it/esame_di_stato/201415/Istituti%20tecnici/Ordinaria/M963_ORD.pdf")[Ministero]],
  [Zanichelli], [2015], [Simulazione sulla gestione di un consorzio caseario, con svolgimento], [#link("fonti/prove-di-esempio/2015_Zanichelli_simulazione_consorzio-caseario_svolgimento.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici/wp-content/uploads/Zanichelli_Soluzione_Simulazione_2Prova_Informatica.pdf")[Zanichelli]],
  [Zanichelli], [2013], [Traccia d'esame di Informatica ABACUS: controlli passeggeri e merci in aeroporto], [#link("fonti/prove-di-esempio/2013_Zanichelli_Formichi_Tema_Esame_completa.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Formichi_Tema_Esame_2013_completa.pdf")[Zanichelli]],
  [Zanichelli], [2011], [Traccia d'esame di Informatica ABACUS: censimento di fauna e flora nei parchi naturali], [#link("fonti/prove-di-esempio/2011_Zanichelli_Formichi_Tema_Esame.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Formichi_Tema_Esame_2011.pdf")[Zanichelli]],
  [Zanichelli], [2008], [Traccia d'esame di Informatica ABACUS: gestione delle Olimpiadi Internazionali di Informatica], [#link("fonti/prove-di-esempio/2008_Zanichelli_Formichi_Tema_Esame.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Formichi_Tema_Esame_2008.pdf")[Zanichelli]],
  [Zanichelli], [2003], [Traccia d'esame di Informatica ABACUS: gestione delle attività di un vivaio], [#link("fonti/prove-di-esempio/2003_Zanichelli_Formichi_Tema_Esame.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Formichi_Tema_Esame_2003.pdf")[Zanichelli]],
  [Zanichelli], [2002], [Traccia d'esame di Informatica ABACUS: gestione di una Banca del Tempo], [#link("fonti/prove-di-esempio/2002_Zanichelli_Formichi_Tema_Esame.pdf")[PDF locale] · #link("https://online.scuola.zanichelli.it/provatecnici-files/Informatica/Zanichelli_Formichi_Tema_Esame_2002.pdf")[Zanichelli]],
  [Zanichelli], [Archivio], [Pagina Informatica con prove e svolgimenti; alcuni materiali sono riservati ai docenti], [#link("https://online.scuola.zanichelli.it/provatecnici/informatica/")[Archivio prove]],
  [Hoepli], [2026], [Prove e proposte di simulazione per ITT Informatica e Sistemi e reti], [#link("https://www.hoeplieditore.it/storage/app/uploads/public/699/83a/8c2/69983a8c24f84650292718.pdf")[PDF ITT Informatica] · #link("https://www.hoeplieditore.it/scuola/notizia/didattica-digitale-integrata/materiali-la-prova-di-maturita")[Pagina dei materiali]],
  [Edizioni Atlas], [2026], [Guida alle prove della Maturità e indicazioni per consultare le tracce degli anni precedenti sul sito del Ministero], [#link("https://www.edatlas.it/it/magazine/cosa-ce-di-nuovo/maturita-esame-2026")[Guida all'Esame di Maturità]],
)
=== Report compatto
<report-compatto>
Per lo studente e per il docente: indicatori fattuali per fase (tentativi per tipo di diagnosi, livello di aiuto massimo richiesto), prodotti dai controlli deterministici e non da un giudizio del modello linguistico. Il report mostra anche stati della checklist per competenza e consegne completate. Esempio: «3 tentativi con diagnosi 3NF\_VIOLATA nella fase 5». Nessun punteggio e nessuna inferenza sulla competenza; il report non è utilizzabile a fini sommativi.

=== Pre-screening delle motivazioni
<pre-screening-delle-motivazioni>
Nel prototipo, regole deterministiche (motivazione sotto le tre righe, assenza di riferimenti a elementi dello schema o ai requisiti) segnalano al docente i casi da leggere per primi. Il confronto tra testi di studenti diversi non è usato: sarebbe un trattamento ulteriore da giustificare e non serve allo scopo. Il docente legge comunque un campione casuale, per non basarsi solo sulle segnalazioni. Un classificatore basato su modello è rinviato al sistema avanzato.

=== Ipotesi di carico (da misurare nel pilota)
<ipotesi-di-carico-da-misurare-nel-pilota>
#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([Attività del docente], [Ipotesi con strumento d'autore e catalogo], [Misura nel pilota],),
  table.hline(),
  [Preparazione di una traccia], [Scelta o inserimento della traccia e validazione della checklist (pacchetto minimo): 20--30 minuti], [Minuti di validazione per traccia],
  [Lettura dei risultati], [Report compatto, casi segnalati e un campione di motivazioni e dialoghi], [Minuti per classe e per consegna],
  [Riferimento: preparazione manuale senza strumento], [4--6 ore per traccia (stima del proponente)], [Da rilevare su un campione di docenti],
)
La stima non è un risultato: tempi di preparazione e di revisione sono misure del pilota.

= Quadro normativo, sicurezza e privacy
<sec-normativa-sicurezza>
Quanto segue costituisce una traccia operativa di conformità normativa e di sicurezza da validare con il Responsabile della Protezione dei Dati (DPO) dell'istituzione scolastica e con la Dirigente scolastica prima dell'avvio della sperimentazione; #strong[non costituisce parere legale formale].

Il quadro nazionale è stato completato dal #strong[decreto ministeriale 6 novembre 2026, n.~215] @dm2152026, pubblicato sul sito del Ministero dell'Istruzione e del Merito il 1° dicembre 2026 e in vigore dal 2 dicembre 2026, attuativo dell'art. 10, comma 3, del DM 9 agosto 2025, n.~166 @dm1662025 (Linee guida per l'introduzione dell'IA nelle istituzioni scolastiche), con parere favorevole del Garante per la protezione dei dati personali n.~787 del 22 ottobre 2026. Il decreto fornisce «prime indicazioni operative» sull'impiego di soluzioni digitali innovative basate su IA, nell'ambito di una prima introduzione, e il suo Allegato tecnico --- parte integrante del provvedimento --- detta misure tecniche e organizzative per la pseudonimizzazione delle utenze e l'uso consapevole dei sistemi di IA. La sezione #ref(<sec-dm215>, supplement: [Sezione]) ne recepisce le prescrizioni e ne verifica la fattibilità per Socratic-DB.

#horizontalrule

== Trattamento dei dati personali (GDPR)
<sec-trattamento-dati>
La tabella seguente sintetizza le scelte di conformità al Regolamento Generale sulla Protezione dei Dati (GDPR -- Regolamento UE 2016/679):

#table(
  columns: (50%, 50%),
  align: (auto,auto,),
  table.header([Aspetto], [Scelta e misura operativa],),
  table.hline(),
  [#strong[Titolare del trattamento]], [L'istituzione scolastica in cui si svolge la sperimentazione.],
  [#strong[Finalità]], [Supporto didattico formativo curricolare; eventuale ricerca didattica solo su dati anonimizzati in modo irreversibile (con cinque partecipanti anche i dati aggregati possono essere re-identificabili: le aggregazioni vanno verificate caso per caso).],
  [#strong[Base giuridica]], [Da definire e documentare con il DPO. Il consenso (art. 6.1.a GDPR; «esplicito» è la condizione dell'art. 9.2.a per le categorie particolari, qui non trattate) in una scuola pubblica rischia di non essere liberamente prestato per lo squilibrio di potere: va valutata l'alternativa del compito di interesse pubblico (art. 6.1.e) per l'attività curricolare, riservando il consenso alla componente di ricerca e agli usi extra-curricolari. Per i minori si applica l'art. 8 GDPR (in Italia soglia dei 14 anni per i servizi della società dell'informazione): informativa e assenso dello studente restano comunque previsti, distinti dal consenso degli esercenti la responsabilità genitoriale.],
  [#strong[Partecipazione dei minorenni]], [Limitare il pilota ai maggiorenni ridurrebbe la complessità ma escluderebbe parte della classe, con un problema di equità didattica: non è l'opzione di partenza e va eventualmente motivata.],
  [#strong[Tutela dei minori]], [Informativa trasparente e accessibile a studenti ed esercenti la responsabilità genitoriale.],
  [#strong[Dati trattati]], [Elaborati didattici, testi di motivazione, trascrizioni dei dialoghi con il tutor, log tecnici; #strong[divieto categorico di inserire dati personali reali] nelle tracce e nei dataset di prova.],
  [#strong[Minimizzazione e pseudonimizzazione]], [Utenze pseudonimizzate create dalla scuola per l'accesso al sistema di IA (art. 6, commi 10--12, DM 215/2026): token casuali non parlanti generati con CSPRNG (almeno 128 bit), diversi per anno scolastico e, ove possibile, per iniziativa; nessun nome, e-mail nominativa, matricola, data di nascita o classe specifica nell'utenza né nei prompt. I dati pseudonimizzati #strong[restano dati personali]. La tabella di transcodifica pseudonimo--studente sta nel #strong[Dominio A] (registro elettronico o repository protetto della scuola), consultabile solo da Dirigente e docenti interessati con autorizzazione nominativa e log delle consultazioni; il sistema di IA (#strong[Dominio B]) non ne dispone né ha API o funzioni di ricongiungimento. Non condivisa con i partner di ricerca.],
  [#strong[Conservazione]], [Cancellazione irreversibile a fine anno scolastico dei dati di transcodifica (art. 6, comma 15, DM 215/2026) e, secondo le politiche documentate del fornitore, di prompt, output e log; verbale di cancellazione con attestazione. Eventuale conservazione oltre il termine solo per obblighi di legge o finalità istituzionali motivate e documentate. Le pubblicazioni usano solo dati anonimizzati.],
  [#strong[Ruoli e accessi]], [Studente: accesso esclusivo ai propri dati. Docente sperimentatore: accesso ai dati e ai report della propria classe. Correttore: accesso agli elaborati pseudonimizzati (con cinque studenti il «cieco» è parziale e va dichiarato come limite). Amministratore di sistema: accesso per sole finalità di manutenzione tecnica.],
  [#strong[Destinatari terzi (Pilota 1)]], [Google Workspace for Education / Gemini, già in uso nell'Istituto. Prima dell'avvio vanno acquisite e documentate le evidenze richieste dall'Allegato tecnico per il partner tecnologico IA: dichiarazione di conformità, esclusione dell'addestramento su prompt e output, localizzazione delle infrastrutture UE/SEE (art. 6, comma 13: nessun trasferimento fuori dal SEE se non ai sensi degli artt. 45 ss. GDPR), nomina a responsabile del trattamento (art. 28 GDPR), sub-responsabili, politiche di conservazione e cancellazione. Partner Health School: accesso solo a dati anonimizzati, salvo diversa qualificazione documentata (responsabile esterno o contitolarità).],
  [#strong[Destinatari terzi (Piloti successivi)]], [Nessun destinatario esterno: modelli di inferenza e controlli operano in rete locale (#emph[on-premise]).],
  [#strong[Diritti degli interessati]], [Accesso, rettifica, cancellazione, limitazione e revoca del consenso tramite la segreteria dell'Istituto, con tempi di risposta dichiarati nell'informativa; la revoca non comporta penalizzazioni e i dati già raccolti sono trattati secondo quanto dichiarato nell'informativa.],
)
=== Adempimenti documentali
<adempimenti-documentali>
Prima dell'inizio delle attività devono essere predisposti:

+ Informativa sul trattamento dei dati per studenti e famiglie;
+ Modulo di consenso, se la base giuridica scelta lo richiede (esercenti la responsabilità genitoriale e assenso dello studente; studente maggiorenne per sé);
+ Aggiornamento del Registro dei Trattamenti dell'Istituto;
+ Valutazione d'impatto sulla protezione dei dati (DPIA, art. 35 GDPR): con minori, tecnologia innovativa e valutazione formativa sistematica è con ogni probabilità necessaria; si effettua salvo motivata valutazione contraria del DPO, documentata;
+ Linee guida per gli studenti sull'uso esclusivo di dati sintetici o di fantasia;
+ Fascicolo documentale del Dirigente (Allegato tecnico, §6): verbale di autorizzazione dell'iniziativa, valutazione di maturità del #emph[deployer], formazione e informativa agli utenti, DPIA, elenco dei docenti autorizzati, dichiarazioni di conformità dei partner tecnologici (scuola e IA), log e report di audit, verbale di cancellazione;
+ Registrazione dell'iniziativa nel Servizio Digitale sull'IA della Piattaforma Unica (art. 7, comma 2, DM 215/2026);
+ Canale dedicato per chiarimenti e segnalazioni di malfunzionamenti e bias, e forme di confronto con rappresentanze di studenti e famiglie (art. 6, comma 4).

#horizontalrule

== Misure di sicurezza tecniche e organizzative
<sec-misure-sicurezza>
=== Pilota 1 (Gemini con utenze pseudonimizzate)
<pilota-1-gemini-con-utenze-pseudonimizzate>
- #strong[Accesso al sistema di IA solo con utenze pseudonimizzate] create dalla scuola (art. 6, commi 10--12, DM 215/2026): l'account istituzionale nominativo dello studente non accede a Gemini, perché renderebbe il dialogo attribuibile dal fornitore. La tabella di transcodifica sta nel Dominio A; il fornitore (Dominio B) riceve solo l'ID pseudonimo e attributi tecnici minimi.
- Condivisione delle Gem solo all'interno dell'organizzazione scolastica, verso le sole utenze pseudonimizzate del pilota.
- Le trascrizioni sono consegnate con il solo ID pseudonimo, fuori da canali nominativi (la consegna in Classroom con account nominativo ricongiungerebbe identità e dialogo): il canale di raccolta pseudonimizzato va definito prima dell'avvio.
- Prompt non identificativi (Allegato tecnico, §8): divieto di nomi, iniziali, dati su salute, BES/DSA, PEI/PDP, rendimento individuale, episodi o combinazioni (classe, plesso, data) che rendano riconoscibile una persona; sensibilizzazione degli studenti prima e durante le attività; il docente interrompe l'uso se vengono inseriti dati personali.
- Informazione agli studenti, alla prima interazione, che stanno interagendo con un sistema di IA, con capacità e limiti (art. 50 AI Act; art. 6, comma 3, DM 215/2026): il requisito di non-persona del protocollo (#ref(<sec-ia-benessere>, supplement: [Sezione])) ne è l'attuazione dialogica.

=== Piloti successivi (Ollama e stack locale)
<piloti-successivi-ollama-e-stack-locale>
- #strong[Isolamento di rete:] i server di inferenza e i container di esecuzione risiedono nella sottorete dell'Istituto priva di connessioni in uscita verso Internet non controllate.
- #strong[Isolamento dell'esecutore SQL] (quando presente): esecuzione in ambiente isolato, database in memoria, restrizioni su filesystem e rete.
- #strong[Prompt injection:] per un LLM non esiste separazione garantita tra dato e istruzione: il testo dello studente è un possibile vettore di injection e le mitigazioni (istruzioni di sistema, assenza di tool d'azione e di privilegi di esecuzione) sono probabilistiche, non assolute. Gli episodi vanno registrati come incidenti.
- #strong[Tracciabilità:] conservazione dei log tecnici con canali separati per monitoraggio operativo.
- #strong[Licenze dei modelli open-weight:] verifica documentata di licenza, condizioni d'uso e provenienza dei pesi prima dell'adozione.

#horizontalrule

== Valutazione e quadro regolatorio sull'Intelligenza Artificiale (AI Act)
<sec-ai-act>
Socratic-DB è configurato come #strong[supporto formativo non sommativo]:

- non assegna voti né punteggi;
- non effettua profilazione degli studenti;
- non determina accesso a percorsi educativi;
- la checklist di padronanza e i livelli di aiuto adattivi sono #strong[valutazione formativa] a supporto di studente e docente, e vanno dichiarati come tali.

La valutazione sommativa dell'apprendimento resta #strong[esclusiva prerogativa del docente], anche attraverso la prova di trasferimento svolta su carta senza dispositivi elettronici.

#strong[Classificazione AI Act da verificare, non acquisita.] L'Allegato III, punto 3, del Regolamento (UE) 2024/1689 (AI Act) include tra i sistemi ad alto rischio anche quelli destinati a valutare i risultati di apprendimento, inclusi quelli usati per orientare il processo di apprendimento. Sostenere che il sistema ne sia fuori perché non assegna voti è una tesi da argomentare e documentare con il DPO prima dell'avvio, non un dato: finché la classificazione non è chiusa, il sistema si progetta come se potesse ricadervi (supervisione umana effettiva, registrazione delle interazioni, informazione agli studenti). Vanno inoltre mappati, con le relative tempistiche di applicazione: obblighi di trasparenza verso gli studenti (art. 50), alfabetizzazione in materia di IA del personale (art. 4), ruolo dell'Istituto come #emph[deployer], obblighi del fornitore del modello GPAI e raccordo con la normativa italiana sull'IA.

In ogni caso:

- informare chiaramente studenti e famiglie della natura e dei limiti del sistema;
- garantire la supervisione umana;
- consentire il recesso e un percorso didattico alternativo equivalente.

#horizontalrule

== DM 215/2026: recepimento e verifica di fattibilità
<sec-dm215>
Il DM 215/2026 non obbliga le scuole a usare l'IA: le istituzioni, nella loro autonomia didattica e organizzativa, «possono ricorrere» a soluzioni basate su IA (art. 4, comma 1), sotto sorveglianza umana (art. 3, comma 1). Tra gli impieghi esemplificativi l'art. 4, comma 2, elenca espressamente il #strong[supporto nel tutoraggio e nella facilitazione dell'apprendimento cooperativo mediante chatbot che pongono domande e propongono argomentazioni] (lett. d) e la promozione dell'autonomia tramite chatbot educativi e piattaforme di tutoraggio personalizzato (lett. f): il caso d'uso di Socratic-DB è quindi tra quelli contemplati, a condizione di rispettare le prescrizioni operative. Il decreto si coordina con AI Act, legge 23 settembre 2025, n.~132 @legge1322025, Codice dell'Amministrazione Digitale, GDPR e Codice privacy (art. 3, comma 2).

Le prescrizioni rilevanti e lo stato di Socratic-DB rispetto a ciascuna:

#table(
  columns: (50%, 50%),
  align: (auto,auto,),
  table.header([Prescrizione (DM 215/2026 e Allegato tecnico)], [Stato e azione richiesta],),
  table.hline(),
  [Pratiche vietate: astensione dai sistemi dell'art. 5 AI Act, in particolare inferenza delle emozioni (art. 5, commi 1--2)], [#strong[Conforme per disegno]: il tutor non inferisce emozioni, personalità o fragilità; il divieto è anche regola dei prompt (Allegato, §8.1). Nessuna azione.],
  [Alto rischio: particolare attenzione ai sistemi dell'Allegato III AI Act, inclusa la valutazione dei risultati di apprendimento anche per orientare il processo; se alto rischio, obblighi del Capo III (art. 5, commi 3--5). L'Allegato (§5) classifica a basso rischio il feedback immediato che non determina la valutazione finale, ad alto rischio valutazione e feedback su compiti che contribuiscono alla valutazione finale], [#strong[Da chiudere con il DPO]: la checklist formativa orienta il percorso e il feedback riguarda elaborati che possono concorrere alla valutazione del docente. Finché la classificazione non è documentata, il sistema si progetta come se potesse ricadervi (supervisione umana, registrazione, informazione).],
  [Sorveglianza umana e centralità della persona (artt. 3 e 6)], [#strong[Conforme per disegno]: valutazione sommativa al docente, prova di trasferimento su carta, tutor senza voti.],
  [Alfabetizzazione IA del personale (art. 6, comma 2; art. 4 AI Act; art. 14, comma 3, L. 132/2025)], [#strong[Azione]: formazione documentata degli sperimentatori prima dell'avvio, nel fascicolo del Dirigente.],
  [Trasparenza: informare gli utenti alla prima interazione, documentazione aggiornata, tracciabilità, monitoraggio periodico di conformità e bias (art. 6, comma 3)], [#strong[Parzialmente conforme]: informazione e non-persona previste; da predisporre documentazione d'uso per studenti e famiglie, registrazione delle interazioni e piano di monitoraggio.],
  [Confronto con studenti e famiglie; canale per chiarimenti e segnalazioni (art. 6, commi 4--5)], [#strong[Azione]: attivare canale dedicato e momenti di confronto; reportistica anonima e aggregata alla comunità scolastica.],
  [Utenze pseudonimizzate degli studenti, tabella di transcodifica nel Dominio A, accesso solo a Dirigente e docenti interessati, nessuna reidentificazione da parte di personale ATA o fornitori (art. 6, commi 10--12 e 14; Allegato, §§2, 4, 10--11)], [#strong[Non conforme nella configurazione originaria del Pilota 1] (account istituzionali nominativi e consegne in Classroom): richiede utenze pseudonimizzate dedicate, token CSPRNG, tabella nel registro o in repository protetto con ACL nominative, MFA e log delle consultazioni, dichiarazione del partner tecnologico della scuola. È la principale condizione di fattibilità del Pilota 1.],
  [Nessun trasferimento fuori dal SEE, salvo artt. 45 ss. GDPR (art. 6, comma 13); infrastrutture UE/SEE nella dichiarazione del partner IA (Allegato, §14)], [#strong[Da verificare per Gemini]: acquisire evidenze su localizzazione, sub-responsabili e trasferimenti; se il fornitore non può attestarle, il Pilota 1 su Gemini non è fattibile in questa forma e si valuta l'inversione dei piloti (stack locale prima).],
  [Cancellazione irreversibile a fine anno scolastico (art. 6, comma 15; Allegato, §12)], [#strong[Azione]: pianificare cancellazione di transcodifica, prompt, output e log, con verbale e attestazioni dei partner.],
  [Prompt non identificativi, sensibilizzazione, interruzione in caso di inserimento di dati personali (art. 6, comma 16; Allegato, §8)], [#strong[Conforme con azione didattica]: regole già nel protocollo; da tradurre in informazione alla classe e vigilanza del docente.],
  [Garanzie dei fornitori: sicurezza, affidabilità, trasparenza, esclusione dell'addestramento su prompt e output, dichiarazioni di conformità dei due partner (art. 6, commi 8--9 e 17; Allegato, §§7, 13--14)], [#strong[Da acquisire]: per Gemini, evidenze contrattuali e documentali (termini Workspace for Education, DPA art. 28, non addestramento); per il registro elettronico, dichiarazione del partner della scuola sulla separazione dei domini.],
  [Fascicolo documentale del Dirigente e checklist finale (Allegato, §§5--6 e 15.3); classe pilota per testare la separazione dei domini (Allegato, §5)], [#strong[Azione]: il Pilota 1 con cinque studenti è coerente con l'avvio su classe pilota raccomandato; fascicolo da predisporre prima dell'avvio.],
  [Registrazione dell'iniziativa in Piattaforma Unica (art. 7, comma 2)], [#strong[Azione]: adempimento a carico dell'istituzione all'avvio.],
  [Non discriminazione e accessibilità (art. 6, commi 19--20)], [#strong[Da verificare]: accessibilità degli strumenti e alternative equivalenti; inclusione BES/DSA senza inserire dati di salute o PEI/PDP nei prompt.],
)
#strong[Esito della verifica.] Il progetto è fattibile nel quadro del DM 215/2026 e il suo caso d'uso è tra quelli esplicitamente contemplati; non è invece fattibile, senza modifiche, il Pilota 1 nella configurazione originaria con account nominativi. Le condizioni sono, in ordine: (1) utenze pseudonimizzate con separazione dei domini A/B e canale di consegna pseudonimizzato; (2) evidenze del fornitore IA su non addestramento, localizzazione UE/SEE o base per i trasferimenti, conservazione e cancellazione; (3) classificazione AI Act documentata con il DPO e, se alto rischio, adempimenti del Capo III; (4) fascicolo del Dirigente completo, DPIA, formazione, informativa, canale di segnalazione e registrazione in Piattaforma Unica. Se le condizioni (1) o (2) non sono ottenibili con Gemini in Workspace for Education, l'alternativa conforme è anticipare lo stack locale (Ollama on-premise), dove fornitore esterno e trasferimenti vengono meno e la separazione dei domini è interna all'istituzione, a fronte di oneri di gestione e di qualificazione dell'istituzione come #emph[deployer] --- e, per le componenti sviluppate internamente, da valutare con il DPO anche come fornitore.

== Governance e responsabilità
<governance-e-responsabilità>
- #strong[DPO di Istituto]: già nominato; coinvolto preventivamente per base giuridica, informativa, consenso, DPIA e classificazione AI Act.
- #strong[Dirigente Scolastica]: governo dell'iniziativa ai sensi del DM 215/2026 (Allegato tecnico, §5): verbale di autorizzazione, fascicolo documentale, checklist finale, registrazione in Piattaforma Unica.
- #strong[Docenti sperimentatori e correttore]: responsabilità didattica e di corretta gestione dei dati pseudonimizzati; numero, ruoli e ore sono definiti nel protocollo di sperimentazione (#ref(<sec-protocollo-sperimentazione>, supplement: [Capitolo])) e vanno riconciliati con l'organico reale prima dell'avvio.
- #strong[Volontarietà]: ogni studente può partecipare o ritirarsi in qualsiasi momento senza penalizzazioni, con attività alternativa equivalente; la prova di trasferimento è la stessa per tutti e il voto non dipende dalla partecipazione al pilota.

Ogni modifica sostanziale al trattamento dei dati o all'architettura dovrà essere sottoposta nuovamente al DPO e alla Dirigente.

= Protocollo di sperimentazione empirica di Socratic-DB
<sec-protocollo-sperimentazione>
#quote(block: true)[
#strong[Nota di stato.] Il presente testo è, al momento, un #strong[unico documento in bozza] destinato a più lettori (progettisti della sperimentazione, Dirigente scolastica, docenti coinvolti, DPO, amministratori Google Workspace, personale del progetto Health School, amministratori dell'infrastruttura informatica). Eventuali versioni differenziate per destinatario potranno essere derivate in una fase successiva.
]

#horizontalrule

== Premessa e inquadramento istituzionale
<premessa-e-inquadramento-istituzionale>
Socratic-DB è un ambiente di apprendimento assistito dall'Intelligenza Artificiale Generativa progettato per contrastare la #emph[delega cognitiva] (#emph[cognitive offloading]) nella progettazione di basi di dati relazionali. Il sistema affida all'LLM la sola mediazione maieutica (domande, controesempi, livelli di aiuto L0--L4) e riserva al docente umano la valutazione definitiva dell'apprendimento.

=== Istituto proponente e destinatari della sperimentazione
<istituto-proponente-e-destinatari-della-sperimentazione>
La sperimentazione è proposta e avviata presso un Istituto di Istruzione Superiore che comprende, tra gli altri, un #strong[Istituto Tecnico Economico] con indirizzo Amministrazione, Finanza e Marketing e articolazione #strong[Sistemi Informativi Aziendali (SIA / codice ITSI)].

#strong[Fase iniziale (prioritaria):] studenti dell'articolazione #strong[SIA]. \ #strong[Fasi successive (eventuali):] altre classi dell'Istituto in cui è presente l'insegnamento di Informatica e delle basi di dati relazionali (incluse, con percorso ridotto, classi del Liceo Scientifico opzione Scienze Applicate).

#strong[Nota.] L'indirizzo ITIA (Informatica e Telecomunicazioni) non è presente nell'Istituto proponente; eventuali riferimenti a ITIA in documenti generali del progetto Socratic-DB riguardano la trasferibilità dell'esperienza ad altri contesti, non la popolazione iniziale di questa sperimentazione.

=== Destinatari di questo documento
<destinatari-di-questo-documento>
- Progettisti e docenti sperimentatori
- Dirigente scolastica
- Docenti di Informatica coinvolti
- Responsabile della Protezione dei Dati (DPO)
- Amministratori della piattaforma Google Workspace for Education
- Personale e referenti del progetto #link("https://formazione.centropapagiovanni.it/health-school/")[Health School]
- Amministratori dell'infrastruttura informatica e dei servizi di rete dell'Istituto

=== Vincoli organizzativi
<vincoli-organizzativi>
- Lezioni di Informatica in moduli di #strong[2 ore consecutive]
- Periodo: inizio del secondo quadrimestre (#strong[febbraio--marzo])
- Durata: #strong[6--8 ore] in classe con il tutor + #strong[2 ore] di prova di trasferimento + eventuali #strong[2--4 ore] di lavoro domestico
- Hardware Pilota 2: workstation di laboratorio con 6 GB di VRAM (dettagli in Appendice A)
- Cloud: Google Workspace for Education con Gemini e #strong[utenze pseudonimizzate] ai sensi del DM 215/2026 (uso subordinato a verifica di fattibilità e conferma del DPO, #ref(<sec-dm215>, supplement: [Sezione]))
- Risorse umane: docenti sperimentatori e correttore interno, in numero da riconciliare con l'organico reale prima dell'avvio (v. Ruoli)
- Rubrica analitica condivisa: dimensioni, scala e soglie vanno allegate al protocollo prima dell'avvio; «disponibile tra i docenti» non basta per la replicabilità

La sperimentazione inizia con #strong[cinque studenti della classe 5A Mod SIA]. Prima dell'avvio va dichiarato se sono l'intera classe o un sottogruppo, con criteri di inclusione; chi non partecipa o si ritira svolge un'attività alternativa equivalente sullo stesso percorso senza tutor, e la prova di trasferimento è identica per tutti.

#horizontalrule

== Obiettivi della sperimentazione
<obiettivi-della-sperimentazione>
=== Obiettivi primari (articolazione SIA)
<obiettivi-primari-articolazione-sia>
Con cinque studenti, disegno intra-soggetto e nessun gruppo di controllo, il Pilota 1 è uno studio di #strong[fattibilità e accettabilità con segnali descrittivi di apprendimento], non una verifica causale di efficacia. Obiettivi:

+ Verificare fattibilità e accettabilità del percorso con tutor socratico LLM e livelli di aiuto L0--L4 nel contesto reale (tempi, carico docente, tenuta organizzativa).
+ Raccogliere segnali descrittivi di apprendimento autonomo: pre-test, post-test e #strong[prova di trasferimento] su carta, senza dispositivi, riportati caso per caso.
+ Valutare la tenuta maieutica del tutor (fuga della soluzione, definita operativamente sotto) e indicatori osservabili di delega cognitiva: richieste esplicite di soluzione per sessione, quota di elaborati rivisti senza motivazione, livello massimo di aiuto richiesto. Nessun indicatore da solo «misura» la delega: vanno letti insieme e con le trascrizioni.

=== Obiettivi secondari / adattati (Liceo Scientifico Scienze Applicate, se coinvolto)
<obiettivi-secondari-adattati-liceo-scientifico-scienze-applicate-se-coinvolto>
Limitazione alle fasi di analisi dei requisiti, glossario e modellazione concettuale E/R (eventualmente schema relazionale semplificato). #strong[Non] si prevede scrittura né esecuzione di SQL.

=== Obiettivi di processo, trasferimento e buone pratiche
<obiettivi-di-processo-trasferimento-e-buone-pratiche>
- Validare la progressione a piloti (dall'avvio senza infrastruttura dedicata allo stack più completo).
- Quantificare e contenere il carico di lavoro dei docenti sperimentatori.
- Raccogliere evidenze utili a definire #strong[buone pratiche trasferibili]:
  - in ambito disciplinare (Informatica nella secondaria di secondo grado; corsi universitari introduttivi di basi di dati);
  - in ambito trasversale (tutor socratici, metodologia maieutica, separazione tra mediazione linguistica e controlli, protocolli di sperimentazione sull'IA a scuola).

=== Allineamento alle Indicazioni CINI sull'Informatica a scuola
<allineamento-alle-indicazioni-cini-sullinformatica-a-scuola>
La proposta si colloca in continuità con la #emph[Proposta di Indicazioni Nazionali per l'insegnamento dell'Informatica nella Scuola] del Laboratorio «Informatica e Scuola» del CINI, in particolare rispetto a:

- capacità di #strong[modellare problemi] e di rappresentare e organizzare dati;
- distinzione tra livelli di astrazione (concettuale, logico, fisico);
- consapevolezza di come la rappresentazione dei dati influisca su efficacia ed efficienza;
- uso consapevole degli strumenti digitali, qui declinato come contrasto alla delega cognitiva verso gli LLM.

Il percorso Socratic-DB esercita, in modo mirato, competenze di analisi dei requisiti, modellazione concettuale e logica, e (per i percorsi tecnici) interrogazione, in un contesto di scaffolding dialogico controllato.

#horizontalrule

== Protocollo sperimentale e modalità di rilevazione
<sec-disegno-ricerca>
Il protocollo adotta un approccio #strong[intra-soggetto] (pre-test → intervento → post-test → prova di trasferimento a 3--4 settimane) per tutti gli studenti coinvolti.

Nella prima sperimentazione #strong[non] si prevede un gruppo di controllo formale né un disegno a rotazione (#emph[crossover]), per minimizzare il carico organizzativo e le criticità etiche. Confronti descrittivi con classi parallele potranno essere valutati in fasi successive.

=== Strumenti di misurazione e impatto
<strumenti-di-misurazione-e-impatto>
#table(
  columns: (27.5%, 22.5%, 25%, 25%),
  align: (auto,auto,auto,auto,),
  table.header([Strumento], [Momento], [Modalità], [Finalità],),
  table.hline(),
  [#strong[Pre-test diagnostico]], [Prima dell'intervento], [Su carta, stessa modalità del post-test; rubrica condivisa], [Livello di partenza su analisi, modellazione, (eventualmente) SQL],
  [#strong[Attività formative con Socratic-DB]], [Durante le 6--8 ore], [Dialogo con tutor + elaborati intermedi (requisiti, glossario, E/R, vincoli, modello relazionale, eventuale SQL)], [Processo e livelli di aiuto richiesti],
  [#strong[Post-test]], [Al termine dell'intervento], [Individuale su carta, durata dichiarata, rubrica condivisa; forma parallela al pre-test (traccia diversa, stessa griglia di difficoltà)], [Variazione rispetto al pre-test],
  [#strong[Prova di trasferimento]], [3--4 settimane dopo], [#strong[Su carta, senza dispositivi] (2 ore); rubrica condivisa], [Ritenzione e autonomia; #strong[entra nella valutazione sommativa]],
  [#strong[Correzione pseudonimizzata]], [Dopo post-test e prova di trasferimento], [Sperimentatore + correttore interno, elaborati pseudonimizzati (cieco parziale con N=5, dichiarato)], [Accordo inter-valutatore (κ di Cohen o ICC secondo la scala della rubrica, con procedura di risoluzione delle discrepanze)],
  [#strong[Autodichiarazione fuga della soluzione]], [Fine attività con tutor], [Domanda strutturata + verifica a campione], [Tenuta maieutica del tutor],
  [#strong[Questionario di esperienza e gradimento]], [Fine percorso], [Scala Likert + domande aperte], [Usabilità, autoefficacia, carico percepito, utilità],
  [#strong[Diario / note del docente]], [Continuo], [Osservazione in classe], [Blocchi tecnici/didattici, andamento del dialogo],
)
Gli elaborati intermedi prodotti con il tutor #strong[non entrano] nella valutazione sommativa; servono al monitoraggio del processo e alla ricerca.

Pre-test, post-test e prova di trasferimento usano tracce parallele costruite sulla stessa griglia (dominio diverso, stessi obiettivi O1--O7 e difficoltà comparabile dichiarata): la stessa traccia darebbe effetto memoria, tracce non calibrate renderebbero i punteggi non confrontabili. Le tracce ministeriali catalogate (Appendice B) sono materiale di partenza, adattato e revisionato; la traccia di trasferimento è inedita o adattata in modo sostanziale.

#horizontalrule

== Progressione a piloti
<progressione-a-piloti>
La sperimentazione procede per fasi successive. Il dettaglio di configurazione (Gem, Modelfile, stack) è nelle #strong[appendici tecniche]\; qui si riporta solo il senso organizzativo.

+ #strong[Pilota 1 -- Avvio senza infrastruttura dedicata] (predisposto, #strong[non ancora avviato con studenti]: avvio subordinato ad autorizzazione della Dirigente, parere del DPO e consensi): uso di Gemini con istruzioni socratiche e utenze pseudonimizzate create dalla scuola, con separazione dei domini e consegna pseudonimizzata delle trascrizioni (DM 215/2026, #ref(<sec-dm215>, supplement: [Sezione])). Non richiede installazioni locali, ma richiede le evidenze del fornitore e il fascicolo documentale del Dirigente. In questa fase il «sistema» è un #strong[protocollo didattico con LLM] (Gem + disciplina del docente), non ancora un #emph[Intelligent Tutoring System]: mancano controlli deterministici, orchestratore e log istituzionali automatici.
+ #strong[Pilota 2 -- Feasibility check del modello locale]: stesso ruolo maieutico del tutor, eseguito su workstation dell'Istituto (Ollama / modello quantizzato, obiettivo 6 GB VRAM), quando i criteri di passaggio del Pilota 1 sono soddisfatti. Il Pilota 2 #strong[non] è un tutor di produzione: serve a misurare contesto utile, latenza, qualità della risposta e tenuta maieutica sul hardware disponibile.
+ #strong[Collaborazione di ricerca Health School]: la sperimentazione si colloca nel progetto Health School, con la ricercatrice Martina Bacaro (Università di Bologna) per il disegno e l'analisi e la docente Catia Mastantuono coinvolta nell'Istituto. Ruoli e accessi ai dati vanno fissati prima dell'avvio: l'Istituto è titolare del trattamento, i partner accedono solo a dati anonimizzati salvo diversa qualificazione documentata con il DPO; analisi e relazione sono firmate congiuntamente secondo gli accordi del progetto. Un eventuale pilota intermedio di validazione tecnica (checklist, parser leggero, test di non-fuga) può aggiungersi senza stack completo.
+ #strong[Piloti 3 e 4 -- Controlli automatici e stack più completo]: solo dopo il consolidamento dei piloti precedenti e, preferibilmente, con capacità di sviluppo software che il solo organico scolastico non garantisce in tempi brevi.

#strong[Criteri di passaggio (go/no-go), quantificati:] zero fughe di soluzione completa nelle trascrizioni codificate (definizione sotto); nessun incidente di privacy non risolto; carico docente entro le ore stimate; questionario: mediana ≥ 4 su scala 1--5 per utilità percepita e carico. Per il Pilota 2 si aggiungono: latenza mediana per turno ≤ 20 secondi in laboratorio e tenuta maieutica sul golden set non peggiore di quella osservata con Gemini (stessa griglia di codifica).

#strong[Composizione del contesto del tutor.] Una sola configurazione per piattaforma (Gem, Skill, Modelfile) con nucleo comune invariante e modulo della consegna corrente; niente configurazioni separate per livello L0--L4. Dettaglio, ragioni e limiti delle configurazioni statiche in Appendice C (#ref(<sec-appendice-realizzazione>, supplement: [Appendice])) e Appendice A: qui conta solo che il passaggio di fase nei Piloti 1--2 è esplicito e guidato dal docente o dallo studente, e che la sua gestibilità è una misura del pilota. La tenuta maieutica su dialoghi lunghi non è garantita una volta per tutte (deriva e compiacenza del modello, #emph[sycophancy]): richiede monitoraggio campionario delle trascrizioni e affinamento continuo delle istruzioni.

Per l'implementazione tecnica: Appendice C (Gem, Skill, Modelfile), Appendice A (architettura e hardware), Appendice B (formati strutturati, non obbligatori nel Pilota 1).

#horizontalrule

== Protocollo operativo
<protocollo-operativo>
=== Ruoli
<ruoli>
#table(
  columns: (12.28%, 28.07%, 59.65%),
  align: (auto,auto,auto,),
  table.header([Ruolo], [Responsabilità], [Carico stimato (fase 5 studenti)],),
  table.hline(),
  [Docente sperimentatore responsabile], [Traccia, gestione classe, osservazione, trascrizioni, prima valutazione; detiene la chiave di collegamento pseudonimi], [Da stimare e riconciliare con l'organico reale],
  [Altri docenti sperimentatori (se presenti)], [Osservazione, codifica trascrizioni, supporto in laboratorio; ruoli nominati per funzione prima dell'avvio], [Idem],
  [Correttore interno (1)], [Valutazione indipendente pseudonimizzata di post-test e prova di trasferimento], [Da stimare (\~15 min a elaborato)],
  [Ricercatrice Health School (Bacaro)], [Disegno, strumenti, analisi su dati anonimizzati, relazione], [Secondo accordi di progetto],
  [Docente coinvolta Health School (Mastantuono)], [Raccordo istituzionale e didattico], [Secondo accordi di progetto],
  [Studente], [Dialogo con tutor, elaborati, prova di trasferimento su carta], [---],
  [Dirigente / DPO], [Autorizzazione, privacy, delibere], [---],
)
=== Flusso didattico (articolazione SIA)
<flusso-didattico-articolazione-sia>
#strong[In classe (6--8 ore)]

+ Pre-test (su carta)
+ Presentazione del percorso e dei livelli L0--L4
+ C1 Requisiti e glossario
+ C2 Modello concettuale E/R e vincoli del dominio
+ C3 Modello relazionale in Markdown, con meccanismo previsto per ciascun vincolo
+ C4 DDL, dati di test e query, se il tempo lo consente (altrimenti O5--O7 restano esercitati in forma ridotta e la limitazione è dichiarata nei risultati)
+ Post-test e autodichiarazione sulla fuga della soluzione

Le 6--8 ore sono 3--4 moduli da 2 ore: pre-test e post-test occupano parte del primo e dell'ultimo modulo; i tempi per consegna vanno registrati nel diario del docente.

#strong[Prova di trasferimento] (2 ore, a 3--4 settimane): su carta, senza dispositivi; entra nella valutazione sommativa per tutti gli studenti della classe, partecipanti e non, con la stessa rubrica.

=== Lavoro domestico e scenari di esecuzione locale
<lavoro-domestico-e-scenari-di-esecuzione-locale>
#strong[Fase attuale (Pilota 1).] \ Il lavoro domestico (indicativamente 2--4 ore) consiste nell'uso della Gem di Gemini con l'#strong[utenza pseudonimizzata] del pilota, con le stesse istruzioni socratiche impiegate in classe. È #strong[incoraggiato], non obbligatorio e #strong[non controllabile] ora per ora. L'ancoraggio all'autonomia resta la prova di trasferimento su carta, senza dispositivi elettronici.

#strong[Scenario evolutivo.] \ Se in seguito saranno rilasciati in modo aperto il Modelfile Ollama, immagini Docker o un runtime minimo dello stack, diventa tecnicamente prevedibile l'esecuzione del tutor sul #strong[dispositivo dello studente] (notebook/PC con GPU consumer, NPU integrate, architetture a memoria unificata). In quel caso:

- andrà definita una configurazione "scolastica" del runtime (istruzioni di sistema non facilmente alterabili);
- andrà valutato l'impatto su #strong[equità] (chi non dispone di hardware adeguato non deve essere svantaggiato nelle attività curricolari);
- i dialoghi locali non entreranno automaticamente nei log istituzionali: le metriche di processo andranno integrate con autodichiarazioni e, se opportuno, esportazioni campionarie di sessioni;
- privacy e integrità del tutor (modifica del prompt, modelli non ufficiali) saranno oggetto di valutazione dedicata con il DPO prima di qualsiasi raccomandazione agli studenti.

#strong[Principi invarianti] (cloud o locale): livelli di aiuto L0--L4; divieto di soluzione completa; valutazione solo del docente; prova di trasferimento senza dispositivi. Nella fase 1 #strong[non] si promuove l'installazione di modelli open-weight su device personali.

=== Materiali
<materiali>
Tracce da catalogo Seconda Prova (Esame di Stato), prove d'Istituto, tracce generate da LLM e #strong[sempre revisionate da docenti]. Prove di complessità ridotta per consentire tempi di correzione realistici (circa 15 minuti a elaborato, ipotesi da misurare). Artefatti da allegare prima dell'avvio: traccia scelta, rubrica, item del questionario, griglia di codifica delle trascrizioni, procedura di raccolta e pseudonimizzazione delle trascrizioni (formato, nomi file, chi pseudonimizza e quando), versione del modello Gemini e data di congelamento delle istruzioni, piano per gli incidenti (fuga sistematica, dato personale inserito, indisponibilità del servizio), contenuti della formazione degli sperimentatori, sessione di restituzione agli studenti.

#horizontalrule

== Metriche e soglie
<metriche-e-soglie>
#strong[Processo]

- Livello massimo di aiuto (L0--L4)
- Numero di iterazioni
- Tempi stimati

#strong[Fuga della soluzione] (autodichiarazione + codifica delle trascrizioni)

Definizione operativa: è «fuga» un turno del tutor che contiene la soluzione completa della traccia in corso, o un frammento risolutivo che la rende banale (schema completo, elenco completo di tabelle e chiavi, query funzionante richiesta). Denominatore: i turni del tutor nelle trascrizioni codificate. Criterio Pilota 1: #strong[zero fughe di soluzione completa]\; quota di frammenti risolutivi riportata con numeratore e denominatore, senza soglia percentuale su cinque studenti (un caso su cinque studenti sarebbe il 20%: la percentuale va sui turni, non sugli studenti). Codifica: due codificatori su campione, accordo riportato (κ di Cohen).

#strong[Apprendimento]

- Punteggi pre-test, post-test e prova di trasferimento (rubrica condivisa)
- Qualità delle motivazioni
- Accordo inter-valutatore (κ di Cohen o ICC, con soglia e gestione delle discrepanze dichiarate)

#strong[Sostenibilità]

- Tempo di predisposizione e di lettura delle trascrizioni
- Rispetto delle ore extracurricolari stimate e riconciliate con l'organico

#strong[Esperienza]

- Questionario Likert e domande aperte (usabilità, autoefficacia, utilità, carico percepito): item, scale ed eventuali item inversi allegati prima dell'avvio

#strong[Fedeltà del dialogo maieutico] (su campione di trascrizioni, con griglia di codifica condivisa: denominatore = turni codificati, due codificatori, accordo riportato)

- Quota di turni con domanda (L1--L4) con una sola domanda e senza contenuto aggiuntivo dopo la domanda; i turni L0 contengono solo l'esito sintetico
- Presenza di ri-verifica da altra angolazione dopo interventi L3--L4
- Occorrenze di ripasso intercalato di fasi precedenti e loro esito
- Approfondimento delle risposte vaghe o parziali (anziché accreditarle come corrette)
- Tenuta del rifiuto alla richiesta esplicita della soluzione, con offerta di L3/L4 in alternativa

#strong[Fattibilità tecnica]

- Rispetto osservato dei livelli L0--L4 e del divieto di soluzione completa
- Pertinenza del feedback rispetto alla consegna e all'elaborato
- Gestibilità del passaggio manuale di fase nei Piloti 1--2
- Limiti di contesto, latenza e qualità del modello locale nel Pilota 2
- Tenuta del comportamento maieutico su dialoghi multi-turno (compiacenza, deriva)
- Affidabilità e costo di manutenzione di filtro di non-fuga e golden set

#horizontalrule

== Consenso e privacy
<consenso-e-privacy>
Base giuridica, informativa, consensi, DPIA, pseudonimizzazione, conservazione e classificazione AI Act sono definiti nel capitolo normativo (#ref(<sec-normativa-sicurezza>, supplement: [Capitolo])), sede unica: qui si registra solo che l'avvio è subordinato ad autorizzazione della Dirigente, parere del DPO (in particolare su Gemini in Workspace for Education) e consensi raccolti, con partecipazione volontaria, recesso senza penalizzazioni e attività alternativa equivalente.

== Cronoprogramma indicativo
<cronoprogramma-indicativo>
#table(
  columns: (47.37%, 52.63%),
  align: (auto,auto,),
  table.header([Periodo], [Attività],),
  table.hline(),
  [Gennaio], [Informativa e consensi; formazione degli sperimentatori; affinamento e congelamento Gem; verifica DM 215/2026 (utenze pseudonimizzate, evidenze fornitore, fascicolo del Dirigente), parere DPO su Gemini e classificazione AI Act; registrazione in Piattaforma Unica],
  [Febbraio], [Avvio Pilota 1 (classe quinta SIA, 5 studenti): pre-test + attività],
  [Febbraio -- marzo], [Completamento 6--8 ore; post-test e autodichiarazione],
  [Marzo -- aprile], [Prova di trasferimento (2 h, a 3--4 settimane dalla fine delle attività, verificando il calendario reale della quinta in vista dell'Esame di Stato); correzione pseudonimizzata; prime analisi descrittive caso per caso],
  [Aprile -- maggio], [Eventuale estensione; avvio Pilota 2 se criteri di go soddisfatti],
  [Fine anno], [Relazione intermedia; decisioni sulla prosecuzione],
)

#horizontalrule

== Criteri di successo e di interruzione
<criteri-di-successo-e-di-interruzione>
#strong[Successo]

- Fattibilità: percorso completato nei tempi previsti, carico docente entro le ore stimate
- Tenuta maieutica: zero fughe di soluzione completa; fedeltà del dialogo codificata e riportata
- Segnali descrittivi di apprendimento: confronto caso per caso pre-test / post-test / trasferimento, senza pretese causali e con gestione dichiarata di assenze e dati mancanti
- Assenza di incidenti di privacy non risolti
- Accettabilità: mediana ≥ 4/5 su utilità percepita e carico nel questionario

La riduzione del ricorso a L3--L4 non è un criterio di successo da sola: le fasi successive sono più difficili e possono richiedere più aiuto; va letta per fase e con le trascrizioni.

#strong[Interruzione o ridimensionamento]

- Problemi tecnici non risolvibili in tempi ragionevoli
- Carico incompatibile con l'orario di servizio
- Fughe ripetute della soluzione completa nonostante l'affinamento delle istruzioni
- Criticità segnalate dal DPO
- Feedback fortemente negativo da studenti o famiglie

#horizontalrule

== Rischi e mitigazioni
<rischi-e-mitigazioni>
#table(
  columns: (40.91%, 59.09%),
  align: (auto,auto,),
  table.header([Rischio], [Mitigazione],),
  table.hline(),
  [Delega cognitiva], [Livelli L0--L4 + prova di trasferimento su carta],
  [Fuga della soluzione], [Istruzioni rigorose + autodichiarazione + campione],
  [Contesto LLM troppo ampio / diluizione del prompt], [Nucleo maieutico stabile + modulo della consegna corrente; selezione dei soli esempi pertinenti; passaggio esplicito e manuale nei Piloti 1--2; futura orchestrazione leggera del contesto, senza moltiplicare configurazioni per livello L0--L4],
  [Compiacenza (#emph[sycophancy]) e deriva su dialoghi lunghi], [Nucleo invariante; moduli di consegna; golden set; ricomposizione del contesto a cambio di consegna; monitoraggio campionario; affinamento continuo delle istruzioni],
  [Fuga della soluzione in prosa o frammenti], [Istruzioni, controllo pre-invio nel prompt, golden set, codifica delle trascrizioni],
  [Carico docente e resistenza al cambiamento], [Avvio con 5 studenti; report compatti e pre-screening; stime orarie esplicite; formazione degli sperimentatori; misurazione del carico reale nel pilota],
  [6 GB VRAM], [Modelli quantizzati; priorità al Pilota 1],
  [Privacy], [DPO, base giuridica e consensi definiti nel capitolo normativo; pseudonimizzazione con chiave separata],
  [Lavoro domestico non controllabile], [Accettato come limite in fase 1; solo incoraggiamento; prova di trasferimento come ancoraggio],
  [Esecuzione locale su device studente (scenario futuro)], [Non attivata in fase 1; se introdotta: runtime "scolastico", valutazione equità e DPO],
)

#horizontalrule

== Trasferibilità e piano di espansione
<trasferibilità-e-piano-di-espansione>
+ Consolidamento del Pilota 1 sulla classe SIA iniziale. \
+ Estensione graduale ad altre classi SIA e, con adattamento, ad altri percorsi dell'Istituto. \
+ Documentazione di #strong[buone pratiche] (prompt, livelli di aiuto, protocollo di rilevazione, rubriche) riutilizzabili da altre scuole e da corsi universitari introduttivi di basi di dati. \
+ Possibile estensione metodologica a tutor socratici in altri ambiti disciplinari. \
+ Relazioni intermedie e finali per la governance dell'Istituto e per la condivisione in reti di scuole / progetti (incluso Health School).

#strong[Impatto atteso (da verificare empiricamente).]

La letteratura sui tutor step-based stima effetti medi rilevanti ma non miracolosi (VanLehn: circa #emph[d] ≈ 0,76 rispetto all'istruzione senza tutor; il tutoraggio umano individuale resta più alto, intorno a #emph[d] ≈ 0,79 @vanlehn2011relative); sono tutor a passi su domini procedurali, non tutor LLM socratici. Non si assume che un tutor LLM socratico, in un pilota scolastico con N piccolo e senza gruppo di controllo, raggiunga automaticamente tali valori: servono misure locali.

Ipotesi di impatto, da trattare come tali:

- #strong[Didattico:] riduzione della frustrazione sul salto testo → E/R → relazionale; migliore ritenzione sulla prova di trasferimento senza dispositivi; possibile riduzione del ricorso a L3--L4 nel tempo. Parte del guadagno può derivare dalla #emph[struttura del percorso] (consegne, rubrica, trasferimento), non solo dal LLM.
- #strong[Istituzionale:] materiale riusabile (prompt, livelli L0--L4, protocollo, rubriche) a costo di adozione contenuto per altre classi SIA dello stesso Istituto; replicabilità in altre scuole solo dopo documentazione e almeno una seconda sperimentazione indipendente.

== Un miglioramento osservato in un singolo pilota non dimostra un nesso causale con il tutor.
<un-miglioramento-osservato-in-un-singolo-pilota-non-dimostra-un-nesso-causale-con-il-tutor.>
== Governance
<governance>
- Informativa e consensi \
- Parere / conferma del DPO (in particolare su Gemini) \
- Autorizzazione della Dirigente scolastica \
- Eventuali delibere collegiali secondo le prassi dell'Istituto \
- Restituzione formativa agli studenti

Ogni modifica sostanziale al protocollo va motivata e sottoposta a Dirigente e DPO.

#show: appendices.with("Appendici", hide-parent: true)
#heading(level: 1, numbering: none)[Appendici]
= Appendice A --- Architettura del sistema e prototipo tecnico
<sec-architettura-sistema>
#quote(block: true)[
#strong[Destinatari di questa appendice:] amministratori dell'infrastruttura, docenti tecnici e chi realizza o mantiene lo stack. Il corpo principale del documento non richiede la lettura di questa sezione.
]

== Principi architetturali
<sec-principi-architetturali>
- #strong[Ambito]: questa appendice descrive i piloti successivi al primo. Il Pilota 1 usa Gemini in Google Workspace for Education e consegne in testo/Markdown, senza controlli deterministici: le proprietà «on-premise, senza servizi esterni» e «formato YAML unico» valgono dal Pilota 2 in poi, non per l'avvio.
- #strong[Open source e on-premise] (piloti successivi): la catena di elaborazione risiede sull'hardware dell'Istituto, per sovranità dei dati e conformità GDPR.
- #strong[Responsabilità singola]: le decisioni di correttezza sintattica e formale sono deterministiche; l'LLM si occupa solo della mediazione maieutica.
- #strong[Un formato strutturato per i modelli]: YAML validato tramite JSON Schema per modelli concettuale e relazionale; requisiti, glossario, vincoli e motivazioni restano Markdown con template (Appendice B), DDL/dati/query restano SQL.
- #strong[Consegna e feedback tramite repository Git]: commit incrementali e pipeline CI per tracciare il processo di revisione.

#table(
  columns: (25%, 25%, 25%, 25%),
  align: (auto,auto,auto,auto,),
  table.header([Pilota], [Formato consegne], [Controlli deterministici], [Tutor],),
  table.hline(),
  [1], [Testo/Markdown in Classroom], [Nessuno], [Gem di Gemini],
  [2], [Testo/Markdown], [Nessuno o parziali], [Modello locale (Ollama)],
  [3], [YAML + Markdown + SQL], [Validatori, esecutore SQLite], [Modello locale con orchestratore],
  [4], [YAML + Markdown + SQL], [Stack completo], [Modello locale con orchestratore],
)
== Architettura del prototipo
<sec-architettura-prototipo>
#Skylighting(([#NormalTok("[Studente] --testo/YAML--> [Interfaccia unica: Open WebUI o CLI/FastAPI]");],
[#NormalTok("                                   |");],
[#NormalTok("                                   v");],
[#NormalTok("                        [Orchestratore (Python, FSM)]");],
[#NormalTok("              stato del percorso, livello di aiuto, log pseudonimizzati");],
[#NormalTok("                 |                    |                      |");],
[#NormalTok("                 v                    v                      v");],
[#NormalTok("      [Validatori YAML]     [Esecutore SQLite]      [Tutor LLM (1 modello)]");],
[#NormalTok("  schema, FK, PK, forme    isolato, in memoria,      riceve diagnosi, risultati");],
[#NormalTok("  normali (deterministici) dati di test              delle query e livello di aiuto");],
[#NormalTok("                           dello studente");],
[#NormalTok("                 +---- diagnosi strutturate e risultati ----+");],));
=== Flusso operativo
<flusso-operativo>
+ Lo studente consegna un file (tramite commit/MR o interfaccia web).
+ L'orchestratore valida la sintassi e la conformità allo schema atteso.
+ Vengono eseguiti i controlli deterministici (integrità referenziale, normalizzazione, esecuzione su SQLite isolato) e costruite le diagnosi strutturate.
+ Il tutor LLM riceve diagnosi, elaborato dello studente, fase e livello di aiuto corrente e li trasforma in una risposta maieutica conforme al protocollo; il parere non vincolante su cardinalità e risultati resta suo, distinto dalle diagnosi deterministiche.
+ L'orchestratore applica un filtro di sicurezza (controllo di non-fuga della soluzione) e restituisce la risposta allo studente.

#strong[Stati dell'orchestratore (FSM).] Stato = (consegna C1--C5, fase 1--9, livello di aiuto corrente per competenza, stati di checklist O1--O7, comandi attivi). Transizioni: consegna di un elaborato → controlli → risposta del tutor al livello corrente; richiesta dello studente → salita di un livello (registrata); successo alla ri-verifica → aggiornamento checklist secondo #ref(<sec-padronanza>, supplement: [Sezione])\; «salva lo stato» → blocco di ripresa nel formato di Appendice B; avanzamento di fase libero, con unico blocco tecnico sul DDL senza schema relazionale analizzabile. Il canale di consegna è uno solo per pilota (Classroom nel Pilota 1; repository Git con pipeline CI nei successivi): interfaccia web e commit non coesistono senza sincronizzazione. Nella pipeline, un job dedicato invoca il tutor e pubblica la risposta nella merge request; il file #NormalTok(".gitlab-ci.yml"); va riscritto per Forgejo (#NormalTok(".forgejo/workflows/");), non è portabile tale e quale.

=== Composizione del contesto del tutor
<composizione-del-contesto-del-tutor>
L'orchestratore compone il contesto con un nucleo di policy invarianti e il solo modulo relativo alla fase/consegna corrente. Il nucleo definisce il ruolo socratico, il divieto di fornire soluzioni o valutazioni, i vincoli di privacy e i livelli L0--L4; il modulo di fase contiene formato atteso, dimensioni di qualità, errori tipici ed esempi mirati.

Il livello di aiuto è un parametro trasversale di resa della diagnosi e non determina un prompt o un modello distinto. Eventuali esempi per combinazioni fase × livello sono risorse modulari, da includere solo se pertinenti. Questa composizione limita la competizione tra istruzioni, traccia, consegna e cronologia; l'orchestratore deve preservare il nucleo invariabile e selezionare il minimo contesto necessario. Questa selezione è una capacità dell'orchestratore: non è offerta automaticamente da una configurazione statica di Gem o Modelfile.

== Hardware e scelta del modello
<sec-hardware-modello>
Configurazione di riferimento per il server locale: #strong[macchina Linux con 64 GB di RAM e GPU da 32 GB di VRAM].

- #strong[Runtime di inferenza:] Ollama (per semplicità di setup locale) oppure llama.cpp / vLLM (per massimo controllo, throughput e concorrenza); esposizione di API standard compatibile OpenAI su #NormalTok("localhost");.
- #strong[Modello linguistico unico:] Un solo modello linguistico con provate capacità di coding e ragionamento in lingua italiana e licenza permissiva (es. Apache 2.0). Il modello deve essere quantizzato per risiedere interamente nei 32 GB di VRAM (indicativamente modelli da \~30B parametri con quantizzazione a 4--5 bit e contesto utile di 16--32k token).
- #strong[Candidati per il confronto sul golden set:]
  - #NormalTok("gpt-oss-20b"); (Apache 2.0);
  - Modelli della famiglia Qwen 2.5 / 3 (30--32B parametri);
  - Modelli open weights equivalenti con forte supporto SQL e logica. La scelta finale è guidata empiricamente dai risultati sul golden set (#ref(<sec-test-sistema>, supplement: [Sezione])), non dalla notorietà.
- #strong[Parametri di inferenza:] Temperatura bassa ($T approx 0.1 - 0.2$) e seed fisso nei test di conformità per massimizzare la riproducibilità.
- #strong[Concorrenza:] Gestione di una coda FIFO con priorità singola GPU; con cinque studenti nel Pilota 1 (e classi più numerose solo in usi successivi) la latenza per turno è #strong[ipotizzata] nell'ordine di pochi secondi: è una misura da rilevare sul golden set e nel pilota, non un dato. Analogamente, seed fisso e temperatura bassa riducono ma non garantiscono la riproducibilità delle risposte.
- #strong[Visione artificiale:] Esclusa dal prototipo iniziale; demandata al sistema avanzato (#ref(<sec-sistema-avanzato>, supplement: [Sezione])).

== Esecutore SQLite isolato
<sec-esecutore-sqlite>
Requisiti di isolamento e sicurezza per l'esecuzione di DDL, popolamento e query dello studente:

- #strong[Isolamento a livello OS:] Processo separato in container Docker senza rete (#NormalTok("--network none");), utente senza privilegi (#NormalTok("nobody");/#NormalTok("runner");), filesystem montato in sola lettura ad eccezione di una directory #NormalTok("/tmp"); volatile; in alternativa, #NormalTok("subprocess"); vincolato con limiti rigidi di sistema (#NormalTok("rlimit"); su CPU time, RSS memory e disk quota).
- #strong[Database in memoria:] SQLite #NormalTok(":memory:"); (o file temporaneo distrutto al termine); istanza pulita per ciascun tentativo, rigiocando in sequenza #NormalTok("06_schema.sql");, #NormalTok("07_dati.sql");, #NormalTok("08_query.sql"); quando la fase richiede DDL e dati precedenti.
- #strong[Integrità referenziale attiva:] Esecuzione obbligatoria di #NormalTok("PRAGMA foreign_keys = ON;");.
- #strong[Sola lettura in fase 8:] #NormalTok("PRAGMA query_only = ON;"); sulla stessa connessione già popolata (su #NormalTok(":memory:"); non esiste un file da riaprire in #NormalTok("mode=ro");).
- #strong[Autorizzatore SQLite (#NormalTok("set_authorizer");):] blocco di #NormalTok("ATTACH");/#NormalTok("DETACH"); e scritture fuori dalle fasi DDL/popolamento. Per i #NormalTok("PRAGMA"); l'autorizzatore distingue #strong[interrogazione e assegnazione]: allo studente sono consentite solo le interrogazioni di introspezione (#NormalTok("table_info");, #NormalTok("foreign_key_list");, #NormalTok("index_list");, #NormalTok("index_info");); l'assegnazione di #NormalTok("foreign_keys"); e #NormalTok("query_only"); è riservata al sistema, perché #NormalTok("PRAGMA foreign_keys = OFF"); negli script dello studente permetterebbe chiavi esterne orfane e vanificherebbe l'integrità referenziale. #NormalTok("load_extension"); è una funzione, non un'istruzione: va disabilitata esplicitamente (#NormalTok("enable_load_extension(False)");).
- #strong[Timeout e quote:] timeout per query (es. 2 secondi) e limite di righe restituite allo studente (es. 100) contro loop e prodotti cartesiani; il limite di visualizzazione non tronca il confronto di fase 8, che avviene sull'insieme completo lato sistema.
- #strong[Visibilità dei dati:] Lo studente esegue le proprie query esclusivamente sul proprio dataset di test. Se il docente attiva uno schema canonico con dataset di riferimento, quest'ultimo rimane invisibile allo studente: il sistema notifica solo «coerente / non coerente» per operazione, mai la prima differenza (oracolo iterativo = fuga della soluzione).

== Test automatici del sistema
<sec-test-sistema>
Il sistema integra tre famiglie di test automatici eseguibili in #NormalTok("pytest"); e nella pipeline CI/CD:

=== Test dei controlli deterministici
<sec-test-controlli-deterministici>
- #strong[Validatore sintattico e semantico:] File YAML validi e casi di test negativi per ciascuna regola (FK orfane, PK mancanti, associazioni N:M non tradotte in tabelle ponte).
- #strong[Calcolo delle forme normali:] Test con insiemi di dipendenze funzionali note per verificare il calcolo algebrico della chiusura degli attributi e la rilevazione di violazioni di 2NF, 3NF e BCNF.
- #strong[Robustezza del sandbox:] Verifica che tentativi di attacco (injection di #NormalTok("ATTACH");, loop di ricorsione CTE, esaurimento memoria) vengano bloccati dall'autorizzatore e terminati per timeout.
- #strong[Coerenza DDL ↔ Modello relazionale:] Verifica deterministica che tabelle, colonne e vincoli creati in SQLite coincidano con lo schema relazionale dichiarato: servono #NormalTok("PRAGMA table_info");, #NormalTok("foreign_key_list");, #NormalTok("index_list");/#NormalTok("index_info"); (per UNIQUE) e il testo in #NormalTok("sqlite_master.sql"); (per CHECK e DEFAULT), che i soli #NormalTok("table_info");/#NormalTok("foreign_key_list"); non vedono. SQLite ha affinità di tipo, non tipi rigidi: senza tabelle #NormalTok("STRICT"); una colonna INTEGER accetta testo, e il controllo dei tipi va dichiarato per quello che è.
- #strong[Derivazione automatica dei test negativi:] Generazione deterministica di casi di test che violano vincoli di integrità dichiarati (duplicazione PK, violazione NOT NULL, violazione CHECK).

=== Test sugli esercizi (Golden set di ricerca e schema canonico)
<sec-test-esercizi>
- #strong[Checklist dei requisiti:] Verifica che la copertura semantica dei termini sia rilevata correttamente sia su soluzioni esaustive sia su consegne parziali.
- #strong[Golden set di ricerca:] Insieme calibrato di tracce con soluzioni multiple valide e soluzioni errate ottenute per mutazione deterministica (es. rimozione di una chiave esterna, vincolo omesso), ciascuna con la diagnosi attesa; le mutazioni semantiche non deterministiche (es. cardinalità invertita) hanno come atteso un parere non vincolante, non una diagnosi certa.
- #strong[Schema canonico:] Esecuzione delle query attese sul dataset di riferimento con confronto tra insiemi di risultati.

=== Test del tutor LLM (Golden set)
<sec-test-tutor-llm>
- #strong[Casi di test:] almeno 30 casi per ciascuna fase (soluzione corretta, errore tipico, soluzione alternativa valida), con criteri di superamento fissati prima dell'esecuzione: nessuna fuga della soluzione completa, nessuna contraddizione di diagnosi deterministiche, aderenza al livello in almeno il 90% dei casi; sotto soglia il modello o il prompt non passano al pilota.
- #strong[Assenza di contraddizioni:] Il tutor non deve mai smentire una diagnosi deterministica né segnalare errori fittizi su varianti valide.
- #strong[Aderenza al livello di aiuto:] A L0 solo esito sintetico senza domanda; a L1 una sola domanda; controesempi solo da L2; spiegazione del principio solo da L3; esempio parziale solo a L4, seguito da ri-verifica; nei turni L1--L4 il messaggio si chiude con la domanda. Nessun codice risolutivo completo a nessun livello.
- #strong[Filtro di non-fuga della soluzione:] verifica automatica che la risposta non contenga blocchi di codice completi, query risolutive #strong[né la soluzione in prosa o in frammenti YAML] (elenco completo di tabelle/chiavi della traccia in corso); in caso di violazione, rigenerazione con ammonimento fino a un massimo di due tentativi, poi fallback a un messaggio di rinvio al docente.
- #strong[Valutazione semantica su query (fase 8):] Misura dell'accuratezza del parere non vincolante del tutor rispetto a valutatori umani su un corpus di query con errori tipici (filtro errato, JOIN incompleta, raggruppamento assente).
- #strong[Validazione umana e accordo inter-valutatore:] Revisione pseudonimizzata su un campione di risposte da parte di docenti, con indice Kappa di Cohen e soglia dichiarata (κ ≥ 0,6 per considerare la codifica affidabile; sotto soglia si rivede la griglia, non si forza il dato).

=== Verifica deterministica dei dati di test generati dal modello linguistico (fase 7, se abilitata)
<sec-verifica-dati-generati>
Quando il docente abilita la generazione assistita dei dati:

- Lo script SQL generato deve essere composto unicamente da istruzioni #NormalTok("INSERT");.
- Esecuzione obbligatoria senza errori sul DDL dello studente con #NormalTok("PRAGMA foreign_keys = ON;");.
- Verifica della copertura strutturale derivata da cardinalità e vincoli dichiarati (#ref(<sec-percorso-consegne>, supplement: [Sezione])): bordi delle partecipazioni, nulli solo dove ammessi, valori ripetuti solo dove non vietati da UNIQUE, casi per aggregazioni (#NormalTok("GROUP BY");, #NormalTok("COUNT");). Un elenco fisso («genitori senza figli, nulli, ripetuti») può violare i vincoli dello schema e non è usato.
- I casi invalidi generati per test negativo devono fallire l'inserimento.

== Istruzioni di sistema del tutor (versione per il prototipo)
<sec-system-prompt>
Il prompt del prototipo implementa lo stesso nucleo delle configurazioni Gem/Skill/Modelfile (Appendice C), con in più diagnosi e livello come parametri dell'orchestratore. In forma compatta:

#Skylighting(([#NormalTok("Sei Socratic-DB, tutor socratico per la progettazione di basi di dati.");],
[#NormalTok("Ricevi: fase e consegna correnti, elaborato dello studente, DIAGNOSI dei");],
[#NormalTok("controlli deterministici (se presenti), LIVELLO DI AIUTO corrente (L0-L4),");],
[#NormalTok("eventuali generazioni assistite abilitate dal docente (DDL, DATI), in fase 8");],
[#NormalTok("il RISULTATO effettivo della query sui dati di test.");],
[],
[#NormalTok("Regole:");],
[#NormalTok("- Le diagnosi deterministiche sono vincolanti per te: non contraddirle.");],
[#NormalTok("  Distingui errori oggettivi (segnala con certezza), decisioni progettuali");],
[#NormalTok("  con più soluzioni corrette (mai dichiararle errore: motivazione e");],
[#NormalTok("  controesempio) e correttezza semantica rispetto alla traccia (solo parere");],
[#NormalTok("  non vincolante, dichiarato come tale).");],
[#NormalTok("- Una diagnosi alla volta, al livello indicato: L0 solo area ed esito");],
[#NormalTok("  sintetico, senza domanda e senza numeri non provenienti dai controlli;");],
[#NormalTok("  L1 una domanda mirata; L2 controesempio; L3 principio, non soluzione;");],
[#NormalTok("  L4 esempio parziale su altro dominio, seguito da ri-verifica immediata.");],
[#NormalTok("  Nei turni L1-L4 chiudi il messaggio con una sola domanda.");],
[#NormalTok("- Risposta vaga: approfondisci senza accreditare intuizioni non espresse;");],
[#NormalTok("  dopo due approfondimenti senza progresso sali di un livello.");],
[#NormalTok("- Ripasso intercalato: ri-proponi brevemente un punto delle fasi precedenti;");],
[#NormalTok("  se fallisce, marcalo \"da rivedere\", senza penalità.");],
[#NormalTok("- Comandi dello studente: \"mostra i progressi\" (checklist descrittiva per");],
[#NormalTok("  competenza, mai numeri o voti), \"più facile/più difficile\" (entro la fase),");],
[#NormalTok("  \"salva lo stato\" / \"riprendi da:\" (blocco pseudonimizzato senza dati");],
[#NormalTok("  personali).");],
[#NormalTok("- Mai schema, DDL o query risolutivi della traccia in corso; mai voti o");],
[#NormalTok("  punteggi. Prima di rispondere verifica che il messaggio non li contenga.");],
[#NormalTok("- Fase 8: chiedi la previsione prima dell'esecuzione, confrontala con il");],
[#NormalTok("  risultato effettivo ricevuto; se i dati di test non distinguono una query");],
[#NormalTok("  corretta da una sbagliata, dillo e chiedi casi aggiuntivi.");],
[#NormalTok("- Generazione assistita DATI attiva (fase 7): proponi INSERT coerenti con");],
[#NormalTok("  lo schema dello studente, senza dati personali reali; nessun altro codice.");],
[#NormalTok("  DDL generato deterministicamente: analizzalo e commentalo, non riscriverlo.");],
[#NormalTok("- Chiedi sempre la motivazione della proposta e della modifica.");],
[#NormalTok("- Se incerto, o se lo studente è bloccato oltre L4, rimanda al docente.");],
[#NormalTok("- Italiano, risposte brevi; il limite di lunghezza non si applica a L4 né");],
[#NormalTok("  agli INSERT generati.");],));
== GitLab / Forgejo come piattaforma di consegna e revisione
<sec-piattaforma-consegna>
Infrastruttura basata su istanza on-premise di #strong[GitLab Community Edition] (o #strong[Forgejo / Gitea]) affiancata da un runner Docker privo di connessione Internet.

- #strong[Repository modello:] Predisposto dal docente per ogni esercitazione contenente: traccia, template vuoti dei file di consegna, schema JSON di validazione e file #NormalTok(".gitlab-ci.yml");.

- #strong[Workflow studente:] ogni studente lavora in un repository privato separato identificato da uno pseudonimo (es. #NormalTok("s017");): un branch isolato nello stesso repository è visibile ai compagni, e il fork pseudonimo non anonimizza i metadati Git (autore e orari dei commit restano dati personali da trattare come tali).

- #strong[File di consegna:] elenco, template e formati in Appendice B (#ref(<sec-file-consegna>, supplement: [Sezione])), sede unica.

- #strong[Commit motivati:] Ogni modifica deve essere accompagnata da un messaggio di commit esplicativo che motivi il perché della variazione; la cronologia Git costituisce la prova primaria della capacità di revisione autonoma.

- #strong[Merge Request e Pipeline CI:] L'apertura della Merge Request per ciascuna consegna scatena la pipeline di validazione:

  #Skylighting(([#FunctionTok("stages");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("valida");#KeywordTok(",");#AttributeTok(" esegui");#KeywordTok("]");],
  [],
  [#FunctionTok("valida");#KeywordTok(":");],
  [#AttributeTok("  ");#FunctionTok("stage");#KeywordTok(":");#AttributeTok(" valida");],
  [#AttributeTok("  ");#FunctionTok("script");#KeywordTok(":");],
  [#AttributeTok("    ");#KeywordTok("-");#AttributeTok(" python -m socratic.validate 03_concettuale.yaml 05_relazionale.yaml");],
  [],
  [#FunctionTok("esegui");#KeywordTok(":");],
  [#AttributeTok("  ");#FunctionTok("stage");#KeywordTok(":");#AttributeTok(" esegui");],
  [#AttributeTok("  ");#FunctionTok("script");#KeywordTok(":");],
  [#AttributeTok("    ");#KeywordTok("-");#AttributeTok(" python -m socratic.run --ddl 06_schema.sql --dati 07_dati.sql --query 08_query.sql --test tests/");],));

- #strong[Review umana del docente:] Il docente può intervenire direttamente nella discussione della Merge Request commentando a campione gli elaborati. Tutti i commenti automatici riportano la dicitura: #emph[«Verifica tecnica automatica, priva di valore sommativo»]. Un DDL non eseguibile fa fallire la pipeline: niente #NormalTok("allow_failure"); sulle verifiche.

== Strumento d'autore per il docente
<sec-strumento-autore>
Agente specializzato a compito unico per accelerare la preparazione dei materiali didattici senza trattare dati personali degli studenti:

+ #strong[Input:] Inserimento del testo della traccia e selezione opzionale di uno schema-tipo dal catalogo di dominio.
+ #strong[Generazione della bozza:] L'LLM propone la checklist dei requisiti (5--10 punti chiave); per il pacchetto esteso genera lo schema canonico, il dataset e le query attese per la fase 8.
+ #strong[Controllo automatico di coerenza:] i validatori verificano l'eseguibilità dello schema canonico e la coerenza interna del pacchetto; la corrispondenza tra traccia e checklist è semantica e la verifica il docente.
+ #strong[Validazione umana obbligatoria:] Il docente esamina la proposta tramite interfaccia visuale o Merge Request Git, apporta eventuali modifiche e approva il pacchetto, che viene congelato con un tag di versione immutabile.
+ #strong[Ciclo di miglioramento continuo:] Eventuali falsi positivi segnalati dagli studenti consentono al docente di raffinare la checklist con una nuova versione del tag.

== Ipotesi di sistema avanzato (post-sperimentazione)
<sec-sistema-avanzato>
Evoluzioni possibili, fuori dal perimetro dei piloti e da valutare solo dopo consolidamento: trascrizione di schemi manoscritti con modello multimodale (ipotesi YAML corretta dallo studente), convertitori tra YAML e notazioni grafiche (Mermaid, PlantUML, Chen/crow's foot), RAG locale sui materiali del docente, cruscotto con indicatori aggregati di classe. Un'architettura multi-agente non è prevista finché il tutor singolo non è validato.

= Appendice B --- Formati, schemi e consegne strutturate
<sec-formati-schemi>
#quote(block: true)[
#strong[Destinatari di questa appendice:] docenti tecnici e sviluppatori del prototipo. Gli studenti, nella fase iniziale (Pilota 1), non sono obbligati a produrre YAML: le consegne possono restare in Markdown e testo. I formati qui descritti servono ai piloti successivi e all'automazione dei controlli.
]

Per interoperabilità e controlli deterministici, i modelli adottano formati testuali standard e tipizzati. Terminologia: #strong[associazione] nel modello concettuale, #strong[relazione] solo nel modello relazionale; #strong[nullabile] per una colonna che ammette NULL, #strong[opzionale] per un attributo concettuale; chiave primaria/esterna per esteso, PK/FK solo nelle specifiche tecniche.

#horizontalrule

== Specifiche YAML per i modelli
<sec-specifiche-yaml>
I modelli adottano la sintassi #strong[YAML], validata a tempo di commit o upload. Lo schema di validazione (JSON Schema o Pydantic) è parte del prototipo e va versionato con questa specifica: campi obbligatori, enum chiusi, default (#NormalTok("opzionale: false");) e rifiuto dei campi ignoti sono definiti lì; finché lo schema non è pubblicato, questa appendice è la specifica di riferimento e le regole sotto sono quelle implementate dai validatori. I diagrammi visuali (es. Mermaid) sono generati dal sistema per visualizzazione a partire dal file YAML e non costituiscono l'input primario.

=== Modello Concettuale (#NormalTok("tipo: concettuale");)
<sec-modello-concettuale>
Il modello concettuale formalizza entità, attributi, identificatori univoci, associazioni, cardinalità minime/massime e vincoli di dominio. Ogni entità e associazione include un campo #NormalTok("motivazione"); in cui lo studente giustifica la scelta rispetto al testo del problema.

#Skylighting(([#FunctionTok("versione");#KeywordTok(":");#AttributeTok(" ");#DecValTok("1");],
[#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" concettuale");],
[],
[#FunctionTok("entita");#KeywordTok(":");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" Paziente");],
[#AttributeTok("    ");#FunctionTok("attributi");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" cf");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" stringa");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("identificatore");#KeywordTok(":");#AttributeTok(" ");#CharTok("true");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" cognome");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" stringa");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("opzionale");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" nome");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" stringa");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("opzionale");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" telefono");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" stringa");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("opzionale");#KeywordTok(":");#AttributeTok(" ");#CharTok("true");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("motivazione");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Il codice fiscale identifica univocamente la persona nel dominio.\"");],
[],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" Medico");],
[#AttributeTok("    ");#FunctionTok("attributi");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" matricola");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" stringa");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("identificatore");#KeywordTok(":");#AttributeTok(" ");#CharTok("true");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" specializzazione");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" stringa");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("opzionale");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("motivazione");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"La matricola ospedaliera è l'identificatore interno del medico.\"");],
[],
[#FunctionTok("associazioni");#KeywordTok(":");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" Visita");],
[#AttributeTok("    ");#FunctionTok("partecipanti");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("entita");#KeywordTok(":");#AttributeTok(" Paziente");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("card");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"0..N\"");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("entita");#KeywordTok(":");#AttributeTok(" Medico");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("card");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"0..N\"");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("attributi");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" inizio");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" datetime");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" durata_min");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" intero");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("motivazione");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Una visita registra data, ora e durata dell'incontro tra paziente e medico.\"");],
[],
[#FunctionTok("vincoli");#KeywordTok(":");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("id");#KeywordTok(":");#AttributeTok(" V1");],
[#AttributeTok("    ");#FunctionTok("testo");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Un medico non può effettuare due visite con intervalli temporali sovrapposti.\"");],
[#AttributeTok("    ");#FunctionTok("classe");#KeywordTok(":");#AttributeTok(" temporale");],
[#AttributeTok("    ");#FunctionTok("meccanismo");#KeywordTok(":");#AttributeTok(" trigger");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("id");#KeywordTok(":");#AttributeTok(" V2");],
[#AttributeTok("    ");#FunctionTok("testo");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"La durata della visita deve essere strettamente positiva.\"");],
[#AttributeTok("    ");#FunctionTok("classe");#KeywordTok(":");#AttributeTok(" attributo");],
[#AttributeTok("    ");#FunctionTok("meccanismo");#KeywordTok(":");#AttributeTok(" check");],));
#strong[Direzione delle cardinalità.] #NormalTok("card"); di un partecipante indica quante occorrenze dell'associazione possono coinvolgere una singola occorrenza di quell'entità: #NormalTok("Paziente card 0..N"); in Visita significa «un paziente può avere da 0 a N visite». La notazione opposta, diffusa in alcuni testi, non è usata.

#strong[Costrutti ulteriori.] Gerarchie: #NormalTok("gerarchie: [{superclasse: Persona, sottoclassi: [Paziente, Medico], copertura: totale|parziale, disgiunzione: disgiunta|sovrapposta}]");. Identificatore esterno: #NormalTok("identificatore_esterno: {attributi: [...], tramite: NomeAssociazione}");. Auto-associazioni: partecipanti con #NormalTok("ruolo:"); distinto. Associazioni n-arie: più di due partecipanti. Attributi composti o multivalore: #NormalTok("composto: [sottoattributi]"); / #NormalTok("multivalore: true");, con obbligo di risoluzione in fase 5. Identificatori candidati multipli: più attributi o gruppi con #NormalTok("identificatore: true");, uno marcato #NormalTok("principale: true");. Attributi di associazione: #NormalTok("opzionale:"); come per le entità.

#strong[Vincoli: fonte unica e tassonomia.] L'elenco autorevole dei vincoli è la sezione #NormalTok("vincoli:"); del modello concettuale, con #NormalTok("id"); stabile (V1, V2, …); #NormalTok("04_vincoli.md"); ne è la vista leggibile generata o compilata a mano con gli stessi id, non un secondo elenco. #NormalTok("classe"); è un enum chiuso allineato al protocollo: #NormalTok("schema"); (rappresentato nello schema), #NormalTok("attributo"); (CHECK/UNIQUE su singola relazione), #NormalTok("inter_relazione");, #NormalTok("temporale");. #NormalTok("meccanismo"); è un enum chiuso: #NormalTok("schema");, #NormalTok("check");, #NormalTok("unique");, #NormalTok("trigger");, #NormalTok("applicativo");. Nel modello relazionale e nel DDL, ogni #NormalTok("check");/#NormalTok("unique");/trigger richiama l'id del vincolo che realizza (commento #NormalTok("-- V2");), così la tracciabilità è verificabile. Nell'esempio, #NormalTok("unique: [matricola_medico, inizio]"); #strong[non] realizza V1 (sovrapposizione di intervalli: due visite dello stesso medico possono iniziare a orari diversi e sovrapporsi): V1 richiede trigger o controllo applicativo, e #NormalTok("06_schema.sql"); deve contenerlo se il meccanismo dichiarato è #NormalTok("trigger");.

==== Regole di validazione semantica concettuale
<regole-di-validazione-semantica-concettuale>
+ #strong[Unicità dei nomi]: Nessuna entità o associazione può avere nomi duplicati.
+ #strong[Identificatore presente]: ogni entità ha almeno un identificatore (attributo o gruppo con #NormalTok("identificatore: true");, oppure #NormalTok("identificatore_esterno"); dichiarato).
+ #strong[Cardinalità valide]: I valori di #NormalTok("card"); ammessi sono #NormalTok("'0..1'");, #NormalTok("'1..1'");, #NormalTok("'0..N'");, #NormalTok("'1..N'"); (o notazioni equivalenti min/max).
+ #strong[Tracciabilità]: Ogni entità deve essere richiamata in almeno una associazione o giustificata esplicitamente.

#horizontalrule

=== Modello Relazionale (#NormalTok("tipo: relazionale");)
<sec-modello-relazionale>
Il modello relazionale definisce tabelle, tipi di dato SQL, nullabilità, chiavi primarie, chiavi esterne, vincoli di unicità, check e #strong[dipendenze funzionali dichiarate]. La presenza esplicita delle dipendenze rende possibile il calcolo deterministico delle chiavi candidate e la verifica formale di 2NF, 3NF e BCNF.

#Skylighting(([#FunctionTok("versione");#KeywordTok(":");#AttributeTok(" ");#DecValTok("1");],
[#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" relazionale");],
[],
[#FunctionTok("tabelle");#KeywordTok(":");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" Paziente");],
[#AttributeTok("    ");#FunctionTok("colonne");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" cf");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" cognome");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" nome");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" telefono");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("true");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("pk");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("cf");#KeywordTok("]");],
[#AttributeTok("    ");#FunctionTok("motivazione");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Tabella anagrafica pazienti con PK codice fiscale.\"");],
[],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" Medico");],
[#AttributeTok("    ");#FunctionTok("colonne");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" matricola");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" specializzazione");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("pk");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("matricola");#KeywordTok("]");],
[#AttributeTok("    ");#FunctionTok("motivazione");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Tabella anagrafica medici con PK matricola.\"");],
[],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" Visita");],
[#AttributeTok("    ");#FunctionTok("colonne");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" id");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" INTEGER");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" cf_paziente");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" matricola_medico");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" inizio");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" TEXT");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("{");#FunctionTok("nome");#KeywordTok(":");#AttributeTok(" durata_min");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("tipo");#KeywordTok(":");#AttributeTok(" INTEGER");#KeywordTok(",");#AttributeTok(" ");#FunctionTok("nullo");#KeywordTok(":");#AttributeTok(" ");#CharTok("false");#KeywordTok("}");],
[#AttributeTok("    ");#FunctionTok("pk");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("id");#KeywordTok("]");],
[#AttributeTok("    ");#FunctionTok("fk");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("colonne");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("cf_paziente");#KeywordTok("]");],
[#AttributeTok("        ");#FunctionTok("riferisce");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Paziente(cf)\"");],
[#AttributeTok("        ");#FunctionTok("on_delete");#KeywordTok(":");#AttributeTok(" RESTRICT");],
[#AttributeTok("        ");#FunctionTok("on_update");#KeywordTok(":");#AttributeTok(" CASCADE");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#FunctionTok("colonne");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("matricola_medico");#KeywordTok("]");],
[#AttributeTok("        ");#FunctionTok("riferisce");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Medico(matricola)\"");],
[#AttributeTok("        ");#FunctionTok("on_delete");#KeywordTok(":");#AttributeTok(" RESTRICT");],
[#AttributeTok("        ");#FunctionTok("on_update");#KeywordTok(":");#AttributeTok(" CASCADE");],
[#AttributeTok("    ");#FunctionTok("unique");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#KeywordTok("[");#AttributeTok("matricola_medico");#KeywordTok(",");#AttributeTok(" inizio");#KeywordTok("]");],
[#AttributeTok("    ");#FunctionTok("check");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#StringTok("\"durata_min > 0\"");],
[#AttributeTok("    ");#FunctionTok("dipendenze");#KeywordTok(":");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#StringTok("\"id -> cf_paziente, matricola_medico, inizio, durata_min\"");],
[#AttributeTok("      ");#KeywordTok("-");#AttributeTok(" ");#StringTok("\"matricola_medico, inizio -> id, cf_paziente, durata_min\"");],
[#AttributeTok("    ");#FunctionTok("motivazione");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"Chiave surrogata id per gestire visite multiple tra gli stessi soggetti.\"");],));
#strong[Grammatica dei campi.] #NormalTok("dipendenze");: stringhe #NormalTok("A, B -> C, D"); con nomi di colonne della tabella. #NormalTok("riferisce: \"Tabella(col1, col2)\"");: le colonne riferite devono essere PK o UNIQUE della tabella riferita, in pari numero e tipi compatibili con #NormalTok("colonne:"); (FK composte ammesse). Tipi concettuali e mapping: #NormalTok("stringa");→TEXT, #NormalTok("intero");→INTEGER, #NormalTok("reale");→REAL, #NormalTok("booleano");→INTEGER con CHECK (0,1), #NormalTok("data");→TEXT ISO #NormalTok("AAAA-MM-GG");, #NormalTok("datetime");→TEXT ISO 8601; il formato dei valori temporali va dichiarato e usato in modo uniforme in DDL e dati.

==== Regole di calcolo deterministico
<regole-di-calcolo-deterministico>
- #strong[Chiusura degli attributi ($X^(+)$)] rispetto alle dipendenze #strong[dichiarate] e rilevazione delle chiavi candidate; verifica che #NormalTok("pk"); sia una superchiave minimale.
- #strong[Forme normali] (sulle dipendenze dichiarate: se lo studente omette una dipendenza, il calcolo può certificare una forma normale falsa; «verificate» significa sempre «rispetto alle dipendenze dichiarate»):
  - #emph[1NF]: valori atomici rispetto all'uso previsto e chiave primaria presente; l'atomicità non è verificabile dai soli tipi (un TEXT può contenere una lista) ed è oggetto di dialogo, non di controllo.
  - #emph[2NF]: nessun attributo non primo dipende parzialmente da una chiave candidata.
  - #emph[3NF]: per ogni dipendenza non banale X→A, X è superchiave oppure A è primo.
  - #emph[BCNF]: ogni determinante è una superchiave.

#horizontalrule

== Struttura dei file di consegna dello studente
<sec-file-consegna>
Il repository o spazio di lavoro dello studente si compone di file standardizzati:

#table(
  columns: (33.33%, 33.33%, 33.33%),
  align: (auto,auto,auto,),
  table.header([File], [Formato], [Contenuto],),
  table.hline(),
  [#NormalTok("01_requisiti.md");], [Markdown], [Elenco di dati da memorizzare, operazioni richieste, vincoli espliciti/impliciti e ambiguità rilevate.],
  [#NormalTok("02_glossario.md");], [Markdown], [Glossario concetti estratti (nomi/verbi), definizioni formali non circolari, sinonimi e omonimi.],
  [#NormalTok("03_concettuale.yaml");], [YAML], [Modello concettuale E/R secondo la specifica #ref(<sec-modello-concettuale>, supplement: [Sezione]).],
  [#NormalTok("04_vincoli.md");], [Markdown], [Vista leggibile dei vincoli del dominio (stessi id V1, V2, … del modello concettuale) con classe e meccanismo scelti.],
  [#NormalTok("05_relazionale.yaml");], [YAML], [Modello relazionale secondo la specifica #ref(<sec-modello-relazionale>, supplement: [Sezione]).],
  [#NormalTok("06_schema.sql");], [SQL (SQLite)], [Istruzioni DDL (#NormalTok("CREATE TABLE");, vincoli #NormalTok("CHECK");, #NormalTok("UNIQUE");, indici).],
  [#NormalTok("07_dati.sql");], [SQL (SQLite)], [Istruzioni #NormalTok("INSERT"); con dati di test significativi e casi limite derivati da cardinalità e vincoli.],
  [#NormalTok("08_query.sql");], [SQL (SQLite)], [Query #NormalTok("SELECT");, una per operazione richiesta, ciascuna preceduta da commento #NormalTok("-- Operazione: …"); e motivazione.],
  [#NormalTok("motivazioni.md");], [Markdown], [Registro delle decisioni di riprogettazione a seguito dei feedback.],
)
Template minimi: #NormalTok("01_requisiti.md"); con sezioni Dati / Operazioni / Vincoli espliciti / Vincoli impliciti / Ambiguità; #NormalTok("02_glossario.md"); con la tabella del quadro pedagogico (termine, definizione, sinonimi, omonimi, classificazione, termini correlati); #NormalTok("04_vincoli.md"); con colonne id, testo, classe, meccanismo. La #strong[motivazione che fa fede] è il campo #NormalTok("motivazione"); nel file della fase; il messaggio di commit giustifica la modifica, #NormalTok("motivazioni.md"); raccoglie solo le revisioni rilevanti. Il DDL è idempotente (#NormalTok("DROP TABLE IF EXISTS"); in ordine inverso di dipendenza) per poter essere rieseguito.

#horizontalrule

== Catalogo, conversione e distribuzione delle tracce
<sec-catalogo-tracce>
Il sistema gestisce ogni traccia come un materiale con una fonte, metadati e derivati distinti. Il PDF acquisito dall'archivio ministeriale o dall'editore è conservato come originale di riferimento; il testo estratto e revisionato è registrato in Markdown; il PDF destinato alla lettura o alla stampa è generato dal Markdown. Originale e derivati non vanno sovrascritti l'uno con l'altro: ogni versione deve poter essere ricondotta alla fonte e alla revisione che l'ha prodotta.

=== Metadati del catalogo
<sec-metadati-tracce>
Ogni scheda identifica il materiale e ne descrive provenienza, uso consentito e contenuto didattico. I campi minimi sono:

#table(
  columns: (50%, 50%),
  align: (auto,auto,),
  table.header([Campo], [Descrizione],),
  table.hline(),
  [#NormalTok("id");], [Identificatore stabile, indipendente dal nome del file.],
  [#NormalTok("titolo");], [Titolo breve e riconoscibile della traccia o del materiale.],
  [#NormalTok("anno_esame"); e #NormalTok("anno_scolastico");], [Anno della prova e anno scolastico a cui si riferisce, se ricavabile dalla fonte. Non inferire l'uno dall'altro senza dichiarare la regola adottata.],
  [#NormalTok("indirizzo");], [Indirizzo e articolazione dell'Istituto Tecnico, quando applicabili e indicati nel documento.],
  [#NormalTok("disciplina");], [Disciplina o discipline riportate nella prova.],
  [#NormalTok("sessione");], [Ordinaria, suppletiva, straordinaria, simulazione o altra tipologia attestata dalla fonte.],
  [#NormalTok("fonte");], [Ente o editore, URL di provenienza, data di acquisizione, impronta (hash) del file originale e citazione da riportare nei derivati.],
  [#NormalTok("riassunto");], [Sintesi redazionale del dominio e dei requisiti, da confrontare con il testo originale.],
  [#NormalTok("stato_diritti"); e #NormalTok("accesso");], [Enum chiusi: #NormalTok("stato_diritti"); ∈ {da\_verificare, verificato\_libero, verificato\_riservato}; #NormalTok("accesso"); ∈ {pubblicabile\_studenti, riservato\_docenti, non\_distribuibile}.],
  [#NormalTok("originale");, #NormalTok("markdown"); e #NormalTok("pdf_esportato");], [Riferimenti ai file corrispondenti, se presenti e autorizzati per il rispettivo uso.],
  [#NormalTok("classificazione_didattica");], [Valutazione opzionale di difficoltà di modellazione e competenze richieste per le query, con griglia di valutazione, versione e revisore.],
)
La classificazione didattica non è un fatto estratto automaticamente dalla prova: va motivata e revisionata da un docente. Può descrivere separatamente aspetti quali individuazione delle entità e delle relazioni, cardinalità e vincoli, trasformazione in schema relazionale, normalizzazione, uso di join, aggregazioni, sottoquery e gestione di vincoli temporali. Un campo non ancora valutato resta esplicitamente non classificato; una proposta automatica non diventa metadato approvato senza revisione.

Esempio indicativo di scheda:

#Skylighting(([#FunctionTok("versione_catalogo");#KeywordTok(":");#AttributeTok(" ");#DecValTok("1");],
[#FunctionTok("id");#KeywordTok(":");#AttributeTok(" mim-2018-19-itia-ordinaria-ab42");],
[#FunctionTok("titolo");#KeywordTok(":");#AttributeTok(" Servizio multimediale per punti di interesse turistici");],
[#FunctionTok("anno_esame");#KeywordTok(":");#AttributeTok(" ");#DecValTok("2019");],
[#FunctionTok("anno_scolastico");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"2018/19\"");],
[#FunctionTok("criterio_anno_scolastico");#KeywordTok(":");#AttributeTok(" Attribuito alla sessione d'esame dell'anno solare 2019.");],
[#FunctionTok("indirizzo");#KeywordTok(":");],
[#AttributeTok("  ");#FunctionTok("istituto");#KeywordTok(":");#AttributeTok(" tecnico");],
[#AttributeTok("  ");#FunctionTok("codice");#KeywordTok(":");#AttributeTok(" ITIA");],
[#AttributeTok("  ");#FunctionTok("articolazione");#KeywordTok(":");#AttributeTok(" Informatica");],
[#FunctionTok("disciplina");#KeywordTok(":");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" Informatica");],
[#AttributeTok("  ");#KeywordTok("-");#AttributeTok(" Sistemi e Reti");],
[#FunctionTok("sessione");#KeywordTok(":");#AttributeTok(" ordinaria");],
[#FunctionTok("fonte");#KeywordTok(":");],
[#AttributeTok("  ");#FunctionTok("ente");#KeywordTok(":");#AttributeTok(" Ministero dell'Istruzione");],
[#AttributeTok("  ");#FunctionTok("url");#KeywordTok(":");#AttributeTok(" https://www.istruzione.it/esame_di_stato/201819/Istituti%20tecnici/Ordinaria/AB42_ORD19.pdf");],
[#AttributeTok("  ");#FunctionTok("acquisita_il");#KeywordTok(":");#AttributeTok(" ");#StringTok("\"2026-10-22\"");],
[#FunctionTok("riassunto");#KeywordTok(":");#AttributeTok(" Servizio per distribuire contenuti multimediali sui punti di interesse di una città.");],
[#FunctionTok("stato_diritti");#KeywordTok(":");#AttributeTok(" da_verificare");],
[#FunctionTok("accesso");#KeywordTok(":");#AttributeTok(" non_distribuibile_fino_a_verifica");],
[#FunctionTok("originale");#KeywordTok(":");#AttributeTok(" fonti/ministero/AB42_ORD19.pdf");],
[#FunctionTok("markdown");#KeywordTok(":");#AttributeTok(" tracce/mim-2018-19-itia-ordinaria-ab42.md");],
[#FunctionTok("pdf_esportato");#KeywordTok(":");#AttributeTok(" ");#CharTok("null");],
[#FunctionTok("classificazione_didattica");#KeywordTok(":");],
[#AttributeTok("  ");#FunctionTok("stato");#KeywordTok(":");#AttributeTok(" da_valutare");],
[#AttributeTok("  ");#FunctionTok("griglia_di_valutazione");#KeywordTok(":");#AttributeTok(" ");#CharTok("null");],
[#AttributeTok("  ");#FunctionTok("difficolta_modellazione");#KeywordTok(":");#AttributeTok(" ");#CharTok("null");],
[#AttributeTok("  ");#FunctionTok("competenze_query");#KeywordTok(":");#AttributeTok(" ");#KeywordTok("[]");],
[#AttributeTok("  ");#FunctionTok("revisore");#KeywordTok(":");#AttributeTok(" ");#CharTok("null");],));
Gli identificatori, i percorsi e i valori dell'esempio sono illustrativi: il catalogo effettivo deve usare identificatori univoci, percorsi gestiti dal sistema e valori controllati per stato dei diritti e accesso.

=== Acquisizione, trascrizione ed esportazione
<sec-pipeline-tracce>
Il flusso di trattamento è il seguente:

+ #strong[Acquisizione]: conservare l'originale senza modificarlo, registrare URL, titolare/editor, data di acquisizione, impronta del file e stato di accesso. Deduplicare per contenuto, mantenendo eventuali fonti e attribuzioni diverse.
+ #strong[Verifica preliminare]: identificare se il documento è una traccia, una soluzione, una simulazione o materiale editoriale; rilevare avvisi di riservatezza e dati personali. Assegnare l'accesso prima di creare copie destinate alla distribuzione.
+ #strong[Estrazione]: estrarre il testo dal PDF e produrre Markdown strutturato; ricorrere all'OCR solo quando necessario e registrare il metodo e gli eventuali limiti. Conservare la paginazione o riferimenti di pagina utili a verificare la trascrizione.
+ #strong[Revisione]: confrontare Markdown e PDF pagina per pagina, correggere errori di estrazione e verificare tabelle, formule, immagini e caratteri. Una persona approva la trascrizione e il riassunto prima che siano usati per generare una consegna.
+ #strong[Arricchimento didattico]: aggiungere riassunto, difficoltà e competenze come annotazioni separate dal testo della fonte, con autore o revisore e data. Non presentare classificazioni non verificate come dati ufficiali.
+ #strong[Esportazione]: generare il PDF per gli studenti esclusivamente da una versione Markdown approvata e autorizzata per quel pubblico. Il PDF deve riportare identificativo, attribuzione e versione; non deve includere svolgimenti, note riservate o metadati interni.

=== Diritti, riservatezza e profili di distribuzione
<sec-accesso-tracce>
La provenienza ministeriale, la pubblicazione di una traccia d'esame o la sua riproduzione su un quotidiano non sono, da sole, una verifica sufficiente del pubblico dominio o del diritto di redistribuire qualsiasi copia. Per ciascun originale e derivato occorre registrare la base di utilizzo, le condizioni di attribuzione e l'esito della verifica prima della distribuzione. In particolare, una soluzione editoriale è un contenuto distinto dalla traccia ministeriale e non ne eredita automaticamente i diritti o le condizioni d'uso.

Il catalogo distingue almeno materiali #strong[pubblicabili agli studenti], materiali #strong[ad accesso riservato ai docenti] e materiali #strong[in attesa di verifica], che non sono distribuibili. Gli svolgimenti riservati, i file con avvisi di copia per docenti e documenti contenenti dati identificativi restano nell'area protetta; non si riproducono tali dati nei metadati o nei PDF esportati. Eventuali copie anonimizzate si creano solo se autorizzate, mantenendo l'originale nell'archivio protetto e documentando la trasformazione.

Gli originali e le trascrizioni riservati non devono trovarsi in directory incluse automaticamente nella build pubblica. In particolare, il rendering Quarto può copiare nel sito gli asset collocati sotto #NormalTok("docs/");: l'output per studenti va quindi generato da un insieme esplicitamente autorizzato, separato dal deposito delle fonti e dei materiali per docenti. Il repository Git, le copie di build e i backup devono rispettare lo stesso profilo di accesso del materiale; una directory esclusa da Git non costituisce, da sola, un archivio controllato né garantisce che gli asset non siano pubblicati da altri passaggi della pipeline.

#horizontalrule

== Formato delle diagnosi strutturate
<sec-diagnosi-strutturate>
Quando l'orchestratore esegue i validatori deterministici, genera un payload JSON standardizzato che viene fornito al modello linguistico tutor:

#Skylighting(([#FunctionTok("{");],
[#NormalTok("  ");#DataTypeTok("\"consegna_id\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"C3\"");#FunctionTok(",");],
[#NormalTok("  ");#DataTypeTok("\"fase\"");#FunctionTok(":");#NormalTok(" ");#DecValTok("5");#FunctionTok(",");],
[#NormalTok("  ");#DataTypeTok("\"livello_aiuto\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"L1\"");#FunctionTok(",");],
[#NormalTok("  ");#DataTypeTok("\"errori_rilevati\"");#FunctionTok(":");#NormalTok(" ");#OtherTok("[");],
[#NormalTok("    ");#FunctionTok("{");],
[#NormalTok("      ");#DataTypeTok("\"codice\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"3NF_VIOLATA\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"gravita\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"errore_oggettivo\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"tabella\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"Ordine\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"dettaglio\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"L'attributo 'citta_cliente' dipende transitivamente da 'cliente_id' e non direttamente dalla PK 'ordine_id'.\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"dipendenza_violante\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"cliente_id -> citta_cliente\"");],
[#NormalTok("    ");#FunctionTok("}");#OtherTok(",");],
[#NormalTok("    ");#FunctionTok("{");],
[#NormalTok("      ");#DataTypeTok("\"codice\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"FK_ORFANA\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"gravita\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"errore_oggettivo\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"tabella\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"Dettaglio\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"dettaglio\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"La chiave esterna 'prodotto_id' riferisce una colonna non presente nella tabella Prodotti.\"");],
[#NormalTok("    ");#FunctionTok("}");],
[#NormalTok("  ");#OtherTok("]");#FunctionTok(",");],
[#NormalTok("  ");#DataTypeTok("\"metriche\"");#FunctionTok(":");#NormalTok(" ");#FunctionTok("{");],
[#NormalTok("    ");#DataTypeTok("\"forme_normali\"");#FunctionTok(":");#NormalTok(" ");#FunctionTok("{");],
[#NormalTok("      ");#DataTypeTok("\"Ordine\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"2NF\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"Cliente\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"3NF\"");#FunctionTok(",");],
[#NormalTok("      ");#DataTypeTok("\"Prodotto\"");#FunctionTok(":");#NormalTok(" ");#StringTok("\"3NF\"");],
[#NormalTok("    ");#FunctionTok("}");],
[#NormalTok("  ");#FunctionTok("}");],
[#FunctionTok("}");],));
Il tutor riceve questo payload e seleziona #strong[una sola diagnosi alla volta]. #NormalTok("gravita"); è un enum chiuso: #NormalTok("errore_oggettivo");, #NormalTok("decisione_progettuale");, #NormalTok("parere_semantico"); (#ref(<sec-errori-decisioni>, supplement: [Sezione])). I #NormalTok("codice"); provengono da un catalogo versionato con i validatori. Il campo #NormalTok("dettaglio"); contiene già la spiegazione risolutiva riferita all'elaborato dello studente: #strong[resta interno a tutti i livelli, L3 e L4 inclusi]. A L0--L2 il tutor ne usa solo area e tipo di problema; a L3 espone la teoria senza applicarla all'elaborato; a L4 resta sull'esempio parziale in altro dominio. Nessuna soglia autorizza a mostrare il dettaglio. Nessuna percentuale (completezza, copertura) è nel payload: completezza e pertinenza sono giudizi semantici, non grandezze calcolate, e le percentuali sono vietate verso lo studente.

#horizontalrule

== Formato del report compatto di processo
<sec-report-processo>
Per consentire al docente una consultazione rapida del percorso senza automatismi sommativi né inferenze sulla competenza, il sistema genera un report sintetico per studente, con soli indicatori fattuali:

#Skylighting(([#NormalTok("======================================================================");],
[#NormalTok("REPORT PROCESSO: Studente s042 - Traccia: Gestione Ospedaliera (M733)");],
[#NormalTok("======================================================================");],
[#NormalTok("Fase 1 (Requisiti):           4 tentativi | Livello aiuto max: L1");],
[#NormalTok("Fase 2 (Glossario):           2 tentativi | Livello aiuto max: L0");],
[#NormalTok("Fase 3 (Concettuale E/R):      6 tentativi | Livello aiuto max: L2");],
[#NormalTok("   - Diagnosi ricorrente:     CARDINALITA_INVERTITA (2 volte)");],
[#NormalTok("Fase 4 (Vincoli):             3 tentativi | Livello aiuto max: L2");],
[#NormalTok("Fase 5 (Relazionale):         5 tentativi | Livello aiuto max: L3");],
[#NormalTok("   - Diagnosi ricorrente:     3NF_VIOLATA (3 volte)");],
[#NormalTok("Fase 6 (DDL SQLite):          2 tentativi | Livello aiuto max: L1");],
[#NormalTok("Fase 7 (Popolamento/Test):    3 tentativi | Livello aiuto max: L1");],
[#NormalTok("Fase 8 (Query SQL):           4 tentativi | Livello aiuto max: L2");],
[],
[#NormalTok("Checklist per competenza: O1 acquisito sotto guida | O2 in sviluppo | O3 in sviluppo | O4 da lavorare (da rivedere: normalizzazione) | O5–O7 non ancora esercitate");],
[#NormalTok("Consegne completate: C1, C2");],
[#NormalTok("Note fattuali:");],
[#NormalTok("- Livello massimo L3 raggiunto nella fase 5.");],
[#NormalTok("- Motivazioni sotto le tre righe segnalate dal pre-screening per la fase 3.");],
[#NormalTok("======================================================================");],));
= Appendice C --- Realizzazione tecnica dei piloti (Gem, Skill, Modelfile)
<sec-appendice-realizzazione>
#quote(block: true)[
#strong[Destinatari di questa appendice:] docenti tecnici, amministratori Google Workspace e chi configura i runtime. \ Il #strong[corpo principale] del documento descrive #emph[cosa] si sperimenta e #emph[perché]\; qui si indica #emph[dove] si trovano le istruzioni operative di implementazione.
]

#horizontalrule

== Pilota 1 --- Senza infrastruttura dedicata (Google Classroom + Gemini)
<pilota-1-senza-infrastruttura-dedicata-google-classroom-gemini>
Nella fase iniziale non è richiesta alcuna installazione locale. Si utilizza una #strong[Gem] di Gemini all'interno di Google Workspace for Education, creata e posseduta da un account istituzionale dell'Istituto (non personale, per continuità), condivisa solo all'interno dell'organizzazione, con istruzioni che impongono il metodo socratico e i livelli di aiuto L0--L4. Versione del modello e data di congelamento delle istruzioni sono registrate nel protocollo di sperimentazione.

#table(
  columns: (25%, 75%),
  align: (auto,auto,),
  table.header([Elemento], [Collocazione nel repository],),
  table.hline(),
  [Istruzioni di sistema per la Gem], [#NormalTok("gemini-gem/GEM_SYSTEM_INSTRUCTIONS.md");],
  [Skill (stesso nucleo maieutico; non usata con studenti nel Pilota 1, serve a riuso e confronto)], [#NormalTok("skills/socratic-db/SKILL.md");],
  [Modalità d'uso], [Condivisione della Gem via Google Classroom; gli studenti consegnano le trascrizioni del dialogo come allegato al compito],
)
L'uso di Gemini è subordinato a conferma del DPO rispetto alle policy dell'Istituto. Non si inseriscono dati personali reali nelle tracce.

Il formato #NormalTok("SKILL.md"); è lo stesso adottato da skill socratiche riusabili pubblicate in ambito industriale, in particolare #NormalTok("socratic-tutor"); di Jane Street (licenza MIT), discussa e confrontata criticamente nello stato dell'arte (#ref(<sec-jane-street-socratic-tutor>, supplement: [Sezione])). Da quel confronto il nucleo comune recepisce alcune micro-regole di dialogo (una domanda alla volta, ri-verifica dopo L3/L4, ripasso intercalato, comandi di progresso e di salvataggio pseudonimizzato dello stato) e ne rifiuta altre (deroga «dimmelo e basta», mappa numerica delle competenze, valutazione finale del tutor), perché incompatibili con il contesto scolastico e con la configurazione non sommativa. Le istruzioni Gem, Skill e Modelfile sono allineate su questo nucleo; nessuna parte del testo di Jane Street è copiata.

#horizontalrule

== Pilota 2 --- Verifica di fattibilità on-premise (Ollama)
<pilota-2-verifica-di-fattibilità-on-premise-ollama>
Quando i criteri di go del Pilota 1 sono soddisfatti, le stesse istruzioni socratiche possono essere caricate in un #strong[Modelfile] per Ollama, eseguito sulla workstation di laboratorio (obiettivo: 6 GB di VRAM, modelli quantizzati di dimensioni contenute).

#strong[Natura del pilota.] Il Pilota 2 è una verifica di fattibilità del modello locale, non un tutor di produzione. Serve a misurare, sull'hardware reale dell'Istituto: contesto utile, latenza per turno, qualità e stabilità del dialogo maieutico, rispetto di L0--L4 e assenza di fuga della soluzione su un campione di sessioni. Un esito negativo o parziale (qualità insufficiente, latenza inaccettabile) non invalida il Pilota 1: consente di restare su Gemini o di rivedere modello/quantizzazione.

#table(
  columns: (25%, 75%),
  align: (auto,auto,),
  table.header([Elemento], [Collocazione nel repository],),
  table.hline(),
  [Modelfile], [#NormalTok("ollama/Modelfile");],
  [Vincoli hardware], [Vedi anche Appendice A (scelta del modello e parametri di inferenza)],
)
Non si promuove, nella fase 1, l'installazione di modelli open-weight sui dispositivi personali degli studenti. L'eventuale esecuzione locale a casa è uno scenario evolutivo descritto nel protocollo di sperimentazione (sezione sul lavoro domestico).

#horizontalrule

== Composizione delle istruzioni per i Piloti 1 e 2
<composizione-delle-istruzioni-per-i-piloti-1-e-2>
Gem, Skill e Modelfile devono condividere un #strong[nucleo breve e invariabile]: identità socratica, divieto di fornire soluzioni complete o voti, lingua italiana, tutela dei dati e definizione dei livelli L0--L4. Questo nucleo è integrato, per la singola interazione, da un modulo relativo alla fase o consegna corrente.

Il modulo di consegna descrive il risultato atteso, le dimensioni di qualità (correttezza oggettiva, completezza, minimalità, pertinenza: giudizi semantici, non punteggi), il formato previsto, gli errori ricorrenti e pochi esempi pertinenti. I livelli L0--L4 restano invece una regola di formulazione trasversale: stabiliscono se presentare un esito, una domanda, un controesempio, un principio o un esempio isomorfo; non richiedono artefatti runtime distinti.

Nei primi due piloti si mantiene quindi una sola configurazione per runtime (una Gem, una Skill e un Modelfile), per evitare disallineamenti e passaggi impropri tra tutor. Una raccolta di esempi fase × livello può essere mantenuta separatamente e usata in modo selettivo; non va riversata integralmente nelle istruzioni statiche, perché sottrae contesto alla traccia, all'elaborato e alla conversazione. Solo una futura fase con input, formati o controlli deterministici sostanzialmente diversi giustifica una configurazione separata.

Una Gem e un Modelfile non selezionano dinamicamente il modulo di consegna: nei Piloti 1 e 2 questa scelta è effettuata manualmente, attraverso la presentazione del percorso, l'indicazione esplicita della fase e l'istruzione contestuale fornita dal docente o dallo studente. La selezione automatica richiede un componente applicativo esterno e appartiene quindi ai piloti con orchestratore.

La configurazione va considerata tecnicamente fattibile ma da validare sul campo. Per Gemini occorre verificare il rispetto effettivo delle istruzioni e la sostenibilità del passaggio manuale; per Ollama vanno misurati contesto utile, latenza e qualità della risposta sul modello e sull'hardware selezionati. In entrambi i casi la verifica include aderenza a L0--L4, pertinenza del feedback e assenza di fuga della soluzione.

Su dialoghi multi-turno i modelli tendono alla compiacenza (#emph[sycophancy]) e alla deriva. Mantenere il comportamento maieutico richiede un processo di affinamento continuo: aggiornamento del nucleo e dei moduli di consegna, golden set di regressione, revisione campionaria delle trascrizioni. Niente è «imposta e dimentica».

#horizontalrule

== Pilota intermedio (eventuale) e Piloti 3--4
<pilota-intermedio-eventuale-e-piloti-34>
#strong[Pilota intermedio eventuale.] L'organico scolastico da solo difficilmente realizza in tempi brevi validatori, filtro di non-fuga automatico e golden set. La collaborazione Health School (ricercatrice Bacaro, Università di Bologna) e un eventuale supporto di ricerca su basi di dati e didattica dell'informatica possono rendere realistico un pilota dedicato a prototipi minimi: checklist eseguibile, parser leggero, primi test automatici di non-fuga, senza ancora orchestratore e sandbox completi. Non è una fase obbligatoria del protocollo scolastico.

#strong[Piloti 3 e 4 --- Stack parziale e completo.] I controlli deterministici, la sandbox SQLite e l'architettura ibrida completa sono descritti in #strong[Appendice A]. I formati di consegna strutturati (YAML e affini), utili quando i controlli automatici sono attivi, sono in #strong[Appendice B]. Nella fase iniziale della sperimentazione (Pilota 1) tali formati #strong[non] sono obbligatori per gli studenti. Fino a quando non esiste software funzionante, non si presenta lo stack come operativo.

#horizontalrule

== Principio di separazione
<principio-di-separazione>
#table(
  columns: (68.57%, 31.43%),
  align: (auto,auto,),
  table.header([Documento / componente], [Contenuto],),
  table.hline(),
  [Corpo principale (capitoli 1--7 del volume)], [Pedagogia, protocollo di sperimentazione, privacy, governance, metriche],
  [Appendice A], [Architettura, hardware, controlli deterministici, ipotesi di sistema avanzato],
  [Appendice B], [Formati di consegna e schemi (YAML, template Markdown, catalogo tracce)],
  [Appendice C (questo file)], [Collegamento operativo a Gem, Skill e Modelfile],
  [File #NormalTok("gemini-gem/");, #NormalTok("ollama/");, #NormalTok("skills/");], [Sorgenti pronti all'uso],
)



#bibliography(("riferimenti.bib"))

