CREATE DATABASE occupied;
CREATE TABLE occupied.guard_row (id INT PRIMARY KEY);
INSERT INTO occupied.guard_row VALUES (42);
GRANT SELECT ON occupied.* TO 'drupal'@'%';
