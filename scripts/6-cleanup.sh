#!/bin/bash

echo "===== Starting Cleanup ====="

# Find and kill port-forwarding processes
echo "Stopping port forwarding processes..."
pkill -f "kubectl port-forward"

# Clean up Litmus chaos resources
echo "Cleaning up Litmus chaos resources..."
kubectl delete chaosengine --all --all-namespaces 2>/dev/null
kubectl delete chaosexperiment --all --all-namespaces 2>/dev/null
kubectl delete chaosresult --all --all-namespaces 2>/dev/null

# Remove Litmus installation
echo "Removing Litmus..."
helm uninstall chaos -n litmus 2>/dev/null
kubectl delete namespace litmus 2>/dev/null
helm repo remove litmuschaos 2>/dev/null
# Remove Litmus CRDs
kubectl delete -f https://raw.githubusercontent.com/litmuschaos/litmus/refs/heads/release-2.6.0/litmus-portal/litmus-portal-crds.yml 2>/dev/null
kubectl delete -f https://raw.githubusercontent.com/litmuschaos/chaos-charts/refs/heads/v2.6.x/charts/generic/experiments.yaml 2>/dev/null

# Remove Online Boutique
echo "Removing Online Boutique application..."
kubectl delete -f ./microservices-demo/release/kubernetes-manifests.yaml 2>/dev/null
# If the above path doesn't exist, try deleting by labels
kubectl delete deployment -l app=frontend 2>/dev/null
kubectl delete deployment -l app=paymentservice 2>/dev/null
kubectl delete deployment -l app=productcatalogservice 2>/dev/null
kubectl delete deployment -l app=cartservice 2>/dev/null
kubectl delete deployment -l app=currencyservice 2>/dev/null
kubectl delete deployment -l app=emailservice 2>/dev/null
kubectl delete deployment -l app=checkoutservice 2>/dev/null
kubectl delete deployment -l app=shippingservice 2>/dev/null
kubectl delete deployment -l app=recommendationservice 2>/dev/null
kubectl delete deployment -l app=adservice 2>/dev/null
kubectl delete deployment -l app=loadgenerator 2>/dev/null

# Delete services related to Online Boutique
kubectl delete service -l app=frontend 2>/dev/null
kubectl delete service -l app=paymentservice 2>/dev/null
kubectl delete service -l app=productcatalogservice 2>/dev/null
kubectl delete service -l app=cartservice 2>/dev/null
kubectl delete service -l app=currencyservice 2>/dev/null
kubectl delete service -l app=emailservice 2>/dev/null
kubectl delete service -l app=checkoutservice 2>/dev/null
kubectl delete service -l app=shippingservice 2>/dev/null
kubectl delete service -l app=recommendationservice 2>/dev/null
kubectl delete service -l app=adservice 2>/dev/null
kubectl delete service frontend-external 2>/dev/null

# Remove Prometheus and Grafana
echo "Removing Prometheus and Grafana..."
helm uninstall prometheus -n monitoring 2>/dev/null
kubectl delete namespace monitoring 2>/dev/null
helm repo remove prometheus-community 2>/dev/null

# Remove any leftover resources
echo "Cleaning up any remaining resources..."
kubectl delete -f litmus-role-based-access-control.yaml 2>/dev/null
kubectl delete -f payment-service-chaos.yaml 2>/dev/null
kubectl delete -f product-catalog-network-chaos.yaml 2>/dev/null
kubectl delete -f frontend-resource-chaos.yaml 2>/dev/null
kubectl delete -f pod-delete-exp.yaml 2>/dev/null

# Delete Kubernetes cluster
echo "Deleting Kubernetes cluster..."
echo "Deleting KIND cluster..."
kind delete cluster --name demo-cluster 2>/dev/null

# Remove leftover Docker resources
echo "Cleaning up Docker resources..."
# Delete container demo-cluster-control-plane
docker rm -f demo-cluster-control-plane 2>/dev/null
# Delete container demo-cluster-worker
docker rm -f demo-cluster-worker 2>/dev/null
docker rm -f demo-cluster-worker-2 2>/dev/null

echo "===== Cleanup Complete ====="
echo "All resources related to the chaos engineering tutorial have been removed."
