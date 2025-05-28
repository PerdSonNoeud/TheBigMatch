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
-- REQUETE 1: Identifier les evenements les plus populaires par ville avec statistiques detaillees
-- =====================================================
-- Contrainte: 3+ tables (events, places, participations, users)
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
    LEFT JOIN participations part ON e.ev_id = part.ev_id -- Left join pour inclure les evenements sans participants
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
-- REQUETE 2: Identifier les matchs entre deux utilisateurs d'un même pays
-- =====================================================
-- Contrainte: Requête réflexive (auto-jointure)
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
-- REQUETE 3 : Identifier les utilisateurs qui ont plus de matchs que la moyenne des utilisateurs de leur pays
-- =====================================================
-- Contrainte : Utilisation d'une sous-requête corrélée (obligatoire ici)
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
-- REQUETE 4: Analyser les utilisateurs les plus actifs
-- =====================================================
-- Contrainte: Sous-requête dans le FROM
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
    -- Sous-requête dans le FROM, on regarde les utilisateurs et leurs interactions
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
WHERE stats.nb_interactions > 2 OR stats.nb_events > 1
ORDER BY "Score activité" DESC
LIMIT 20;

\echo 'REQUETE 4: Utilisateurs les plus actifs'
SELECT * FROM vue_utilisateurs_actifs;

-- =====================================================
-- REQUETE 5: Trouver les événements dans les villes qui ont beaucoup d'utilisateurs
-- =====================================================
-- Contrainte: Sous-requête dans le WHERE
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
    HAVING COUNT(*) >= 4  -- Villes avec au moins 4 utilisateurs
)
GROUP BY e.ev_id, e.ev_title, p.pl_city, p.pl_country, e.ev_price, e.ev_start
ORDER BY "Participants" DESC, "Prix (EUR)"
LIMIT 15;

\echo 'REQUETE 5: Événements dans les villes populaires'
SELECT * FROM vue_evenements_villes_populaires;

-- =====================================================
-- REQUETE 6: Identifier les villes dynamiques (beaucoup d'utilisateurs ET d'événements)
-- =====================================================
-- Contrainte: GROUP BY et HAVING avec agrégats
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
HAVING COUNT(DISTINCT u.u_id) >= 3    -- Au moins 3 utilisateurs
   AND COUNT(DISTINCT e.ev_id) >= 1       -- Au moins 1 événements
   AND COUNT(DISTINCT part.u_id) >= 2      -- Au moins 2 participants au total
ORDER BY "Nb utilisateurs" DESC, "Nb événements" DESC
LIMIT 15;

\echo 'REQUETE 6: Villes dynamiques (utilisateurs + événements)'
SELECT * FROM vue_villes_dynamiques;

-- =====================================================
-- REQUETE 7: Pour chaque pays, calculer la moyenne des totaux de matchs par ville
-- =====================================================
-- Contrainte: Calcul de deux agrégats (moyenne des totaux)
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
-- REQUETE 8: Liste des utilisateurs et leur nombre de matchs (y compris ceux sans match)
-- =====================================================
-- Contrainte: Requête avec jointure externe (LEFT JOIN, RIGHT JOIN ou FULL JOIN)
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
-- REQUETE 9: Lister les utilisateurs qui ont tous leurs tags présents dans au moins un événement de leur ville
-- =====================================================
-- Contrainte: Deux requêtes équivalentes exprimant une condition de totalité,
--             l’une avec des sous requêtes corrélées et l’autre avec de l’agrégation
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
-- REQUETE 10: Comparaison du nombre d’intérêts et de participations par utilisateur (NULLs gérés)
-- =====================================================
-- Contrainte: Deux requêtes avec comparaison (sensible aux null)
\echo 'REQUETE 10a : Utilisateurs avec plus d’intérêts que de participations (NULLs gérés)'
SELECT
    u.username,
    COALESCE(nb_interets, 0) AS nb_interets,
    COALESCE(nb_participations, 0) AS nb_participations
FROM users u
LEFT JOIN (
    SELECT i.u_id, COUNT(*) AS nb_interets
    FROM interests i
    GROUP BY i.u_id
) interet ON u.u_id = interet.u_id
LEFT JOIN (
    SELECT p.u_id, COUNT(*) AS nb_participations
    FROM participations p
    GROUP BY p.u_id
) participation ON u.u_id = participation.u_id
WHERE COALESCE(nb_participations, 0) > COALESCE(nb_interets, 0)
ORDER BY nb_participations DESC, nb_interets ASC
LIMIT 20;

\echo 'REQUETE 10b : Utilisateurs avec plus de participations que d’intérêts (NULLs gérés)'
SELECT
    u.username,
    COALESCE(nb_interets, 0) AS nb_interets,
    COALESCE(nb_participations, 0) AS nb_participations
