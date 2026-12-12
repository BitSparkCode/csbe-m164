# JOIN: Tabellen verbinden

![JOIN-Arten: sieben Varianten mit SQL-Muster; gelb markiert das Ergebnis](bilder/Session%2007%20JOIN-Arten.svg)

In [Session 06](../Session%2006/Session%2006%20Theorie.md) stand alles in einer Tabelle. Im gleichen Onlineshop sollen Namen, Orte und Produktpreise jetzt nur noch einmal erfasst werden. Bestellungen speichern deshalb Schlüssel statt Kundennamen oder Produktbezeichnungen.

Führen Sie das [Shop-Startskript](Session%2007%20Shop%20JOIN%20Start.sql) vollständig in Workbench aus. Es erstellt im separaten Schema `join_shop` fünf Kunden, fünf Produkte und sechs Bestellungen. Wenn Sie es erneut ausführen, setzt es nur diese Übungstabellen zurück. Die Abfragen laufen danach im selben SQL-Tab.

### Lernziele

Sie können:

- **Anwenden:** Veranstaltungen verbinden und fehlende Anmeldungen finden.
- **Anwenden:** Genau das betroffene Paar korrigieren und danach nachprüfen.
- **Analysieren:** Die Wirkung eines Filters in ON und WHERE analysieren.
- **Analysieren:** Abweichungen anhand von Sollzahlen und Hash nachweisen.

## Tabellen und Schlüssel

`kunden.id` und `produkte.id` sind Primärschlüssel. In `bestellungen` verweist `kunde_id` auf den Kunden und `produkt_id` auf das Produkt. Jede Bestellung verweist auf genau einen Kunden und ein Produkt. Kunden und Produkte können in mehreren Bestellungen vorkommen oder noch in keiner.

![Logisches ER-Diagramm des Onlineshops: Kunden, Produkte und Bestellungen mit Attributen, Schlüsseln und Kardinalitäten.](bilder/Session%2007%20Shop%20ERD.svg)

`kunden.empfohlen_von` verweist auf `kunden.id`: Ein Kunde kann von höchstens einem Kunden empfohlen werden und selbst mehrere Kunden empfehlen.

### CROSS JOIN

Ohne Zuordnung bildet `CROSS JOIN` jede Kombination: fünf Kunden mal fünf Produkte sind 25 Paare. Das sind Möglichkeiten, keine Bestellungen.

```sql
SELECT COUNT(*) AS paare FROM kunden CROSS JOIN produkte;
```

| paare |
|---|
| 25 |

## INNER JOIN

`ON` beschreibt, welche Zeilen zusammenpassen. Ein `INNER JOIN` liefert nur passende Paare. `AS b` und `AS k` sind Tabellenaliase. `b.id` ist die Bestellnummer, `k.id` die Kundennummer.

```sql
SELECT b.id AS bestellung, k.name AS kunde
FROM bestellungen AS b
INNER JOIN kunden AS k ON b.kunde_id = k.id
ORDER BY b.id;
```

| bestellung | kunde |
|---|---|
| 101 | Ada |
| 102 | Ada |
| 103 | Ben |
| 104 | Cem |
| 105 | Cem |
| 106 | Dina |

### Drei Tabellen

Die Bestellung verbindet Kundschaft und Produkt. Ergänzen Sie für das Produkt einen zweiten JOIN mit eigener `ON`-Bedingung. `p.name` ist der Produktname, nicht der Kundenname.

```sql
SELECT b.id, k.name AS kunde, p.name AS produkt, b.menge
FROM bestellungen AS b
INNER JOIN kunden AS k ON b.kunde_id = k.id
INNER JOIN produkte AS p ON b.produkt_id = p.id
ORDER BY b.id;
```

| id | kunde | produkt | menge |
|---|---|---|---|
| 101 | Ada | Flasche | 2 |
| 102 | Ada | Zeltmatte | 1 |
| 103 | Ben | Packsack | 3 |
| 104 | Cem | Kocher | 1 |
| 105 | Cem | Zeltmatte | 2 |
| 106 | Dina | Flasche | 1 |

## LEFT JOIN

Wenn alle Kunden in der Liste erscheinen sollen, kommen `kunden` links in `FROM`. `LEFT JOIN` behält auch Eva. Sie hat keine Bestellung, daher steht rechts `NULL`.

```sql
SELECT k.name AS kunde, b.id AS bestellung
FROM kunden AS k
LEFT JOIN bestellungen AS b ON b.kunde_id = k.id
ORDER BY k.id, b.id;
```

| kunde | bestellung |
|---|---|
| Ada | 101 |
| Ada | 102 |
| Ben | 103 |
| Cem | 104 |
| Cem | 105 |
| Dina | 106 |
| Eva | NULL |

