/*
KARTKÓWKA 2, MOŻLIWE 2 – wariant a2: średnia krocząca w obrębie bandy, łańcuch CTE

Bazowe CTE: dla każdego incydentu wyznacz średni stopień wrogości trzech
poprzednich incydentów kotów Z TEJ SAMEJ BANDY (bez bieżącego) i oznacz, czy
incydent był ostrzejszy od tej średniej (1) czy nie (0). Następnie wyznacz dla
band roczną liczbę incydentów i liczbę incydentów ostrzejszych od średniej.
Struktura wyniku: nazwa_bandy, rok, roczna_liczba_incydentow, liczba_ostrzejszych

Rozszerzone: rok oraz w kolumnach płeć kota (kotki, kocury), jako wartości
liczba incydentów ostrzejszych od średniej.
Struktura wyniku: rok, liczba_kotki, liczba_kocury

Finalne: ile procent incydentów (dla danej bandy i danego półrocza: rok,
półrocze) było ostrzejszych od średniej.

Haczyk względem a2: okno ma PARTITION BY banda (średnia liczona osobno
w każdej bandzie), pivot po płci zamiast po bandach, procent na półrocze
zamiast miesiąca. Pierwszy incydent każdej bandy ma średnią NULL, więc 0.

Oczekiwany wynik (bazowe):
nazwa_bandy     | rok  | roczna_liczba_incydentow | liczba_ostrzejszych
-----------------+------+--------------------------+---------------------
BIALI LOWCY     | 2005 |                        1 |                   0
BIALI LOWCY     | 2010 |                        2 |                   0
CZARNI RYCERZE  | 2006 |                        1 |                   0
CZARNI RYCERZE  | 2008 |                        1 |                   1
CZARNI RYCERZE  | 2009 |                        3 |                   2
CZARNI RYCERZE  | 2010 |                        1 |                   0
LACIACI MYSLIWI | 2009 |                        2 |                   0
LACIACI MYSLIWI | 2011 |                        2 |                   1
SZEFOSTWO       | 2004 |                        1 |                   0
SZEFOSTWO       | 2005 |                        1 |                   0
SZEFOSTWO       | 2007 |                        3 |                   2

Oczekiwany wynik (rozszerzone):
rok  | liczba_kotki | liczba_kocury
------+--------------+---------------
2004 |            0 |             0
2005 |            0 |             0
2006 |            0 |             0
2007 |            0 |             2
2008 |            1 |             0
2009 |            1 |             1
2010 |            0 |             0
2011 |            1 |             0

Oczekiwany wynik (finalne):
nazwa_bandy     | rok  | polrocze | procent_ostrzejszych
-----------------+------+----------+----------------------
BIALI LOWCY     | 2005 |        1 |                 0.00
BIALI LOWCY     | 2010 |        2 |                 0.00
CZARNI RYCERZE  | 2006 |        2 |                 0.00
CZARNI RYCERZE  | 2008 |        2 |               100.00
CZARNI RYCERZE  | 2009 |        1 |                50.00
CZARNI RYCERZE  | 2009 |        2 |               100.00
CZARNI RYCERZE  | 2010 |        2 |                 0.00
LACIACI MYSLIWI | 2009 |        1 |                 0.00
LACIACI MYSLIWI | 2011 |        2 |                50.00
SZEFOSTWO       | 2004 |        2 |                 0.00
SZEFOSTWO       | 2005 |        1 |                 0.00
SZEFOSTWO       | 2007 |        1 |                50.00
SZEFOSTWO       | 2007 |        2 |               100.00
*/

-- bazowe
WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, k.plec, w.stopien_wrogosci AS stopien,
           AVG(w.stopien_wrogosci) OVER (PARTITION BY k.nr_bandy ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS srednia_3
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
), oznaczone AS (
    SELECT i.*, b.nazwa, CASE WHEN i.stopien > i.srednia_3 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
SELECT nazwa AS nazwa_bandy, EXTRACT(YEAR FROM data_incydentu) AS rok,
       COUNT(*) AS roczna_liczba_incydentow, SUM(wyzszy) AS liczba_ostrzejszych
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1, 2;

-- rozszerzone

WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, k.plec, w.stopien_wrogosci AS stopien,
           AVG(w.stopien_wrogosci) OVER (PARTITION BY k.nr_bandy ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS srednia_3
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
), oznaczone AS (
    SELECT i.*, CASE WHEN i.stopien > i.srednia_3 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
)
SELECT EXTRACT(YEAR FROM data_incydentu) AS rok,
       SUM(CASE WHEN plec = 'D' THEN wyzszy ELSE 0 END) AS liczba_kotki,
       SUM(CASE WHEN plec = 'M' THEN wyzszy ELSE 0 END) AS liczba_kocury
FROM oznaczone
GROUP BY EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1;

-- finalne

WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, w.stopien_wrogosci AS stopien,
           AVG(w.stopien_wrogosci) OVER (PARTITION BY k.nr_bandy ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS srednia_3
    FROM wrogowie_kocurow wk
    JOIN kocury k ON k.pseudo = wk.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
), oznaczone AS (
    SELECT i.*, b.nazwa, CASE WHEN i.stopien > i.srednia_3 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
SELECT nazwa AS nazwa_bandy,
       EXTRACT(YEAR FROM data_incydentu) AS rok,
       CASE WHEN EXTRACT(MONTH FROM data_incydentu) <= 6 THEN 1 ELSE 2 END AS polrocze,
       ROUND(100.0 * SUM(wyzszy) / COUNT(*), 2) AS procent_ostrzejszych
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu),
         CASE WHEN EXTRACT(MONTH FROM data_incydentu) <= 6 THEN 1 ELSE 2 END
ORDER BY 1, 2, 3;
