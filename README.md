# Labo CTF local

Ce projet regroupe des services de démonstration volontairement faibles et OWASP Juice Shop dans des réseaux Docker privés. Les ports HTTP publiés sont liés à `127.0.0.1`; les services d'énumération et le segment réseau pédagogique ne sont pas publiés sur l'hôte.

## Limites de sécurité

Le service sur le port 8080 est un Apache récent de démonstration, **pas** une image vulnérable à CVE-2021-41773. L'interception ARP/MITM active, les capacités réseau privilégiées et les outils de spoofing ne sont pas fournis. `host-m` est un conteneur non privilégié sans capacités supplémentaires, isolé avec `host-a` et le service Telnet simulé. Ces choix évitent de transformer le labo en kit réutilisable contre d'autres réseaux.

Utilisez uniquement les données factices et les services de ce labo. Les réseaux d'énumération et le segment pédagogique sont internes; `web_edge` est un bridge non routable vers l'extérieur par masquerading désactivé, utilisé uniquement pour les publications locales. Ne publiez pas d'autres ports et ne connectez pas les conteneurs à un réseau Docker existant.

## Arborescence

```text
.
├── .env.example
├── .gitignore
├── docker-compose.yml
├── README.md
├── KALI-SETUP.md
├── PARCOURS-EXERCICES.md
├── services
│   ├── apache-demo
│   │   ├── Dockerfile
│   │   └── index.html
│   ├── mysql
│   │   └── init.sql
│   ├── host-a
│   │   └── Dockerfile
│   ├── samba
│   │   ├── Dockerfile
│   │   ├── entrypoint.sh
│   │   ├── smb.conf
│   │   ├── public
│   │   │   └── policy.txt
│   │   └── staff
│   │       └── staff_roster.txt
│   ├── snmp
│   │   ├── Dockerfile
│   │   └── snmpd.conf
│   └── telnet-sim
│       ├── Dockerfile
│       └── server.py
└── volumes
    └── .gitkeep
```

## Démarrage

Prérequis : Docker Engine (ou Docker Desktop) avec le plugin Compose v2. Pour Kali Linux, voir [KALI-SETUP.md](./KALI-SETUP.md).
Pour un parcours guidé sans corrigé, voir [PARCOURS-EXERCICES.md](./PARCOURS-EXERCICES.md).

```sh
docker compose config
docker compose up -d --build
docker compose ps
```

Juice Shop est disponible sur <http://127.0.0.1:3001>. Le mode CTF est activé (`NODE_ENV=ctf`) et son tableau de score est accessible depuis l'application. Apache de démonstration répond sur <http://127.0.0.1:8080>.

## Vérifications

Les services qui ne sont pas publiés se vérifient depuis leur propre réseau Docker :

```sh
# Redis : INFO doit retourner les informations du serveur
docker compose exec redis redis-cli INFO server

# MySQL : consulter le jeu de données factice
docker compose exec mysql mysql -uroot -penumR0ot -e "SELECT * FROM ctf_lab.credentials;"

# Partage invité Samba
docker compose exec samba smbclient //localhost/public -N -c "get policy.txt -"

# Partage protégé (mot de passe de démonstration)
docker compose exec samba smbclient //localhost/staff -U "jdoe%Summer2024!" -c "get staff_roster.txt -"

# SNMPv2c : OID système
docker compose exec snmp snmpwalk -v2c -c public -On localhost 1.3.6.1.2.1.1

# Service Telnet simulé, joignable seulement depuis le segment 10.9.0.0/24
docker compose exec host-a nc host-b 23
```

Le service Telnet est volontairement simulé : après validation des identifiants `seed` / `dees`, il renvoie un message de succès sans ouvrir de shell.

## Arrêt et remise à zéro

```sh
docker compose down
```

Les données MySQL persistent dans le volume `mysql_data`. Pour supprimer ce volume et recréer les données d'initialisation :

```sh
docker compose down -v
docker compose up -d --build
```

N'utilisez `down -v` que si vous acceptez la suppression des volumes de données de ce projet.
