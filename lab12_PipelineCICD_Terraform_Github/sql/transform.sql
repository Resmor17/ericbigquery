
CREATE OR REPLACE TABLE `lab12_dataset.resumen_cycle_stations` 
    AS SELECT
        name,
        docks_count,
        nbEmptyDocks AS bikes_available,
        latitude,
        longitude
        FROM
            `bigquery-public-data.london_bicycles.cycle_stations`
        WHERE
            docks_count > 30
        ORDER BY
            docks_count DESC
        LIMIT 50;