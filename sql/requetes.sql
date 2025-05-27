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
-- Cette requête trouve tous les couples d'utilisateurs qui habitent dans la même ville --
SELECT u1.u_id AS user1_id, u1.username AS user1_name, 
       u2.u_id AS user2_id, u2.username AS user2_name,
       u1.city AS shared_city
FROM users u1
JOIN users u2 ON u1.city = u2.city AND u1.u_id < u2.u_id
ORDER BY u1.city, u1.username, u2.username;
