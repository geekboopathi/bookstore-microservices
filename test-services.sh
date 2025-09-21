#!/usr/bin/env bash
set -euo pipefail

# Port-forward catalog service to localhost:8080
echo "Starting port-forward for catalog service on http://localhost:8080"
kubectl -n bookstore port-forward svc/catalog 8080:3000 &
CATALOG_PID=$!

# Port-forward orders service to localhost:8081
echo "Starting port-forward for orders service on http://localhost:8081"
kubectl -n bookstore port-forward svc/orders 8081:5000 &
ORDERS_PID=$!

# Trap CTRL+C to clean up background processes
trap "echo 'Stopping port-forwards...'; kill $CATALOG_PID $ORDERS_PID" INT

# Keep script running so forwards stay alive
wait
