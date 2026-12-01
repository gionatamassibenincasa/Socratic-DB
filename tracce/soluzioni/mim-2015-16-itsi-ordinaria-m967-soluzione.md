## Traccia

La compagnia City2City è una società italiana di recente costituzione che offre collegamenti passeggeri diretti verso varie città europee.
City2City si vuole inserire dinamicamente sul mercato del trasporto passeggeri, offrendo un servizio efficiente e a costi contenuti.
Il suo target sono tutti quei soggetti che non amano spostarsi in aereo, non hanno la possibilità di usare un mezzo proprio e desiderano viaggiare comodamente, trasportando facilmente il proprio bagaglio.

La compagnia, almeno per la fase iniziale di avvio delle attività, ha scelto di offrire collegamenti di andata e di ritorno che partono dalla propria sede operativa, situata in una città di medie dimensioni del centro Italia, e sono diretti ad alcune città europee, raggiungibili in 24 ore di viaggio al massimo.

Si è quindi dotata di un parco di autobus GT (“Gran Turismo”) forniti di differenti livelli di comfort.
La manutenzione degli autobus GT è affidata ad una serie di ditte esterne, e deve essere comunque tenuta sotto attento controllo dalla City2City.
Puntando sulla qualità e sulla sicurezza del servizio offerto, si è scelto che il personale viaggiante sia costituito da un autista principale ed un secondo autista che si alternano alla guida, oltre che da un assistente di viaggio in grado di offrire servizi di cortesia ai passeggeri (es. riviste, frigo bar, noleggio tablet, noleggio videogiochi o film) di cui la City2City periodicamente rifornisce i suoi mezzi.

La compagnia è interessata a fidelizzare i clienti e prevede quindi sistemi di registrazione degli utenti, con tessera virtuale a punti e indagini di mercato di customer satisfaction.
Infine, essa intende offrire sistemi di prenotazione on-line.

Il candidato, fatte le opportune ipotesi aggiuntive:

1. identifichi le principali aree del sistema informativo della compagnia City2City e le soluzioni tecnologiche necessarie alla sua implementazione;
2. concentrandosi poi sulla porzione del sistema informativo che gestisce l’attività di trasporto, sviluppi uno schema concettuale della relativa base di dati, che dovrà prevedere:
   - i collegamenti offerti, registrando per ciascuno la città collegata, il giorno della settimana, l’orario previsto di partenza e di arrivo, se il collegamento è di andata o di ritorno
   - il personale viaggiante, del quale oltre ai dati anagrafici interessa il ruolo ricoperto come sopra descritto
   - il parco di autobus GT, con i dati identificativi di ciascun mezzo, le relative caratteristiche e i dati necessari a gestirne la manutenzione
   - i viaggi effettuati, registrando per ciascuno la data in cui è stato svolto, l’orario effettivo di partenza e di arrivo, il numero dei passeggeri effettivi, l’autobus GT utilizzato e il personale viaggiante impiegato;
3. derivi il corrispondente schema logico relazionale;
4. sviluppi in linguaggio SQL le query per ottenere le seguenti informazioni:
   1) elenco dei viaggi di andata svolti verso una determinata città, in un intervallo di date fornite in input;
   2) per ciascuna città collegata, calcolare la media del tempo di percorrenza dei viaggi di andata effettuati nel mese di agosto dell’anno corrente.

## Soluzione

### Punto 2

#### Analisi del contesto - Glossario di progetto

| Termine | Ruolo | Sinonimo / Omonimo | Termini correlati |
| ------ | ------ | ------ | ------ |
| **Città** | Entità | Destinazione | Collegamento |
| **Collegamento** | Entità |   | Città |
| **Tipo** | Attributo (Enum: {andata, ritorno}) | Tipo di collegamento | Collegamento |
| **Giorno della settimana** | Attributo | - | Collegamento |
| **Orario previsto di partenza** | Attributo | - | Collegamento |
| **Orario previsto di arrivo** | Attributo | - | Collegamento |
| **Autobus GT** | Entità | Mezzo, Gran Turismo | Viaggio, Manutenzione |
| **Livello di comfort** | Attributo | Servizi di cortesia | Autobus GT |
| **Dati identificativi** | Attributi composti | - | Autobus GT |
| **Caratteristiche** | Attributi | - | Autobus GT |
| **Ditta esterna** | Entità | - | Manutenzione, Autobus GT |
| **Manutenzione** | Associazione (con attributi) | - | Autobus GT, Ditta esterna |
| **Personale viaggiante** | Entità | - | Viaggio, Dati anagrafici |
| **Dati anagrafici** | Attributi composti | - | Personale viaggiante |
| **Ruolo** | Associazione |autista principale, secondo autista, assistente di viaggio | Personale viaggiante, Viaggio |
| **Viaggio (effettuato)** | Entità | - | Collegamento, Autobus GT, Personale viaggiante |
| **Data** | Attributo | - | Viaggio |
| **Orario effettivo di partenza** | Attributo | - | Viaggio |
| **Orario effettivo di arrivo** | Attributo | - | Viaggio |
| **Numero dei passeggeri effettivi** | Attributo | - | Viaggio |
| **Cliente** | Entità | Utente | Viaggio |

