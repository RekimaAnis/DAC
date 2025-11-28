set -euo pipefail

#sudo usermod -aG docker ubuntu

minikube start --driver=docker

minikube kubectl -- apply -f Q2.yml

minikube kubectl -- wait --for=condition=Ready pod/pg-manual --timeout=120s

sleep 5

minikube kubectl -- exec -it pg-manual -- \
  psql -U postgres -d postgres -c "SELECT version();"
