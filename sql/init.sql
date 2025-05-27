-- This script initializes the database for the BigMatch project.
-- Create the database and connect to it.
\c bigmatch;

-- Drop existing tables if they exist.
DROP TABLE IF EXISTS descriptions CASCADE;
DROP TABLE IF EXISTS interactions CASCADE;
DROP TABLE IF EXISTS participations CASCADE;
DROP TABLE IF EXISTS interests CASCADE;
DROP TABLE IF EXISTS activities CASCADE;
DROP TABLE IF EXISTS social_profile CASCADE;
DROP TABLE IF EXISTS subscriptions CASCADE;
DROP TABLE IF EXISTS recommandations CASCADE;
DROP TABLE IF EXISTS tags CASCADE;
DROP TABLE IF EXISTS events CASCADE;
DROP TABLE IF EXISTS places CASCADE;
DROP TABLE IF EXISTS social_media CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS user_tags CASCADE;
DROP TABLE IF EXISTS place_tags CASCADE;
DROP TABLE IF EXISTS event_tags CASCADE;
DROP TABLE IF EXISTS user_matches CASCADE;

-- Create the users table.
CREATE TABLE users (
    u_id SERIAL PRIMARY KEY,
    username VARCHAR(150) UNIQUE NOT NULL,
    birthdate DATE NOT NULL,
    gender VARCHAR(15) NOT NULL,
    orientation VARCHAR(10) NOT NULL,
    city VARCHAR(150) NOT NULL,
    country VARCHAR(150) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

-- Create the descriptions table.
CREATE TABLE descriptions (
    desc_id SERIAL PRIMARY KEY,
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    weight FLOAT NOT NULL,
    height FLOAT NOT NULL,
    eyes_color VARCHAR(20) NOT NULL,
    hair_color VARCHAR(20) NOT NULL,
    hair_type VARCHAR(20) NOT NULL,
    skin_type VARCHAR(20) NOT NULL,
    corpulence VARCHAR(20) NOT NULL,
    hobbies TEXT[] NOT NULL
);

-- Create the subscriptions table.
CREATE TABLE subscriptions (
    sub_id SERIAL PRIMARY KEY,
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    sub_type VARCHAR(20) NOT NULL,
    sub_start TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sub_end TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sub_price FLOAT NOT NULL,
    sub_advantages TEXT[] NOT NULL
);

-- Create the places table.
CREATE TABLE places (
    pl_id SERIAL PRIMARY KEY,
    pl_name VARCHAR(100) NOT NULL,
    pl_address VARCHAR(255) NOT NULL,
    pl_city VARCHAR(150) NOT NULL,
    pl_country VARCHAR(150) NOT NULL,
    pl_type VARCHAR(150) NOT NULL,
    pl_capacity INT NOT NULL,
    pl_disponibility BOOLEAN DEFAULT TRUE NOT NULL
);

-- Create the events table.
CREATE TABLE events (
    ev_id SERIAL PRIMARY KEY,
    ev_title VARCHAR(100) NOT NULL,
    ev_description TEXT NOT NULL,
    ev_start TIMESTAMP NOT NULL,
    ev_end TIMESTAMP NOT NULL,
    ev_price FLOAT NOT NULL,
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    pl_id INT REFERENCES places(pl_id) ON DELETE CASCADE,
    ev_source VARCHAR(150) NOT NULL
);

-- Create the recommandations table.
CREATE TABLE recommandations (
    rec_id SERIAL PRIMARY KEY,
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    rec_target_type VARCHAR(20) NOT NULL, -- soit un user ou un event
    rec_target_id INT NOT NULL, -- soit u_id ou ev_id
    rec_type VARCHAR(20) NOT NULL,
    rec_score FLOAT NOT NULL,
    rec_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    rec_reason TEXT NOT NULL
);

-- Create the interests table.
CREATE TABLE interests (
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    ev_id INT REFERENCES events(ev_id) ON DELETE CASCADE,
    PRIMARY KEY (u_id, ev_id),
    int_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Create the participations table.
CREATE TABLE participations (
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    ev_id INT REFERENCES events(ev_id) ON DELETE CASCADE,
    part_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    PRIMARY KEY (u_id, ev_id)
);

-- Create the interactions table.
CREATE TABLE interactions (
    int_id SERIAL PRIMARY KEY,
    u_id_source INT REFERENCES users(u_id) ON DELETE CASCADE,
    u_id_target INT REFERENCES users(u_id) ON DELETE CASCADE,
    int_type VARCHAR(20) NOT NULL,
    int_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    int_cancelled BOOLEAN DEFAULT NULL
);

-- Create the social_media table.
CREATE TABLE social_media (
    sm_id SERIAL PRIMARY KEY,
    sm_name VARCHAR(150) NOT NULL,
    sm_type VARCHAR(20) NOT NULL
);

-- Create the social_profile table.
CREATE TABLE social_profile (
    sp_id SERIAL PRIMARY KEY,
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    sm_id INT REFERENCES social_media(sm_id) ON DELETE CASCADE,
    sp_username VARCHAR(150) NOT NULL,
    sp_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sp_url VARCHAR(255) NOT NULL
);

-- Create the activities table.
CREATE TABLE activities (
    act_id SERIAL PRIMARY KEY,
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    act_type VARCHAR(20) NOT NULL,
    act_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    act_content TEXT NOT NULL,
    act_url VARCHAR(255) NOT NULL
);

-- Create the tags table.
CREATE TABLE tags (
    tag_id SERIAL PRIMARY KEY,
    tag_name VARCHAR(150) NOT NULL,
    tag_category VARCHAR(150) NOT NULL,
    tag_subcategory VARCHAR(150) NOT NULL
);

-- Create the user_tags table 
CREATE TABLE user_tags (
    u_id INT REFERENCES users(u_id) ON DELETE CASCADE,
    tag_id INT REFERENCES tags(tag_id) ON DELETE CASCADE,
    PRIMARY KEY (u_id, tag_id),
    ut_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Create the place_tags
CREATE TABLE place_tags (
    pl_id INT REFERENCES places(pl_id) ON DELETE CASCADE,
    tag_id INT REFERENCES tags(tag_id) ON DELETE CASCADE,
    PRIMARY KEY (pl_id, tag_id),
    pt_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Create the event_tags table.
CREATE TABLE event_tags (
    ev_id INT REFERENCES events(ev_id) ON DELETE CASCADE,
    tag_id INT REFERENCES tags(tag_id) ON DELETE CASCADE,
    PRIMARY KEY (ev_id, tag_id),
    et_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Create the user_matches table.
CREATE TABLE user_matches (
    u_id1 INT REFERENCES users(u_id) ON DELETE CASCADE,
    u_id2 INT REFERENCES users(u_id) ON DELETE CASCADE,
    match_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    match_status VARCHAR(20) DEFAULT 'active' NOT NULL,
    PRIMARY KEY (u_id1, u_id2)
);


