CREATE DATABASE IF NOT EXISTS join_shop;
USE join_shop;

DROP TABLE IF EXISTS bestellungen;
DROP TABLE IF EXISTS produkte;
DROP TABLE IF EXISTS kunden;

CREATE TABLE kunden (
    id INT PRIMARY KEY,
    name VARCHAR(60) NOT NULL,
    ort VARCHAR(40) NOT NULL,
    empfohlen_von INT,
    FOREIGN KEY (empfohlen_von) REFERENCES kunden (id)
);

CREATE TABLE produkte (
    id INT PRIMARY KEY,
    name VARCHAR(60) NOT NULL,
    kategorie VARCHAR(30) NOT NULL,
    preis DECIMAL(6, 2) NOT NULL
);

CREATE TABLE bestellungen (
    id INT PRIMARY KEY,
    kunde_id INT NOT NULL,
    produkt_id INT NOT NULL,
    menge INT NOT NULL,
    FOREIGN KEY (kunde_id) REFERENCES kunden (id),
    FOREIGN KEY (produkt_id) REFERENCES produkte (id)
);

INSERT INTO kunden (id, name, ort, empfohlen_von) VALUES
    (1, 'Ada', 'Bern', NULL),
    (2, 'Ben', 'Thun', NULL),
    (3, 'Cem', 'Bern', NULL),
    (4, 'Dina', 'Biel', NULL),
    (5, 'Eva', 'Thun', NULL);

UPDATE kunden SET empfohlen_von = 1 WHERE id IN (2, 3);

INSERT INTO produkte (id, name, kategorie, preis) VALUES
    (11, 'Flasche', 'Wandern', 12.00),
    (12, 'Zeltmatte', 'Camping', 30.00),
    (13, 'Packsack', 'Zubehör', 7.50),
    (14, 'Kocher', 'Camping', 35.00),
    (15, 'Karte Bern', 'Wandern', 12.50);

INSERT INTO bestellungen (id, kunde_id, produkt_id, menge) VALUES
    (101, 1, 11, 2),
    (102, 1, 12, 1),
    (103, 2, 13, 3),
    (104, 3, 14, 1),
    (105, 3, 12, 2),
    (106, 4, 11, 1);
