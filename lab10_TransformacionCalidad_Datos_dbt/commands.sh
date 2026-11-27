# 0 Creamos los .tf con la arquitectura medallion

# 1 Colocate en la carpeta ericbigquery
# 1.1 Crea entorno virtual de python ya en la carpeta dbt_project
python -m venv venv
# 1.2 Activa el entorno virtual
.\venv\Scripts\Activate.ps1
# source venv/bin/activate
# 1.3 Instala dbt y el adaptador de BigQuery, al ejecutarlo después de activar el entorno virtual,
# dbt se instalará en el entorno virtual y no en el sistema global de Python.
pip install dbt-bigquery
# Si se bloquea, usa el comando python
python -m pip install dbt-bigquery
# 1.4 Ve a la carpta dbt_project
python -m dbt.cli.main --version # Ver que se instaló correctamente el dbt
dbt --version

# En la carpeta del proyecto, lab10_TransformacionCalidad_Datos_dbt
# 1.5 Crea la carpeta y el proyecto dbt - Con sus carpetas y archivos iniciales
python -m dbt.cli.main init dbt_project

# 1.6 Ingresa tus credenciales, puede ser donde sea, pero si no, hazlo sobre ericbigquery
gcloud auth application-default login

# 1.7 Crea el profiles.yml
New-Item -ItemType Directory -Path "$env:USERPROFILE\.dbt" -Force
code "$env:USERPROFILE\.dbt\profiles.yml"


# 2 Ejecutas el terraform init, plan y auto approve
# 2.1 Lo ejecuté en bigquery para llenar la base raw_orders
INSERT INTO `lab10_bronze_dataset.raw_orders` (order_id, customer_id, order_date, amount, status)
VALUES
(1, 'C101', '2026-08-01', 120.50, 'completed'),
(2, 'C102', '2026-08-01', 45.00, 'completed'),
(3, 'C101', '2026-08-02', -10.00, 'returned'),
(4, 'C103', '2026-08-02', 15.90, 'completed'),
(5, 'C102', '2026-08-02', 60.00, 'pending'),
(6, 'C101', '2026-08-03', 210.00, 'completed');
# 2.2 Lo ejecuté en bigquery para llenar la base raw_customers
INSERT INTO `lab10_bronze_dataset.raw_customers` (customer_id, email, country, created_at) 
VALUES 
('C101', 'juan.perez@email.com', 'MX', '2024-05-01'), 
('C102', 'maria.lopez@email.com', 'CO', '2024-06-15'), 
('C103', 'carlos.gomez@email.com', 'AR', '2024-07-20');

# 2.3 Ejecuta el debug para verificar la conexión con BigQuery
python -m dbt.cli.main debug

# Crear el schema.yml, los códigos sql y Ejecutar los modelos dbt para crear las tablas en BigQuery
python -m dbt.cli.main run --select staging
python -m dbt.cli.main run --select marts

# Ejecutar pruebas genericas - Los logs están en la carpeta target
python -m dbt.cli.main test