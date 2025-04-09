```mermaid

erDiagram
    UTILISATEUR ||--o{ INTERACTION : "like/nope"
    UTILISATEUR }o--o{ UTILISATEUR : match
    UTILISATEUR ||--o{ PARTICIPATION : participe_à
    UTILISATEUR ||--o{ INTERET : est_intéressé_par
    UTILISATEUR ||--o{ PROFIL_SOCIAL : possède
    EVENEMENT }|--|| LIEU : se_déroule_à
    EVENEMENT ||--o{ PARTICIPATION : a
    EVENEMENT ||--o{ INTERET : suscite
    EVENEMENT }o--o{ TAG : est_tagué_avec
    UTILISATEUR }o--o{ TAG : est_tagué_avec
    LIEU }o--o{ TAG : est_tagué_avec
    PROFIL_SOCIAL ||--o{ ACTIVITE : contient
    
    UTILISATEUR {
        string id PK
        string pseudo
        date date_naissance
        string genre
        string orientation
        string ville
        string pays
        string email
        int id description
    }

    DESCRIPTION {
        string id PK
        string id_utilisateur FK
        string poids
        string taille
        string couleur_yeux
        string couleur_cheveux
        string type_cheveux
        string type_peau
        string corpulence
        string hobbies
    }
    
    INTERACTION {
        string id PK
        string id_source FK
        string id_cible FK
        string type "like/nope"
        date date_interaction
        boolean annule
    }
    
    EVENEMENT {
        string id PK
        string titre
        string description
        date date_debut
        date date_fin
        float prix
        string id_createur FK
    }
    
    LIEU {
        string id PK
        string nom
        string ville
        string pays
        string type
    }
    
    TAG {
        string id PK
        string libelle
    }
    
    PARTICIPATION {
        string id_utilisateur FK
        string id_evenement FK
        date date_inscription
    }
    
    INTERET {
        string id_utilisateur FK
        string id_evenement FK
        date date_interet
    }
    
    PROFIL_SOCIAL {
        string id PK
        string id_utilisateur FK
        string reseau
        string identifiant
    }
    
    ACTIVITE {
        string id PK
        string id_profil FK
        string type
        date date_activite
        string contenu
    }

```