SET DateStyle = 'ISO';

\echo ZAD. 1
WITH kotki AS (
    SELECT pseudo FROM Kocury WHERE plec = 'D'
), zadziorne AS (
    SELECT DISTINCT wk.pseudo
    FROM Wrogowie_kocurow wk
    JOIN Wrogowie w ON w.imie_wroga = wk.imie_wroga
    WHERE w.stopien_wrogosci > 5
)
SELECT k.pseudo "Zadziorne kotki"
FROM kotki k
JOIN zadziorne z ON z.pseudo = k.pseudo;

\echo ZAD. 2
-- plec filtrowana dopiero po rekurencji, bo kocur moze byc pod kotka (ZOMBI -> KURKA -> ZERO)
WITH RECURSIVE h AS (
    SELECT pseudo, funkcja, nr_bandy, plec, 1 poziom, ARRAY[pseudo::text] sciezka
    FROM Kocury
    WHERE funkcja = 'BANDZIOR' AND plec = 'M'
    UNION ALL
    SELECT k.pseudo, k.funkcja, k.nr_bandy, k.plec, h.poziom + 1, h.sciezka || k.pseudo::text
    FROM Kocury k
    JOIN h ON k.szef = h.pseudo
)
SELECT poziom "Poziom", pseudo "Pseudonim", funkcja "Funkcja", nr_bandy "Nr bandy"
FROM h
WHERE plec = 'M'
ORDER BY sciezka;

\echo ZAD. 3
WITH RECURSIVE h AS (
    SELECT pseudo, imie, szef, funkcja, 0 poziom, ARRAY[pseudo::text] sciezka
    FROM Kocury
    WHERE szef IS NULL AND myszy_extra IS NOT NULL
    UNION ALL
    SELECT k.pseudo, k.imie, k.szef, k.funkcja, h.poziom + 1, h.sciezka || k.pseudo::text
    FROM Kocury k
    JOIN h ON k.szef = h.pseudo
    WHERE k.myszy_extra IS NOT NULL
)
SELECT RPAD(REPEAT('===>', poziom) || poziom, 16) || imie "Hierarchia",
       COALESCE(szef, 'Sam sobie panem') "Pseudo szefa", funkcja "Funkcja"
FROM h
ORDER BY sciezka;

\echo ZAD. 4
SELECT k.pseudo "Pseudonim", b.nazwa "Nazwa bandy"
FROM Kocury k
JOIN Funkcje f ON f.funkcja = k.funkcja
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
WHERE NOT EXISTS (SELECT 1 FROM Kocury p WHERE p.szef = k.pseudo)
  AND EXISTS (SELECT 1 FROM Wrogowie_kocurow wk WHERE wk.pseudo = k.pseudo)
  AND k.przydzial_myszy >= f.min_myszy + (f.max_myszy - f.min_myszy) / 3.0
ORDER BY b.nazwa, k.pseudo;

\echo ZAD. 5
CREATE TEMP VIEW v_bandy_statystyki AS
SELECT b.nazwa nazwa_bandy, ROUND(AVG(k.przydzial_myszy), 2) sre_spoz,
       MAX(k.przydzial_myszy) max_spoz, MIN(k.przydzial_myszy) min_spoz,
       COUNT(*) koty, COUNT(k.myszy_extra) koty_z_dod
FROM Bandy b
JOIN Kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa;

SELECT * FROM v_bandy_statystyki;

\prompt 'Podaj pseudonim: ' pseudo
SELECT k.pseudo "PSEUDONIM", k.imie "IMIE", k.funkcja "FUNKCJA", k.przydzial_myszy "ZJADA",
       'OD ' || v.min_spoz || ' DO ' || v.max_spoz "GRANICE SPOZYCIA", k.w_stadku_od "LOWI OD"
FROM Kocury k
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
JOIN v_bandy_statystyki v ON v.nazwa_bandy = b.nazwa
WHERE k.pseudo = UPPER(:'pseudo');

