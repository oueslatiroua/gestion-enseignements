# 🎓 Gestion des Enseignements Universitaires

Mini-projet de **Base de Données** – ISSAT Sousse, Licence en Ingénierie des Systèmes Informatiques (AU 2025-2026).

Application web de gestion des enseignements d'un établissement universitaire : modules, enseignants, groupes, salles et emploi du temps. La logique métier (détection de conflits, quotas horaires, audit) est portée par la base **Oracle** grâce à **PL/SQL** (package, fonctions, triggers). Le web (PHP) ne fait qu'appeler cette logique.

## ✨ Fonctionnalités

- **Tableau de bord** : nombre de modules, enseignants, groupes, séances et salles
- **Modules** : liste détaillée avec volumes horaires (CM / TD / TP) et séances planifiées
- **Planning** : emploi du temps par groupe, par enseignant ou par salle
- **Salles** : recherche des salles libres sur un créneau + taux d'occupation
- **Enseignants** : charge horaire, quota et heures restantes
- **Gestion des séances** : ajout, modification et suppression via le package PL/SQL, avec contrôle automatique des conflits

## 🧱 Technologies

| Couche | Technologie |
|---|---|
| Base de données | Oracle Database XE (PL/SQL) |
| Backend | PHP 8.x (PDO OCI), API REST en JSON |
| Frontend | HTML, CSS, JavaScript (fetch) |

## 🗂️ Structure du projet

```
├── 01_create_tables.sql   # Tables et séquences
├── 02_insert_data.sql     # Données de test
├── 05_views_queries.sql   # Vues et requêtes
├── 06_plsql.sql           # Package PKG_SEANCES et fonctions
├── trigger.sql            # Triggers (conflits, quota, audit)
├── 06_tests.sql           # Tests et démonstrations PL/SQL
├── config.php             # Connexion Oracle (PDO)
├── api.php                # Backend REST
├── index.php              # Interface web
└── test_connexion.php     # Test de la connexion à Oracle
```

## 🗄️ Modèle de données

**Tables** : `FILIERE`, `NIVEAU`, `SEMESTRE`, `MODULE`, `ENSEIGNANT`, `SALLE`, `GROUPE`, `ETUDIANT`, `AFFECTATION_MODULE`, `SEANCE`, `LOG_SEANCE`

**Vues** : `VW_PLANNING_COMPLET`, `VW_CHARGE_ENSEIGNANTS`, `VW_OCCUPATION_SALLES`, `VW_MODULES_DETAILS`

**PL/SQL**
- Package `PKG_SEANCES` : ajout, modification et suppression de séances
- Fonctions : `fn_volume_horaire_module`, `fn_seances_groupe_semaine`, `fn_charge_horaire_enseignant`, `fn_salle_libre`, `fn_nb_modules_enseignant`

**Triggers**
- `trg_verif_conflits_seance` : empêche les conflits de salle, d'enseignant et de groupe
- `trg_verif_quota_enseignant` : respecte le quota horaire de l'enseignant
- `trg_verif_type_groupe_seance` : cohérence entre type de séance et type de groupe
- `trg_audit_seance` : historique des modifications dans `LOG_SEANCE`

## 🚀 Installation

### Prérequis
- Oracle Database XE (service `XEPDB1`) démarré
- PHP 8.0 ou plus (ex. via XAMPP) avec les extensions `pdo_oci` et `oci8` activées dans `php.ini`
- Oracle Instant Client si nécessaire

### 1. Base de données
Connectez-vous avec l'utilisateur du projet (`gestion_ens`) et exécutez les scripts **dans cet ordre** :

```sql
@01_create_tables.sql
@02_insert_data.sql
@05_views_queries.sql
@06_plsql.sql
@trigger.sql
@06_tests.sql   -- optionnel
```

### 2. Configuration
Adaptez `config.php` (ou copiez `config.example.php` vers `config.php`) :

```php
define('DB_HOST', 'localhost');
define('DB_PORT', '1521');
define('DB_SERVICE', 'XEPDB1');
define('DB_USER', 'gestion_ens');
define('DB_PASS', 'VOTRE_MOT_DE_PASSE');
```

### 3. Lancer l'application
Depuis le dossier du projet :

```bash
php -S localhost:8000
```

Puis ouvrez dans le navigateur :
- `http://localhost:8000/test_connexion.php` pour vérifier la connexion
- `http://localhost:8000/index.php` pour l'application

## 🔌 API

Toutes les requêtes passent par `api.php?action=...`

| Action | Méthode | Description |
|---|---|---|
| `stats` | GET | Statistiques du tableau de bord |
| `modules` | GET | Liste des modules |
| `planning` | GET | Emploi du temps (`type` = groupe / enseignant / salle, `code`) |
| `salles_libres` | GET | Salles libres (`jour`, `hdeb`, `hfin`) |
| `occupation_salles` | GET | Taux d'occupation des salles |
| `charge_enseignants` | GET | Charge horaire des enseignants |
| `charge_enseignant` | GET | Charge horaire d'un enseignant (`id`) |
| `ajouter_seance` | POST | Ajoute une séance (PL/SQL) |
| `modifier_seance` | POST | Modifie la salle ou l'enseignant |
| `supprimer_seance` | POST | Supprime une séance |

## 👤 Auteur

**Roua Oueslati** – ISSAT Sousse, Licence en Ingénierie des Systèmes Informatiques

> Projet réalisé dans un cadre pédagogique.
