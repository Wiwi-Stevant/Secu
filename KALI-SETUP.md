# Démarrer le labo sur une VM Kali

Le projet utilise Docker Compose v2 et des chemins relatifs : il est conçu pour fonctionner sous Kali Linux. Il a été testé avec Docker Compose, mais pas directement dans une VM Kali. Les images Docker sont téléchargées lors du premier démarrage.

## 1. Installer et démarrer Docker

Dans Kali, installe Docker Engine depuis les dépôts Kali :

```sh
sudo apt update
sudo apt install -y docker.io
sudo systemctl enable --now docker
```

Vérifie que Docker Compose v2 est disponible :

```sh
sudo docker compose version
```

Si la commande indique que `compose` est inconnu, installe le plugin Compose v2 en suivant la [documentation officielle Docker pour Linux](https://docs.docker.com/compose/install/linux/).

Tu peux préfixer les commandes Docker suivantes par `sudo`. Pour ne plus le faire, ajoute ton compte au groupe `docker`, puis déconnecte-toi et reconnecte-toi :

```sh
sudo usermod -aG docker "$USER"
```

Attention : l'accès au groupe `docker` équivaut pratiquement à un accès root sur la VM.

## 2. Cloner le dépôt

Remplace `<URL_DU_DEPOT>` par l'URL Git du projet :

```sh
git clone <URL_DU_DEPOT>
cd <DOSSIER_DU_DEPOT>
```

Vérifie que tu es à la racine du dépôt, là où se trouve le fichier Compose :

```sh
test -f docker-compose.yml && echo "Racine du projet OK"
```

## 3. Vérifier les réseaux et les ports

Les sous-réseaux par défaut du labo sont `172.21.0.0/24`, `172.22.0.0/24` et `10.9.0.0/24`. Vérifie les routes de la VM :

```sh
ip route
```

Docker vérifie aussi le chevauchement avec ses réseaux existants. Pour afficher leurs sous-réseaux :

```sh
sudo docker network inspect $(sudo docker network ls -q) --format '{{.Name}}: {{range .IPAM.Config}}{{.Subnet}} {{end}}'
```

Si `docker compose up` renvoie `Pool overlaps with other one on this address space`, le build des images a réussi, mais un sous-réseau Docker est déjà utilisé. Choisis un sous-réseau libre et modifie dans `.env` le sous-réseau **et toutes les IP fixes du segment concerné**. Le fichier `.env.example` liste les valeurs par défaut.

Dans cette VM, les réseaux existants occupent déjà `172.21.0.0/24`, `172.22.0.0/24` et `10.9.0.0/24`. Si `172.23.0.0/24`, `172.24.0.0/24` et `10.99.0.0/24` sont libres, configure `.env` ainsi :

```sh
cat > .env <<'EOF'
ENUM21_SUBNET=172.23.0.0/24
REDIS_IP=172.23.0.13
ENUM22_SUBNET=172.24.0.0/24
MYSQL_IP=172.24.0.12
SAMBA_IP=172.24.0.13
SNMP_IP=172.24.0.14
APACHE_IP=172.24.0.15
LAN_SUBNET=10.99.0.0/24
LAN_HOST_A_IP=10.99.0.5
LAN_HOST_B_IP=10.99.0.6
LAN_HOST_M_IP=10.99.0.105
EOF
```

Si l'un de ces sous-réseaux est également occupé, remplace-le par un autre bloc libre et adapte ses adresses IP en conservant les derniers octets (`.12`, `.13`, `.14`, `.15` ou `.5`, `.6`, `.105`). Le fichier `.env` local est ignoré par Git. Après avoir corrigé les sous-réseaux, nettoie les ressources partielles du premier essai puis relance :

```sh
sudo docker compose down
sudo docker compose up -d --build
```

Les ports web `8080` et `3001` doivent être libres sur Kali. Ils sont publiés uniquement sur `127.0.0.1` et ne sont donc pas accessibles directement depuis l'hôte physique ou un autre ordinateur.

## 4. Valider et lancer

Depuis la racine du dépôt :

```sh
sudo docker compose config
sudo docker compose up -d --build
sudo docker compose ps
```

La première construction/téléchargement peut prendre quelques minutes. Dans le navigateur de Kali, ouvre :

- <http://127.0.0.1:3001> — OWASP Juice Shop en mode CTF.
- <http://127.0.0.1:8080> — Apache de démonstration.

## 5. Vérifier les services internes

Ces commandes s'exécutent depuis la racine du dépôt :

```sh
sudo docker compose exec redis redis-cli INFO server
sudo docker compose exec mysql mysql -uroot -penumR0ot -e 'SELECT * FROM ctf_lab.credentials;'
sudo docker compose exec samba smbclient //localhost/public -N -c 'ls'
sudo docker compose exec samba smbclient //localhost/staff -U 'jdoe%Summer2024!' -c 'ls'
sudo docker compose exec snmp snmpwalk -v2c -c public -On 172.22.0.14 1.3.6.1.2.1.1
sudo docker compose exec -T host-a sh -c "printf 'seed\ndees\n' | nc host-b 23"
```

Si tu as modifié les sous-réseaux dans `.env`, remplace `172.22.0.14` par la valeur définie pour `SNMP_IP`.

Le service Telnet est simulé : les identifiants `seed` / `dees` valident la connexion, sans ouvrir de shell.

## 6. Arrêter le labo

```sh
sudo docker compose down
```

Cette commande conserve le volume de données MySQL. Pour supprimer aussi ce volume et réinitialiser les données :

```sh
sudo docker compose down -v
```

Le labo reste limité à la VM et à ses réseaux Docker dédiés. Il ne contient pas l'exploitation CVE-2021-41773 ni un outil de MITM/empoisonnement ARP actif.
