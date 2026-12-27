#!/bin/bash
k3d cluster create example \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer"

# Spark

helm repo add --force-update spark-operator https://apache.github.io/spark-kubernetes-operator
# helm repo add --force-update seaweedfs-operator https://seaweedfs.github.io/seaweedfs-operator
helm repo update

helm install spark-operator spark-operator/spark-kubernetes-operator
# helm install seaweedfs-operator seaweedfs-operator/seaweedfs-operator

kubectl apply -f kubernetes/spark/spark-cluster.yaml
kubectl apply -f kubernetes/spark/seaweed.yaml
kubectl apply -f kubernetes/spark/nessie.yaml

kubectl apply -f kubernetes/spark/spark-clusterless-role.yaml
kubectl apply -f kubernetes/spark/spark-driver.yaml

kubectl apply -f kubernetes/spark/ingress.yaml

# kubectl apply -f kubernetes/spark/example/spark-app.yaml
# k3d cluster delete example