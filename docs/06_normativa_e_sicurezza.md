# Quadro normativo, sicurezza e privacy {#sec-normativa-sicurezza}

Quanto segue costituisce una traccia operativa di conformità normativa e di sicurezza da validare con il Responsabile della Protezione dei Dati (DPO) dell’istituzione scolastica e con la Dirigente scolastica prima dell’avvio della sperimentazione; **non costituisce parere legale formale**.

Il quadro nazionale è stato completato dal **decreto ministeriale 6 novembre 2026, n. 215** [@dm2152026], pubblicato sul sito del Ministero dell'Istruzione e del Merito il 1° dicembre 2026 e in vigore dal 2 dicembre 2026, attuativo dell'art. 10, comma 3, del DM 9 agosto 2025, n. 166 [@dm1662025] (Linee guida per l'introduzione dell'IA nelle istituzioni scolastiche), con parere favorevole del Garante per la protezione dei dati personali n. 787 del 22 ottobre 2026. Il decreto fornisce «prime indicazioni operative» sull'impiego di soluzioni digitali innovative basate su IA, nell'ambito di una prima introduzione, e il suo Allegato tecnico — parte integrante del provvedimento — detta misure tecniche e organizzative per la pseudonimizzazione delle utenze e l'uso consapevole dei sistemi di IA. La sezione @sec-dm215 ne recepisce le prescrizioni e ne verifica la fattibilità per Socratic-DB.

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
| **Minimizzazione e pseudonimizzazione** | Utenze pseudonimizzate create dalla scuola per l'accesso al sistema di IA (art. 6, commi 10–12, DM 215/2026): token casuali non parlanti generati con CSPRNG (almeno 128 bit), diversi per anno scolastico e, ove possibile, per iniziativa; nessun nome, e-mail nominativa, matricola, data di nascita o classe specifica nell'utenza né nei prompt. I dati pseudonimizzati **restano dati personali**. La tabella di transcodifica pseudonimo–studente sta nel **Dominio A** (registro elettronico o repository protetto della scuola), consultabile solo da Dirigente e docenti interessati con autorizzazione nominativa e log delle consultazioni; il sistema di IA (**Dominio B**) non ne dispone né ha API o funzioni di ricongiungimento. Non condivisa con i partner di ricerca. |
| **Conservazione** | Cancellazione irreversibile a fine anno scolastico dei dati di transcodifica (art. 6, comma 15, DM 215/2026) e, secondo le politiche documentate del fornitore, di prompt, output e log; verbale di cancellazione con attestazione. Eventuale conservazione oltre il termine solo per obblighi di legge o finalità istituzionali motivate e documentate. Le pubblicazioni usano solo dati anonimizzati. |
| **Ruoli e accessi** | Studente: accesso esclusivo ai propri dati. Docente sperimentatore: accesso ai dati e ai report della propria classe. Correttore: accesso agli elaborati pseudonimizzati (con cinque studenti il «cieco» è parziale e va dichiarato come limite). Amministratore di sistema: accesso per sole finalità di manutenzione tecnica. |
| **Destinatari terzi (Pilota 1)** | Google Workspace for Education / Gemini, già in uso nell'Istituto. Prima dell'avvio vanno acquisite e documentate le evidenze richieste dall'Allegato tecnico per il partner tecnologico IA: dichiarazione di conformità, esclusione dell'addestramento su prompt e output, localizzazione delle infrastrutture UE/SEE (art. 6, comma 13: nessun trasferimento fuori dal SEE se non ai sensi degli artt. 45 ss. GDPR), nomina a responsabile del trattamento (art. 28 GDPR), sub-responsabili, politiche di conservazione e cancellazione. Partner Health School: accesso solo a dati anonimizzati, salvo diversa qualificazione documentata (responsabile esterno o contitolarità). |
| **Destinatari terzi (Piloti successivi)** | Nessun destinatario esterno: modelli di inferenza e controlli operano in rete locale (*on-premise*). |
| **Diritti degli interessati** | Accesso, rettifica, cancellazione, limitazione e revoca del consenso tramite la segreteria dell'Istituto, con tempi di risposta dichiarati nell'informativa; la revoca non comporta penalizzazioni e i dati già raccolti sono trattati secondo quanto dichiarato nell'informativa. |

