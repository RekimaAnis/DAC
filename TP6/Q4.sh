#!/usr/bin/env bash
set -euo pipefail

minikube kubectl -- apply -f Q4.yml

if ! command -v psql >/dev/null 2>&1; then
  echo "[INFO] Installation du client PostgreSQL (psql)..."
  sudo apt-get update -y
  sudo apt-get install -y postgresql-client
fi

export PGPASSWORD="mypass"

MINIKUBE_IP=$(minikube ip)
echo "[INFO] minikube IP : $MINIKUBE_IP"

psql -h "$MINIKUBE_IP" -p 32345 -U postgres -d postgres \
  -c "SELECT COUNT(*) AS nb_movies FROM movie;"
