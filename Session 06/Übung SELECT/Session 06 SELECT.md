# SELECT: Spielverleih

[Zur Session](../README.md) / [Theorie](../Session%2006%20Theorie.md)

Eine Spielothek verleiht Brett- und Kartenspiele. Jede Zeile in `ausleihen` ist eine Ausleihe. Ein Spiel kann mehrfach ausgeliehen werden. Fehlt das Rückgabedatum, ist das Spiel noch nicht zurückgegeben.

Öffnen Sie [das Startskript](Session%2006%20SELECT%20Start.sql) in Workbench und führen Sie es einmal vollständig aus. Es erstellt zwölf Zeilen im Übungsschema `select_spielothek`; bei erneutem Ausführen setzt es die Übungstabelle zurück. Bleiben Sie für alle fünf Übungen in derselben Verbindung. Schreiben Sie zuerst Ihre Abfrage und öffnen Sie danach die Lösung.

## 1. Spalten und Aliase

### 1a. Eine Ausleihe anzeigen

Zeigen Sie für die Ausleihe mit der Nummer 1 nur Titel und Gebühr. Benennen Sie die Ausgabespalten `spiel` und `betrag`.

**Erwartet:** Wolkenpfad, 4.00.

<details>
<summary>Lösung zu 1a</summary>

```sql
SELECT titel AS spiel, gebuehr AS betrag
FROM ausleihen WHERE id = 1;
```

| spiel | betrag |
|---|---|
| Wolkenpfad | 4.00 |

</details>

### 1b. Kategorien ohne Wiederholung anzeigen

Zeigen Sie jede Kategorie genau einmal, alphabetisch sortiert.

**Erwartet:** Familie, Karten, Strategie.

<details>
<summary>Lösung zu 1b</summary>

```sql
SELECT DISTINCT kategorie FROM ausleihen ORDER BY kategorie;
```

| kategorie |
|---|
| Familie |
| Karten |
| Strategie |

</details>

## 2. Filtern

### 2a. Offene Ausleihen finden

Zeigen Sie Nummer und Titel der Ausleihen ohne Rückgabedatum, in Nummernreihenfolge.

**Erwartet:** 2, 4, 8, 10 und 12.

<details>
<summary>Lösung zu 2a</summary>

```sql
SELECT id, titel FROM ausleihen
WHERE zurueck_am IS NULL ORDER BY id;
```

| id | titel |
|---|---|
| 2 | Wortblitz |
| 4 | Inselbau |
| 8 | Pfotenpost |
| 10 | Wolkenpfad |
| 12 | Bildermix |

</details>

### 2b. Offene Ausleihen eingrenzen

Ergänzen Sie die Abfrage: Berücksichtigen Sie nur die Kategorien Familie und Strategie. Behalten Sie dieselben Ausgabespalten und die Nummernreihenfolge.

**Erwartet:** 4, 8 und 10.

<details>
<summary>Lösung zu 2b</summary>

```sql
SELECT id, titel FROM ausleihen
WHERE zurueck_am IS NULL AND kategorie IN ('Familie', 'Strategie')
ORDER BY id;
```

| id | titel |
|---|---|
| 4 | Inselbau |
| 8 | Pfotenpost |
| 10 | Wolkenpfad |

</details>

## 3. Sortieren und begrenzen

### 3a. Teuerste Ausleihen finden

Zeigen Sie über alle Ausleihen hinweg Nummer, Titel und Gebühr. Die teuersten stehen zuerst. Sortieren Sie bei gleicher Gebühr nach der kleineren Nummer und geben Sie nur die ersten drei Zeilen aus.

**Erwartet:** 4 und 7 mit 5.00, danach 11 mit 4.50.

<details>
<summary>Lösung zu 3a</summary>

```sql
SELECT id, titel, gebuehr FROM ausleihen
ORDER BY gebuehr DESC, id ASC
LIMIT 3;
```

| id | titel | gebuehr |
|---|---|---|
| 4 | Inselbau | 5.00 |
| 7 | Stadt am Fluss | 5.00 |
| 11 | Nachtzug | 4.50 |

