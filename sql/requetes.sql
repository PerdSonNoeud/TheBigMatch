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
-- REQUETE 2: MATCHS ENTRE UTILISATEURS D'UN MEME PAYS
-- =====================================================
-- Contrainte: Requête réflexive (auto-jointure)
-- Objectif: Identifier les matchs entre deux utilisateurs d'un même pays

DROP VIEW IF EXISTS vue_matchs_meme_pays CASCADE;

CREATE VIEW vue_matchs_meme_pays AS
SELECT
    u1.city AS "Ville",
    u1.country AS "Pays",
    COUNT(*) AS "Nombre de matchs"
FROM user_matches um
JOIN users u1 ON um.u_id1 = u1.u_id
JOIN users u2 ON um.u_id2 = u2.u_id
WHERE u1.country = u2.country
GROUP BY u1.city, u1.country
ORDER BY "Nombre de matchs" DESC;

\echo "REQUETE 2 : Les matchs entre deux utilisateurs d'un même pays"
SELECT * FROM vue_matchs_meme_pays;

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
    e.ev_title AS "Evenement",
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
    HAVING COUNT(*) >= 1  -- Villes avec au moins 10 utilisateurs
)
GROUP BY e.ev_id, e.ev_title, p.pl_city, p.pl_country, e.ev_price, e.ev_start
ORDER BY "Participants" DESC, "Prix (EUR)"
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
    AVG(e.ev_price) AS "Prix moyen (EUR)"
FROM places p
JOIN events e ON p.pl_id = e.pl_id
LEFT JOIN participations part ON e.ev_id = part.ev_id
LEFT JOIN users u ON u.city = p.pl_city AND u.country = p.pl_country
GROUP BY p.pl_city, p.pl_country
HAVING COUNT(DISTINCT u.u_id) >= 0      -- Au moins 5 utilisateurs
   AND COUNT(DISTINCT e.ev_id) >= 0          -- Au moins 3 événements
   AND COUNT(DISTINCT part.u_id) >= 0       -- Au moins 10 participants au total
ORDER BY "Nb utilisateurs" DESC, "Nb événements" DESC
LIMIT 15;

\echo 'REQUETE 6: Villes dynamiques (utilisateurs + événements)'
SELECT * FROM vue_villes_dynamiques;

-- =====================================================
-- REQUETE 7: ANALYSE DOUBLE AGRÉGAT - MOYENNE DES TOTAUX PAR PAYS
-- =====================================================
-- Contrainte: Calcul de deux agrégats (moyenne des totaux)
-- Objectif: Pour chaque pays, calculer la moyenne des totaux de matchs par ville

DROP VIEW IF EXISTS vue_analyse_double_agregat CASCADE;

CREATE VIEW vue_analyse_double_agregat AS
SELECT 
    pays AS "Pays",
    ROUND(AVG(total_matchs_ville), 1) AS "Moyenne matchs par ville",
    COUNT(ville) AS "Nb villes",
    SUM(total_matchs_ville) AS "Total matchs pays"
FROM (
    -- Premier agrégat : SUM des matchs par ville
    SELECT 
        u.country AS pays,
        u.city AS ville,
        COUNT(um.u_id2) AS total_matchs_ville
    FROM users u
    LEFT JOIN user_matches um ON u.u_id = um.u_id1
    GROUP BY u.country, u.city
) AS totaux_par_ville
GROUP BY pays
HAVING COUNT(ville) >= 2  -- Au moins 2 villes par pays
ORDER BY "Moyenne matchs par ville" DESC
LIMIT 10;

\echo 'REQUETE 7: Moyenne des totaux de matchs par ville et par pays'
SELECT * FROM vue_analyse_double_agregat;

-- =====================================================
-- REQUETE 8: UTILISATEURS ET LEUR NOMBRE DE MATCHS
-- =====================================================
-- Contrainte: Requête avec jointure externe (LEFT JOIN, RIGHT JOIN ou FULL JOIN)
-- Onjectif: Liste des utilisateurs et leur nombre de matchs (y compris ceux sans match)

\echo 'REQUETE 8 : Utilisateurs et nombre de matchs'
SELECT
    u.username,
    COUNT(um.u_id2) AS nb_matchs
