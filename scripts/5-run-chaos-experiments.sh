#!/bin/bash

PARENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

# Install metrics server
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
kubectl wait --for=condition=available deployment metrics-server -n kube-system --timeout=300s
kubectl patch deployment metrics-server -n kube-system \
  --type='json' \
  -p='[
    {
      "op": "add",
      "path": "/spec/template/spec/containers/0/args/-",
      "value": "--kubelet-insecure-tls"
    },
    {
      "op": "add",
      "path": "/spec/template/spec/containers/0/args/-",
      "value": "--kubelet-preferred-address-types=InternalIP,Hostname,InternalDNS,ExternalDNS,ExternalIP"
    }
  ]'
kubectl rollout status deployment metrics-server -n kube-system

# Apply RBAC for Litmus
# kubectl apply -f $PARENT_DIR/litmus-role-based-access-control.yaml

# Install Litmus chaos CRDs
# kubectl apply -f https://raw.githubusercontent.com/litmuschaos/litmus/refs/heads/master/mkdocs/docs/3.17.0/litmus-portal-crds.yml
# kubectl apply -f "https://hub.litmuschaos.io/api/chaos/2.6.0?file=charts/generic/experiments.yaml" -n default

echo "===== Starting Chaos Experiment 1: Pod Delete ====="

# Get the target pod name
TARGET_POD=$(kubectl get pods -l app=paymentservice -o jsonpath='{.items[0].metadata.name}')

# Replace the placeholder in the chaos experiment YAML file
CHAOS_EXPERIMENT_FILE="$PARENT_DIR/chaos-experiments/1-payment-service-chaos.yaml"
sed "s/{{ TARGET_POD_NAME_PLACEHOLDER }}/$TARGET_POD/g" "$CHAOS_EXPERIMENT_FILE" | tee "$CHAOS_EXPERIMENT_FILE.tmp" > /dev/null

# Apply the chaos experiment
kubectl apply -f "$CHAOS_EXPERIMENT_FILE.tmp"

# Watch pods being terminated and recreated
kubectl get pods -w -l app=paymentservice

# Check the chaos result after completion
kubectl describe chaosresult payment-service-chaos-pod-delete -n default
