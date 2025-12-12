#!/bin/bash

NAMESPACE=tp8
NEW_PRIMARY=postgres-replica-0

kubectl -n $NAMESPACE scale statefulset postgres-primary --replicas=0

kubectl -n $NAMESPACE exec -it $NEW_PRIMARY -- \
psql -U app -d appdb -c "SELECT pg_promote(wait_seconds => 60);"

kubectl -n $NAMESPACE patch svc postgres-rw -p \
"{\"spec\":{\"selector\":{\"statefulset.kubernetes.io/pod-name\":\"$NEW_PRIMARY\"}}}"
