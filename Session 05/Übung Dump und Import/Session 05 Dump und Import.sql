CREATE DATABASE parkhaus;
USE parkhaus;

CREATE TABLE personen (
    person_id INT PRIMARY KEY,
    nachname VARCHAR(50) NOT NULL
);

CREATE TABLE reservationen (
    reservation_id INT PRIMARY KEY,
    person_id INT NOT NULL,
    platz VARCHAR(5) NOT NULL,
    FOREIGN KEY (person_id) REFERENCES personen (person_id)
);

INSERT INTO personen (person_id, nachname)
VALUES (1, 'Maier'), (2, 'Huber');

INSERT INTO reservationen (reservation_id, person_id, platz)
VALUES (1, 1, 'A01'), (2, 2, 'A02'), (3, 1, 'A03');