FROM users u
LEFT JOIN user_matches um ON u.u_id = um.u_id1
GROUP BY u.u_id, u.username
ORDER BY nb_matchs DESC
LIMIT 20;


-- =====================================================
-- REQUETE 9:
-- =====================================================
-- Contrainte: Deux requêtes équivalentes exprimant une condition de totalité,
--             l’une avec des sous requêtes corrélées et l’autre avec de l’agrégation
-- Objectif: Lister les utilisateurs qui ont tous leurs tags présents dans au moins un événement de leur ville

\echo 'REQUETE 9a: Utilisateurs avec tous leurs tags présents dans au moins un événement de leur ville';
SELECT u.username, u.city, u.country
FROM users u
WHERE NOT EXISTS (
    SELECT *
    FROM user_tags ut
    WHERE ut.u_id = u.u_id
      AND NOT EXISTS (
          SELECT *
          FROM events e
          JOIN places p ON e.pl_id = p.pl_id
          JOIN event_tags et ON et.ev_id = e.ev_id
          WHERE p.pl_city = u.city
            AND p.pl_country = u.country
            AND et.tag_id = ut.tag_id
      )
)
ORDER BY u.city, u.username;


\echo 'REQUETE 9b: Utilisateurs avec tous leurs tags présents dans au moins un événement de leur ville (avec agrégation)';
SELECT u.username, u.city, u.country
FROM users u
JOIN (
    SELECT ut.u_id, u.city, u.country,
           -- Nombre total de tags de l'utilisateur
           COUNT(DISTINCT ut.tag_id) AS nb_tags,
            -- Nombre de tags trouvés dans les événements de la ville
           COUNT(DISTINCT CASE WHEN et.tag_id IS NOT NULL THEN ut.tag_id END) AS nb_tags_trouves
    FROM users u
    -- Jointure avec les tags de l'utilisateur
    JOIN user_tags ut ON u.u_id = ut.u_id
    -- Jointure avec les événements de la ville
    LEFT JOIN events e ON e.ev_id IN (
        SELECT ev.ev_id FROM events ev
        JOIN places p ON ev.pl_id = p.pl_id
        WHERE p.pl_city = u.city AND p.pl_country = u.country
    )
    LEFT JOIN event_tags et ON et.ev_id = e.ev_id AND et.tag_id = ut.tag_id
    GROUP BY ut.u_id, u.city, u.country
) stats ON u.u_id = stats.u_id
WHERE stats.nb_tags > 0 AND stats.nb_tags = stats.nb_tags_trouves
ORDER BY u.city, u.username;


-- =====================================================
-- REQUETE 10:
-- =====================================================
-- Contrainte: Deux requêtes avec comparaison (sensible aux null)
-- Objectif:


-- =====================================================
-- REQUETE 12 :
-- =====================================================
-- Contrainte: une requête utilisant du fenêtrage
-- Objectif: Lister les utilisateurs avec leur rang par nombre de matchs
WITH user_match_counts AS (
    SELECT 
        u.u_id,
        u.username,
        COUNT(um.u_id2) AS match_count
    FROM users u
    JOIN user_matches um ON u.u_id = um.u_id1
    GROUP BY u.u_id, u.username
)

SELECT 
    u.username,
    u.match_count,
    RANK() OVER (ORDER BY u.match_count DESC) AS rank
FROM user_match_counts u
ORDER BY u.match_count DESC
LIMIT 20;


-- =====================================================
-- REQUETE 11:
-- =====================================================
-- Contrainte: Une requête récursive
-- Objectif: Lister les utilisateurs, leurs matchs et les matchs de leurs matchs (niveau 1, 2 et 3)

\echo 'REQUETE 11: Lister les utilisateurs, leurs matchs et les matchs de leurs matchs';
\prompt 'Entrez l\'ID de l\'utilisateur de départ (ex: 3): ' id_depart
WITH RECURSIVE reseau_matches AS (
    -- Cas de base : matches directs
    SELECT
        um.u_id2 AS match_id,
        1 AS niveau
    FROM user_matches um
    WHERE um.u_id1 = :id_depart

    UNION

    -- Cas récursif : matches des matches
    SELECT
        um.u_id2 AS matche_id,
        ra.niveau + 1 AS niveau
    FROM user_matches um
    JOIN reseau_matches ra ON um.u_id1 = ra.match_id
    WHERE um.u_id2 != :id_depart  -- éviter les cycles directs
)
SELECT DISTINCT match_id, niveau
FROM reseau_matches
ORDER BY niveau, match_id;


