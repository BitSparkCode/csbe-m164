# SELECT: Filtern und gruppieren

Ein Onlineshop für Outdoor-Ausrüstung möchte offene Bestellungen finden und den Bestellwert je Kategorie auswerten. Dafür genügt eine Tabelle: `bestellungen`. Jede Zeile steht für eine Bestellung eines Produkts, auch wenn mehrere Stück bestellt wurden. `preis` ist der Stückpreis. Bei offenen Bestellungen ist `geliefert_am` noch `NULL`.

Führen Sie das [Shop-Startskript](Session%2006%20Shop%20Start.sql) vollständig in MySQL Workbench aus. Es legt zwölf Bestellungen im Übungsschema `select_shop` an. Bei erneutem Ausführen setzt es die Übungstabelle zurück. Führen Sie die Beispielabfragen danach in derselben Verbindung aus.

### Lernziele

Sie können:

- **Anwenden:** Spalten auswählen und Treffer eindeutig sortieren.
- **Anwenden:** Text, Zeitraum und fehlende Werte mit SQL filtern.
- **Analysieren:** Zeilen- und Gruppenfilter einer Abfrage unterscheiden.
- **Beurteilen:** Eine Zählung anhand der fehlenden Werte beurteilen.

## Auswahl und Sortierung

### Spalten

`FROM` wählt die Tabelle, `SELECT` die Ausgabespalten. Mit `*` sehen Sie alle Spalten. Für diesen ersten Blick zeigt `ORDER BY id LIMIT 4` nur die ersten vier Zeilen nach Nummer.

```sql
SELECT * FROM bestellungen ORDER BY id LIMIT 4;
```

| id | produkt | kategorie | menge | preis | bestellt_am | geliefert_am |
|---|---|---|---|---|---|---|
| 1 | Flasche | Wandern | 2 | 12.00 | 2026-11-01 | 2026-11-08 |
| 2 | Zeltmatte | Camping | 1 | 30.00 | 2026-11-02 | NULL |
| 3 | Packsack | Zubehör | 3 | 7.50 | 2026-11-03 | 2026-11-12 |
| 4 | Kocher | Camping | 1 | 35.00 | 2026-11-04 | 2026-11-18 |

Für die nächsten Beispiele genügt eine Zeile: `WHERE id = 1` wählt die Bestellung mit der Nummer 1. Filter und Sortierung folgen weiter unten.

```sql
SELECT produkt, preis FROM bestellungen WHERE id = 1;
```

| produkt | preis |
|---|---|
| Flasche | 12.00 |

### Aliase und Berechnungen

`AS` gibt einer Ausgabespalte einen Namen. Mit `menge * preis` berechnen Sie den Bestellwert. Die gespeicherten Werte bleiben unverändert.

```sql
SELECT produkt AS artikel, menge * preis AS bestellwert
FROM bestellungen WHERE id = 1;
```

| artikel | bestellwert |
|---|---|
| Flasche | 24.00 |

### DISTINCT

`DISTINCT` entfernt doppelte Ergebniszeilen. Bei mehreren Ausgabespalten zählt die Kombination aller ausgewählten Werte.

```sql
SELECT DISTINCT kategorie FROM bestellungen ORDER BY kategorie;
```

| kategorie |
|---|
| Camping |
| Wandern |
| Zubehör |

## Zeilenfilter

`WHERE` behält nur Zeilen, für die die Bedingung wahr ist. Vergleiche wie `=`, `<>`, `<` und `>=` prüfen einzelne Werte. `AND` verlangt beide Bedingungen, `OR` mindestens eine und `NOT` kehrt eine Bedingung um. Klammern machen klar, was zusammengehört.

```sql
SELECT id, produkt FROM bestellungen
WHERE preis >= 30 AND NOT (kategorie = 'Wandern' OR preis > 35)
ORDER BY id;
```

| id | produkt |
|---|---|
| 2 | Zeltmatte |
| 4 | Kocher |
| 6 | Zeltmatte |
| 8 | Kissen |

### Bereiche und Muster

`BETWEEN` schliesst beide Grenzen ein. `IN` prüft, ob ein Wert in einer Liste vorkommt. `LIKE` sucht ein Muster: `%` steht für beliebig viele Zeichen, `_` für genau ein Zeichen.

```sql
SELECT id, produkt FROM bestellungen
WHERE bestellt_am BETWEEN '2026-11-01' AND '2026-11-10'
  AND kategorie IN ('Camping', 'Wandern')
  AND produkt LIKE 'K%'
ORDER BY id;
```

| id | produkt |
|---|---|
| 4 | Kocher |
| 5 | Karte Bern |
| 8 | Kissen |

### Fehlende Werte

`NULL` bedeutet hier «noch nicht geliefert». Prüfen Sie das mit `IS NULL` oder `IS NOT NULL`, nicht mit `= NULL`.

