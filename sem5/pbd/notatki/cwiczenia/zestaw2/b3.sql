/*
KARTKÓWKA 2, MOŻLIWE 3 – wariant a3: LEAD, średnia krocząca, ranking

Dla każdej funkcji (pełna lista funkcji) przygotuj analizę przyjęć kotów
pełniących tę funkcję, uporządkowaną według daty wstąpienia do stada. Dla
każdego kota wyświetl: imię, datę wstąpienia, całkowity przydział myszy, imię
kota tej samej funkcji, który wstąpił bezpośrednio po nim (Następca, a gdy go
nie ma: "Ostatni"), liczbę dni do przyjęcia następcy, średni całkowity
przydział kota i dwóch kotów przyjętych przed nim do tej funkcji (średnia
krocząca) oraz miejsce kota w funkcji wg całkowitego przydziału. Dla funkcji,
których nikt nie pełni, wyświetl "Brak kotow" (bez miejsca).
Struktura wyniku: funkcja, imie_kota, w_stadku_od, zjada, nastepca,
dni_do_nastepcy, srednia_kroczaca, miejsce

Haczyk względem a3: LEAD zamiast LAG, partycja po funkcji zamiast bandy,
pusta grupa to HONOROWA. Ramka ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
WLICZA bieżącego kota (w a2 było 1 PRECEDING, czyli bez niego).

Oczekiwany wynik:
funkcja  | imie_kota  | w_stadku_od | zjada | nastepca | dni_do_nastepcy | srednia_kroczaca | miejsce
----------+------------+-------------+-------+----------+-----------------+------------------+---------
BANDZIOR | KOREK      | 2004-03-16  |    88 | BOLEK    |             882 |            88.00 |       2
BANDZIOR | BOLEK      | 2006-08-15  |    93 | Ostatni  |                 |            90.50 |       1
DZIELCZY | CHYTRY     | 2002-05-05  |    50 | Ostatni  |                 |            50.00 |       1
HONOROWA | Brak kotow |             |       |          |                 |                  |
KOT      | LUCEK      | 2010-03-01  |    43 | LATKA    |             306 |            43.00 |       1
KOT      | LATKA      | 2011-01-01  |    40 | DUDEK    |             134 |            41.50 |       2
KOT      | DUDEK      | 2011-05-15  |    40 | Ostatni  |                 |            41.00 |       2
LAPACZ   | KSAWERY    | 2008-07-12  |    51 | MELA     |             112 |            51.00 |       2
LAPACZ   | MELA       | 2008-11-01  |    51 | BARI     |             304 |            51.00 |       2
LAPACZ   | BARI       | 2009-09-01  |    56 | Ostatni  |                 |            52.67 |       1
LOWCZY   | ZUZIA      | 2006-07-21  |    65 | PUCEK    |              86 |            65.00 |       2
LOWCZY   | PUCEK      | 2006-10-15  |    65 | PUNIA    |             443 |            65.00 |       2
LOWCZY   | PUNIA      | 2008-01-01  |    61 | JACEK    |             335 |            63.67 |       4
LOWCZY   | JACEK      | 2008-12-01  |    67 | Ostatni  |                 |            64.33 |       1
MILUSIA  | RUDA       | 2006-09-17  |    64 | BELA     |             502 |            64.00 |       2
MILUSIA  | BELA       | 2008-02-01  |    52 | MICKA    |             621 |            58.00 |       4
MILUSIA  | MICKA      | 2009-10-14  |    72 | SONIA    |             400 |            62.67 |       1
MILUSIA  | SONIA      | 2010-11-18  |    55 | Ostatni  |                 |            59.67 |       3
SZEFUNIO | MRUCZEK    | 2002-01-01  |   136 | Ostatni  |                 |           136.00 |       1
*/
SELECT f.funkcja,
       NVL(k.imie, 'Brak kotow') AS imie_kota,
       k.w_stadku_od,
       k.przydzial_myszy + NVL(k.myszy_extra, 0) AS zjada,
       CASE WHEN k.pseudo IS NOT NULL
            THEN LEAD(k.imie, 1, 'Ostatni') OVER (PARTITION BY f.funkcja ORDER BY k.w_stadku_od) END AS nastepca,
       LEAD(k.w_stadku_od) OVER (PARTITION BY f.funkcja ORDER BY k.w_stadku_od) - k.w_stadku_od AS dni_do_nastepcy,
       ROUND(AVG(k.przydzial_myszy + NVL(k.myszy_extra, 0))
             OVER (PARTITION BY f.funkcja ORDER BY k.w_stadku_od ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS srednia_kroczaca,
       CASE WHEN k.pseudo IS NOT NULL
            THEN RANK() OVER (PARTITION BY f.funkcja ORDER BY k.przydzial_myszy + NVL(k.myszy_extra, 0) DESC) END AS miejsce
FROM funkcje f
LEFT JOIN kocury k ON k.funkcja = f.funkcja
ORDER BY f.funkcja, k.w_stadku_od;
