SET LINESIZE 200
SET PAGESIZE 100
SET TAB OFF
SET FEEDBACK OFF
SET VERIFY OFF
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';
COLUMN "GRANICE SPOZYCIA" FORMAT A16
COLUMN "SKLAD" FORMAT A40
COLUMN w_stadku_od FORMAT A11
COLUMN "Z_KOCURAMI" FORMAT A10
COLUMN "Z_KOTKAMI" FORMAT A9

PROMPT ZAD. 5
CREATE OR REPLACE VIEW v_bandy_statystyki AS
SELECT b.nazwa nazwa_bandy, ROUND(AVG(k.przydzial_myszy), 2) sre_spoz,
       MAX(k.przydzial_myszy) max_spoz, MIN(k.przydzial_myszy) min_spoz,
       COUNT(*) koty, COUNT(k.myszy_extra) koty_z_dod
FROM Bandy b
JOIN Kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa;

SELECT * FROM v_bandy_statystyki;

ACCEPT pseudo CHAR PROMPT 'Podaj pseudonim: '
SELECT k.pseudo "PSEUDONIM", k.imie "IMIE", k.funkcja "FUNKCJA", k.przydzial_myszy "ZJADA",
       'OD ' || v.min_spoz || ' DO ' || v.max_spoz "GRANICE SPOZYCIA", k.w_stadku_od "LOWI OD"
FROM Kocury k
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
JOIN v_bandy_statystyki v ON v.nazwa_bandy = b.nazwa
WHERE k.pseudo = UPPER('&pseudo');

PROMPT ZAD. 6
-- miejsce = liczba roznych wiekszych spozyc + 1, wiec remisy zajmuja to samo miejsce
ACCEPT n NUMBER PROMPT 'Prosze podac wartosc dla n: '

PROMPT ZAD. 6a
SELECT k.pseudo "PSEUDO", k.przydzial_myszy + NVL(k.myszy_extra, 0) "ZJADA"
FROM Kocury k
WHERE (SELECT COUNT(DISTINCT m.przydzial_myszy + NVL(m.myszy_extra, 0)) FROM Kocury m
       WHERE m.przydzial_myszy + NVL(m.myszy_extra, 0) > k.przydzial_myszy + NVL(k.myszy_extra, 0)) < &n
ORDER BY 2 DESC;

PROMPT ZAD. 6b
-- ROWNUM jest nadawany przed ORDER BY, wiec sortowanie musi byc w podzapytaniu
SELECT pseudo "PSEUDO", przydzial_myszy + NVL(myszy_extra, 0) "ZJADA"
FROM Kocury
WHERE przydzial_myszy + NVL(myszy_extra, 0) >= (
    SELECT MIN(z) FROM (SELECT DISTINCT przydzial_myszy + NVL(myszy_extra, 0) z FROM Kocury ORDER BY z DESC)
    WHERE ROWNUM <= &n)
ORDER BY 2 DESC;

PROMPT ZAD. 6c
SELECT k.pseudo "PSEUDO", k.przydzial_myszy + NVL(k.myszy_extra, 0) "ZJADA"
FROM Kocury k
LEFT JOIN Kocury m ON m.przydzial_myszy + NVL(m.myszy_extra, 0) > k.przydzial_myszy + NVL(k.myszy_extra, 0)
GROUP BY k.pseudo, k.przydzial_myszy, k.myszy_extra
HAVING COUNT(DISTINCT m.przydzial_myszy + NVL(m.myszy_extra, 0)) < &n
ORDER BY 2 DESC;

PROMPT ZAD. 6d
SELECT pseudo "PSEUDO", zjada "ZJADA"
FROM (SELECT pseudo, przydzial_myszy + NVL(myszy_extra, 0) zjada,
             DENSE_RANK() OVER (ORDER BY przydzial_myszy + NVL(myszy_extra, 0) DESC) miejsce
      FROM Kocury)
