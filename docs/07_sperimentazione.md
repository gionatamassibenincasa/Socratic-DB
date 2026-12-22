# Protocollo di sperimentazione empirica di Socratic-DB {#sec-protocollo-sperimentazione}

> **Nota di stato.** Il presente testo è, al momento, un **unico documento in bozza** destinato a più lettori (progettisti della sperimentazione, Dirigente scolastico, docenti coinvolti, DPO, amministratori Google Workspace, personale del progetto Health School, amministratori dell’infrastruttura informatica). Eventuali versioni differenziate per destinatario potranno essere derivate in una fase successiva.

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
- Dirigente scolastico
- Docenti di Informatica coinvolti
- Responsabile della Protezione dei Dati (DPO)
- Amministratori della piattaforma Google Workspace for Education
- Personale e referenti del progetto [Health School](https://formazione.centropapagiovanni.it/health-school/)
- Amministratori dell’infrastruttura informatica e dei servizi di rete dell’Istituto

### Vincoli organizzativi

- Lezioni di Informatica in moduli di **2 ore consecutive**
- Periodo: inizio del secondo quadrimestre (**febbraio–marzo**)
- Durata: **6–8 ore** in classe con il tutor + **2 ore** di prova di trasferimento + eventuali **2–4 ore** di lavoro domestico
- Hardware: workstation di laboratorio con **6 GB di VRAM**, 64 GB di RAM, 32 thread
- Cloud: Google Workspace for Education con Gemini (uso subordinato a conferma del DPO)
- Risorse umane: **3 docenti sperimentatori** + **1 correttore in cieco** interno
- Rubrica analitica condivisa già disponibile tra i docenti

La sperimentazione inizia con una classe quinta SIA di **5 studenti** e può essere estesa in modo progressivo e controllato.

---

## Obiettivi della sperimentazione

### Obiettivi primari (articolazione SIA)

1. Verificare se l’uso di un tutor socratico basato su LLM, con livelli di aiuto espliciti L0–L4, riduce la delega cognitiva e favorisce l’acquisizione autonoma delle competenze di modellazione e interrogazione di basi di dati.
2. Misurare l’efficacia didattica attraverso pre-test, post-test e **prova di trasferimento** su carta, senza dispositivi elettronici.
3. Valutare la tenuta maieutica del tutor (assenza di “fuga della soluzione”) e la sostenibilità operativa per il docente.

### Obiettivi secondari / adattati (Liceo Scientifico Scienze Applicate, se coinvolto)

Limitazione alle fasi di analisi dei requisiti, glossario e modellazione concettuale Entity-Relationship (eventualmente schema relazionale semplificato). **Non** si prevede scrittura né esecuzione di SQL.

### Obiettivi di processo, trasferimento e buone pratiche

- Validare la progressione a piloti (da zero-infrastructure a stack più completo).
- Quantificare e contenere il carico di lavoro dei docenti sperimentatori.
- Raccogliere evidenze utili a definire **buone pratiche trasferibili**:
  - in ambito disciplinare (Informatica nella secondaria di secondo grado; corsi universitari introduttivi di basi di dati);
  - in ambito trasversale (tutor socratici, metodologia maieutica, separazione tra mediazione linguistica e controlli, protocolli di sperimentazione sull’IA a scuola).

### Allineamento alle Indicazioni CINI sull’Informatica a scuola

La proposta si colloca in continuità con la *Proposta di Indicazioni Nazionali per l’insegnamento dell’Informatica nella Scuola* del Laboratorio «Informatica e Scuola» del CINI, in particolare rispetto a:

- capacità di **modellare problemi** e di rappresentare e organizzare dati;
- distinzione tra livelli di astrazione (concettuale / logico);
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
| **Pre-test diagnostico** | Prima dell’intervento | Su carta o in laboratorio controllato; rubrica condivisa | Livello di partenza su analisi, modellazione, (eventualmente) SQL |
| **Attività formative con Socratic-DB** | Durante le 6–8 ore | Dialogo con tutor + elaborati intermedi (glossario, E/R, modello logico) | Processo e livelli di aiuto richiesti |
| **Post-test** | Al termine dell’intervento | Individuale, rubrica condivisa | Variazione rispetto al pre-test |
| **Prova di trasferimento** | 3–4 settimane dopo | **Su carta, senza dispositivi** (2 ore); rubrica condivisa | Ritenzione e autonomia; **entra nella valutazione sommativa** |
| **Correzione in cieco** | Dopo post-test e prova di trasferimento | Sperimentatore + correttore interno | Accordi inter-valutatore; riduzione bias |
| **Autodichiarazione fuga della soluzione** | Fine attività con tutor | Domanda strutturata + verifica a campione | Tenuta maieutica del tutor |
| **Questionario di esperienza e gradimento** | Fine percorso | Scala Likert + domande aperte | Usabilità, autoefficacia, carico percepito, utilità |
| **Diario / note del docente** | Continuo | Osservazione in classe | Blocchi tecnici/didattici, andamento del dialogo |

Gli elaborati intermedi prodotti con il tutor **non entrano** nella valutazione sommativa; servono al monitoraggio del processo e alla ricerca.

Esempi di item per pre/post-test e prova di trasferimento potranno essere costruiti a partire dalle tracce ministeriali catalogate in `tracce/` (Seconda Prova SIA/ITSI e analoghe), adattate in complessità al tempo disponibile.

---

## Progressione a piloti

La sperimentazione procede per fasi successive. Il dettaglio di configurazione (Gem, Modelfile, stack) è nelle **appendici tecniche**; qui si riporta solo il senso organizzativo.

1. **Pilota 1 – Avvio senza infrastruttura dedicata** (già in corso): uso di Gemini tramite Google Classroom, con istruzioni socratiche. Non richiede installazioni locali. In questa fase il «sistema» è un **protocollo didattico con LLM** (Gem + disciplina del docente), non ancora un *Intelligent Tutoring System*: mancano controlli deterministici, orchestratore e log istituzionali automatici.
2. **Pilota 2 – Feasibility check del modello locale**: stesso ruolo maieutico del tutor, eseguito su workstation dell’Istituto (Ollama / modello quantizzato, obiettivo 6 GB VRAM), quando i criteri di passaggio del Pilota 1 sono soddisfatti. Il Pilota 2 **non** è un tutor di produzione: serve a misurare contesto utile, latenza, qualità della risposta e tenuta maieutica sul hardware disponibile.
3. **Pilota intermedio (eventuale, 2.5) – Collaborazione di ricerca**: se disponibile il supporto di un gruppo universitario (es. uno o due ricercatori SSD ING-INF/05 o affini con competenza su basi di dati e didattica dell’informatica), si può introdurre un pilota dedicato a prototipi minimi di validazione (checklist, parser leggero, primi test di non-fuga) senza ancora lo stack completo. Tale fase non è obbligatoria e dipende da accordi esterni all’Istituto.
4. **Piloti 3 e 4 – Controlli automatici e stack più completo**: solo dopo il consolidamento dei piloti precedenti e, preferibilmente, con capacità di sviluppo software che il solo organico scolastico non garantisce in tempi brevi.

**Criteri di passaggio (go/no-go):** tenuta maieutica entro le soglie di fuga; feedback positivo; assenza di incidenti di privacy; carico docente entro le stime. Per il Pilota 2 si aggiungono: latenza accettabile in laboratorio e qualità del dialogo non inferiore, in media, a quella osservata con Gemini sul campione di trascrizioni.

**Composizione del contesto del tutor.** Nei Piloti 1 e 2 si mantiene una sola Gem istituzionale e, rispettivamente, una sola Skill e un solo Modelfile. Moltiplicare le configurazioni non riduce il contesto della singola interazione: aumenta invece il rischio di divergenza tra istruzioni, di selezione del tutor errato e di frammentazione del percorso dello studente.

Il prompt è articolato in:

- un **nucleo comune**: ruolo socratico, divieto di soluzione completa e di valutazione, lingua italiana, protezione dei dati e definizioni dei livelli L0–L4;
- un **modulo della fase/consegna corrente**: obiettivo didattico, dimensioni di qualità del prodotto, formato atteso, errori tipici e pochi esempi pertinenti a requisiti, glossario, E/R, modello relazionale, DDL, dati o query;
- una **regola maieutica trasversale**: il livello L0–L4 determina come esporre una diagnosi, non quale attività didattica sia in corso.

Non si configurano Gem, Skill o Modelfile separati per ciascun livello L0–L4. I casi esemplificativi fase × livello possono essere mantenuti come materiale modulare e selezionati solo quando pertinenti; inserirli tutti in un prompt statico competerebbe con traccia, elaborato e cronologia del dialogo, riducendo l'affidabilità del comportamento maieutico. Una configurazione runtime distinta sarà valutata solo se una fase richiederà input, formati o controlli deterministici realmente diversi.

Gem e Modelfile sono configurazioni statiche: con una sola configurazione non selezionano autonomamente il modulo di consegna. Nei Piloti 1 e 2 il passaggio di fase e l'istruzione mirata restano quindi espliciti e guidati dal docente o dallo studente. Un orchestratore leggero potrà in seguito selezionare il modulo pertinente e limitare il contesto trasmesso. Il dettaglio operativo è in Appendice C.

La fattibilità operativa della scelta è un'ipotesi da verificare, non una proprietà già dimostrata. Il Pilota 1 confronterà, quando sostenibile, il nucleo comune da solo, il nucleo con istruzione manuale di fase e l'eventuale configurazione distinta per fase; per ciascun caso rileverà fuga della soluzione, rispetto del livello L0–L4, pertinenza del feedback e carico per docente e studenti. Il Pilota 2 aggiungerà la verifica di contesto, latenza e qualità del modello locale sull'hardware disponibile.

I modelli generativi, per addestramento e ottimizzazione alla utilità percepita dall’utente, tendono alla *sycophancy* (compiacere la richiesta). Su dialoghi multi-turno lunghi il rispetto dei livelli L0–L4 e del divieto di soluzione completa non è garantito una volta per tutte: richiede prompt engineering iterativo, monitoraggio e guardrail robusti (filtro di non-fuga, golden set, eventuale ricomposizione del contesto a cambio di fase). La mitigazione prevista (filtro, golden set, livelli espliciti) è corretta, ma in produzione non è «set and forget»: va considerata un processo di affinamento continuo.

Per l’implementazione tecnica: Appendice C (Gem, Skill, Modelfile), Appendice A (architettura e hardware), Appendice B (formati strutturati, non obbligatori nel Pilota 1).

---

## Protocollo operativo

### Ruoli

| Ruolo | Responsabilità | Carico stimato (fase 5 studenti) |
|-------|----------------|----------------------------------|
| Docente sperimentatore (3) | Traccia, gestione classe, osservazione, trascrizioni, prima valutazione | **12 ore** extracurricolari a docente |
| Correttore in cieco (1) | Valutazione indipendente post-test e prova di trasferimento | **5 ore** |
| Studente | Dialogo con tutor, elaborati, prova di trasferimento su carta | — |
| Dirigente / DPO | Autorizzazione, privacy, delibere | — |

### Flusso didattico (articolazione SIA)

**In classe (6–8 ore)**

1. Pre-test
2. Patto formativo e livelli L0–L4
3. Glossario (struttura: Termine, Definizione, Sinonimi, Omonimi/Da non confondere, Classificazione, Termini correlati)
4. Modello concettuale E/R (vincoli espliciti: cardinalità)
5. Modello logico in Markdown + vincoli in linguaggio naturale/SQL-like
6. Eventuali DDL/DML/query se il tempo lo consente
7. Post-test e autodichiarazione sulla fuga della soluzione

**Prova di trasferimento** (2 ore, a 3–4 settimane): su carta, senza dispositivi; entra nel voto.  

### Lavoro domestico e scenari di esecuzione locale

**Fase attuale (Pilota 1).**  
Il lavoro domestico (indicativamente 2–4 ore) consiste nell’uso della **Gem istituzionale** di Gemini, con le stesse istruzioni socratiche impiegate in classe. È **incoraggiato**, non obbligatorio e **non controllabile** ora per ora. L’ancoraggio all’autonomia resta la prova di trasferimento su carta, senza dispositivi elettronici.

**Scenario evolutivo.**  
Se in seguito saranno rilasciati in modo aperto il Modelfile Ollama, immagini Docker o un runtime minimo dello stack, diventa tecnicamente prevedibile l’esecuzione del tutor sul **dispositivo dello studente** (notebook/PC con GPU consumer, NPU integrate, architetture a memoria unificata). In quel caso:

- andrà definita una configurazione “scolastica” del runtime (system prompt non facilmente alterabile);
- andrà valutato l’impatto su **equità** (chi non dispone di hardware adeguato non deve essere svantaggiato nelle attività curricolari);
- i dialoghi locali non entreranno automaticamente nei log istituzionali: le metriche di processo andranno integrate con autodichiarazioni e, se opportuno, esportazioni campionarie di sessioni;
- privacy e integrità del tutor (modifica del prompt, modelli non ufficiali) saranno oggetto di valutazione dedicata con il DPO prima di qualsiasi raccomandazione agli studenti.

**Principi invarianti** (cloud o locale): livelli di aiuto L0–L4; divieto di soluzione completa; valutazione solo del docente; prova di trasferimento senza dispositivi. Nella fase 1 **non** si promuove l’installazione di modelli open-weight su device personali.

### Materiali

Tracce da catalogo Seconda Prova (Esame di Stato), prove d’Istituto, tracce generate da LLM e **sempre revisionate da docenti**. Prove di complessità ridotta per consentire tempi di correzione realistici (~15 min/compito).

---

## Metriche e soglie

**Processo**

- Livello massimo di aiuto (L0–L4)
- Numero di iterazioni
- Tempi stimati

**Fuga della soluzione** (autodichiarazione + verifica a campione)

- Campione di 5 studenti: inferiore al 10 %
- Campione ampio: inferiore al 5 %

**Apprendimento**

- Punteggi pre-test, post-test e prova di trasferimento (rubrica condivisa)
- Qualità delle motivazioni
- Accordo inter-valutatore

**Sostenibilità**

- Tempo di predisposizione e di lettura delle trascrizioni
- Rispetto delle 12 ore extracurricolari a docente (fase iniziale)

**Esperienza**

- Questionario Likert e domande aperte (usabilità, autonomia, utilità, carico)

**Fedeltà del dialogo maieutico** (su campione di trascrizioni, con griglia di codifica condivisa)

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
- Tenuta del comportamento maieutico su dialoghi multi-turno (sycophancy, deriva)
- Affidabilità e costo di manutenzione di filtro di non-fuga e golden set

---

## Consenso e privacy

- Base preferita: **consenso esplicito** dei genitori (o dello studente maggiorenne).  
- Opzione: limitazione ai maggiorenni.  
- Informativa, Registro trattamenti, DPIA se richiesta dal DPO.  
- Pilota 1 su Google Workspace subordinato a conferma del DPO.  
- Nessun dato personale reale nelle tracce.  
- Partecipazione volontaria; diritto di recesso senza penalizzazioni.

---

## Cronoprogramma indicativo

| Periodo | Attività |
|---------|----------|
| Dicembre – gennaio | Informativa e consensi; formazione dei 3 sperimentatori; affinamento Gem; conferma DPO su Gemini |
| Febbraio | Avvio Pilota 1 (classe quinta SIA, 5 studenti): pre-test + attività |
| Febbraio – marzo | Completamento 6–8 ore; post-test e autodichiarazione |
| Marzo – aprile | Prova di trasferimento (2 h); correzione in cieco; prime analisi |
| Aprile – maggio | Eventuale estensione; avvio Pilota 2 se criteri di go soddisfatti |
| Fine anno | Relazione intermedia; decisioni sulla prosecuzione |

---

## Criteri di successo e di interruzione

**Successo**

- Miglioramento misurabile tra pre-test e prova di trasferimento
- Riduzione del ricorso ai livelli di aiuto L3–L4
- Fuga della soluzione sotto le soglie definite
- Carico docente entro le stime
- Assenza di incidenti di privacy
- Feedback complessivamente positivo da studenti e docenti

**Interruzione o ridimensionamento**

- Problemi tecnici non risolvibili in tempi ragionevoli
- Carico incompatibile con l'orario di servizio
- Fuga sistematica della soluzione oltre le soglie
- Criticità segnalate dal DPO
- Feedback fortemente negativo da studenti o famiglie

---

## Rischi e mitigazioni

| Rischio | Mitigazione |
|---------|-------------|
| Delega cognitiva | Livelli L0–L4 + prova di trasferimento su carta |
| Fuga della soluzione | Istruzioni rigorose + autodichiarazione + campione |
| Contesto LLM troppo ampio / diluizione del prompt | Nucleo maieutico stabile + modulo della consegna corrente; selezione dei soli esempi pertinenti; passaggio esplicito e manuale nei Piloti 1–2; futura orchestrazione leggera del contesto, senza moltiplicare configurazioni per livello L0–L4 |
| Sycophancy / deriva del comportamento maieutico su dialoghi lunghi | Nucleo di policy invariabile; moduli di fase; filtro di non-fuga; golden set; eventuale reset o ricomposizione del contesto a cambio di fase; monitoraggio campionario delle trascrizioni; affinamento continuo del prompt |
| Prompt leakage / «sgancio» della soluzione | Filtro di sicurezza + golden set + soglie di fuga già definite; verifica a campione |
| Carico docente e resistenza al cambiamento | Avvio con 5 studenti; report compatti e pre-screening; stime orarie esplicite; formazione dei sperimentatori; misurazione del carico reale nel pilota |
| 6 GB VRAM | Modelli quantizzati; priorità al Pilota 1 |
| Privacy | DPO; consenso; opzione maggiorenni |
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

La letteratura sui tutor step-based stima effetti medi rilevanti ma non miracolosi (VanLehn: circa *d* ≈ 0,76 rispetto all’istruzione senza tutor; il tutoraggio umano individuale resta più alto, intorno a *d* ≈ 0,79). Non si assume che un tutor LLM socratico, in un pilota scolastico con N piccolo e senza gruppo di controllo, raggiunga automaticamente tali valori: servono misure locali.

Ipotesi di impatto, da trattare come tali:

- **Didattico:** riduzione della frustrazione sul salto testo → ER → relazionale; migliore ritenzione sulla prova di trasferimento senza dispositivi; possibile riduzione del ricorso a L3–L4 nel tempo. Parte del guadagno può derivare dalla *struttura del percorso* (consegne, rubrica, trasferimento), non solo dal LLM.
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
