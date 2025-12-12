#!/usr/bin/env bash
set -euo pipefail

# Répertoire où cloner / utiliser le repo
REPO_DIR="$HOME/netflixdb"

echo "[INFO] Répertoire cible du dépôt : $REPO_DIR"

# 1) Cloner le dépôt s'il n'existe pas déjà
if [ ! -d "$REPO_DIR/.git" ]; then
  echo "[INFO] Clonage du dépôt netflixdb..."
  git clone https://github.com/lerocha/netflixdb.git "$REPO_DIR"
else
  echo "[INFO] Dépôt déjà présent, mise à jour..."
  git -C "$REPO_DIR" pull --ff-only
fi

cd "$REPO_DIR"

# 2) Trouver la bonne commande docker compose (v2 ou v1)
if docker compose version >/dev/null 2>&1; then
  COMPOSE_CMD="docker compose"
elif docker-compose version >/dev/null 2>&1; then
  COMPOSE_CMD="docker-compose"
else
  echo "❌ Ni 'docker compose' ni 'docker-compose' n'ont été trouvés."
  echo "   Installe Docker Compose puis réessaie."
  exit 1
fi

echo "[INFO] Utilisation de la commande : $COMPOSE_CMD"

# 3) Démarrer les bases via docker compose
echo "[INFO] Démarrage des bases via Docker Compose..."
$COMPOSE_CMD up -d

# 4) Lancer le build des scripts SQL
echo "[INFO] Exécution de ./build.sh pour générer les scripts SQL..."
GRADLE_USER_HOME="$HOME/.gradle" ./build.sh

# 5) Lister les artefacts générés
echo "[INFO] Scripts SQL générés dans build/artifacts :"
ls build/artifacts

echo "[INFO] Si tu cherches le script PostgreSQL, il devrait contenir 'postgres' dans son nom."