WHERE miejsce <= &n
ORDER BY zjada DESC;

PROMPT ZAD. 7
CREATE OR REPLACE VIEW v_bandy_funkcje AS
SELECT b.nazwa,
       SUM(DECODE(k.funkcja, 'SZEFUNIO', k.przydzial_myszy + NVL(k.myszy_extra, 0))) szefunio,
       SUM(DECODE(k.funkcja, 'BANDZIOR', k.przydzial_myszy + NVL(k.myszy_extra, 0))) bandzior,
       SUM(DECODE(k.funkcja, 'LOWCZY', k.przydzial_myszy + NVL(k.myszy_extra, 0))) lowczy,
       SUM(DECODE(k.funkcja, 'LAPACZ', k.przydzial_myszy + NVL(k.myszy_extra, 0))) lapacz,
       SUM(DECODE(k.funkcja, 'KOT', k.przydzial_myszy + NVL(k.myszy_extra, 0))) kot,
       SUM(DECODE(k.funkcja, 'MILUSIA', k.przydzial_myszy + NVL(k.myszy_extra, 0))) milusia,
       SUM(DECODE(k.funkcja, 'DZIELCZY', k.przydzial_myszy + NVL(k.myszy_extra, 0))) dzielczy,
       SUM(DECODE(k.funkcja, 'HONOROWA', k.przydzial_myszy + NVL(k.myszy_extra, 0))) honorowa
FROM Bandy b
LEFT JOIN Kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa;

SELECT * FROM v_bandy_funkcje ORDER BY nazwa;

PROMPT ZAD. 8
SELECT nazwa "NAZWA", funkcja "FUNKCJA", zjada "ZJADA"
FROM v_bandy_funkcje
UNPIVOT (zjada FOR funkcja IN (szefunio AS 'SZEFUNIO', bandzior AS 'BANDZIOR', lowczy AS 'LOWCZY',
                               lapacz AS 'LAPACZ', kot AS 'KOT', milusia AS 'MILUSIA',
                               dzielczy AS 'DZIELCZY', honorowa AS 'HONOROWA'))
ORDER BY 1, 2;

PROMPT ZAD. 8 - z wartosciami NULL
SELECT COUNT(*) "LICZBA WIERSZY"
FROM v_bandy_funkcje
UNPIVOT INCLUDE NULLS (zjada FOR funkcja IN (szefunio AS 'SZEFUNIO', bandzior AS 'BANDZIOR', lowczy AS 'LOWCZY',
                                             lapacz AS 'LAPACZ', kot AS 'KOT', milusia AS 'MILUSIA',
                                             dzielczy AS 'DZIELCZY', honorowa AS 'HONOROWA'));

PROMPT ZAD. 9
-- v_bandy_funkcje nie jest modyfikowalna: GROUP BY i SUM sprawiaja, ze wiersz widoku nie odpowiada jednemu wierszowi tabeli;
-- v_szefostwo jest: jedna tabela, bez agregacji i DISTINCT, kazdy wiersz widoku to dokladnie jeden kot
CREATE OR REPLACE VIEW v_szefostwo AS
SELECT pseudo, imie, plec, funkcja, szef, w_stadku_od, przydzial_myszy, myszy_extra, nr_bandy
FROM Kocury
WHERE nr_bandy = 1
WITH CHECK OPTION;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od FROM v_szefostwo ORDER BY pseudo;

SET TRANSACTION READ WRITE;
UPDATE v_szefostwo SET przydzial_myszy = 120 WHERE pseudo = 'TYGRYS';
INSERT INTO v_szefostwo (pseudo, imie, plec, funkcja, szef, w_stadku_od, przydzial_myszy, nr_bandy)
VALUES ('FELUS', 'FELIKS', 'D', 'KOT', 'TYGRYS', DATE '2012-02-02', 45, 1);
DELETE FROM v_szefostwo WHERE pseudo = 'LOLA';
SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od FROM v_szefostwo ORDER BY pseudo;
ROLLBACK;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od FROM v_szefostwo ORDER BY pseudo;

