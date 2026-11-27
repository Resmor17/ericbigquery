# Insertar registros directo en el comando de gcloud pubsub topics publish
gcloud pubsub topics publish realtime-topic --message '{"event_id":"E103","event_type":"purchase","user_id":"U301","timestamp":"2026-03-01T12:05:00Z"}'
gcloud pubsub topics publish realtime-topic --message '{"event_id": "E104", "event_type": "click", "user_id": "U404", "timestamp": "2026-03-01T12:00:00Z"}'
# Insertar registros desde un archivo JSONL
Get-Content ..\data\events.jsonl | ForEach-Object { $msg = $_.Replace('"', '\"'); gcloud pubsub topics publish realtime-topic --message "$msg" }
