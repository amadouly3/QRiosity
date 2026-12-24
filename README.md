# QRiosity — Application web de gestion d'exposition

Application web de gestion d'une exposition consacrée à la **culture, l'histoire et les traditions du peuple peul**.
Projet individuel réalisé en **Licence 3 Informatique** à l'Université de Bretagne Occidentale (UBO, Brest), 2026, à partir d'un cahier des charges fourni par l'enseignant.

**Technologies :** PHP 8 · CodeIgniter 4 (MVC) · MariaDB · SQL/PSM · Bootstrap 5 · JavaScript

## Aperçu

| Galerie des œuvres | Fiche d'une œuvre |
|---|---|
| ![Galerie des œuvres](docs/captures/galerie.jpg) | ![Fiche d'une œuvre](docs/captures/fiche_oeuvre.jpg) |
| **Gestion des comptes (administrateur)** | **Tickets des visiteurs (organisateur)** |
| ![Gestion des comptes](docs/captures/admin_comptes.jpg) | ![Tickets des visiteurs](docs/captures/organisateur_tickets.jpg) |

*Captures réalisées en local avec les données de démonstration.*

---

## Fonctionnalités

### Front office (visiteurs)
- Galerie des œuvres et fiche détaillée de chaque œuvre, accessible via un code aléatoire de 12 caractères (redirection vers la galerie si le code est absent).
- QR codes imprimables : chaque œuvre possède un QR code (`docs/oeuvres_qrcodes.pdf`) qui ouvre sa fiche. Les codes pointent vers le serveur de l'université, accessible uniquement depuis son réseau ; en local, la même fiche s'ouvre avec `/oeuvre/<code>`.
- Actualités de l'exposition.
- Livre d'or : un visiteur laisse un commentaire grâce au matricule et au mot de passe de son ticket (délai de 3 heures, un seul commentaire par ticket).

### Back office
- **Connexion et sessions** : formulaire avec messages d'erreur, session (pseudo + rôle), menus différents selon le rôle, déconnexion, pages protégées.
- **Profil** : consultation et modification (prénom, nom, mot de passe avec confirmation).
- **Administrateur** : liste des comptes, création d'un compte, activation / désactivation d'un profil.
- **Organisateur** : liste des tickets visiteurs avec leur commentaire, génération de 1 à 10 tickets, suppression d'un ticket, modération des commentaires.

| Route | Rôle | Description |
|---|---|---|
| `compte/connecter` | Tous | Formulaire de connexion |
| `compte/accueil` | A / O | Accueil du back office |
| `compte/modifier_profil` | A / O | Modification du profil |
| `compte/lister`, `creer`, `moderer` | A | Gestion des comptes et des profils |
| `ticket/lister`, `generer`, `supprimer`, `moderer` | O | Gestion des tickets et des commentaires |

*A = administrateur, O = organisateur.*

---

## Base de données

13 tables (comptes, profils, tickets, visiteurs, commentaires, exposants, œuvres, actualités, langues, traductions…) et une logique métier placée en partie côté SQL :

| Objet | Type | Rôle |
|---|---|---|
| `connexion(p_pseudo, p_mdp)` | Fonction | Vérifie le pseudo et le mot de passe haché + salé d'un compte au profil activé |
| `tik_commentaire(...)` | Procédure | Ajoute le commentaire d'un visiteur après vérification du ticket (existence, délai de 3 h, doublon) |
| `supprimer_un_ticket(p_tik_id)` | Procédure | Supprime le commentaire puis le ticket (ordre imposé par les clés étrangères) |
| `attribuer_matricule` | Trigger `BEFORE INSERT` | Attribue automatiquement un matricule aléatoire à chaque nouveau ticket |
| `supprimer_visiteur_sans_ticket` | Trigger `AFTER DELETE` | Supprime le visiteur quand il n'a plus aucun ticket |
| `v_tickets_visiteurs_commentaires` | Vue | Regroupe tickets, visiteurs et commentaires (`LEFT JOIN`) pour l'espace organisateur |

**Conception :** le diagramme de classes UML (`docs/diagramme_UML_BDD.uxf`, à ouvrir avec UMLet) et le schéma relationnel (`docs/schema_relationnel.mwb`, à ouvrir avec MySQL Workbench) sont fournis dans le dossier `docs/`.

**Sécurité :** les mots de passe ne sont jamais stockés en clair. Ils sont hachés avec un sel : `SHA2(CONCAT('Qriosity#', mot_de_passe), 256)`.

---

## Installation en local

**Prérequis :** PHP 8.1+ (extensions `intl`, `mbstring`, `mysqli`), MariaDB 10.10+ (ou 11.x).

```bash
# 1. Récupérer le projet
git clone https://github.com/amadouly3/QRiosity.git
cd QRiosity

# 2. Créer la base et importer la structure + les données de démonstration
mariadb -u root -p -e "CREATE DATABASE qriosity CHARACTER SET utf8mb4 COLLATE utf8mb4_uca1400_ai_ci;"
mariadb -u root -p qriosity < database/qriosity.sql

# 3. Configurer l'accès à la base
cp .env.example ci/.env
# puis renseigner votre utilisateur et votre mot de passe MariaDB dans ci/.env

# 4. Lancer l'application
cd ci
chmod -R 775 writable
php spark serve
```

Ouvrir ensuite <http://localhost:8080>, puis `compte/connecter` pour le back office.

### Comptes de démonstration (base locale uniquement)

| Pseudo | Rôle | Mot de passe |
|---|---|---|
| `gestionnaire@qriosity.fr` | Administrateur principal | `Admin#Demo2026` |
| `admin2@qriosity.fr` | Administrateur | `Admin#Demo2026` |
| `organisateur1@qriosity.fr` | Organisateur | `Orga#Demo2026` |
| `organisateur3@qriosity.fr` | Organisateur (profil désactivé : connexion refusée) | `Orga#Demo2026` |

Les données de démonstration sont fictives (noms inventés, adresses en `@example.com`).

---

## Organisation du code

```
ci/
├── app/
│   ├── Controllers/   Accueil, Compte, Oeuvre, Actualite, Livreor…
│   ├── Models/        Db_model.php : toutes les requêtes SQL
│   ├── Views/         pages et gabarits (front office Creative, back office Spark Admin)
│   └── Config/        Routes.php, Database.php…
└── public/            point d'entrée et ressources Bootstrap
database/
└── qriosity.sql       structure, fonctions, procédures, triggers, vue et données de démo
docs/
├── captures/                captures d'écran de l'application
├── diagramme_UML_BDD.uxf    diagramme UML de la base (UMLet)
├── oeuvres_qrcodes.pdf      QR codes imprimables des œuvres
└── schema_relationnel.mwb   schéma relationnel (MySQL Workbench)
```

## Pistes d'amélioration

- Gestion complète des comptes (consultation, modification, suppression).
- Limitation des tentatives de connexion.
- Passage des requêtes SQL au Query Builder de CodeIgniter (requêtes préparées).
- Pagination et recherche dans les listes.
- Gestion des exposants et des œuvres depuis le back office, traductions, statistiques de fréquentation.

---

**Auteur :** Amadou Ly — étudiant en L3 Informatique (UBO) · [LinkedIn](https://www.linkedin.com/in/amadou-ly-4627b7301)
