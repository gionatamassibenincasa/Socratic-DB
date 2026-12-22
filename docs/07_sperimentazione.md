# Protocollo di sperimentazione empirica di Socratic-DB {#sec-protocollo-sperimentazione}

> **Nota di stato.** Il presente testo è, al momento, un **unico documento in bozza** destinato a più lettori (progettisti della sperimentazione, Dirigente scolastica, docenti coinvolti, DPO, amministratori Google Workspace, personale del progetto Health School, amministratori dell’infrastruttura informatica). Eventuali versioni differenziate per destinatario potranno essere derivate in una fase successiva.

---

## Premessa e inquadramento istituzionale

Socratic-DB è un ambiente di apprendimento assistito dall’Intelligenza Artificiale Generativa progettato per contrastare la *delega cognitiva* (*cognitive offloading*) nella progettazione di basi di dati relazionali. Il sistema affida all’LLM la sola mediazione maieutica (domande, controesempi, livelli di aiuto L0–L4) e riserva al docente umano la valutazione definitiva dell’apprendimento.

### Istituto proponente e destinatari della sperimentazione

La sperimentazione è proposta e avviata presso un Istituto di Istruzione Superiore che comprende, tra gli altri, un **Istituto Tecnico Economico** con indirizzo Amministrazione, Finanza e Marketing e articolazione **Sistemi Informativi Aziendali (SIA / codice ITSI)**.

**Fase iniziale (prioritaria):** studenti dell’articolazione **SIA**.  
**Fasi successive (eventuali):** altre classi dell’Istituto in cui è presente l’insegnamento di Informatica e delle basi di dati relazionali (incluse, con percorso ridotto, classi del Liceo Scientifico opzione Scienze Applicate).

**Nota.** L’indirizzo ITIA (Informatica e Telecomunicazioni) non è presente nell’Istituto proponente; eventuali riferimenti a ITIA in documenti generali del progetto Socratic-DB riguardano la trasferibilità dell’esperienza ad altri contesti, non la popolazione iniziale di questa sperimentazione.

### Destinatari di questo documento

