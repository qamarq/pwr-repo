SET LINESIZE 200
SET PAGESIZE 100
SET TAB OFF
SET FEEDBACK OFF
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';
COLUMN "ROK" FORMAT A16
COLUMN " " FORMAT A50
COLUMN "WSTAPIL DO STADKA" FORMAT A17
COLUMN "Do przeczolgania" FORMAT A16
COLUMN "SREDNIA BANDY" FORMAT A13

PROMPT ZAD. 1
-- left join z warunkiem na bande w ON, zeby zostaly funkcje kotow spoza obu band (DZIELCZY)
SELECT k.funkcja "FUNKCJA",
       SUM(DECODE(b.nazwa, 'CZARNI RYCERZE', k.przydzial_myszy + NVL(k.myszy_extra, 0))) "Banda CZARNI RYCERZE",
       SUM(DECODE(b.nazwa, 'BIALI LOWCY', k.przydzial_myszy + NVL(k.myszy_extra, 0))) "Banda BIALI LOWCY"
FROM Kocury k
LEFT JOIN Bandy b ON b.nr_bandy = k.nr_bandy AND b.nazwa IN ('BIALI LOWCY', 'CZARNI RYCERZE')
WHERE k.funkcja <> 'SZEFUNIO'
GROUP BY k.funkcja
ORDER BY k.funkcja;

PROMPT ZAD. 2
SELECT k.funkcja "FUNKCJA", k.plec "P",
       SUM(DECODE(b.nazwa, 'CZARNI RYCERZE', k.przydzial_myszy + NVL(k.myszy_extra, 0))) "Banda CZARNI RYCERZE",
       SUM(DECODE(b.nazwa, 'CZARNI RYCERZE', 1)) "Ile",
       SUM(DECODE(b.nazwa, 'BIALI LOWCY', k.przydzial_myszy + NVL(k.myszy_extra, 0))) "Banda BIALI LOWCY",
       SUM(DECODE(b.nazwa, 'BIALI LOWCY', 1)) "Ile"
FROM Kocury k
LEFT JOIN Bandy b ON b.nr_bandy = k.nr_bandy AND b.nazwa IN ('BIALI LOWCY', 'CZARNI RYCERZE')
WHERE k.funkcja <> 'SZEFUNIO'
GROUP BY k.funkcja, k.plec
ORDER BY k.funkcja, k.plec;

PROMPT ZAD. 3
SELECT f.funkcja "FUNKCJA", COUNT(k.pseudo) "KOTY",
       NVL(SUM(k.przydzial_myszy + NVL(k.myszy_extra, 0)), 0) "RAZEM",
       ROUND(AVG(k.przydzial_myszy + NVL(k.myszy_extra, 0)), 4) "SREDNIA"
FROM Funkcje f
LEFT JOIN Kocury k ON k.funkcja = f.funkcja
GROUP BY f.funkcja
ORDER BY f.funkcja;

PROMPT ZAD. 3a
-- COUNT(*) liczy wiersz z NULL-ami dodany przez left join (HONOROWA = 1), SUM z samych NULL daje NULL
SELECT f.funkcja "FUNKCJA", COUNT(*) "KOTY",
       SUM(k.przydzial_myszy + NVL(k.myszy_extra, 0)) "RAZEM",
       ROUND(AVG(k.przydzial_myszy + NVL(k.myszy_extra, 0)), 4) "SREDNIA"
FROM Funkcje f
LEFT JOIN Kocury k ON k.funkcja = f.funkcja
GROUP BY f.funkcja
ORDER BY f.funkcja;


PROMPT ZAD. 4
SELECT k.imie "IMIE", k.w_stadku_od "POLUJE OD"
FROM Kocury k
JOIN Kocury j ON j.imie = 'JACEK' AND k.w_stadku_od < j.w_stadku_od
ORDER BY k.w_stadku_od DESC;

PROMPT ZAD. 5
-- remis o 2. miejsce (DAMA i MAN po 51) rozstrzyga alfabet pseudonimu, wiec zawsze max 2 koty
SELECT nr_bandy "NR_BANDY", nazwa "NAZWA", pseudo "PSEUDO", zjada "ZJADA"
FROM (
    SELECT b.nr_bandy, b.nazwa, k.pseudo, k.przydzial_myszy + NVL(k.myszy_extra, 0) zjada,
           ROW_NUMBER() OVER (PARTITION BY b.nr_bandy
                              ORDER BY k.przydzial_myszy + NVL(k.myszy_extra, 0) DESC NULLS LAST, k.pseudo) nr
    FROM Bandy b
    LEFT JOIN Kocury k ON k.nr_bandy = b.nr_bandy
)
WHERE nr <= 2
ORDER BY nr_bandy, zjada DESC;

