-- 1.1a Logisches Modell: Jede Zuordnung gehört zu genau einem Team
-- und genau einem Training; beide können je null bis viele Zuordnungen haben.
-- teams 1 --- 0..n team_training 0..n --- 1 trainings
-- team_training (team_id PK/FK → teams.team_id,
--                training_id PK/FK → trainings.training_id)
-- 1.1b teilnahmen.training_id → trainings.training_id
--      teilnahmen.mitglied_id → mitglieder.mitglied_id

-- 1.2 Physisches Modell (alle Tabellen: InnoDB, utf8mb4)
-- teams: team_id INT PK AUTO_INCREMENT; teamname VARCHAR(60) NOT NULL UNIQUE;
-- gruendungsjahr SMALLINT NOT NULL (1900–2100).
-- trainings: training_id INT PK AUTO_INCREMENT; trainingscode VARCHAR(5)
-- NOT NULL UNIQUE (genau 5 Zeichen); bezeichnung VARCHAR(80) NOT NULL;
-- dauer_min SMALLINT NOT NULL (15–180); treffpunkt VARCHAR(80) NOT NULL
-- DEFAULT 'Noch offen'.
-- mitglieder: mitglied_id INT PK AUTO_INCREMENT; mitgliedscode VARCHAR(5)
-- NOT NULL UNIQUE (genau 5 Zeichen); vorname und nachname VARCHAR(50) NOT NULL;
-- telefon VARCHAR(24) NULL; beitritt DATE NOT NULL DEFAULT (CURRENT_DATE).
-- team_training: team_id und training_id INT NOT NULL, zusammen PK, beide
-- zugleich FK auf die gleichnamigen Primärschlüssel, jeweils ON DELETE CASCADE.
-- teilnahmen: teilnahme_id INT PK AUTO_INCREMENT; training_id INT NOT NULL FK
-- ON DELETE CASCADE; mitglied_id INT NOT NULL FK ON DELETE RESTRICT;
-- ankunft DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP; abgang DATETIME NULL
-- (wenn gesetzt, nicht vor ankunft); beitrag DECIMAL(6,2) NOT NULL DEFAULT 0.00
-- (nicht negativ).

-- 1.2a
CREATE DATABASE ruderverein_09 CHARACTER SET utf8mb4;
USE ruderverein_09;

-- 1.2b
CREATE TABLE teams (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    teamname VARCHAR(60) NOT NULL UNIQUE,
    gruendungsjahr SMALLINT NOT NULL CHECK (gruendungsjahr BETWEEN 1900 AND 2100)
) ENGINE = InnoDB;

-- 1.2c
CREATE TABLE trainings (
    training_id INT AUTO_INCREMENT PRIMARY KEY,
    trainingscode VARCHAR(5) NOT NULL UNIQUE CHECK (CHAR_LENGTH(trainingscode) = 5),
    bezeichnung VARCHAR(80) NOT NULL,
    dauer_min SMALLINT NOT NULL CHECK (dauer_min BETWEEN 15 AND 180),
    treffpunkt VARCHAR(80) NOT NULL DEFAULT 'Noch offen'
) ENGINE = InnoDB;

-- 1.2d
CREATE TABLE mitglieder (
    mitglied_id INT AUTO_INCREMENT PRIMARY KEY,
    mitgliedscode VARCHAR(5) NOT NULL UNIQUE CHECK (CHAR_LENGTH(mitgliedscode) = 5),
    vorname VARCHAR(50) NOT NULL,
    nachname VARCHAR(50) NOT NULL,
    telefon VARCHAR(24),
    beitritt DATE NOT NULL DEFAULT (CURRENT_DATE)
) ENGINE = InnoDB;