### Adempimenti documentali

Prima dell’inizio delle attività devono essere predisposti:

1. Informativa sul trattamento dei dati per studenti e famiglie;
2. Modulo di consenso, se la base giuridica scelta lo richiede (esercenti la responsabilità genitoriale e assenso dello studente; studente maggiorenne per sé);
3. Aggiornamento del Registro dei Trattamenti dell’Istituto;
4. Valutazione d'impatto sulla protezione dei dati (DPIA, art. 35 GDPR): con minori, tecnologia innovativa e valutazione formativa sistematica è con ogni probabilità necessaria; si effettua salvo motivata valutazione contraria del DPO, documentata;
5. Linee guida per gli studenti sull’uso esclusivo di dati sintetici o di fantasia;
6. Fascicolo documentale del Dirigente (Allegato tecnico, §6): verbale di autorizzazione dell'iniziativa, valutazione di maturità del *deployer*, formazione e informativa agli utenti, DPIA, elenco dei docenti autorizzati, dichiarazioni di conformità dei partner tecnologici (scuola e IA), log e report di audit, verbale di cancellazione;
7. Registrazione dell'iniziativa nel Servizio Digitale sull'IA della Piattaforma Unica (art. 7, comma 2, DM 215/2026);
8. Canale dedicato per chiarimenti e segnalazioni di malfunzionamenti e bias, e forme di confronto con rappresentanze di studenti e famiglie (art. 6, comma 4).

---

## Misure di sicurezza tecniche e organizzative {#sec-misure-sicurezza}

### Pilota 1 (Gemini con utenze pseudonimizzate)
- **Accesso al sistema di IA solo con utenze pseudonimizzate** create dalla scuola (art. 6, commi 10–12, DM 215/2026): l'account istituzionale nominativo dello studente non accede a Gemini, perché renderebbe il dialogo attribuibile dal fornitore. La tabella di transcodifica sta nel Dominio A; il fornitore (Dominio B) riceve solo l'ID pseudonimo e attributi tecnici minimi.
- Condivisione delle Gem solo all’interno dell’organizzazione scolastica, verso le sole utenze pseudonimizzate del pilota.
- Le trascrizioni sono consegnate con il solo ID pseudonimo, fuori da canali nominativi (la consegna in Classroom con account nominativo ricongiungerebbe identità e dialogo): il canale di raccolta pseudonimizzato va definito prima dell'avvio.
- Prompt non identificativi (Allegato tecnico, §8): divieto di nomi, iniziali, dati su salute, BES/DSA, PEI/PDP, rendimento individuale, episodi o combinazioni (classe, plesso, data) che rendano riconoscibile una persona; sensibilizzazione degli studenti prima e durante le attività; il docente interrompe l'uso se vengono inseriti dati personali.
- Informazione agli studenti, alla prima interazione, che stanno interagendo con un sistema di IA, con capacità e limiti (art. 50 AI Act; art. 6, comma 3, DM 215/2026): il requisito di non-persona del protocollo (@sec-ia-benessere) ne è l'attuazione dialogica.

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

## DM 215/2026: recepimento e verifica di fattibilità {#sec-dm215}

