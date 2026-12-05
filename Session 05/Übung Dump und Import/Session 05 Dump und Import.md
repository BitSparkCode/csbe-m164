# Dump und Import

[Zur Session](../README.md)

Sie erstellen eine kleine Parkhaus-Datenbank, sichern sie als SQL-Datei und importieren sie unter einem anderen Namen. Danach wiederholen Sie den Ablauf für eine einzelne Tabelle.

## 1. Datenbank erstellen

Öffnen Sie [das Startskript](Session%2005%20Dump%20und%20Import.sql) in MySQL Workbench und führen Sie es vollständig aus. Verwenden Sie die drei Übungsnamen `parkhaus`, `parkhaus_kopie` und `parkhaus_test` nur, wenn sie auf Ihrem Server noch nicht belegt sind.

```sql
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
```

Prüfen Sie in Workbench den Inhalt:

```sql
SELECT * FROM parkhaus.personen ORDER BY person_id;
SELECT * FROM parkhaus.reservationen ORDER BY reservation_id;
```

**Erwartet:** Zwei Personen (Maier und Huber) und drei Reservationen (A01, A02 und A03).

## 2. CMD öffnen

Öffnen Sie unter Windows die **Eingabeaufforderung (CMD)**, unter macOS das **Terminal**. Wechseln Sie mit `cd` in einen Ordner, in dem Sie die beiden Dump-Dateien speichern möchten. Führen Sie die folgenden Befehle dort aus, nicht im SQL-Editor von Workbench.

```text
mysqldump --version
mysql --version
```

**Erwartet:** Beide Befehle zeigen eine Versionsnummer. Werden sie nicht gefunden, ergänzen Sie den MySQL-Programmordner im `PATH` oder verwenden Sie den vollständigen Programmpfad in Anführungszeichen. Typische Ordner sind `C:\Program Files\MySQL\MySQL Server 8.4\bin` (Windows) und `/usr/local/mysql/bin` (macOS). Bei MariaDB heissen die Programme `mariadb-dump` und `mariadb`.

Die Befehle verwenden das lokale MySQL-Konto `root`. Ersetzen Sie es bei Bedarf durch Ihr Konto. Falls Workbench einen anderen Host oder Port verwendet, ergänzen Sie bei den Verbindungsbefehlen `-h HOST -P PORT` mit den Werten aus Workbench. Geben Sie das Passwort ein, wenn der Befehl danach fragt.

## 3. Ganze Datenbank exportieren

```text
mysqldump -u root -p parkhaus > parkhaus.sql
```

**Erwartet:** Im aktuellen Ordner liegt `parkhaus.sql`. Öffnen Sie die Datei in einem Texteditor. Darin stehen die `CREATE TABLE`- und `INSERT`-Anweisungen für beide Tabellen.

Ohne die Option `--databases` enthält dieser Dump kein `CREATE DATABASE` und kein `USE`. Beim Import geben Sie deshalb die Zieldatenbank an und können einen anderen Namen verwenden.

## 4. Unter neuem Namen importieren

Erstellen Sie zuerst die leere Zieldatenbank. Führen Sie den zweiten Befehl erst aus, wenn der erste erfolgreich war.

```text
mysql -u root -p -e "CREATE DATABASE parkhaus_kopie"
mysql -u root -p parkhaus_kopie < parkhaus.sql
```

Aktualisieren Sie in Workbench die Liste **Schemas** und führen Sie diese Abfragen aus:

```sql
SELECT COUNT(*) FROM parkhaus_kopie.personen;
SELECT COUNT(*) FROM parkhaus_kopie.reservationen;
```

**Erwartet:** `parkhaus_kopie` enthält beide Tabellen: zwei Personen und drei Reservationen. Die ursprüngliche Datenbank `parkhaus` bleibt unverändert.

## 5. Einzelne Tabelle exportieren und importieren

Geben Sie beim Export nach dem Datenbanknamen die Tabelle `personen` an. Importieren Sie wie zuvor erst, wenn die neue Zieldatenbank erfolgreich erstellt wurde.

```text
mysqldump -u root -p parkhaus personen > personen.sql
mysql -u root -p -e "CREATE DATABASE parkhaus_test"
mysql -u root -p parkhaus_test < personen.sql
```

Prüfen Sie in Workbench:

```sql
SHOW TABLES FROM parkhaus_test;
SELECT * FROM parkhaus_test.personen ORDER BY person_id;
```

**Erwartet:** `personen.sql` enthält nur die Tabelle `personen`. In `parkhaus_test` gibt es genau diese eine Tabelle mit Maier und Huber.

## Optional: Workbench

Wählen Sie im Menü **Server** den Eintrag **Data Export**, um die Datenbank oder eine Tabelle in eine einzelne SQL-Datei zu exportieren. Unter **Data Import** wählen Sie diese Datei und ein neues, leeres Zielschema.

## Aufräumen

Entfernen Sie bei Bedarf die beiden Kopien. Führen Sie diese Befehle nur aus, wenn Sie die beiden Datenbanken in dieser Übung erstellt haben. Die Quelldatenbank und die Dump-Dateien bleiben erhalten.

```sql
DROP DATABASE parkhaus_kopie;
DROP DATABASE parkhaus_test;
```
