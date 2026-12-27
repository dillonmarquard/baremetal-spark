#!/bin/bash
k3d cluster create example \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer"

# Flink

helm repo add flink-operator https://downloads.apache.org/flink/flink-kubernetes-operator-1.16.1/
helm install --set webhook.create=false flink-kubernetes-operator flink-operator/flink-kubernetes-operator

# kubectl apply -f kubernetes/flink/example/flink-app.yaml