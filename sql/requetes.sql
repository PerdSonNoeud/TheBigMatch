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

