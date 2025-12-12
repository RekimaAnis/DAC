#!/usr/bin/env bash
set -euo pipefail

# 1. Appliquer le service
minikube kubectl -- apply -f Q4.yml

# 2. (Optionnel mais propre) installer le client psql si pas présent
if ! command -v psql >/dev/null 2>&1; then
  echo "[INFO] Installation du client PostgreSQL (psql)..."
  sudo apt-get update -y
  sudo apt-get install -y postgresql-client
fi

# 3. Config connexion (doit correspondre au Secret Q3)
export PGPASSWORD="mypass"

# 4. Obtenir l'IP du nœud minikube (souvent 127.0.0.1 en bare-metal)
MINIKUBE_IP=$(minikube ip)
echo "[INFO] minikube IP : $MINIKUBE_IP"

# 5. Requête SQL de validation depuis la machine hôte
psql -h "$MINIKUBE_IP" -p 32345 -U postgres -d postgres \
  -c "SELECT COUNT(*) AS nb_movies FROM movie;"
