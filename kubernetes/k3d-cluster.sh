#!/bin/bash
k3d cluster create test \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer"

k3d cluster edit test --port-add 7077:7077@loadbalancer
k3d cluster edit test --port-add 8080:8080@loadbalancer

helm repo add --force-update spark-operator https://apache.github.io/spark-kubernetes-operator
helm repo add --force-update kubeflow-spark-operator https://kubeflow.github.io/spark-operator
helm repo add --force-update seaweedfs-operator https://seaweedfs.github.io/seaweedfs-operator
helm repo update

helm install spark-operator spark-operator/spark-kubernetes-operator
# helm install seaweedfs-operator seaweedfs-operator/seaweedfs-operator

kubectl apply -f kubernetes/spark-cluster.yaml
# kubectl apply -f seaweedfs.yaml

k3d cluster delete test