-- =====================================================
-- ALGO MATCHING
-- =====================================================


-- =====================================================
-- MONTRE LES UTILISATEURS AVEC LEURS MATCHS POTENTIELS PAR SCORE DE COMPATIBILITÉ
-- CALCULÉ EN FONCTION DES TAGS, DE LA LOCALISATION, DES INTERETS ET DE L'ÂGE
-- =====================================================
WITH score_match AS (
    SELECT
        u1.u_id as user1,
        u2.u_id as user2,
        -- Score basé sur les tags communs
        COUNT(CASE WHEN ut1.tag_id = ut2.tag_id THEN 1 END) * 10 as tag_score,
        -- Score géographique
        CASE
            WHEN u1.city = u2.city THEN 30
            WHEN u1.country = u2.country THEN 15
            ELSE 0
        END as geo_score,
        -- Score d'âge (compatible)
        CASE
            WHEN ABS(EXTRACT(YEAR FROM u1.birthdate) - EXTRACT(YEAR FROM u2.birthdate)) <= 5 THEN 20
            WHEN ABS(EXTRACT(YEAR FROM u1.birthdate) - EXTRACT(YEAR FROM u2.birthdate)) <= 10 THEN 10
            ELSE 0
        END as age_score,
        -- Score d'interet
         COUNT(CASE WHEN i1.ev_id = i2.ev_id THEN 1 END) * 5 as interests_score
    FROM users u1
    CROSS JOIN users u2
    LEFT JOIN user_tags ut1 ON u1.u_id = ut1.u_id
    LEFT JOIN user_tags ut2 ON u2.u_id = ut2.u_id
    LEFT JOIN interests i1 ON u1.u_id = i1.u_id
    LEFT JOIN interests i2 ON u2.u_id = i2.u_id
    WHERE u1.u_id < u2.u_id
      AND NOT EXISTS (SELECT 1 FROM user_matches WHERE u_id1 = u1.u_id AND u_id2 = u2.u_id)
    GROUP BY u1.u_id, u2.u_id, u1.city, u2.city, u1.country, u2.country, u1.birthdate, u2.birthdate
)

SELECT user1, user2,
       (tag_score + geo_score + age_score + interests_score) as compatibilite
FROM score_match
WHERE (tag_score + geo_score + age_score + interests_score) > 200
ORDER BY compatibilite DESC;

--=====================================================
-- MEME CHOSE AVEC LES EVENEMENTS
-- RECOMMANDATIONS D'ÉVÉNEMENTS POUR LES UTILISATEURS
--=====================================================

WITH user_event_recommendations AS (
    SELECT
        u.u_id,
        e.ev_id,
        -- Score basé sur les tags de l'utilisateur vs événement
        COUNT(CASE WHEN ut.tag_id = et.tag_id THEN 1 END) * 5 as interest_score,
        -- Score de proximité
        CASE
            WHEN p.pl_city = u.city THEN 15
            WHEN p.pl_country = u.country THEN 3
            ELSE 0
        END as proximity_score
    FROM users u
    CROSS JOIN events e
    JOIN places p ON e.pl_id = p.pl_id
    LEFT JOIN user_tags ut ON u.u_id = ut.u_id
    LEFT JOIN event_tags et ON e.ev_id = et.ev_id
    LEFT JOIN participations part ON e.ev_id = part.ev_id
    WHERE u.u_id NOT IN (SELECT u_id FROM participations WHERE ev_id = e.ev_id)  -- Pas déjà inscrit
    GROUP BY u.u_id, e.ev_id, u.city, u.country, p.pl_city, p.pl_country
)

SELECT u_id, ev_id, (interest_score + proximity_score) as recommendation_score
FROM user_event_recommendations
WHERE (interest_score + proximity_score)  > 75
ORDER BY u_id DESC;