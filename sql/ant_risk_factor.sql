-- ============================================================
-- Az National Trucking (ANT) - Fleet Risk Factor Analysis
-- Complete Re-runnable DDL + DML Script (Hadoop / Hive)
-- ============================================================
--
-- Company:   Az National Trucking (ANT)
-- HQ:        City of Industry, California
-- Fleet:     300 trucks, 310 drivers (sample: 20 trucks, 25 drivers)
-- Scope:     14 western US states + BC/Alberta/Baja
-- Threshold: Risk factor >= 7.0 triggers management alert
--
-- STORAGE:   TEXTFILE (compatible with both Hive and Impala)
--
-- ALL FILES RESIDE IN: /home/training/project
--   No subfolders. CSVs, SQL, and PIG script are all in
--   the same directory.
--
-- EXECUTION STEPS:
--   1. From the VM terminal:
--        beeline -u jdbc:hive2://localhost:10000/default -f /home/training/project/ant_risk_factor.sql
--   2. Then run PIG:
--        pig -useHCatalog -f /home/training/project/risk_factor.pig
--   3. Then in Impala shell:
--        INVALIDATE METADATA;
--   4. Connect Tableau via Impala ODBC (port 21050)
-- ============================================================

-- ============================================================
-- SECTION 1: DROP ALL TABLES (safe for re-runs)
-- ============================================================
DROP TABLE IF EXISTS riskfactor;
DROP TABLE IF EXISTS driver_mileage;
DROP TABLE IF EXISTS avg_mileage;
DROP TABLE IF EXISTS geolocation;
DROP TABLE IF EXISTS truck_mileage;
DROP TABLE IF EXISTS driver_truck_assignments;
DROP TABLE IF EXISTS trucks;
DROP TABLE IF EXISTS drivers;

-- ============================================================
-- SECTION 2: CREATE ALL TABLES (DDL)
-- ============================================================

