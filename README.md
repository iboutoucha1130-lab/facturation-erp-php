<div align="center">

  <img src="assets/images/logo.png" alt="Logo efacture-maroc" width="90" />

  <h1>Facturation ERP PHP — <code>efacture-maroc</code></h1>

  <p>
    <strong>Application web PHP/MySQL de facturation et de gestion commerciale bilingue (FR / AR RTL) conçue pour les TPE et PME marocaines.</strong>
  </p>

  <p>
    <img src="https://img.shields.io/badge/PHP-Backend-777BB4?style=for-the-badge&logo=php&logoColor=white" alt="PHP" />
    <img src="https://img.shields.io/badge/MySQL-InnoDB%20%7C%20utf8mb4-4479A1?style=for-the-badge&logo=mysql&logoColor=white" alt="MySQL" />
    <img src="https://img.shields.io/badge/Langues-FR%20%7C%20AR%20(RTL)-006233?style=for-the-badge" alt="FR et AR RTL" />
    <img src="https://img.shields.io/badge/Devise-MAD%20(DH)-C1272D?style=for-the-badge" alt="MAD DH" />
    <img src="https://img.shields.io/badge/Base%20SQL-efacture__db.sql-2EA043?style=for-the-badge" alt="Base SQL incluse" />
  </p>

  <p>
    <a href="#présentation">Présentation</a> •
    <a href="#aperçu-visuel">Captures d'écran</a> •
    <a href="#fonctionnalités">Fonctionnalités</a> •
    <a href="#architecture-du-projet">Architecture</a> •
    <a href="#installation-et-démarrage-rapide">Installation</a> •
    <a href="#base-de-données">Base de données</a>
  </p>

</div>

---

## Présentation

**`facturation-erp-php`** centralise le cycle commercial et comptable d'une entreprise marocaine dans une seule interface web : **devis, factures, encaissements, clients, prospects, responsables, catalogue produits/services, stock et livres comptables mensuels**.

L'application est pensée pour le contexte marocain :

- **Conformité locale** : gestion de l'**ICE** (15 chiffres), calcul de la **TVA** (20 % par défaut) et affichage des montants en **dirhams (DH / MAD)**.
- **Expérience bilingue native** : bascule instantanée entre le **français (LTR)** et l'**arabe (RTL)** via des dictionnaires dédiés (`lang/fr.php` et `lang/ar.php`).
- **Déploiement clé en main** : le script `efacture_db.sql` crée automatiquement le schéma complet et charge un jeu de données de démonstration réaliste.

---

## Aperçu visuel

### Tableau de bord analytique — Français (LTR) & Arabe (RTL)

| Version française (LTR) | Version arabe (RTL) |
| :---: | :---: |
| ![Tableau de bord en français](screenshots/01-dashboard-fr.png) | ![Tableau de bord en arabe RTL](screenshots/02-dashboard-ar.png) |
| *Compteurs globaux, courbe du chiffre d'affaires sur 6 mois et activité récente* | *Interface miroir complète en arabe (`RTL`) avec les mêmes indicateurs en temps réel* |

### Gestion des factures

![Gestion des factures](screenshots/03-factures.png)

*Filtrage multicritères (statut, client, période), suivi des dates d'échéance, montants TTC en DH et badges de statut (`Brouillon`, `Envoyée`, `Payée`, `Impayée`).*

### Gestion des paiements

![Gestion des paiements](screenshots/04-paiements.png)

*Enregistrement des règlements partiels ou totaux avec traçabilité du mode de paiement (`virement`, `chèque`, `espèces`, `carte`), de la référence bancaire/CMI et des actions de consultation/édition.*

### Gestion du stock et alertes de seuil

![Gestion du stock](screenshots/05-stock.png)

*Suivi de l'inventaire par emplacement et prix unitaire avec signalement visuel automatique : lignes surlignées en jaune en cas de **seuil bas** et en rouge en cas de **rupture**.*

### Livres comptables mensuels

![Livres comptables](screenshots/06-livres-comptables.png)

*Synthèse mensuelle automatique regroupant le nombre de factures, devis, paiements et le montant global par période, avec accès au détail de chaque registre.*

---

## Fonctionnalités

