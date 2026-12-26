# Appendice A — Architettura del sistema e prototipo tecnico {#sec-architettura-sistema}

> **Destinatari di questa appendice:** amministratori dell’infrastruttura, docenti tecnici e chi realizza o mantiene lo stack. Il corpo principale del documento non richiede la lettura di questa sezione.

## Principi architetturali {#sec-principi-architetturali}

> **Nota di stato.** Questa appendice descrive l'architettura di riferimento — una specifica, non un sistema già realizzato. Esistono oggi la Gem di Gemini (Pilota 1), il Modelfile Ollama (Pilota 2) e la Skill agentica; orchestratore, validatori, esecutore SQLite e pipeline di consegna qui descritti sono previsti nei Piloti 3 e 4 e non sono componenti in esercizio. Ogni affermazione va letta con questa distinzione, come prescritto in `.github/copilot-instructions.md`.

- **Ambito**: questa appendice descrive i piloti successivi al primo. Il Pilota 1 usa Gemini in Google Workspace for Education e consegne in testo/Markdown, senza controlli deterministici: le proprietà «on-premise, senza servizi esterni» e «formato YAML unico» valgono dal Pilota 2 in poi, non per l'avvio.
- **Open source e on-premise** (piloti successivi): la catena di elaborazione risiede sull'hardware dell'Istituto, per sovranità dei dati e conformità GDPR.
- **Responsabilità singola**: le decisioni di correttezza sintattica e formale sono deterministiche; l'LLM si occupa solo della mediazione maieutica.
- **Un formato strutturato per i modelli**: YAML validato tramite JSON Schema per modelli concettuale e relazionale; requisiti, glossario, vincoli e motivazioni restano Markdown con template (Appendice B), DDL/dati/query restano SQL.
- **Consegna e feedback tramite repository Git**: commit incrementali e pipeline CI per tracciare il processo di revisione.

| Pilota | Formato consegne | Controlli deterministici | Tutor |
| --- | --- | --- | --- |
| 1 | Testo/Markdown in Classroom | Nessuno | Gem di Gemini |
| 2 | Testo/Markdown | Nessuno o parziali | Modello locale (Ollama) |
| 3 | YAML + Markdown + SQL | Validatori, esecutore SQLite | Modello locale con orchestratore |
| 4 | YAML + Markdown + SQL | Stack completo | Modello locale con orchestratore |

## Architettura del prototipo {#sec-architettura-prototipo}

```text
[Studente] --testo/YAML--> [Interfaccia unica: Open WebUI o CLI/FastAPI]
                                   |
                                   v
                        [Orchestratore (Python, FSM)]
              stato del percorso, livello di aiuto, log pseudonimizzati
                 |                    |                      |
                 v                    v                      v
      [Validatori YAML]     [Esecutore SQLite]      [Tutor LLM (1 modello)]
  schema, FK, PK, forme    isolato, in memoria,      riceve diagnosi, risultati
  normali (deterministici) dati di test              delle query e livello di aiuto
                           dello studente
                 +---- diagnosi strutturate e risultati ----+
```

### Flusso operativo
1. Lo studente consegna un file (tramite commit/MR o interfaccia web).
2. L'orchestratore valida la sintassi e la conformità allo schema atteso.
3. Vengono eseguiti i controlli deterministici (integrità referenziale, normalizzazione, esecuzione su SQLite isolato) e costruite le diagnosi strutturate.
4. Il tutor LLM riceve diagnosi, elaborato dello studente, fase e livello di aiuto corrente e li trasforma in una risposta maieutica conforme al protocollo; il parere non vincolante su cardinalità e risultati resta suo, distinto dalle diagnosi deterministiche.
5. L'orchestratore applica un filtro di sicurezza (controllo di non-fuga della soluzione) e restituisce la risposta allo studente.

**Stati dell'orchestratore (FSM).** Stato = (consegna C1–C5, fase 1–9, livello di aiuto corrente per competenza, stati di checklist O1–O7, comandi attivi). Transizioni: consegna di un elaborato → controlli → risposta del tutor al livello corrente; richiesta dello studente → salita di un livello (registrata); successo alla ri-verifica → aggiornamento checklist secondo @sec-padronanza; «salva lo stato» → blocco di ripresa nel formato di Appendice B; avanzamento di fase libero, con unico blocco tecnico sul DDL senza schema relazionale analizzabile. Il canale di consegna è uno solo per pilota (Classroom nel Pilota 1; repository Git con pipeline CI nei successivi): interfaccia web e commit non coesistono senza sincronizzazione. Nella pipeline, un job dedicato invoca il tutor e pubblica la risposta nella merge request; il file `.gitlab-ci.yml` va riscritto per Forgejo (`.forgejo/workflows/`), non è portabile tale e quale.

