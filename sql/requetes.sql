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
-- REQUETE 3 : UTILISATEURS QUI ONT PLUS DE MATCHS QUE LA MOYENNE DE LEUR PAYS
-- =====================================================
-- Objectif : Identifier les utilisateurs qui ont plus de matchs que la moyenne des utilisateurs de leur pays
-- Contrainte : Utilisation d'une sous-requête corrélée (obligatoire ici)
-- =====================================================

DROP VIEW IF EXISTS vue_utilisateurs_populaires CASCADE;

CREATE VIEW vue_utilisateurs_populaires AS
SELECT 
    u.username AS "Nom d'utilisateur",
    u.city AS "Ville",
    u.country AS "Pays", 
    
    -- Nombre total de matchs distincts de l'utilisateur
    COUNT(DISTINCT um.u_id2) AS "Nombre de matchs",

    -- =====================================================
    -- Sous-requête corrélée : Moyenne des matchs dans le pays de l'utilisateur
    -- =====================================================
    (
        SELECT ROUND(AVG(match_count), 1)
        FROM (
            SELECT COUNT(DISTINCT um2.u_id2) AS match_count
            FROM users u2
            JOIN user_matches um2 ON u2.u_id = um2.u_id1
            WHERE u2.country = u.country  -- Corrélation avec l'utilisateur courant
            GROUP BY u2.u_id
        ) avg_calc
    ) AS "Moyenne du pays"

FROM users u

-- Récupération des matchs de chaque utilisateur
JOIN user_matches um ON u.u_id = um.u_id1

-- Groupement par utilisateur
GROUP BY u.u_id, u.username, u.city, u.country

-- =====================================================
-- Filtrage : Ne garder que les utilisateurs ayant plus de matchs que la moyenne de leur pays
-- (Reprise exacte de la sous-requête utilisée dans le SELECT)
-- =====================================================
HAVING COUNT(DISTINCT um.u_id2) > (
    SELECT AVG(match_count)
    FROM (
        SELECT COUNT(DISTINCT um2.u_id2) AS match_count
        FROM users u2
        JOIN user_matches um2 ON u2.u_id = um2.u_id1
        WHERE u2.country = u.country  -- Corrélation ici aussi
        GROUP BY u2.u_id
    ) avg_calc
)

-- Tri par nombre de matchs décroissant
ORDER BY "Nombre de matchs" DESC
LIMIT 15;

-- =====================================================
-- Affichage des résultats
-- =====================================================
\echo 'REQUETE 3: Utilisateurs qui ont plus de matchs que la moyenne de leur pays'
SELECT * FROM vue_utilisateurs_populaires;

-- =====================================================
-- REQUETE 4: UTILISATEURS ACTIFS AVEC LEURS STATISTIQUES
-- =====================================================
-- Contrainte: Sous-requête dans le FROM
-- Objectif: Analyser les utilisateurs les plus actifs

DROP VIEW IF EXISTS vue_utilisateurs_actifs CASCADE;

CREATE VIEW vue_utilisateurs_actifs AS
SELECT 
    stats.username AS "Nom d'utilisateur",
    stats.age AS "Age",
    stats.city AS "Ville",
    stats.nb_interactions AS "Interactions",
    stats.nb_events AS "Événements créés",
    (stats.nb_interactions + stats.nb_events) AS "Score activité"
FROM (
    -- Sous-requête dans le FROM
    SELECT 
        u.username,
        u.city,
        EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM u.birthdate) AS age,
        COUNT(DISTINCT i.int_id) AS nb_interactions,
        COUNT(DISTINCT e.ev_id) AS nb_events
    FROM users u
    LEFT JOIN interactions i ON (u.u_id = i.u_id_source OR u.u_id = i.u_id_target)
    LEFT JOIN events e ON u.u_id = e.u_id
    GROUP BY u.u_id, u.username, u.city, u.birthdate
) AS stats
WHERE stats.nb_interactions > 0 OR stats.nb_events > 0
ORDER BY "Score activité" DESC
LIMIT 20;

\echo 'REQUETE 4: Utilisateurs les plus actifs'
SELECT * FROM vue_utilisateurs_actifs;

-- =====================================================
-- REQUETE 5: ÉVÉNEMENTS DANS LES VILLES POPULAIRES
-- =====================================================
-- Contrainte: Sous-requête dans le WHERE
-- Objectif: Trouver les événements dans les villes qui ont beaucoup d'utilisateurs

DROP VIEW IF EXISTS vue_evenements_villes_populaires CASCADE;

