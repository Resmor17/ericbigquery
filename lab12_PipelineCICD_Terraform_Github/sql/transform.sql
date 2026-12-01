CREATE OR REPLACE TABLE `lab12_dataset.resumen_cycle_stations` 
    AS SELECT 
        station_id,
        name, 
        status, 
        location,
        address 
    FROM `bigquery-public-data.austin_bikeshare.bikeshare_stations` 
    WHERE status = 'active' 
    LIMIT 50;