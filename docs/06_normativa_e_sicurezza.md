# Quadro normativo, sicurezza e privacy {#sec-normativa-sicurezza}

Quanto segue costituisce una traccia operativa di conformità normativa e di sicurezza da validare con il Responsabile della Protezione dei Dati (DPO) dell’istituzione scolastica e con la Dirigente scolastica prima dell’avvio della sperimentazione; **non costituisce parere legale formale**.

---

## Trattamento dei dati personali (GDPR) {#sec-trattamento-dati}

La tabella seguente sintetizza le scelte di conformità al Regolamento Generale sulla Protezione dei Dati (GDPR – Regolamento UE 2016/679):

| Aspetto | Scelta e misura operativa |
| --- | --- |
| **Titolare del trattamento** | L’istituzione scolastica in cui si svolge la sperimentazione. |
| **Finalità** | Supporto didattico formativo curricolare; eventuale ricerca didattica solo su dati anonimizzati in modo irreversibile (con cinque partecipanti anche i dati aggregati possono essere re-identificabili: le aggregazioni vanno verificate caso per caso). |
| **Base giuridica** | Da definire e documentare con il DPO. Il consenso (art. 6.1.a GDPR; «esplicito» è la condizione dell'art. 9.2.a per le categorie particolari, qui non trattate) in una scuola pubblica rischia di non essere liberamente prestato per lo squilibrio di potere: va valutata l'alternativa del compito di interesse pubblico (art. 6.1.e) per l'attività curricolare, riservando il consenso alla componente di ricerca e agli usi extra-curricolari. Per i minori si applica l'art. 8 GDPR (in Italia soglia dei 14 anni per i servizi della società dell'informazione): informativa e assenso dello studente restano comunque previsti, distinti dal consenso degli esercenti la responsabilità genitoriale. |
| **Partecipazione dei minorenni** | Limitare il pilota ai maggiorenni ridurrebbe la complessità ma escluderebbe parte della classe, con un problema di equità didattica: non è l'opzione di partenza e va eventualmente motivata. |
| **Tutela dei minori** | Informativa trasparente e accessibile a studenti ed esercenti la responsabilità genitoriale. |
| **Dati trattati** | Elaborati didattici, testi di motivazione, trascrizioni dei dialoghi con il tutor, log tecnici; **divieto categorico di inserire dati personali reali** nelle tracce e nei dataset di prova. |
| **Minimizzazione e pseudonimizzazione** | Identificatori pseudonimi casuali (es. `s017`) negli artefatti di ricerca; nessun nome o dato anagrafico nei prompt. I dati pseudonimizzati **restano dati personali**: account istituzionali e consegne in Classroom rendono il dialogo attribuibile. La chiave di collegamento pseudonimo–studente è detenuta solo dal docente responsabile, conservata separatamente dalle trascrizioni e non condivisa con i partner di ricerca. |
| **Conservazione** | Log e dialoghi conservati fino a una data di cancellazione fissata prima dell'avvio (non oltre la fine dell'anno scolastico), con responsabile della cancellazione e verbale; in alternativa anonimizzazione irreversibile verificata. Le pubblicazioni usano solo dati anonimizzati. |
| **Ruoli e accessi** | Studente: accesso esclusivo ai propri dati. Docente sperimentatore: accesso ai dati e ai report della propria classe. Correttore: accesso agli elaborati pseudonimizzati (con cinque studenti il «cieco» è parziale e va dichiarato come limite). Amministratore di sistema: accesso per sole finalità di manutenzione tecnica. |
| **Destinatari terzi (Pilota 1)** | Google Workspace for Education / Gemini, già in uso nell'Istituto. Prima dell'avvio vanno verificati e documentati: nomina a responsabile del trattamento (art. 28 GDPR), sub-responsabili, eventuali trasferimenti extra-SEE e condizioni Google su conservazione e non uso dei dati Gemini per l'addestramento. Partner Health School: accesso solo a dati anonimizzati, salvo diversa qualificazione documentata (responsabile esterno o contitolarità). |
| **Destinatari terzi (Piloti successivi)** | Nessun destinatario esterno: modelli di inferenza e controlli operano in rete locale (*on-premise*). |
| **Diritti degli interessati** | Accesso, rettifica, cancellazione, limitazione e revoca del consenso tramite la segreteria dell'Istituto, con tempi di risposta dichiarati nell'informativa; la revoca non comporta penalizzazioni e i dati già raccolti sono trattati secondo quanto dichiarato nell'informativa. |

### Adempimenti documentali

Prima dell’inizio delle attività devono essere predisposti:

1. Informativa sul trattamento dei dati per studenti e famiglie;
2. Modulo di consenso, se la base giuridica scelta lo richiede (esercenti la responsabilità genitoriale e assenso dello studente; studente maggiorenne per sé);
3. Aggiornamento del Registro dei Trattamenti dell’Istituto;
4. Valutazione d'impatto sulla protezione dei dati (DPIA, art. 35 GDPR): con minori, tecnologia innovativa e valutazione formativa sistematica è con ogni probabilità necessaria; si effettua salvo motivata valutazione contraria del DPO, documentata;
5. Linee guida per gli studenti sull’uso esclusivo di dati sintetici o di fantasia.

---

## Misure di sicurezza tecniche e organizzative {#sec-misure-sicurezza}

### Pilota 1 (Google Classroom + Gemini)
- Utilizzo esclusivo degli account istituzionali Google Workspace for Education.
- Condivisione delle Gem solo all’interno dell’organizzazione scolastica.
- Gli studenti scaricano le trascrizioni e le consegnano come allegati al compito in Classroom.
- Nessun dato personale reale viene inserito nelle tracce o nei prompt.

### Piloti successivi (Ollama e stack locale)
- **Isolamento di rete:** i server di inferenza e i container di esecuzione risiedono nella sottorete dell’Istituto priva di connessioni in uscita verso Internet non controllate.
- **Isolamento dell’esecutore SQL** (quando presente): esecuzione in ambiente isolato, database in memoria, restrizioni su filesystem e rete.
- **Prompt injection:** per un LLM non esiste separazione garantita tra dato e istruzione: il testo dello studente è un possibile vettore di injection e le mitigazioni (istruzioni di sistema, assenza di tool d'azione e di privilegi di esecuzione) sono probabilistiche, non assolute. Gli episodi vanno registrati come incidenti.
- **Tracciabilità:** conservazione dei log tecnici con canali separati per monitoraggio operativo.
- **Licenze dei modelli open-weight:** verifica documentata di licenza, condizioni d'uso e provenienza dei pesi prima dell'adozione.

---

## Valutazione e quadro regolatorio sull’Intelligenza Artificiale (AI Act) {#sec-ai-act}

Socratic-DB è configurato come **supporto formativo non sommativo**:

- non assegna voti né punteggi;
- non effettua profilazione degli studenti;
- non determina accesso a percorsi educativi;
- la checklist di padronanza e i livelli di aiuto adattivi sono **valutazione formativa** a supporto di studente e docente, e vanno dichiarati come tali.

La valutazione sommativa dell'apprendimento resta **esclusiva prerogativa del docente**, anche attraverso la prova di trasferimento svolta su carta senza dispositivi elettronici.

**Classificazione AI Act da verificare, non acquisita.** L'Allegato III, punto 3, del Regolamento (UE) 2024/1689 (AI Act) include tra i sistemi ad alto rischio anche quelli destinati a valutare i risultati di apprendimento, inclusi quelli usati per orientare il processo di apprendimento. Sostenere che il sistema ne sia fuori perché non assegna voti è una tesi da argomentare e documentare con il DPO prima dell'avvio, non un dato: finché la classificazione non è chiusa, il sistema si progetta come se potesse ricadervi (supervisione umana effettiva, registrazione delle interazioni, informazione agli studenti). Vanno inoltre mappati, con le relative tempistiche di applicazione: obblighi di trasparenza verso gli studenti (art. 50), alfabetizzazione in materia di IA del personale (art. 4), ruolo dell'Istituto come *deployer*, obblighi del fornitore del modello GPAI e raccordo con la normativa italiana sull'IA.

In ogni caso:

- informare chiaramente studenti e famiglie della natura e dei limiti del sistema;
- garantire la supervisione umana;
- consentire il recesso e un percorso didattico alternativo equivalente.

---

## Governance e responsabilità

- **DPO di Istituto**: già nominato; coinvolto preventivamente per base giuridica, informativa, consenso, DPIA e classificazione AI Act.
- **Dirigente Scolastica**: autorizzazione formale all’avvio della sperimentazione.
- **Docenti sperimentatori e correttore**: responsabilità didattica e di corretta gestione dei dati pseudonimizzati; numero, ruoli e ore sono definiti nel protocollo di sperimentazione (@sec-protocollo-sperimentazione) e vanno riconciliati con l'organico reale prima dell'avvio.
- **Volontarietà**: ogni studente può partecipare o ritirarsi in qualsiasi momento senza penalizzazioni, con attività alternativa equivalente; la prova di trasferimento è la stessa per tutti e il voto non dipende dalla partecipazione al pilota.

Ogni modifica sostanziale al trattamento dei dati o all’architettura dovrà essere sottoposta nuovamente al DPO e alla Dirigente.