PROMPT ZAD. 9 - WITH CHECK OPTION
-- odrzucone zostaje tylko to polecenie, transakcja trwa dalej (TYGRYS ma 120 az do ROLLBACK)
SET TRANSACTION READ WRITE;
UPDATE v_szefostwo SET przydzial_myszy = 120 WHERE pseudo = 'TYGRYS';
UPDATE v_szefostwo SET nr_bandy = 2 WHERE pseudo = 'BOLEK';
SELECT pseudo, przydzial_myszy FROM v_szefostwo WHERE pseudo = 'TYGRYS';
ROLLBACK;

PROMPT ZAD. 10
SELECT CASE WHEN GROUPING(b.nazwa) = 1 THEN 'CALE STADO' ELSE b.nazwa END "NAZWA_BANDY",
       CASE WHEN GROUPING(k.funkcja) = 1 THEN 'WSZYSTKIE' ELSE k.funkcja END "FUNKCJA",
       SUM(k.przydzial_myszy + NVL(k.myszy_extra, 0)) "ZJADA",
       GROUPING(b.nazwa) "GR_BANDY", GROUPING(k.funkcja) "GR_FUNKCJI"
FROM Kocury k
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
GROUP BY ROLLUP (b.nazwa, k.funkcja)
ORDER BY GROUPING(b.nazwa), b.nazwa, GROUPING(k.funkcja), k.funkcja;

PROMPT ZAD. 11
SELECT b.nazwa "NAZWA", NVL(LISTAGG(k.pseudo, ', ') WITHIN GROUP (ORDER BY k.pseudo), 'BRAK') "SKLAD"
FROM Bandy b
LEFT JOIN Kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa
ORDER BY b.nazwa;

PROMPT ZAD. 12 - NTILE
SELECT NTILE(4) OVER (ORDER BY przydzial_myszy + NVL(myszy_extra, 0) DESC, pseudo) "KWARTYL",
       pseudo "PSEUDO", przydzial_myszy + NVL(myszy_extra, 0) "ZJADA"
FROM Kocury
ORDER BY 3 DESC, 2;

PROMPT ZAD. 12 - PERCENT_RANK
-- LEAST, bo ostatni kot ma PERCENT_RANK = 1 i wypadlby do 5. kwartyla
SELECT LEAST(FLOOR(PERCENT_RANK() OVER (ORDER BY przydzial_myszy + NVL(myszy_extra, 0) DESC) * 4) + 1, 4) "KWARTYL",
       pseudo "PSEUDO", przydzial_myszy + NVL(myszy_extra, 0) "ZJADA"
FROM Kocury
ORDER BY 3 DESC, 2;

PROMPT ZAD. 13
SELECT w.imie_wroga "IMIE_WROGA", w.gatunek "GATUNEK",
       MAX(DECODE(k.plec, 'M', 'T')) "Z_KOCURAMI",
       MAX(DECODE(k.plec, 'D', 'T')) "Z_KOTKAMI"
FROM Wrogowie_kocurow wk
JOIN Kocury k ON k.pseudo = wk.pseudo
JOIN Wrogowie w ON w.imie_wroga = wk.imie_wroga
GROUP BY w.imie_wroga, w.gatunek
ORDER BY 1;

PROMPT ZAD. 13 - wrogowie wspolni
SELECT wk.imie_wroga "IMIE_WROGA" FROM Wrogowie_kocurow wk JOIN Kocury k ON k.pseudo = wk.pseudo WHERE k.plec = 'M'
INTERSECT
SELECT wk.imie_wroga FROM Wrogowie_kocurow wk JOIN Kocury k ON k.pseudo = wk.pseudo WHERE k.plec = 'D'
ORDER BY 1;

EXIT
