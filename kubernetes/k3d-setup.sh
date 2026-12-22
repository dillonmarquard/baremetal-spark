#!/bin/bash
k3d cluster create example \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer"

# Spark

helm repo add --force-update spark-operator https://apache.github.io/spark-kubernetes-operator
# helm repo add --force-update kubeflow-spark-operator https://kubeflow.github.io/spark-operator
# helm repo add --force-update seaweedfs-operator https://seaweedfs.github.io/seaweedfs-operator
helm repo update

helm install spark-operator spark-operator/spark-kubernetes-operator
# helm install seaweedfs-operator seaweedfs-operator/seaweedfs-operator

kubectl apply -f kubernetes/spark-cluster.yaml
kubectl apply -f kubernetes/seaweed.yaml
kubectl apply -f kubernetes/nessie.yaml

kubectl apply -f kubernetes/spark-clusterless-role.yaml
kubectl apply -f kubernetes/spark-driver.yaml

kubectl apply -f kubernetes/ingress.yaml

# Flink

helm repo add flink-operator https://downloads.apache.org/flink/flink-kubernetes-operator-1.16.1/
helm install --set webhook.create=false flink-kubernetes-operator flink-operator/flink-kubernetes-operator

# kubectl apply -f kubernetes/example/flink-app.yaml
# kubectl apply -f kubernetes/example/spark-app.yaml
# k3d cluster delete example