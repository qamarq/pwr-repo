SET DateStyle = 'ISO';
CREATE EXTENSION IF NOT EXISTS tablefunc;

\echo ZAD. 1
-- left join z warunkiem na bande w ON, zeby zostaly funkcje kotow spoza obu band (DZIELCZY)
SELECT k.funkcja "FUNKCJA",
       SUM(CASE WHEN b.nazwa = 'CZARNI RYCERZE' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) "Banda CZARNI RYCERZE",
       SUM(CASE WHEN b.nazwa = 'BIALI LOWCY' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) "Banda BIALI LOWCY"
FROM Kocury k
LEFT JOIN Bandy b ON b.nr_bandy = k.nr_bandy AND b.nazwa IN ('BIALI LOWCY', 'CZARNI RYCERZE')
WHERE k.funkcja <> 'SZEFUNIO'
GROUP BY k.funkcja
ORDER BY k.funkcja;

\echo ZAD. 2
SELECT k.funkcja "FUNKCJA", k.plec "P",
       SUM(CASE WHEN b.nazwa = 'CZARNI RYCERZE' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) "Banda CZARNI RYCERZE",
       SUM(CASE WHEN b.nazwa = 'CZARNI RYCERZE' THEN 1 END) "Ile",
       SUM(CASE WHEN b.nazwa = 'BIALI LOWCY' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) END) "Banda BIALI LOWCY",
       SUM(CASE WHEN b.nazwa = 'BIALI LOWCY' THEN 1 END) "Ile"
FROM Kocury k
LEFT JOIN Bandy b ON b.nr_bandy = k.nr_bandy AND b.nazwa IN ('BIALI LOWCY', 'CZARNI RYCERZE')
WHERE k.funkcja <> 'SZEFUNIO'
GROUP BY k.funkcja, k.plec
ORDER BY k.funkcja, k.plec;

\echo ZAD. 3
SELECT f.funkcja "FUNKCJA", COUNT(k.pseudo) "KOTY",
       COALESCE(SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)), 0) "RAZEM",
       ROUND(AVG(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)), 4) "SREDNIA"
FROM Funkcje f
LEFT JOIN Kocury k ON k.funkcja = f.funkcja
GROUP BY f.funkcja
ORDER BY f.funkcja;

\echo ZAD. 3a
-- COUNT(*) liczy wiersz z NULL-ami dodany przez left join (HONOROWA = 1), SUM z samych NULL daje NULL
SELECT f.funkcja "FUNKCJA", COUNT(*) "KOTY",
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) "RAZEM",
       ROUND(AVG(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)), 4) "SREDNIA"
FROM Funkcje f
LEFT JOIN Kocury k ON k.funkcja = f.funkcja
GROUP BY f.funkcja
ORDER BY f.funkcja;


\echo ZAD. 4
SELECT k.imie "IMIE", k.w_stadku_od "POLUJE OD"
FROM Kocury k
JOIN Kocury j ON j.imie = 'JACEK' AND k.w_stadku_od < j.w_stadku_od
ORDER BY k.w_stadku_od DESC;

\echo ZAD. 5
-- remis o 2. miejsce (DAMA i MAN po 51) rozstrzyga alfabet pseudonimu, wiec zawsze max 2 koty
SELECT nr_bandy "NR_BANDY", nazwa "NAZWA", pseudo "PSEUDO", zjada "ZJADA"
FROM (
    SELECT b.nr_bandy, b.nazwa, k.pseudo, k.przydzial_myszy + COALESCE(k.myszy_extra, 0) zjada,
           ROW_NUMBER() OVER (PARTITION BY b.nr_bandy
                              ORDER BY k.przydzial_myszy + COALESCE(k.myszy_extra, 0) DESC NULLS LAST, k.pseudo) nr
    FROM Bandy b
    LEFT JOIN Kocury k ON k.nr_bandy = b.nr_bandy
) t
WHERE nr <= 2
ORDER BY nr_bandy, zjada DESC;

\echo ZAD. 6
SELECT funkcja "FUNKCJA", pseudo "PSEUDO", zjada "ZJADA",
       CASE WHEN zjada IS NULL THEN NULL
            WHEN zjada > max_myszy THEN 'POWYZEJ WIDELEK'
            WHEN zjada < min_myszy THEN 'PONIZEJ WIDELEK'
            ELSE 'W WIDELKACH' END "OCENA"
