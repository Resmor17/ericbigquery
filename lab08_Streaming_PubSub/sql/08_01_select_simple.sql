/* No funcionaron los comandos por que la interfaz de powershell en Vscode maneja diferente
las comillas, entonces, la inserción de registros los hicimos mediante esta consulta sql*/
INSERT INTO `lab08_dataset.realtime_events` 
(event_id, event_type, user_id, timestamp) 
VALUES ('E103', 'purchase', 'U402', CURRENT_TIMESTAMP());

select *
from `lab08_dataset.realtime_events`
 

 