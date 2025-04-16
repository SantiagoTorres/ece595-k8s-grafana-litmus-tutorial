#!/bin/bash

PARENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"
mkdir -p $PARENT_DIR/logs

# Create litmus namespace
kubectl create namespace litmus

# Add Litmus Helm repository
helm repo add litmuschaos https://litmuschaos.github.io/litmus-helm/
helm repo update

# Install Litmus with Helm
helm install chaos litmuschaos/litmus --version 2.6.0 --namespace litmus

# Wait for all pods to be ready
kubectl wait --for=condition=ready pod --all -n litmus --timeout=300s

# Apply RBAC for Litmus
kubectl apply -f $PARENT_DIR/litmus-role-based-access-control.yaml

# Install Litmus chaos CRDs
kubectl apply -f https://raw.githubusercontent.com/litmuschaos/litmus/refs/heads/release-2.6.0/litmus-portal/litmus-portal-crds.yml

# Install experiments
kubectl apply -f https://raw.githubusercontent.com/litmuschaos/chaos-charts/refs/heads/v2.6.x/charts/generic/experiments.yaml -n default

# Verify Litmus installation
kubectl get pods -n litmus
kubectl get services -n litmus

# Port forward the Litmus UI service
nohup kubectl port-forward svc/chaos-litmus-frontend-service -n litmus 9091:9091 > $PARENT_DIR/logs/litmus-forward.log 2>&1 &

# Note the process ID for later termination
echo $! > $PARENT_DIR/logs/litmus-forward.pid

echo "Litmus UI is accessible at http://localhost:9091"
echo "Default username: admin | Default password: litmus"

echo "For agent setup run the following command first: litmusctl config set-account --endpoint="http://localhost:9091" --username="admin" --password="litmus"