```sql
SELECT id, produkt FROM bestellungen
WHERE geliefert_am IS NULL ORDER BY id;
```

| id | produkt |
|---|---|
| 2 | Zeltmatte |
| 5 | Karte Bern |
| 7 | Karabiner |
| 10 | Packsack |
| 11 | Schlafsack |

## Sortierung und Limit

`ORDER BY` sortiert aufsteigend (`ASC`, Standard) oder absteigend (`DESC`). Eine zweite Sortierspalte entscheidet bei Gleichstand. `LIMIT` gibt nur die ersten Zeilen dieser Reihenfolge aus.

```sql
SELECT id, produkt, preis FROM bestellungen
ORDER BY preis DESC, id ASC
LIMIT 3;
```

| id | produkt | preis |
|---|---|---|
| 11 | Schlafsack | 40.00 |
| 4 | Kocher | 35.00 |
| 8 | Kissen | 35.00 |

## Funktionen und Kennzahlen

### Text, Datum und Runden

`UPPER()` schreibt Text in Grossbuchstaben. `DATEDIFF(Ende, Start)` gibt die Anzahl Tage zwischen zwei Daten zurück. `ROUND(Zahl, Stellen)` rundet auf die gewünschte Anzahl Nachkommastellen.

```sql
SELECT UPPER(produkt) AS artikel,
       DATEDIFF(geliefert_am, bestellt_am) AS tage,
       ROUND(preis * 0.9, 2) AS aktionspreis
FROM bestellungen WHERE id = 9;
```

| artikel | tage | aktionspreis |
|---|---|---|
| TRINKFLASCHE | 7 | 12.38 |

### Aggregate

Ein Aggregat fasst mehrere Zeilen zusammen. `COUNT(*)` zählt alle Zeilen, `COUNT(spalte)` nur Werte, die nicht `NULL` sind. `SUM` addiert, `AVG` berechnet den Durchschnitt, `MIN` und `MAX` liefern den kleinsten und den grössten Wert. Hier addiert `SUM` die Bestellwerte, während `AVG` den mittleren Stückpreis je Bestellung ohne Gewichtung nach Menge berechnet.

```sql
SELECT COUNT(*) AS anzahl, COUNT(geliefert_am) AS geliefert,
       SUM(menge * preis) AS bestellwert, ROUND(AVG(preis), 2) AS mittel,
       MIN(preis) AS minimum, MAX(preis) AS maximum
FROM bestellungen;
```

| anzahl | geliefert | bestellwert | mittel | minimum | maximum |
|---|---|---|---|---|---|
| 12 | 7 | 360.25 | 19.96 | 5.00 | 40.00 |

## Gruppierte Auswertung

`GROUP BY` bildet eine Gruppe pro Kategorie. Spalten in der Ausgabe werden hier entweder gruppiert oder aggregiert. `WHERE` bestimmt, welche Bestellungen in die Gruppen kommen. `HAVING` filtert erst danach die fertigen Gruppen.

```sql
SELECT kategorie, COUNT(*) AS anzahl, SUM(menge * preis) AS bestellwert
FROM bestellungen
WHERE geliefert_am IS NOT NULL
GROUP BY kategorie
ORDER BY kategorie;
```

| kategorie | anzahl | bestellwert |
|---|---|---|
| Camping | 3 | 130.00 |
| Wandern | 3 | 85.25 |
| Zubehör | 1 | 22.50 |

Jetzt sollen nur Kategorien mit mindestens zwei gelieferten Bestellungen erscheinen. Der Vergleich nutzt die Anzahl der fertigen Gruppe und gehört daher in `HAVING`.

```sql
SELECT kategorie, COUNT(*) AS anzahl, SUM(menge * preis) AS bestellwert
FROM bestellungen
WHERE geliefert_am IS NOT NULL
GROUP BY kategorie
HAVING COUNT(*) >= 2
ORDER BY kategorie;
```

| kategorie | anzahl | bestellwert |
|---|---|---|
| Camping | 3 | 130.00 |
| Wandern | 3 | 85.25 |

## Auswertungsreihenfolge

Geschrieben wird die letzte Abfrage mit `SELECT` zuerst. Zum Lesen hilft eine andere Reihenfolge: `FROM` bestimmt die Tabelle, `WHERE` filtert Zeilen, `GROUP BY` bildet Gruppen und `HAVING` filtert Gruppen. Danach bestimmt `SELECT` die Ausgabe, `DISTINCT` entfernt gegebenenfalls Duplikate, `ORDER BY` sortiert und `LIMIT` kürzt die Ausgabe.

```mermaid
flowchart LR
    A["FROM: 12 Bestellungen"] --> B["WHERE: 7 Lieferungen"]
    B --> C["GROUP BY: 3 Kategorien"]
    C --> D["HAVING: 2 Kategorien"]
    D --> E["SELECT und ORDER BY: Ergebnistabelle"]
```
