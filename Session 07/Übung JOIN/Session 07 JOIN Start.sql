CREATE DATABASE IF NOT EXISTS join_reparatur;
USE join_reparatur;

DROP TABLE IF EXISTS auftraege;
DROP TABLE IF EXISTS geraete;
DROP TABLE IF EXISTS werkstaetten;

CREATE TABLE geraete (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE werkstaetten (
    id INT PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

CREATE TABLE auftraege (
    id INT PRIMARY KEY,
    geraet_id INT NOT NULL,
    werkstatt_id INT NOT NULL,
    status VARCHAR(12) NOT NULL,
    FOREIGN KEY (geraet_id) REFERENCES geraete (id),
    FOREIGN KEY (werkstatt_id) REFERENCES werkstaetten (id)
);

INSERT INTO geraete (id, name) VALUES
    (1, 'Mixer'), (2, 'Radio'), (3, 'Lampe'), (4, 'Toaster');

INSERT INTO werkstaetten (id, name) VALUES
    (10, 'Nord'), (20, 'Süd'), (30, 'West');

INSERT INTO auftraege (id, geraet_id, werkstatt_id, status) VALUES
    (201, 1, 10, 'offen'),
    (202, 2, 10, 'erledigt'),
    (203, 1, 20, 'erledigt'),
    (204, 3, 20, 'offen'),
    (205, 2, 20, 'offen');
