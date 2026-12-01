CREATE OR REPLACE TABLE `lab12_dataset.resumen_cycle_stations` AS
SELECT
    id AS station_id,
    CONCAT('Estación Central N° ', CAST(id AS STRING)) AS name,
    'active' AS status,
    CAST(ROUND(20 + RAND() * 30) AS INT64) AS docks_count,
    CURRENT_TIMESTAMP() AS fecha_procesamiento
FROM UNNEST(GENERATE_ARRAY(1, 50)) AS id;