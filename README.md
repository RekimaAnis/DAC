Sur Master

mysql -u root -p'toor' -e "
USE appdb;
DROP TABLE IF EXISTS test_tp;
CREATE TABLE test_tp(id INT PRIMARY KEY AUTO_INCREMENT, msg VARCHAR(50));
INSERT INTO test_tp(msg) VALUES ('hello');
"


Slave

mysql -u root -p'toor' -e "
USE appdb;
SELECT * FROM test_tp;
"

depuis le client 

mysql -h 172.28.101.76 -P 3306 -u appuser -p'App#2025!' \
    -e "SELECT * FROM appdb.test_tp;"


avant panne :

# Vérifier que le service via le proxy marche
mysql -h 172.28.101.76 -P 3306 -u appuser -p'App#2025!' \
  -e "SELECT @@hostname, DATABASE();"

# Vérifier que la base existe
mysql -h 172.28.101.76 -P 3306 -u appuser -p'App#2025!' \
  -e "SHOW DATABASES LIKE 'appdb';"


Master 

sudo systemctl stop mysql



après panne:
bascule proxy : echo "show stat" | sudo socat stdio /run/haproxy/admin.sock | grep mysql

# La connexion doit toujours fonctionner
mysql -h 172.28.101.76 -P 3306 -u appuser -p'App#2025!' \
  -e "SHOW DATABASES LIKE 'appdb';"


mysql -h 172.28.101.76 -P 3306 -u appuser -p'App#2025!' \
  -e "SELECT @@hostname, DATABASE();"



vandalisme 

sudo rm -f /etc/mysql/mysql.conf.d/mysqld.cnf


