# Methodology

## Pipeline
1. Load the five CSV source files into Hive tables.
2. Create `avg_mileage` by averaging `mpg` by truck.
3. Create `driver_mileage` by summing `miles` by driver.
4. In Pig, load `geolocation`, exclude rows where `event = 'normal'`, and count abnormal events by driver.
5. Join each driver's abnormal-event count to their total mileage.
6. Calculate risk factor as abnormal events / total miles × 1,000,000.
7. Store the result in Hive's `riskfactor` table.
8. Refresh Impala metadata before querying from Impala or connecting a BI tool.

## Alert threshold
The supplied SQL comments document a threshold of 7.0 or higher. Treat this as a review flag, not a definitive assessment of a driver's safety.

## Validation
CSV row counts were inspected from the supplied files:
- drivers: 25
- trucks: 20
- driver-truck assignments: 25
- geolocation: 8,000
- truck mileage: 1,350

The documented expected risk-factor output is included in comments in `sql/ant_risk_factor.sql`; it is not presented here as independently captured execution output.