| Module | Capacités clés | Pages principales |
| :--- | :--- | :--- |
| **Tableau de bord** | Compteurs documents / contacts / gestion, graphique CA et volume d'opérations sur 6 mois, moyenne par opération et flux d'activité récente | `dashboard.php` |
| **Facturation** | Création, édition, consultation, suppression, filtrage par statut/client/dates, calcul HT/TVA/TTC, suivi d'échéance | `factures.php`, `facture_create.php`, `facture_edit.php`, `facture_view.php` |
| **Devis** | Cycle complet des offres commerciales (`en-cours`, `accepté`, `refusé`) et conversion directe d'un devis en facture | `devis.php`, `devis_create.php`, `devis_edit.php`, `devis_view.php`, `facturer.php` |
| **Paiements** | Suivi des encaissements liés aux factures (`virement`, `chèque`, `espèces`, `carte` / références CMI & banques), notes et justificatifs | `paiements.php`, `paiement_create.php`, `paiement_edit.php`, `paiement_view.php` |
| **Clients & ICE** | Répertoire des sociétés avec coordonnées complètes et identifiant commun de l'entreprise (`ICE` à 15 chiffres) | `clients.php`, `client_create.php`, `client_edit.php` |
| **Prospects (CRM)** | Suivi des opportunités par source et par statut (`nouveau`, `contacté`, `suivi`, `converti`) | `prospects.php`, `prospects_create.php`, `prospects_edit.php` |
| **Responsables** | Gestion de l'équipe, des rôles et des permissions d'accès aux modules (`actif` / `inactif`) | `responsables.php`, `responsable_create.php`, `responsable_edit.php` |
| **Produits & Services** | Catalogue par catégorie (service, logiciel, matériel, formation, maintenance…) avec gestion d'images | `produits.php`, `produit_create.php`, `produit_edit.php` |
| **Stock** | Quantités disponibles, seuils d'alerte, emplacements et mise en évidence automatique des stocks bas / ruptures | `stock.php`, `includes/stock_action.php` |
| **Livres comptables** | Registre mensuel consolidé des transactions (factures, devis, paiements) et consultation détaillée | `livres_comptables.php`, `livre_detail.php` |
| **Comptes & Paramètres** | Authentification, inscription, mot de passe oublié, édition du profil, préférences et changement de langue FR/AR | `login.php`, `register.php`, `logout.php`, `forgot_password.php`, `info_edit.php`, `parametres.php` |
| **Pages vitrine** | Accueil, offres tarifaires, formulaire de contact, CGU et mentions légales | `index.php`, `tarifs.php`, `contact.php`, `process_contact.php`, `cgu.php`, `mentions-legales.php` |

---

## Technologies utilisées

| Couche | Technologie |
| :--- | :--- |
| **Backend** | PHP (architecture modulaire avec inclusions réutilisables) |
| **Base de données** | MySQL / MariaDB (moteur `InnoDB`, encodage `utf8mb4_unicode_ci`) |
| **Frontend** | HTML5, CSS3, JavaScript (interface responsive, support `LTR` / `RTL`) |
| **Internationalisation** | Fichiers de langue PHP (`lang/fr.php`, `lang/ar.php`) & gestionnaire `includes/set_language.php` |
| **Environnement local** | Apache & MySQL via XAMPP |

---

## Architecture du projet

```text
facturation-erp-php/
├── assets/
│   └── images/
│       └── logo.png                  # Logo de l'application
├── includes/
│   ├── config.php                    # Configuration générale
│   ├── db_connection.php             # Connexion à la base MySQL
│   ├── footer.php                    # Pied de page commun
│   ├── functions.php                 # Fonctions métier partagées
│   ├── header.php                    # En-tête & navigation FR/AR
│   ├── helpers.php                   # Utilitaires d'affichage/formatage
│   ├── set_language.php              # Changement de langue en session
│   ├── stock_action.php              # Traitements liés au stock
│   └── translation.php               # Moteur de traduction
├── lang/
│   ├── ar.php                        # Traductions arabes (RTL)
│   └── fr.php                        # Traductions françaises (LTR)
├── screenshots/                      # Captures d'écran du README
│   ├── 01-dashboard-fr.png
│   ├── 02-dashboard-ar.png
│   ├── 03-factures.png
│   ├── 04-paiements.png
│   ├── 05-stock.png
│   └── 06-livres-comptables.png
├── uploads/
│   └── products/                     # Images importées des produits
├── efacture_db.sql                   # Schéma complet + données de démo
├── index.php / dashboard.php         # Accueil & tableau de bord
├── factures.php / facture_*.php      # Module Factures
├── devis.php / devis_*.php / facturer.php  # Module Devis & conversion
├── paiements.php / paiement_*.php    # Module Paiements
├── clients.php / client_*.php        # Module Clients
├── prospects.php / prospects_*.php   # Module Prospects
├── responsables.php / responsable_*.php    # Module Responsables & rôles
├── produits.php / produit_*.php      # Catalogue Produits / Services
├── stock.php                         # Suivi de stock & alertes
├── livres_comptables.php / livre_detail.php # Livres comptables
├── login.php / logout.php / register.php / forgot_password.php
├── info_edit.php / parametres.php    # Profil & paramètres utilisateur
├── tarifs.php / contact.php / process_contact.php / cgu.php / mentions-legales.php
├── helpers.php
└── README.md
```

---

## Installation et démarrage rapide

### 1. Prérequis

