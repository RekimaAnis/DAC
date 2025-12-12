# TP6 – Premiers pas avec Kubernetes (Minikube)

Ce document décrit **les questions Q1 à Q4** du TP6, avec :
- l’explication attendue par l’enseignant,
- les fichiers à fournir,
- les commandes exactes pour que tout fonctionne **sans problème de droits Docker**.

---

## Q1 – Installation de Docker et Minikube (automatisée)

### Objectif
Installer Docker et Minikube sur une VM **et configurer correctement les droits Docker** afin d’éviter les erreurs de type :

> permission denied while trying to connect to the Docker daemon socket

### Fichier attendu
`Q1.yml` (Ansible)

### Principe important
👉 **Le droit Docker doit être donné dès Q1**, sinon les scripts bash des questions suivantes ne fonctionneront pas.

### Playbook Ansible (Q1.yml)

### Commande à exécuter
```bash
ansible-playbook -i inventory.ini Q1.yml
```

**Déconnexion / reconnexion obligatoire** après Q1 pour que les droits Docker soient effectifs.

---

## Q2 – Pod PostgreSQL manuel

### Ce que le prof entend par « pod manuel »
👉 **Un Pod simple**, pas un Deployment, pas de ReplicaSet.

### Fichier attendu
`Q2.yaml`

### Script attendu
`chmod +x Q2.sh`
`./Q2.sh`


---

## Q3 – PostgreSQL en Deployment + données Netflix

### Objectif
- Utiliser un **Deployment**
- Charger automatiquement la **Netflix Sample Database**
- Stocker le mot de passe dans un **Secret**

### Fichiers attendus
- `Q3-secret.yaml`
- `Q3.yaml`
- `Q3.sh`
- `netflix.sql`

### Script attendu
`chmod +x Q3.sh`
`./Q3.sh`

![](image.png)
![](image0.png)

---

## Q4 – Publication via Service

### Objectif
Rendre PostgreSQL accessible depuis l’hôte sur **le port 32345**

### Fichiers attendus
- `Q3.yaml`
- `Q3.sh`


---

## Conclusion

✔️ Droits Docker gérés dès Q1  
✔️ Automatisation complète  
✔️ Conforme au sujet TP6