#### Modello concettuale

```plantuml
@startuml
skinparam linetype ortho
hide circles
hide empty attribute
hide methods

title Modello Concettuale - City2City

entity Collegamento {
    direzione
    giorno_settimana
    orario_partenza
    orario_arrivo
}

note top of Collegamento
    - Direzione: {andata, ritorno} rispetto alla sede operativa
    - Il collegamento definisce la tratta teorica/programmata
    - Durata massima prevista: 24 ore
    - La città collegata non può essere la sede operativa
end note

entity Citta {
    nome
    sede_operativa
}

note bottom of Citta
    - Una sola città ha sede_operativa = 1 (vero)
    - I collegamenti uniscono la sede operativa alle altre città (sede_operativa = 0)
end note

entity Autobus {
    targa
    VIN
    alimentazione
    posti
    livello_comfort
}

note right of Autobus
    - livello_comfort include i servizi di cortesia:
      (riviste, frigo bar, noleggio tablet/film/giochi)
end note

entity Ditta {
    nome
    indirizzo
    telefono
}

entity Manutenzione {
    data
    interventi
    costo
}

entity Personale {
    codiceFiscale
    cognome
    nome
}

entity Viaggio {
    data
    orario_partenza
    orario_arrivo
    numero_passeggeri
}

note bottom of Viaggio
    - Viaggio rappresenta l'esecuzione reale della corsa
    - numero_passeggeri <= Autobus.posti
    - Vincolo di integrità: autista_principale, secondo_autista 
      e assistente devono essere tre persone distinte
end note

Collegamento "0..N" -- "1" Citta : Offrire
Manutenzione "0..N" -- "1" Ditta : Affidare
Manutenzione "0..N" -- "1" Autobus : Effettuare
Viaggio "0..N" -- "1" Collegamento : Realizzare
Viaggio "0..N" -- "1" Autobus : Utilizzare
Viaggio "0..N" -- "1" Personale : autista_principale
Viaggio "0..N" -- "1" Personale : secondo_autista
Viaggio "0..N" -- "1" Personale : assistente

@enduml
```

#### Modello E/R ristrutturato

```plantuml
@startuml
skinparam linetype ortho
hide circles
hide empty attribute
hide methods

title Modello Concettuale Ristrutturato - City2City

entity Collegamento {
    id: INTEGER <<PK>>
    --
    citta_id: INTEGER <<FK>>
    --
    direzione: TEXT
    giorno_settimana: TEXT
    orario_partenza: TEXT
    orario_arrivo: TEXT
}

note top of Collegamento
    - Direzione: {andata, ritorno}
    - giorno_settimana: {lun, mar...}
    - orario_partenza, orario_arrivo: TEXT (formato ISO HH:MM)
    - DIFF(orario_arrivo, orario_partenza) < 24 ore
    - citta_id <> SELECT citta_id FROM Citta WHERE sede_operativa = 1
end note

entity Citta {
    id: INTEGER <<PK>>
    --
    nome: TEXT
    sede_operativa : INTEGER
}

note right of Citta
    - sede_operativa: {0, 1}
    - SUM(sede_operativa) = 1
end note

entity Autobus {
    targa: TEXT <<PK>>
    --
    VIN: TEXT <<UNIQUE>>
    alimentazione: TEXT
    posti: INTEGER
    livello_comfort: TEXT
}

note bottom of Autobus
    - alimentazione: {metano, GPL, Diesel}
    - livello_comfort: include i servizi di cortesia
      (riviste, frigo bar, noleggio tablet/film/giochi)
end note

entity Ditta {
    id: INTEGER <<PK>>
    --
    partitaIVA: TEXT
    nome: TEXT
    indirizzo: TEXT
    telefono: TEXT
}

entity Manutenzione {
    id: INTEGER <<PK>>
    --
    targa: TEXT <<FK>>
    ditta_id: INTEGER <<FK>>
    --
    data: TEXT
    interventi: TEXT
    costo: REAL
}

entity Personale {
    codiceFiscale: TEXT <<PK>>
    --
    cognome: TEXT
    nome: TEXT
}

entity Viaggio {
    id: INTEGER <<PK>>
    --
    collegamento_id: INTEGER <<FK>>
    targa: TEXT <<FK>>
    autista_principale: TEXT <<FK>>
    secondo_autista: TEXT <<FK>>
    assistente: TEXT <<FK>>
    --
    data: TEXT
    orario_partenza: TEXT
    orario_arrivo: TEXT
    numero_passeggeri: INTEGER
}

note top of Viaggio
    - numero_passeggeri <= Autobus.posti
    - Vincolo di integrità: autista_principale, secondo_autista 
      e assistente devono essere tre persone distinte
end note

Collegamento }o--|| Citta
Manutenzione }o--|| Ditta
Manutenzione }o--|| Autobus
Viaggio }o--|| Collegamento
Viaggio }o--|| Autobus
Viaggio }o--|| Personale : autista_principale
Viaggio }o--|| Personale : secondo_autista
Viaggio }o--|| Personale : assistente

@enduml
```

