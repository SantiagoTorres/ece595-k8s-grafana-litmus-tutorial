#!/bin/bash

# Create monitoring namespace
kubectl create namespace monitoring

# Deploy Prometheus using Helm
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --set grafana.service.type=NodePort \
  --set grafana.service.nodePort=30081 \
  --set prometheus.service.type=NodePort \
  --set prometheus.service.nodePort=30080

kubectl get deployment metrics-server -n kube-system
# Verify deployments
kubectl get pods -n monitoring

echo "Grafana is accessible at http://localhost:8081"
echo "Default username: admin | Default password: prom-operator"