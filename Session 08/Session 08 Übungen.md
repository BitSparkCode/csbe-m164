# Session 08: Gesamtübung Stadtgarten

[Zur Session](README.md)

Sie arbeiten für einen Stadtgarten, der Pflanzensorten, ihre Züchter und Pflegeeinsätze erfasst. Bearbeiten Sie die Aufgaben der Reihe nach in MySQL Workbench.

## Start

Öffnen Sie das [Startskript](Session%2008%20%C3%9Cbungen%20Start.sql) in einer lokalen MySQL-8.4-Verbindung. Es zeigt die Serverversion und ob der lokale CSV-Import erlaubt ist. Arbeiten Sie danach im selben SQL-Tab. Laden Sie die [CSV-Datei mit weiteren Sorten](Session%2008%20Weitere%20Sorten.csv) herunter.

## 1. Datenmodell implementieren

### 1.1 Logisches Datenmodell interpretieren

Gegeben ist folgendes vereinfachtes ER-Diagramm auf logischer Ebene:

![Logisches ER-Diagramm mit Attributen, Schlüsseln und Kardinalitäten.](bilder/Session%2008%20Stadtgarten%20ERD.svg)

**a)** Erklären Sie anhand der Zwischentabelle `sorten_zuechter`, wie die n:m-Beziehung umgesetzt ist.

**b)** Benennen Sie die Fremdschlüssel in der Tabelle `einsaetze` und geben Sie an, auf welche Primärschlüssel sie verweisen.

### 1.2 Datenbank und Tabellen erstellen

#### Physisches Datenmodell

Leiten Sie aus dem logischen Datenmodell das physische Datenmodell für MySQL ab. Halten Sie für alle fünf Tabellen die Datentypen mit Längen sowie `NOT NULL`, `UNIQUE`, `CHECK`, Standardwerte und Löschregeln fest. Nutzen Sie dazu die Vorgaben unter a) bis e) und in Aufgabe 1.3.

#### SQL-Implementierung

Implementieren Sie das Datenmodell in MySQL. Beachten Sie:

**a)** Erstellen Sie eine Datenbank `stadtgarten_08` und wählen Sie sie aus.

**b)** Erstellen Sie die Tabelle `zuechter` mit folgenden Spezifikationen:

- `zuechter_id`: automatisch hochzählender ganzzahliger Primärschlüssel
- `vorname`, `nachname`: je maximal 48 Zeichen, Pflichtfelder
- `geburtsjahr`: ganzzahliger Wert zwischen 1700 und 2090

**c)** Erstellen Sie die Tabelle `sorten`:

- `sorte_id`: automatisch hochzählender ganzzahliger Primärschlüssel
- `sortenname`: maximal 120 Zeichen, Pflichtfeld
- `registercode`: genau 13 Zeichen, eindeutig, Pflichtfeld
- `registrierjahr`: ganzzahliger Wert zwischen 1750 und 2090
- `herkunft`: maximal 80 Zeichen, Standardwert «Nicht erfasst»

**d)** Erstellen Sie die Tabelle `paten`:

- `pate_id`: automatisch hochzählender ganzzahliger Primärschlüssel
- `vorname`, `nachname`: je maximal 48 Zeichen, Pflichtfelder
- `kontaktmail`: maximal 96 Zeichen, eindeutig, darf nicht `NULL` sein
- `mobil`: maximal 24 Zeichen
- `aktiv_seit`: Datum, Standardwert aktuelles Datum

**e)** Erstellen Sie die Zwischentabelle `sorten_zuechter`:

- Zusammengesetzter Primärschlüssel aus `sorte_id` und `zuechter_id`
- Beide Fremdschlüssel mit `CASCADE` bei `DELETE`

### 1.3 Constraints definieren

Erstellen Sie die Tabelle `einsaetze` mit folgenden Integritätsbedingungen:

- `einsatz_id`: automatisch hochzählender ganzzahliger Primärschlüssel.
- Fremdschlüssel zur Tabelle `sorten`: Pflichtfeld, `CASCADE` bei `DELETE`.
- Fremdschlüssel zur Tabelle `paten`: Pflichtfeld, `RESTRICT` bei `DELETE`.
- `starttag`: Datum, Pflichtfeld, Standardwert aktuelles Datum.
- `abschlusstag`: Datum, darf `NULL` sein.
- `pflegekosten`: Dezimalzahl (6,2), Standardwert `0.00`, muss mindestens 0 sein.

**Kontrolle:** Workbench zeigt fünf Tabellen im Schema.

## 2. Daten importieren

### 2.1 Einzelne Datensätze einfügen

**a)** Fügen Sie folgende Züchter ein:

- Nela Graf, geboren 1889
- Silvan Kern, geboren 1912
- Jara Vogt, geboren 1906

**b)** Fügen Sie folgende Sorten ein (Name, Registercode, Jahr, Herkunft):

- Abendgold, `SG00000000021`, 1968, Seeland
- Kieselgrün, `SG00000000022`, 1974, Jura
- Froststern, `SG00000000023`, 1914, Emmental