### Relazioni

Per scrivere le relazioni in modo da indicare i vincoli di chiave esterna, dobbiamo seguire un ordine.
Sebbene potremmo seguire un qualunque ordinamento topologico, useremo questo algoritmo per determinare l'ordine di scrittura:

```text
ALGORITMO OrdinamentoTopologicoRelazioni
INPUT:  Insieme T di relazioni/tabelle con i relativi vincoli di Foreign Key (FK)
OUTPUT: Lista ordinata L di relazioni pronta per la generazione DDL SQL

INIZIO
    L <- ListaVuota()
    T_rimanenti <- OrdinaAlfabeticamente(T)

    FINCHÉ T_rimanenti NON È VUOTA FARE
        estratto_in_questo_giro <- FALSO

        PER OGNI relazione R IN T_rimanenti FARE
            ha_dipendenze_esterne_aperte <- FALSO

            // Controllo di tutte le chiavi esterne della relazione R
            PER OGNI chiave_esterna FK IN R.ForeignKeys FARE
                tabella_padre <- FK.TabellaRiferita
                
                // Ignora l'autodipendenza (tabella_padre == R)
                SE tabella_padre != R E tabella_padre NON APPARTIENE A L ALLORA
                    ha_dipendenze_esterne_aperte <- VERO
                    BREAK // R ha almeno una dipendenza non ancora estratta
                FINE SE
            FINE PER

            // Se tutte le tabelle da cui R dipende sono già in L, R può essere estratta
            SE ha_dipendenze_esterne_aperte == FALSO ALLORA
                InserisciInCoda(L, R)
                Rimuovi(T_rimanenti, R)
                estratto_in_questo_giro <- VERO
                BREAK // Riavvia la scansione sulla lista T_rimanenti aggiornata
            FINE SE
        FINE PER

        // Se in un intero ciclo non è stata estratta alcuna relazione, esiste un ciclo
        SE estratto_in_questo_giro == FALSO ALLORA
            SEGNALA ERRORE "Rilevata dipendenza circolare insolubile tra le tabelle in T_rimanenti"
            INTERROMPERE
        FINE SE
    FINE FINCHÉ

    RESTITUISCI L
FINE
```

- Autobus (**targa**, VIN, alimentazione, posti, livello_comfort)
- Citta (**id**, nome, sede_operativa)
- Ditta (**id**, partitaIVA, nome, indirizzo, telefono)
- Personale (**codiceFiscale**, cognome, nome)
- Collegamento (**id**, _citta_id_, direzione, giorno_settimana, orario_partenza, orario_arrivo)
- Manutenzione (**id**, _targa_, _ditta\_id_, data, interventi, costo)
- Viaggio (**id**, _collegamento\_id_, _targa_, _autista\_principale_, _secondo\_autista_, _assistente_, data, orario_partenza, orario_arrivo, numero_passeggeri)

### DDL - CREATE TABLE