Il DM 215/2026 non obbliga le scuole a usare l'IA: le istituzioni, nella loro autonomia didattica e organizzativa, «possono ricorrere» a soluzioni basate su IA (art. 4, comma 1), sotto sorveglianza umana (art. 3, comma 1). Tra gli impieghi esemplificativi l'art. 4, comma 2, elenca espressamente il **supporto nel tutoraggio e nella facilitazione dell'apprendimento cooperativo mediante chatbot che pongono domande e propongono argomentazioni** (lett. d) e la promozione dell'autonomia tramite chatbot educativi e piattaforme di tutoraggio personalizzato (lett. f): il caso d'uso di Socratic-DB è quindi tra quelli contemplati, a condizione di rispettare le prescrizioni operative. Il decreto si coordina con AI Act, legge 23 settembre 2025, n. 132 [@legge1322025], Codice dell'Amministrazione Digitale, GDPR e Codice privacy (art. 3, comma 2).

Le prescrizioni rilevanti e lo stato di Socratic-DB rispetto a ciascuna:

| Prescrizione (DM 215/2026 e Allegato tecnico) | Stato e azione richiesta |
| --- | --- |
| Pratiche vietate: astensione dai sistemi dell'art. 5 AI Act, in particolare inferenza delle emozioni (art. 5, commi 1–2) | **Conforme per disegno**: il tutor non inferisce emozioni, personalità o fragilità; il divieto è anche regola dei prompt (Allegato, §8.1). Nessuna azione. |
| Alto rischio: particolare attenzione ai sistemi dell'Allegato III AI Act, inclusa la valutazione dei risultati di apprendimento anche per orientare il processo; se alto rischio, obblighi del Capo III (art. 5, commi 3–5). L'Allegato (§5) classifica a basso rischio il feedback immediato che non determina la valutazione finale, ad alto rischio valutazione e feedback su compiti che contribuiscono alla valutazione finale | **Da chiudere con il DPO**: la checklist formativa orienta il percorso e il feedback riguarda elaborati che possono concorrere alla valutazione del docente. Finché la classificazione non è documentata, il sistema si progetta come se potesse ricadervi (supervisione umana, registrazione, informazione). |
| Sorveglianza umana e centralità della persona (artt. 3 e 6) | **Conforme per disegno**: valutazione sommativa al docente, prova di trasferimento su carta, tutor senza voti. |
| Alfabetizzazione IA del personale (art. 6, comma 2; art. 4 AI Act; art. 14, comma 3, L. 132/2025) | **Azione**: formazione documentata degli sperimentatori prima dell'avvio, nel fascicolo del Dirigente. |
| Trasparenza: informare gli utenti alla prima interazione, documentazione aggiornata, tracciabilità, monitoraggio periodico di conformità e bias (art. 6, comma 3) | **Parzialmente conforme**: informazione e non-persona previste; da predisporre documentazione d'uso per studenti e famiglie, registrazione delle interazioni e piano di monitoraggio. |
| Confronto con studenti e famiglie; canale per chiarimenti e segnalazioni (art. 6, commi 4–5) | **Azione**: attivare canale dedicato e momenti di confronto; reportistica anonima e aggregata alla comunità scolastica. |
| Utenze pseudonimizzate degli studenti, tabella di transcodifica nel Dominio A, accesso solo a Dirigente e docenti interessati, nessuna reidentificazione da parte di personale ATA o fornitori (art. 6, commi 10–12 e 14; Allegato, §§2, 4, 10–11) | **Non conforme nella configurazione originaria del Pilota 1** (account istituzionali nominativi e consegne in Classroom): richiede utenze pseudonimizzate dedicate, token CSPRNG, tabella nel registro o in repository protetto con ACL nominative, MFA e log delle consultazioni, dichiarazione del partner tecnologico della scuola. È la principale condizione di fattibilità del Pilota 1. |
| Nessun trasferimento fuori dal SEE, salvo artt. 45 ss. GDPR (art. 6, comma 13); infrastrutture UE/SEE nella dichiarazione del partner IA (Allegato, §14) | **Da verificare per Gemini**: acquisire evidenze su localizzazione, sub-responsabili e trasferimenti; se il fornitore non può attestarle, il Pilota 1 su Gemini non è fattibile in questa forma e si valuta l'inversione dei piloti (stack locale prima). |
| Cancellazione irreversibile a fine anno scolastico (art. 6, comma 15; Allegato, §12) | **Azione**: pianificare cancellazione di transcodifica, prompt, output e log, con verbale e attestazioni dei partner. |
| Prompt non identificativi, sensibilizzazione, interruzione in caso di inserimento di dati personali (art. 6, comma 16; Allegato, §8) | **Conforme con azione didattica**: regole già nel protocollo; da tradurre in informazione alla classe e vigilanza del docente. |
| Garanzie dei fornitori: sicurezza, affidabilità, trasparenza, esclusione dell'addestramento su prompt e output, dichiarazioni di conformità dei due partner (art. 6, commi 8–9 e 17; Allegato, §§7, 13–14) | **Da acquisire**: per Gemini, evidenze contrattuali e documentali (termini Workspace for Education, DPA art. 28, non addestramento); per il registro elettronico, dichiarazione del partner della scuola sulla separazione dei domini. |
| Fascicolo documentale del Dirigente e checklist finale (Allegato, §§5–6 e 15.3); classe pilota per testare la separazione dei domini (Allegato, §5) | **Azione**: il Pilota 1 con cinque studenti è coerente con l'avvio su classe pilota raccomandato; fascicolo da predisporre prima dell'avvio. |
| Registrazione dell'iniziativa in Piattaforma Unica (art. 7, comma 2) | **Azione**: adempimento a carico dell'istituzione all'avvio. |
| Non discriminazione e accessibilità (art. 6, commi 19–20) | **Da verificare**: accessibilità degli strumenti e alternative equivalenti; inclusione BES/DSA senza inserire dati di salute o PEI/PDP nei prompt. |

