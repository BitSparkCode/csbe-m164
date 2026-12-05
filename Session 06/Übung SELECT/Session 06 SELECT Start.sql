CREATE DATABASE IF NOT EXISTS select_spielothek;
USE select_spielothek;

DROP TABLE IF EXISTS ausleihen;
CREATE TABLE ausleihen (
    id INT PRIMARY KEY,
    titel VARCHAR(60) NOT NULL,
    kategorie VARCHAR(30) NOT NULL,
    ausgeliehen_am DATE NOT NULL,
    zurueck_am DATE,
    gebuehr DECIMAL(6, 2) NOT NULL
);

INSERT INTO ausleihen VALUES
    (1, 'Wolkenpfad', 'Strategie', '2026-12-01', '2026-12-06', 4.00),
    (2, 'Wortblitz', 'Karten', '2026-12-02', NULL, 2.50),
    (3, 'Zaubergarten', 'Familie', '2026-12-03', '2026-12-07', 3.50),
    (4, 'Inselbau', 'Strategie', '2026-12-04', NULL, 5.00),
    (5, 'Wortblitz', 'Karten', '2026-12-05', '2026-12-09', 2.50),
    (6, 'Farbensuche', 'Familie', '2026-12-06', '2026-12-08', 3.00),
    (7, 'Stadt am Fluss', 'Strategie', '2026-12-07', '2026-12-14', 5.00),
    (8, 'Pfotenpost', 'Familie', '2026-12-08', NULL, 3.50),
    (9, 'Zeichenjagd', 'Karten', '2026-12-09', '2026-12-15', 2.50),
    (10, 'Wolkenpfad', 'Strategie', '2026-12-10', NULL, 4.00),
    (11, 'Nachtzug', 'Strategie', '2026-12-11', '2026-12-15', 4.50),
    (12, 'Bildermix', 'Karten', '2026-12-12', NULL, 2.00);
