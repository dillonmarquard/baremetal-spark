# baremetal-spark

Analytics **Spark** cluster integrated with **Apache Iceberg**, **Project Nessie**, and **SeaweedFS**.  
Orchestration with **Airflow**, and Auth with **Keycloak**.   
Supports deployment on **Docker Compose** and **Kubernetes (k3d)**.  

### Feature Progress

- [x] **Deployment Migration:** Kubernetes
- [ ] **Secrets Management:** Migrate secrets to Kubernetes `Secret` objects

#### Spark Cluster
- [x] Spark with Nessie and SeaweedFS

#### Flink Cluster
- [x] Flink example job
- [ ] Flink with Nessie and SeaweedFS

#### Orchestration
- [x] Airflow example DAG
- [x] GitSync setup
- [/] Airflow research *(in progress)*
- [ ] dbt and Astronomer Cosmos integration

#### Auth
- [x] Explore auth options
- [x] Initial Keycloak deployment
- [ ] Integrate Keycloak with Spark, Nessie, Flink, and SeaweedFS


### Orchestrator

| Component | Version | Documentation |
| :--- | :--- | :--- |
| **Docker** | `latest` | [Docker Docs](https://www.docker.com/get-started/) |
| **k3d** | `latest` | [k3d Docs](https://k3d.io/stable/#quick-start) |

### Cluster
| Component | Version | Documentation |
| :--- | :--- | :--- |
| **Apache Spark** | `4.1.2` | [Spark Docs](https://spark.apache.org/docs/latest/) |
| **Apache Iceberg** | `1.12.0` | [Iceberg 1.12.0 Release](https://iceberg.apache.org/releases/#1120-release) |
| **Project Nessie** | `0.110.2` | [Nessie Guides](https://projectnessie.org/guides/introduction/) |
| **SeaweedFS** | `4.59` | [SeaweedFS Docs](https://seaweedfs.com/docs/deploy/) |

---

## Quick Start: Docker Compose

### 1. Cluster Management
```shell
# Start the cluster
docker compose -f docker/compose.yaml up -d

# Stop and remove containers and volumes
docker compose down -v
```

### 2. Spark SQL — Nessie Catalog (General Bucket)
Connect to the Spark driver and launch an interactive SQL session backed by **Nessie** and SeaweedFS:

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

### 3. Spark SQL — Iceberg REST Catalog (Table Bucket)
Launch an interactive SQL session using the **Iceberg REST** catalog endpoint provided by SeaweedFS:

```shell
docker exec -it spark-driver-1 /opt/spark/bin/spark-sql \
    --master spark://spark-master:7077 \
    --conf spark.jars.packages=org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.12.0,org.apache.iceberg:iceberg-aws-bundle:1.12.0 \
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

---

## Quick Start: Kubernetes (k3d)

### 1. Cluster Management
```shell
# Start the k3d cluster and deploy manifests
./kubernetes/k3d-setup.sh

# Clean up / delete the cluster
k3d cluster delete example
```

### 2. Cluster - Spark SQL — Nessie Catalog (General Bucket)
Execute an interactive Spark SQL session inside the Kubernetes driver pod:

```shell
kubectl exec -it pod/spark-driver-pod -- /opt/spark/bin/spark-sql \
    --master spark://spark-cluster-master-svc:7077 \
    --conf spark.driver.host=spark-driver-headless \
    --conf spark.driver.bindAddress=0.0.0.0 \
    --conf spark.jars.packages=org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.12.0,org.apache.iceberg:iceberg-aws-bundle:1.12.0,org.projectnessie.nessie-integrations:nessie-spark-extensions-4.1_2.13:0.110.2 \
    --conf spark.jars.ivy=/tmp/.ivy2 \
    --conf spark.sql.catalogImplementation=in-memory \
    --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions,org.projectnessie.spark.extensions.NessieSparkSessionExtensions \
    --conf spark.sql.catalog.nessie_catalog=org.apache.iceberg.spark.SparkCatalog \
    --conf spark.sql.catalog.nessie_catalog.uri=http://nessie-svc:19120/api/v1 \
    --conf spark.sql.catalog.nessie_catalog.ref=main \
    --conf spark.sql.catalog.nessie_catalog.authentication.type=NONE \
    --conf spark.sql.catalog.nessie_catalog.catalog-impl=org.apache.iceberg.nessie.NessieCatalog \
    --conf spark.sql.catalog.nessie_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
    --conf spark.sql.catalog.nessie_catalog.warehouse=s3://general-bucket \
    --conf spark.sql.catalog.nessie_catalog.s3.endpoint=http://seaweed-svc:8333 \
    --conf spark.sql.catalog.nessie_catalog.rest.auth.type=oauth2 \
    --conf spark.sql.catalog.nessie_catalog.oauth2-server-uri=http://seaweed-svc:8181/v1/oauth/tokens \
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
### 3. k8s - Spark SQL — Nessie Catalog (General Bucket)
Execute an interactive Spark SQL session inside the Kubernetes driver pod:

```shell
kubectl exec -it pod/spark-driver-pod -- /opt/spark/bin/spark-sql \
    --master k8s://https://kubernetes.default.svc.cluster.local:443 \
    --conf spark.kubernetes.container.image=apache/spark:4.1.2 \
    --conf spark.kubernetes.authenticate.driver.serviceAccountName=spark-act \
    --conf spark.driver.host=spark-driver-headless \
    --conf spark.driver.bindAddress=0.0.0.0 \
    --conf spark.jars.packages=org.apache.iceberg:iceberg-spark-runtime-4.1_2.13:1.12.0,org.apache.iceberg:iceberg-aws-bundle:1.12.0,org.projectnessie.nessie-integrations:nessie-spark-extensions-4.1_2.13:0.110.2 \
    --conf spark.jars.ivy=/tmp/.ivy2 \
    --conf spark.sql.catalogImplementation=in-memory \
    --conf spark.sql.extensions=org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions,org.projectnessie.spark.extensions.NessieSparkSessionExtensions \
    --conf spark.sql.catalog.nessie_catalog=org.apache.iceberg.spark.SparkCatalog \
    --conf spark.sql.catalog.nessie_catalog.uri=http://nessie-svc:19120/api/v1 \
    --conf spark.sql.catalog.nessie_catalog.ref=main \
    --conf spark.sql.catalog.nessie_catalog.authentication.type=NONE \
    --conf spark.sql.catalog.nessie_catalog.catalog-impl=org.apache.iceberg.nessie.NessieCatalog \
    --conf spark.sql.catalog.nessie_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO \
    --conf spark.sql.catalog.nessie_catalog.warehouse=s3://general-bucket \
    --conf spark.sql.catalog.nessie_catalog.s3.endpoint=http://seaweed-svc:8333 \
    --conf spark.sql.catalog.nessie_catalog.rest.auth.type=oauth2 \
    --conf spark.sql.catalog.nessie_catalog.oauth2-server-uri=http://seaweed-svc:8181/v1/oauth/tokens \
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
---

## Example SQL

Once inside the `spark-sql` prompt, run the following queries to verify your setup:

```sql
-- Optional: switch catalog if needed
-- USE nessie_catalog;
-- USE rest_catalog;

CREATE NAMESPACE example_db;
CREATE TABLE example_db.example_table (id INT);
INSERT INTO example_db.example_table (id) VALUES (1), (2), (3), (4), (5);
SELECT * FROM example_db.example_table;
```

---

## Default Credentials & Endpoints

| Service | Docker Hostname | Kubernetes Service | Default Credentials |
| :--- | :--- | :--- | :--- |
| **Spark Master** | `spark://spark-master:7077` | `spark://spark-cluster-master-svc:7077` | — |
| **Nessie API** | `http://nessie:19120/api/v1` | `http://nessie-svc:19120/api/v1` | `NONE` |
| **SeaweedFS S3** | `http://seaweed:8333` | `http://seaweed-svc:8333` | `admin` / `secret` |
| **SeaweedFS Iceberg REST** | `http://seaweed:8181` | `http://seaweed-svc:8181` | `admin` / `secret` (OAuth2) |