**Esito della verifica.** Il progetto è fattibile nel quadro del DM 215/2026 e il suo caso d'uso è tra quelli esplicitamente contemplati; non è invece fattibile, senza modifiche, il Pilota 1 nella configurazione originaria con account nominativi. Le condizioni sono, in ordine: (1) utenze pseudonimizzate con separazione dei domini A/B e canale di consegna pseudonimizzato; (2) evidenze del fornitore IA su non addestramento, localizzazione UE/SEE o base per i trasferimenti, conservazione e cancellazione; (3) classificazione AI Act documentata con il DPO e, se alto rischio, adempimenti del Capo III; (4) fascicolo del Dirigente completo, DPIA, formazione, informativa, canale di segnalazione e registrazione in Piattaforma Unica. Se le condizioni (1) o (2) non sono ottenibili con Gemini in Workspace for Education, l'alternativa conforme è anticipare lo stack locale (Ollama on-premise), dove fornitore esterno e trasferimenti vengono meno e la separazione dei domini è interna all'istituzione, a fronte di oneri di gestione e di qualificazione dell'istituzione come *deployer* — e, per le componenti sviluppate internamente, da valutare con il DPO anche come fornitore.

## Governance e responsabilità

- **DPO di Istituto**: già nominato; coinvolto preventivamente per base giuridica, informativa, consenso, DPIA e classificazione AI Act.
- **Dirigente Scolastica**: governo dell'iniziativa ai sensi del DM 215/2026 (Allegato tecnico, §5): verbale di autorizzazione, fascicolo documentale, checklist finale, registrazione in Piattaforma Unica.
- **Docenti sperimentatori e correttore**: responsabilità didattica e di corretta gestione dei dati pseudonimizzati; numero, ruoli e ore sono definiti nel protocollo di sperimentazione (@sec-protocollo-sperimentazione) e vanno riconciliati con l'organico reale prima dell'avvio.
- **Volontarietà**: ogni studente può partecipare o ritirarsi in qualsiasi momento senza penalizzazioni, con attività alternativa equivalente; la prova di trasferimento è la stessa per tutti e il voto non dipende dalla partecipazione al pilota.

Ogni modifica sostanziale al trattamento dei dati o all’architettura dovrà essere sottoposta nuovamente al DPO e alla Dirigente.