</details>

### 3b. Auf die offenen Ausleihen anwenden

Ergänzen Sie den Filter aus 2a. Zeigen Sie nur die zwei teuersten noch offenen Ausleihen.

**Erwartet:** 4 mit 5.00, danach 10 mit 4.00.

<details>
<summary>Lösung zu 3b</summary>

```sql
SELECT id, titel, gebuehr FROM ausleihen
WHERE zurueck_am IS NULL
ORDER BY gebuehr DESC, id ASC
LIMIT 2;
```

| id | titel | gebuehr |
|---|---|---|
| 4 | Inselbau | 5.00 |
| 10 | Wolkenpfad | 4.00 |

</details>

## 4. Funktionen und Aggregate

### 4a. Ausleihdauer berechnen

Zeigen Sie für die Ausleihen 1, 3 und 6 den Titel in Grossbuchstaben und die Anzahl Tage bis zur Rückgabe. Sortieren Sie nach Nummer.

**Erwartet:** WOLKENPFAD 5 Tage, ZAUBERGARTEN 4 Tage, FARBENSUCHE 2 Tage.

<details>
<summary>Lösung zu 4a</summary>

```sql
SELECT UPPER(titel) AS spiel, DATEDIFF(zurueck_am, ausgeliehen_am) AS tage
FROM ausleihen WHERE id IN (1, 3, 6) ORDER BY id;
```

| spiel | tage |
|---|---|
| WOLKENPFAD | 5 |
| ZAUBERGARTEN | 4 |
| FARBENSUCHE | 2 |

</details>

### 4b. Kennzahlen für alle Ausleihen bilden

Zählen Sie alle Ausleihen und die erfassten Rückgaben. Berechnen Sie ausserdem die Summe aller Gebühren und die durchschnittliche Gebühr, gerundet auf zwei Nachkommastellen.

**Erwartet:** 12 Ausleihen, 7 Rückgaben, Summe 42.00, Durchschnitt 3.50.

<details>
<summary>Lösung zu 4b</summary>

```sql
SELECT COUNT(*) AS anzahl, COUNT(zurueck_am) AS rueckgaben,
       SUM(gebuehr) AS summe, ROUND(AVG(gebuehr), 2) AS mittel
FROM ausleihen;
```

| anzahl | rueckgaben | summe | mittel |
|---|---|---|---|
| 12 | 7 | 42.00 | 3.50 |

</details>

## 5. Gruppieren und Gruppen filtern

### 5a. Offene Ausleihen pro Kategorie zählen

Verwenden Sie wieder den Filter aus 2a. Geben Sie pro Kategorie die Anzahl und die Gebührensumme aus. Sortieren Sie alphabetisch nach Kategorie.

**Erwartet:** Familie 1 / 3.50; Karten 2 / 4.50; Strategie 2 / 9.00.

<details>
<summary>Lösung zu 5a</summary>

```sql
SELECT kategorie, COUNT(*) AS anzahl, SUM(gebuehr) AS summe
FROM ausleihen WHERE zurueck_am IS NULL
GROUP BY kategorie ORDER BY kategorie;
```

| kategorie | anzahl | summe |
|---|---|---|
| Familie | 1 | 3.50 |
| Karten | 2 | 4.50 |
| Strategie | 2 | 9.00 |

</details>

### 5b. Kleine Gruppen ausblenden

Ergänzen Sie die Abfrage aus 5a so, dass nur Kategorien mit mindestens zwei offenen Ausleihen erscheinen.

**Erwartet:** Karten und Strategie. Familie entfällt.

<details>
<summary>Lösung zu 5b</summary>

```sql
SELECT kategorie, COUNT(*) AS anzahl, SUM(gebuehr) AS summe
FROM ausleihen WHERE zurueck_am IS NULL
GROUP BY kategorie
HAVING COUNT(*) >= 2
ORDER BY kategorie;
```

| kategorie | anzahl | summe |
|---|---|---|
| Karten | 2 | 4.50 |
| Strategie | 2 | 9.00 |

</details>