-- 2.1  drivers
CREATE TABLE drivers
(
    driverid           STRING,
    first_name         STRING,
    last_name          STRING,
    certified_date     STRING,
    wage_plan          STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
TBLPROPERTIES ("skip.header.line.count"="1");

-- 2.2  trucks
CREATE TABLE trucks
(
    truckid            STRING,
    model              STRING,
    manufacture_year   INT
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
TBLPROPERTIES ("skip.header.line.count"="1");

-- 2.3  driver_truck_assignments
CREATE TABLE driver_truck_assignments
(
    driverid           STRING,
    truckid            STRING,
    start_date         STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
TBLPROPERTIES ("skip.header.line.count"="1");

-- 2.4  geolocation
CREATE TABLE geolocation
(
    truckid            STRING,
    driverid           STRING,
    event              STRING,
    latitude           DOUBLE,
    longitude          DOUBLE,
    city               STRING,
    state              STRING,
    velocity           BIGINT,
    event_ind          BIGINT,
    idling_ind         BIGINT
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
TBLPROPERTIES ("skip.header.line.count"="1");

-- 2.5  truck_mileage
CREATE TABLE truck_mileage
(
    truckid            STRING,
    driverid           STRING,
    rdate              STRING,
    miles              BIGINT,
    gas                BIGINT,
    mpg                DOUBLE
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
TBLPROPERTIES ("skip.header.line.count"="1");

-- 2.6  riskfactor (populated by PIG script)
CREATE TABLE riskfactor
(
    driverid           STRING,
    events             BIGINT,
    totmiles           BIGINT,
    riskfactor         FLOAT
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;

-- ============================================================
-- SECTION 3: LOAD DATA FROM CSV FILES
-- All CSV files are in: /home/training/project
-- ============================================================

-- 3.1  Load drivers
LOAD DATA LOCAL INPATH '/home/training/project/drivers.csv'
OVERWRITE INTO TABLE drivers;

-- 3.2  Load trucks
LOAD DATA LOCAL INPATH '/home/training/project/trucks.csv'
OVERWRITE INTO TABLE trucks;

-- 3.3  Load driver_truck_assignments
LOAD DATA LOCAL INPATH '/home/training/project/driver_truck_assignments.csv'
OVERWRITE INTO TABLE driver_truck_assignments;

-- 3.4  Load geolocation (8,000 events)
LOAD DATA LOCAL INPATH '/home/training/project/geolocation.csv'
OVERWRITE INTO TABLE geolocation;

-- 3.5  Load truck_mileage (1,350 records)
LOAD DATA LOCAL INPATH '/home/training/project/truck_mileage.csv'
OVERWRITE INTO TABLE truck_mileage;

-- ============================================================
-- SECTION 4: CREATE DERIVED TABLES (CTAS)
-- ============================================================

-- 4.1  avg_mileage
CREATE TABLE avg_mileage AS
SELECT truckid, AVG(mpg) AS avgmpg
FROM   truck_mileage
GROUP BY truckid;

-- 4.2  driver_mileage
CREATE TABLE driver_mileage AS
SELECT driverid, SUM(miles) AS totmiles
FROM   truck_mileage
GROUP BY driverid;

-- ============================================================
-- SECTION 5: PIG SCRIPT REFERENCE
-- ============================================================
-- Run separately after this SQL completes:
--   pig -useHCatalog -f /home/training/project/risk_factor.pig
-- ============================================================

-- ============================================================
-- SECTION 6: IMPALA METADATA SYNC
-- ============================================================
-- After SQL + PIG are done, run in Impala shell:
--   INVALIDATE METADATA;
-- Then connect Tableau via Impala ODBC (port 21050)
-- ============================================================

-- ============================================================
-- SECTION 7: VERIFICATION QUERIES (uncomment to run)
-- ============================================================

-- Row counts:
-- SELECT 'drivers' AS tbl, COUNT(*) AS cnt FROM drivers
-- UNION ALL SELECT 'trucks', COUNT(*) FROM trucks
-- UNION ALL SELECT 'assignments', COUNT(*) FROM driver_truck_assignments
-- UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
-- UNION ALL SELECT 'truck_mileage', COUNT(*) FROM truck_mileage
-- UNION ALL SELECT 'avg_mileage', COUNT(*) FROM avg_mileage
-- UNION ALL SELECT 'driver_mileage', COUNT(*) FROM driver_mileage
-- UNION ALL SELECT 'riskfactor', COUNT(*) FROM riskfactor;

-- Top 10 riskiest drivers:
-- SELECT driverid, COUNT(*) AS abnormal_events
-- FROM geolocation WHERE event != 'normal'
-- GROUP BY driverid ORDER BY abnormal_events DESC LIMIT 10;

-- Event distribution:
-- SELECT event, COUNT(*) AS cnt FROM geolocation
-- WHERE event != 'normal' GROUP BY event ORDER BY cnt DESC;

-- Top 5 cities:
-- SELECT city, COUNT(*) AS cnt FROM geolocation
-- WHERE event != 'normal' GROUP BY city ORDER BY cnt DESC LIMIT 5;

-- Events by truck model:
-- SELECT t.model, g.event, COUNT(*) AS cnt
-- FROM geolocation g JOIN trucks t ON g.truckid = t.truckid
-- WHERE g.event != 'normal' GROUP BY t.model, g.event
-- ORDER BY t.model, cnt DESC;

-- ============================================================
-- SECTION 8: EXPECTED PIG OUTPUT
-- ============================================================
-- risk = events / totmiles * 1,000,000
--
--   Driver  Events    TotMiles  RiskFactor  Status
--   ------  ------    --------  ----------  ------
--      A97      17     540,949       31.43 ** ALERT **
--      A73      13     528,951       24.58 ** ALERT **
--      A39      10     539,618       18.53 ** ALERT **
--      A50       8     552,754       14.47 ** ALERT **
--      A88       6     526,695       11.39 ** ALERT **
--      A54       4     549,146        7.28 ** ALERT **
--      A20       4     551,466        7.25 ** ALERT **
--      A51       3     531,828        5.64
--      A77       3     540,325        5.55
--      A31       3     547,861        5.48
--      A15       2     525,006        3.81
--      A07       2     532,085        3.76
--      A11       2     534,982        3.74
--      A04       2     542,463        3.69
--      A19       2     552,739        3.62
--      A44       1     520,439        1.92
--      A24       1     526,187        1.90
--      A35       1     535,898        1.87
--      A66       1     541,836        1.85
--      A62       1     542,126        1.84
--      A28       1     543,509        1.84
--      A40       1     546,985        1.83
--      A58       1     548,702        1.82
--      A48       1     551,752        1.81
--      A71       1     554,880        1.80
--
-- Drivers above threshold (>= 7.0): 7
-- Drivers below threshold (<  7.0): 18
-- ============================================================