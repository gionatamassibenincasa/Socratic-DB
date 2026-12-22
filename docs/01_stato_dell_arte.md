# Recensione della letteratura {#sec-stato-arte}

## Introduzione e contesto {#sec-introduzione-contesto}

L'introduzione dei modelli linguistici di grandi dimensioni (*Large Language Models*, LLM) nella didattica dell'informatica ha aperto nuove prospettive per la generazione di spiegazioni, l'esplorazione del codice e il feedback personalizzato. Tuttavia, l'adozione di tali strumenti solleva importanti questioni pedagogiche circa l'affidabilità delle risposte, il ruolo attivo dello studente, il rischio di delega cognitiva da parte dello studente e l'effettiva tenuta dei processi di valutazione [@becker2023programming; @denny2024computing; @prather2023robots]. Per una rassegna dal punto di vista dell'elaborazione del linguaggio naturale si veda anche @vajjala2026opportunitieschallengesllmseducation. Questi contributi discutono opportunità e criticità dell'IA generativa nell'istruzione informatica; non dimostrano, da soli, che un particolare assetto didattico migliori gli apprendimenti in ogni contesto.

**Metodo di questa recensione.** È una recensione narrativa e selettiva, non sistematica: raccoglie studi e artefatti pertinenti alle scelte di progetto (delega cognitiva, tutoraggio dialogico, ITS e didattica delle basi di dati, metodi di valutazione), privilegiando evidenze empiriche recenti e fonti primarie, con chiusura della ricerca al dicembre 2026. Preprint, documenti di lavoro e artefatti non sottoposti a revisione tra pari sono segnalati come tali nel testo e non sono trattati come evidenza di efficacia. Le cifre riportate sono quelle dichiarate dagli autori e vanno lette con le cautele indicate.

Nel contesto specifico dell'insegnamento delle basi di dati relazionali, la complessità dell'apprendimento non risiede soltanto nella sintassi delle query SQL, ma si estende all'intero ciclo di progettazione: dall'analisi dei requisiti alla modellazione concettuale ed evoluzione verso lo schema relazionale [@codd1970relational; @chen1976entity], con quest'ultimo ampiamente impiegato nella scuola secondaria di secondo grado. La correttezza di una soluzione va esaminata a più livelli: sintassi, proprietà formali dello schema, comportamento delle query e adeguatezza rispetto ai requisiti; un controllo su un singolo insieme di dati, da solo, non prova la correttezza generale della soluzione. Un supporto didattico efficace deve pertanto combinare il rigore delle verifiche formali con una guida maieutica capace di stimolare il ragionamento autonomo anziché sostituirsi ad esso.

Per collocare teoricamente e metodologicamente la proposta progettuale di **Socratic-DB** — un'architettura ibrida che integra controlli deterministici, un tutor conversazionale guidato da LLM e la supervisione del docente —, questo capitolo organizza la letteratura di riferimento secondo una progressione logica articolata nelle seguenti sezioni:

1. **Quadri teorici su apprendimento, IA e psicologia cognitiva** (@sec-llm-istruzione): si esaminano le opportunità e le criticità dell'IA nella programmazione (@sec-opportunita-criticita-llm), il fenomeno del *cognitive offloading* e le dinamiche del carico cognitivo (@sec-cognitive-offloading), le evidenze empiriche recenti sugli effetti dell'IA generativa nell'apprendimento (@sec-evidenze-empiriche), il tutoraggio dialogico fondato sulla Zona di Sviluppo Prossimale e sulla *self-explanation* (@sec-tutoraggio-zsp), l'*Assistance Dilemma* e il trattenimento dell'informazione (@sec-assistance-dilemma; @sec-eduardo), un artefatto industriale convergente — la skill `socratic-tutor` di Jane Street (@sec-jane-street-socratic-tutor) — e l'impatto sul carico cognitivo nell'interazione uomo-macchina (@sec-carico-cognitivo-hci).
2. **Sistemi di tutoraggio e didattica delle basi di dati** (@sec-its-database): si analizza lo stato dell'arte degli *Intelligent Tutoring Systems* (ITS) e del *Constraint-Based Modeling* (CBM) (@sec-its-cbm), la letteratura su errori, misconcezioni e modelli mentali in SQL (@sec-errori-misconcezioni-sql), e le esperienze di generazione di esercizi e analisi degli errori (@sec-generazione-esercizi-errori).
3. **Architettura di Socratic-DB e contributo progettuale** (@sec-approccio-neuro-simbolico e @sec-contributo-questioni-aperte): si definisce la struttura ibrida del sistema formalizzando la ripartizione dei compiti tra controlli deterministici, modello linguistico e docente, con una tabella limiti, conseguenze e scelte di mitigazione e dettagliando le questioni aperte per la sperimentazione.
4. **Metodologia per la valutazione empirica** (@sec-metodi-valutazione): si delineano i principi metodologici per condurre sperimentazioni didattiche in contesti scolastici reali, approfondendo l'integrazione di metodi quantitativi e qualitativi (*mixed methods*) idonei anche per studi pilota condotti su piccoli campioni.
5. **Sintesi delle lacune e rinvio normativo** (@sec-sintesi-lacune e @sec-quadro-normativo-scuola): si sintetizzano le lacune che motivano la sperimentazione e si rinvia al capitolo normativo per GDPR e AI Act.

---

## Quadri teorici: Apprendimento, IA e Psicologia Cognitiva {#sec-llm-istruzione}

### Opportunità e criticità nell'istruzione alla programmazione {#sec-opportunita-criticita-llm}

Gli studi sull'IA generativa nell'istruzione alla programmazione discutono opportunità e criticità degli strumenti capaci di produrre direttamente codice o risposte [@becker2023programming; @denny2024computing; @prather2023robots]. L'effetto sull'apprendimento dipende dal compito, dal livello dello studente, dal tipo di assistenza e dall'organizzazione dell'attività; non è corretto assumere un effetto uniforme.

Quando un sistema fornisce direttamente una soluzione completa, esiste il rischio che lo studente accetti il risultato senza saperlo spiegare, verificare o trasferire a un problema diverso. Per Socratic-DB questo è un rischio progettuale da affrontare, non un effetto già dimostrato. Per valutarlo si propone di osservare non solo il prodotto finale, ma anche le motivazioni espresse, le revisioni e la capacità di affrontare una traccia nuova senza assistenza (prova di trasferimento; vedi @sec-disegno-ricerca).

