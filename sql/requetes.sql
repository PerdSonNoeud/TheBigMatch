-- TODO : faire les requêtes SQL --

-- 1. Une requête qui porte sur au moins trois tables --
-- Cette requête trouve tous les événements avec leurs lieux et tags associés, requete sur trois table--
SELECT e.ev_id, e.ev_title, p.pl_name, p.pl_city, t.tag_name, t.tag_category
FROM events e
JOIN places p ON e.pl_id = p.pl_id
JOIN event_tags et ON e.ev_id = et.ev_id
JOIN tags t ON et.tag_id = t.tag_id
ORDER BY e.ev_title;

-- 2. Une auto jointure ou jointure réflexive --
-- Cette requête trouve des paires d'utilisateurs qui ont des tags communs --
SELECT u1.username AS utilisateur1, u2.username AS utilisateur2, COUNT(ut1.tag_id) AS tags_communs
FROM users u1
JOIN user_tags ut1 ON u1.u_id = ut1.u_id
JOIN user_tags ut2 ON ut1.tag_id = ut2.tag_id AND ut1.u_id < ut2.u_id
JOIN users u2 ON u2.u_id = ut2.u_id
GROUP BY u1.username, u2.username
HAVING COUNT(ut1.tag_id) > 2
ORDER BY tags_communs DESC;