### Fehlende Treffer

`b.id` ist der Primärschlüssel der Bestellung und ist bei einem Treffer nie `NULL`. `WHERE b.id IS NULL` zeigt darum nur Kunden ohne Bestellung.

```sql
SELECT k.name AS kunde FROM kunden AS k
LEFT JOIN bestellungen AS b ON b.kunde_id = k.id
WHERE b.id IS NULL;
```

| kunde |
|---|
| Eva |

### RIGHT JOIN

`RIGHT JOIN` behält die rechte Tabelle. Vertauschen Sie die Tabellen und verwenden Sie `LEFT JOIN`, wenn die Abfrage so leichter zu lesen ist. Hier bleibt die noch nie bestellte Karte sichtbar.

```sql
SELECT p.name AS produkt, b.id AS bestellung
FROM bestellungen AS b
RIGHT JOIN produkte AS p ON b.produkt_id = p.id
WHERE p.id IN (14, 15) ORDER BY p.id;
```

| produkt | bestellung |
|---|---|
| Kocher | 104 |
| Karte Bern | NULL |

## Filter und Sortierung

Wie in Session 06 filtert `WHERE` die Zeilen und `ORDER BY` sortiert sie. Hier erscheinen nur Bestellungen aus Bern, zuerst die mit der höchsten Menge.

```sql
SELECT b.id, k.name AS kunde, b.menge
FROM bestellungen AS b
JOIN kunden AS k ON b.kunde_id = k.id
WHERE k.ort = 'Bern'
ORDER BY b.menge DESC, b.id;
```

| id | kunde | menge |
|---|---|---|
| 101 | Ada | 2 |
| 105 | Cem | 2 |
| 102 | Ada | 1 |
| 104 | Cem | 1 |

### ON und WHERE

Sollen **alle Kunden** sichtbar bleiben, aber nur Bestellungen mit mindestens zwei Stück zugeordnet werden? Dann gehört `b.menge >= 2` in `ON`.

```sql
SELECT k.name AS kunde, b.id AS bestellung
FROM kunden AS k LEFT JOIN bestellungen AS b
  ON b.kunde_id = k.id AND b.menge >= 2
ORDER BY k.id;
```

| kunde | bestellung |
|---|---|
| Ada | 101 |
| Ben | 103 |
| Cem | 105 |
| Dina | NULL |
| Eva | NULL |

Steht die Mengenbedingung dagegen in `WHERE`, fallen Dina und Eva weg: Ihre Ergebniszeilen erfüllen die Bedingung nicht.

```sql
SELECT k.name AS kunde, b.id AS bestellung
FROM kunden AS k LEFT JOIN bestellungen AS b ON b.kunde_id = k.id
WHERE b.menge >= 2 ORDER BY k.id;
```

| kunde | bestellung |
|---|---|
| Ada | 101 |
| Ben | 103 |
| Cem | 105 |

## Gruppieren

Nach dem JOIN können Sie wie in Session 06 gruppieren. Zählen Sie mit `COUNT(b.id)` nur vorhandene Bestellungen. `COUNT(*)` würde auch Evas Zeile ohne Bestellung mitzählen.

```sql
SELECT k.name AS kunde, COUNT(b.id) AS anzahl
FROM kunden AS k LEFT JOIN bestellungen AS b ON b.kunde_id = k.id
GROUP BY k.id, k.name
ORDER BY k.id;
```

| kunde | anzahl |
|---|---|
| Ada | 2 |
| Ben | 1 |
| Cem | 2 |
| Dina | 1 |
| Eva | 0 |

Mit `HAVING` bleiben nur Gruppen mit mindestens zwei Bestellungen übrig.

```sql
SELECT k.name AS kunde, COUNT(b.id) AS anzahl
FROM kunden AS k LEFT JOIN bestellungen AS b ON b.kunde_id = k.id
GROUP BY k.id, k.name
HAVING COUNT(b.id) >= 2
ORDER BY k.id;
```

| kunde | anzahl |
|---|---|
| Ada | 2 |
| Cem | 2 |

## Weitere Abfragen

### JOIN-Arten und Unterabfragen

Falls Sie nur wissen möchten, ob ein Treffer fehlt, brauchen Sie keine Ausgabespalten aus der zweiten Tabelle. `NOT EXISTS` fragt pro Kunde, ob die innere Abfrage **keine** passende Zeile findet. Wie zuvor beim `LEFT JOIN` bleibt nur Eva übrig.

```sql
SELECT k.name AS kunde FROM kunden AS k
WHERE NOT EXISTS (
    SELECT 1 FROM bestellungen AS b WHERE b.kunde_id = k.id
);
```

| kunde |
|---|
| Eva |

### Selbstbezug

