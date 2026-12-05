# Parcours CTF — TPs réalisés

Parcours pratique, sans corrigé ni réponse de flag. Les objectifs suivent uniquement les travaux annoncés comme réalisés :

- TP2 : missions 1, 2 et 3 ;
- TP3 : exercice 1 ;
- TP4 : missions 1, 2 et 3 ;
- TP5 : missions 1, 2, 2b et 3.

Garde tes preuves et tes réponses dans tes notes. Ne teste que les services de ce projet.

## Règles d'accès au labo

Les services Redis, SMB, SNMP et MySQL ne sont pas publiés sur Kali. Exécute leurs outils dans le conteneur concerné, depuis Kali, avec `docker exec -ti <nom_exact_du_conteneur>`.

Les noms ci-dessous correspondent à ceux affichés dans ton `docker ps`. Si tu lances le projet depuis un dossier avec un autre nom, relève d'abord les noms réels :

```sh
docker ps --format 'table {{.Names}}\t{{.Image}}'
```

Pour ouvrir un shell :

```sh
docker exec -ti secu-redis-1 /bin/sh
```

Utilise `/bin/bash` si l'image le fournit ; les conteneurs Alpine n'ont généralement que `/bin/sh`.

## 0. Démarrer

Depuis la racine du projet :

```sh
docker compose up -d --build
docker compose ps
```

Si une erreur de chevauchement de réseau apparaît, corrige `.env` en suivant [KALI-SETUP.md](./KALI-SETUP.md). Les noms DNS des services Compose (`redis`, `mysql`, `samba`, `snmp`, `host-a`, `host-b`) évitent de dépendre des adresses IP personnalisées.

## Phase 1 — TP2 : reconnaissance et inspection des services

### Mission 1 — Cartographier ce que le labo expose

1. Observe les services démarrés avec `docker compose ps`.
2. Relève les services accessibles par les outils fournis dans leurs conteneurs.
3. Pour chaque observation, note le service, le protocole, l'information obtenue et la limite de ce que tu peux en conclure.
4. Interroge Redis depuis son conteneur :

```sh
docker exec -ti secu-redis-1 redis-cli INFO server
```

**Limite de cette architecture :** la découverte d'hôtes avec Nmap depuis Kali, demandée dans l'énoncé original, n'est pas reproduite ici. Aucun conteneur scanner n'est fourni et les réseaux ne sont pas exposés à Kali.

### Mission 2 — SMB, MySQL et SNMP

#### SMB : comparer invité et compte autorisé

Ouvre un shell dans Samba :

```sh
docker exec -ti secu-samba-1 /bin/sh
```

Dans le conteneur, liste les partages et ouvre le partage public :

```sh
smbclient -L //localhost -N
smbclient //localhost/public -N
```

Dans l'invite `smb: \>`, utilise `ls`, récupère le fichier utile, puis `exit`. Pour le partage protégé, cherche d'abord les indices fournis par le labo, puis teste le compte autorisé avec `smbclient -U <utilisateur>`.

À noter : quels fichiers sont accessibles sans compte ? Quelle différence observes-tu avec le partage protégé ? Quelle information est sensible et quelle protection préserverait l'accès légitime ?

#### MySQL : inspecter les données avec le compte fourni

Le compte d'inspection est celui défini pour le labo. Ouvre le client directement dans le conteneur :

```sh
docker exec -ti secu-mysql-1 mysql -uroot -penumR0ot
```

Dans le prompt SQL, explore les bases, les tables et les données, puis quitte avec `exit`.

À noter : quels secrets ou renseignements sont stockés ? L'accès utilisé prouve-t-il qu'un utilisateur invité peut les lire ? Distingue clairement les faits prouvés des hypothèses.

#### SNMP : relever le profil système

```sh
docker exec -ti secu-snmp-1 snmpwalk -v2c -c public -On localhost 1.3.6.1.2.1.1
```

Relève les informations système exposées. Explique pourquoi une communauté par défaut ne constitue pas un contrôle d'accès suffisant et quelles limites réseau sont en place dans ce labo.

### Mission 3 — Apache : vérifier la variante fournie

