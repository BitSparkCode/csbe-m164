# Session 09: Abschlussübung Ruderverein

Sa 12.12.2026, 08:30–12:00, CsBe

[Zur Kursübersicht](../README.md)

[Musterlösung als SQL-Datei](Session%2009%20Musterl%C3%B6sung.sql). Passen Sie vor dem Ausführen den CSV-Pfad in Aufgabe 2.2 an.

## Lernziele

Sie können ein Datenmodell in MySQL umsetzen, Daten aus einer CSV-Datei übernehmen und einen Datenbestand mit SQL abfragen und korrigieren.

## Arbeitsauftrag

Der Ruderverein plant Trainings für seine Teams und erfasst, welche Mitglieder tatsächlich teilnehmen. Ein Training kann für mehrere Teams geplant sein. Die tatsächliche Teilnahme wird unabhängig von der Teamplanung erfasst.

Für die drei Teile stehen Ihnen insgesamt 135 Minuten Arbeitszeit zur Verfügung. Anschliessend werden die Aufgaben besprochen. Arbeiten Sie in MySQL Workbench mit einer lokalen MySQL-8.4-Verbindung.

Geben Sie eine SQL-Datei ab: `Session 09 Ruderverein.sql`. Kennzeichnen Sie jede Antwort mit der Aufgabennummer, zum Beispiel `-- 2.1a`. Halten Sie das Modell aus 1.1 als Textdiagramm und das physische Modell aus 1.2 als SQL-Kommentare fest. Notieren Sie auch die Antworten auf die Textfragen als Kommentare. Die SQL-Anweisungen sollen der Reihe nach in einem leeren Schema ausgeführt werden können.

## 1. Datenmodell umsetzen (45 Minuten)

### 1.1 Logisches Datenmodell ergänzen

Das vereinfachte ER-Diagramm ist noch unvollständig. `PK` bezeichnet den Primärschlüssel.

```text
teams         (team_id PK, teamname, gruendungsjahr)
trainings     (training_id PK, trainingscode, bezeichnung, dauer_min, treffpunkt)
mitglieder    (mitglied_id PK, mitgliedscode, vorname, nachname, telefon, beitritt)
teilnahmen    (teilnahme_id PK, ankunft, abgang, beitrag)

teams       0..n ───────── 0..n trainings
trainings      1 ───────── 0..n teilnahmen
mitglieder     1 ───────── 0..n teilnahmen
```

**a)** Ergänzen Sie die Zwischentabelle `team_training` zwischen Teams und Trainings. Geben Sie die Schlüssel und die Kardinalitäten auf beiden Seiten an.

**b)** Ergänzen Sie die Fremdschlüssel in `teilnahmen`. Geben Sie je die referenzierte Tabelle und Spalte an.

### 1.2 Datenbank und Tabellen anlegen

Leiten Sie aus 1.1 und den Vorgaben bis und mit 1.3 das physische Modell für alle fünf Tabellen ab. Halten Sie Spaltentypen, Längen, Schlüssel, Pflichtfelder, Standardwerte, Wertebereiche und Löschregeln fest. Setzen Sie das Modell anschliessend in MySQL um. Spalten ohne weitere Vorgabe dürfen `NULL` enthalten.

**a)** Legen Sie das Schema `ruderverein_09` mit dem Zeichensatz `utf8mb4` an und wählen Sie es aus.

**b)** Erstellen Sie `teams` mit diesen Spalten:

- `team_id`: ganzzahliger, automatisch hochzählender Primärschlüssel.
- `teamname`: maximal 60 Zeichen, Pflichtfeld, eindeutig.
- `gruendungsjahr`: ganzzahlig, Pflichtfeld, zwischen 1900 und 2100.

**c)** Erstellen Sie `trainings` mit diesen Spalten:

- `training_id`: ganzzahliger, automatisch hochzählender Primärschlüssel.
- `trainingscode`: genau fünf Zeichen, Pflichtfeld, eindeutig.
- `bezeichnung`: maximal 80 Zeichen, Pflichtfeld.
- `dauer_min`: ganze Minuten, Pflichtfeld, zwischen 15 und 180.
- `treffpunkt`: maximal 80 Zeichen, Pflichtfeld, Standardwert «Noch offen».

**d)** Erstellen Sie `mitglieder` mit diesen Spalten:

- `mitglied_id`: ganzzahliger, automatisch hochzählender Primärschlüssel.
- `mitgliedscode`: genau fünf Zeichen, Pflichtfeld, eindeutig.
- `vorname`, `nachname`: je maximal 50 Zeichen, Pflichtfelder.
- `telefon`: maximal 24 Zeichen.
- `beitritt`: Datum, Pflichtfeld, als Standard das aktuelle Datum.

**e)** Erstellen Sie `team_training`. Das Paar aus `team_id` und `training_id` bildet den Primärschlüssel. Beim Löschen eines Teams oder Trainings werden dessen Zuordnungen mitgelöscht.

### 1.3 Integritätsregeln festlegen

Erstellen Sie `teilnahmen` mit folgenden Regeln:

