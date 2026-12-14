/*
KARTKÓWKA 2, PONIEDZIAŁEK, ZADANIE 1 – pivot przez CASE, siatka CROSS JOIN

Przygotuj zestawienie liczby incydentów oraz średniego poziomu wrogości dla
różnych gatunków wrogów (chcemy wszystkie gatunki), jakie miały miejsce
w latach 2009, 2010, 2011. Kategorie poziomu wrogości: Niski [1-4],
Sredni [5-8], Wysoki [9-10], przedstawione w kolumnach. Zamiast brakujących
wartości zastosuj 0. Nie korzystaj z tabeli Historia_incydentow.

Oczekiwany wynik:
gatunek  | rok  | niski_liczba | sredni_liczba | wysoki_liczba | niski_srednia | sredni_srednia | wysoki_srednia
----------+------+--------------+---------------+---------------+---------------+----------------+----------------
CZLOWIEK | 2009 |            0 |             0 |             2 |             0 |              0 |          10.00
CZLOWIEK | 2010 |            0 |             0 |             0 |             0 |              0 |              0
CZLOWIEK | 2011 |            0 |             1 |             0 |             0 |           7.00 |              0
KOGUT    | 2009 |            0 |             0 |             0 |             0 |              0 |              0
KOGUT    | 2010 |            1 |             0 |             0 |          3.00 |              0 |              0
KOGUT    | 2011 |            0 |             0 |             0 |             0 |              0 |              0
LIS      | 2009 |            0 |             0 |             0 |             0 |              0 |              0
LIS      | 2010 |            0 |             0 |             0 |             0 |              0 |              0
LIS      | 2011 |            0 |             1 |             0 |             0 |           5.00 |              0
PIES     | 2009 |            2 |             0 |             1 |          1.50 |              0 |          10.00
PIES     | 2010 |            1 |             0 |             0 |          4.00 |              0 |              0
PIES     | 2011 |            0 |             0 |             0 |             0 |              0 |              0
SOSNA    | 2009 |            0 |             0 |             0 |             0 |              0 |              0
SOSNA    | 2010 |            1 |             0 |             0 |          1.00 |              0 |              0
SOSNA    | 2011 |            0 |             0 |             0 |             0 |              0 |              0
*/
SELECT g.gatunek, r.rok,
       COUNT(CASE WHEN i.stopien BETWEEN 1 AND 4 THEN 1 END)  AS niski_liczba,
       COUNT(CASE WHEN i.stopien BETWEEN 5 AND 8 THEN 1 END)  AS sredni_liczba,
       COUNT(CASE WHEN i.stopien BETWEEN 9 AND 10 THEN 1 END) AS wysoki_liczba,
       NVL(ROUND(AVG(CASE WHEN i.stopien BETWEEN 1 AND 4 THEN i.stopien END), 2), 0)  AS niski_srednia,
       NVL(ROUND(AVG(CASE WHEN i.stopien BETWEEN 5 AND 8 THEN i.stopien END), 2), 0)  AS sredni_srednia,
       NVL(ROUND(AVG(CASE WHEN i.stopien BETWEEN 9 AND 10 THEN i.stopien END), 2), 0) AS wysoki_srednia
FROM (SELECT DISTINCT gatunek FROM wrogowie) g
CROSS JOIN (SELECT 2009 AS rok FROM dual UNION ALL SELECT 2010 FROM dual UNION ALL SELECT 2011 FROM dual) r
LEFT JOIN (SELECT w.gatunek, w.stopien_wrogosci AS stopien, EXTRACT(YEAR FROM wk.data_incydentu) AS rok
           FROM wrogowie_kocurow wk
           JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga) i
       ON i.gatunek = g.gatunek AND i.rok = r.rok
GROUP BY g.gatunek, r.rok
ORDER BY g.gatunek, r.rok;
