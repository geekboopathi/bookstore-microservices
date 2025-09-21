#!/usr/bin/env bash
set -euo pipefail
USER="boopathi666"
TAG="${2:-1.0}"

echo "Building images for user=$USER tag=$TAG"
docker build -t ${USER}/catalog:${TAG} ./catalog
docker build -t ${USER}/orders:${TAG} ./orders

echo "Pushing images"
docker push ${USER}/catalog:${TAG}
docker push ${USER}/orders:${TAG}

echo "Applying k8s manifests (remember to replace 'YOUR_DOCKERHUB_USER' in k8s manifests or edit them now)"
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/postgres-statefulset.yaml
kubectl apply -f k8s/services.yaml
kubectl apply -f k8s/catalog-deployment.yaml
kubectl apply -f k8s/orders-deployment.yaml
kubectl apply -f k8s/ingress.yaml
kubectl apply -f k8s/hpa.yaml

echo "Done. Remember to initialize the DB with sql/init.sql (see README.md)"