### Cognitive offloading e psicologia cognitiva {#sec-cognitive-offloading}

Il concetto di *cognitive offloading* descrive l'uso di risorse esterne per ridurre le richieste cognitive interne [@risko2016cognitive]. Uno studio classico di Sparrow, Liu e Wegner mostra che, quando le persone si aspettano di poter recuperare informazioni tramite un motore di ricerca, ricordano meno il contenuto e più *dove* trovarlo [@sparrow2011google]. La preoccupazione sulla delega cognitiva non è quindi astratta: con i motori di ricerca si è già osservata una riorganizzazione della memoria verso l'accesso esterno; con l'IA generativa il rischio si estende dal *ricordare* al *pensare* — o almeno allo sforzo di formalizzare in modo strutturato il proprio ragionamento (modellare, giustificare, verificare).

Nella letteratura recente sull'IA generativa si distingue tra offloading che *sostituisce* il pensiero dello studente e offloading che lo *supporta* come scaffolding, con effetti diversi su motivazione e apprendimento [@cash2026ai]. Il rischio educativo non è l'uso dello strumento in sé, ma la delega delle operazioni costitutive dell'obiettivo di apprendimento senza una successiva ricostruzione autonoma.

Per Socratic-DB la conseguenza progettuale è esplicita: i livelli di aiuto L0–L4 e il divieto di soluzione completa mirano a favorire un uso dello strumento come *scaffolding* e non come sostituto del ragionamento. La prova di trasferimento senza dispositivi misura se le competenze restano disponibili in assenza del tutor.

### Evidenze empiriche recenti: senza vincoli al tutor, l'IA può danneggiare l'apprendimento {#sec-evidenze-empiriche}

Studi di campo e sperimentali degli ultimi anni rafforzano la preoccupazione e, al tempo stesso, indicano condizioni in cui un tutor progettato può essere efficace.

**Effetti negativi dell'accesso non vincolato.** @bastani2025guardrails mostrano, in un esperimento randomizzato su quasi mille studenti di matematica della scuola secondaria, che l'accesso a un assistente basato su GPT-4 *senza vincoli* (in inglese *guardrails*) migliora le prestazioni durante la pratica assistita, ma **peggiora** quelle all'esame senza IA (riduzione stimata intorno al 17% rispetto a chi non ha mai avuto accesso); con un tutor vincolato a dare suggerimenti e non soluzioni, il danno si attenua sensibilmente. @stromberg2026penalty, su un ampio panel di oltre 25.000 studenti cinesi di scuola secondaria, documentano una *learning penalty* legata all'adozione autonoma di strumenti generativi: i voti nei compiti migliorano e il tempo dedicato diminuisce, ma i voti agli esami chiusi calano (circa il 20% a sei mesi), con perdite che si consolidano nel tempo e sono più marcate tra chi usa l'IA in modo coerente con la delega dei compiti.

**Programmazione: conta come si usa lo strumento.** Tre studi su corsi di programmazione indicano che l'effetto dipende dall'uso e dall'utente più che dalla sola disponibilità dello strumento. @lehmann2025classroom (preprint) riportano due esperimenti di laboratorio preregistrati e uno studio sul campo: nessun effetto sul risultato complessivo, ma effetti opposti a seconda del comportamento. Chi *sostituisce* le proprie attività con l'LLM (per esempio facendo generare le soluzioni degli esercizi) copre più argomenti ma ne comprende meno ciascuno; chi lo usa per *complementare* lo studio (per esempio chiedendo spiegazioni) non amplia gli argomenti ma comprende meglio. Gli autori osservano inoltre che gli LLM ampliano il divario tra studenti con conoscenze pregresse basse e alte e che la possibilità di copia-incolla favorisce l'uso sostitutivo. @prather2024widening, in 21 sessioni di laboratorio con principianti (osservazione, interviste, eye tracking), rilevano una divisione tra studenti che «accelerano» con lo strumento e studenti in difficoltà: per questi ultimi le difficoltà metacognitive già note persistono, possono essere aggravate dall'IA generativa e si accompagnano a una *illusione di competenza*. @nie2025gpt (preprint), in un RCT su 5.831 studenti di un corso di programmazione online, trovano che offrire un'interfaccia GPT-4 riduce in media la partecipazione a un esame diagnostico facoltativo (circa 4,3 punti percentuali in meno), con effetti eterogenei tra Paesi, e stimano un beneficio di circa 6,8 punti percentuali sul punteggio d'esame per chi ha scelto di usarla; la stima riguarda chi ha adottato lo strumento (adozione contenuta) ed è quindi soggetta ad autoselezione.

**Metacognizione, persistenza e giudizio.** @fan2025metacognitive evidenziano il rischio di *metacognitive laziness*: il supporto generativo può migliorare il prodotto immediato senza guadagni equivalenti in motivazione intrinseca, acquisizione di conoscenza e trasferimento, e può alterare i processi di autoregolazione. @liu2026persistence trovano che l'assistenza IA riduce la *persistenza* e peggiora le prestazioni quando lo strumento non è più disponibile: l'attesa di risposte immediate condiziona lo studente a non affrontare la difficoltà da solo. @marcoccia2026idontknow mostrano che il solo accesso a consigli IA riduce drasticamente la disponibilità a dire «non lo so», anche quando i consigli sono sbagliati e l'accuratezza è incentivata: aumenta la sicurezza soggettiva mentre cala la correttezza.

**Offloading e qualità del ragionamento.** Una rassegna sistematica sul sovra-affidamento ai sistemi di dialogo basati su IA [@zhai2024overreliance] collega l'uso eccessivo a effetti negativi su decisione, pensiero critico e ragionamento analitico degli studenti. @stadler2024cognitive confrontano, in un compito di indagine scientifica, l'uso di un LLM con la ricerca sul web: l'LLM riduce lo sforzo mentale ma si accompagna a ragionamenti di qualità inferiore. @lee2025critical, in un'indagine su lavoratori della conoscenza (quindi fuori dal contesto scolastico), associano la maggiore fiducia nello strumento a un minore impegno di pensiero critico. Le popolazioni e i compiti sono eterogenei, ma i risultati sono coerenti con l'idea che la riduzione dello sforzo non sia di per sé un beneficio didattico.

