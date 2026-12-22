# Protocollo didattico {#sec-protocollo-didattico}

## Il percorso: nove fasi in cinque consegne {#sec-percorso-consegne}

Il percorso ha **nove fasi** di verifica, raggruppate in **cinque consegne** per contenere il carico di consegna e di tracciamento. Le prime quattro consegne si svolgono con il tutor; la quinta è individuale e senza tutor. Ogni consegna mantiene file e criteri distinti per ciascuna fase che contiene, così lo stato di padronanza resta per competenza. Il percorso distingue progettazione concettuale e logica, chiarisce i vincoli e introduce verifiche effettive dell'esecuzione SQL.

| Consegna | Fasi | Contenuto | Automazione |
| --- | --- | --- | --- |
| C1. Requisiti e glossario | 1–2 | File di requisiti e glossario | Controllo deterministico di copertura rispetto alla checklist validata dal docente (termini e sinonimi attesi, definizioni non circolari); il tutor pone le domande |
| C2. Progettazione concettuale | 3–4 | Modello E/R e vincoli del dominio, in sezioni distinte (ogni vincolo con tipo e formulazione) | Validatore e test di scenario; il tutor conduce l'elicitazione dei vincoli |
| C3. Progettazione logica e normalizzazione | 5 | Modello relazionale e meccanismo previsto per ciascun vincolo | Calcolo deterministico delle forme normali; il tutor discute le ridondanze |
| C4. Implementazione e interrogazione SQL | 6–8 | DDL, dati, query | Ambiente SQLite isolato con esecuzione immediata e diagnosi; i tre punti di verifica restano distinti |
| C5. Prova di trasferimento | 9 | Traccia nuova | Nessuna: prova individuale in aula, valutata dal docente |

I criteri di ciascuna fase sono i seguenti:

| # | Fase | Attività dello studente | Criteri verificabili (esempi) | Controllo |
| --- | --- | --- | --- | --- |
| 1 | Requisiti | Elenca dati da memorizzare, operazioni richieste, vincoli espliciti e impliciti, ambiguità da chiarire | Copertura delle voci della checklist; vincoli impliciti individuati; ambiguità motivate | Checklist validata dal docente; domande del tutor |
| 2 | Nomi-verbi e glossario | Estrae concetti candidati e li definisce senza assumere che ogni nome sia entità e ogni verbo associazione | Ogni voce ha definizione non circolare; sinonimi/omonimi dichiarati; motivazione della classificazione | Controllo di presenza e di circolarità semplice; tutor sul resto |
| 3 | Modello concettuale E/R | Entità, attributi, associazioni, cardinalità min/max, identificatori | Schema valido nel formato; ogni entità ha identificatore; ogni elemento tracciabile a un requisito; cardinalità motivate | Validatore (struttura); domande e controesempi del tutor sulle cardinalità, non vincolanti |
| 4 | Vincoli del dominio | Classifica i vincoli: rappresentati nello schema, CHECK/UNIQUE, inter-relazione o temporali (trigger/applicativo) | Ogni vincolo ha tipo, formulazione non ambigua e meccanismo previsto; i temporali definiscono intervallo, sovrapposizione e concorrenza | Checklist; tutor conduce l'elicitazione |
| 5 | Modello relazionale | Applica le regole di traduzione; PK, FK, nullabilità, N:M, gerarchie, 1:1; dipendenze funzionali | Nessuna FK orfana; PK in ogni tabella; N:M risolte; nulli coerenti con le partecipazioni minime; 1NF/2NF/3NF verificate sulle dipendenze dichiarate | Validatore + calcolo deterministico delle forme normali |
| 6 | Implementazione SQL (DDL) | Scrive il DDL SQLite con tipi e vincoli. Se il docente abilita la traduzione automatica, il DDL è generato deterministicamente dal modello relazionale consegnato e lo studente lo analizza e lo commenta | DDL eseguibile; struttura (`PRAGMA table_info`, `foreign_key_list`) coerente con lo schema relazionale; violazioni attese, derivate dallo schema, rifiutate | Esecuzione reale + test negativi derivati dallo schema |
| 7 | Popolamento e test | Scrive INSERT significativi: casi limite, nulli, assenze di corrispondenza. Se il docente abilita la generazione automatica, la LLM propone i dati di test coerenti con lo schema dello studente, che li verifica e li integra con casi propri | Dati accettati dal DDL; copertura strutturale derivata da cardinalità e vincoli dichiarati (v. sotto); casi invalidi derivati dallo schema rifiutati | Esecuzione reale + controlli di copertura derivati dallo schema |
| 8 | Query e verifica | Scrive, esegue e motiva le query; esamina il risultato ottenuto sui dati di test | Query eseguibile; risultato esaminato e discusso; motivazione della scelta di JOIN/aggregazione; con schema canonico, confronto specificato sotto | Esecuzione reale + parere non vincolante del tutor sul risultato |
| 9 | Prova di trasferimento | Affronta una traccia nuova, individualmente e senza tutor | Rubrica del docente per O1–O7 | Docente |

