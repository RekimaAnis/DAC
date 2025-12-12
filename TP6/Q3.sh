#!/usr/bin/env bash
set -euo pipefail

# 1. Secret + Deployment
minikube kubectl -- apply -f Q3-secret.yml
minikube kubectl -- apply -f Q3.yml

# 2. Pod Postgres
POD_NAME=$(minikube kubectl -- get pods -l app=pg-auto -o jsonpath='{.items[0].metadata.name}')
echo "[INFO] Pod Postgres : $POD_NAME"

# 3. Attente Ready
minikube kubectl -- wait --for=condition=Ready "pod/$POD_NAME" --timeout=180s

# 4. Copier le SQL
minikube kubectl -- cp /home/ubuntu/netflixdb-postgres.sql "$POD_NAME":/tmp/netflixdb-postgres.sql

# 5. Laisser souffler Postgres
sleep 5

# 6. Import
minikube kubectl -- exec -it "$POD_NAME" -- \
  psql -U postgres -d postgres -f /tmp/netflixdb-postgres.sql

# 7. Vérif
minikube kubectl -- exec -it "$POD_NAME" -- \
  psql -U postgres -d postgres -c "SELECT COUNT(*) FROM movie;" || true
