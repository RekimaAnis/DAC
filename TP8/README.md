# TP8 — PostgreSQL HA sur Kubernetes (Primary / Replicas / Failover)

## Objectif du TP
Déployer une architecture PostgreSQL hautement disponible sur Kubernetes avec :
- 1 Primary (lecture / écriture)
- N Replicas (lecture seule)
- Réplication WAL Streaming Replication
- Deux services :
  - postgres-rw : lecture / écriture
  - postgres-ro : lecture seule
- Résilience aux pannes (pods / VM)
- Failover manuel démontrable

---

## Prérequis
- Cluster Kubernetes fonctionnel
- CNI Calico opérationnel
- kubectl configuré
- Namespace dédié : tp8

---

# Question 1 — Déploiement primaire + réplicas résilients

## 1. Namespace
```bash
kubectl apply -f Q1/namespace.yml
```

## 2. Secrets PostgreSQL
```bash
kubectl apply -f Q1/secret.yml
```

## 3. Volumes persistants
```bash
kubectl apply -f Q1/pv.yml
```

## 4. Initialisation du Primary
```bash
kubectl apply -f Q1/primary-init-cm.yml
```

## 5. StatefulSet Primary
```bash
kubectl apply -f Q1/primary-statefulset.yml
```

## 6. StatefulSet Replicas
```bash
kubectl apply -f Q1/replica-statefulset.yml
```

## 7. Services
```bash
kubectl apply -f Q1/services.yml
```

## 8. Validation
```bash
kubectl -n tp8 exec -it postgres-primary-0 -- \
psql -U app -d appdb -c "CREATE TABLE resil(id SERIAL PRIMARY KEY, msg TEXT);"
```

---

# Question 2 — Failover

## 1. Arrêt du primary
```bash
kubectl -n tp8 scale statefulset postgres-primary --replicas=0
```

## 2. Promotion d’un replica
```bash
kubectl -n tp8 exec -it postgres-replica-0 -- \
psql -U app -d appdb -c "SELECT pg_promote();"
```

## 3. Bascule du service RW
```bash
kubectl -n tp8 patch svc postgres-rw --type='json' -p='[
  {"op":"replace","path":"/spec/selector","value":{"statefulset.kubernetes.io/pod-name":"postgres-replica-0"}}
]'
```

## 4. Validation
```bash
kubectl -n tp8 exec -it postgres-replica-0 -- \
psql -U app -d appdb -c "INSERT INTO resil(msg) VALUES ('after-failover');"
```

---

## Conclusion
Le système est résilient :
- Les pods sont recréés automatiquement
- Les replicas se configurent seuls
- Le service RW peut être basculé sans perte de données
