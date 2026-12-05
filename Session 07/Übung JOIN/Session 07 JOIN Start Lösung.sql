USE join_reparatur;

-- =====================================================
-- ÜBUNG 1: Geräte zuordnen
-- =====================================================
-- Starten Sie mit auftraege. Verbinden Sie geraete
-- über die Gerätenummer mit INNER JOIN.
-- Geben Sie die Auftragsnummer und den Gerätenamen aus,
-- sortiert nach Auftragsnummer.
--
-- Soll: 201 Mixer, 202 Radio, 203 Mixer,
--       204 Lampe, 205 Radio.

SELECT a.id AS auftragsnummer,
       g.name AS geraet
FROM auftraege a
INNER JOIN geraete g
    ON a.geraet_id = g.id
ORDER BY a.id;

-- Diskussionsfragen:
-- Weshalb erscheint der Toaster in Übung 1 nicht?
-- Was passiert, wenn wir INNER JOIN durch LEFT JOIN ersetzen?


-- =====================================================
-- ÜBUNG 2: Werkstatt ergänzen
-- =====================================================
-- Erweitern Sie Ihre Abfrage um einen zweiten INNER JOIN
-- mit werkstaetten. Zeigen Sie zusätzlich den
-- Werkstattnamen und behalten Sie die bisherige
-- Reihenfolge bei.
--
-- Soll: 201 und 202 gehören zu Nord;
--       203, 204 und 205 gehören zu Süd.

SELECT a.id AS auftragsnummer,
       g.name AS geraet,
       w.name AS werkstatt
FROM auftraege a
INNER JOIN geraete g
    ON a.geraet_id = g.id
INNER JOIN werkstaetten w
    ON a.werkstatt_id = w.id
ORDER BY a.id;

-- Diskussionsfragen:
-- Können beliebig viele Tabellen verbunden werden?
-- Weshalb benötigen wir für jeden JOIN eine ON-Bedingung?
-- Weshalb verwenden wir Tabellen-Aliase (a, g, w)?
-- Was passiert, wenn wir nur SELECT name schreiben?


-- =====================================================
-- ÜBUNG 3: Offene Aufträge sortieren
-- =====================================================
-- Verwenden Sie die Abfrage aus Übung 2.
-- Filtern Sie nach dem Status 'offen'.
-- Sortieren Sie nach Werkstattname und je Werkstatt
-- nach absteigender Auftragsnummer.
--
-- Soll: Nord: 201. Süd: zuerst 205, dann 204.

SELECT a.id AS auftragsnummer,
       g.name AS geraet,
       w.name AS werkstatt,
       a.status
FROM auftraege a
INNER JOIN geraete g
    ON a.geraet_id = g.id
INNER JOIN werkstaetten w
    ON a.werkstatt_id = w.id
WHERE a.status = 'offen'
ORDER BY w.name DESC;

-- Diskussionsfragen:
-- Was ist der Unterschied zwischen ON und WHERE?
-- Muss der Status im SELECT enthalten sein,
-- damit wir danach filtern können?
-- Was passiert, wenn wir die beiden Spalten
-- in ORDER BY vertauschen?


-- =====================================================
-- ÜBUNG 4: Werkstätten ohne Auftrag finden
-- =====================================================
-- Wechseln Sie die Ausgangstabelle zu werkstaetten.
-- Verbinden Sie die Aufträge mit LEFT JOIN.
-- Zeigen Sie nur den Namen der Werkstätten, deren
-- zugeordnete Auftragsnummer NULL ist.
--
-- Soll: Nur West hat keinen Auftrag.

SELECT w.name AS werkstatt, a.id
FROM werkstaetten w
LEFT JOIN auftraege a
    ON w.id = a.werkstatt_id
WHERE a.id IS NULL
;

-- Diskussionsfragen:
-- Was ist der grundlegende Unterschied zwischen
-- INNER JOIN und LEFT JOIN?
-- Weshalb spielt bei einem LEFT JOIN die Reihenfolge
-- der Tabellen eine Rolle?
-- Woher kommt der NULL-Wert?
-- Was passiert, wenn wir INNER JOIN verwenden?
-- Weshalb schreiben wir IS NULL und nicht = NULL?
-- Wie könnten wir stattdessen alle Geräte finden,
-- für die noch kein Auftrag existiert?


