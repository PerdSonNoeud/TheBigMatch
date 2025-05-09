-- TODO : faire les requêtes SQL --

-- Cette requête trouve tous les événements avec leurs lieux et tags associés--
SELECT e.ev_id, e.ev_title, p.pl_name, p.pl_city, t.tag_name, t.tag_category
FROM events e
JOIN places p ON e.pl_id = p.pl_id
JOIN event_tags et ON e.ev_id = et.ev_id
JOIN tags t ON et.tag_id = t.tag_id
ORDER BY e.ev_title;