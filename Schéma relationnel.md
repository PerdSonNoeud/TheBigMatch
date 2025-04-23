```mermaid
%%{init: {
  "themeVariables": {
    "themeVariables": {
      "erDiagram": {
        "entityPadding": 15,
        "stroke": "#A0A0A0",
        "fill": "#FEFEFE",
        "fontSize": 12
      }
    }
  }
}}%%
%%{init: {
  "theme": "neutral",
  "er": {
    "layoutDirection": "TB",
    "entityPadding": 15,
    "stroke": "#A0A0A0",
    "fill": "#FEFEFE",
    "fontSize": 12
  }
}}%%

erDiagram
    %% Entités principales avec couleurs distinctes
    UTILISATEUR ||--o{ INTERACTION : "like/nope"
    UTILISATEUR }o--o{ UTILISATEUR : match
    UTILISATEUR ||--o{ PARTICIPATION : participe_à
    UTILISATEUR ||--o{ INTERET : est_intéressé_par
    UTILISATEUR ||--|| DESCRIPTION : possède
    UTILISATEUR ||--o{ PROFIL_RESEAU : lié_à
    UTILISATEUR ||--o{ ABONNEMENT : souscrit
    UTILISATEUR }o--o{ TAG : est_tagué_avec
    
    %% Relations événements
    EVENEMENT }|--|| LIEU : se_déroule_à
    EVENEMENT ||--o{ PARTICIPATION : a
    EVENEMENT ||--o{ INTERET : suscite
    EVENEMENT }o--o{ TAG : est_tagué_avec
    
    %% Autres relations
    LIEU }o--o{ TAG : est_tagué_avec
    PROFIL_RESEAU ||--o{ ACTIVITE : contient
    PROFIL_RESEAU }|--|| RESEAU_SOCIAL : appartient_à
    PROFIL_RESEAU ||--o{ DONNEE_EXTERNE : possède
    
    %% Système de recommandation
    RECOMMANDATION }o--|| UTILISATEUR : pour
    RECOMMANDATION }o--o{ EVENEMENT : suggère
    RECOMMANDATION }o--o{ UTILISATEUR : suggère_profil

    
    %% Définition des entités avec couleurs
    UTILISATEUR {
        string id PK "Identifiant unique"
        string pseudo "Nom d'utilisateur"
        date date_naissance "Date de naissance"
        string genre "Genre" 
        string orientation "Orientation sexuelle"
        string ville "Ville de résidence"
        string pays "Pays de résidence"
        string email "Adresse email"
    }

    DESCRIPTION {
        string id PK "Identifiant unique"
        string id_utilisateur FK "Référence utilisateur"
        string poids "Poids en kg"
        string taille "Taille en cm"
        string couleur_yeux "Couleur des yeux"
        string couleur_cheveux "Couleur des cheveux"
        string type_cheveux "Type de cheveux"
        string type_peau "Type de peau"
        string corpulence "Corpulence"
        string hobbies "Centres d'intérêt"
    }
    
    INTERACTION {
        string id PK "Identifiant unique"
        string id_source FK "Utilisateur initiant l'interaction"
        string id_cible FK "Utilisateur ciblé"
        string type "like/nope"
        date date_interaction "Date et heure de l'interaction"
        boolean annule "null pour non-abonnés"
    }
    
    EVENEMENT {
        string id PK "Identifiant unique"
        string titre "Titre de l'événement"
        string description "Description détaillée"
        date date_debut "Date et heure de début"
        date date_fin "Date et heure de fin"
        float prix "Prix de participation"
        string id_createur FK "Créateur de l'événement"
        string id_lieu FK "Lieu de l'événement"
        string source_evenement "Réseau social d'origine"
    }
    
    LIEU {
        string id PK "Identifiant unique"
        string nom "Nom du lieu"
        string adresse "Adresse"
        string ville "Ville"
        string pays "Pays"
        string type "Type de lieu"
        integer capacite "Capacité maximum"
        boolean disponible "Disponibilité actuelle"
    }
    
    TAG {
        string id PK "Identifiant unique"
        string libelle "Texte du tag"
        string categorie "Catégorie du tag"
        string sous_categorie "Sous-catégorie du tag"
    }
    
    PARTICIPATION {
        string id_utilisateur FK "Référence utilisateur"
        string id_evenement FK "Référence événement"
        date date_inscription "Date d'inscription"
    }
    
    INTERET {
        string id_utilisateur FK "Référence utilisateur"
        string id_evenement FK "Référence événement"
        date date_interet "Date de manifestation d'intérêt"
    }
    
    RESEAU_SOCIAL {
        string id PK "Identifiant unique"
        string nom "Nom du réseau social"
        string type "Type de réseau"
    }
    
    PROFIL_RESEAU {
        string id PK "Identifiant unique"
        string id_utilisateur FK "Référence utilisateur"
        string id_reseau FK "Référence réseau social"
        string identifiant "Identifiant sur le réseau"
        date date_creation "Date de création du profil"
        string url_profil "URL du profil"
    }
    
    ACTIVITE {
        string id PK "Identifiant unique"
        string id_profil FK "Référence profil réseau"
        string type_activite "Type d'activité"
        date date_activite "Date de l'activité"
        string contenu "Contenu de l'activité"
        string url_reference "URL de référence"
    }
    
    ABONNEMENT {
        string id PK "Identifiant unique"
        string id_utilisateur FK "Référence utilisateur"
        string type_abonnement "Type d'abonnement"
        date date_debut "Date de début"
        date date_fin "Date de fin"
        float prix "Prix de l'abonnement"
        string avantages "Liste des avantages"
    }
    
    RECOMMANDATION {
        string id PK "Identifiant unique"
        string id_utilisateur FK "Utilisateur concerné"
        string id_cible FK "Événement ou utilisateur recommandé"
        string type_recommandation "Événement ou profil"
        float score "Score de recommandation"
        date date_calcul "Date de calcul du score"
        string raison "Raison de la recommandation"
    }

    %% Définition des classes de style pour les entités
    classDef utilisateurClass fill:#d4f1f9,stroke:#05668d,stroke-width:2px
    classDef evenementClass fill:#ffe8d6,stroke:#bc6c25,stroke-width:2px
    classDef lieuClass fill:#e9edc9,stroke:#606c38,stroke-width:2px
    classDef reseauClass fill:#ffd6ff,stroke:#9d4edd,stroke-width:2px
    classDef abonnementClass fill:#ffccd5,stroke:#d90429,stroke-width:2px
    classDef recommandationClass fill:#caffbf,stroke:#38b000,stroke-width:2px

    %% Application des styles
    class UTILISATEUR,DESCRIPTION utilisateurClass
    class EVENEMENT,PARTICIPATION,INTERET evenementClass
    class LIEU lieuClass
    class PROFIL_RESEAU,RESEAU_SOCIAL,ACTIVITE reseauClass
    class ABONNEMENT abonnementClass
    class RECOMMANDATION recommandationClass
    class INTERACTION,TAG utilisateurClass
```