**Quando un tutor basato su IA progettato può funzionare.** @kestin2025aitutoring riportano un RCT in cui un tutor basato su IA progettato secondo le stesse buone pratiche pedagogiche della lezione attiva in aula produce guadagni di apprendimento superiori e in meno tempo rispetto all'*active learning* in classe, con maggiore *engagement* dichiarato. Il risultato non contraddice @bastani2025guardrails o @stromberg2026penalty: suggerisce che **il disegno pedagogico del tutor** (vincoli al tutor, livelli di aiuto, trattenimento della soluzione) è la variabile critica, non la mera presenza di un LLM.

**Tutor LLM progettati e allineati pedagogicamente.** Una linea di ricerca interviene sul comportamento del modello. @dinucujianu2025problem propongono un allineamento pedagogico tramite *reinforcement learning* con studenti simulati, formulando il tutoraggio come compromesso tra aumento del successo dello studente e riduzione della *solution leakage*; è un risultato sul training, non sull'apprendimento di studenti reali, ma mostra che la fuga della soluzione è una grandezza misurabile. @kargupta2024instruct propongono per il debugging del codice una pianificazione multi-turno con domande gerarchiche in stile socratico («istruire, non assistere»). @daheim2024stepwise affrontano la separazione tra verifica e intervento: il tutor verifica i passaggi di ragionamento dello studente e formula poi la correzione, in linea con la scelta di Socratic-DB di tenere la diagnosi distinta dal dialogo. @laban2026lost mostrano, con un titolo che è già un avvertimento, che i modelli tendono a «perdersi» nelle conversazioni multi-turno rispetto a quelle a turno singolo, un limite rilevante per i tutor dialogici lunghi. Questi lavori sono prevalentemente benchmark o esperimenti con studenti simulati e non sostituiscono la verifica con studenti reali.

**Cautele di lettura.** Le implicazioni progettuali (vincolare l'aiuto, favorire l'uso complementare, misurare senza tutor) sono riprese nella sintesi finale di questo capitolo; qui restano due cautele. **Eterogeneità:** studenti con minore metacognizione o minori conoscenze pregresse potrebbero essere penalizzati dall'accesso allo strumento: livelli di aiuto e report di processo servono a individuarli, ma l'efficacia va verificata. **Qualità delle evidenze:** gli studi sono eterogenei per disegno, età, dominio e orizzonte temporale; diversi sono preprint o documenti di lavoro [@stromberg2026penalty; @lehmann2025classroom; @nie2025gpt; @liu2026persistence; @marcoccia2026idontknow]; riguardano soprattutto matematica e programmazione, non la progettazione di basi di dati; gli effetti sono per lo più a breve termine e le cifre vanno lette come indicative, distinguendo variazioni relative e punti percentuali.

**Quadro culturale italiano.** @nardelli2026primumnonnocere, in un intervento non sottoposto a revisione tra pari nel dibattito su IA e scuola, richiama il principio *primum non nocere*: l'introduzione prematura o non mediata di strumenti generativi può menomare lo sviluppo cognitivo se toglie agli studenti l'occasione di esercitare le competenze che si intende formare. È una formulazione coerente con l'impostazione di Socratic-DB: l'IA a scuola è ammissibile solo se non sostituisce il lavoro cognitivo essenziale e se resta subordinata a valutazione umana e a prove senza dispositivo.

### Tutoraggio dialogico, Zona di Sviluppo Prossimale e self-explanation {#sec-tutoraggio-zsp}

Bloom discute la differenza tra tutoraggio individuale e istruzione di gruppo e il problema di trasferire i benefici del primo a contesti più ampi [@bloom1984two]. Vygotskij fornisce il riferimento teorico per l'interazione e la mediazione nell'apprendimento e per la Zona di Sviluppo Prossimale [@vygotsky1978mind]. Il concetto di *scaffolding* [@wood1976role] descrive il supporto temporaneo e calibrato che consente di operare entro tale zona. Questi riferimenti offrono un quadro pedagogico generale; non dimostrano che un LLM che pone domande socratiche produca gli stessi effetti di un tutor umano.

La letteratura sul *self-explanation* [@chi1989self] mostra che far esplicitare allo studente le proprie ragioni favorisce l'apprendimento profondo rispetto alla sola ricezione di spiegazioni. È coerente con la scelta di Socratic-DB di richiedere motivazioni scritte e di strutturare il dialogo intorno a domande e controesempi, piuttosto che intorno alla consegna della soluzione.

Macina et al. studiano opportunità e limiti dei tutor dialogici neurali in compiti di apprendimento linguistico: le prestazioni sono migliori in scenari vincolati e più deboli in scenari aperti, con errori di ragionamento in una quota significativa delle conversazioni valutate [@macina2023opportunities]. Il dominio non coincide con le basi di dati, ma il risultato vale come avvertimento metodologico: un LLM non è un tutor affidabile solo perché produce un dialogo plausibile.

Socratic-DB traduce questi riferimenti in ipotesi di progetto: esplicitare il ragionamento, formulare domande circoscritte, proporre controesempi, graduare il livello di aiuto. La fedeltà del dialogo, la qualità delle spiegazioni e l'effetto sugli apprendimenti sono oggetti di verifica distinti.

### Assistance dilemma: quando l'aiuto nuoce all'apprendimento {#sec-assistance-dilemma}

Koedinger e Aleven formulano l'*assistance dilemma*: quanto e quando fornire assistenza in un ambiente di apprendimento interattivo, e quando invece *trattenere* informazione perché lo studente elabori da sé la risposta [@koedinger2007assistance]. Troppo poco aiuto può generare frustrazione e stallo; troppo aiuto può impedire l'apprendimento perché il tutor svolge il lavoro cognitivo al posto dello studente. Il dilemma non è risolto una volta per tutte: dipende dal dominio, dal livello dello studente e dal momento dell'attività.