```sql
PRAGMA foreign_keys = ON;

CREATE TABLE Autobus (
    targa TEXT PRIMARY KEY,
    VIN TEXT UNIQUE,
    alimentazione TEXT CHECK (alimentazione IN ('metano', 'GPL', 'Diesel')),
    posti INTEGER NOT NULL CHECK (posti BETWEEN 8 AND 54),
    livello_comfort TEXT
);

CREATE TABLE Citta (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL UNIQUE,
    sede_operativa INTEGER NOT NULL DEFAULT 0 CHECK (sede_operativa IN (0, 1))
);

CREATE TABLE Ditta (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    partitaIVA TEXT UNIQUE,
    nome TEXT NOT NULL,
    indirizzo TEXT,
    telefono TEXT
);

CREATE TABLE Personale (
    codiceFiscale TEXT PRIMARY KEY,
    cognome TEXT NOT NULL,
    nome TEXT NOT NULL
);

CREATE TABLE Collegamento (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    citta_id INTEGER NOT NULL,
    direzione TEXT NOT NULL CHECK (direzione IN ('andata', 'ritorno')),
    giorno_settimana TEXT NOT NULL CHECK (giorno_settimana IN ('lun', 'mar', 'mer', 'gio', 'ven', 'sab', 'dom')),
    orario_partenza TEXT NOT NULL,
    orario_arrivo TEXT NOT NULL,
    FOREIGN KEY (citta_id) REFERENCES Citta(id)
);

CREATE TABLE Manutenzione (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    targa TEXT NOT NULL,
    ditta_id INTEGER NOT NULL,
    data TEXT NOT NULL,
    interventi TEXT NOT NULL,
    costo REAL CHECK (costo >= 0),
    FOREIGN KEY (targa) REFERENCES Autobus(targa),
    FOREIGN KEY (ditta_id) REFERENCES Ditta(id)
);

CREATE TABLE Viaggio (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    collegamento_id INTEGER NOT NULL,
    targa TEXT NOT NULL,
    autista_principale TEXT NOT NULL,
    secondo_autista TEXT NOT NULL,
    assistente TEXT NOT NULL,
    data TEXT NOT NULL,
    orario_partenza TEXT NOT NULL,
    orario_arrivo TEXT NOT NULL,
    numero_passeggeri INTEGER NOT NULL CHECK (numero_passeggeri >= 0),
    FOREIGN KEY (collegamento_id) REFERENCES Collegamento(id),
    FOREIGN KEY (targa) REFERENCES Autobus(targa),
    FOREIGN KEY (autista_principale) REFERENCES Personale(codiceFiscale),
    FOREIGN KEY (secondo_autista) REFERENCES Personale(codiceFiscale),
    FOREIGN KEY (assistente) REFERENCES Personale(codiceFiscale),
    CHECK (
        autista_principale <> secondo_autista AND
        autista_principale <> assistente AND
        secondo_autista <> assistente
    )
);

-- Trigger per impedire collegamenti verso/da la sede operativa
CREATE TRIGGER check_citta_collegamento_insert
BEFORE INSERT ON Collegamento
FOR EACH ROW
WHEN (SELECT sede_operativa FROM Citta WHERE id = NEW.citta_id) = 1
BEGIN
    SELECT RAISE(ABORT, 'Errore: la città collegata non può essere la sede operativa.');
END;

CREATE TRIGGER check_citta_collegamento_update
BEFORE UPDATE OF citta_id ON Collegamento
FOR EACH ROW
WHEN (SELECT sede_operativa FROM Citta WHERE id = NEW.citta_id) = 1
BEGIN
    SELECT RAISE(ABORT, 'Errore: la città collegata non può essere la sede operativa.');
END;

-- Trigger per vincolo capienza autobus
CREATE TRIGGER controllo_posti_insert
BEFORE INSERT ON Viaggio
FOR EACH ROW
WHEN NEW.numero_passeggeri > (SELECT posti FROM Autobus WHERE targa = NEW.targa)
BEGIN
    SELECT RAISE(ABORT, 'Capienza autobus superata');
END;

CREATE TRIGGER controllo_posti_update
BEFORE UPDATE OF numero_passeggeri, targa ON Viaggio
FOR EACH ROW
WHEN NEW.numero_passeggeri > (SELECT posti FROM Autobus WHERE targa = NEW.targa)
BEGIN
    SELECT RAISE(ABORT, 'Capienza autobus superata');
END;
```

### DML

