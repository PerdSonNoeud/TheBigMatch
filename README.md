# Le Big Match

Projet de base de données pour le cours de Base de données du semestre 6 de la licence 
Informatique à l'université Paris-cité. Exemple de base de données pour un site de rencontres 
tel que Tinder, où l'application utilise les données de l'activité des utilisateurs sur les réseaux 
sociaux pour faire des recommandations d'événements et de profils.

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=for-the-badge&logo=postgresql&logoColor=white)

## 🛠️ Technologies utilisées

- **Base de données**: PostgreSQL
- **Schéma relationnel**: Markdown (avec des extensions Mermaid pour la visualisation)

## 📋 Prérequis

- PostgreSQL (v12 ou supérieur)

## 🔧 Installation

1. **Clonez le dépôt**

```bash
git clone https://moule.informatique.univ-paris-diderot.fr/piget/bd6-jin-piget-2025.git
cd bd6-jin-piget-2025
```

2. **Installez PostgreSQL**

- Suivez les instructions d'installation pour votre système d'exploitation.

3. **Créez une base de données**

```bash
psql -U postgres -c "CREATE DATABASE bigmatch;"
```

4. **Importez le schéma**

```bash
psql -U postgres -d bigmatch -f init.sql
```

## ✒️ Auteurs

- JIN Christophe
- PIGET Mathéo
