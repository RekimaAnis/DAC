#!/usr/bin/env bash
set -euo pipefail

minikube kubectl -- apply -f Q3-secret.yml
minikube kubectl -- apply -f Q3.yml

POD_NAME=$(minikube kubectl -- get pods -l app=pg-auto -o jsonpath='{.items[0].metadata.name}')
echo "[INFO] Pod Postgres : $POD_NAME"

minikube kubectl -- wait --for=condition=Ready "pod/$POD_NAME" --timeout=180s

minikube kubectl -- cp /home/ubuntu/netflixdb-postgres.sql "$POD_NAME":/tmp/netflixdb-postgres.sql

sleep 5

minikube kubectl -- exec -it "$POD_NAME" -- \
  psql -U postgres -d postgres -f /tmp/netflixdb-postgres.sql

minikube kubectl -- exec -it "$POD_NAME" -- \
  psql -U postgres -d postgres -c "SELECT COUNT(*) FROM movie;" || true