Für Empfehlungen steht `kunden` zweimal in der Abfrage. Alias `k` bezeichnet die empfohlene Person, Alias `e` die Person, die sie empfohlen hat.

```sql
SELECT k.name AS kunde, e.name AS empfohlen_von
FROM kunden AS k JOIN kunden AS e ON k.empfohlen_von = e.id
ORDER BY k.id;
```

| kunde | empfohlen_von |
|---|---|
| Ben | Ada |
| Cem | Ada |

### UNION

`UNION` stapelt zwei gleich aufgebaute Ergebnislisten und entfernt doppelte Zeilen. `UNION ALL` behält sie. Anders als ein JOIN fügt `UNION` keine Spalten nebeneinander.

```sql
SELECT name AS kunde FROM kunden WHERE ort = 'Bern'
UNION
SELECT name FROM kunden WHERE empfohlen_von = 1
ORDER BY kunde;
```

| kunde |
|---|
| Ada |
| Ben |
| Cem |

### FULL OUTER JOIN in MySQL

MySQL kennt kein `FULL OUTER JOIN`. `WITH auswahl AS (...)` gibt der Liste der Kunden aus Bern und Thun einen Namen, damit beide Abfragen sie nutzen können. Der `LEFT JOIN` zeigt auch Eva ohne Bestellung. Der `RIGHT JOIN` ergänzt mit `WHERE k.id IS NULL` nur Bestellungen, die nicht zur Kundenauswahl passen. `UNION ALL` hängt diese Zeilen an, ohne Duplikate zu entfernen.

```sql
WITH auswahl AS (
    SELECT id, name FROM kunden WHERE ort IN ('Bern', 'Thun')
)
SELECT k.name AS kunde, b.id AS bestellung
FROM auswahl AS k LEFT JOIN bestellungen AS b ON k.id = b.kunde_id
UNION ALL
SELECT k.name, b.id
FROM auswahl AS k RIGHT JOIN bestellungen AS b ON k.id = b.kunde_id
WHERE k.id IS NULL
ORDER BY bestellung;
```

| kunde | bestellung |
|---|---|
| Eva | NULL |
| Ada | 101 |
| Ada | 102 |
| Ben | 103 |
| Cem | 104 |
| Cem | 105 |
| NULL | 106 |

Für «beide ohne Treffer» kommt im ersten Teil `WHERE b.id IS NULL` hinzu. Dann bleiben nur Eva und Bestellung 106 übrig.

## Gezielte Korrektur

Prüfen Sie zuerst mit `SELECT`, welche Zeile der Filter trifft. Verwenden Sie dieselbe Bedingung in `UPDATE` oder `DELETE`. Führen Sie den folgenden Block vollständig aus: Er ändert eine Menge, löscht eine andere Bestellung und macht danach beides mit `ROLLBACK` rückgängig.

```sql
START TRANSACTION;
SELECT 'Menge vorher' AS kontrolle, menge AS wert FROM bestellungen WHERE id = 105;
UPDATE bestellungen SET menge = 3 WHERE id = 105;
SELECT 'Menge nachher' AS kontrolle, menge AS wert FROM bestellungen WHERE id = 105;
DELETE FROM bestellungen WHERE id = 106;
SELECT 'Treffer nach Löschen' AS kontrolle, COUNT(*) AS wert FROM bestellungen WHERE id = 106;
ROLLBACK;
```

| kontrolle | wert |
|---|---|
| Menge vorher | 2 |
| Menge nachher | 3 |
| Treffer nach Löschen | 0 |

## Bestandsvergleich

Eine unveränderte Zeilenzahl beweist nicht, dass die Inhalte gleich sind. Für diese kleine Tabelle baut `GROUP_CONCAT` einen nach ID sortierten Text aus allen Werten. `SHA2` macht daraus einen Hash. Vergleichen Sie den Hash vor und nach einer Änderung mit derselben Spaltenfolge und Sortierung.

```sql
START TRANSACTION;
SELECT SHA2(GROUP_CONCAT(CONCAT_WS(':', id, kunde_id, produkt_id, menge)
                        ORDER BY id), 256) INTO @vorher FROM bestellungen;
UPDATE bestellungen SET menge = 3 WHERE id = 105;
SELECT COUNT(*) AS anzahl,
       SHA2(GROUP_CONCAT(CONCAT_WS(':', id, kunde_id, produkt_id, menge)
                         ORDER BY id), 256) = @vorher AS gleicher_hash
FROM bestellungen;
ROLLBACK;
```

| anzahl | gleicher_hash |
|---|---|
| 6 | 0 |

Die Anzahl bleibt sechs. `0` bedeutet hier, dass die Inhalte nicht mehr denselben Hash ergeben.
