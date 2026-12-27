# DAC – Travaux pratiques de M1

Ce dépôt regroupe les **TP 4 à 8**. Le parcours commence par la configuration de serveurs MySQL avec Ansible et la création de machines virtuelles sur OpenStack. Il se poursuit avec Kubernetes, de la découverte de Minikube à la reprise des écritures après une panne de PostgreSQL.

## Accéder aux TP

Cliquez sur le titre d’un TP pour ouvrir son compte rendu, avec les étapes, les commandes et les vérifications. La dernière colonne donne accès aux fichiers à utiliser.

| Compte rendu | Ce que vous allez faire | Fichiers utiles |
| --- | --- | --- |
| [TP 4 – Automatiser MySQL avec Ansible](./TP4/README.md) | Configurer un serveur principal, un réplica, un proxy et un client. Vérifier la réplication et rétablir la configuration après une modification manuelle. | [Playbook](./TP4/ansible/site.yml) · [Rôles Ansible](./TP4/ansible/roles/) |
| [TP 5 – Créer des machines virtuelles sur OpenStack](./TP5/README.md) | Décrire deux machines virtuelles avec OpenTofu, récupérer leurs adresses IP et recréer une machine supprimée. | [Configuration OpenTofu](./TP5/main.tf) |
| [TP 6 – Découvrir Kubernetes avec Minikube](./TP6/README.md) | Lancer PostgreSQL dans un pod, puis utiliser un Deployment, importer les données Netflix et rendre la base accessible via un service NodePort. | [Installation](./TP6/Q1.yml) · [Pod](./TP6/Q2.yml) · [Deployment](./TP6/Q3.yml) · [Service](./TP6/Q4.yml) |
| [TP 7 – Construire un cluster Kubernetes sur OpenStack](./TP7/README.md) | Créer trois machines virtuelles avec OpenTofu, configurer le cluster avec Ansible et kubeadm, puis vérifier la répartition des pods entre les nœuds. | [OpenTofu](./TP7/tofu/main.tf) · [Ansible](./TP7/ansible/) · [ReplicaSet](./TP7/ansible/replica.yml) |
| [TP 8 – Assurer la haute disponibilité de PostgreSQL](./TP8/README.md) | Déployer un serveur principal et des réplicas sur Kubernetes. Simuler une panne, promouvoir un réplica et rediriger les écritures vers le nouveau serveur principal. | [Déploiement](./TP8/Q1/) · [Bascule](./TP8/Q2/) · [Script de bascule](./TP8/Q2/failover.sh) |

## Par où commencer ?

- **Pour découvrir Kubernetes**, commencez par le [TP 6](./TP6/README.md). Minikube permet de travailler sur une seule machine.
- **Pour déployer un cluster sur plusieurs machines**, les [TP 4](./TP4/README.md) et [5](./TP5/README.md) présentent les deux outils réutilisés dans le [TP 7](./TP7/README.md). OpenTofu crée les machines et Ansible les configure.
- **Pour tester la reprise après une panne**, le [TP 8](./TP8/README.md) s’appuie sur un cluster Kubernetes opérationnel, comme celui du TP 7.
