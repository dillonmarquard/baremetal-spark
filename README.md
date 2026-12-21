# baremetal-spark
Deploy and configure a Spark cluster with Nessie and SeaweedFS

## Config
* Spark 4.1.2
* Iceberg 1.12.0 (latest)
* AWS SDK 2.17.131
* Nessie 0.110.2 (latest)
* SeaweedFS 4.59 (latest)

## Requirements
### Local
* Docker (https://www.docker.com/get-started/)
* k3d (https://k3d.io/stable/)

## Setup
```shell
# startup
docker compose up -d
# cleanup
docker compose down -v
```

## Examples
### Spark (Interactive SQL, General Bucket, Nessie)
```shell
docker exec -it spark-driver-1 /opt/spark/bin/spark-sql \
    --master spark://spark-master:7077 \
    --conf spark.jars.packages=org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.12.0,org.apache.iceberg:iceberg-aws-bundle:1.12.0,org.projectnessie.nessie-integrations:nessie-spark-extensions-4.1_2.13:0.110.2 \
    --conf spark.jars.ivy=/tmp/.ivy2 \
    --conf spark.sql.catalogImplementation=in-memory \
    --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions,org.projectnessie.spark.extensions.NessieSparkSessionExtensions \
    --conf spark.sql.catalog.nessie_catalog=org.apache.iceberg.spark.SparkCatalog \
    --conf spark.sql.catalog.nessie_catalog.uri=http://nessie:19120/api/v1 \
    --conf spark.sql.catalog.nessie_catalog.ref=main \
    --conf spark.sql.catalog.nessie_catalog.authentication.type=NONE \
    --conf spark.sql.catalog.nessie_catalog.catalog-impl=org.apache.iceberg.nessie.NessieCatalog \
    --conf spark.sql.catalog.nessie_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
    --conf spark.sql.catalog.nessie_catalog.warehouse=s3://general-bucket \
    --conf spark.sql.catalog.nessie_catalog.s3.endpoint=http://seaweed:8333 \
    --conf spark.sql.catalog.nessie_catalog.rest.auth.type=oauth2 \
    --conf spark.sql.catalog.nessie_catalog.oauth2-server-uri=http://seaweed:8181/v1/oauth/tokens \
    --conf spark.sql.catalog.nessie_catalog.s3.path-style-access=true \
    --conf spark.sql.catalog.nessie_catalog.s3.remote-signing-enabled=false \
    --conf spark.sql.catalog.nessie_catalog.s3.signer.type=false \
    --conf spark.sql.catalog.nessie_catalog.rest-metrics-reporting-enabled=false \
    --conf spark.sql.catalog.nessie_catalog.credential=admin:secret \
    --conf spark.sql.catalog.nessie_catalog.s3.access-key-id=admin \
    --conf spark.sql.catalog.nessie_catalog.s3.secret-access-key=secret \
    --conf spark.sql.catalog.nessie_catalog.client.region=us-east-1 \
    --conf spark.cores.max=1 \
    --conf spark.sql.defaultCatalog=nessie_catalog
```

### Spark (Interactive SQL, Table Bucket, Iceberg Rest)
```shell
docker exec -it spark-driver-1 /opt/spark/bin/spark-sql \
    --master spark://spark-master:7077 \
    --conf spark.jars.packages=org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.11.0,org.apache.iceberg:iceberg-aws-bundle:1.11.0 \
    --conf spark.jars.ivy=/tmp/.ivy2 \
    --conf spark.sql.catalogImplementation=in-memory \
    --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions \
    --conf spark.sql.catalog.rest_catalog=org.apache.iceberg.spark.SparkCatalog \
    --conf spark.sql.catalog.rest_catalog.type=rest \
    --conf spark.sql.catalog.rest_catalog.uri=http://seaweed:8181 \
    --conf spark.sql.catalog.rest_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
    --conf spark.sql.catalog.rest_catalog.warehouse=s3://warehouse-bucket \
    --conf spark.sql.catalog.rest_catalog.s3.endpoint=http://seaweed:8333 \
    --conf spark.sql.catalog.rest_catalog.rest.auth.type=oauth2 \
    --conf spark.sql.catalog.rest_catalog.oauth2-server-uri=http://seaweed:8181/v1/oauth/tokens \
    --conf spark.sql.catalog.rest_catalog.s3.path-style-access=true \
    --conf spark.sql.catalog.rest_catalog.s3.remote-signing-enabled=false \
    --conf spark.sql.catalog.rest_catalog.s3.signer.type=false \
    --conf spark.sql.catalog.rest_catalog.rest-metrics-reporting-enabled=false \
    --conf spark.sql.catalog.rest_catalog.credential=admin:secret \
    --conf spark.sql.catalog.rest_catalog.s3.access-key-id=admin \
    --conf spark.sql.catalog.rest_catalog.s3.secret-access-key=secret \
    --conf spark.sql.catalog.rest_catalog.client.region=us-east-1 \
    --conf spark.cores.max=1 \
    --conf spark.sql.defaultCatalog=rest_catalog
```

### Example SQL
```sql
-- USE example_catalog
CREATE NAMESPACE example_db;
CREATE TABLE example_db.example_table(id INT);
INSERT INTO example_db.example_table(id) VALUES (1),(2),(3),(4),(5);
SELECT * FROM example_db.example_table;
```