- `teilnahme_id`: ganzzahliger, automatisch hochzählender Primärschlüssel.
- `training_id` und `mitglied_id`: Pflichtfelder. Beim Löschen eines Trainings werden dessen Teilnahmen mitgelöscht. Ein Mitglied mit Teilnahmen darf nicht gelöscht werden.
- `ankunft`: Datum mit Uhrzeit, Pflichtfeld, als Standard der aktuelle Zeitstempel.
- `abgang`: Datum mit Uhrzeit, darf `NULL` sein. Ein erfasster Abgang darf nicht vor der Ankunft liegen.
- `beitrag`: Betrag in CHF mit sechs Stellen insgesamt und zwei Nachkommastellen, Pflichtfeld, mindestens 0.00, Standardwert 0.00.

## 2. Daten erfassen und übernehmen (45 Minuten)

### 2.1 Datensätze einfügen

**a)** Erfassen Sie diese Teams mit ihrem Gründungsjahr:

- Morgenruderer, 2008
- Aarecrew, 2015
- Junioren, 2022

**b)** Erfassen Sie diese Trainings mit Code, Bezeichnung, Dauer in Minuten und Treffpunkt:

- `TR-21`, Wendemanöver, 70, Steg Ost
- `TR-22`, Kondition am Ergometer, 75, Trainingsraum
- `TR-23`, Probetraining, 30, Steg West

**c)** Ordnen Sie den Morgenruderern die Trainings `TR-21` und `TR-23` zu. Ordnen Sie der Aarecrew `TR-21` und `TR-22` zu.

**d)** Erfassen Sie diese Mitglieder mit Code, Name, Telefon und Beitrittsdatum:

- `RV-31`, Elin Frei, `079 555 01 31`, 2017-08-19
- `RV-32`, Levin Marti, `NULL`, 2019-04-03
- `RV-33`, Nora Aebi, leere Zeichenfolge, 2022-09-14
- `RV-34`, Samir Roth, `079 555 01 34`, 2024-06-20

### 2.2 Trainings aus CSV importieren

Verwenden Sie [Session 09 Weitere Trainings.csv](Session%2009%20Weitere%20Trainings.csv). Die Datei ist UTF-8-codiert, hat eine Kopfzeile, Semikolons als Feldtrenner und LF als Zeilenende.

**a)** Schreiben Sie den SQL-Befehl, der die Datei in `trainings` einliest. Verwenden Sie den absoluten Dateipfad und überspringen Sie die Kopfzeile. Hinweise zur lokalen Verbindung stehen unter [CSV-Import in Session 05](../Session%2005/Session%2005%20Theorie.md#csv-mit-load-data).

**b)** Für `TR-42` ist das Feld für den Treffpunkt leer. Verwenden Sie beim Import den Standardwert der Spalte und erklären Sie, warum das leere CSV-Feld nicht unverändert gespeichert werden soll.

### 2.3 Import kontrollieren und Daten berichtigen

**a)** Welche Trainings sind keinem Team zugeordnet? Geben Sie Trainingscode und Bezeichnung aus.

**b)** Das Training `TR-22` dauert 80 statt 75 Minuten. Berichtigen Sie die Dauer.

**c)** Entfernen Sie alle Trainings mit weniger als 45 Minuten Dauer. Zeigen Sie vor und nach dem Löschen die Zuordnungen zum Training `TR-23`. Erklären Sie das Ergebnis anhand der Löschregel.

## 3. Daten auswerten und berichtigen (45 Minuten)

Erfassen Sie zuerst diese Teilnahmen. Verwenden Sie für die Fremdschlüssel die IDs der angegebenen Codes. Alle Uhrzeiten beziehen sich auf den 28.11.2026.

- `TR-21`, `RV-31`, Ankunft 08:30, Abgang 09:40, Beitrag 18.50 CHF.
- `TR-22`, `RV-32`, Ankunft 10:00, kein Abgang erfasst, Beitrag 12.00 CHF.
- `TR-41`, `RV-33`, Ankunft 11:15, Abgang 12:20, Beitrag 16.00 CHF.

### 3.1 Trainingsbetrieb auswerten

**a)** Welche Trainings sind für welche Teams geplant? Geben Sie den Teamnamen, den Trainingscode und die Bezeichnung aus.

**b)** Welche Mitglieder sind vor dem 01.01.2020 beigetreten? Geben Sie Vorname, Nachname und Beitrittsdatum aus und sortieren Sie nach Beitrittsdatum.

**c)** Für welche Trainings fehlt noch ein Treffpunkt? Geben Sie Trainingscode und Bezeichnung aus.

**d)** Bei welchen Teilnahmen ist noch kein Abgang erfasst? Geben Sie Trainingscode, Mitgliedscode und Ankunft aus.

**e)** Für welche Trainings wurde noch keine Teilnahme erfasst? Geben Sie Trainingscode und Bezeichnung aus.

**f)** Wie viele Trainings sind je Team geplant? Führen Sie auch Teams ohne geplantes Training auf.

**g)** Wie hoch ist die Summe der erfassten Beiträge in CHF?

**h)** Bei welchen Mitgliedern ist das Telefonfeld `NULL` oder leer? Geben Sie Mitgliedscode, Vorname und Nachname aus.

### 3.2 Einträge korrigieren

**a)** Ändern Sie die Telefonnummer von `RV-31` auf `079 555 02 31`.

**b)** Setzen Sie alle Beiträge über 15.00 CHF auf 15.00 CHF herab.

**c)** Löschen Sie die Mitglieder, für die keine Teilnahme erfasst ist.
