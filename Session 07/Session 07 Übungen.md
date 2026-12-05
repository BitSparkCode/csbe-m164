# Session 07: Übungen

## Materialstationen verbinden

Drei Materialstationen können Ausleihen erfassen. Station Nord hat noch keine Ausleihe.

[Zur Session](README.md)

Öffnen Sie [Startskript](Session%2007%20%C3%9Cbungen%20Start.sql) in MySQL Workbench. Führen Sie es vollständig aus. Es wählt das Übungsschema `eventstar_uebung_07` aus. Führen Sie danach die Schritte der Reihe nach im selben SQL-Tab aus. Zum Neustart führen Sie das Startskript erneut aus: Es setzt die Übungstabellen zurück.

### 1. Stationen zuordnen

Verbinden Sie beide Tabellen über die Stationsnummer. Zeigen Sie zu jeder Ausleihe Nummer und Stationsname, aufsteigend nach Ausleihenummer.

**Soll:** 71 West, 72 West, 73 Sued.

<details>
<summary>Lösung</summary>

```sql
SELECT a.ausleihe_nr, s.name
FROM ausleihen AS a JOIN materialstationen AS s ON s.station_nr = a.station_nr
ORDER BY a.ausleihe_nr;
```

</details>

### 2. Station ohne Ausleihe finden

Beginnen Sie bei den Stationen. Zeigen Sie mit einem `LEFT JOIN` nur Stationen, zu denen keine Ausleihenummer gefunden wurde.

**Soll:** Nur Nord.

<details>
<summary>Lösung</summary>

```sql
SELECT s.name
FROM materialstationen AS s LEFT JOIN ausleihen AS a ON a.station_nr = s.station_nr
WHERE a.ausleihe_nr IS NULL;
```

</details>

### 3. Grösste Menge finden

Zeigen Sie Nummer und Stationsname der Ausleihe mit der grössten Stückzahl. Bestimmen Sie die Höchstmenge mit einer Unterabfrage.

**Soll:** 72 West, mit 4 Stück.

<details>
<summary>Lösung</summary>

```sql
SELECT a.ausleihe_nr, s.name, a.stueck
FROM ausleihen AS a JOIN materialstationen AS s ON s.station_nr = a.station_nr
WHERE a.stueck = (SELECT MAX(stueck) FROM ausleihen);
```

</details>

## JOIN im Unterricht

Eine Reparaturwerkstatt verteilt Aufträge auf mehrere Standorte. Die Tabellen `geraete` und `werkstaetten` speichern die Namen. In `auftraege` stehen nur die zugehörigen Schlüssel und der Status.

Führen Sie [das Startskript](%C3%9Cbung%20JOIN/Session%2007%20JOIN%20Start.sql) vollständig in Workbench aus. Es lädt das Übungsschema `join_reparatur`. Bearbeiten Sie die fünf Übungen im gleichen SQL-Tab. Nutzen Sie Ihre Abfrage aus dem vorherigen Schritt, wo es angegeben ist.

### 1. Geräte zuordnen

Starten Sie mit `auftraege`. Verbinden Sie `geraete` über die Gerätenummer mit `INNER JOIN`. Geben Sie die Auftragsnummer und den Gerätenamen aus, sortiert nach Auftragsnummer.

**Soll:** 201 Mixer, 202 Radio, 203 Mixer, 204 Lampe, 205 Radio.

<details>
<summary>Lösung</summary>

```sql
SELECT a.id, g.name AS geraet
FROM auftraege AS a
INNER JOIN geraete AS g ON a.geraet_id = g.id
ORDER BY a.id;
```

</details>

### 2. Werkstatt ergänzen

Erweitern Sie Ihre Abfrage um einen zweiten `INNER JOIN` mit `werkstaetten`. Zeigen Sie zusätzlich den Werkstattnamen und behalten Sie die bisherige Reihenfolge bei.

**Soll:** 201 und 202 gehören zu Nord; 203, 204 und 205 gehören zu Süd.

<details>
<summary>Lösung</summary>

```sql
SELECT a.id, g.name AS geraet, w.name AS werkstatt
FROM auftraege AS a
INNER JOIN geraete AS g ON a.geraet_id = g.id
INNER JOIN werkstaetten AS w ON a.werkstatt_id = w.id
ORDER BY a.id;
```

</details>

### 3. Offene Aufträge sortieren

Verwenden Sie die Abfrage aus Übung 2. Filtern Sie nach dem Status `offen`. Sortieren Sie nach Werkstattname und je Werkstatt nach absteigender Auftragsnummer.

**Soll:** Nord: 201. Süd: zuerst 205, dann 204.

<details>
<summary>Lösung</summary>

```sql
SELECT a.id, g.name AS geraet, w.name AS werkstatt
FROM auftraege AS a
INNER JOIN geraete AS g ON a.geraet_id = g.id
INNER JOIN werkstaetten AS w ON a.werkstatt_id = w.id
WHERE a.status = 'offen'
ORDER BY w.name, a.id DESC;
```

</details>

### 4. Werkstätten ohne Auftrag finden

Wechseln Sie die Ausgangstabelle zu `werkstaetten`. Verbinden Sie die Aufträge mit `LEFT JOIN`. Zeigen Sie nur den Namen der Werkstätten, deren zugeordnete Auftragsnummer `NULL` ist.

**Soll:** Nur West hat keinen Auftrag.

<details>
<summary>Lösung</summary>

```sql
SELECT w.name AS werkstatt
FROM werkstaetten AS w
LEFT JOIN auftraege AS a ON a.werkstatt_id = w.id
WHERE a.id IS NULL;
```

</details>

### 5. Offene Aufträge pro Werkstatt zählen

Verwenden Sie wieder den `LEFT JOIN` aus Übung 4. Entfernen Sie den NULL-Filter und ergänzen Sie den Statusfilter aus Übung 3 in `ON`, damit alle Werkstätten erhalten bleiben. Gruppieren Sie nach Werkstatt-ID und Name, zählen Sie die Auftragsnummern und sortieren Sie nach Werkstatt-ID. Ergänzen Sie danach `HAVING`, um nur Werkstätten mit mindestens zwei offenen Aufträgen anzuzeigen.

**Soll:** Ohne Gruppenfilter: Nord 1, Süd 2, West 0. Mit Gruppenfilter: nur Süd mit 2.

<details>
<summary>Lösung</summary>

```sql
SELECT w.name AS werkstatt, COUNT(a.id) AS anzahl
FROM werkstaetten AS w
LEFT JOIN auftraege AS a ON a.werkstatt_id = w.id AND a.status = 'offen'
GROUP BY w.id, w.name
ORDER BY w.id;

SELECT w.name AS werkstatt, COUNT(a.id) AS anzahl
FROM werkstaetten AS w
LEFT JOIN auftraege AS a ON a.werkstatt_id = w.id AND a.status = 'offen'
GROUP BY w.id, w.name
HAVING COUNT(a.id) >= 2
ORDER BY w.id;
```

</details>