PROMPT ZAD. 6
SELECT funkcja "FUNKCJA", pseudo "PSEUDO", zjada "ZJADA",
       CASE WHEN zjada IS NULL THEN NULL
            WHEN zjada > max_myszy THEN 'POWYZEJ WIDELEK'
            WHEN zjada < min_myszy THEN 'PONIZEJ WIDELEK'
            ELSE 'W WIDELKACH' END "OCENA"
FROM (
    SELECT f.funkcja, f.min_myszy, f.max_myszy, k.pseudo,
           k.przydzial_myszy + NVL(k.myszy_extra, 0) zjada,
           RANK() OVER (PARTITION BY f.funkcja
                        ORDER BY k.przydzial_myszy + NVL(k.myszy_extra, 0) DESC NULLS LAST) nr
    FROM Funkcje f
    LEFT JOIN Kocury k ON k.funkcja = f.funkcja
)
WHERE nr = 1
ORDER BY funkcja;

PROMPT ZAD. 7
SELECT TO_CHAR(EXTRACT(YEAR FROM w_stadku_od)) "ROK", COUNT(*) "LICZBA WSTAPIEN"
FROM Kocury
GROUP BY EXTRACT(YEAR FROM w_stadku_od)
HAVING COUNT(*) = (SELECT MAX(COUNT(*)) FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)
                   HAVING COUNT(*) <= (SELECT AVG(COUNT(*)) FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)))
    OR COUNT(*) = (SELECT MIN(COUNT(*)) FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)
                   HAVING COUNT(*) >= (SELECT AVG(COUNT(*)) FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)))
UNION ALL
SELECT 'Srednia', ROUND(AVG(COUNT(*)), 7)
FROM Kocury
GROUP BY EXTRACT(YEAR FROM w_stadku_od)
ORDER BY 2, 1;

PROMPT ZAD. 8
(SELECT imie "IMIE", w_stadku_od "WSTAPIL DO STADKA", ' ' " "
 FROM Kocury
 MINUS
 SELECT k.imie, k.w_stadku_od, ' '
 FROM Kocury k
 WHERE k.w_stadku_od = (SELECT MIN(w_stadku_od) FROM Kocury WHERE nr_bandy = k.nr_bandy)
    OR k.w_stadku_od = (SELECT MAX(w_stadku_od) FROM Kocury WHERE nr_bandy = k.nr_bandy))
UNION ALL
SELECT k.imie, k.w_stadku_od, '<--- NAJSTARSZY STAZEM W BANDZIE ' || b.nazwa
FROM Kocury k JOIN Bandy b ON b.nr_bandy = k.nr_bandy
WHERE k.w_stadku_od = (SELECT MIN(w_stadku_od) FROM Kocury WHERE nr_bandy = k.nr_bandy)
UNION ALL
SELECT k.imie, k.w_stadku_od, '<--- NAJMLODSZY STAZEM W BANDZIE ' || b.nazwa
FROM Kocury k JOIN Bandy b ON b.nr_bandy = k.nr_bandy
WHERE k.w_stadku_od = (SELECT MAX(w_stadku_od) FROM Kocury WHERE nr_bandy = k.nr_bandy)
ORDER BY 1;

PROMPT ZAD. 9
SELECT k.pseudo "Do przeczolgania", b.nazwa "Nazwa bandy"
FROM Kocury k
JOIN Funkcje f ON f.funkcja = k.funkcja
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
WHERE NOT EXISTS (SELECT 1 FROM Kocury p WHERE p.szef = k.pseudo)
  AND EXISTS (SELECT 1 FROM Wrogowie_kocurow wk WHERE wk.pseudo = k.pseudo)
  AND k.przydzial_myszy >= f.min_myszy + (f.max_myszy - f.min_myszy) / 3
ORDER BY b.nazwa, k.pseudo;

PROMPT ZAD. 10
SELECT funkcja "Funkcja", ROUND(AVG(przydzial_myszy + NVL(myszy_extra, 0))) "Srednio najw. i najm. myszy"
FROM Kocury
WHERE funkcja <> 'SZEFUNIO'
GROUP BY funkcja
HAVING AVG(przydzial_myszy + NVL(myszy_extra, 0)) IN (
    (SELECT MAX(AVG(przydzial_myszy + NVL(myszy_extra, 0))) FROM Kocury WHERE funkcja <> 'SZEFUNIO' GROUP BY funkcja),
    (SELECT MIN(AVG(przydzial_myszy + NVL(myszy_extra, 0))) FROM Kocury WHERE funkcja <> 'SZEFUNIO' GROUP BY funkcja))
ORDER BY 2;

PROMPT ZAD. 11a
SELECT k.imie "IMIE", k.przydzial_myszy + NVL(k.myszy_extra, 0) "ZJADA", k.nr_bandy "NR BANDY",
       TO_CHAR(AVG(m.przydzial_myszy + NVL(m.myszy_extra, 0)), '99990.00') "SREDNIA BANDY"