- **XAMPP** (ou tout environnement équivalent avec **Apache**, **PHP** et **MySQL / MariaDB**).
- **Git** pour cloner le dépôt.
- Un navigateur web récent.

### 2. Cloner le dépôt

Placez le projet dans le dossier `htdocs` de votre installation XAMPP :

```bash
cd /chemin/vers/xampp/htdocs
git clone [https://github.com/iboutoucha1130-lab/facturation-erp-php.git](https://github.com/iboutoucha1130-lab/facturation-erp-php.git)
```

*(Sous Windows avec XAMPP sur `D:\`, par exemple : `cd D:\xampp\htdocs`.)*

### 3. Importer la base de données

1. Démarrez **Apache** et **MySQL** depuis le panneau de contrôle XAMPP.
2. Ouvrez **phpMyAdmin** : `http://localhost/phpmyadmin`.
3. Allez dans l'onglet **Importer**, sélectionnez le fichier **`efacture_db.sql`** à la racine du projet, puis cliquez sur **Importer** (ou **Exécuter**).

Le script crée automatiquement la base `efacture_db` (encodage `utf8mb4_unicode_ci`), les 12 tables relationnelles et le jeu de données de démonstration.

### 4. Vérifier la configuration

Ouvrez `includes/db_connection.php` et vérifiez que vos identifiants MySQL locaux correspondent (par défaut sous XAMPP : hôte `localhost`, utilisateur `root`, mot de passe vide, base `efacture_db`). Contrôlez également `includes/config.php` selon votre environnement.

### 5. Lancer l'application

Accédez à l'application depuis votre navigateur :

```text
http://localhost/facturation-erp-php/
```

*(Si vous avez renommé le dossier local en `e-facture`, ouvrez `http://localhost/e-facture/`.)*

### Compte de démonstration

| Champ | Valeur |
| :--- | :--- |
| **Email** | `i.boutoucha1130@uca.ac.ma` |
| **Mot de passe** | Défini dans `efacture_db.sql` *(ou créez directement un nouveau compte via `register.php`)* |

---

## Base de données

Le fichier `efacture_db.sql` définit **12 tables InnoDB** reliées par clés étrangères (`ON DELETE CASCADE` lorsque pertinent) et isolées par utilisateur (`user_id`) :

| Domaine | Tables |
| :--- | :--- |
| **Comptes & sessions** | `utilisateurs`, `remember_tokens` |
| **CRM & équipe** | `clients`, `prospects`, `responsables` |
| **Catalogue & inventaire** | `produits`, `stock` |
| **Commercial** | `devis`, `devis_lignes` |
| **Facturation & trésorerie** | `factures`, `facture_lignes`, `paiements` |

### Jeu de données de démonstration inclus

- **14 factures** réparties sur 6 mois (juillet à décembre 2026) couvrant tous les statuts (`brouillon`, `envoyee`, `payee`, `impayee`).
- **8 devis** (`en-cours`, `accepte`, `refuse`) et **12 paiements** (`virement`, `cheque`, `especes`, `carte`).
- **10 clients** marocains (avec `ICE` à 15 chiffres), **8 prospects** et **4 responsables**.
- **12 produits/services** et **10 lignes de stock** illustrant les états normal, alerte basse et rupture.
- **34 écritures agrégées** dans les livres comptables sur 6 périodes mensuelles (`363 640,00 DH` de chiffre d'affaires de démonstration sur le tableau de bord).

---

## Sécurité & déploiement

Les paramètres fournis visent un usage **local / démonstration**. Avant toute mise en production :

- Remplacez le mot de passe du compte de démonstration par un hash robuste généré via `password_hash()` (compatible `password_verify()`).
- Utilisez des identifiants MySQL dédiés et sécurisés dans `includes/db_connection.php`.
- Activez **HTTPS** et restreignez l'accès aux fichiers de configuration et au dossier `uploads/`.
- Ne publiez jamais de clés SMTP ou de secrets réels dans `includes/config.php`.

---

## Améliorations envisagées

- Export **PDF** natif et impression optimisée des factures, devis et reçus de paiement.
- Envoi automatique des factures et relances d'impayés par e-mail (SMTP).
- Harmonisation des quelques clés de traduction restantes sur les écrans secondaires (ex. statut `en-cours` des devis et placeholders du formulaire de contact arabe).
- Intégration effective d'une passerelle de paiement en ligne (ex. CMI).
- Ajout d'un export CSV/Excel des livres comptables et du journal de TVA.

---

## Auteur

**Ismail Boutoucha** — [@iboutoucha1130-lab](https://github.com/iboutoucha1130-lab)  
Bachelor Sciences des Données | Data Science, Machine Learning & IA — EST El Kelâa des Sraghna

---

## Licence

Aucune licence open-source n'est actuellement définie pour ce dépôt. Pour toute demande d'utilisation, de réutilisation ou de collaboration, merci de contacter l'auteur via GitHub.