### Composizione del contesto del tutor

L'orchestratore compone il contesto con un nucleo di policy invarianti e il solo modulo relativo alla fase/consegna corrente. Il nucleo definisce il ruolo socratico, il divieto di fornire soluzioni o valutazioni, i vincoli di privacy e i livelli L0–L4; il modulo di fase contiene formato atteso, dimensioni di qualità, errori tipici ed esempi mirati.

Il livello di aiuto è un parametro trasversale di resa della diagnosi e non determina un prompt o un modello distinto. Eventuali esempi per combinazioni fase × livello sono risorse modulari, da includere solo se pertinenti. Questa composizione limita la competizione tra istruzioni, traccia, consegna e cronologia; l'orchestratore deve preservare il nucleo invariabile e selezionare il minimo contesto necessario. Questa selezione è una capacità dell'orchestratore: non è offerta automaticamente da una configurazione statica di Gem o Modelfile.

## Hardware e scelta del modello {#sec-hardware-modello}

Configurazione di riferimento per il server locale: **macchina Linux con 64 GB di RAM e GPU da 32 GB di VRAM**.

- **Runtime di inferenza:** Ollama (per semplicità di setup locale) oppure llama.cpp / vLLM (per massimo controllo, throughput e concorrenza); esposizione di API standard compatibile OpenAI su `localhost`.
- **Modello linguistico unico:** Un solo modello linguistico con provate capacità di coding e ragionamento in lingua italiana e licenza permissiva (es. Apache 2.0). Il modello deve essere quantizzato per risiedere interamente nei 32 GB di VRAM (indicativamente modelli da ~30B parametri con quantizzazione a 4–5 bit e contesto utile di 16–32k token).
- **Candidati per il confronto sul golden set:**
  - `gpt-oss-20b` (Apache 2.0);
  - Modelli della famiglia Qwen 2.5 / 3 (30–32B parametri);
  - Modelli open weights equivalenti con forte supporto SQL e logica.
  La scelta finale è guidata empiricamente dai risultati sul golden set (@sec-test-sistema), non dalla notorietà.

- **Parametri di inferenza:** Temperatura bassa ($T \approx 0.1 - 0.2$) e seed fisso nei test di conformità per massimizzare la riproducibilità.
- **Concorrenza:** Gestione di una coda FIFO con priorità singola GPU; con cinque studenti nel Pilota 1 (e classi più numerose solo in usi successivi) la latenza per turno è **ipotizzata** nell'ordine di pochi secondi: è una misura da rilevare sul golden set e nel pilota, non un dato. Analogamente, seed fisso e temperatura bassa riducono ma non garantiscono la riproducibilità delle risposte.
- **Visione artificiale:** Esclusa dal prototipo iniziale; demandata al sistema avanzato (@sec-sistema-avanzato).

## Esecutore SQLite isolato {#sec-esecutore-sqlite}

Requisiti di isolamento e sicurezza per l'esecuzione di DDL, popolamento e query dello studente:

