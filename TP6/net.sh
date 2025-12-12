set -euo pipefail

VM_IP="172.28.102.95"         # <- change si besoin
VM_USER="ubuntu"
REMOTE_DIR="/home/ubuntu/tp6"

FILES_TO_COPY=(
  "Q2.yml"
  "Q3.yaml"
  "Q3-secret.yaml"
  "Q4.yaml"
  "netflix.sql"
)

echo "[INFO] Création dossier distant..."
ssh "${VM_USER}@${VM_IP}" "mkdir -p ${REMOTE_DIR}"

echo "[INFO] Copie des fichiers vers la VM..."
for f in "${FILES_TO_COPY[@]}"; do
  scp "$f" "${VM_USER}@${VM_IP}:${REMOTE_DIR}/"
done