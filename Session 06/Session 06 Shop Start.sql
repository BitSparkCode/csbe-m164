CREATE DATABASE IF NOT EXISTS select_shop;
USE select_shop;

DROP TABLE IF EXISTS bestellungen;
CREATE TABLE bestellungen (
    id INT PRIMARY KEY,
    produkt VARCHAR(60) NOT NULL,
    kategorie VARCHAR(30) NOT NULL,
    menge INT NOT NULL,
    preis DECIMAL(6, 2) NOT NULL,
    bestellt_am DATE NOT NULL,
    geliefert_am DATE
);

INSERT INTO bestellungen (id, produkt, kategorie, menge, preis, bestellt_am, geliefert_am)
VALUES
    (1, 'Flasche', 'Wandern', 2, 12.00, '2026-11-01', '2026-11-08'),
    (2, 'Zeltmatte', 'Camping', 1, 30.00, '2026-11-02', NULL),
    (3, 'Packsack', 'Zubehör', 3, 7.50, '2026-11-03', '2026-11-12'),
    (4, 'Kocher', 'Camping', 1, 35.00, '2026-11-04', '2026-11-18'),
    (5, 'Karte Bern', 'Wandern', 2, 12.50, '2026-11-05', NULL),
    (6, 'Zeltmatte', 'Camping', 2, 30.00, '2026-11-06', '2026-11-20'),
    (7, 'Karabiner', 'Zubehör', 4, 5.00, '2026-11-07', NULL),
    (8, 'Kissen', 'Camping', 1, 35.00, '2026-11-08', '2026-11-15'),
    (9, 'Trinkflasche', 'Wandern', 2, 13.75, '2026-11-09', '2026-11-16'),
    (10, 'Packsack', 'Zubehör', 1, 7.50, '2026-11-10', NULL),
    (11, 'Schlafsack', 'Camping', 1, 40.00, '2026-12-01', NULL),
    (12, 'Regenhülle', 'Wandern', 3, 11.25, '2026-12-02', '2026-12-09');