FROM Kocury k
JOIN Kocury m ON m.nr_bandy = k.nr_bandy
WHERE k.plec = 'M'
GROUP BY k.pseudo, k.imie, k.przydzial_myszy, k.myszy_extra, k.nr_bandy
HAVING k.przydzial_myszy + NVL(k.myszy_extra, 0) <= AVG(m.przydzial_myszy + NVL(m.myszy_extra, 0))
ORDER BY k.nr_bandy DESC;

PROMPT ZAD. 11b
SELECT k.imie "IMIE", k.przydzial_myszy + NVL(k.myszy_extra, 0) "ZJADA", k.nr_bandy "NR BANDY",
       TO_CHAR(s.srednia, '99990.00') "SREDNIA BANDY"
FROM Kocury k
JOIN (SELECT nr_bandy, AVG(przydzial_myszy + NVL(myszy_extra, 0)) srednia
      FROM Kocury GROUP BY nr_bandy) s ON s.nr_bandy = k.nr_bandy
WHERE k.plec = 'M' AND k.przydzial_myszy + NVL(k.myszy_extra, 0) <= s.srednia
ORDER BY k.nr_bandy DESC;

PROMPT ZAD. 11c
SELECT k.imie "IMIE", k.przydzial_myszy + NVL(k.myszy_extra, 0) "ZJADA", k.nr_bandy "NR BANDY",
       TO_CHAR((SELECT AVG(m.przydzial_myszy + NVL(m.myszy_extra, 0)) FROM Kocury m
                WHERE m.nr_bandy = k.nr_bandy), '99990.00') "SREDNIA BANDY"
FROM Kocury k
WHERE k.plec = 'M'
  AND k.przydzial_myszy + NVL(k.myszy_extra, 0) <= (SELECT AVG(m.przydzial_myszy + NVL(m.myszy_extra, 0))
                                                    FROM Kocury m WHERE m.nr_bandy = k.nr_bandy)
ORDER BY k.nr_bandy DESC;

BREAK ON "NAZWA BANDY"

PROMPT ZAD. 12a
SELECT b.nazwa "NAZWA BANDY", DECODE(k.plec, 'D', 'Kotka', 'Kocor') "PLEC", COUNT(*) "ILE",
       SUM(DECODE(k.funkcja, 'SZEFUNIO', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "SZEFUNIO",
       SUM(DECODE(k.funkcja, 'BANDZIOR', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "BANDZIOR",
       SUM(DECODE(k.funkcja, 'LOWCZY', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "LOWCZY",
       SUM(DECODE(k.funkcja, 'LAPACZ', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "LAPACZ",
       SUM(DECODE(k.funkcja, 'KOT', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "KOT",
       SUM(DECODE(k.funkcja, 'MILUSIA', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "MILUSIA",
       SUM(DECODE(k.funkcja, 'DZIELCZY', k.przydzial_myszy + NVL(k.myszy_extra, 0), 0)) "DZIELCZY",
       SUM(k.przydzial_myszy + NVL(k.myszy_extra, 0)) "SUMA"
FROM Kocury k
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
GROUP BY b.nazwa, k.plec
ORDER BY b.nazwa, k.plec;

PROMPT ZAD. 12b
-- ile i suma sa stale w grupie (banda, plec), wiec PIVOT grupuje po nich bez zmian
SELECT nazwa "NAZWA BANDY", DECODE(plec, 'D', 'Kotka', 'Kocor') "PLEC", ile "ILE",
       NVL(szefunio, 0) "SZEFUNIO", NVL(bandzior, 0) "BANDZIOR", NVL(lowczy, 0) "LOWCZY",
       NVL(lapacz, 0) "LAPACZ", NVL(kot, 0) "KOT", NVL(milusia, 0) "MILUSIA",
       NVL(dzielczy, 0) "DZIELCZY", suma "SUMA"
FROM (
    SELECT b.nazwa, k.plec, k.funkcja, k.przydzial_myszy + NVL(k.myszy_extra, 0) zjada,
           COUNT(*) OVER (PARTITION BY b.nazwa, k.plec) ile,
           SUM(k.przydzial_myszy + NVL(k.myszy_extra, 0)) OVER (PARTITION BY b.nazwa, k.plec) suma
    FROM Kocury k
    JOIN Bandy b ON b.nr_bandy = k.nr_bandy
)
PIVOT (
    SUM(zjada) FOR funkcja IN ('SZEFUNIO' szefunio, 'BANDZIOR' bandzior, 'LOWCZY' lowczy, 'LAPACZ' lapacz,
                               'KOT' kot, 'MILUSIA' milusia, 'DZIELCZY' dzielczy)
)
-- "PLEC" w ORDER BY to juz alias (Kotka/Kocor), stad DESC
ORDER BY nazwa, "PLEC" DESC;

EXIT