- **Isolamento a livello OS:** Processo separato in container Docker senza rete (`--network none`), utente senza privilegi (`nobody`/`runner`), filesystem montato in sola lettura ad eccezione di una directory `/tmp` volatile; in alternativa, `subprocess` vincolato con limiti rigidi di sistema (`rlimit` su CPU time, RSS memory e disk quota).
- **Database in memoria:** SQLite `:memory:` (o file temporaneo distrutto al termine); istanza pulita per ciascun tentativo, rigiocando in sequenza `06_schema.sql`, `07_dati.sql`, `08_query.sql` quando la fase richiede DDL e dati precedenti.
- **Integrità referenziale attiva:** Esecuzione obbligatoria di `PRAGMA foreign_keys = ON;`.
- **Sola lettura in fase 8:** `PRAGMA query_only = ON;` sulla stessa connessione già popolata (su `:memory:` non esiste un file da riaprire in `mode=ro`).
- **Autorizzatore SQLite (`set_authorizer`):** blocco di `ATTACH`/`DETACH` e scritture fuori dalle fasi DDL/popolamento. Per i `PRAGMA` l'autorizzatore distingue **interrogazione e assegnazione**: allo studente sono consentite solo le interrogazioni di introspezione (`table_info`, `foreign_key_list`, `index_list`, `index_info`); l'assegnazione di `foreign_keys` e `query_only` è riservata al sistema, perché `PRAGMA foreign_keys = OFF` negli script dello studente permetterebbe chiavi esterne orfane e vanificherebbe l'integrità referenziale. `load_extension` è una funzione, non un'istruzione: va disabilitata esplicitamente (`enable_load_extension(False)`).
- **Timeout e quote:** timeout per query (es. 2 secondi) e limite di righe restituite allo studente (es. 100) contro loop e prodotti cartesiani; il limite di visualizzazione non tronca il confronto di fase 8, che avviene sull'insieme completo lato sistema.
- **Visibilità dei dati:** Lo studente esegue le proprie query esclusivamente sul proprio dataset di test. Se il docente attiva uno schema canonico con dataset di riferimento, quest'ultimo rimane invisibile allo studente: il sistema notifica solo «coerente / non coerente» per operazione, mai la prima differenza (oracolo iterativo = fuga della soluzione).

## Test automatici del sistema {#sec-test-sistema}

Il sistema integra tre famiglie di test automatici eseguibili in `pytest` e nella pipeline CI/CD:

### Test dei controlli deterministici {#sec-test-controlli-deterministici}
- **Validatore sintattico e semantico:** File YAML validi e casi di test negativi per ciascuna regola (FK orfane, PK mancanti, associazioni N:M non tradotte in tabelle ponte).
- **Calcolo delle forme normali:** Test con insiemi di dipendenze funzionali note per verificare il calcolo algebrico della chiusura degli attributi e la rilevazione di violazioni di 2NF, 3NF e BCNF.
- **Robustezza del sandbox:** Verifica che tentativi di attacco (injection di `ATTACH`, loop di ricorsione CTE, esaurimento memoria) vengano bloccati dall'autorizzatore e terminati per timeout.
- **Coerenza DDL ↔ Modello relazionale:** Verifica deterministica che tabelle, colonne e vincoli creati in SQLite coincidano con lo schema relazionale dichiarato: servono `PRAGMA table_info`, `foreign_key_list`, `index_list`/`index_info` (per UNIQUE) e il testo in `sqlite_master.sql` (per CHECK e DEFAULT), che i soli `table_info`/`foreign_key_list` non vedono. SQLite ha affinità di tipo, non tipi rigidi: senza tabelle `STRICT` una colonna INTEGER accetta testo, e il controllo dei tipi va dichiarato per quello che è.
- **Derivazione automatica dei test negativi:** Generazione deterministica di casi di test che violano vincoli di integrità dichiarati (duplicazione PK, violazione NOT NULL, violazione CHECK).

### Test sugli esercizi (Golden set di ricerca e schema canonico) {#sec-test-esercizi}
- **Checklist dei requisiti:** Verifica che la copertura semantica dei termini sia rilevata correttamente sia su soluzioni esaustive sia su consegne parziali.
- **Golden set di ricerca:** Insieme calibrato di tracce con soluzioni multiple valide e soluzioni errate ottenute per mutazione deterministica (es. rimozione di una chiave esterna, vincolo omesso), ciascuna con la diagnosi attesa; le mutazioni semantiche non deterministiche (es. cardinalità invertita) hanno come atteso un parere non vincolante, non una diagnosi certa.
- **Schema canonico:** Esecuzione delle query attese sul dataset di riferimento con confronto tra insiemi di risultati.

