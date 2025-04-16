#!/bin/bash

PARENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"
cd $PARENT_DIR/microservices-demo

# Deploy the application to Kubernetes
kubectl apply -f ./release/kubernetes-manifests.yaml

# Wait for all pods to be ready
kubectl wait --for=condition=ready pod --all -n default --timeout=300s

# Expose the frontend service
kubectl patch service frontend-external --type='json' \
  -p '[{"op":"replace","path":"/spec/type","value":"NodePort"},
       {"op":"replace","path":"/spec/ports/0/nodePort","value":30083}]'

# Verify services are running
kubectl get pods
kubectl get services

echo "Online Boutique application is deployed and accessible at http://localhost:8083"

