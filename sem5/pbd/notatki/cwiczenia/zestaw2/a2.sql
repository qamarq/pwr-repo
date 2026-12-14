/*
KARTKÓWKA 2, PONIEDZIAŁEK, ZADANIE 2 – okno z ramką „10 poprzednich”, łańcuch CTE, pivot, procent

Bazowe CTE: dla różnych incydentów wyznacz, czy dany incydent był o poziomie
agresji wyższym (1) czy niższym (0) od średniego poziomu agresji z 10 ostatnich
incydentów. Następnie wyznacz dla band roczną liczbę incydentów, dla których
średni poziom agresji z 10 ostatnich incydentów był większy od poziomu agresji
incydentu.
Struktura wyniku: nazwa_bandy, roczna_liczba_incydentow, liczba_szukanych_incydentow

Rozszerzone CTE: rok oraz w kolumnach trzy bandy ('CZARNI RYCERZE',
'BIALI LOWCY', 'LACIACI MYSLIWI'), jako wartości liczba incydentów o poziomie
agresji większym od średniej z 10 poprzednich.
Struktura wyniku: rok, liczba_CZARNI_RYCERZE, liczba_BIALI_LOWCY, liczba_LACIACI_MYSLIWI

Finalne: ile procent incydentów (dla danej bandy i danego miesiąca: miesiąc,
rok) jest o poziomie agresji większym od średniej z 10 poprzednich.

Poziom agresji = wrogowie.stopien_wrogosci. Treść jest niespójna: w bazowym
„szukane” to średnia > agresja, a w rozszerzonym i finalnym agresja > średnia.
Zrobione dosłownie według treści.

Oczekiwany wynik (bazowe, rok dodany, bo „roczna liczba” bez roku nie ma sensu):
nazwa_bandy     | rok  | roczna_liczba_incydentow | liczba_szukanych_incydentow
-----------------+------+--------------------------+-----------------------------
BIALI LOWCY     | 2005 |                        1 |                           1
BIALI LOWCY     | 2010 |                        2 |                           2
CZARNI RYCERZE  | 2006 |                        1 |                           1
CZARNI RYCERZE  | 2008 |                        1 |                           0
CZARNI RYCERZE  | 2009 |                        3 |                           1
CZARNI RYCERZE  | 2010 |                        1 |                           1
LACIACI MYSLIWI | 2009 |                        2 |                           1
LACIACI MYSLIWI | 2011 |                        2 |                           1
SZEFOSTWO       | 2004 |                        1 |                           0
SZEFOSTWO       | 2005 |                        1 |                           0
SZEFOSTWO       | 2007 |                        3 |                           1

Oczekiwany wynik (rozszerzone):
rok  | liczba_czarni_rycerze | liczba_biali_lowcy | liczba_laciaci_mysliwi
------+-----------------------+--------------------+------------------------
2004 |                     0 |                  0 |                      0
2005 |                     0 |                  0 |                      0
2006 |                     0 |                  0 |                      0
2007 |                     0 |                  0 |                      0
2008 |                     1 |                  0 |                      0
2009 |                     2 |                  0 |                      1
2010 |                     0 |                  0 |                      0
2011 |                     0 |                  0 |                      1

Oczekiwany wynik (finalne):
nazwa_bandy     | rok  | miesiac | procent_wyzszych
-----------------+------+---------+------------------
BIALI LOWCY     | 2005 |       3 |             0.00
BIALI LOWCY     | 2010 |      11 |             0.00
BIALI LOWCY     | 2010 |      12 |             0.00
CZARNI RYCERZE  | 2006 |       9 |             0.00
CZARNI RYCERZE  | 2008 |      12 |           100.00
CZARNI RYCERZE  | 2009 |       1 |           100.00
CZARNI RYCERZE  | 2009 |       5 |             0.00
CZARNI RYCERZE  | 2009 |       9 |           100.00
CZARNI RYCERZE  | 2010 |       7 |             0.00
LACIACI MYSLIWI | 2009 |       2 |           100.00
LACIACI MYSLIWI | 2009 |       4 |             0.00
LACIACI MYSLIWI | 2011 |       7 |            50.00
SZEFOSTWO       | 2004 |      10 |             0.00
SZEFOSTWO       | 2005 |       3 |           100.00
SZEFOSTWO       | 2007 |       3 |             0.00
SZEFOSTWO       | 2007 |       6 |           100.00
SZEFOSTWO       | 2007 |      11 |           100.00
*/

-- bazowe
WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, w.stopien_wrogosci AS agresja,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING) AS srednia_10
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    JOIN kocury k ON k.pseudo = wk.pseudo
), oznaczone AS (
    SELECT i.*, b.nazwa, CASE WHEN i.agresja > i.srednia_10 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
SELECT nazwa AS nazwa_bandy, EXTRACT(YEAR FROM data_incydentu) AS rok,
       COUNT(*) AS roczna_liczba_incydentow,
       COUNT(CASE WHEN srednia_10 > agresja THEN 1 END) AS liczba_szukanych_incydentow
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1, 2;

-- rozszerzone
WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, w.stopien_wrogosci AS agresja,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING) AS srednia_10
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    JOIN kocury k ON k.pseudo = wk.pseudo
), oznaczone AS (
    SELECT i.*, b.nazwa, CASE WHEN i.agresja > i.srednia_10 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
SELECT EXTRACT(YEAR FROM data_incydentu) AS rok,
       SUM(CASE WHEN nazwa = 'CZARNI RYCERZE'  THEN wyzszy ELSE 0 END) AS liczba_czarni_rycerze,
       SUM(CASE WHEN nazwa = 'BIALI LOWCY'     THEN wyzszy ELSE 0 END) AS liczba_biali_lowcy,
       SUM(CASE WHEN nazwa = 'LACIACI MYSLIWI' THEN wyzszy ELSE 0 END) AS liczba_laciaci_mysliwi
FROM oznaczone
GROUP BY EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1;

-- finalne
WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, w.stopien_wrogosci AS agresja,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING) AS srednia_10
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    JOIN kocury k ON k.pseudo = wk.pseudo
), oznaczone AS (
    SELECT i.*, b.nazwa, CASE WHEN i.agresja > i.srednia_10 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
SELECT nazwa AS nazwa_bandy,
       EXTRACT(YEAR FROM data_incydentu) AS rok,
       EXTRACT(MONTH FROM data_incydentu) AS miesiac,
       ROUND(100.0 * SUM(wyzszy) / COUNT(*), 2) AS procent_wyzszych
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu), EXTRACT(MONTH FROM data_incydentu)
ORDER BY 1, 2, 3;