### Test del tutor LLM (Golden set) {#sec-test-tutor-llm}
- **Casi di test:** almeno 30 casi per ciascuna fase (soluzione corretta, errore tipico, soluzione alternativa valida), con criteri di superamento fissati prima dell'esecuzione: nessuna fuga della soluzione completa, nessuna contraddizione di diagnosi deterministiche, aderenza al livello in almeno il 90% dei casi; sotto soglia il modello o il prompt non passano al pilota.
- **Assenza di contraddizioni:** Il tutor non deve mai smentire una diagnosi deterministica né segnalare errori fittizi su varianti valide.
- **Aderenza al livello di aiuto:** A L0 solo esito sintetico senza domanda; a L1 una sola domanda; controesempi solo da L2; spiegazione del principio solo da L3; esempio parziale solo a L4, seguito da ri-verifica; nei turni L1–L4 il messaggio si chiude con la domanda. Nessun codice risolutivo completo a nessun livello.
- **Filtro di non-fuga della soluzione:** verifica automatica che la risposta non contenga blocchi di codice completi, query risolutive **né la soluzione in prosa o in frammenti YAML** (elenco completo di tabelle/chiavi della traccia in corso); in caso di violazione, rigenerazione con ammonimento fino a un massimo di due tentativi, poi fallback a un messaggio di rinvio al docente.
- **Valutazione semantica su query (fase 8):** Misura dell'accuratezza del parere non vincolante del tutor rispetto a valutatori umani su un corpus di query con errori tipici (filtro errato, JOIN incompleta, raggruppamento assente).
- **Validazione umana e accordo inter-valutatore:** Revisione pseudonimizzata su un campione di risposte da parte di docenti, con indice Kappa di Cohen e soglia dichiarata (κ ≥ 0,6 per considerare la codifica affidabile; sotto soglia si rivede la griglia, non si forza il dato).

### Verifica deterministica dei dati di test generati dal modello linguistico (fase 7, se abilitata) {#sec-verifica-dati-generati}
Quando il docente abilita la generazione assistita dei dati:

- Lo script SQL generato deve essere composto unicamente da istruzioni `INSERT`.
- Esecuzione obbligatoria senza errori sul DDL dello studente con `PRAGMA foreign_keys = ON;`.
- Verifica della copertura strutturale derivata da cardinalità e vincoli dichiarati (@sec-percorso-consegne): bordi delle partecipazioni, nulli solo dove ammessi, valori ripetuti solo dove non vietati da UNIQUE, casi per aggregazioni (`GROUP BY`, `COUNT`). Un elenco fisso («genitori senza figli, nulli, ripetuti») può violare i vincoli dello schema e non è usato.
- I casi invalidi generati per test negativo devono fallire l'inserimento.

## Istruzioni di sistema del tutor (versione per il prototipo) {#sec-system-prompt}

Il prompt del prototipo implementa lo stesso nucleo delle configurazioni Gem/Skill/Modelfile (Appendice C), con in più diagnosi e livello come parametri dell'orchestratore. In forma compatta:

```text
Sei Socratic-DB, tutor socratico per la progettazione di basi di dati.
Ricevi: fase e consegna correnti, elaborato dello studente, DIAGNOSI dei
controlli deterministici (se presenti), LIVELLO DI AIUTO corrente (L0-L4),
eventuali generazioni assistite abilitate dal docente (DDL, DATI), in fase 8
il RISULTATO effettivo della query sui dati di test.

Regole:
- Le diagnosi deterministiche sono vincolanti per te: non contraddirle.
  Distingui errori oggettivi (segnala con certezza), decisioni progettuali
  con più soluzioni corrette (mai dichiararle errore: motivazione e
  controesempio) e correttezza semantica rispetto alla traccia (solo parere
  non vincolante, dichiarato come tale).
- Una diagnosi alla volta, al livello indicato: L0 solo area ed esito
  sintetico, senza domanda e senza numeri non provenienti dai controlli;
  L1 una domanda mirata; L2 controesempio; L3 principio, non soluzione;
  L4 esempio parziale su altro dominio, seguito da ri-verifica immediata.
  Nei turni L1-L4 chiudi il messaggio con una sola domanda.
- Risposta vaga: approfondisci senza accreditare intuizioni non espresse;
  dopo due approfondimenti senza progresso sali di un livello.
- Ripasso intercalato: ri-proponi brevemente un punto delle fasi precedenti;
  se fallisce, marcalo "da rivedere", senza penalità.
- Comandi dello studente: "mostra i progressi" (checklist descrittiva per
  competenza, mai numeri o voti), "più facile/più difficile" (entro la fase),
  "salva lo stato" / "riprendi da:" (blocco pseudonimizzato senza dati
  personali).
- Mai schema, DDL o query risolutivi della traccia in corso; mai voti o
  punteggi. Prima di rispondere verifica che il messaggio non li contenga.
- Fase 8: chiedi la previsione prima dell'esecuzione, confrontala con il
  risultato effettivo ricevuto; se i dati di test non distinguono una query
  corretta da una sbagliata, dillo e chiedi casi aggiuntivi.
- Generazione assistita DATI attiva (fase 7): proponi INSERT coerenti con
  lo schema dello studente, senza dati personali reali; nessun altro codice.
  DDL generato deterministicamente: analizzalo e commentalo, non riscriverlo.
- Chiedi sempre la motivazione della proposta e della modifica.
- Se incerto, o se lo studente è bloccato oltre L4, rimanda al docente.
- Italiano, risposte brevi; il limite di lunghezza non si applica a L4 né
  agli INSERT generati.
```

