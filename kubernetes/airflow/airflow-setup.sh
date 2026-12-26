#!/bin/bash
k3d cluster create example \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer"

# Flink

helm repo add apache-airflow https://airflow.apache.org
helm repo update
helm upgrade --install airflow apache-airflow/airflow \
  -f kubernetes/airflow/airflow-config.yaml

kubectl apply -f kubernetes/airflow/ingress.yaml

# testing
# kubectl cp kubernetes/airflow/simple_etl_dag.py airflow-scheduler-748b577b64-cgtxl:/opt/airflow/dags/simple_etl_dag.py
# kubectl cp kubernetes/airflow/simple_etl_dag.py airflow-worker-0:/opt/airflow/dags/simple_etl_dag.py
# kubectl cp kubernetes/airflow/simple_etl_dag.py airflow-dag-processor-7cf7546b96-fd94r:/opt/airflow/dags/simple_etl_dag.py


# kubectl exec -it deployment/airflow-scheduler -- airflow dags reserialize