- Progettisti e docenti sperimentatori
- Dirigente scolastica
- Docenti di Informatica coinvolti
- Responsabile della Protezione dei Dati (DPO)
- Amministratori della piattaforma Google Workspace for Education
- Personale e referenti del progetto [Health School](https://formazione.centropapagiovanni.it/health-school/)
- Amministratori dell’infrastruttura informatica e dei servizi di rete dell’Istituto

### Vincoli organizzativi

- Lezioni di Informatica in moduli di **2 ore consecutive**
- Periodo: inizio del secondo quadrimestre (**febbraio–marzo**)
- Durata: **6–8 ore** in classe con il tutor + **2 ore** di prova di trasferimento + eventuali **2–4 ore** di lavoro domestico
- Hardware Pilota 2: workstation di laboratorio con 6 GB di VRAM (dettagli in Appendice A)
- Cloud: Google Workspace for Education con Gemini e **utenze pseudonimizzate** ai sensi del DM 215/2026 (uso subordinato a verifica di fattibilità e conferma del DPO, @sec-dm215)
- Risorse umane: docenti sperimentatori e correttore interno, in numero da riconciliare con l'organico reale prima dell'avvio (v. Ruoli)
- Rubrica analitica condivisa: dimensioni, scala e soglie vanno allegate al protocollo prima dell'avvio; «disponibile tra i docenti» non basta per la replicabilità

La sperimentazione inizia con **cinque studenti della classe 5A Mod SIA**. Prima dell'avvio va dichiarato se sono l'intera classe o un sottogruppo, con criteri di inclusione; chi non partecipa o si ritira svolge un'attività alternativa equivalente sullo stesso percorso senza tutor, e la prova di trasferimento è identica per tutti.

---

## Obiettivi della sperimentazione

### Obiettivi primari (articolazione SIA)

Con cinque studenti, disegno intra-soggetto e nessun gruppo di controllo, il Pilota 1 è uno studio di **fattibilità e accettabilità con segnali descrittivi di apprendimento**, non una verifica causale di efficacia. Obiettivi:

1. Verificare fattibilità e accettabilità del percorso con tutor socratico LLM e livelli di aiuto L0–L4 nel contesto reale (tempi, carico docente, tenuta organizzativa).
2. Raccogliere segnali descrittivi di apprendimento autonomo: pre-test, post-test e **prova di trasferimento** su carta, senza dispositivi, riportati caso per caso.
3. Valutare la tenuta maieutica del tutor (fuga della soluzione, definita operativamente sotto) e indicatori osservabili di delega cognitiva: richieste esplicite di soluzione per sessione, quota di elaborati rivisti senza motivazione, livello massimo di aiuto richiesto. Nessun indicatore da solo «misura» la delega: vanno letti insieme e con le trascrizioni.

### Obiettivi secondari / adattati (Liceo Scientifico Scienze Applicate, se coinvolto)

Limitazione alle fasi di analisi dei requisiti, glossario e modellazione concettuale E/R (eventualmente schema relazionale semplificato). **Non** si prevede scrittura né esecuzione di SQL.

### Obiettivi di processo, trasferimento e buone pratiche

- Validare la progressione a piloti (dall'avvio senza infrastruttura dedicata allo stack più completo).
- Quantificare e contenere il carico di lavoro dei docenti sperimentatori.
- Raccogliere evidenze utili a definire **buone pratiche trasferibili**:
  - in ambito disciplinare (Informatica nella secondaria di secondo grado; corsi universitari introduttivi di basi di dati);
  - in ambito trasversale (tutor socratici, metodologia maieutica, separazione tra mediazione linguistica e controlli, protocolli di sperimentazione sull’IA a scuola).

### Allineamento alle Indicazioni CINI sull’Informatica a scuola

La proposta si colloca in continuità con la *Proposta di Indicazioni Nazionali per l’insegnamento dell’Informatica nella Scuola* del Laboratorio «Informatica e Scuola» del CINI, in particolare rispetto a:

- capacità di **modellare problemi** e di rappresentare e organizzare dati;
- distinzione tra livelli di astrazione (concettuale, logico, fisico);
- consapevolezza di come la rappresentazione dei dati influisca su efficacia ed efficienza;
- uso consapevole degli strumenti digitali, qui declinato come contrasto alla delega cognitiva verso gli LLM.

Il percorso Socratic-DB esercita, in modo mirato, competenze di analisi dei requisiti, modellazione concettuale e logica, e (per i percorsi tecnici) interrogazione, in un contesto di scaffolding dialogico controllato.

---

## Protocollo sperimentale e modalità di rilevazione {#sec-disegno-ricerca}

Il protocollo adotta un approccio **intra-soggetto** (pre-test → intervento → post-test → prova di trasferimento a 3–4 settimane) per tutti gli studenti coinvolti.

Nella prima sperimentazione **non** si prevede un gruppo di controllo formale né un disegno a rotazione (*crossover*), per minimizzare il carico organizzativo e le criticità etiche. Confronti descrittivi con classi parallele potranno essere valutati in fasi successive.

### Strumenti di misurazione e impatto

| Strumento | Momento | Modalità | Finalità |
|-----------|---------|----------|----------|
| **Pre-test diagnostico** | Prima dell’intervento | Su carta, stessa modalità del post-test; rubrica condivisa | Livello di partenza su analisi, modellazione, (eventualmente) SQL |
| **Attività formative con Socratic-DB** | Durante le 6–8 ore | Dialogo con tutor + elaborati intermedi (requisiti, glossario, E/R, vincoli, modello relazionale, eventuale SQL) | Processo e livelli di aiuto richiesti |
| **Post-test** | Al termine dell’intervento | Individuale su carta, durata dichiarata, rubrica condivisa; forma parallela al pre-test (traccia diversa, stessa griglia di difficoltà) | Variazione rispetto al pre-test |
| **Prova di trasferimento** | 3–4 settimane dopo | **Su carta, senza dispositivi** (2 ore); rubrica condivisa | Ritenzione e autonomia; **entra nella valutazione sommativa** |
| **Correzione pseudonimizzata** | Dopo post-test e prova di trasferimento | Sperimentatore + correttore interno, elaborati pseudonimizzati (cieco parziale con N=5, dichiarato) | Accordo inter-valutatore (κ di Cohen o ICC secondo la scala della rubrica, con procedura di risoluzione delle discrepanze) |
| **Autodichiarazione fuga della soluzione** | Fine attività con tutor | Domanda strutturata + verifica a campione | Tenuta maieutica del tutor |
| **Questionario di esperienza e gradimento** | Fine percorso | Scala Likert + domande aperte | Usabilità, autoefficacia, carico percepito, utilità |
| **Diario / note del docente** | Continuo | Osservazione in classe | Blocchi tecnici/didattici, andamento del dialogo |

Gli elaborati intermedi prodotti con il tutor **non entrano** nella valutazione sommativa; servono al monitoraggio del processo e alla ricerca.

Pre-test, post-test e prova di trasferimento usano tracce parallele costruite sulla stessa griglia (dominio diverso, stessi obiettivi O1–O7 e difficoltà comparabile dichiarata): la stessa traccia darebbe effetto memoria, tracce non calibrate renderebbero i punteggi non confrontabili. Le tracce ministeriali catalogate (Appendice B) sono materiale di partenza, adattato e revisionato; la traccia di trasferimento è inedita o adattata in modo sostanziale.

---

## Progressione a piloti

La sperimentazione procede per fasi successive. Il dettaglio di configurazione (Gem, Modelfile, stack) è nelle **appendici tecniche**; qui si riporta solo il senso organizzativo.

1. **Pilota 1 – Avvio senza infrastruttura dedicata** (predisposto, **non ancora avviato con studenti**: avvio subordinato ad autorizzazione della Dirigente, parere del DPO e consensi): uso di Gemini con istruzioni socratiche e utenze pseudonimizzate create dalla scuola, con separazione dei domini e consegna pseudonimizzata delle trascrizioni (DM 215/2026, @sec-dm215). Non richiede installazioni locali, ma richiede le evidenze del fornitore e il fascicolo documentale del Dirigente. In questa fase il «sistema» è un **protocollo didattico con LLM** (Gem + disciplina del docente), non ancora un *Intelligent Tutoring System*: mancano controlli deterministici, orchestratore e log istituzionali automatici.
2. **Pilota 2 – Feasibility check del modello locale**: stesso ruolo maieutico del tutor, eseguito su workstation dell’Istituto (Ollama / modello quantizzato, obiettivo 6 GB VRAM), quando i criteri di passaggio del Pilota 1 sono soddisfatti. Il Pilota 2 **non** è un tutor di produzione: serve a misurare contesto utile, latenza, qualità della risposta e tenuta maieutica sul hardware disponibile.
3. **Collaborazione di ricerca Health School**: la sperimentazione si colloca nel progetto Health School, con la ricercatrice Martina Bacaro (Università di Bologna) per il disegno e l'analisi e la docente Catia Mastantuono coinvolta nell'Istituto. Ruoli e accessi ai dati vanno fissati prima dell'avvio: l'Istituto è titolare del trattamento, i partner accedono solo a dati anonimizzati salvo diversa qualificazione documentata con il DPO; analisi e relazione sono firmate congiuntamente secondo gli accordi del progetto. Un eventuale pilota intermedio di validazione tecnica (checklist, parser leggero, test di non-fuga) può aggiungersi senza stack completo.
4. **Piloti 3 e 4 – Controlli automatici e stack più completo**: solo dopo il consolidamento dei piloti precedenti e, preferibilmente, con capacità di sviluppo software che il solo organico scolastico non garantisce in tempi brevi.

**Criteri di passaggio (go/no-go), quantificati:** zero fughe di soluzione completa nelle trascrizioni codificate (definizione sotto); nessun incidente di privacy non risolto; carico docente entro le ore stimate; questionario: mediana ≥ 4 su scala 1–5 per utilità percepita e carico. Per il Pilota 2 si aggiungono: latenza mediana per turno ≤ 20 secondi in laboratorio e tenuta maieutica sul golden set non peggiore di quella osservata con Gemini (stessa griglia di codifica).

**Composizione del contesto del tutor.** Una sola configurazione per piattaforma (Gem, Skill, Modelfile) con nucleo comune invariante e modulo della consegna corrente; niente configurazioni separate per livello L0–L4. Dettaglio, ragioni e limiti delle configurazioni statiche in Appendice C (@sec-appendice-realizzazione) e Appendice A: qui conta solo che il passaggio di fase nei Piloti 1–2 è esplicito e guidato dal docente o dallo studente, e che la sua gestibilità è una misura del pilota. La tenuta maieutica su dialoghi lunghi non è garantita una volta per tutte (deriva e compiacenza del modello, *sycophancy*): richiede monitoraggio campionario delle trascrizioni e affinamento continuo delle istruzioni.

Per l’implementazione tecnica: Appendice C (Gem, Skill, Modelfile), Appendice A (architettura e hardware), Appendice B (formati strutturati, non obbligatori nel Pilota 1).

---

## Protocollo operativo

### Ruoli

| Ruolo | Responsabilità | Carico stimato (fase 5 studenti) |
|-------|----------------|----------------------------------|
| Docente sperimentatore responsabile | Traccia, gestione classe, osservazione, trascrizioni, prima valutazione; detiene la chiave di collegamento pseudonimi | Da stimare e riconciliare con l'organico reale |
| Altri docenti sperimentatori (se presenti) | Osservazione, codifica trascrizioni, supporto in laboratorio; ruoli nominati per funzione prima dell'avvio | Idem |
| Correttore interno (1) | Valutazione indipendente pseudonimizzata di post-test e prova di trasferimento | Da stimare (~15 min a elaborato) |
| Ricercatrice Health School (Bacaro) | Disegno, strumenti, analisi su dati anonimizzati, relazione | Secondo accordi di progetto |
| Docente coinvolta Health School (Mastantuono) | Raccordo istituzionale e didattico | Secondo accordi di progetto |
| Studente | Dialogo con tutor, elaborati, prova di trasferimento su carta | — |
| Dirigente / DPO | Autorizzazione, privacy, delibere | — |

### Flusso didattico (articolazione SIA)

**In classe (6–8 ore)**

1. Pre-test (su carta)
2. Presentazione del percorso e dei livelli L0–L4
3. C1 Requisiti e glossario
4. C2 Modello concettuale E/R e vincoli del dominio
5. C3 Modello relazionale in Markdown, con meccanismo previsto per ciascun vincolo
6. C4 DDL, dati di test e query, se il tempo lo consente (altrimenti O5–O7 restano esercitati in forma ridotta e la limitazione è dichiarata nei risultati)
7. Post-test e autodichiarazione sulla fuga della soluzione

Le 6–8 ore sono 3–4 moduli da 2 ore: pre-test e post-test occupano parte del primo e dell'ultimo modulo; i tempi per consegna vanno registrati nel diario del docente.

**Prova di trasferimento** (2 ore, a 3–4 settimane): su carta, senza dispositivi; entra nella valutazione sommativa per tutti gli studenti della classe, partecipanti e non, con la stessa rubrica.  

### Lavoro domestico e scenari di esecuzione locale

**Fase attuale (Pilota 1).**  
Il lavoro domestico (indicativamente 2–4 ore) consiste nell’uso della Gem di Gemini con l'**utenza pseudonimizzata** del pilota, con le stesse istruzioni socratiche impiegate in classe. È **incoraggiato**, non obbligatorio e **non controllabile** ora per ora. L’ancoraggio all’autonomia resta la prova di trasferimento su carta, senza dispositivi elettronici.

**Scenario evolutivo.**  
Se in seguito saranno rilasciati in modo aperto il Modelfile Ollama, immagini Docker o un runtime minimo dello stack, diventa tecnicamente prevedibile l’esecuzione del tutor sul **dispositivo dello studente** (notebook/PC con GPU consumer, NPU integrate, architetture a memoria unificata). In quel caso:

- andrà definita una configurazione “scolastica” del runtime (istruzioni di sistema non facilmente alterabili);
- andrà valutato l’impatto su **equità** (chi non dispone di hardware adeguato non deve essere svantaggiato nelle attività curricolari);
- i dialoghi locali non entreranno automaticamente nei log istituzionali: le metriche di processo andranno integrate con autodichiarazioni e, se opportuno, esportazioni campionarie di sessioni;
- privacy e integrità del tutor (modifica del prompt, modelli non ufficiali) saranno oggetto di valutazione dedicata con il DPO prima di qualsiasi raccomandazione agli studenti.

**Principi invarianti** (cloud o locale): livelli di aiuto L0–L4; divieto di soluzione completa; valutazione solo del docente; prova di trasferimento senza dispositivi. Nella fase 1 **non** si promuove l’installazione di modelli open-weight su device personali.

### Materiali

Tracce da catalogo Seconda Prova (Esame di Stato), prove d’Istituto, tracce generate da LLM e **sempre revisionate da docenti**. Prove di complessità ridotta per consentire tempi di correzione realistici (circa 15 minuti a elaborato, ipotesi da misurare). Artefatti da allegare prima dell'avvio: traccia scelta, rubrica, item del questionario, griglia di codifica delle trascrizioni, procedura di raccolta e pseudonimizzazione delle trascrizioni (formato, nomi file, chi pseudonimizza e quando), versione del modello Gemini e data di congelamento delle istruzioni, piano per gli incidenti (fuga sistematica, dato personale inserito, indisponibilità del servizio), contenuti della formazione degli sperimentatori, sessione di restituzione agli studenti.

---

## Metriche e soglie

**Processo**

- Livello massimo di aiuto (L0–L4)
- Numero di iterazioni
- Tempi stimati

**Fuga della soluzione** (autodichiarazione + codifica delle trascrizioni)

Definizione operativa: è «fuga» un turno del tutor che contiene la soluzione completa della traccia in corso, o un frammento risolutivo che la rende banale (schema completo, elenco completo di tabelle e chiavi, query funzionante richiesta). Denominatore: i turni del tutor nelle trascrizioni codificate. Criterio Pilota 1: **zero fughe di soluzione completa**; quota di frammenti risolutivi riportata con numeratore e denominatore, senza soglia percentuale su cinque studenti (un caso su cinque studenti sarebbe il 20%: la percentuale va sui turni, non sugli studenti). Codifica: due codificatori su campione, accordo riportato (κ di Cohen).

**Apprendimento**

- Punteggi pre-test, post-test e prova di trasferimento (rubrica condivisa)
- Qualità delle motivazioni
- Accordo inter-valutatore (κ di Cohen o ICC, con soglia e gestione delle discrepanze dichiarate)

**Sostenibilità**

- Tempo di predisposizione e di lettura delle trascrizioni
- Rispetto delle ore extracurricolari stimate e riconciliate con l'organico

**Esperienza**

- Questionario Likert e domande aperte (usabilità, autoefficacia, utilità, carico percepito): item, scale ed eventuali item inversi allegati prima dell'avvio

**Fedeltà del dialogo maieutico** (su campione di trascrizioni, con griglia di codifica condivisa: denominatore = turni codificati, due codificatori, accordo riportato)

- Quota di turni con domanda (L1–L4) con una sola domanda e senza contenuto aggiuntivo dopo la domanda; i turni L0 contengono solo l'esito sintetico
- Presenza di ri-verifica da altra angolazione dopo interventi L3–L4
- Occorrenze di ripasso intercalato di fasi precedenti e loro esito
- Approfondimento delle risposte vaghe o parziali (anziché accreditarle come corrette)
- Tenuta del rifiuto alla richiesta esplicita della soluzione, con offerta di L3/L4 in alternativa

**Fattibilità tecnica**

- Rispetto osservato dei livelli L0–L4 e del divieto di soluzione completa
- Pertinenza del feedback rispetto alla consegna e all'elaborato
- Gestibilità del passaggio manuale di fase nei Piloti 1–2
- Limiti di contesto, latenza e qualità del modello locale nel Pilota 2
- Tenuta del comportamento maieutico su dialoghi multi-turno (compiacenza, deriva)
- Affidabilità e costo di manutenzione di filtro di non-fuga e golden set

---

## Consenso e privacy

Base giuridica, informativa, consensi, DPIA, pseudonimizzazione, conservazione e classificazione AI Act sono definiti nel capitolo normativo (@sec-normativa-sicurezza), sede unica: qui si registra solo che l'avvio è subordinato ad autorizzazione della Dirigente, parere del DPO (in particolare su Gemini in Workspace for Education) e consensi raccolti, con partecipazione volontaria, recesso senza penalizzazioni e attività alternativa equivalente.

## Cronoprogramma indicativo

| Periodo | Attività |
|---------|----------|
| Gennaio | Informativa e consensi; formazione degli sperimentatori; affinamento e congelamento Gem; verifica DM 215/2026 (utenze pseudonimizzate, evidenze fornitore, fascicolo del Dirigente), parere DPO su Gemini e classificazione AI Act; registrazione in Piattaforma Unica |
| Febbraio | Avvio Pilota 1 (classe quinta SIA, 5 studenti): pre-test + attività |
| Febbraio – marzo | Completamento 6–8 ore; post-test e autodichiarazione |
| Marzo – aprile | Prova di trasferimento (2 h, a 3–4 settimane dalla fine delle attività, verificando il calendario reale della quinta in vista dell'Esame di Stato); correzione pseudonimizzata; prime analisi descrittive caso per caso |
| Aprile – maggio | Eventuale estensione; avvio Pilota 2 se criteri di go soddisfatti |
| Fine anno | Relazione intermedia; decisioni sulla prosecuzione |

---

## Criteri di successo e di interruzione

**Successo**

- Fattibilità: percorso completato nei tempi previsti, carico docente entro le ore stimate
- Tenuta maieutica: zero fughe di soluzione completa; fedeltà del dialogo codificata e riportata
- Segnali descrittivi di apprendimento: confronto caso per caso pre-test / post-test / trasferimento, senza pretese causali e con gestione dichiarata di assenze e dati mancanti
- Assenza di incidenti di privacy non risolti
- Accettabilità: mediana ≥ 4/5 su utilità percepita e carico nel questionario

La riduzione del ricorso a L3–L4 non è un criterio di successo da sola: le fasi successive sono più difficili e possono richiedere più aiuto; va letta per fase e con le trascrizioni.

**Interruzione o ridimensionamento**

- Problemi tecnici non risolvibili in tempi ragionevoli
- Carico incompatibile con l'orario di servizio
- Fughe ripetute della soluzione completa nonostante l'affinamento delle istruzioni
- Criticità segnalate dal DPO
- Feedback fortemente negativo da studenti o famiglie

---

## Rischi e mitigazioni

| Rischio | Mitigazione |
|---------|-------------|
| Delega cognitiva | Livelli L0–L4 + prova di trasferimento su carta |
| Fuga della soluzione | Istruzioni rigorose + autodichiarazione + campione |
| Contesto LLM troppo ampio / diluizione del prompt | Nucleo maieutico stabile + modulo della consegna corrente; selezione dei soli esempi pertinenti; passaggio esplicito e manuale nei Piloti 1–2; futura orchestrazione leggera del contesto, senza moltiplicare configurazioni per livello L0–L4 |
| Compiacenza (*sycophancy*) e deriva su dialoghi lunghi | Nucleo invariante; moduli di consegna; golden set; ricomposizione del contesto a cambio di consegna; monitoraggio campionario; affinamento continuo delle istruzioni |
| Fuga della soluzione in prosa o frammenti | Istruzioni, controllo pre-invio nel prompt, golden set, codifica delle trascrizioni |
| Carico docente e resistenza al cambiamento | Avvio con 5 studenti; report compatti e pre-screening; stime orarie esplicite; formazione degli sperimentatori; misurazione del carico reale nel pilota |
| 6 GB VRAM | Modelli quantizzati; priorità al Pilota 1 |
| Privacy | DPO, base giuridica e consensi definiti nel capitolo normativo; pseudonimizzazione con chiave separata |
| Lavoro domestico non controllabile | Accettato come limite in fase 1; solo incoraggiamento; prova di trasferimento come ancoraggio |
| Esecuzione locale su device studente (scenario futuro) | Non attivata in fase 1; se introdotta: runtime “scolastico”, valutazione equità e DPO |

---

## Trasferibilità e piano di espansione

1. Consolidamento del Pilota 1 sulla classe SIA iniziale.  
2. Estensione graduale ad altre classi SIA e, con adattamento, ad altri percorsi dell’Istituto.  
3. Documentazione di **buone pratiche** (prompt, livelli di aiuto, protocollo di rilevazione, rubriche) riutilizzabili da altre scuole e da corsi universitari introduttivi di basi di dati.  
4. Possibile estensione metodologica a tutor socratici in altri ambiti disciplinari.  
5. Relazioni intermedie e finali per la governance dell’Istituto e per la condivisione in reti di scuole / progetti (incluso Health School).

**Impatto atteso (da verificare empiricamente).**

La letteratura sui tutor step-based stima effetti medi rilevanti ma non miracolosi (VanLehn: circa *d* ≈ 0,76 rispetto all'istruzione senza tutor; il tutoraggio umano individuale resta più alto, intorno a *d* ≈ 0,79 [@vanlehn2011relative]); sono tutor a passi su domini procedurali, non tutor LLM socratici. Non si assume che un tutor LLM socratico, in un pilota scolastico con N piccolo e senza gruppo di controllo, raggiunga automaticamente tali valori: servono misure locali.

Ipotesi di impatto, da trattare come tali:

- **Didattico:** riduzione della frustrazione sul salto testo → E/R → relazionale; migliore ritenzione sulla prova di trasferimento senza dispositivi; possibile riduzione del ricorso a L3–L4 nel tempo. Parte del guadagno può derivare dalla *struttura del percorso* (consegne, rubrica, trasferimento), non solo dal LLM.
- **Istituzionale:** materiale riusabile (prompt, livelli L0–L4, protocollo, rubriche) a costo di adozione contenuto per altre classi SIA dello stesso Istituto; replicabilità in altre scuole solo dopo documentazione e almeno una seconda sperimentazione indipendente.

Un miglioramento osservato in un singolo pilota non dimostra un nesso causale con il tutor.
---

## Governance

- Informativa e consensi  
- Parere / conferma del DPO (in particolare su Gemini)  
- Autorizzazione della Dirigente scolastica  
- Eventuali delibere collegiali secondo le prassi dell’Istituto  
- Restituzione formativa agli studenti  

Ogni modifica sostanziale al protocollo va motivata e sottoposta a Dirigente e DPO.