-- 1.2e
CREATE TABLE team_training (
    team_id INT NOT NULL,
    training_id INT NOT NULL,
    PRIMARY KEY (team_id, training_id),
    FOREIGN KEY (team_id) REFERENCES teams (team_id) ON DELETE CASCADE,
    FOREIGN KEY (training_id) REFERENCES trainings (training_id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- 1.3
CREATE TABLE teilnahmen (
    teilnahme_id INT AUTO_INCREMENT PRIMARY KEY,
    training_id INT NOT NULL,
    mitglied_id INT NOT NULL,
    ankunft DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    abgang DATETIME,
    beitrag DECIMAL(6,2) NOT NULL DEFAULT 0.00 CHECK (beitrag >= 0),
    CHECK (abgang IS NULL OR abgang >= ankunft),
    FOREIGN KEY (training_id) REFERENCES trainings (training_id) ON DELETE CASCADE,
    FOREIGN KEY (mitglied_id) REFERENCES mitglieder (mitglied_id) ON DELETE RESTRICT
) ENGINE = InnoDB;

-- 2.1a
INSERT INTO teams (teamname, gruendungsjahr) VALUES
    ('Morgenruderer', 2008), ('Aarecrew', 2015), ('Junioren', 2022);

-- 2.1b
INSERT INTO trainings (trainingscode, bezeichnung, dauer_min, treffpunkt) VALUES
    ('TR-21', 'Wendemanöver', 70, 'Steg Ost'),
    ('TR-22', 'Kondition am Ergometer', 75, 'Trainingsraum'),
    ('TR-23', 'Probetraining', 30, 'Steg West');

-- 2.1c
INSERT INTO team_training (team_id, training_id)
SELECT teams.team_id, trainings.training_id
FROM teams
JOIN trainings ON
    (teamname = 'Morgenruderer' AND trainingscode IN ('TR-21', 'TR-23'))
    OR (teamname = 'Aarecrew' AND trainingscode IN ('TR-21', 'TR-22'));

-- 2.1d
INSERT INTO mitglieder (mitgliedscode, vorname, nachname, telefon, beitritt) VALUES
    ('RV-31', 'Elin', 'Frei', '079 555 01 31', '2017-08-19'),
    ('RV-32', 'Levin', 'Marti', NULL, '2019-04-03'),
    ('RV-33', 'Nora', 'Aebi', '', '2022-09-14'),
    ('RV-34', 'Samir', 'Roth', '079 555 01 34', '2024-06-20');

-- 2.2a Vor dem Ausführen den Pfad anpassen.
-- 2.2b Ein leeres CSV-Feld ist eine leere Zeichenfolge. Solange die Spalte
-- damit befüllt wird, greift der Standardwert nicht. Stattdessen DEFAULT verwenden.
LOAD DATA LOCAL INFILE '/Pfad/zu/Session 09 Weitere Trainings.csv'
INTO TABLE trainings
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(trainingscode, bezeichnung, dauer_min, @treffpunkt)
SET treffpunkt = COALESCE(NULLIF(@treffpunkt, ''), DEFAULT(treffpunkt));

-- 2.3a Erwartet: TR-41, TR-42, TR-43.
SELECT t.trainingscode, t.bezeichnung
FROM trainings AS t
WHERE NOT EXISTS (
    SELECT 1 FROM team_training AS tt WHERE tt.training_id = t.training_id
)
ORDER BY t.trainingscode;

-- 2.3b
UPDATE trainings SET dauer_min = 80 WHERE trainingscode = 'TR-22';

-- 2.3c Erwartet: vorher eine Zuordnung, danach keine.
-- ON DELETE CASCADE entfernt Zuordnungen zu jedem gelöschten Training.
SELECT training_id INTO @probetraining_id FROM trainings WHERE trainingscode = 'TR-23';
SELECT team_id, training_id FROM team_training WHERE training_id = @probetraining_id;

SET @safe_updates = @@SESSION.sql_safe_updates;
SET SESSION sql_safe_updates = 0;
DELETE FROM trainings WHERE dauer_min < 45;

SELECT team_id, training_id FROM team_training WHERE training_id = @probetraining_id;

-- 3 Teilnahmen erfassen
INSERT INTO teilnahmen (training_id, mitglied_id, ankunft, abgang, beitrag)
SELECT t.training_id, m.mitglied_id, v.ankunft, v.abgang, v.beitrag
FROM (
    SELECT 'TR-21' AS trainingscode, 'RV-31' AS mitgliedscode,
           '2026-11-28 08:30:00' AS ankunft, '2026-11-28 09:40:00' AS abgang, 18.50 AS beitrag
    UNION ALL SELECT 'TR-22', 'RV-32', '2026-11-28 10:00:00', NULL, 12.00
    UNION ALL SELECT 'TR-41', 'RV-33', '2026-11-28 11:15:00', '2026-11-28 12:20:00', 16.00
) AS v
JOIN trainings AS t ON t.trainingscode = v.trainingscode
JOIN mitglieder AS m ON m.mitgliedscode = v.mitgliedscode;

-- 3.1a Erwartet: Aarecrew TR-21 und TR-22; Morgenruderer TR-21.
SELECT e.teamname, t.trainingscode, t.bezeichnung
FROM team_training AS tt
JOIN teams AS e ON e.team_id = tt.team_id
JOIN trainings AS t ON t.training_id = tt.training_id
ORDER BY e.teamname, t.trainingscode;

-- 3.1b Erwartet: Elin Frei, Levin Marti.
SELECT vorname, nachname, beitritt
FROM mitglieder
WHERE beitritt < '2020-01-01'
ORDER BY beitritt;

-- 3.1c Erwartet: TR-42.
SELECT trainingscode, bezeichnung
FROM trainings
WHERE treffpunkt = DEFAULT(treffpunkt);

-- 3.1d Erwartet: TR-22 mit RV-32.
SELECT t.trainingscode, m.mitgliedscode, p.ankunft
FROM teilnahmen AS p
JOIN trainings AS t ON t.training_id = p.training_id
JOIN mitglieder AS m ON m.mitglied_id = p.mitglied_id
WHERE p.abgang IS NULL;

-- 3.1e Erwartet: TR-42, TR-43.
SELECT t.trainingscode, t.bezeichnung
FROM trainings AS t
WHERE NOT EXISTS (
    SELECT 1 FROM teilnahmen AS p WHERE p.training_id = t.training_id
)
ORDER BY t.trainingscode;

-- 3.1f Erwartet: Aarecrew 2, Junioren 0, Morgenruderer 1.
SELECT e.teamname, COUNT(tt.training_id) AS anzahl_trainings
FROM teams AS e
LEFT JOIN team_training AS tt ON tt.team_id = e.team_id
GROUP BY e.team_id, e.teamname
ORDER BY e.teamname;

-- 3.1g Erwartet: 46.50 CHF.
SELECT SUM(beitrag) AS beitraege_chf FROM teilnahmen;

-- 3.1h Erwartet: RV-32, RV-33.
SELECT mitgliedscode, vorname, nachname
FROM mitglieder
WHERE telefon IS NULL OR telefon = ''
ORDER BY mitgliedscode;

-- 3.2a
UPDATE mitglieder SET telefon = '079 555 02 31' WHERE mitgliedscode = 'RV-31';

-- 3.2b Zwei Beiträge werden geändert; die Summe beträgt danach 42.00 CHF.
UPDATE teilnahmen SET beitrag = 15.00 WHERE beitrag > 15.00;

-- 3.2c Erwartet: RV-34 wird gelöscht; RV-31, RV-32 und RV-33 bleiben.
DELETE FROM mitglieder AS m
WHERE NOT EXISTS (
    SELECT 1 FROM teilnahmen AS p WHERE p.mitglied_id = m.mitglied_id
);

SET SESSION sql_safe_updates = @safe_updates;
