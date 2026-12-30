-- Local development only. Run as a MySQL administrator after creating MediaDB.
-- Requires MySQL 8.0.18+ for random password generation.
-- Run once for a new account; if media_app exists, do not drop it.
-- Save the generated password privately and put it in the local .env file.
CREATE USER 'media_app'@'localhost' IDENTIFIED BY RANDOM PASSWORD;
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON MediaDB.* TO 'media_app'@'localhost';
SHOW GRANTS FOR 'media_app'@'localhost';