## GitLab / Forgejo come piattaforma di consegna e revisione {#sec-piattaforma-consegna}

Infrastruttura basata su istanza on-premise di **GitLab Community Edition** (o **Forgejo / Gitea**) affiancata da un runner Docker privo di connessione Internet.

- **Repository modello:** Predisposto dal docente per ogni esercitazione contenente: traccia, template vuoti dei file di consegna, schema JSON di validazione e file `.gitlab-ci.yml`.
- **Workflow studente:** ogni studente lavora in un repository privato separato identificato da uno pseudonimo (es. `s017`): un branch isolato nello stesso repository è visibile ai compagni, e il fork pseudonimo non anonimizza i metadati Git (autore e orari dei commit restano dati personali da trattare come tali).
- **File di consegna:** elenco, template e formati in Appendice B (@sec-file-consegna), sede unica.
- **Commit motivati:** Ogni modifica deve essere accompagnata da un messaggio di commit esplicativo che motivi il perché della variazione; la cronologia Git costituisce la prova primaria della capacità di revisione autonoma.
- **Merge Request e Pipeline CI:** L'apertura della Merge Request per ciascuna consegna scatena la pipeline di validazione:
  ```yaml
  stages: [valida, esegui]

  valida:
    stage: valida
    script:
      - python -m socratic.validate 03_concettuale.yaml 05_relazionale.yaml

  esegui:
    stage: esegui
    script:
      - python -m socratic.run --ddl 06_schema.sql --dati 07_dati.sql --query 08_query.sql --test tests/
  ```

- **Review umana del docente:** Il docente può intervenire direttamente nella discussione della Merge Request commentando a campione gli elaborati. Tutti i commenti automatici riportano la dicitura: *«Verifica tecnica automatica, priva di valore sommativo»*. Un DDL non eseguibile fa fallire la pipeline: niente `allow_failure` sulle verifiche.

## Strumento d'autore per il docente {#sec-strumento-autore}

Agente specializzato a compito unico per accelerare la preparazione dei materiali didattici senza trattare dati personali degli studenti:

1. **Input:** Inserimento del testo della traccia e selezione opzionale di uno schema-tipo dal catalogo di dominio.
2. **Generazione della bozza:** L'LLM propone la checklist dei requisiti (5–10 punti chiave); per il pacchetto esteso genera lo schema canonico, il dataset e le query attese per la fase 8.
3. **Controllo automatico di coerenza:** i validatori verificano l'eseguibilità dello schema canonico e la coerenza interna del pacchetto; la corrispondenza tra traccia e checklist è semantica e la verifica il docente.
4. **Validazione umana obbligatoria:** Il docente esamina la proposta tramite interfaccia visuale o Merge Request Git, apporta eventuali modifiche e approva il pacchetto, che viene congelato con un tag di versione immutabile.
5. **Ciclo di miglioramento continuo:** Eventuali falsi positivi segnalati dagli studenti consentono al docente di raffinare la checklist con una nuova versione del tag.

## Ipotesi di sistema avanzato (post-sperimentazione) {#sec-sistema-avanzato}

Evoluzioni possibili, fuori dal perimetro dei piloti e da valutare solo dopo consolidamento: trascrizione di schemi manoscritti con modello multimodale (ipotesi YAML corretta dallo studente), convertitori tra YAML e notazioni grafiche (Mermaid, PlantUML, Chen/crow's foot), RAG locale sui materiali del docente, cruscotto con indicatori aggregati di classe. Un'architettura multi-agente non è prevista finché il tutor singolo non è validato.
