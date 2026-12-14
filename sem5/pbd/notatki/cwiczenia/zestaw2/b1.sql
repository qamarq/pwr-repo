/*
KARTKÓWKA 2, MOŻLIWE 1 – wariant a1: pivot, siatka bandy × lata

Dla każdej bandy (chcemy wszystkie bandy) i każdego z lat 2009, 2010, 2011
przygotuj zestawienie liczby incydentów jej kotów oraz średniego stopnia
wrogości, osobno dla wrogów z gatunku CZLOWIEK, PIES i pozostałych gatunków.
Gatunki przedstaw w kolumnach. Zamiast brakujących wartości zastosuj 0.
Struktura wyniku: nazwa_bandy, rok, czlowiek_liczba, pies_liczba, inne_liczba,
czlowiek_srednia, pies_srednia, inne_srednia

Różnica względem a1: w wierszach jest banda zamiast gatunku, więc siatka
to bandy × lata, a banda dochodzi do incydentów przez kocury. Kategorie
w kolumnach to wartości tekstowe (gatunki), a nie przedziały liczbowe.

Oczekiwany wynik:
nazwa_bandy     | rok  | czlowiek_liczba | pies_liczba | inne_liczba | czlowiek_srednia | pies_srednia | inne_srednia
-----------------+------+-----------------+-------------+-------------+------------------+--------------+--------------
BIALI LOWCY     | 2009 |               0 |           0 |           0 |                0 |            0 |            0
BIALI LOWCY     | 2010 |               0 |           1 |           1 |                0 |         4.00 |         1.00
BIALI LOWCY     | 2011 |               0 |           0 |           0 |                0 |            0 |            0
CZARNI RYCERZE  | 2009 |               1 |           2 |           0 |            10.00 |         5.50 |            0
CZARNI RYCERZE  | 2010 |               0 |           0 |           1 |                0 |            0 |         3.00
CZARNI RYCERZE  | 2011 |               0 |           0 |           0 |                0 |            0 |            0
LACIACI MYSLIWI | 2009 |               1 |           1 |           0 |            10.00 |         2.00 |            0
LACIACI MYSLIWI | 2010 |               0 |           0 |           0 |                0 |            0 |            0
LACIACI MYSLIWI | 2011 |               1 |           0 |           1 |             7.00 |            0 |         5.00
ROCKERSI        | 2009 |               0 |           0 |           0 |                0 |            0 |            0
ROCKERSI        | 2010 |               0 |           0 |           0 |                0 |            0 |            0
ROCKERSI        | 2011 |               0 |           0 |           0 |                0 |            0 |            0
SZEFOSTWO       | 2009 |               0 |           0 |           0 |                0 |            0 |            0
SZEFOSTWO       | 2010 |               0 |           0 |           0 |                0 |            0 |            0
SZEFOSTWO       | 2011 |               0 |           0 |           0 |                0 |            0 |            0
*/
SELECT b.nazwa AS nazwa_bandy, r.rok,
       COUNT(CASE WHEN i.gatunek = 'CZLOWIEK' THEN 1 END) AS czlowiek_liczba,
       COUNT(CASE WHEN i.gatunek = 'PIES' THEN 1 END) AS pies_liczba,
       COUNT(CASE WHEN i.gatunek NOT IN ('CZLOWIEK', 'PIES') THEN 1 END) AS inne_liczba,
       NVL(ROUND(AVG(CASE WHEN i.gatunek = 'CZLOWIEK' THEN i.stopien END), 2), 0) AS czlowiek_srednia,
       NVL(ROUND(AVG(CASE WHEN i.gatunek = 'PIES' THEN i.stopien END), 2), 0) AS pies_srednia,
       NVL(ROUND(AVG(CASE WHEN i.gatunek NOT IN ('CZLOWIEK', 'PIES') THEN i.stopien END), 2), 0) AS inne_srednia
FROM bandy b
CROSS JOIN (SELECT 2009 AS rok FROM dual UNION ALL SELECT 2010 FROM dual UNION ALL SELECT 2011 FROM dual) r
LEFT JOIN (SELECT k.nr_bandy, w.gatunek, w.stopien_wrogosci AS stopien, EXTRACT(YEAR FROM wk.data_incydentu) AS rok
           FROM wrogowie_kocurow wk
           JOIN kocury k ON k.pseudo = wk.pseudo
           JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga) i
       ON i.nr_bandy = b.nr_bandy AND i.rok = r.rok
GROUP BY b.nazwa, r.rok
ORDER BY 1, 2;
