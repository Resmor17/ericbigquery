import sys
from google.cloud import bigquery
import pandas as pd
import os
# Para manejar errores de la API de Google
from google.api_core.exceptions import GoogleAPIError, NotFound, Forbidden, BadRequest 

def run_bigquery_pipeline():
    
    """ 
    Ejecuta una consulta SQL en BigQuery sobre un dataset público, 
    descarga los resultados a un DataFrame de Pandas usando PyArrow 
    y exporta la información a un archivo CSV local. """
    
    print("Inicializando el cliente de BigQuery...")
    
    # Autenticación y creación del cliente
    try:
        client = bigquery.Client()
    except Exception as e:
        print(f"Error al inicializar el cliente de BigQuery: {e}")
        sys.exit(1)

    # Consulta SQL estándar sobre el dataset público de bicicletas de Londres
    query = """
        SELECT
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
    """

    print("Ejecutando la consulta en BigQuery...")

    try:
        # Se envía la consulta a GCP
        query_job = client.query(query)
        results = query_job.result()  
        print("Consulta ejecutada con éxito")

        print("Convirtiendo resultados a DataFrame...")
        df = results.to_dataframe()

        print("Muestra de 5 registros del DataFrame resultante:")
        print(df.head())
        print(f"Estadísticos")
        print(df.describe())

        # Guardar df en bigquery
        # Definir el dataset y la tabla de destino en BigQuery
        dataset_id = "ericbigquery.lab11_dataset"
        table_id = f"{dataset_id}.london_bicycles_df"
        # Crear el dataset en GCP si aún no existe 
        dataset = bigquery.Dataset(dataset_id) 
        dataset.location = "US" # Misma ubicación geográfica que la fuente pública 
        dataset = client.create_dataset(dataset, exists_ok=True) 
        print(f"📁 Dataset '{dataset_id}' listo en BigQuery.")
        # 3. Configurar e iniciar la carga desde el DataFrame 
        job_config = bigquery.LoadJobConfig( 
            # WRITE_TRUNCATE sobrescribe la tabla si ya existe; usa WRITE_APPEND para sumar filas 
            write_disposition="WRITE_TRUNCATE" ) 
        print(f"🚀 Subiendo DataFrame a la tabla '{table_id}'...") 
        job = client.load_table_from_dataframe(df, table_id, job_config=job_config) 
        job.result() # Espera a que complete el trabajo de carga en GCP 
        print(f"✅ ¡Éxito! Se cargaron {job.output_rows} filas en la tabla '{table_id}'.")

        # Exportar a csv local, genera la carpeta output si no existe
        output_dir = "output"
        os.makedirs(output_dir, exist_ok=True)
        output_file_path = os.path.join(output_dir, "london_bicycles_data.csv")
        df.to_csv(output_file_path, index=False)
        print(f"Datos exportados a {output_file_path}")
    
    # Manejo de errores
    except GoogleAPIError as e:
        print(f"Error en la API de BigQuery al ejecutar la consulta: {e}")
    except NotFound as e:
        print(f"Recurso / tabla no encontrado: {e}")
    except Forbidden as e:
        print(f"Acceso denegado: {e}")
    except BadRequest as e:
        print(f"Error de sintaxis en la consulta: {e}")

    except Exception as a:
        print(f"Error de python: {a}")
    except PermissionError as e:
        print(f"Error de permisos al escribir el archivo CSV: {e}")

if __name__ == "__main__":
    run_bigquery_pipeline()