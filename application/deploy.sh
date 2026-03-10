#!/bin/bash
minikube status | grep -q "Running" || minikube start
minikube addons enable metrics-server
minikube addons enable ingress
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s
kubectl apply -f .
kubectl wait --for=condition=ready pod -l app=backend -n recruitment-task --timeout=90s
kubectl wait --for=condition=ready pod frontend-test-pod -n recruitment-task --timeout=90s
kubectl get hpa -n recruitment-task
echo "   $(minikube ip) zadanie.local"