FROM (
    SELECT f.funkcja, f.min_myszy, f.max_myszy, k.pseudo,
           k.przydzial_myszy + COALESCE(k.myszy_extra, 0) zjada,
           RANK() OVER (PARTITION BY f.funkcja
                        ORDER BY k.przydzial_myszy + COALESCE(k.myszy_extra, 0) DESC NULLS LAST) nr
    FROM Funkcje f
    LEFT JOIN Kocury k ON k.funkcja = f.funkcja
) t
WHERE nr = 1
ORDER BY funkcja;

\echo ZAD. 7
SELECT rok "ROK", liczba "LICZBA WSTAPIEN"
FROM (
    SELECT EXTRACT(YEAR FROM w_stadku_od)::text rok, COUNT(*)::numeric liczba
    FROM Kocury
    GROUP BY EXTRACT(YEAR FROM w_stadku_od)
    HAVING COUNT(*) = (SELECT MAX(c) FROM (SELECT COUNT(*) c FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)) l
                       WHERE c <= (SELECT AVG(c) FROM (SELECT COUNT(*) c FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)) s))
        OR COUNT(*) = (SELECT MIN(c) FROM (SELECT COUNT(*) c FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)) l
                       WHERE c >= (SELECT AVG(c) FROM (SELECT COUNT(*) c FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)) s))
    UNION ALL
    SELECT 'Srednia', ROUND(AVG(c), 7)
    FROM (SELECT COUNT(*) c FROM Kocury GROUP BY EXTRACT(YEAR FROM w_stadku_od)) s
) t
ORDER BY liczba, rok;

