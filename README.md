# Le Big Match

Projet de base de données pour le cours de Base de données du semestre 6 de la licence Informatique à l'université Paris-cité. Exemple de base de données pour un site de rencontres tel que Tinder, où l'application utilise les données de l'activité des utilisateurs sur les réseaux sociaux pour faire des recommandations d'événements et de profils.

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=for-the-badge&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)

## 🛠️ Technologies utilisées

- **Base de données**: PostgreSQL
- **Schéma relationnel**: Markdown (avec des extensions Mermaid pour la visualisation)
- **Scripts Python**: pour la génération de données aléatoires et l'insertion dans la base de données

## 📋 Prérequis

- PostgreSQL (v12 ou supérieur)
- Python (v3.6 ou supérieur) pour l'exécution de scripts Python
- Modules Python: faker, random, csv

## 🔧 Installation

1. Clonez le dépôt

    ```bash
    git clone https://moule.informatique.univ-paris-diderot.fr/piget/bd6-jin-piget-2025.git
    cd bd6-jin-piget-2025
    ```

2. Installez PostgreSQL
    - Suivez les instructions d'installation pour votre système d'exploitation.

3. Installez les dépendances Python

    ```bash
    pip install -r ./requirements.txt
    ```

4. Créez une base de données

    ```sql
    CREATE DATABASE bigmatch;
    ```

5. Importez le schéma

    ```bash
    psql -U postgres -d bigmatch -f sql/init.sql
    ```

6. Générez des données aléatoires

    ```bash
    python3 run_all_generator.py
    ```

7. Insérez les données dans la base de données

    ```bash
    psql -U postgres -d bigmatch -f sql/import_data.sql
    ```

## 📊 Structure de la base de données

### Tables principales

- **Users** : Informations sur les utilisateurs de l'application
- **Events** : Détails des événements disponibles
- **Places** : Lieux où se déroulent les événements
- **Tags** : Étiquettes pour catégoriser les utilisateurs, les événements et les lieux
- **Social_Media** : Plateformes de réseaux sociaux connectées
- **Descriptions** : Informations détaillées sur le profil physique des utilisateurs

### Tables de liaison et relations

- **User_Matches** : Correspondances entre utilisateurs
- **Participations** : Participation des utilisateurs à des événements
- **Interests** : Intérêts des utilisateurs pour des événements
- **User_Tags** : Association entre utilisateurs et tags
- **Event_Tags** : Association entre événements et tags
- **Place_Tags** : Association entre lieux et tags
- **Social_Profile** : Profils des utilisateurs sur différents réseaux sociaux
- **Activities** : Activités des utilisateurs sur les réseaux sociaux
- **Interactions** : Interactions entre utilisateurs (likes, nopes, etc.)
- **Subscriptions** : Abonnements souscrits par les utilisateurs
- **Recommandations** : Suggestions personnalisées pour les utilisateurs

## 📝 Explication du schéma relationnel

Le schéma relationnel est représenté visuellement avec Mermaid. Voici une explication des entités et des relations:

### Entités principales

- **UTILISATEUR**: Représente les utilisateurs de l'application avec leurs informations personnelles.
- **EVENEMENT**: Contient les détails des événements disponibles sur l'application.
- **LIEU**: Représente les emplacements où se déroulent les événements.
- **TAG**: Étiquettes permettant de catégoriser les utilisateurs, événements et lieux.
- **RESEAU_SOCIAL**: Plateformes de réseaux sociaux intégrées à l'application.

### Signification des flèches dans le diagramme

Les flèches dans le schéma relationnel représentent les relations entre les entités, avec leur cardinalité:

- `||--||` : Relation un-à-un. Par exemple, un UTILISATEUR possède exactement une DESCRIPTION.
- `||--o{` : Relation un-à-plusieurs. Par exemple, un UTILISATEUR peut souscrire à plusieurs ABONNEMENTS.
- `}o--o{` : Relation plusieurs-à-plusieurs. Par exemple, plusieurs UTILISATEURS peuvent être tagués avec plusieurs TAGs.
- `}|--||` : Relation plusieurs-à-un. Par exemple, plusieurs PROFIL_RESEAU appartiennent à un seul RESEAU_SOCIAL.

### Codes couleurs

- 🔵 **Bleu** (UTILISATEUR, DESCRIPTION): Entités liées aux utilisateurs
- 🟠 **Orange** (EVENEMENT, PARTICIPATION, INTERET): Entités liées aux événements
- 🟢 **Vert** (LIEU): Entités liées aux lieux
- 🟣 **Violet** (PROFIL_RESEAU, RESEAU_SOCIAL, ACTIVITE): Entités liées aux réseaux sociaux
- 🔴 **Rouge** (ABONNEMENT): Entités liées aux abonnements
- 🟡 **Jaune** (RECOMMANDATION): Entités liées aux recommandations

## ✒️ Auteurs

- JIN Christophe
- PIGET Mathéo
