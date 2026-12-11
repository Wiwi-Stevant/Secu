# Labo CTF local

Ce projet fournit un environnement Docker local pour un CTF de cybersécurité.

Il contient :

- OWASP Juice Shop sur `127.0.0.1:3001` ;
- Apache de démonstration sur `127.0.0.1:8080` ;
- Redis, MySQL, Samba et SNMP ;
- un réseau pédagogique ARP avec `host-a`, `host-b` et `host-m`.

Les services sont destinés uniquement aux données factices et aux réseaux Docker de ce projet.

## Architecture

Le fichier `docker-compose.yml` décrit les services de base.

La surcharge `docker-compose.ctf.yml` ajoute :

- les hôtes factices `dmz-10`, `dmz-11` et `dmz-14` ;
- l'accès direct aux réseaux Docker depuis Kali ;
- `host-m` avec Python, Scapy et la capacité `NET_RAW`.

Les réseaux sont :

- `enum21` : DMZ ;
- `enum22` : LAN ;
- `lan` : réseau ARP ;
- `web_edge` : publication locale de Juice Shop et Apache.

## Adresses par défaut

Le fichier `.env.example` contient les adresses par défaut :

```text
ENUM21_SUBNET=172.21.0.0/24
REDIS_IP=172.21.0.13

ENUM22_SUBNET=172.22.0.0/24
MYSQL_IP=172.22.0.12
SAMBA_IP=172.22.0.13
SNMP_IP=172.22.0.14
APACHE_IP=172.22.0.15

LAN_SUBNET=10.9.0.0/24
LAN_HOST_A_IP=10.9.0.5
LAN_HOST_B_IP=10.9.0.6
LAN_HOST_M_IP=10.9.0.105
```

Dans Kali, ces sous-réseaux peuvent déjà être utilisés par Docker. Si un conflit apparaît, copie `.env.example` vers `.env` puis adapte les sous-réseaux et toutes les adresses fixes.

Pour la configuration utilisée dans le CTF :

```text
ENUM21_SUBNET=172.23.0.0/24
DMZ_HOST_10_IP=172.23.0.10
DMZ_HOST_11_IP=172.23.0.11
REDIS_IP=172.23.0.13
DMZ_HOST_14_IP=172.23.0.14

ENUM22_SUBNET=172.24.0.0/24
MYSQL_IP=172.24.0.12
SAMBA_IP=172.24.0.13
SNMP_IP=172.24.0.14
APACHE_IP=172.24.0.15

LAN_SUBNET=10.99.0.0/24
LAN_HOST_A_IP=10.99.0.5
LAN_HOST_B_IP=10.99.0.6
LAN_HOST_M_IP=10.99.0.105
```

## Démarrage

Depuis la racine du projet :

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  up -d --build
```

Pour vérifier la configuration fusionnée :

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  config
```

Pour afficher les conteneurs :

```sh
docker ps
```

Si Docker exige les droits administrateur, ajoute `sudo` devant les commandes `docker`.

## Vérifications

### Services web

```text
http://127.0.0.1:3001
http://127.0.0.1:8080
```

### Redis

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  exec redis redis-cli INFO server
```

### MySQL

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  exec mysql mysql -uroot -penumR0ot \
  -e "SELECT * FROM ctf_lab.credentials;"
```

### Samba

Partage invité :

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  exec samba smbclient //localhost/public -N \
  -c "get policy.txt -"
```

Partage protégé :

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  exec samba smbclient //localhost/staff \
  -U "jdoe%Summer2024!" \
  -c "get staff_roster.txt -"
```

### SNMP

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  exec snmp snmpwalk -v2c -c public -On localhost 1.3.6.1.2.1.1
```

### Session Telnet simulée

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  exec -T host-a sh -c "printf 'seed\ndees\n' | nc host-b 23"
```

Le service Telnet est simulé : les identifiants `seed` / `dees` donnent un message de succès, sans ouvrir de shell.

## Phase ARP

Entre dans Host M :

```sh
docker exec -ti secu-host-m-1 /bin/sh
```

Depuis ce shell :

```sh
cat /sys/class/net/eth0/address
python3 /app/arp_poison.py \
  --interface eth0 \
  --target-ip 10.99.0.5 \
  --spoof-ip 10.99.0.6 \
  --count 5
```

Dans un deuxième terminal, entre dans Host A :

```sh
docker exec -ti secu-host-a-1 /bin/sh
```

Puis vérifie la table ARP avant et après l'attaque :

```sh
arp -n
```

## Sujet CTF

Le guide pratique est disponible dans :

- [CTF-SUJET.md](./CTF-SUJET.md)
- [CTF-SUJET.pdf](./CTF-SUJET.pdf)
- [CTF-CORRIGE.md](./CTF-CORRIGE.md)
- [CTF-CORRIGE.pdf](./CTF-CORRIGE.pdf)

## Arrêt et remise à zéro

Arrêter le laboratoire :

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  down
```

Supprimer aussi les données MySQL :

```sh
docker compose \
  -f docker-compose.yml \
  -f docker-compose.ctf.yml \
  down -v
```

N'utilise `down -v` que si tu acceptes la suppression du volume MySQL.

## Limites

- Apache est une version récente de démonstration, pas une cible vulnérable à CVE-2021-41773.
- La phase ARP réalise uniquement le cache poisoning de la Task 1.
- Le labo ne réalise pas d'interception ou de modification de trafic Telnet.
- Ne lance aucune commande contre une adresse publique, le réseau de l'école ou une machine tierce.
