# Bookstore microservice example

This repository contains a simple microservice example with two REST services (catalog, orders) and a Postgres database, designed for deployment to Kubernetes.

## Quick steps
1. Build images (replace YOUR_DOCKERHUB_USER):
   ```bash
   docker build -t YOUR_DOCKERHUB_USER/catalog:1.0 ./catalog
   docker build -t YOUR_DOCKERHUB_USER/orders:1.0 ./orders
   docker push YOUR_DOCKERHUB_USER/catalog:1.0
   docker push YOUR_DOCKERHUB_USER/orders:1.0
   ```
2. Deploy to Kubernetes (ensure kubectl context points to your cluster):
   ```bash
   kubectl apply -f k8s/namespace.yaml
   kubectl apply -f k8s/secrets.yaml
   kubectl apply -f k8s/postgres-statefulset.yaml
   kubectl apply -f k8s/services.yaml
   kubectl apply -f k8s/catalog-deployment.yaml
   kubectl apply -f k8s/orders-deployment.yaml
   kubectl apply -f k8s/ingress.yaml
   kubectl apply -f k8s/hpa.yaml
   ```
3. Initialize DB:
   ```bash
   # copy sql/init.sql into postgres pod and run psql, or run a job that executes the SQL
   ```

## Notes
- Replace `YOUR_DOCKERHUB_USER` in k8s/*.yaml before deploying.
- Do not commit real secrets to a public repo.
