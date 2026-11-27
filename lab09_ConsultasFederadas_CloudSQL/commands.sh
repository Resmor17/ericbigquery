gcloud sql instances describe postgre-lab09-instance --format="value(ipAddresses.ipAddress)"
psql "sslmode=disable host=IP_PUBLICA_CLOUD_SQL dbname=operational_db user=bq_user"