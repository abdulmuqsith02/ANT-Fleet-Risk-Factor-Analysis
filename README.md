# ANT Fleet Risk Factor Analysis

**Big Data Analytics | Hadoop, Apache Hive, Apache Pig, Impala, SQL**

An academic group project exploring driver safety risk in a sample trucking fleet. The project uses GPS/telematics events and monthly mileage to calculate a driver-level risk factor and identify drivers for management review.

> **Repository scope:** This repository contains the five source CSV datasets, the Hive SQL script, the Apache Pig script, and the supplied execution guide. It does **not** contain a saved Power BI `.pbix` report, dashboard screenshots, or independently captured execution logs. The Power BI report is therefore not included or claimed as a deliverable here.

## Business problem

Fleet managers need a repeatable way to identify drivers with a higher frequency of abnormal driving events relative to the miles they drive. This project calculates a normalized risk score so drivers can be prioritized for review.

## Data included

| File | Description | Records |
|---|---|---:|
| `data/drivers.csv` | Driver attributes | 25 |
| `data/trucks.csv` | Truck attributes | 20 |
| `data/driver_truck_assignments.csv` | Driver-to-truck assignments | 25 |
| `data/geolocation.csv` | GPS/telematics events | 8,000 |
| `data/truck_mileage.csv` | Monthly mileage and fuel metrics | 1,350 |

The supplied data contains 8,000 telematics records: 7,909 normal events and 91 non-normal events. The non-normal categories are unsafe tail distance (35), overspeed (23), unsafe following distance (23), and lane departure (10).

## Technology and workflow

- **Apache Hive:** creates and loads the source and derived tables.
- **Apache Pig:** filters abnormal events, aggregates events by driver, joins the event counts to driver mileage, and writes risk scores.
- **Apache Impala:** refreshes metadata so downstream BI tools can query Hive tables.
- **Power BI:** the execution guide describes connecting to Impala and creating a model/relationships. A `.pbix` file was not available in the project materials supplied for this repository.

```mermaid
flowchart TD
    A[CSV source data] --> B[HDFS / Cloudera VM]
    B --> C[Apache Hive tables]
    C --> D[Apache Pig risk calculation]
    D --> E[Hive riskfactor table]
    E --> F[Apache Impala metadata refresh]
    F --> G[Power BI connection described in guide]
```

## Risk factor methodology

The Pig script implements:

\[
\\text{Risk Factor} = \\frac{\\text{Abnormal Events}}{\\text{Total Miles}} \\times 1{,}000{,}000
\]

A score of **7.0 or higher** is the documented management-alert threshold. The SQL file documents expected example output, including seven drivers at or above the threshold. These are **expected/reference results from the supplied script documentation**, not results independently verified from a recorded project run.

## Repository structure

```text
ANT-Fleet-Risk-Factor-Analysis/
├── README.md
├── data/
│   ├── drivers.csv
│   ├── trucks.csv
│   ├── driver_truck_assignments.csv
│   ├── geolocation.csv
│   └── truck_mileage.csv
├── sql/
│   └── ant_risk_factor.sql
├── apache-pig/
│   └── risk_factor.pig
└── documentation/
    ├── ANT_Execution_Instructions_PowerBI.pdf
    ├── DATA_DICTIONARY.md
    ├── METHODOLOGY.md
    └── PROJECT_NOTES.md
```

## How to reproduce

1. Start the Cloudera VM and transfer the `data/` CSV files plus the SQL and Pig scripts to `/home/training/project/`.
2. Run the Hive SQL script from the VM:
   ```bash
   beeline -u jdbc:hive2://localhost:10000/default -f /home/training/project/ant_risk_factor.sql
   ```
   Or, if Beeline is unavailable:
   ```bash
   hive -f /home/training/project/ant_risk_factor.sql
   ```
3. Run the Pig script:
   ```bash
   pig -useHCatalog -f /home/training/project/risk_factor.pig
   ```
4. Refresh Impala metadata:
   ```bash
   impala-shell -q 'INVALIDATE METADATA;'
   ```
5. Verify the tables and risk output in Hive/Impala. The supplied execution guide documents the Power BI connection and relationship-model steps.

**Important:** the SQL script uses absolute paths under `/home/training/project/`. If you choose a different directory, update the `LOAD DATA LOCAL INPATH` paths before running it.

## Limitations and responsible interpretation

- The dataset is a small sample (25 drivers and 20 trucks), not a complete production fleet.
- The risk factor is a frequency-per-million-miles indicator, not proof of unsafe intent or a causal explanation.
- A high score should trigger review and contextual investigation, not automatic disciplinary action.
- The repository does not include a saved Power BI report or run logs, so dashboard visuals and actual execution status cannot be independently demonstrated from the files currently available.

## Project documentation

See [`documentation/`](documentation/) for the data dictionary, methodology, and project notes. The original step-by-step execution guide is also included.

## Academic project

Group project for **6346 – Data Science and Big Data Analytics**, University of Texas at Dallas (as identified in the supplied execution guide).