\echo ZAD. 6
-- miejsce = liczba roznych wiekszych spozyc + 1, wiec remisy zajmuja to samo miejsce
\prompt 'Prosze podac wartosc dla n: ' n

\echo ZAD. 6a
SELECT k.pseudo "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "ZJADA"
FROM Kocury k
WHERE (SELECT COUNT(DISTINCT m.przydzial_myszy + COALESCE(m.myszy_extra, 0)) FROM Kocury m
       WHERE m.przydzial_myszy + COALESCE(m.myszy_extra, 0) > k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) < :n
ORDER BY 2 DESC;

\echo ZAD. 6b
-- PostgreSQL nie ma ROWNUM, jego odpowiednikiem jest LIMIT
SELECT pseudo "PSEUDO", przydzial_myszy + COALESCE(myszy_extra, 0) "ZJADA"
FROM Kocury
WHERE przydzial_myszy + COALESCE(myszy_extra, 0) >= (
    SELECT MIN(z) FROM (SELECT DISTINCT przydzial_myszy + COALESCE(myszy_extra, 0) z FROM Kocury
                        ORDER BY z DESC LIMIT :n) t)
ORDER BY 2 DESC;

\echo ZAD. 6c
SELECT k.pseudo "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "ZJADA"
FROM Kocury k
LEFT JOIN Kocury m ON m.przydzial_myszy + COALESCE(m.myszy_extra, 0) > k.przydzial_myszy + COALESCE(k.myszy_extra, 0)
GROUP BY k.pseudo, k.przydzial_myszy, k.myszy_extra
HAVING COUNT(DISTINCT m.przydzial_myszy + COALESCE(m.myszy_extra, 0)) < :n
ORDER BY 2 DESC;

\echo ZAD. 6d
SELECT pseudo "PSEUDO", zjada "ZJADA"
FROM (SELECT pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) zjada,
             DENSE_RANK() OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC) miejsce
      FROM Kocury) t
WHERE miejsce <= :n
ORDER BY zjada DESC;

\echo ZAD. 7
CREATE TEMP VIEW v_bandy_funkcje AS
SELECT b.nazwa,
       SUM(CASE WHEN k.funkcja = 'SZEFUNIO' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) szefunio,
       SUM(CASE WHEN k.funkcja = 'BANDZIOR' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) bandzior,
       SUM(CASE WHEN k.funkcja = 'LOWCZY' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) lowczy,
       SUM(CASE WHEN k.funkcja = 'LAPACZ' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) lapacz,
       SUM(CASE WHEN k.funkcja = 'KOT' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) kot,
       SUM(CASE WHEN k.funkcja = 'MILUSIA' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) milusia,
       SUM(CASE WHEN k.funkcja = 'DZIELCZY' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) dzielczy,
       SUM(CASE WHEN k.funkcja = 'HONOROWA' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) honorowa
FROM Bandy b
LEFT JOIN Kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa;

SELECT * FROM v_bandy_funkcje ORDER BY nazwa;

\echo ZAD. 8
SELECT v.nazwa "NAZWA", u.funkcja "FUNKCJA", u.zjada "ZJADA"
FROM v_bandy_funkcje v
CROSS JOIN LATERAL (VALUES ('SZEFUNIO', v.szefunio), ('BANDZIOR', v.bandzior), ('LOWCZY', v.lowczy),
                           ('LAPACZ', v.lapacz), ('KOT', v.kot), ('MILUSIA', v.milusia),
                           ('DZIELCZY', v.dzielczy), ('HONOROWA', v.honorowa)) u(funkcja, zjada)
WHERE u.zjada IS NOT NULL
ORDER BY 1, 2;

\echo ZAD. 8 - z wartosciami NULL
SELECT COUNT(*) "LICZBA WIERSZY"
FROM v_bandy_funkcje v
CROSS JOIN LATERAL (VALUES ('SZEFUNIO', v.szefunio), ('BANDZIOR', v.bandzior), ('LOWCZY', v.lowczy),
                           ('LAPACZ', v.lapacz), ('KOT', v.kot), ('MILUSIA', v.milusia),
                           ('DZIELCZY', v.dzielczy), ('HONOROWA', v.honorowa)) u(funkcja, zjada);

