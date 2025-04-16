#!/bin/bash

# Get parent directory of the script
PARENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"

# Create a k3d cluster with 3 nodes and necessary ports
kind create cluster --name demo-cluster --config $PARENT_DIR/kind-config.yaml --retain

# Wait for the cluster to be ready
kubectl wait --for=condition=ready nodes --all --timeout=300s

# Verify the cluster is running
kubectl get nodes
