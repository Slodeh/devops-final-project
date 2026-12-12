#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"
NAMESPACE=devops-final

echo "Checking required configuration files..."
for file in jenkins-deployment.yaml nexus-deployment.yaml mysql-deployment.yaml mysql-configmap.yaml pv.yaml pvc.yaml service.yaml webapp-deployment.yaml Dockerfile
do
    if [ ! -f "$file" ]; then
        echo "Missing file: $file"
        exit 1
    fi
    echo "Found: $file"
done

echo "Checking Docker..."
docker info > /dev/null

echo "Starting Minikube if needed..."
if ! minikube status > /dev/null 2>&1; then
    minikube start --driver=docker --cpus=4 --memory=6144
fi

kubectl config use-context minikube

echo "Creating namespace..."
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

echo "Building Spring Boot application..."
sh ./mvnw -B clean package

echo "Building Docker image..."
docker build -t devops-hello-world:1.0 .
minikube image load devops-hello-world:1.0

echo "Deploying Kubernetes resources..."
kubectl apply -f mysql-configmap.yaml -n "$NAMESPACE"
kubectl apply -f pv.yaml
kubectl apply -f pvc.yaml -n "$NAMESPACE"
kubectl apply -f service.yaml -n "$NAMESPACE"
kubectl apply -f jenkins-deployment.yaml -n "$NAMESPACE"
kubectl apply -f nexus-deployment.yaml -n "$NAMESPACE"
kubectl apply -f mysql-deployment.yaml -n "$NAMESPACE"
kubectl apply -f webapp-deployment.yaml -n "$NAMESPACE"

echo "Verifying deployments..."
for app in jenkins nexus mysql webapp
do
    kubectl rollout status deployment/"$app" -n "$NAMESPACE" --timeout=300s
done

echo "Checking ConfigMaps, deployments and services..."
kubectl get configmaps,deployments,pods,services,pvc -n "$NAMESPACE"
kubectl get pv

echo "DEPLOYMENT COMPLETED SUCCESSFULLY!"
