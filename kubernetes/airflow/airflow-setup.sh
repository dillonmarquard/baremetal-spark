#!/bin/bash

# k3d Cluster
k3d cluster create example \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer"

# Airflow Operator
docker build -t example-airflow:3.4.1 kubernetes/airflow
k3d image import -c example example-airflow:3.4.1

helm repo add apache-airflow https://airflow.apache.org
helm repo update
helm upgrade --install airflow apache-airflow/airflow \
  -f kubernetes/airflow/airflow-config.yaml \
  --debug \
  --timeout 10m

# Airflow Ingress (airflow-web.localhost)
kubectl apply -f kubernetes/airflow/ingress.yaml

# k3d cluster delete example

# Note about DAG management in Airflow
# You will typically see these DAGs managed via GitSync because this aligns very well with standard CI/CD practices (default polling strategy--webhook is not available out-of-the-box)
# If you manually add files to the DAGs folder then it must be copied into every pod (easier to add to the image itself) or use shared storage (not available with LocalStorage with ReadWriteOnce)
# GitSync or S3 integrations are far more flexible than adding the DAGs to a custom airflow image