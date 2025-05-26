\c bigmatch;

-- =====================================================
-- BIGMATCH - REQUETES SQL AVANCEES
-- =====================================================
-- Auteurs: Jin & Piget
-- Date: Mai 2025
-- =====================================================

-- Variables pour les requetes parametrees
\prompt 'Entrez le pays a analyser (ex: France): ' pays_analyse
\prompt 'Entrez l age minimum des utilisateurs (ex: 25): ' age_minimum

-- =====================================================
-- REQUETE 1: ANALYSE DES EVENEMENTS POPULAIRES PAR VILLE SELON UN PAYS QU'ON DONNE EN PARAMETRE
-- =====================================================
-- Contrainte: 3+ tables (events, places, participations, users)
-- Objectif: Identifier les evenements les plus populaires par ville avec statistiques detaillees

DROP VIEW IF EXISTS vue_evenements_populaires CASCADE;

CREATE VIEW vue_evenements_populaires AS
WITH statistiques_events AS ( -- CTE pour calculer les statistiques par evenement
    SELECT 
        e.ev_id,
        e.ev_title,
        p.pl_city,
        p.pl_country,
        p.pl_type,
        e.ev_price,
        COUNT(DISTINCT part.u_id) as nb_participants, -- Nombre de participants uniques
        COUNT(DISTINCT i.u_id) as nb_interesses, -- Nombre d'utilisateurs ayant manifesté de l'intérêt
        ROUND(AVG(EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u.birthdate)), 1) as age_moyen_participants, -- Age moyen des participants
        ROUND((COUNT(DISTINCT part.u_id) * 100.0 / NULLIF(p.pl_capacity, 0)), 2) as taux_remplissage_pct -- Taux de remplissage en pourcentage
    FROM events e
    JOIN places p ON e.pl_id = p.pl_id
    LEFT JOIN participations part ON e.ev_id = part.ev_id -- Left join pour inclure les evenements sans participants
    LEFT JOIN interests i ON e.ev_id = i.ev_id
    LEFT JOIN users u ON part.u_id = u.u_id
    WHERE p.pl_country = :'pays_analyse'
    GROUP BY e.ev_id, e.ev_title, p.pl_city, p.pl_country, p.pl_type, e.ev_price, p.pl_capacity -- On groupe par tous les champs nécessaires pour l'affichage
)
SELECT 
    pl_city as "Ville",
    pl_type as "Type de lieu",
    ev_title as "Evenement",
    nb_participants as "Participants",
    nb_interesses as "Interesses",
    taux_remplissage_pct || '%' as "Taux remplissage",
    age_moyen_participants as "Age moyen",
    ev_price || 'EUR' as "Prix"
FROM statistiques_events
WHERE nb_participants > 0
ORDER BY nb_participants DESC, taux_remplissage_pct DESC
LIMIT 15;

\echo 'REQUETE 1: Top des evenements populaires'
SELECT * FROM vue_evenements_populaires;

-- =====================================================
-- REQUETE 2: ANALYSE DES INFLUENCEURS ET RESEAUX D'INTERACTIONS
-- =====================================================
-- Contrainte: Requête réflexive (auto-jointure sur users via interactions)
-- Objectif: Identifier les utilisateurs influents et analyser les réseaux d'interactions mutuelles

DROP VIEW IF EXISTS vue_influenceurs_reseaux CASCADE;

CREATE VIEW vue_influenceurs_reseaux AS
WITH statistiques_interactions AS (
    -- Calcul des statistiques d'interactions pour chaque utilisateur
    SELECT 
        u1.u_id,
        u1.username,
        u1.city,
        u1.country,
        EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u1.birthdate) as age,
        COUNT(DISTINCT i_sortant.u_id_target) as nb_interactions_sortantes, -- Interactions initiées
        COUNT(DISTINCT i_entrant.u_id_source) as nb_interactions_recues, -- Interactions reçues
        COUNT(DISTINCT CASE WHEN i_sortant.int_type = 'like' THEN i_sortant.u_id_target END) as likes_donnes,
        COUNT(DISTINCT CASE WHEN i_entrant.int_type = 'like' THEN i_entrant.u_id_source END) as likes_recus,
        COUNT(DISTINCT CASE WHEN i_sortant.int_type = 'match' THEN i_sortant.u_id_target END) as matches_crees
    FROM users u1
    LEFT JOIN interactions i_sortant ON u1.u_id = i_sortant.u_id_source -- Left join pour inclure les utilisateurs sans interactions sortantes
        AND i_sortant.int_cancelled IS NOT TRUE
    LEFT JOIN interactions i_entrant ON u1.u_id = i_entrant.u_id_target -- Meme chose pour les interactions entrantes
        AND i_entrant.int_cancelled IS NOT TRUE
    WHERE EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u1.birthdate) >= :'age_minimum'
    GROUP BY u1.u_id, u1.username, u1.city, u1.country, u1.birthdate
),
interactions_mutuelles AS (
    -- Identification des interactions mutuelles (réflexive)
    SELECT 
        u1.u_id as user1_id,
        u1.username as user1_name,
        u2.u_id as user2_id, 
        u2.username as user2_name,
        COUNT(*) as nb_interactions_mutuelles
    FROM users u1
    JOIN interactions i1 ON u1.u_id = i1.u_id_source
    JOIN interactions i2 ON i1.u_id_target = i2.u_id_source AND i1.u_id_source = i2.u_id_target
    JOIN users u2 ON i1.u_id_target = u2.u_id
    WHERE i1.int_cancelled IS NOT TRUE 
        AND i2.int_cancelled IS NOT TRUE
        AND u1.u_id < u2.u_id -- Éviter les doublons
    GROUP BY u1.u_id, u1.username, u2.u_id, u2.username
    HAVING COUNT(*) >= 2 -- Au moins 2 interactions mutuelles
)
SELECT 
    si.username as "Utilisateur",
    si.city as "Ville", 
    si.age as "Age",
    si.nb_interactions_sortantes as "Interactions initiées",
    si.nb_interactions_recues as "Interactions reçues",
    si.likes_donnes as "Likes donnés",
    si.likes_recus as "Likes reçus",
    si.matches_crees as "Matches créés",
    ROUND((si.likes_recus * 100.0 / NULLIF(si.likes_donnes, 0)), 1) as "Ratio attractivité %",
    COALESCE(COUNT(DISTINCT im.user2_id), 0) as "Connexions mutuelles", -- coalesce pour gérer les utilisateurs sans connexions mutuelles
    -- Score d'influence basé sur plusieurs métriques
    ROUND(
        (si.likes_recus * 0.4 + 
         si.nb_interactions_recues * 0.3 + 
         si.matches_crees * 0.2 + 
         COUNT(DISTINCT im.user2_id) * 0.1), 2
    ) as "Score influence"
FROM statistiques_interactions si
LEFT JOIN interactions_mutuelles im ON si.u_id = im.user1_id OR si.u_id = im.user2_id
WHERE si.nb_interactions_recues > 0 -- Seulement les utilisateurs avec au moins une interaction reçue
GROUP BY si.u_id, si.username, si.city, si.age, si.nb_interactions_sortantes, 
         si.nb_interactions_recues, si.likes_donnes, si.likes_recus, si.matches_crees
ORDER BY "Score influence" DESC, "Ratio attractivité %" DESC
LIMIT 20;

\echo 'REQUETE 2: Top des influenceurs et analyse des réseaux'
SELECT * FROM vue_influenceurs_reseaux;