Per un tutor basato su LLM il rischio è asimmetrico. I modelli generativi, ottimizzati per l'utilità immediata percepita, tendono a *dare* la risposta completa piuttosto che a trattenerla: è l'ipotesi di lavoro coerente con le evidenze sulla fuga della soluzione citate in questo capitolo [@dinucujianu2025problem; @macina2026eduardo], non un dato acquisito su ogni modello. In questo senso l'aiuto in sé può essere deleterio nella formazione: se la soluzione arriva senza elaborazione, si indeboliscono proprio le competenze che si intendeva sviluppare. La progettazione di Socratic-DB assume quindi un vincolo esplicito: il tutor deve *impedire la delega cognitiva*, non massimizzare la velocità di completamento del compito. I livelli L0–L4 e il divieto di soluzione completa operano come politiche di trattenimento calibrato dell'aiuto (*withholding*). Inoltre, quando lo studente è bloccato, il tutor non dovrebbe sostituirsi al materiale didattico formale: può rinviare a definizioni, esempi del libro di testo o della lezione, e chiedere di applicarli al caso in esame, piuttosto che produrre al posto dello studente lo schema o la query. In questo modo l'assistenza resta orientata allo studio strutturato e non alla sostituzione del pensiero.

### Eduardo e l'addestramento di tutor LLM sull'assistance dilemma {#sec-eduardo}

Il dilemma dell'assistenza è tornato centrale nella ricerca sui tutor basati su LLM. Macina, Kapur e Sachan propongono **Eduardo**, una ricetta di *reinforcement learning* multi-turno per addestrare modelli a *insegnare* anziché a *dire la soluzione* [@macina2026eduardo]. Il nome designa il metodo di training e i modelli risultanti (aperti, da 4B a 27B parametri); non è un framework acronimico di decision-making scolastico.

Elementi rilevanti per Socratic-DB:

1. **Near-transfer mascherato come reward.** Dopo il dialogo, lo «studente» simulato affronta una variante del problema *senza* vedere le battute del tutor (mascherate). Il reward cresce solo se lo studente riesce da solo. È l'analogo formale della nostra **prova di trasferimento su carta senza dispositivi**: misura ciò che resta quando l'assistenza non è più disponibile.
2. **Gate binari anti-telling.** Correttezza fattuale delle risposte del tutor e divieto di *solution handover* (non consegnare la soluzione). Corrispondono, in termini di policy, al divieto di soluzione completa e alle soglie di «fuga della soluzione» del protocollo.
3. **Risultato empirico sul training.** Un reward basato solo sul *learning gain* *non* separa insegnare da dire: senza i gate e senza il post-test mascherato, il modello impara a svelare la risposta. Ciò rafforza l'ipotesi di progetto di Socratic-DB: livelli L0–L4 e trattenimento calibrato non emergono spontaneamente da un LLM generico; vanno imposti (prompt, filtri, valutazione umana) o, in scenari di ricerca avanzata, appresi con ricompense disegnate come in Eduardo.
4. **Limiti di trasferibilità.** Eduardo è addestrato e valutato su matematica (dialoghi multi-turno, studenti simulati, benchmark MathDial / MathTutorBench). Non copre la progettazione di basi di dati, non include controlli deterministici su schema/SQL e non sostituisce la supervisione del docente in contesto scolastico regolamentato (GDPR, AI Act, valutazione sommativa umana).

**Confronto sintetico.**

| Dimensione | Eduardo (Macina et al., 2026) | Socratic-DB (questa proposta) |
| --- | --- | --- |
| Obiettivo | Addestrare LLM a insegnare (anti-telling) via RL | Protocollo didattico scolastico anti-delega cognitiva |
| Dominio | Matematica, studenti simulati | Basi di dati (SIA), studenti reali, secondaria |
| Meccanismo anti-offloading | Near-transfer mascherato + gate no-handover | Livelli L0–L4, divieto soluzione, prova su carta |
| Controlli di dominio | Non centrali (focus pedagogico) | Previsti nei piloti successivi (vincoli, SQL) |
| Valutazione | Benchmark automatici / reward model | Docente + correzione in cieco + trasferimento |
| Stack attuale | Modelli RL open-weight | Pilota 1: Gem + disciplina docente (non ancora ITS) |

Eduardo conferma sul piano sperimentale (in un altro dominio) due scelte già assunte qui: (a) misurare l'apprendimento *senza* il tutor in contesto; (b) trattare la consegna della soluzione come fallimento del tutor, non come successo. Non autorizza a presentare Socratic-DB come sistema addestrato con RL, né a importare metriche MathDial come se fossero già valide per la modellazione E/R.

### Un artefatto industriale convergente: la skill `socratic-tutor` di Jane Street {#sec-jane-street-socratic-tutor}

Accanto alla letteratura scientifica è utile registrare, con uno statuto epistemico diverso, un artefatto di pratica ingegneristica pubblicato in forma aperta: la skill `socratic-tutor` nel repository `agent_skills` di Jane Street [@janestreet2026socratictutor]. Si tratta di un file `SKILL.md` — lo stesso formato di istruzioni riusabili per agenti adottato da Socratic-DB in `skills/socratic-db/SKILL.md` — che Jane Street dichiara di aver esportato dal proprio repository interno, dove queste skill sono usate quotidianamente, e di non aver derivato consapevolmente da altre implementazioni. La skill è distribuita con licenza MIT.

**Che cosa fa.** La skill trasforma un LLM in un tutor personale rigoroso su un argomento scelto dall'utente, ma solo quando l'utente chiede esplicitamente di essere istruito, interrogato o portato alla padronanza («teach me», «quiz me», «drill me»): per una domanda occasionale («spiegami X») prescrive di rispondere normalmente, senza avviare il ciclo di tutoraggio, e in caso di ambiguità di chiedere quale dei due modi si desidera. Il percorso prevede: scomposizione dell'argomento in 4–10 sotto-competenze; una diagnosi iniziale di 3–5 domande, dal facile al difficile, senza insegnare nulla prima che sia conclusa; una mappa delle competenze con livelli da 0 («mai sentito») a 5 («sa insegnarlo / gestisce i casi limite»), mostrata a ogni variazione; un ciclo di insegnamento con **una sola domanda alla volta**, dopo la quale il tutor si ferma e attende la risposta, senza aggiungere suggerimenti o contenuto didattico; una valutazione finale mista, con almeno una domanda per sotto-competenza e un problema integrativo, prima di dichiarare raggiunta la padronanza.

