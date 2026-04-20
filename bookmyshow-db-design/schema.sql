-- BookMyShowDb Schema + Sample Data + P1/P2 Queries
-- MySQL 8+ compatible

DROP DATABASE IF EXISTS BookMyShowDb;
CREATE DATABASE BookMyShowDb;
USE BookMyShowDb;

-- =========================
-- P1: Table Creation (DDL)
-- =========================

CREATE TABLE users (
    user_id CHAR(36) PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE movies (
    movie_id CHAR(36) PRIMARY KEY,
    movie_name VARCHAR(200) NOT NULL,
    movie_length_minutes INT NOT NULL,
    language VARCHAR(50) NOT NULL,
    certificate VARCHAR(10),
    CONSTRAINT chk_movie_length CHECK (movie_length_minutes > 0)
);

CREATE TABLE theatres (
    theatre_id CHAR(36) PRIMARY KEY,
    theatre_name VARCHAR(150) NOT NULL,
    theatre_location VARCHAR(255) NOT NULL
);

CREATE TABLE shows (
    show_id CHAR(36) PRIMARY KEY,
    movie_id CHAR(36) NOT NULL,
    theatre_id CHAR(36) NOT NULL,
    show_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    base_price DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_shows_movie
        FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_shows_theatre
        FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT uq_theatre_show_slot UNIQUE (theatre_id, show_date, start_time),
    CONSTRAINT chk_show_price CHECK (base_price >= 0),
    CONSTRAINT chk_show_time CHECK (end_time > start_time)
);

CREATE TABLE bookings (
    booking_id CHAR(36) PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    show_id CHAR(36) NOT NULL,
    booking_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ticket_count INT NOT NULL,
    booking_amount DECIMAL(10,2) NOT NULL,
    booking_status ENUM('PENDING', 'CONFIRMED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    CONSTRAINT fk_bookings_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_bookings_show
        FOREIGN KEY (show_id) REFERENCES shows(show_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_ticket_count CHECK (ticket_count > 0),
    CONSTRAINT chk_booking_amount CHECK (booking_amount >= 0)
);

CREATE INDEX idx_shows_theatre_date ON shows(theatre_id, show_date);
CREATE INDEX idx_bookings_user ON bookings(user_id);
CREATE INDEX idx_bookings_show ON bookings(show_id);

-- =========================
-- P1: Sample Data (Dummy)
-- =========================

INSERT INTO users (user_id, username, email, password_hash) VALUES
('11111111-1111-1111-1111-111111111111', 'Aman', 'aman@example.com', 'hash_aman'),
('22222222-2222-2222-2222-222222222222', 'Neha', 'neha@example.com', 'hash_neha'),
('33333333-3333-3333-3333-333333333333', 'Ravi', 'ravi@example.com', 'hash_ravi');

INSERT INTO movies (movie_id, movie_name, movie_length_minutes, language, certificate) VALUES
('aaaaaaa1-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'Dune: Part Two', 166, 'English', 'UA'),
('aaaaaaa2-aaaa-aaaa-aaaa-aaaaaaaaaaa2', '12th Fail', 147, 'Hindi', 'U'),
('aaaaaaa3-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'Interstellar', 169, 'English', 'UA');

INSERT INTO theatres (theatre_id, theatre_name, theatre_location) VALUES
('bbbbbbb1-bbbb-bbbb-bbbb-bbbbbbbbbbb1', 'PVR Orion', 'Bengaluru'),
('bbbbbbb2-bbbb-bbbb-bbbb-bbbbbbbbbbb2', 'INOX Mega Mall', 'Bengaluru');

INSERT INTO shows (show_id, movie_id, theatre_id, show_date, start_time, end_time, base_price) VALUES
('ccccccc1-cccc-cccc-cccc-ccccccccccc1', 'aaaaaaa1-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'bbbbbbb1-bbbb-bbbb-bbbb-bbbbbbbbbbb1', '2026-04-20', '10:00:00', '12:46:00', 250.00),
('ccccccc2-cccc-cccc-cccc-ccccccccccc2', 'aaaaaaa2-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'bbbbbbb1-bbbb-bbbb-bbbb-bbbbbbbbbbb1', '2026-04-20', '14:00:00', '16:27:00', 180.00),
('ccccccc3-cccc-cccc-cccc-ccccccccccc3', 'aaaaaaa3-aaaa-aaaa-aaaa-aaaaaaaaaaa3', 'bbbbbbb1-bbbb-bbbb-bbbb-bbbbbbbbbbb1', '2026-04-20', '19:00:00', '21:49:00', 220.00),
('ccccccc4-cccc-cccc-cccc-ccccccccccc4', 'aaaaaaa1-aaaa-aaaa-aaaa-aaaaaaaaaaa1', 'bbbbbbb2-bbbb-bbbb-bbbb-bbbbbbbbbbb2', '2026-04-20', '11:30:00', '14:16:00', 230.00),
('ccccccc5-cccc-cccc-cccc-ccccccccccc5', 'aaaaaaa2-aaaa-aaaa-aaaa-aaaaaaaaaaa2', 'bbbbbbb1-bbbb-bbbb-bbbb-bbbbbbbbbbb1', '2026-04-21', '11:00:00', '13:27:00', 170.00);

INSERT INTO bookings (booking_id, user_id, show_id, booking_time, ticket_count, booking_amount, booking_status) VALUES
('ddddddd1-dddd-dddd-dddd-ddddddddddd1', '11111111-1111-1111-1111-111111111111', 'ccccccc1-cccc-cccc-cccc-ccccccccccc1', '2026-04-19 09:15:00', 2, 500.00, 'CONFIRMED'),
('ddddddd2-dddd-dddd-dddd-ddddddddddd2', '22222222-2222-2222-2222-222222222222', 'ccccccc2-cccc-cccc-cccc-ccccccccccc2', '2026-04-19 10:10:00', 3, 540.00, 'PENDING'),
('ddddddd3-dddd-dddd-dddd-ddddddddddd3', '33333333-3333-3333-3333-333333333333', 'ccccccc3-cccc-cccc-cccc-ccccccccccc3', '2026-04-19 11:00:00', 1, 220.00, 'CANCELLED');

-- ================================================
-- P1: Helper query to see entities with sample rows
-- ================================================

SELECT * FROM users;
SELECT * FROM movies;
SELECT * FROM theatres;
SELECT * FROM shows;
SELECT * FROM bookings;

-- =========================================================
-- P2: Shows on a given date at a given theatre with timings
-- =========================================================

-- P2 query (display-ready): all shows in a theatre on a given date with movie names and timings.
-- Inputs: theatre_id, show_date
SELECT
    m.movie_name,
    s.start_time,
    s.end_time,
    s.base_price
FROM shows s
JOIN movies m
    ON m.movie_id = s.movie_id
WHERE s.theatre_id = ?
  AND s.show_date = ?
ORDER BY s.start_time;