**c)** Verknüpfen Sie in der Tabelle `sorten_zuechter`:

- Nela Graf mit Abendgold
- Silvan Kern mit Kieselgrün
- Jara Vogt mit Froststern

**d)** Fügen Sie drei Paten Ihrer Wahl ein. Verwenden Sie folgende Werte für Kontaktmail und Aktivierungsdatum:

- A: `garten-a@alt.example`, 2017-05-12
- B: `garten-b@stadt.example`, 2021-09-16
- C: leere Zeichenfolge (nicht `NULL`), 2023-06-03

**Kontrolle:** Vier Tabellen haben je drei Zeilen; `einsaetze` ist noch leer.

### 2.2 Massenimport durchführen

Es liegt die CSV-Datei [Session 08 Weitere Sorten.csv](Session%2008%20Weitere%20Sorten.csv) vor. Die Datei hat eine Kopfzeile, Semikolon als Trennzeichen und LF als Zeilenende.

**a)** Schreiben Sie den SQL-Befehl für den Import dieser Daten in die Tabelle `sorten`. Verwenden Sie in Workbench den absoluten Dateipfad. Falls der lokale Import deaktiviert ist, richten Sie ihn nur auf Ihrer lokalen Übungsinstanz ein (siehe [Session 05](../Session%2005/Session%2005%20Theorie.md#importwege)).

**b)** Was müssen Sie beachten, wenn die Herkunft fehlt? Berücksichtigen Sie das beim Import von Novemberrot.

**Kontrolle:** Sechs Sorten; Novemberrot hat die Herkunft «Nicht erfasst».

### 2.3 Daten prüfen und korrigieren

**a)** Erstellen Sie eine Abfrage, die alle Sorten ohne Züchter anzeigt. **Erwartet:** die drei importierten Sorten.

**b)** Sie stellen fest, dass bei Froststern das Registrierjahr falsch ist (sollte 1916 sein). Korrigieren Sie diesen Fehler. **Erwartet:** eine geänderte Zeile.

**c)** Löschen Sie alle Sorten, die vor 1925 registriert wurden. Was passiert mit den Verknüpfungen in `sorten_zuechter`? Warum? **Kontrolle:** Fünf Sorten bleiben.

## 3. Daten abfragen und korrigieren

Erfassen Sie zuerst diese zwei Einsätze, damit die Abfragen einen offenen und einen abgeschlossenen Fall enthalten. Verwenden Sie die IDs aus Ihren Tabellen.

| Sorte | Pate | Starttag | Abschlusstag | Pflegekosten |
|---|---|---|---|---:|
| Abendgold | A | 2026-05-02 | NULL | 48.50 |
| Kieselgrün | B | 2026-04-06 | 2026-04-20 | 19.00 |

### 3.1 Vollständigkeit prüfen

Schreiben Sie SQL-Abfragen für folgende Anforderungen:

**a)** Zeigen Sie alle Sorten mit ihren Züchtern an (Sortenname, Registercode, Züchtername). **Erwartet:** zwei Zuordnungen.

**b)** Listen Sie alle Paten auf, die vor 2019 aktiv wurden. **Erwartet:** Pate A.

**c)** Finden Sie alle Sorten, bei denen die Herkunft «Nicht erfasst» ist. **Erwartet:** Novemberrot.

**d)** Zeigen Sie alle aktuellen Einsätze an (ohne Abschlusstag). **Erwartet:** Abendgold.

**e)** Listen Sie alle Sorten auf, die noch nie einen Pflegeeinsatz hatten. **Erwartet:** die drei importierten Sorten.

**f)** Zeigen Sie pro Züchter die Anzahl seiner Sorten an. **Erwartet:** Nela 1, Silvan 1, Jara 0.

**g)** Berechnen Sie die Gesamtsumme aller Pflegekosten. **Erwartet:** 67.50.

**h)** Finden Sie alle Paten ohne gültige Kontaktmail (`NULL` oder leer). **Erwartet:** Pate C.

### 3.2 Fehlerhafte Daten korrigieren

**a)** Ein Pate hat seine Kontaktmail geändert. Aktualisieren Sie `garten-a@alt.example` zu `garten-a@neu.example`. **Erwartet:** eine geänderte Zeile.

**b)** Alle Pflegekosten über 35.00 CHF sollen auf 35.00 CHF reduziert werden. Schreiben Sie den `UPDATE`-Befehl. **Erwartet:** eine geänderte Zeile; die Summe beträgt 54.00.

**c)** Löschen Sie alle Paten, die noch nie einen Einsatz übernommen haben. **Erwartet:** Pate C wird gelöscht, A und B bleiben.

Falls Workbench eine Änderung wegen Safe Updates blockiert, prüfen Sie zuerst den Filter mit einer Abfrage. Verwenden Sie danach einen Filter über den Schlüssel oder passen Sie die Einstellung nur für Ihre lokale Übungsverbindung an.