Le domande privilegiate fanno **prevedere** un esito, **spiegare il perché**, **trovare l'errore** in un'affermazione plausibile ma falsa, **applicare** un'idea a un caso nuovo o **collegare** due idee. Se l'utente sbaglia, il tutor non dà la risposta: pone una domanda più ristretta che esponga la contraddizione nel ragionamento, e spiega direttamente solo dopo 2–3 tentativi falliti, ri-verificando subito la stessa idea da un'altra angolazione. Se l'utente ha ragione, il tutor occasionalmente fa l'avvocato del diavolo, perché una risposta corretta va saputa difendere sotto pressione. Brevi spiegazioni sono ammesse solo per materiale genuinamente nuovo e non derivabile. Dove sono disponibili strumenti, la skill prescrive esercizi pratici («scrivi una query che…», «prevedi che cosa stampa questo codice») e di verificare l'**output effettivo** dell'utente, non la sua descrizione dell'output.

Le regole di valutazione sono dichiaratamente severe: i livelli si guadagnano, non si concedono; un livello sale solo su prestazioni dimostrate in almeno due verifiche indipendenti, di cui almeno una di richiamo non sollecitato (non subito dopo che la risposta è stata detta); una risposta vaga o parzialmente corretta non conta come corretta e va approfondita finché non è chiaro se l'utente ha capito davvero, senza attribuirgli intuizioni che non ha espresso; il ripasso spaziato è intercalato senza preavviso e un ripasso fallito abbassa il livello; il livello massimo richiede di gestire un caso limite o una domanda avversaria e di spiegare il concetto abbastanza bene da poterlo insegnare. La skill vieta esplicitamente l'adulazione. L'utente può in ogni momento chiedere di vedere i progressi, regolare la difficoltà, salvare lo stato in un blocco compatto da incollare in una nuova sessione per riprendere da dove si era rimasti — e può anche dire «just tell me» («dimmelo e basta») per sospendere la modalità socratica sulla domanda corrente.