```sql
BEGIN TRANSACTION;
-- 1. Citta (1 sede operativa + 3 destinazioni, di cui una senza viaggi)
INSERT INTO Citta (id, nome, sede_operativa) VALUES
(1, 'Ancona', 1),
(2, 'Parigi', 0),
(3, 'Vienna', 0),
(4, 'Madrid', 0);

-- 2. Autobus (2 mezzi, incluso uno con VIN NULL)
INSERT INTO Autobus (targa, VIN, alimentazione, posti, livello_comfort) VALUES
('AA123BB', 'ZFA25000001234567', 'Diesel', 50, 'Gran Lusso: Wi-Fi, frigo bar, tablet'),
('CC456DD', NULL, 'metano', 30, 'Comfort Standard: riviste e presa USB');

-- 3. Ditta & Manutenzione
INSERT INTO Ditta (id, partitaIVA, nome, indirizzo, telefono) VALUES
(1, '01234567890', 'Officina Europea Srl', 'Via Industriale 12, Ancona', '071123456');

INSERT INTO Manutenzione (targa, ditta_id, data, interventi, costo) VALUES
('AA123BB', 1, '2026-07-15', 'Tagliando completo e controllo freni', 850.50);

-- 4. Personale (4 dipendenti, di cui 1 mai impiegato in viaggi)
INSERT INTO Personale (codiceFiscale, cognome, nome) VALUES
('RSSMRA80A01H501U', 'Rossi', 'Marco'),
('BNCGNN85B12F205K', 'Bianchi', 'Gianni'),
('VRDLCA90C45D612P', 'Verdi', 'Lucia'),
('NRIFBA78D10L219M', 'Neri', 'Fabio');

-- 5. Collegamento (andata/ritorno, incluso un collegamento senza viaggi effettuati)
INSERT INTO Collegamento (id, citta_id, direzione, giorno_settimana, orario_partenza, orario_arrivo) VALUES
(1, 2, 'andata', 'ven', '20:00', '10:30'),
(2, 2, 'ritorno', 'dom', '18:00', '08:30'),
(3, 3, 'andata', 'sab', '07:00', '17:30'),
(4, 4, 'andata', 'lun', '06:00', '23:30');

-- 6. Viaggio (casi limite: agosto vs settembre, NULL su equipaggio opzionale, traversata mezzanotte)
INSERT INTO Viaggio (collegamento_id, targa, autista_principale, secondo_autista, assistente, data, orario_partenza, orario_arrivo, numero_passeggeri) VALUES
(1, 'AA123BB', 'RSSMRA80A01H501U', 'BNCGNN85B12F205K', 'VRDLCA90C45D612P', '2026-08-07', '20:15', '10:45', 45),
(1, 'AA123BB', 'RSSMRA80A01H501U', 'BNCGNN85B12F205K', NULL,               '2026-08-21', '20:00', '10:00', 48),
(2, 'AA123BB', 'BNCGNN85B12F205K', 'RSSMRA80A01H501U', 'VRDLCA90C45D612P', '2026-08-23', '18:05', '08:35', 42),
(3, 'CC456DD', 'RSSMRA80A01H501U', NULL,               NULL,               '2026-08-15', '07:10', '17:40', 28),
(1, 'AA123BB', 'RSSMRA80A01H501U', 'BNCGNN85B12F205K', 'VRDLCA90C45D612P', '2026-09-04', '20:00', '10:30', 35);
COMMIT;
```

### Query

#### a

```sql
SELECT V.*
FROM Viaggio AS V
INNER JOIN Collegamento AS Co ON V.collegamento_id = Co.id
INNER JOIN Citta AS Ci ON Co.citta_id = Ci.id
WHERE Ci.nome = ?
  AND Co.direzione = 'andata'
  AND V.data BETWEEN ? AND ?;
```

#### b

```sql
WITH viaggi_agosto (nome, durata_minuti) AS (
    SELECT
        Ci.nome,
        CASE
            WHEN V.id IS NULL THEN NULL
            WHEN V.orario_arrivo >= V.orario_partenza THEN
                (CAST(substr(V.orario_arrivo, 1, 2) AS INTEGER) * 60 + CAST(substr(V.orario_arrivo, 4, 2) AS INTEGER)) -
                (CAST(substr(V.orario_partenza, 1, 2) AS INTEGER) * 60 + CAST(substr(V.orario_partenza, 4, 2) AS INTEGER))
            ELSE
                (CAST(substr(V.orario_arrivo, 1, 2) AS INTEGER) * 60 + CAST(substr(V.orario_arrivo, 4, 2) AS INTEGER)) -
                (CAST(substr(V.orario_partenza, 1, 2) AS INTEGER) * 60 + CAST(substr(V.orario_partenza, 4, 2) AS INTEGER)) + 1440
        END
    FROM Citta AS Ci
    LEFT JOIN Collegamento AS Co
        ON Ci.id = Co.citta_id
        AND Co.direzione = 'andata'
    LEFT JOIN Viaggio AS V
        ON Co.id = V.collegamento_id
        AND strftime('%Y-%m', V.data) = strftime('%Y-08', 'now')
    WHERE Ci.sede_operativa = 0
)
SELECT
    nome AS citta_collegata,
    ROUND(AVG(durata_minuti), 2) AS media_durata_minuti,
    ROUND(AVG(durata_minuti) / 60.0, 2) AS media_durata_ore
FROM viaggi_agosto
GROUP BY nome
ORDER BY nome;
```