CREATE VIEW vue_evenements_villes_populaires AS
SELECT 
    e.ev_title AS "Événement",
    p.pl_city AS "Ville",
    p.pl_country AS "Pays",
    e.ev_price AS "Prix (EUR)",
    COUNT(DISTINCT part.u_id) AS "Participants",
    TO_CHAR(e.ev_start, 'DD/MM/YYYY') AS "Date"
FROM events e
JOIN places p ON e.pl_id = p.pl_id
LEFT JOIN participations part ON e.ev_id = part.ev_id
WHERE p.pl_city IN (
    -- Sous-requête dans le WHERE
    SELECT city 
    FROM users 
    GROUP BY city 
    HAVING COUNT(*) >= 10  -- Villes avec au moins 10 utilisateurs
)
GROUP BY e.ev_id, e.ev_title, p.pl_city, p.pl_country, e.ev_price, e.ev_start
ORDER BY "Participants" DESC, "Prix (EUR)" ASC
LIMIT 15;

\echo 'REQUETE 5: Événements dans les villes populaires'
SELECT * FROM vue_evenements_villes_populaires;

-- =====================================================
-- REQUETE 6: VILLES AVEC BEAUCOUP D'UTILISATEURS ET D'ÉVÉNEMENTS
-- =====================================================
-- Contrainte: GROUP BY et HAVING avec agrégats
-- Objectif: Identifier les villes dynamiques (beaucoup d'utilisateurs ET d'événements)

DROP VIEW IF EXISTS vue_villes_dynamiques CASCADE;

CREATE VIEW vue_villes_dynamiques AS
SELECT 
    p.pl_city AS "Ville",
    p.pl_country AS "Pays",
    COUNT(DISTINCT u.u_id) AS "Nb utilisateurs",
    COUNT(DISTINCT e.ev_id) AS "Nb événements",
    COUNT(DISTINCT part.u_id) AS "Participants totaux",
    ROUND(AVG(e.ev_price), 2) AS "Prix moyen (EUR)"
FROM places p
JOIN events e ON p.pl_id = e.pl_id
LEFT JOIN participations part ON e.ev_id = part.ev_id
LEFT JOIN users u ON u.city = p.pl_city AND u.country = p.pl_country
GROUP BY p.pl_city, p.pl_country
HAVING COUNT(DISTINCT u.u_id) >= 5          -- Au moins 5 utilisateurs
   AND COUNT(DISTINCT e.ev_id) >= 3          -- Au moins 3 événements
   AND COUNT(DISTINCT part.u_id) >= 10       -- Au moins 10 participants au total
ORDER BY "Nb utilisateurs" DESC, "Nb événements" DESC
LIMIT 15;

\echo 'REQUETE 6: Villes dynamiques (utilisateurs + événements)'
SELECT * FROM vue_villes_dynamiques;

-- =====================================================
-- REQUETE 7: ANALYSE DOUBLE AGRÉGAT - MOYENNE DES MAXIMUMS PAR PAYS
-- =====================================================
-- Contrainte: Calcul de deux agrégats (moyenne de maximums)
-- Objectif: Pour chaque pays, calculer la moyenne des maximums d'interactions par ville

DROP VIEW IF EXISTS vue_analyse_double_agregat CASCADE;

CREATE VIEW vue_analyse_double_agregat AS
SELECT 
    pays AS "Pays",
    ROUND(AVG(max_interactions_ville), 2) AS "Moyenne des max par ville",
    COUNT(ville) AS "Nb villes analysées",
    MAX(max_interactions_ville) AS "Record absolu",
    MIN(max_interactions_ville) AS "Minimum des max"
FROM (
    -- Sous-requête : maximum d'interactions par utilisateur dans chaque ville
    SELECT 
        u.country AS pays,
        u.city AS ville,
        MAX(nb_interactions) AS max_interactions_ville
    FROM (
        -- Sous-sous-requête : nombre d'interactions par utilisateur
        SELECT 
            u.u_id,
            u.city,
            u.country,
            COUNT(i.int_id) AS nb_interactions
        FROM users u
        LEFT JOIN interactions i ON (u.u_id = i.u_id_source OR u.u_id = i.u_id_target)
        WHERE i.int_cancelled IS NOT TRUE OR i.int_cancelled IS NULL
        GROUP BY u.u_id, u.city, u.country
    ) AS interactions_par_user u
    GROUP BY u.country, u.city
) AS max_par_ville
GROUP BY pays
HAVING COUNT(ville) >= 2  -- Au moins 2 villes par pays
ORDER BY "Moyenne des max par ville" DESC
LIMIT 10;

\echo 'REQUETE 7: Moyenne des maximums d interactions par ville et par pays'
SELECT * FROM vue_analyse_double_agregat;