### Sulla generazione automatica
Per impostazione predefinita lo studente scrive DDL e INSERT: sono competenze da acquisire (O5, O6). Il docente può abilitare, per singolo esercizio, due scorciatoie:

- **DDL (fase 6):** generato da un *generatore deterministico* (non dalla LLM) a partire dallo schema relazionale, solo dopo che lo schema ha superato le verifiche indipendenti; la struttura ottenuta è poi confrontata con lo schema.
- **Dati di test (fase 7):** la LLM propone le istruzioni INSERT per lo schema dello studente (valori plausibili, senza dati personali reali). Lo script è accettato solo se supera una *verifica deterministica* derivata dallo schema: esecuzione senza errori sul DDL dello studente con chiavi esterne attive, copertura strutturale derivata da cardinalità e vincoli dichiarati, rifiuto dei casi invalidi. Se la verifica fallisce lo script non è consegnato: si rigenera (fino a un numero massimo di tentativi) oppure si segnala al docente.

Quando una scorciatoia è attiva, la competenza corrispondente non è esercitata in quella consegna e va verificata nella fase 9. Le due scorciatoie sono **generazione assistita abilitata dal docente**, non una deroga al divieto di soluzione: il DDL generato si analizza e commenta, gli INSERT proposti si verificano e integrano.

La **copertura dei dati di test si deriva da cardinalità e vincoli dichiarati**, non da un elenco fisso: un «genitore senza figli» viola una partecipazione minima 1, valori ripetuti possono violare un UNIQUE, un NULL in colonna nullabile può far passare un CHECK (in SQLite un CHECK su NULL non fallisce). I casi limite attesi sono quindi: partecipazioni minime e massime rispettate ai bordi, nulli solo dove ammessi, valori ripetuti solo dove non vietati, e casi invalidi costruiti per violare ciascun vincolo dichiarato.

**Confronto in fase 8 con schema canonico.** Il confronto deterministico richiede un'**istanza logica comune**: gli stessi dati devono alimentare query dello studente e risultato atteso, altrimenti anche una query corretta risulta «non coerente» (una COUNT sui propri INSERT non è confrontabile con l'atteso su un dataset diverso, e rinominare le colonne non allinea i dati). Il docente definisce quindi l'istanza canonica e un **mapping** dichiarato tra schema canonico e schema dello studente (corrispondenza tabelle e colonne, validata dal sistema): l'istanza viene caricata nello schema dello studente tramite il mapping, la query gira su quei dati e il confronto con l'atteso è insiemistico (duplicati e NULL dichiarati, ordine irrilevante senza ORDER BY; colonne rinominate in forma canonica). Il sistema notifica solo «coerente / non coerente» per operazione, senza mostrare la prima differenza: un oracolo iterativo che rivela progressivamente il risultato atteso sarebbe una fuga della soluzione per tentativi. Se mapping o istanza comune mancano, **non si fa confronto deterministico**: resta il solo parere non vincolante del tutor sui dati di test dello studente.

## Errori oggettivi e decisioni progettuali {#sec-errori-decisioni}

Il sistema distingue due classi di rilievi, con trattamento diverso:

