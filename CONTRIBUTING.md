# Contribuire a Socratic-DB

## Flusso di lavoro

- Mai push diretto su `main`. Si lavora su branch e pull request.
- Ogni modifica ai testi segue la Guida alla revisione
  (`workspace/socratic-db/GUIDA-REVISIONE.md` non è nel repository; la
  versione di riferimento è quella condivisa con i revisori) e la checklist
  dei principi P1–P9.
- Non inventare dati, campioni, versioni o architetture: se un'informazione
  manca, segnalare la lacuna invece di colmarla.

## Cosa non va committato

- Dati personali reali di studenti.
- Materiali d'esame integrali o con diritti non verificati (vedere
  `tracce/`, `stato_diritti: da_verificare`).
- Output generati (`dist/`, `docs/_book/`, `docs/_generated/`): si
  rigenerano con `make` dagli sorgenti.

## Build

```sh
make html
make pdf
make md
```