\echo ZAD. 9
-- v_bandy_funkcje nie jest modyfikowalna: GROUP BY i SUM sprawiaja, ze wiersz widoku nie odpowiada jednemu wierszowi tabeli;
-- v_szefostwo jest: jedna tabela, bez agregacji i DISTINCT, kazdy wiersz widoku to dokladnie jeden kot
CREATE TEMP VIEW v_szefostwo AS
SELECT pseudo, imie, plec, funkcja, szef, w_stadku_od, przydzial_myszy, myszy_extra, nr_bandy
FROM Kocury
WHERE nr_bandy = 1
WITH CHECK OPTION;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od FROM v_szefostwo ORDER BY pseudo;

BEGIN;
UPDATE v_szefostwo SET przydzial_myszy = 120 WHERE pseudo = 'TYGRYS';
INSERT INTO v_szefostwo (pseudo, imie, plec, funkcja, szef, w_stadku_od, przydzial_myszy, nr_bandy)
VALUES ('FELUS', 'FELIKS', 'D', 'KOT', 'TYGRYS', '2012-02-02', 45, 1);
DELETE FROM v_szefostwo WHERE pseudo = 'LOLA';
SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od FROM v_szefostwo ORDER BY pseudo;
ROLLBACK;

SELECT pseudo, imie, funkcja, przydzial_myszy, myszy_extra, w_stadku_od FROM v_szefostwo ORDER BY pseudo;

\echo ZAD. 9 - WITH CHECK OPTION
-- po bledzie transakcja jest przerwana, kolejne polecenie tez dostaje blad, zostaje tylko ROLLBACK
BEGIN;
UPDATE v_szefostwo SET nr_bandy = 2 WHERE pseudo = 'BOLEK';
SELECT pseudo FROM v_szefostwo;
ROLLBACK;

\echo ZAD. 10
SELECT CASE WHEN GROUPING(b.nazwa) = 1 THEN 'CALE STADO' ELSE b.nazwa END "NAZWA_BANDY",
       CASE WHEN GROUPING(k.funkcja) = 1 THEN 'WSZYSTKIE' ELSE k.funkcja END "FUNKCJA",
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) "ZJADA",
       GROUPING(b.nazwa) "GR_BANDY", GROUPING(k.funkcja) "GR_FUNKCJI"
FROM Kocury k
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
GROUP BY ROLLUP (b.nazwa, k.funkcja)
ORDER BY GROUPING(b.nazwa), b.nazwa, GROUPING(k.funkcja), k.funkcja;

\echo ZAD. 11
SELECT b.nazwa "NAZWA", COALESCE(STRING_AGG(k.pseudo, ', ' ORDER BY k.pseudo), 'BRAK') "SKLAD"
FROM Bandy b
LEFT JOIN Kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa
ORDER BY b.nazwa;

\echo ZAD. 12 - NTILE
SELECT NTILE(4) OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC, pseudo) "KWARTYL",
       pseudo "PSEUDO", przydzial_myszy + COALESCE(myszy_extra, 0) "ZJADA"
FROM Kocury
ORDER BY 3 DESC, 2;

\echo ZAD. 12 - PERCENT_RANK
-- LEAST, bo ostatni kot ma PERCENT_RANK = 1 i wypadlby do 5. kwartyla
SELECT LEAST(FLOOR(PERCENT_RANK() OVER (ORDER BY przydzial_myszy + COALESCE(myszy_extra, 0) DESC) * 4) + 1, 4) "KWARTYL",
       pseudo "PSEUDO", przydzial_myszy + COALESCE(myszy_extra, 0) "ZJADA"
FROM Kocury
ORDER BY 3 DESC, 2;

