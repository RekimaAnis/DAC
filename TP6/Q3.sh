set -euo pipefail

minikube kubectl -- apply -f Q3-secret.yml

minikube kubectl -- apply -f Q3.yml

POD_NAME=$(minikube kubectl -- get pods -l app=pg-auto -o jsonpath='{.items[0].metadata.name}')

minikube kubectl -- wait --for=condition=Ready pod/$POD_NAME --timeout=120s

sleep 5

minikube kubectl -- exec -it "$POD_NAME" -- \
  psql -U postgres -d postgres -c "SELECT version();"
