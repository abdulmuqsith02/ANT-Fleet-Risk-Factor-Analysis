-- ============================================================
-- PIG Script: Populate riskfactor table
-- ============================================================
-- All files reside in: /home/training/project
-- Execute:  pig -useHCatalog -f /home/training/project/risk_factor.pig
-- ============================================================

-- Step 1: Load geolocation events from Hive
a = LOAD 'geolocation' USING
    org.apache.hive.hcatalog.pig.HCatLoader();

-- Step 2: Keep only abnormal events
b = FILTER a BY event != 'normal';

-- Step 3: Project driverid with counter
c = FOREACH b GENERATE driverid, event, (int) '1' AS occurance;

-- Step 4: Group by driver
d = GROUP c BY driverid;

-- Step 5: Sum abnormal events per driver
e = FOREACH d GENERATE group AS driverid, SUM(c.occurance) AS t_occ;

-- Step 6: Load total miles per driver
g = LOAD 'driver_mileage' USING
    org.apache.hive.hcatalog.pig.HCatLoader();

-- Step 7: Join events with miles
h = JOIN e BY driverid, g BY driverid;

-- Step 8: Compute risk = events / totmiles * 1,000,000
final_data = FOREACH h GENERATE
    $0 AS driverid,
    $1 AS events,
    $3 AS totmiles,
    (float) $1 / $3 * 1000000 AS riskfactor;

-- Step 9: Store into riskfactor table
STORE final_data INTO 'riskfactor' USING
    org.apache.hive.hcatalog.pig.HCatStorer();