---

### Rubrica di Valutazione Integrale sui 6 Criteri

Questa rubrica definisce le linee guida operative per valutare l'elaborato dello studente attraverso tutte le fasi di progettazione.

| Criterio | Descrizione dell'Indicatore | Indicatori di Eccellenza (Soglia Operativa) | Errori/Incoerenze da Evidenziare Socraticamente |
| :--- | :--- | :--- | :--- |
| **1. Correttezza** | Rispetto delle regole formali, sintattiche e semantiche della progettazione concettuale, logica e SQL. | • Corretta identificazione di PK, FK, tipi di dato e vincoli di integrità referenziale.<br>• Rispetto delle Forme Normali (terza forma normale 3NF).<br>• Correttezza sintattica del dialetto SQLite (es. `TEXT` per le date). | • Refusi sintattici o stereotipi errati (`<<F>>` al posto di `<<FK>>`).<br>• PK composte insufficienti a garantire l'unicità temporale.<br>• Mismatch tra i tipi di dato di PK e FK collegate. |
| **2. Completezza** | Copertura totale di tutti i requisiti informativi espliciti ed impliciti previsti dalla traccia ministeriale. | • Presenza di tutte le entità, attributi, ruoli dell'equipaggio e ditte esterne.<br>• Risposta a tutte le query e ai vincoli della traccia.<br>• Esplicitazione dei tipi di dato e di tutte le relazioni. | • Omissione di attributi rilevanti (es. numero posti autobus, ruoli del personale viaggiante).<br>• Mancata risoluzione delle relazioni \\(N:N\\) o delle chiavi esterne nei modelli ristrutturati. |
| **3. Minimalità** | Assenza di ridondanze, duplicazioni di dati, attributi derivabili o sovra-progettazione (over-engineering). | • Schema logico essenziale, senza tabelle ponte superflue o attributi calcolabili memorizzati senza motivazione.<br>• Eliminazione delle ridondanze informative. | • Inserimento di tabelle/entità non richieste dal dominio.<br>• Duplicazione di attributi anagrafici o spaziali tra entità diverse. |
| **4. Pertinenza** | Aderenza stretta ed esclusiva al contesto aziendale descritto e al perimetro della traccia. | • Distinzione concettuale rigorosa tra *Collegamento* (tratta teorica) e *Viaggio* (corsa reale).<br>• Modellizzazione fedele delle specifiche aziendali (es. durata max 24h, 3 membri equipaggio). | • Confusione tra programmazione dei collegamenti ed esecuzione dei singoli viaggi.<br>• Modellizzazioni generiche estranee al contesto aziendale City2City. |
| **5. Intelligibilità** | Chiarezza di fruizione, leggibilità grafica dei diagrammi, pulizia del codice e strutturazione espositiva. | • Diagrammi PlantUML chiari con etichette di ruolo per associazioni multiple.<br>• Formattazione Markdown rigorosa per la Fase 4.<br>• Codice SQL ben formattato e commentato. | • Relazioni grafiche senza etichette di ruolo quando un'entità è collegata più volte alla stessa tabella.<br>• Notazione Markdown non conforme alle specifiche stabilite. |
| **6. Proprietà della Terminologia Tecnica** | Impiego rigoroso dei termini specifici dell'informatica, della modellizzazione ER/UML e dei basi di dati. | • Uso corretto di stereotipi (`<<PK>>`, `<<FK>>`, `<<UNIQUE>>`), notazione Crow's Foot, clausole SQL DDL (`FOREIGN KEY ... REFERENCES ...`) e costrutti aggregati. | • Uso di termini generici ("campo", "file") al posto di termini rigorosi ("attributo", "entità", "relazione", "chiave esterna"). |