**Perché è rilevante per Socratic-DB.** Il valore di questo artefatto non è probatorio ma di **convergenza indipendente del disegno**: un'organizzazione che usa agenti LLM nel lavoro quotidiano, in un contesto adulto e professionale e senza alcun legame con la scuola o con le basi di dati, ha codificato in forma esplicita e riusabile le stesse scelte centrali di Socratic-DB — insegnare ponendo domande anziché spiegando, trattenere la risposta, esporre la contraddizione invece di correggere, verificare l'output reale invece della sua descrizione, esigere prestazioni dimostrate prima di riconoscere una competenza, ri-verificare a distanza ciò che sembrava acquisito. Questa convergenza rafforza la plausibilità ingegneristica del disegno (il comportamento maieutico può essere specificato come istruzioni riusabili e versionabili, non affidato all'improvvisazione del prompt) e fornisce un repertorio di micro-regole operative da cui attingere in modo selettivo. Non fornisce invece alcuna evidenza di efficacia didattica: non è uno studio, non riporta dati di apprendimento, non è sottoposto a revisione tra pari e la dichiarazione d'uso interno non è verificabile dall'esterno. Va quindi citato nello stato dell'arte come **pratica industriale documentata**, non alla pari degli studi empirici discussi sopra.

**Convergenze, divergenze e adattamenti.** Il confronto puntuale mostra anche dove Socratic-DB non può importare la skill così com'è, perché il contesto è diverso: studenti minorenni in un percorso curricolare, un dominio formale con controlli deterministici possibili, una valutazione sommativa che resta del docente e vincoli GDPR/AI Act.

| Dimensione | `socratic-tutor` (Jane Street) | Socratic-DB (questa proposta) |
| --- | --- | --- |
| Destinatari e innesco | Utente adulto autodiretto; si attiva solo su richiesta esplicita di tutoraggio | Studenti di secondaria in un percorso curricolare; patto formativo concordato con il docente |
| Ambito | Qualsiasi argomento, scomposto in sotto-competenze | Progettazione di basi di dati relazionali in nove fasi e cinque consegne definite (@sec-percorso-consegne) |
| Diagnosi iniziale | 3–5 domande prima di insegnare; mappa 0–5 per sotto-competenza | Pre-test del docente; diagnosi dialogica leggera a inizio fase, senza punteggio |
| Rappresentazione del progresso | Livelli numerici 0–5 mostrati all'utente | Checklist descrittiva per competenza (da lavorare / in sviluppo / acquisito sotto guida), senza voti né punteggi |
| Trattenimento della risposta | Domanda più ristretta; spiegazione diretta dopo 2–3 tentativi, poi ri-verifica | Livelli di aiuto L0–L4; la soluzione completa non è mai fornita, neppure dopo tentativi ripetuti |
| Deroga su richiesta | «Just tell me» sospende il modo socratico sulla domanda corrente | **Non adottata**: alla richiesta della soluzione il tutor offre un principio (L3) o un esempio isomorfo (L4), perché la deroga riaprirebbe la delega cognitiva che il progetto vuole contrastare |
| Verifica finale | Valutazione mista condotta dal tutor stesso | Prova di trasferimento su carta, senza dispositivi, valutata dal docente; il tutor non valuta |
| Ripasso spaziato | Ri-verifiche senza preavviso; il livello scende se falliscono | Domande di richiamo intercalate sulle fasi precedenti; il punto è marcato «da rivedere» (etichetta temporanea, non stato di checklist), senza penalità |
| Continuità tra sessioni | Blocco di stato salvabile e incollabile in una nuova sessione | Blocco di ripresa pseudonimizzato (fase, checklist, misconcezioni, livello di aiuto massimo), senza dati personali |
| Controlli di dominio | Assenti: giudizio interamente linguistico | Controlli deterministici progressivi (vincoli, forme normali, esecuzione SQL) separati dal dialogo |
| Tono | Rigoroso, anti-adulazione, avvocato del diavolo | Accogliente e rigoroso per studenti di 16–19 anni; difesa della scelta corretta sollecitata con controesempi, non con pressione |

Da questo confronto Socratic-DB recepisce, adattandole, le micro-regole compatibili con il proprio quadro: una sola domanda alla volta con arresto dopo la domanda (con eccezione del turno L0, di solo esito sintetico); tipologie di domanda (previsione, perché, errore da trovare, applicazione a caso nuovo, collegamento); ri-verifica immediata da un'altra angolazione dopo una spiegazione L3 o un esempio L4; approfondimento delle risposte vaghe senza attribuire allo studente intuizioni non espresse; riconoscimento degli stati di checklist solo su prestazioni dimostrate, con verifica senza aiuto immediatamente precedente richiesta per «acquisito sotto guida» e non per «in sviluppo»; ripasso intercalato delle fasi precedenti; comandi espliciti per lo studente (mostra i progressi in forma di checklist, più facile/più difficile entro la fase, salva lo stato pseudonimizzato). Non recepisce invece la mappa numerica 0–5 come rappresentazione rivolta allo studente (in tensione con la configurazione non sommativa del sistema), la deroga «dimmelo e basta», la valutazione finale condotta dal tutor e il tono deliberatamente severo. Queste scelte di recepimento e di rifiuto sono rese operative nel protocollo didattico (@sec-protocollo-didattico) e nelle istruzioni Gem/Skill (Appendice C), e la loro tenuta effettiva nel dialogo con studenti reali è tra gli oggetti di misura del pilota (@sec-protocollo-sperimentazione): la convergenza con una pratica industriale non sostituisce quella verifica.

### Carico cognitivo e interazione uomo–macchina {#sec-carico-cognitivo-hci}

La *Cognitive Load Theory* [@sweller1988cognitive; @sweller2011cognitive] distingue carico intrinseco, estrinseco e pertinente (*germane load*, ricondotto nella formulazione recente alle risorse dedicate al carico intrinseco). Un tutor conversazionale può ridurre il carico estrinseco (orientamento, feedback tempestivo) oppure aumentarlo (dialoghi lunghi, ambigui o ridondanti). La progettazione dei livelli di aiuto e la brevità delle risposte del tutor mirano a contenere il carico estrinseco, lasciando risorse per l'elaborazione delle scelte di modellazione.

Dal punto di vista dell'interazione uomo–macchina, l'uso di sistemi generativi in contesti formativi richiede interfacce e protocolli che rendano trasparente *quando* lo strumento interviene e *con quale tipo di aiuto*, per sostenere la metacognizione dello studente e la supervisione del docente. Questo aspetto è ancora poco trattato nella letteratura specifica sulle basi di dati e costituisce un'area di attenzione per la sperimentazione.

---

## Didattica delle basi di dati e sistemi di tutoraggio {#sec-its-database}

### Intelligent Tutoring Systems e Constraint-Based Modeling {#sec-its-cbm}

Gli *Intelligent Tutoring Systems* (ITS) costituiscono un precedente importante per il feedback automatizzato in domini tecnici. In particolare, SQL-Tutor di Mitrović illustra il *Constraint-Based Modeling* (CBM): il sistema rappresenta la conoscenza del dominio come vincoli, ciascuno con una condizione di rilevanza e una di soddisfazione sullo stato della soluzione dello studente, e restituisce feedback sui vincoli violati [@mitrovic1998sql; @mitrovic2001cbm]: non confronta con una soluzione di riferimento, ed è questo il punto di forza rilevante per Socratic-DB, perché ammette più soluzioni corrette. Questo approccio offre un riferimento per rendere espliciti i criteri di controllo. Non implica, tuttavia, che ogni soluzione semanticamente valida possa essere riconosciuta automaticamente, né che lo stesso modello si trasferisca senza adattamenti a tutte le fasi della progettazione di una base di dati.

Socratic-DB condivide con gli approcci basati su vincoli l'idea di non affidare ogni giudizio tecnico alla sola generazione linguistica. La differenza proposta è l'ambito del percorso: oltre alla formulazione di query, si considerano analisi dei requisiti, modellazione concettuale, schema relazionale, implementazione e interrogazione. I controlli coprono solo proprietà formalizzate; la loro copertura effettiva va misurata. L'esecuzione su un database di prova fornisce evidenza circoscritta: una query corretta su un dataset può fallire su altri dati o non rispettare tutti i requisiti.

Una rassegna di riferimento sul tutoraggio è quella di VanLehn [@vanlehn2011relative], che confronta tutoraggio umano, *Intelligent Tutoring Systems* e altre forme di tutoraggio rispetto all'istruzione senza tutor. La rassegna stima un effetto medio del tutoraggio umano intorno a *d* ≈ 0,79 e un effetto degli ITS step-based intorno a *d* ≈ 0,76: valori inferiori al classico «effetto due sigma» attribuito al tutor umano individuale [@bloom1984two], ma comunque rilevanti. Il risultato fornisce un meta-contesto: un sistema di tutoraggio ben progettato può avvicinarsi all'efficacia del tutoraggio umano, senza però garantire, da solo, un miglioramento automatico in ogni dominio o con ogni interfaccia conversazionale generativa.

### Errori, misconcezioni e modelli mentali in SQL {#sec-errori-misconcezioni-sql}

La ricerca sull'apprendimento di SQL analizza difficoltà e misconcezioni dei principianti. Miedema e colleghi studiano il ragionamento attraverso protocolli *think-aloud* [@miedema2021misconceptions]; Taipalus e colleghi esaminano errori e complicazioni ricorrenti nella formulazione di query [@taipalus2018errors]. Il lavoro successivo di Miedema sulla formazione sui sistemi di dati offre contesto per scomporre concetti e difficoltà del dominio [@miedema2024learning]. Questi risultati motivano diagnosi più specifiche del solo messaggio d'errore del DBMS, ma non vanno trasferiti automaticamente alla modellazione concettuale o alla progettazione relazionale.

Ponzini, Guerrini e Catania propongono una revisione delle tassonomie degli errori SQL orientata alla rilevazione automatizzata [@ponzini2026taxonomy]. Una classificazione esplicita può rendere le diagnosi confrontabili; non garantisce, da sola, che una diagnosi distingua sempre un errore da una soluzione alternativa valida o che il feedback migliori l'apprendimento.

Miedema et al. discutono inoltre il concetto di *notional machine* per spiegare i sistemi di dati nell'insegnamento dell'informatica [@miedema2026notional]. L'apprendimento richiede di costruire e verificare un modello di ciò che query e schema rappresentano. In Socratic-DB una possibile traduzione progettuale consiste nel chiedere allo studente di prevedere il comportamento di una query o di motivare una scelta di schema, e poi confrontare la previsione con l'esecuzione o con un controesempio. L'utilità di questa sequenza resta un'ipotesi da verificare.

### Generazione di esercizi e uso didattico dell'analisi degli errori {#sec-generazione-esercizi-errori}

I lavori sulla generazione personalizzata di esercizi SQL con LLM e validazione basata su vincoli [@ponzini2026sql; @catania2027exercises] affrontano un problema vicino ma distinto dal tutoraggio dialogico: produrre esercizi e controllarne proprietà non equivale a guidare lo studente nella modellazione o nella giustificazione delle scelte. È disponibile pubblicamente anche il codice sorgente di una piattaforma di esercizi SQL [@ponzinisqlexercise]. Un esempio di attività didattica correlata è il laboratorio di Guerrini e Ponzini sugli errori frequenti in SQL [@guerrini2026sqlerrors], presentato al convegno ITADINFO 2026. Si tratta di antecedenti utili; non costituiscono prova sperimentale dell'efficacia di un tutor LLM sul percorso completo di progettazione.

---

## Architettura ibrida: controlli formali, esecuzione e dialogo {#sec-approccio-neuro-simbolico}

Socratic-DB propone un'architettura ibrida in cui il modello linguistico non è l'unica fonte di giudizio tecnico. I controlli deterministici operano su proprietà formalizzate; l'esecuzione SQL osserva il comportamento su dati specifici; l'LLM sostiene il dialogo; il docente mantiene le decisioni non automatizzabili. «Ibrida» descrive la ripartizione progettuale dei compiti, non una garanzia generale di correttezza.

**Socratic-DB** propone nello specifico un supporto alla progettazione e all'apprendimento delle basi di dati che combina tre componenti con responsabilità distinte:

1. **Controlli formalizzati**, per verificare proprietà esprimibili in modo deterministico (vincoli strutturali, alcune proprietà dello schema, risultati dell'esecuzione SQL).
2. **Tutor conversazionale basato su LLM**, per porre domande, richiedere motivazioni, proporre controesempi e graduare gli aiuti, senza assumere che il modello rispetti sempre tali vincoli.
3. **Docente**, cui restano il giudizio sulle interpretazioni del dominio, la revisione delle diagnosi non deterministiche e le decisioni valutative.

| Limite | Conseguenza | Scelta progettuale |
| --- | --- | --- |
| Risposte linguistiche non affidabili | L'LLM può formulare affermazioni errate o incoerenti con la diagnosi tecnica | Separare le diagnosi dei controlli deterministici dal testo del tutor; verificare le risposte del tutor |
| Verifica limitata al comportamento osservato | Una query può passare sui dati di prova e fallire altrove | Dati di test progettati per casi significativi; ambito della verifica dichiarato |
| Comportamento dialogico non garantito | Il modello può fornire la soluzione troppo presto o assecondare errori | Livelli di aiuto, registrazione delle interazioni, valutazione di conformità |
| Controlli incompleti o troppo rigidi | Proprietà non formalizzate sfuggono; soluzioni valide possono essere respinte | Documentare l'ambito di ogni controllo; revisione del docente |
| Separazione tra prodotto e apprendimento | Una soluzione corretta non prova comprensione o trasferimento | Valutare prodotto, processo e trasferimento senza tutor |

La tabella descrive rischi e decisioni proposte, non risultati sperimentali già ottenuti. I dettagli di implementazione sono nelle appendici tecniche.

**Componenti attive per pilota** (per non leggere come esistente ciò che è progettato): Pilota 1 = Gem di Gemini in Classroom più disciplina del docente, **senza** controlli deterministici né orchestratore; Pilota 2 = modello locale (Ollama); Pilota 3 = controlli deterministici e sandbox SQLite introdotti gradualmente; Pilota 4 = stack completo. Dove questo capitolo parla di controlli deterministici al presente, si riferisce all'architettura a regime, non al Pilota 1.

---

## Contributo della proposta e questioni aperte {#sec-contributo-questioni-aperte}

Il contributo progettuale che Socratic-DB intende esplorare è l'integrazione, in un unico percorso didattico, di:

- analisi dei requisiti e modellazione concettuale;
- traduzione nello schema relazionale e considerazione dei vincoli;
- implementazione, dati di prova e interrogazione (nei percorsi tecnici);
- dialogo guidato da domande, motivazioni e controesempi;
- controlli deterministici per le sole proprietà formalizzate;
- valutazione dell'apprendimento separata dalla valutazione automatica del prodotto.

Non si sostiene che ciascuna componente sia nuova in assoluto. Il valore distintivo da verificare è l'integrazione, con separazione esplicita tra controllo formale, mediazione linguistica e giudizio del docente. Rispetto ai sistemi centrati sulla query, Socratic-DB include le fasi di analisi e progettazione; rispetto agli strumenti di generazione di esercizi, si concentra sul dialogo relativo al tentativo dello studente; rispetto a un LLM usato senza controlli, prevede verifiche deterministiche; rispetto a un sistema interamente deterministico, usa un modello linguistico per l'interazione in linguaggio naturale.

L'integrazione di questi componenti è una scelta progettuale, non una prova preventiva di efficacia. Le domande di ricerca riguardano l'affidabilità dei controlli, la fedeltà del tutor al comportamento atteso, l'apprendimento autonomo e il trasferimento a problemi nuovi. La sperimentazione dovrà distinguere almeno quattro aspetti:

- **Affidabilità tecnica:** cosa rilevano i controlli, quali falsi positivi o negativi producono.
- **Fedeltà del tutor:** rispetto dei livelli di aiuto, pertinenza delle domande, assenza di soluzioni premature.
- **Apprendimento e trasferimento:** miglioramento nella progettazione autonoma e prova su traccia nuova senza tutor.
- **Fattibilità:** tempi, carico di revisione per il docente, usabilità nel contesto scolastico previsto.

Queste domande richiedono evidenze diverse (casi di test, revisione umana delle risposte, pre/post-test e prova di trasferimento, osservazioni di fattibilità). Un miglioramento osservato in un singolo pilota, in assenza di un confronto adeguato, non basta a dimostrare un nesso causale con il tutor. Il protocollo è descritto nel @sec-protocollo-sperimentazione.

---

## Metodi per valutare l'efficacia di una sperimentazione didattica {#sec-metodi-valutazione}

Anche quando i primi piloti coinvolgono pochi studenti, la sperimentazione può e deve essere condotta con metodo scientifico: le conclusioni, qualitative e quantitative, vanno ancorate a dati espliciti, a strumenti dichiarati e a limiti di generalizzazione chiari.

Nella ricerca educativa, Creswell offre un quadro consolidato per pianificare, condurre e valutare studi quantitativi, qualitativi e a metodi misti [@creswell2012educational]. Shadish, Cook e Campbell forniscono il riferimento classico sui disegni sperimentali e quasi-sperimentali e sulla validità delle inferenze causali in contesti non di laboratorio [@shadish2002experimental]. In assenza di randomizzazione completa — frequente nella scuola per vincoli etici e organizzativi — restano disponibili disegni intra-soggetto (pre-test / post-test / trasferimento), confronti descrittivi con classi parallele e analisi di processo, a patto di dichiarare cosa si può e non si può inferire.

Per gli **studi pilota di fattibilità**, la letteratura sui *mixed methods* raccomanda di integrare deliberatamente dati quantitativi e qualitativi per esaminare accettabilità, fattibilità operativa e prime indicazioni di effetto, preparando eventuali sperimentazioni di scala maggiore [@aschbrenner2022mixed]. L'integrazione non è la somma di due report separati: richiede allineamento delle fonti, analisi congiunte e meta-inferenze su cosa il pilota autorizza a concludere.

In un dominio affine, Crichton e Krishnamurthi mostrano che quiz concettuali sul *perché* di un comportamento discriminano meglio degli esiti binari [@crichton2024profiling]: un sostegno metodologico, in contesto distinto, a misurare motivazioni e trasferimento e non solo il prodotto.

Per Socratic-DB ciò si traduce in scelte già previste nel protocollo:

- **Quantitativo:** pre-test, post-test e prova di trasferimento con rubrica condivisa; indicatori di processo (livelli di aiuto, iterazioni); soglie sulla fuga della soluzione; stime di carico docente.
- **Qualitativo:** trascrizioni dei dialoghi, note di osservazione, questionari aperti di esperienza e gradimento, revisione in cieco tra docenti.
- **Integrazione:** confrontare esiti di prestazione con la tenuta maieutica del tutor e con la sostenibilità operativa; non presentare un miglioramento su un piccolo campione come prova causale definitiva, ma come evidenza situata e replicabile.

La popolazione ridotta del primo pilota (cinque studenti) non autorizza generalizzazioni ampie; autorizza invece a misurare con rigore fattibilità, accettabilità e segnali di apprendimento, e a documentare in modo trasparente i dati su cui poggiano le conclusioni.

---

## Sintesi delle aree ancora aperte nella letteratura {#sec-sintesi-lacune}

Rispetto al profilo di Socratic-DB, la letteratura consultata risulta:

- **solida** su ITS e CBM per SQL, su errori e misconcezioni SQL, su opportunità e rischi degli LLM nella programmazione introduttiva;
- **in rapida crescita** sulle conseguenze dell'IA generativa senza vincoli (*learning penalty*, *metacognitive laziness*, riduzione della persistenza e della disponibilità a sospendere il giudizio) e, in parallelo, su tutor AI progettati secondo principi pedagogici espliciti;
- **in evoluzione** sull'*assistance dilemma* per tutor LLM (Eduardo: trasferimento prossimo (*near transfer*) mascherato e barriere anti-consegna della soluzione in matematica; da non confondere con la prova di trasferimento su carta di Socratic-DB) [@macina2026eduardo], ancora da verificare su progettazione di basi di dati e su studenti reali in secondaria;
- **ancora limitata** su tutor socratici basati su LLM per la *progettazione completa* di basi di dati (dall'analisi dei requisiti allo schema e alle query) nella scuola secondaria; sul piano della pratica ingegneristica, invece, il comportamento maieutico risulta già codificato in skill riusabili anche fuori dalla scuola (Jane Street, @sec-jane-street-socratic-tutor), il che documenta la fattibilità formale del disegno ma non la sua efficacia con studenti;
- **poco collegata**, nel dominio delle basi di dati, alla letteratura di psicologia cognitiva su *cognitive offloading*, *self-explanation* e carico cognitivo, e agli studi HCI su trasparenza dell'aiuto e metacognizione.

Le evidenze recenti [@bastani2025guardrails; @stromberg2026penalty; @fan2025metacognitive; @liu2026persistence; @marcoccia2026idontknow; @lehmann2025classroom; @prather2024widening] rafforzano la scelta di vincoli al tutor, livelli di aiuto e prova di trasferimento senza dispositivi; @kestin2025aitutoring indica che un tutor *ben progettato* può superare anche forme di *active learning* in aula. Restano da verificare, nel dominio specifico delle basi di dati e nel contesto italiano della secondaria, tenuta maieutica, trasferimento e sostenibilità per il docente. Queste lacune motivano la sperimentazione empirica descritta nel protocollo e orientano le scelte di misura (processo, fuga della soluzione, trasferimento senza dispositivi), in continuità concettuale con l'idea di valutare ciò che lo studente sa fare *senza* il tutor.

---

## Quadro normativo (rinvio) {#sec-quadro-normativo-scuola}

L'uso di strumenti di IA in contesti scolastici richiede la valutazione del trattamento dei dati personali e delle finalità del sistema, in coerenza con il GDPR [@gdpr2016] e con il regolamento europeo sull'IA [@eu_ai_act_2024]. In Socratic-DB la scelta progettuale è che il sistema non assegni voti né sostituisca il docente nelle decisioni valutative. L'approfondimento operativo (base giuridica, consenso, DPO, misure di sicurezza, classificazione del sistema rispetto all'AI Act) è trattato nel capitolo sulla normativa e sicurezza.

---
