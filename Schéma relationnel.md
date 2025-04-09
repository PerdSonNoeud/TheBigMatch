```mermaid

erDiagram
    UTILISATEUR ||--o{ INTERACTION : "like/nope"
    UTILISATEUR }o--o{ UTILISATEUR : match
    UTILISATEUR ||--o{ PARTICIPATION : participe_à
    UTILISATEUR ||--o{ INTERET : est_intéressé_par
    UTILISATEUR ||--|| DESCRIPTION : possède
    UTILISATEUR ||--o{ PROFIL_RESEAU : lié_à
    EVENEMENT }|--|| LIEU : se_déroule_à
    EVENEMENT ||--o{ PARTICIPATION : a
    EVENEMENT ||--o{ INTERET : suscite
    EVENEMENT }o--o{ TAG : est_tagué_avec
    UTILISATEUR }o--o{ TAG : est_tagué_avec
    LIEU }o--o{ TAG : est_tagué_avec
    PROFIL_RESEAU ||--o{ ACTIVITE : contient
    PROFIL_RESEAU }|--|| RESEAU_SOCIAL : appartient_à
    UTILISATEUR ||--o{ ABONNEMENT : souscrit
    
    UTILISATEUR {
        string id PK
        string pseudo
        date date_naissance
        string genre
        string orientation
        string ville
        string pays
        string email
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
        boolean annule "null pour non-abonnés"
    }
    
    EVENEMENT {
        string id PK
        string titre
        string description
        date date_debut
        date date_fin
        float prix
        string id_createur FK
        string id_lieu FK
    }
    
    LIEU {
        string id PK
        string nom
        string adresse
        string ville
        string pays
        string type
    }
    
    TAG {
        string id PK
        string libelle
        string categorie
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
    
    RESEAU_SOCIAL {
        string id PK
        string id_utilisateur FK
        string nom 
    }
    
    ACTIVITE {
        string id PK
        string id_profil FK
        string type_activite
        date date_activite
        string contenu
        string url_reference
    }
    
    ABONNEMENT {
        string id PK
        string id_utilisateur FK
        string type_abonnement
        date date_debut
        date date_fin
        float prix
    }

```