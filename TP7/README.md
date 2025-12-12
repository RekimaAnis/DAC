# TP7 — Provisionnement OpenStack + Kubernetes (OpenTofu + Ansible)

Ce dépôt automatise :
1. **Provisionnement** de 3 VM OpenStack avec **OpenTofu**
2. **Inventaire dynamique** OpenStack avec **Ansible**
3. **Installation + initialisation** d’un cluster Kubernetes (kubeadm + containerd)
4. **Validation** par déploiement d’un ReplicaSet réparti sur les nœuds

> Notes
> - Les commandes ci-dessous sont données pour l’arborescence suivante :
>   - `tofu/` : OpenTofu
>   - `ansible/` : Ansible (inventaire + playbooks + manifest)
> - Les exemples utilisent l’utilisateur SSH `debian`.
> - Les fichiers sensibles (`.env`, `clouds.yaml`, `secure.yaml`) **ne doivent pas être commit**.

---

## Prérequis

- Accès OpenStack ULille 
- Clé SSH déjà importée dans OpenStack (KeyPair)
- Outils :
  - `docker` (si votre `tofu` est un wrapper docker)
  - `tofu` (OpenTofu) fonctionnel
  - `ansible`
  - `python3` + `pip`
  - `kubectl` (sur le control-plane)

### Dépendances Ansible OpenStack

L’inventaire dynamique requiert `openstacksdk` :

```bash
python3 -c "import openstack; print('openstacksdk OK')"
# si erreur :
python3 -m pip install --user openstacksdk
```

---

## Partie 1 — Provisionnement OpenStack (OpenTofu)

### 1.1 Variables d’environnement (méthode `.env`)

Dans `tofu/.env` :

```dotenv
TF_VAR_username=username
TF_VAR_password=VOTRE_MDP_OPENSTACK
TF_VAR_ssh_key_name=VOTRE_KEYPAIR_OPENSTACK
```

### 1.2 Exécution OpenTofu

```bash
cd tofu
tofu init
tofu plan
tofu apply
```


---

## Partie 2 — Inventaire dynamique OpenStack (Ansible)

### 2.1 Fichiers

Dans `ansible/` :

- `openstack.yml` : inventaire dynamique (plugin OpenStack)
- `clouds.yaml` : configuration OpenStack (téléchargée depuis Horizon)
- `secure.yaml` : mot de passe (optionnel si intégré dans `clouds.yaml`)

### 2.2 Configuration OpenStack (recommandée)

Copier la config OpenStack au bon endroit (noms attendus : `clouds.yaml` / `secure.yaml`) :

```bash
mkdir -p ~/.config/openstack
cp ansible/clouds.yaml ~/.config/openstack/clouds.yaml
# si vous utilisez secure.yaml :
cp ansible/secure.yaml ~/.config/openstack/secure.yaml
chmod 600 ~/.config/openstack/*.yaml
export OS_CLOUD=openstack_ulille
```

### 2.3 Tester l’inventaire

```bash
cd ..
ansible-inventory -i ansible/openstack.yml --graph
```

Groupes attendus :
- `k8s` : tous les nœuds
- `k8s_control_plane` : nœud de contrôle
- `k8s_workers` : workers

---

## Partie 3 — Kubernetes (kubeadm + containerd)

> Les playbooks utilisés :
> - `ansible/Q_3_1.yml` : prérequis (swap off, sysctl, containerd, kubeadm/kubelet/kubectl)
> - `ansible/Q_3_2.yml` : init control-plane + CNI (Calico) + join workers (si vous l’avez fait en 3.2)
> - `ansible/Q_3_3.yml` : (selon sujet) init + CNI (souvent Flannel) — idempotent (skip si déjà init)
> - `ansible/Q_3_4.yml` : join workers — idempotent (skip si déjà join)


### 3.1 Prérequis Kubernetes sur tous les nœuds

```bash
ansible-playbook -i ansible/openstack.yml ansible/Q_3_1.yml
```

### 3.2 

```bash
ansible-playbook -i ansible/openstack.yml ansible/Q_3_2.yml
```

### 3.3 Lancement du cluster (init + plugin réseau)

Si vous suivez le sujet avec **Flannel**, le `pod-network-cidr` attendu est souvent `10.244.0.0/16`.
Dans l'exécution, le cluster était déjà initialisé → tâches `skipped` (comportement normal et voulu).

```bash
ansible-playbook -i ansible/openstack.yml ansible/Q_3_3.yml
```

### 3.4 Join des workers (si non fait en 3.2)

```bash
ansible-playbook -i ansible/openstack.yml ansible/Q_3_4.yml
```

### 3.x Vérifications Kubernetes (sur le control-plane)

Connexion au control-plane (remplacer l’IP si besoin) :

```bash
ssh debian@<IP_CONTROL_PLANE>
```

Vérifier les nœuds :

```bash
kubectl get nodes -o wide
```

Vérifier les pods système :

```bash
kubectl get pods -n kube-system
```


---

## Partie 4 — Validation (ReplicaSet)

Objectif : déployer un ReplicaSet avec **plus de pods que de nœuds** (ex. 5 pods pour 3 nœuds)
et vérifier la **répartition sur plusieurs machines**.

### 4.1 Manifeste

Fichier : `ansible/replica.yml` (ReplicaSet nginx)

### 4.2 Déploiement (sur le control-plane)

Copier le manifest sur le control-plane (exemple) :

```bash
scp ansible/replica.yml debian@<IP_CONTROL_PLANE>:/home/debian/replica.yml
ssh debian@<IP_CONTROL_PLANE>
```

Appliquer :

```bash
kubectl apply -f /home/debian/replica.yml
kubectl get rs
kubectl get pods -l app=nginx-rs -o wide
```

Validation de la répartition (liste pod -> node) :

```bash
kubectl get pods -l app=nginx-rs -o jsonpath='{range .items[*]}{.metadata.name}{" => "}{.spec.nodeName}{"\n"}{end}'
```

---


![](image.png)