- **Errori oggettivamente verificabili** nei file dello studente: formato non valido, FK verso tabella inesistente, tabella senza PK, N:M non risolta, DDL non eseguibile, violazione di un vincolo dichiarato dallo studente nel proprio schema, query non eseguibile, dipendenza funzionale dichiarata che viola la 3NF. Il tutor li segnala con certezza e li guida a correggerli.
- **Decisioni progettuali con più soluzioni corrette:** attributo o entità, strategia di traduzione di una gerarchia, accorpamento o tabella separata per una 1:1, uso di chiave surrogata. Il tutor non dichiara errore; chiede di motivare, mostra le conseguenze con un controesempio e accetta ogni soluzione coerente con i requisiti.
- **Correttezza semantica rispetto alla traccia** (cardinalità, entità, risultato delle query): non è verificata in modo deterministico, salvo l'uso opzionale di uno schema canonico con query attese. Il tutor formula un parere non vincolante, con domande e controesempi; l'accertamento finale spetta alla prova di trasferimento e al docente.

## Livelli di aiuto progressivi {#sec-livelli-aiuto}

| Livello | Forma dell'aiuto | Quando |
| --- | --- | --- |
| L0 | Solo esito dei controlli: area interessata e numero di problemi, senza dettagli | Primo tentativo |
| L1 | Domanda mirata sul problema specifico | Dopo L0 se il problema persiste |
| L2 | Controesempio dal dominio (dati concreti che violano l'intento) | Dopo L1 non risolutivo |
| L3 | Spiegazione del principio applicabile (non della soluzione) | Dopo L2 o su richiesta |
| L4 | Esempio svolto parziale su un caso analogo di altro dominio, seguito da un nuovo esercizio autonomo | Dopo L3 o su richiesta motivata |

Regole: l'aiuto sale **di un livello alla volta** anche su richiesta: lo studente può chiedere di salire (L3 su richiesta, L4 su richiesta motivata, cioè dichiarando che cosa ha già provato), ma non saltare da L0 a L3; la richiesta è registrata nello stato, senza penalità. Il docente può fissare per esercizio il livello massimo. Nel Pilota 1, senza controlli deterministici, L0 contiene solo area ed esito sintetico: un numero di problemi è indicato solo se proviene da controlli effettivi, mai stimato dal modello. La soluzione completa non è mai fornita.

## Ciclo di revisione {#sec-ciclo-revisione}

1. Lo studente propone una soluzione e ne spiega il motivo (campo `motivazione`).
2. I controlli deterministici producono le diagnosi; il tutor ne seleziona *una* e pone una domanda mirata.
3. Lo studente rivede la soluzione e giustifica la modifica nel messaggio di commit.
4. Il sistema riesegue i controlli sulla proprietà interessata, con criteri espliciti.
5. Se serve, il tutor passa al livello successivo; al livello L4 propone un esempio parziale e un nuovo esercizio autonomo.
6. Dopo una spiegazione L3 o un esempio L4, il tutor **ri-verifica subito la stessa idea da un'altra angolazione** (caso nuovo o controesempio), senza considerare acquisito ciò che lo studente ha appena sentito spiegare.

### Micro-regole del dialogo maieutico {#sec-micro-regole-dialogo}

Alcune regole operative del dialogo sono recepite, in forma adattata, dalla pratica delle skill socratiche riusabili documentata nello stato dell'arte (@sec-jane-street-socratic-tutor); altre sono consapevolmente non recepite, perché incompatibili con un percorso curricolare per minorenni e con la configurazione non sommativa del sistema (valutazione formativa sì, voti no).

Regole recepite:

- **Una sola domanda alla volta.** Nei turni che prevedono una domanda (L1–L4) il messaggio del tutor si chiude con la domanda e attende la risposta: niente suggerimenti, esempi di risposta o contenuto didattico aggiuntivo dopo la domanda, per non diluire il carico cognitivo né anticipare il ragionamento. Il turno **L0** fa eccezione: contiene solo l'esito sintetico, senza domanda.
- **Tipologie di domanda.** Le domande fanno, a seconda del momento: prevedere un esito (per esempio il risultato di una query o l'effetto di una cardinalità), spiegare il perché di una scelta, trovare l'errore in un'affermazione plausibile ma falsa, applicare un principio a un caso nuovo, collegare due fasi (per esempio una cardinalità E/R e la nullabilità della chiave esterna corrispondente).
- **Risposte vaghe approfondite, non accreditate.** Una risposta vaga o parzialmente corretta non è trattata come corretta: il tutor approfondisce, senza attribuire allo studente intuizioni che non ha espresso. Dopo due approfondimenti senza progresso sale di un livello di aiuto; se lo studente è frustrato o bloccato oltre L4, propone una pausa e il rinvio al docente, senza penalità. Simmetricamente, una scelta corretta può essere messa alla prova con un controesempio («regge anche se…?»), perché va saputa difendere, con tono di supporto e non di pressione.
- **Diagnosi leggera a inizio fase.** All'avvio di una consegna il tutor può porre due o tre domande esplorative sulla fase corrente per proporre un punto di partenza; non assegna livelli né punteggi, e docente e studente possono correggere la proposta. La diagnosi formale resta il pre-test del docente.
- **Ripasso intercalato.** Nelle fasi successive il tutor ri-propone senza preavviso, in forma breve, un punto delle fasi precedenti (per esempio una cardinalità durante la progettazione logica). Se il richiamo fallisce, il punto è marcato **«da rivedere»** — un'etichetta temporanea sul singolo punto, non un quarto stato della checklist — e viene ripreso, senza penalità e senza abbassare alcun punteggio, che non esiste; lo stato della competenza si aggiorna solo secondo le regole di @sec-padronanza.
- **Verifica dell'output effettivo.** Dove è possibile eseguire (DDL, dati, query), si verifica ciò che lo studente ha effettivamente prodotto e ottenuto, non la sua descrizione di ciò che avrebbe dovuto accadere; la previsione dichiarata prima dell'esecuzione è confrontata con l'esito.
- **Non-persona.** Il tutor dichiara all'apertura, e ricorda quando il dialogo lo richiede, di non essere umano; non simula amicizia, empatia o continuità affettiva, non usa meccanismi persuasivi per massimizzare il coinvolgimento e rimanda sempre al docente per ciò che esula dal compito (fondazione in @sec-ia-benessere).
- **Comandi espliciti per lo studente.** «Mostra i progressi» restituisce la checklist descrittiva per competenza (O1–O7), con la fase corrente indicata; «più facile» / «più difficile» regola la difficoltà entro la fase corrente; «salva lo stato» produce un blocco di ripresa pseudonimizzato (fase e consegna correnti, stato della checklist, misconcezioni emerse, livello di aiuto massimo usato, prossimo passo), senza dati personali, da incollare in una nuova sessione per riprendere il percorso.

Regole non recepite:

- **Nessuna deroga «dimmelo e basta».** Alla richiesta esplicita della soluzione il tutor non sospende il modo socratico e non salta i livelli: resta al livello corrente e offre al massimo il passo successivo consentito dalla progressione e dal livello massimo del docente (principio teorico L3 solo se raggiunto per progressione o richiesto da L2; esempio isomorfo L4 solo dopo L3 o su richiesta motivata da L3). Una deroga su richiesta riaprirebbe esattamente la delega cognitiva che il protocollo vuole contrastare.
- **Nessuna mappa numerica delle competenze rivolta allo studente.** Livelli 0–5 e percentuali di padronanza sono sostituiti dalla checklist descrittiva (@sec-padronanza), coerente con il divieto di voti e punteggi.
- **Nessuna valutazione finale del tutor.** L'accertamento resta la prova di trasferimento su carta, valutata dal docente.

## Padronanza per competenza {#sec-padronanza}

Per ogni competenza (O1–O7) il sistema mostra, non un punteggio, ma lo stato di una checklist di criteri verificabili, con tre stati descrittivi:

- **Da lavorare:** uno o più criteri oggettivi non soddisfatti.
- **In sviluppo:** criteri oggettivi soddisfatti solo con aiuto di livello ≥ L3.
- **Acquisito sotto guida:** criteri soddisfatti con aiuto ≤ L2 e motivazioni presenti.

La checklist è **per competenza** (O1–O7); le fasi sono il luogo in cui la competenza si esercita. Corrispondenza: O1↔fasi 1–2, O2↔fase 3, O3↔fase 4, O4↔fase 5, O5↔fase 6, O6↔fase 7, O7↔fase 8. O8 (revisione argomentata) è trasversale alle fasi 1–8, non ha stato di checklist ed è accertato dalla rubrica del docente e dalla fase 9. Il livello di aiuto massimo usato si registra per competenza.

Transizioni: criteri non soddisfatti → «da lavorare»; criteri soddisfatti solo con aiuto ≥ L3, oppure senza motivazioni → «in sviluppo»; criteri soddisfatti con aiuto ≤ L2 e motivazioni presenti → «acquisito sotto guida», subordinato alla verifica senza aiuto qui sotto. Un successo alla ri-verifica subito dopo L3/L4 conferma «in sviluppo», non basta per «acquisito sotto guida».

Uno stato si aggiorna solo su **prestazioni dimostrate**: in particolare, «acquisito sotto guida» richiede almeno una verifica in cui lo studente applichi il criterio senza aiuto immediatamente precedente (richiamo non sollecitato, caso nuovo o ripasso intercalato riuscito), non la sola ripetizione corretta subito dopo una spiegazione L3 o un esempio L4. Questi stati sono **valutazione formativa** — indicatori di processo per studente e docente — non voti né punteggi, e non entrano nella valutazione sommativa. L'acquisizione effettiva è accertata solo dalla fase 9. L'avanzamento è libero: il tutor può consigliare di tornare su un punto aperto, ma l'unico blocco è tecnico (non si può scrivere il DDL senza uno schema relazionale analizzabile sul piano sintattico dal parser e verificabile sul piano semantico dal validatore).

## Precisazioni tecniche incorporate {#sec-precisazioni-tecniche}

- **Nomi e verbi:** euristica, non algoritmo. La classificazione dipende dal significato nel dominio; il tutor non la «corregge», chiede di motivarla.
- **Gerarchie:** l'eliminazione non è regola universale; si valutano accorpamento nella superclasse, nelle sottoclassi o tabelle separate, in base a copertura, disgiunzione e accessi.
- **Relazioni 1:1:** non si accorpano sempre. Si considerano partecipazione obbligatoria, nullabilità, UNIQUE sulla FK e dipendenze.
- **Normalizzazione:** 1NF, 2NF, 3NF sempre; BCNF solo se giustificata dalla traccia. La 4NF non è richiesta salvo previsione curricolare.
- **Valori nulli:** trattati già nella modellazione (partecipazione minima 0 o 1, attributi opzionali), poi tradotti in NOT NULL o in attributi nullabili.
- **Vincoli temporali:** es. «un medico non può visitare due pazienti nella stessa ora» richiede di definire intervallo (inizio/fine, aperto/chiuso), sovrapposizione e concorrenza. Un CHECK SQLite non può verificare vincoli su più righe: servono UNIQUE su slot discreti, trigger o controllo applicativo, e il test deve verificarlo.

## Metriche separate {#sec-metriche-separate}

1. **Qualità del modello**: completezza, minimalità e pertinenza sono giudizi semantici rispetto ai requisiti del docente (parere del tutor su richiesta, lettura del docente su campione), non grandezze calcolate; i controlli deterministici calcolano solo correttezza oggettiva e forme normali sulle dipendenze dichiarate. Nessuna percentuale è mostrata allo studente.
2. **Qualità della spiegazione** (letta dal docente su campione, con rubrica a 3 livelli): la motivazione cita requisiti, conseguenze, alternative scartate.
3. **Padronanza dello studente:** prova di trasferimento e capacità di revisione (dai commit).

Le tre misure non sono sommate in un punteggio unico.

## Sostenibilità per il docente {#sec-sostenibilita-docente}

Il carico di lavoro è un vincolo di progetto: un protocollo che richiede ore di preparazione per ogni traccia non è applicabile in classi numerose e con tempi stretti. L'automazione riduce solo la preparazione e la lettura; la valutazione resta esclusivamente umana.

### Pacchetto minimo e pacchetto esteso
Il materiale richiesto al docente è ridotto all'essenziale; il resto si deriva dai file dello studente.

| Elemento | Pacchetto minimo (predefinito) | Pacchetto esteso (opzionale) |
| --- | --- | --- |
| Traccia | Sì | Sì |
| Checklist dei requisiti (5–10 voci), proposta dallo strumento d'autore e validata | Sì | Sì |
| Test negativi e copertura dei dati | Derivati dallo schema dello studente | Derivati dallo schema dello studente |
| Risultato delle query (fase 8) | Parere non vincolante del tutor su dati di test dello studente o proposti dal modello linguistico | Schema canonico, dataset e query attese: controllo deterministico dei risultati, riusabile dal catalogo |
| Soluzioni alternative e scenari di test | No | Solo nel golden set di ricerca |

### Strumento d'autore (AI dietro le quinte)
Il docente inserisce la traccia, senza soluzione. Lo strumento propone la checklist dei requisiti e, per il pacchetto esteso, schema canonico, dataset e query attese. Controlli deterministici ne verificano la coerenza interna. Il docente valida o affina il pacchetto, che viene poi congelato e versionato. Il materiale generato da un LLM non è affidabile per sé: la validazione umana è obbligatoria.

### Catalogo di schemi-tipo
Domini ricorrenti (prenotazioni e ticketing, e-commerce, gestione ospedaliera, biblioteca e prestiti) con checklist, errori tipici e, per alcuni domini, schema canonico con dataset e query attese già pronti. Il docente sceglie il modello e lo adatta alla traccia.

### Tracce iniziali
Le prove degli Esami di Stato sono una fonte primaria di tracce; metadati, diritti d'uso e pipeline del catalogo sono in Appendice B (@sec-catalogo-tracce), che è la sede unica di questi dettagli. Prima dell'uso si verificano note legali e licenza della fonte. Materiali editoriali con soluzione possono servire per esercizi e confronti, mai come traccia inedita o prova di trasferimento. Per la fase 9 non si usano tracce pubbliche di cui circolano soluzioni online (e che un LLM può aver visto in addestramento): si adattano (dominio, requisiti, vincoli) o se ne scrivono di inedite.

{{< include _generated/tracce_esame.md >}}

{{< include _generated/materiali_editoriali.md >}}

### Report compatto
Per lo studente e per il docente: indicatori fattuali per fase (tentativi per tipo di diagnosi, livello di aiuto massimo richiesto), prodotti dai controlli deterministici e non da un giudizio del modello linguistico. Il report mostra anche stati della checklist per competenza e consegne completate. Esempio: «3 tentativi con diagnosi 3NF\_VIOLATA nella fase 5». Nessun punteggio e nessuna inferenza sulla competenza; il report non è utilizzabile a fini sommativi.

### Pre-screening delle motivazioni
Nel prototipo, regole deterministiche (motivazione sotto le tre righe, assenza di riferimenti a elementi dello schema o ai requisiti) segnalano al docente i casi da leggere per primi. Il confronto tra testi di studenti diversi non è usato: sarebbe un trattamento ulteriore da giustificare e non serve allo scopo. Il docente legge comunque un campione casuale, per non basarsi solo sulle segnalazioni. Un classificatore basato su modello è rinviato al sistema avanzato.

### Ipotesi di carico (da misurare nel pilota)

| Attività del docente | Ipotesi con strumento d'autore e catalogo | Misura nel pilota |
| --- | --- | --- |
| Preparazione di una traccia | Scelta o inserimento della traccia e validazione della checklist (pacchetto minimo): 20–30 minuti | Minuti di validazione per traccia |
| Lettura dei risultati | Report compatto, casi segnalati e un campione di motivazioni e dialoghi | Minuti per classe e per consegna |
| Riferimento: preparazione manuale senza strumento | 4–6 ore per traccia (stima del proponente) | Da rilevare su un campione di docenti |

La stima non è un risultato: tempi di preparazione e di revisione sono misure del pilota.
