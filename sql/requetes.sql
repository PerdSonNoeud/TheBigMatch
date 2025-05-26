\c bigmatch;

-- =====================================================
-- BIGMATCH - REQUETES SQL AVANCEES
-- =====================================================
-- Auteurs: Jin & Piget
-- Date: Mai 2025
-- =====================================================

-- =====================================================
-- VARIABLES POUR LES REQUETES PARAMETREES
-- =====================================================
\prompt 'Entrez le pays a analyser (ex: France): ' pays_analyse
\prompt 'Entrez l age minimum des utilisateurs (ex: 25): ' age_minimum

-- =====================================================
-- REQUETE 1: ANALYSE DES EVENEMENTS POPULAIRES PAR VILLE SELON UN PAYS
-- =====================================================
-- Contrainte: 3+ tables (events, places, participations, users)
-- Objectif: Identifier les evenements les plus populaires par ville avec statistiques detaillees

DROP VIEW IF EXISTS vue_evenements_populaires CASCADE;

CREATE VIEW vue_evenements_populaires AS
WITH statistiques_events AS (
    -- CTE pour calculer les statistiques par evenement
    SELECT 
        e.ev_id,
        e.ev_title,
        p.pl_city,
        p.pl_country,
        p.pl_type,
        e.ev_price,
        COUNT(DISTINCT part.u_id) AS nb_participants,       -- Nombre de participants uniques
        COUNT(DISTINCT i.u_id) AS nb_interesses,             -- Nombre d'interesses uniques
        ROUND(AVG(EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u.birthdate)), 1) AS age_moyen_participants,  -- Age moyen
        ROUND((COUNT(DISTINCT part.u_id) * 100.0 / NULLIF(p.pl_capacity, 0)), 2) AS taux_remplissage_pct            -- % de remplissage
    FROM events e
    JOIN places p ON e.pl_id = p.pl_id
    LEFT JOIN participations part ON e.ev_id = part.ev_id
    LEFT JOIN interests i ON e.ev_id = i.ev_id
    LEFT JOIN users u ON part.u_id = u.u_id
    WHERE p.pl_country = :'pays_analyse'
    GROUP BY e.ev_id, e.ev_title, p.pl_city, p.pl_country, p.pl_type, e.ev_price, p.pl_capacity
)
SELECT 
    pl_city AS "Ville",
    pl_type AS "Type de lieu",
    ev_title AS "Evenement",
    nb_participants AS "Participants",
    nb_interesses AS "Interesses",
    taux_remplissage_pct || '%' AS "Taux remplissage",
    age_moyen_participants AS "Age moyen",
    ev_price || 'EUR' AS "Prix"
FROM statistiques_events
WHERE nb_participants > 0
ORDER BY nb_participants DESC, taux_remplissage_pct DESC
LIMIT 15;

\echo 'REQUETE 1: Top des evenements populaires'
SELECT * FROM vue_evenements_populaires;

-- =====================================================
-- REQUETE 2: ANALYSE DES CONNEXIONS MUTUELLES ENTRE UTILISATEURS
-- =====================================================
-- Contrainte: Requete reflexive (auto-jointure sur users via interactions)
-- Objectif: Identifier les paires d'utilisateurs avec interactions reciproques

DROP VIEW IF EXISTS vue_connexions_mutuelles CASCADE;

CREATE VIEW vue_connexions_mutuelles AS
SELECT 
    u1.username AS "Utilisateur 1",
    u1.city AS "Ville 1",
    u2.username AS "Utilisateur 2",
    u2.city AS "Ville 2",
    COUNT(*) AS "Interactions mutuelles",
    STRING_AGG(DISTINCT i1.int_type, ', ') AS "Types d'interactions",
    CASE 
        WHEN u1.city = u2.city THEN 'M\u00eame ville'
        WHEN u1.country = u2.country THEN 'M\u00eame pays'
        ELSE 'International'
    END AS "Proximite geographique",
    -- Score de compatibilite (ponderation selon la proximite)
    ROUND(COUNT(*) * 
        CASE 
            WHEN u1.city = u2.city THEN 1.5
            WHEN u1.country = u2.country THEN 1.2
            ELSE 1.0
        END, 2) AS "Score compatibilite"
FROM users u1
JOIN interactions i1 ON u1.u_id = i1.u_id_source
JOIN interactions i2 ON i1.u_id_target = i2.u_id_source 
    AND i1.u_id_source = i2.u_id_target
JOIN users u2 ON i1.u_id_target = u2.u_id
WHERE i1.int_cancelled IS NOT TRUE
  AND i2.int_cancelled IS NOT TRUE
  AND u1.u_id < u2.u_id -- evite les doublons (A-B = B-A)
  AND EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u1.birthdate) >= :'age_minimum'
  AND EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u2.birthdate) >= :'age_minimum'
GROUP BY u1.u_id, u1.username, u1.city, u1.country, u2.u_id, u2.username, u2.city, u2.country
HAVING COUNT(*) >= 2
ORDER BY "Score compatibilite" DESC, "Interactions mutuelles" DESC
LIMIT 15;

\echo 'REQUETE 2: Connexions mutuelles entre utilisateurs'
SELECT * FROM vue_connexions_mutuelles;

-- =====================================================
-- REQUETE 3: UTILISATEURS POPULAIRES (PLUS DE MATCHS QUE LA MOYENNE DE LEUR PAYS)
-- =====================================================
-- Contrainte: Sous-requete correl\u00e9e
-- Objectif: Identifier les utilisateurs ayant plus de matchs que la moyenne locale

DROP VIEW IF EXISTS vue_utilisateurs_populaires CASCADE;

CREATE VIEW vue_utilisateurs_populaires AS
SELECT 
    u.username AS "Nom d'utilisateur",
    u.city AS "Ville",
    u.country AS "Pays",

    -- Nombre de matchs de l'utilisateur (distincts pour eviter les doublons)
    COUNT(DISTINCT um.u_id2) AS "Nombre de matchs",

    -- Moyenne des matchs dans le meme pays (sous-requete correlée)
    (
        SELECT ROUND(AVG(nb_matchs), 1)
        FROM (
            SELECT COUNT(DISTINCT um2.u_id2) AS nb_matchs
            FROM users u2
            JOIN user_matches um2 ON u2.u_id = um2.u_id1
            WHERE u2.country = u.country
            GROUP BY u2.u_id
        ) moyenne_par_utilisateur
    ) AS "Moyenne du pays"

FROM users u
JOIN user_matches um ON u.u_id = um.u_id1
GROUP BY u.u_id, u.username, u.city, u.country
HAVING COUNT(DISTINCT um.u_id2) > ( -- on compte les matchs distincts
    SELECT AVG(nb_matchs) -- moyenne des matchs par utilisateur dans le meme pays
    FROM (
        SELECT COUNT(DISTINCT um2.u_id2) AS nb_matchs
        FROM users u2
        JOIN user_matches um2 ON u2.u_id = um2.u_id1
        WHERE u2.country = u.country
        GROUP BY u2.u_id
    ) moyenne_par_utilisateur
)
ORDER BY "Nombre de matchs" DESC
LIMIT 15;

\echo 'REQUETE 3: Utilisateurs populaires avec plus de matchs que la moyenne'
SELECT * FROM vue_utilisateurs_populaires;