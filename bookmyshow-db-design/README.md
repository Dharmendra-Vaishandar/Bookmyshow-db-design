# BookMyShow SQL Schema

This repository contains a normalized MySQL schema for a movie ticket booking platform.

- Database: `BookMyShowDb`
- SQL script (DDL + sample data + P2 query): `schema.sql`

## Finalized Tables

### 1) `users`
- `user_id` CHAR(36), PK
- `username` VARCHAR(100), NOT NULL
- `email` VARCHAR(255), NOT NULL, UNIQUE
- `password_hash` VARCHAR(255), NOT NULL
- `created_at` TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP

### 2) `movies`
- `movie_id` CHAR(36), PK
- `movie_name` VARCHAR(200), NOT NULL
- `movie_length_minutes` INT, NOT NULL, CHECK > 0
- `language` VARCHAR(50), NOT NULL
- `certificate` VARCHAR(10)

### 3) `theatres`
- `theatre_id` CHAR(36), PK
- `theatre_name` VARCHAR(150), NOT NULL
- `theatre_location` VARCHAR(255), NOT NULL

### 4) `shows`
- `show_id` CHAR(36), PK
- `movie_id` CHAR(36), FK -> `movies.movie_id`
- `theatre_id` CHAR(36), FK -> `theatres.theatre_id`
- `show_date` DATE, NOT NULL
- `start_time` TIME, NOT NULL
- `end_time` TIME, NOT NULL, CHECK `end_time > start_time`
- `base_price` DECIMAL(10,2), NOT NULL, CHECK >= 0
- UNIQUE (`theatre_id`, `show_date`, `start_time`)

### 5) `bookings`
- `booking_id` CHAR(36), PK
- `user_id` CHAR(36), FK -> `users.user_id`
- `show_id` CHAR(36), FK -> `shows.show_id`
- `booking_time` TIMESTAMP, NOT NULL, DEFAULT CURRENT_TIMESTAMP
- `ticket_count` INT, NOT NULL, CHECK > 0
- `booking_amount` DECIMAL(10,2), NOT NULL, CHECK >= 0
- `booking_status` ENUM('PENDING','CONFIRMED','CANCELLED'), NOT NULL, DEFAULT 'PENDING'

## Relationship Diagram (ER)

```mermaid
erDiagram
    USERS ||--o{ BOOKINGS : places
    MOVIES ||--o{ SHOWS : scheduled_as
    THEATRES ||--o{ SHOWS : hosts
    SHOWS ||--o{ BOOKINGS : booked_for

    USERS {
      char36 user_id PK
      varchar username
      varchar email UK
      varchar password_hash
      timestamp created_at
    }

    MOVIES {
      char36 movie_id PK
      varchar movie_name
      int movie_length_minutes
      varchar language
      varchar certificate
    }

    THEATRES {
      char36 theatre_id PK
      varchar theatre_name
      varchar theatre_location
    }

    SHOWS {
      char36 show_id PK
      char36 movie_id FK
      char36 theatre_id FK
      date show_date
      time start_time
      time end_time
      decimal base_price
    }

    BOOKINGS {
      char36 booking_id PK
      char36 user_id FK
      char36 show_id FK
      timestamp booking_time
      int ticket_count
      decimal booking_amount
      enum booking_status
    }
```

## Table Flow Diagram

```mermaid
flowchart LR
  U[users] --> B[bookings]
  S[shows] --> B
  M[movies] --> S
  T[theatres] --> S
```

## Normalization Summary

- 1NF: All columns are atomic; no repeating groups.
- 2NF: All non-key columns depend on full primary keys.
- 3NF: No transitive dependency among non-key columns.
- BCNF: Determinants are candidate keys with business uniqueness constraints.

## P2 Output Requirement Mapping

To list all shows for a given theatre on a given date, output includes movie name and timings. 
This is implemented in `schema.sql` with filter only on:
- `shows.theatre_id`
- `shows.show_date`
and join to `movies` only for movie title display.