\echo ZAD. 8
(SELECT imie "IMIE", w_stadku_od "WSTAPIL DO STADKA", ' ' " "
 FROM Kocury
 EXCEPT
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

\echo ZAD. 9
SELECT k.pseudo "Do przeczolgania", b.nazwa "Nazwa bandy"
FROM Kocury k
JOIN Funkcje f ON f.funkcja = k.funkcja
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
WHERE NOT EXISTS (SELECT 1 FROM Kocury p WHERE p.szef = k.pseudo)
  AND EXISTS (SELECT 1 FROM Wrogowie_kocurow wk WHERE wk.pseudo = k.pseudo)
  AND k.przydzial_myszy >= f.min_myszy + (f.max_myszy - f.min_myszy) / 3.0
ORDER BY b.nazwa, k.pseudo;

\echo ZAD. 10
SELECT funkcja "Funkcja", ROUND(AVG(przydzial_myszy + COALESCE(myszy_extra, 0))) "Srednio najw. i najm. myszy"
FROM Kocury
WHERE funkcja <> 'SZEFUNIO'
GROUP BY funkcja
HAVING AVG(przydzial_myszy + COALESCE(myszy_extra, 0)) IN (
    (SELECT MAX(s) FROM (SELECT AVG(przydzial_myszy + COALESCE(myszy_extra, 0)) s FROM Kocury
                         WHERE funkcja <> 'SZEFUNIO' GROUP BY funkcja) t),
    (SELECT MIN(s) FROM (SELECT AVG(przydzial_myszy + COALESCE(myszy_extra, 0)) s FROM Kocury
                         WHERE funkcja <> 'SZEFUNIO' GROUP BY funkcja) t))
ORDER BY 2;

\echo ZAD. 11a
SELECT k.imie "IMIE", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "ZJADA", k.nr_bandy "NR BANDY",
       ROUND(AVG(m.przydzial_myszy + COALESCE(m.myszy_extra, 0)), 2) "SREDNIA BANDY"
FROM Kocury k
JOIN Kocury m ON m.nr_bandy = k.nr_bandy
WHERE k.plec = 'M'
GROUP BY k.pseudo, k.imie, k.przydzial_myszy, k.myszy_extra, k.nr_bandy
HAVING k.przydzial_myszy + COALESCE(k.myszy_extra, 0) <= AVG(m.przydzial_myszy + COALESCE(m.myszy_extra, 0))
ORDER BY k.nr_bandy DESC;

\echo ZAD. 11b
SELECT k.imie "IMIE", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "ZJADA", k.nr_bandy "NR BANDY",
       ROUND(s.srednia, 2) "SREDNIA BANDY"
FROM Kocury k
JOIN (SELECT nr_bandy, AVG(przydzial_myszy + COALESCE(myszy_extra, 0)) srednia
      FROM Kocury GROUP BY nr_bandy) s ON s.nr_bandy = k.nr_bandy
WHERE k.plec = 'M' AND k.przydzial_myszy + COALESCE(k.myszy_extra, 0) <= s.srednia
ORDER BY k.nr_bandy DESC;

\echo ZAD. 11c
SELECT k.imie "IMIE", k.przydzial_myszy + COALESCE(k.myszy_extra, 0) "ZJADA", k.nr_bandy "NR BANDY",
       ROUND((SELECT AVG(m.przydzial_myszy + COALESCE(m.myszy_extra, 0)) FROM Kocury m
              WHERE m.nr_bandy = k.nr_bandy), 2) "SREDNIA BANDY"
FROM Kocury k
WHERE k.plec = 'M'
  AND k.przydzial_myszy + COALESCE(k.myszy_extra, 0) <= (SELECT AVG(m.przydzial_myszy + COALESCE(m.myszy_extra, 0))
                                                         FROM Kocury m WHERE m.nr_bandy = k.nr_bandy)
ORDER BY k.nr_bandy DESC;

\echo ZAD. 12a
SELECT b.nazwa "NAZWA BANDY",
       CASE k.plec WHEN 'D' THEN 'Kotka' ELSE 'Kocor' END "PLEC",
       COUNT(*) "ILE",
       SUM(CASE WHEN k.funkcja = 'SZEFUNIO' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "SZEFUNIO",
       SUM(CASE WHEN k.funkcja = 'BANDZIOR' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "BANDZIOR",
       SUM(CASE WHEN k.funkcja = 'LOWCZY' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "LOWCZY",
       SUM(CASE WHEN k.funkcja = 'LAPACZ' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "LAPACZ",
       SUM(CASE WHEN k.funkcja = 'KOT' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "KOT",
       SUM(CASE WHEN k.funkcja = 'MILUSIA' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "MILUSIA",
       SUM(CASE WHEN k.funkcja = 'DZIELCZY' THEN k.przydzial_myszy + COALESCE(k.myszy_extra, 0) ELSE 0 END) "DZIELCZY",
       SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0)) "SUMA"
FROM Kocury k
JOIN Bandy b ON b.nr_bandy = k.nr_bandy
GROUP BY b.nazwa, k.plec
ORDER BY b.nazwa, k.plec;

\echo ZAD. 12b
-- crosstab ma jedna kolumne klucza, wiec nazwa, plec, ile i suma ida jako kolumny dodatkowe
SELECT nazwa "NAZWA BANDY",
       CASE plec WHEN 'D' THEN 'Kotka' ELSE 'Kocor' END "PLEC", ile "ILE",
       COALESCE(szefunio, 0) "SZEFUNIO", COALESCE(bandzior, 0) "BANDZIOR", COALESCE(lowczy, 0) "LOWCZY",
       COALESCE(lapacz, 0) "LAPACZ", COALESCE(kot, 0) "KOT", COALESCE(milusia, 0) "MILUSIA",
       COALESCE(dzielczy, 0) "DZIELCZY", suma "SUMA"
FROM crosstab(
    $$SELECT b.nazwa || '|' || k.plec, b.nazwa, k.plec,
             SUM(COUNT(*)) OVER w, SUM(SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0))) OVER w,
             k.funkcja, SUM(k.przydzial_myszy + COALESCE(k.myszy_extra, 0))
      FROM Kocury k JOIN Bandy b ON b.nr_bandy = k.nr_bandy
      GROUP BY b.nazwa, k.plec, k.funkcja
      WINDOW w AS (PARTITION BY b.nazwa, k.plec)
      ORDER BY 1$$,
    $$VALUES ('SZEFUNIO'), ('BANDZIOR'), ('LOWCZY'), ('LAPACZ'), ('KOT'), ('MILUSIA'), ('DZIELCZY')$$
) AS ct(klucz text, nazwa text, plec text, ile numeric, suma numeric,
        szefunio numeric, bandzior numeric, lowczy numeric, lapacz numeric,
        kot numeric, milusia numeric, dzielczy numeric)
ORDER BY nazwa, plec;
