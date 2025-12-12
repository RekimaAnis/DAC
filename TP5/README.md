# TP5 — Provisionnement avec OpenTofu (OpenStack)

Ce README explique comment **reproduire** le TP, appliquer la configuration OpenTofu, et **valider chaque exigence** du cahier des charges.

---

## 1) Pré-requis : exécuter OpenTofu sans installation (Docker)

Sur les machines de la fac, on n’a pas les droits d’installation.  
On utilise donc OpenTofu via Docker.

### 1.1 Vérifier que Docker fonctionne

```bash
docker ps
docker run --rm hello-world
```

### 1.2 Lancer OpenTofu via Docker

Depuis `tp5/` :

```bash
cd tp5

docker run --rm -it \
  -v "$PWD":/workspace \
  -w /workspace \
  ghcr.io/opentofu/opentofu:latest \
  version
```

---

## 2) Gestion des secrets (pas de mot de passe en clair)

Le sujet impose de ne pas stocker de mots de passe dans le code.

### 2.1 Fichier `.env`

Créer `tp5/.env` :

```env
TF_VAR_username=username
TF_VAR_password=password
TF_VAR_ssh_key_name=ssh_name
```

---

## 3) Commandes OpenTofu

Toutes les commandes sont exécutées depuis `tp5/`.

### 4.1 Initialisation

```bash
docker run --rm -it \
  -v "$PWD":/workspace -w /workspace \
  --env-file .env \
  ghcr.io/opentofu/opentofu:latest \
  init
```

### 4.2 Plan

```bash
docker run --rm -it \
  -v "$PWD":/workspace -w /workspace \
  --env-file .env \
  ghcr.io/opentofu/opentofu:latest \
  plan
```

### 4.3 Apply

```bash
docker run --rm -it \
  -v "$PWD":/workspace -w /workspace \
  --env-file .env \
  ghcr.io/opentofu/opentofu:latest \
  apply
```

---

## 5) Validation des exigences

### 5.1 Récupération des IP

![](image.png)

### 5.3 Recréation automatique d’une VM supprimée

- Supprimer une VM depuis le cloud
- Relancer :

```bash
docker run --rm -it \
  -v "$PWD":/workspace -w /workspace \
  --env-file .env \
  ghcr.io/opentofu/opentofu:latest \
  apply
```

![](image0.png)

### 5.4 Idempotence

```bash
docker run --rm -it \
  -v "$PWD":/workspace -w /workspace \
  --env-file .env \
  ghcr.io/opentofu/opentofu:latest \
  plan
```

Résultat attendu : **No changes**.