-- =====================================================
-- ÜBUNG 5a: Offene Aufträge pro Werkstatt zählen
-- =====================================================
-- Verwenden Sie wieder den LEFT JOIN aus Übung 4.
-- Entfernen Sie den NULL-Filter und ergänzen Sie den
-- Statusfilter aus Übung 3 in ON, damit alle
-- Werkstätten erhalten bleiben.
-- Gruppieren Sie nach Werkstatt-ID und Name,
-- zählen Sie die Auftragsnummern und sortieren Sie
-- nach Werkstatt-ID.
--
-- Soll: Nord 1, Süd 2, West 0.

SELECT w.name AS werkstatt,
       COUNT(a.id) AS offene_auftraege
FROM werkstaetten w
LEFT JOIN auftraege a
    ON w.id = a.werkstatt_id
    AND a.status = 'offen'
GROUP BY w.id, w.name
ORDER BY w.id;

-- Diskussionsfragen:
-- Weshalb muss der Statusfilter in ON und nicht
-- in WHERE stehen?
-- Weshalb verwenden wir COUNT(a.id) und nicht COUNT(*)?
-- Weshalb gruppieren wir nach Werkstatt-ID und Name
-- und nicht nur nach Name?
-- Was passiert, wenn zwei Werkstätten denselben Namen haben?
-- Was passiert, wenn wir GROUP BY weglassen?


-- Experiment 1: INNER JOIN statt LEFT JOIN
-- Was passiert mit der Werkstatt West?

SELECT w.name AS werkstatt,
       COUNT(a.id) AS offene_auftraege
FROM werkstaetten w
INNER JOIN auftraege a
    ON w.id = a.werkstatt_id
    AND a.status = 'offen'
GROUP BY w.id, w.name
ORDER BY w.id;


-- Experiment 2: Statusfilter in WHERE statt ON
-- Weshalb verschwindet West trotz LEFT JOIN?

SELECT w.name AS werkstatt,
       COUNT(a.id) AS offene_auftraege
FROM werkstaetten w
LEFT JOIN auftraege a
    ON w.id = a.werkstatt_id
WHERE a.status = 'offen'
GROUP BY w.id, w.name
ORDER BY w.id;


-- Experiment 3: COUNT(*) statt COUNT(a.id)
-- Weshalb hat West plötzlich einen offenen Auftrag?

SELECT w.name AS werkstatt,
       COUNT(*) AS offene_auftraege
FROM werkstaetten w
LEFT JOIN auftraege a
    ON w.id = a.werkstatt_id
    AND a.status = 'offen'
GROUP BY w.id, w.name
ORDER BY w.id;


-- =====================================================
-- ÜBUNG 5b: Werkstätten mit mindestens zwei
--           offenen Aufträgen
-- =====================================================
-- Ergänzen Sie die Abfrage aus Übung 5a mit HAVING,
-- um nur Werkstätten mit mindestens zwei offenen
-- Aufträgen anzuzeigen.
--
-- Soll: Nur Süd mit 2.

SELECT w.name AS werkstatt,
       COUNT(a.id) AS offene_auftraege
FROM werkstaetten w
LEFT JOIN auftraege a
    ON w.id = a.werkstatt_id
    AND a.status = 'offen'
GROUP BY w.id, w.name
HAVING COUNT(a.id) >= 2
ORDER BY w.id;

-- Diskussionsfragen:
-- Was ist der Unterschied zwischen WHERE und HAVING?
-- Weshalb können wir COUNT(a.id) >= 2 nicht einfach
-- in WHERE schreiben?
-- Können WHERE und HAVING in derselben Abfrage
-- verwendet werden?
-- Wie müssten wir die Abfrage verändern, um nur
-- Werkstätten ohne offene Aufträge anzuzeigen?
-- In welcher logischen Reihenfolge verarbeitet SQL
-- FROM, JOIN, WHERE, GROUP BY, HAVING, SELECT und ORDER BY?
