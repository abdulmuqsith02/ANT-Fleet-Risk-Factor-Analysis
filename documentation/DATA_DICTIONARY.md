# Data Dictionary

Column definitions are based on the headers in the supplied CSV files.

## drivers.csv
| Column | Description |
|---|---|
| driverid | Driver identifier |
| first_name, last_name | Driver name fields |
| certified_date | Certification date as supplied |
| wage_plan | Wage-plan category |

## trucks.csv
| Column | Description |
|---|---|
| truckid | Truck identifier |
| model | Truck make/model label as supplied |
| manufacture_year | Truck manufacture year |

## driver_truck_assignments.csv
| Column | Description |
|---|---|
| driverid | Driver identifier |
| truckid | Assigned truck identifier |
| start_date | Assignment start date |

## geolocation.csv
| Column | Description |
|---|---|
| truckid, driverid | Truck and driver identifiers |
| event | Telematics event label |
| latitude, longitude | Event coordinates |
| city, state | Location labels |
| velocity | Recorded velocity value; unit should be confirmed from source context |
| event_ind, idling_ind | Indicator fields |

## truck_mileage.csv
| Column | Description |
|---|---|
| truckid, driverid | Truck and driver identifiers |
| rdate | Reporting month |
| miles | Mileage value |
| gas | Fuel value; unit should be confirmed from source context |
| mpg | Miles-per-gallon value |
