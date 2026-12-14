/*
KARTKÓWKA 2, MOŻLIWE 5 – drugi wariant a2: ramka „następne”, łańcuch CTE

Bazowe CTE: dla każdego incydentu wyznacz, czy był ŁAGODNIEJSZY (1) czy nie (0)
od średniego poziomu wrogości z 3 NASTĘPNYCH incydentów. Następnie wyznacz dla
funkcji kotów roczną liczbę incydentów i liczbę incydentów łagodniejszych.
Struktura wyniku: funkcja, rok, roczna_liczba_incydentow, liczba_lagodniejszych

Rozszerzone: rok oraz w kolumnach gatunek wroga (CZLOWIEK, PIES, inne), jako
wartości liczba incydentów łagodniejszych od średniej.
Struktura wyniku: rok, liczba_czlowiek, liczba_pies, liczba_inne

Finalne: ile procent incydentów (dla danej bandy i danego kwartału: rok,
kwartał) było łagodniejszych od średniej. Pokaż tylko grupy, w których był
co najmniej jeden taki incydent.

Haczyk względem a2:
- FOLLOWING zamiast PRECEDING (ROWS BETWEEN 1 FOLLOWING AND 3 FOLLOWING),
  ostatni incydent ma średnią NULL, więc 0;
- porównanie w drugą stronę (stopien < srednia);
- kwartał bez funkcji dat: CEIL(EXTRACT(MONTH FROM d) / 3);
- filtr na grupach przez HAVING, a nie WHERE.

Oczekiwany wynik (bazowe, rozszerzone, finalne):
funkcja  | rok  | roczna_liczba_incydentow | liczba_lagodniejszych
----------+------+--------------------------+-----------------------
BANDZIOR | 2005 |                        1 |                     0
BANDZIOR | 2009 |                        1 |                     1
DZIELCZY | 2005 |                        1 |                     0
DZIELCZY | 2007 |                        1 |                     0
KOT      | 2011 |                        2 |                     1
LAPACZ   | 2009 |                        3 |                     1
LOWCZY   | 2006 |                        1 |                     1
LOWCZY   | 2010 |                        2 |                     2
MILUSIA  | 2007 |                        1 |                     1
MILUSIA  | 2008 |                        1 |                     0
MILUSIA  | 2009 |                        1 |                     0
MILUSIA  | 2010 |                        1 |                     1
SZEFUNIO | 2004 |                        1 |                     0
SZEFUNIO | 2007 |                        1 |                     0
rok  | liczba_czlowiek | liczba_pies | liczba_inne
------+-----------------+-------------+-------------
2004 |               0 |           0 |           0
2005 |               0 |           0 |           0
2006 |               1 |           0 |           0
2007 |               0 |           0 |           1
2008 |               0 |           0 |           0
2009 |               0 |           2 |           0
2010 |               0 |           1 |           2
2011 |               0 |           0 |           1
  nazwa_bandy   | rok  | kwartal | procent_lagodniejszych
-----------------+------+---------+------------------------
BIALI LOWCY     | 2010 |       4 |                 100.00
CZARNI RYCERZE  | 2006 |       3 |                 100.00
CZARNI RYCERZE  | 2009 |       2 |                 100.00
CZARNI RYCERZE  | 2010 |       3 |                 100.00
LACIACI MYSLIWI | 2009 |       2 |                 100.00
LACIACI MYSLIWI | 2011 |       3 |                  50.00
SZEFOSTWO       | 2007 |       1 |                 100.00
*/

-- bazowe
WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, k.funkcja, w.gatunek, w.stopien_wrogosci AS stopien,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 1 FOLLOWING AND 3 FOLLOWING) AS srednia_nast
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
), oznaczone AS (
    SELECT i.*, CASE WHEN i.stopien < i.srednia_nast THEN 1 ELSE 0 END AS lagodniejszy
    FROM incydenty i
)
SELECT funkcja, EXTRACT(YEAR FROM data_incydentu) AS rok,
       COUNT(*) AS roczna_liczba_incydentow, SUM(lagodniejszy) AS liczba_lagodniejszych
FROM oznaczone
GROUP BY funkcja, EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1, 2;

-- rozszerzone

WITH incydenty AS (
    SELECT wk.data_incydentu, w.gatunek, w.stopien_wrogosci AS stopien,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 1 FOLLOWING AND 3 FOLLOWING) AS srednia_nast
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
), oznaczone AS (
    SELECT i.*, CASE WHEN i.stopien < i.srednia_nast THEN 1 ELSE 0 END AS lagodniejszy
    FROM incydenty i
)
SELECT EXTRACT(YEAR FROM data_incydentu) AS rok,
       SUM(CASE WHEN gatunek = 'CZLOWIEK' THEN lagodniejszy ELSE 0 END) AS liczba_czlowiek,
       SUM(CASE WHEN gatunek = 'PIES' THEN lagodniejszy ELSE 0 END) AS liczba_pies,
       SUM(CASE WHEN gatunek NOT IN ('CZLOWIEK', 'PIES') THEN lagodniejszy ELSE 0 END) AS liczba_inne
FROM oznaczone
GROUP BY EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1;

-- finalne

WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, w.stopien_wrogosci AS stopien,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 1 FOLLOWING AND 3 FOLLOWING) AS srednia_nast
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
), oznaczone AS (
    SELECT i.*, b.nazwa, CASE WHEN i.stopien < i.srednia_nast THEN 1 ELSE 0 END AS lagodniejszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
SELECT nazwa AS nazwa_bandy,
       EXTRACT(YEAR FROM data_incydentu) AS rok,
       CEIL(EXTRACT(MONTH FROM data_incydentu) / 3) AS kwartal,
       ROUND(100.0 * SUM(lagodniejszy) / COUNT(*), 2) AS procent_lagodniejszych
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu), CEIL(EXTRACT(MONTH FROM data_incydentu) / 3)
HAVING SUM(lagodniejszy) > 0
ORDER BY 1, 2, 3;
