# Crear llave json 


# SE HACE UNA SOLA VEZ, SI YA EXISTE NO SE VUELVE A CREAR
# Ejecuta donde quieras, pero mejor todo desde la carpeta
# Crear un bucket de GCS para almacenar el estado de Terraform
gcloud storage buckets create gs://ericbigquery-tfstate --location=US

# Crear una cuenta de servicio para CI/CD 
gcloud iam service-accounts create bq-cicd-sa --display-name="BigQuery CI-CD Service Account"

# Permiso para gestionar BigQuery
gcloud projects add-iam-policy-binding ericbigquery --member="serviceAccount:bq-cicd-sa@ericbigquery.iam.gserviceaccount.com" --role="roles/bigquery.admin"

# Permiso para gestionar el estado en el bucket de GCS
gcloud projects add-iam-policy-binding ericbigquery --member="serviceAccount:bq-cicd-sa@ericbigquery.iam.gserviceaccount.com" --role="roles/storage.admin"

# SE HACE CADA 3 MESES POR BUENAS PRÁCTICAS DE SEGURIDAD
# Ejecuta en la carpeta del laboratorio
# Crear una clave para la cuenta de servicio
gcloud iam service-accounts keys create sa-key.json --iam-account=bq-cicd-sa@ericbigquery.iam.gserviceaccount.com
# Si bloquea la creación del jason
gcloud resource-manager org-policies disable-enforce constraints/iam.disableServiceAccountKeyCreation --project=ericbigquery
# Sí aun la bloquea, desactiva la politica iam **iam.disableServiceAccountKeyCreation** en GCP.
# es una regla de seguridad y gobernanza de Google Cloud diseñada para 
#**bloquear la creación de claves privadas en formato JSON** en las cuentas de servicio.