FROM users u
LEFT JOIN (
    SELECT i.u_id, COUNT(*) AS nb_interets
    FROM interests i
    GROUP BY i.u_id
) interet ON u.u_id = interet.u_id
LEFT JOIN (
    SELECT p.u_id, COUNT(*) AS nb_participations
    FROM participations p
    GROUP BY p.u_id
) participation ON u.u_id = participation.u_id
WHERE COALESCE(nb_participations, 0) > COALESCE(nb_interets, 0)
ORDER BY nb_participations DESC, nb_interets ASC
LIMIT 20;

-- =====================================================
-- REQUETE 11: Lister les utilisateurs, leurs matchs et les matchs de leurs matchs (niveau 1, 2 et 3)
-- =====================================================
-- Contrainte: Une requête récursive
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
-- REQUETE 12 : Lister les utilisateurs avec leur rang par nombre de matchs
-- =====================================================
-- Contrainte: une requête utilisant du fenêtrage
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
-- REQUETE 13 : Les évenements les plus populaires auprès des jeunes (18, 25 ans)
-- =====================================================
\echo 'REQUETE 13: Événements les plus populaires auprès des jeunes (18, 25 ans)';
SELECT
    e.ev_title AS "Événement",
    p.pl_city AS "Ville",
    COUNT(DISTINCT part.u_id) AS "Participants 18-25 ans"
FROM events e
JOIN places p ON e.pl_id = p.pl_id
JOIN participations part ON e.ev_id = part.ev_id
JOIN users u ON part.u_id = u.u_id
WHERE EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 18 AND 25
GROUP BY e.ev_id, e.ev_title, p.pl_city
ORDER BY "Participants 18-25 ans" DESC
LIMIT 15;

-- =====================================================
-- REQUETE 14 : Nombre de likes reçus par ville
-- =====================================================
SELECT
    u.city AS "Ville",
    COUNT(*) AS "Likes reçus"
FROM interactions i
JOIN users u ON i.u_id_target = u.u_id
WHERE i.int_type = 'like'
GROUP BY u.city
ORDER BY "Likes reçus" DESC
LIMIT 10;

-- =====================================================
-- REQUETE 15 : Lister l'abonnement le plus populaire par pays
-- =====================================================
SELECT
    pays,
    "Type d'abonnement",
    "Nombre d'utilisateurs"
FROM (
    SELECT
        u.country AS pays,
        s.sub_type AS "Type d'abonnement",
        COUNT(DISTINCT s.u_id) AS "Nombre d'utilisateurs",
        RANK() OVER (PARTITION BY u.country ORDER BY COUNT(DISTINCT s.u_id) DESC) AS rang
    FROM subscriptions s
    JOIN users u ON s.u_id = u.u_id
    GROUP BY u.country, s.sub_type
) stats
WHERE rang = 1
ORDER BY pays;

-- =====================================================
-- REQUETE 16 : Statistiques de genre par pays
-- =====================================================
SELECT
    u.country AS "Pays",
    ROUND(100.0 * SUM(CASE WHEN u.gender = 'male' THEN 1 ELSE 0 END) / COUNT(*), 2) AS "% hommes",
    ROUND(100.0 * SUM(CASE WHEN u.gender = 'female' THEN 1 ELSE 0 END) / COUNT(*), 2) AS "% femmes",
    ROUND(100.0 * SUM(CASE WHEN u.gender = 'non-binary' THEN 1 ELSE 0 END) / COUNT(*), 2) AS "% non-binaires"
FROM users u
GROUP BY u.country
ORDER BY "Pays";

-- =====================================================
-- REQUETE 17 : Comparaison abonnements/matches par pays
-- =====================================================
SELECT
    u.country AS "Pays",
    ROUND(100.0 * COUNT(DISTINCT s.u_id) / COUNT(*), 2) AS "% abonnés",
    ROUND(100.0 * COUNT(DISTINCT um.u_id1) / COUNT(*), 2) AS "% avec match"
FROM users u
LEFT JOIN subscriptions s ON u.u_id = s.u_id
LEFT JOIN user_matches um ON u.u_id = um.u_id1
GROUP BY u.country
ORDER BY "% abonnés" DESC, "% avec match" DESC, "Pays";

-- =====================================================
-- REQUETE 18 : Top 10 des utilisateurs avec le plus de likes reçus par rapport à leur nombre de match
-- =====================================================
SELECT
    u.username AS "Utilisateur",
    COUNT(i.int_id) AS "Likes reçus",
    COUNT(DISTINCT um.u_id2) AS "Nombre de matchs",
    ROUND(
        CASE WHEN COUNT(DISTINCT um.u_id2) > 0
            THEN (COUNT(i.int_id)::float / COUNT(DISTINCT um.u_id2))::numeric
            ELSE 0
        END, 2
    ) AS "Ratio likes/match"
