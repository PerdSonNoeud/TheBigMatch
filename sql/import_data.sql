\c bigmatch;

-- Import user data
\copy users(username, birthdate, gender, orientation, city, country, email) FROM 'CSV/output/users.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import user descriptions
\copy descriptions(u_id, weight, height, eyes_color, hair_color, hair_type, skin_type, corpulence, hobbies) FROM 'CSV/output/descriptions.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import places data
\copy places(pl_name, pl_address, pl_city, pl_country, pl_type, pl_capacity, pl_disponibility) FROM 'CSV/output/places.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import events data
\copy events(ev_title, ev_description, ev_start, ev_end, ev_price, u_id, pl_id, ev_source) FROM 'CSV/output/events.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import tags data
\copy tags(tag_name, tag_category, tag_subcategory) FROM 'CSV/output/tags.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import social media data
\copy social_media(sm_name, sm_type) FROM 'CSV/output/social_media.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import interactions data
\copy interactions(u_id_source, u_id_target, int_type, int_date, int_cancelled) FROM 'CSV/output/interactions.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import activities data
\copy activities(u_id, act_type, act_date, act_content, act_url) FROM 'CSV/output/activities.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import user tags data
\copy user_tags(u_id, tag_id, ut_date) FROM 'CSV/output/user_tags.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import place tags data
\copy place_tags(pl_id, tag_id, pt_date) FROM 'CSV/output/place_tags.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import event tags data
\copy event_tags(ev_id, tag_id, et_date) FROM 'CSV/output/event_tags.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import user matches data
\copy user_matches(u_id1, u_id2, match_date) FROM 'CSV/output/user_matches.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import participations data
\copy participations(u_id, ev_id, part_date) FROM 'CSV/output/participations.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import interests data
\copy interests(u_id, ev_id, int_date) FROM 'CSV/output/interests.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import recommendations data
\copy recommandations(u_id, rec_target_type, rec_target_id, rec_type, rec_score, rec_date, rec_reason) FROM 'CSV/output/recommendations.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import subscriptions data
\copy subscriptions(u_id, sub_type, sub_start, sub_end, sub_price, sub_advantages) FROM 'CSV/output/subscriptions.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;

-- Import social profiles data
\copy social_profile(u_id, sm_id, sp_username, sp_url) FROM 'CSV/output/social_profiles.csv' WITH DELIMITER ',' NULL 'NULL' CSV HEADER;