Le service de démonstration est disponible sur <http://127.0.0.1:8080>. Observe sa réponse et ce qu'indique sa page.

**Limite obligatoire :** cet Apache récent n'est pas vulnérable à CVE-2021-41773. La traversée de répertoire de l'énoncé original et son flag ne sont donc pas réalisables sur cette variante.

## Phase 2 — TP3, exercice 1 : ARP et session Telnet simulée

Le segment pédagogique contient `host-a`, `host-b` et `host-m`. Seule la session Telnet est simulée :

```sh
docker exec -ti secu-host-a-1 /bin/sh
nc host-b 23
```

Observe le dialogue, puis entre les identifiants découverts pendant le parcours. Note quelles informations sont échangées et pourquoi un protocole en clair est risqué.

**Limite obligatoire :** `host-m` n'est pas privilégié et ne fournit ni Scapy ni outils d'empoisonnement ARP. La manipulation des caches ARP, la capture MITM et l'altération de paquets de l'exercice SEED ne sont pas réalisées par cette variante.

## Phase 3 — TP4 : injections dans Juice Shop

Juice Shop est publié sur l'interface locale de Kali : ouvre <http://127.0.0.1:3001> et le tableau de score (`/#/score-board`) dans le navigateur. Travaille uniquement dans cette instance, avec des données de test. Utilise les défis et leurs indices pour guider tes recherches ; ne copie pas une solution toute faite.

### Mission 1 — Authentification

Explore le défi d'authentification indiqué par le tableau de score. Compare une tentative normale et le comportement obtenu dans l'application. Note ce que le serveur semble vérifier et la défense appropriée.

### Mission 2 — Recherche et données

Repère la recherche de produits et le défi associé. Observe les requêtes de l'application avec les outils de développement ou Burp, puis suis les indices du défi. Note quelles données deviennent visibles et pourquoi les erreurs détaillées sont risquées.

### Mission 3 — XSS

Explore d'abord le défi DOM, puis le défi portant sur du contenu persistant. Utilise un compte de test et observe dans quel navigateur le contenu est interprété.

À noter : qui fournit le contenu, où est-il conservé et qui le fait exécuter ? Quelle correction côté application empêcherait son interprétation comme du code ?

La finale BeEF du PDF TP4 n'est pas incluse dans le périmètre annoncé.

## Phase 4 — TP5 : contrôle d'accès et logique métier

Reste dans Juice Shop et suis les défis correspondants sur le tableau de score. Crée un compte de test lorsque le défi le demande.

### Mission 1 — Panier d'un autre utilisateur (IDOR)

Observe l'identifiant de ton panier dans le navigateur, puis suis l'indice du défi. Note quelle vérification d'appartenance devrait être faite côté serveur.

### Mission 2 — Connexion administrateur

Étudie le contrôle des tentatives de connexion et les indices du défi. Note les faiblesses de politique de mot de passe et de limitation des tentatives. N'effectue pas de campagne automatisée de devinette de mots de passe.

### Mission 2b — Création d'un compte avec des droits élevés

Observe la requête d'inscription de ton compte de test dans les outils du navigateur ou Burp. À partir du défi, détermine quelles propriétés devraient être fixées exclusivement côté serveur et documente le contrôle manquant, sans recopier de requête de solution dans ce guide.

### Mission 3 — Logique métier du panier

Observe les quantités acceptées par l'interface et le résultat d'une commande de test. Suis l'indice du défi pour évaluer la validation côté serveur et note quelle règle métier devrait être imposée.

Les défis de compétition HPP/CSRF, la démonstration JWT et les exercices supplémentaires TP5 ne font pas partie des missions annoncées comme réalisées.

## Fiche de résultats

Pour chaque mission, note :

| Mission | Preuve observée | Condition d'accès | Impact | Protection proposée |
|---|---|---|---|---|
| | | | | |

Une bonne conclusion sépare les faits observés des suppositions et propose une protection qui conserve les usages légitimes.

## Arrêter le labo

```sh
docker compose down
```

Cette commande conserve les données MySQL. Pour les effacer et réinitialiser le labo :

```sh
docker compose down -v
```