FROM users u
LEFT JOIN interactions i ON i.u_id_target = u.u_id AND i.int_type = 'like'
LEFT JOIN user_matches um ON um.u_id1 = u.u_id
GROUP BY u.u_id, u.username
HAVING COUNT(DISTINCT um.u_id2) > 0
ORDER BY "Ratio likes/match" DESC, "Likes reçus" DESC
LIMIT 10;

-- =====================================================
-- REQUETE 19 : Top 10 des utilisateurs les plus actifs par nombre d'interactions
-- =====================================================
SELECT
    u.username AS "Utilisateur",
    COUNT(i.int_id) AS "Nombre d'interactions"
FROM users u
LEFT JOIN interactions i ON (u.u_id = i.u_id_source OR u.u_id = i.u_id_target)
GROUP BY u.u_id, u.username
ORDER BY "Nombre d'interactions" DESC
LIMIT 10;

-- =====================================================
-- REQUETE 20 : Nombre de likes reçus par attributs physiques
-- =====================================================
SELECT
    'Cheveux: ' || d.hair_color AS "Attribut",
    COUNT(i.int_id) AS "Likes reçus"
FROM users u
JOIN descriptions d ON u.u_id = d.u_id
LEFT JOIN interactions i ON i.u_id_target = u.u_id AND i.int_type = 'like'
GROUP BY d.hair_color

UNION ALL

SELECT
    'Yeux: ' || d.eyes_color AS "Attribut",
    COUNT(i.int_id) AS "Likes reçus"
FROM users u
JOIN descriptions d ON u.u_id = d.u_id
LEFT JOIN interactions i ON i.u_id_target = u.u_id AND i.int_type = 'like'
GROUP BY d.eyes_color

UNION ALL

SELECT
    'Âge: ' ||
    CASE
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) < 18 THEN '<18'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 18 AND 24 THEN '18-24'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 25 AND 34 THEN '25-34'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 35 AND 44 THEN '35-44'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS "Attribut",
    COUNT(i.int_id) AS "Likes reçus"
FROM users u
JOIN descriptions d ON u.u_id = d.u_id
LEFT JOIN interactions i ON i.u_id_target = u.u_id AND i.int_type = 'like'
GROUP BY
    CASE
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) < 18 THEN '<18'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 18 AND 24 THEN '18-24'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 25 AND 34 THEN '25-34'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 35 AND 44 THEN '35-44'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, u.birthdate)) BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END

UNION ALL

SELECT
    'Taille: ' ||
    CASE
        WHEN d.height < 150 THEN '<150cm'
        WHEN d.height BETWEEN 150 AND 159 THEN '150-159cm'
        WHEN d.height BETWEEN 160 AND 169 THEN '160-169cm'
        WHEN d.height BETWEEN 170 AND 179 THEN '170-179cm'
        WHEN d.height BETWEEN 180 AND 189 THEN '180-189cm'
        ELSE '190cm+'
    END AS "Attribut",
    COUNT(i.int_id) AS "Likes reçus"
FROM users u
JOIN descriptions d ON u.u_id = d.u_id
LEFT JOIN interactions i ON i.u_id_target = u.u_id AND i.int_type = 'like'
GROUP BY
    CASE
        WHEN d.height < 150 THEN '<150cm'
        WHEN d.height BETWEEN 150 AND 159 THEN '150-159cm'
        WHEN d.height BETWEEN 160 AND 169 THEN '160-169cm'
        WHEN d.height BETWEEN 170 AND 179 THEN '170-179cm'
        WHEN d.height BETWEEN 180 AND 189 THEN '180-189cm'
        ELSE '190cm+'
    END

ORDER BY "Likes reçus" DESC;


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
    CROSS JOIN users u2 -- Cross join pour comparer tous les utilisateurs entre eux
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
        COUNT(CASE WHEN ut.tag_id = et.tag_id THEN 1 END) * 5 as interest_score, -- On regarde les tags de l'utilisateur et de l'événement
        -- Score de proximité
        CASE
            WHEN p.pl_city = u.city THEN 15
            WHEN p.pl_country = u.country THEN 3
            ELSE 0
        END as proximity_score
    FROM users u
    CROSS JOIN events e -- Cross join pour comparer tous les événements avec tous les utilisateurs
    JOIN places p ON e.pl_id = p.pl_id -- Smple join pour récupérer la ville et le pays de l'événement
    LEFT JOIN user_tags ut ON u.u_id = ut.u_id -- Left join pour les tags de l'utilisateur
    LEFT JOIN event_tags et ON e.ev_id = et.ev_id
    LEFT JOIN participations part ON e.ev_id = part.ev_id
    WHERE u.u_id NOT IN (SELECT u_id FROM participations WHERE ev_id = e.ev_id)  -- Pas déjà inscrit
    GROUP BY u.u_id, e.ev_id, u.city, u.country, p.pl_city, p.pl_country
)

SELECT u_id, ev_id, (interest_score + proximity_score) as recommendation_score
FROM user_event_recommendations
WHERE (interest_score + proximity_score)  > 110
ORDER BY u_id DESC;