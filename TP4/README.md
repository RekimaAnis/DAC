# TP4 — Automatisation avec Ansible (Validation par commandes)

---

## Partie 1 — Prise en main

### Objectif
Vérifier que l’infrastructure est accessible et fonctionnelle.

### Vérification de l’inventaire
```bash
ansible-inventory -i inventory.ini --graph
```

### Test de connectivité SSH (Ansible)
```bash
ansible all -i inventory.ini -m ping
```

### Lancement du playbook
```bash
ansible-playbook -i inventory.ini site.yml
```

### Vérification du pare-feu
```bash
sudo ufw status verbose
```

### Vérification du service MySQL (serveur DB)
```bash
systemctl status mysql
```

### Test MySQL depuis le client
```bash
mysql -h <IP_DB_ou_PROXY> -u appuser -p
SHOW DATABASES;
```

---

## Partie 2 — Automatisation et architecture distribuée

### Objectif
Valider la configuration Master / Slave / Proxy.

### Vérification des rôles Ansible
```bash
tree roles/
```

### Vérification des variables de groupes
```bash
ls group_vars/
```

---

### Vérification de la réplication (Slave)
```bash
mysql -u root -p -e "SHOW REPLICA STATUS\G" 2>/dev/null || \
mysql -u root -p -e "SHOW SLAVE STATUS\G"
```

Résultat attendu :
```text
Replica_IO_Running: Yes
Replica_SQL_Running: Yes
```

---

### Vérification des server_id
```bash
mysql -u root -p -e "SHOW VARIABLES LIKE 'server_id';"
```

- Les valeurs doivent être différentes entre master et slave.

---

### Vérification du proxy MySQL
```bash
systemctl status haproxy
```

```bash
ss -lntp | grep 3306
```

---

### Test de connexion via le proxy (client)
```bash
mysql -h <IP_PROXY> -P 3306 -u appuser -p -e "SHOW DATABASES;"
```

![](image.png)
![](image0.png)
![](image4.png)

---

## Partie 3 — Validation

### Test d’idempotence
```bash
ansible-playbook -i inventory.ini site.yml
```

Résultat attendu :
- Pas d’erreur
- Très peu de tâches en `changed`

---

### Arrêt manuel du service MySQL
```bash
sudo systemctl stop mysql
```

```bash
systemctl status mysql
```

Relance d’Ansible :
```bash
ansible-playbook -i inventory.ini site.yml
```

---

### Vandalisme (suppression volontaire)

#### Suppression d’un utilisateur MySQL
```bash
mysql -u root -p -e "DROP USER 'appuser'@'%';"
```

#### Suppression d’un fichier critique
```bash
sudo rm -f /etc/mysql/mysql.conf.d/mysqld.cnf
```

#### Restauration via Ansible
```bash
ansible-playbook -i inventory.ini site.yml
```

#### Vérification finale
```bash
mysql -u appuser -p -e "SHOW DATABASES;"
```

```bash
ls /etc/mysql/mysql.conf.d/
```

![](image7.png)
![](image5.png)
![](image8.png)
![](image9.png)

---

## Conclusion

- Infrastructure fonctionnelle
- Réplication valide
- Proxy opérationnel
- Résilience vérifiée
- Automatisation conforme au TP