\echo ZAD. 13
SELECT w.imie_wroga "IMIE_WROGA", w.gatunek "GATUNEK",
       MAX(CASE WHEN k.plec = 'M' THEN 'T' END) "Z_KOCURAMI",
       MAX(CASE WHEN k.plec = 'D' THEN 'T' END) "Z_KOTKAMI"
FROM Wrogowie_kocurow wk
JOIN Kocury k ON k.pseudo = wk.pseudo
JOIN Wrogowie w ON w.imie_wroga = wk.imie_wroga
GROUP BY w.imie_wroga, w.gatunek
ORDER BY 1;

\echo ZAD. 13 - wrogowie wspolni
SELECT wk.imie_wroga "IMIE_WROGA" FROM Wrogowie_kocurow wk JOIN Kocury k ON k.pseudo = wk.pseudo WHERE k.plec = 'M'
INTERSECT
SELECT wk.imie_wroga FROM Wrogowie_kocurow wk JOIN Kocury k ON k.pseudo = wk.pseudo WHERE k.plec = 'D'
ORDER BY 1;

\echo ZAD. 14a
SELECT EXTRACT(YEAR FROM k.w_stadku_od) || ' H' || CASE WHEN EXTRACT(MONTH FROM k.w_stadku_od) <= 6 THEN 1 ELSE 2 END "POLROCZE",
       k.pseudo "PSEUDO", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "ZJADA"
FROM Kocury k
WHERE (SELECT COUNT(*) FROM Kocury m
       WHERE EXTRACT(YEAR FROM m.w_stadku_od) = EXTRACT(YEAR FROM k.w_stadku_od)
         AND (EXTRACT(MONTH FROM m.w_stadku_od) <= 6) = (EXTRACT(MONTH FROM k.w_stadku_od) <= 6)
         AND m.przydzial_myszy + COALESCE(m.myszy_extra, 0) > k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) < 2
ORDER BY 1, 3 DESC;

\echo ZAD. 14b
WITH k AS (
    SELECT EXTRACT(YEAR FROM w_stadku_od) || ' H' || CASE WHEN EXTRACT(MONTH FROM w_stadku_od) <= 6 THEN 1 ELSE 2 END polrocze,
           pseudo, przydzial_myszy + COALESCE(myszy_extra, 0) zjada
    FROM Kocury
), r AS (
    SELECT polrocze, pseudo, zjada, RANK() OVER (PARTITION BY polrocze ORDER BY zjada DESC) miejsce
    FROM k
)
SELECT polrocze "POLROCZE", pseudo "PSEUDO", zjada "ZJADA"
FROM r
WHERE miejsce <= 2
ORDER BY 1, 3 DESC;

\echo ZAD. 15
SELECT nr_bandy "NR_BANDY", TO_CHAR(w_stadku_od, 'YYYY "Q"Q') "KWARTAL", pseudo "PSEUDO", w_stadku_od "W_STADKU_OD",
       przydzial_myszy + COALESCE(myszy_extra, 0) "ZJADA",
       SUM(przydzial_myszy + COALESCE(myszy_extra, 0))
           OVER (PARTITION BY nr_bandy, DATE_TRUNC('quarter', w_stadku_od) ORDER BY w_stadku_od) "NARASTAJACO"
FROM Kocury
ORDER BY nr_bandy, w_stadku_od;

\echo ZAD. 16
SELECT funkcja "FUNKCJA", pseudo "PSEUDO", w_stadku_od "W_STADKU_OD",
       przydzial_myszy + COALESCE(myszy_extra, 0) "ZJADA",
       ROUND(AVG(przydzial_myszy + COALESCE(myszy_extra, 0))
           OVER (PARTITION BY funkcja ORDER BY w_stadku_od
                 RANGE BETWEEN INTERVAL '365 days' PRECEDING AND CURRENT ROW), 2) "SREDNIA_365"
FROM Kocury
ORDER BY funkcja, w_stadku_od;
