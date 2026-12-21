# The Skool – SQL analysis of MYH application decisions 2025

This project uses SQL (DuckDB) to analyse which applications for Yrkeshögskola (YH) programs were approved or rejected by MYH (Myndigheten för yrkeshögskolan) in the 2025 application round. The goal is to help the education provider **The Skool** make data-driven decisions about where and what to apply for.

## Data

- Source: MYH, *Resultat ansökningsomgång 2025*
- File: `data/resultat_2025.xlsx`
- Table used: **Tabell 3** (applications for YH programs, one row per application)
- Size: 1184 applications, 28 columns, 14 education areas

## Project structure

```
the_skool_.../
├── data/
│   └── resultat_2025.xlsx      # raw data from MYH
├── sql/
│   ├── ingest.sql              # loads Tabell 3 into DuckDB
│   ├── uppgift_1.sql           # task 1: basic EDA
│   └── uppgift_2.sql           # task 2: data-driven questions
├── assets/                     # screenshots used in this README
├── requirements.txt
├── .gitignore
└── README.md
```

## How to run

Requires Python 3 and the DuckDB CLI. Commands are for Git Bash on Windows.

```bash
python -m venv .venv
source .venv/Scripts/activate
pip install -r requirements.txt

duckdb resultat.duckdb < sql/ingest.sql
duckdb -ui resultat.duckdb
```

The database file (`resultat.duckdb`) is not committed. It is generated from the raw data by `ingest.sql`.

## Loading the data

Tabell 3 starts on row 7 in the Excel sheet (rows 1–6 are title and description). It is loaded with `read_xlsx()`:

```sql
read_xlsx('data/resultat_2025.xlsx',
          sheet = 'Tabell 3',
          range = 'A7:AB',
          stop_at_empty = true)
```

`stop_at_empty = true` is needed. Without it, DuckDB reads all 1 048 576 Excel rows when a range is given, and the table gets over a million empty rows. This was checked with `COUNT(*)` against `COUNT("Utbildningsområde")`.

![Ingest check](assets/ingest_check.png)

## Task 1 – Basic EDA

| # | Question | Main result |
|---|---|---|
| a | Applications per education area | Ekonomi (239), Teknik och tillverkning (221) and Data/IT (220) have the most |
| b | Approved per area | 462 approved in total |
| c | Rejected per area | 721 rejected in total |
| d | Approved per program name in Data/IT | 31 approved Data/IT applications |
| e | Rejected per program name in Data/IT | 189 rejected. Pythonutvecklare inriktning AI, DevOps Engineer and Data Engineer were rejected most (4 each) |
| f | Approved per provider and program name in Data/IT | Nackademin has 7, no other provider more than 2 |
| g | Top 5 counties by approved applications | Stockholm and Västra Götaland share first place (89 each) |
| h | Share of distance and campus programs per area | Data/IT is mostly campus-based (25% distance). Hälso- och sjukvård has the highest distance share among large areas (72%) |
| i | Number of programs with the word AI | 37 unique program names (48 applications) |

![Task 1 example](assets/uppgift_1.png)

### Data quality notes

- **Beslut** has three values: `Beviljad` (462), `Avslag` (721) and `Återkallad` (1). Approved + rejected = 1183, the missing one is the withdrawn application.
- **Whitespace and case:** some program names exist in two versions, for example `IT-Säkerhetsspecialist` / `IT-säkerhetsspecialist` and names with a trailing space. `TRIM()` is used where unique names are counted.
- **"Flera kommuner"** is used in the `Län` column for programs in several municipalities. It is not a real county and is excluded in 1g. Those 103 approved applications are therefore not counted in any county.
- **1i:** `ILIKE '%AI%'` gives false matches (Sust*ai*nable, Ch*ai*n, M*ai*ntenance). A regex with word boundaries, `\bAI\b`, is used instead.

## Task 2 – Data-driven decisions

### 2.1 Top 3 competitors per education area (window function)

`RANK() OVER (PARTITION BY "Utbildningsområde" ORDER BY ...)` ranks providers inside each area, and `QUALIFY` keeps the top 3. `RANK` is used so providers with the same number of approvals are not removed at random.

**Finding:** Data/IT has one clear leader (Nackademin, 7 approved) and six providers sharing second place with 2 each. Almost all top providers in Data/IT are private. In Lantbruk, 19 providers share the top 3, which shows a very spread-out market.

![Task 2.1](assets/uppgift_2_1.png)

### 2.2 Counties with Data/IT applications but zero approvals (set operation)

`EXCEPT` takes counties where Data/IT was applied for and removes counties where Data/IT was approved.

**Finding:** 9 counties had Data/IT applications but not one approval (20 applications in total). Örebro had the most attempts: 5 applications from 3 different providers. For The Skool these counties are either hard markets or untested ones.

![Task 2.2](assets/uppgift_2_2.png)

### 2.3 Does "AI" in the program name help? (regex)

`regexp_matches(Utbildningsnamn, '\bAI\b')` inside `FILTER` compares AI applications with the overall approval rate in each area.

**Finding:** in every area, AI applications were approved less often than the area average. In Data/IT, 1 of 30 AI applications was approved (3.3%), compared to 14.1% for all Data/IT applications. Putting "AI" in the name did not seem to help in 2025.

![Task 2.3](assets/uppgift_2_3.png)

## Key takeaways for The Skool

1. **Data/IT is hard to get approved.** Only 31 of 220 applications (14.1%) were approved, the lowest rate of the large areas.
2. **AI in the name is not an advantage.** AI applications had a lower approval rate than average in every area.
3. **The Data/IT market has one dominant player** (Nackademin) and many small ones.
4. **Some counties have no approved Data/IT programs at all.** They are worth investigating before applying there.

## Limitations

- Only one application round (2025), so no trends over time can be shown.
- Many numbers are small, so results show signals, not proof.
- Providers are counted per administrative unit, not per company group (for example IT-Högskolan Stockholm AB and IT-Högskolan Sverige AB count as two).

## LLM usage

An LLM (Claude) was used as a sounding board and for smaller parts:

- explaining concepts (GROUP BY, window functions, set operations, regex) and debugging errors
- the outer query in 2.2 and the query structure in 2.3
- drafting the comments in `uppgift_2.sql` and this README

All code has been run, checked against control numbers and reviewed by me.
