-- ============================================================
-- Zephyr Group — Power Supply Feedback System
-- Database Schema & Initial Seed Data
-- ============================================================
-- Server:   MySQL / MariaDB (tested on MariaDB 10.4+)
-- Tool:     phpMyAdmin / XAMPP Apache
-- Usage:    Run this script once to set up the database.
--           Import via phpMyAdmin or execute with:
--           mysql -u root -p < schema.sql
-- ============================================================


-- ---------------------------------------------------------
-- 1. Create and select the database
-- ---------------------------------------------------------
CREATE DATABASE IF NOT EXISTS feedback_system;
USE feedback_system;


-- ---------------------------------------------------------
-- 2. Users table
--    Stores all registered accounts (both regular users
--    and administrators). Supports local auth (email +
--    password) and Google OAuth (google_id).
-- ---------------------------------------------------------
CREATE TABLE users (
    id                INT PRIMARY KEY AUTO_INCREMENT,
    username          VARCHAR(50)  UNIQUE NOT NULL,        -- Unique login handle
    name              VARCHAR(50)  NOT NULL,               -- Display name
    email             VARCHAR(50)  UNIQUE NOT NULL,        -- Unique email address
    password          VARCHAR(255) NOT NULL,               -- bcrypt-hashed password
    role              ENUM('user', 'admin') DEFAULT 'user',-- Access level
    google_id         VARCHAR(255) DEFAULT NULL,           -- Google OAuth ID (nullable)
    profile_picture   VARCHAR(255) DEFAULT NULL,           -- Path to uploaded avatar
    address           TEXT         DEFAULT NULL,           -- User's address
    phone             VARCHAR(15)  DEFAULT NULL,           -- Contact number
    gender            ENUM('male', 'female', 'other') DEFAULT NULL,
    security_question VARCHAR(255) DEFAULT NULL,           -- For password recovery
    security_answer   VARCHAR(255) DEFAULT NULL,           -- Answer (plain text)
    created_at        DATETIME     DEFAULT CURRENT_TIMESTAMP
);


-- ---------------------------------------------------------
-- 3. Feedbacks table
--    Each row is a complaint / feedback submitted by a
--    registered user. Linked to users via foreign key.
--    Admins can toggle status between pending ↔ resolved.
-- ---------------------------------------------------------
CREATE TABLE feedbacks (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    user_id    INT,                                        -- FK → users.id
    message    TEXT         NOT NULL,                      -- Feedback description
    phone      VARCHAR(15)  DEFAULT NULL,                  -- Contact for this issue
    address    TEXT         DEFAULT NULL,                   -- Location of the issue
    status     ENUM('pending', 'resolved') DEFAULT 'pending',
    created_at DATETIME     DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id)             -- Cascade not set; admin
                                                           -- deletes handle this in PHP
);


-- ---------------------------------------------------------
-- 4. Default admin account (seed data)
--    Email:    admin@example.com
--    Password: admin123  (bcrypt hash below)
--    Change these credentials after first login!
-- ---------------------------------------------------------
INSERT INTO users (username, name, email, password, role)
VALUES (
    'admin',
    'Admin',
    'admin@example.com',
    '$2y$10$.36FRXxGumFjko3VCgNHKubh6RfW7XbiXE79u0dJ9KLszVppBSADu',
    'admin'
);
