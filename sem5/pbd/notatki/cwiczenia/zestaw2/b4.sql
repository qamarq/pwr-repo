/*
KARTKÓWKA 2, MOŻLIWE 4 – drugi wariant a1: pivot z łańcuchem złączeń

Dla każdej funkcji (chcemy wszystkie funkcje) przygotuj zestawienie liczby
incydentów kotów pełniących tę funkcję w kategoriach poziomu wrogości:
Niski [1-4], Sredni [5-8], Wysoki [9-10], przedstawionych w kolumnach. Dodaj
łączną liczbę incydentów, maksymalny i średni poziom wrogości. Zamiast
brakujących wartości zastosuj 0. Posortuj malejąco wg łącznej liczby
incydentów, a przy remisie po funkcji.
Struktura wyniku: funkcja, niski_liczba, sredni_liczba, wysoki_liczba, razem,
max_stopien, srednia

Haczyk względem a1: funkcja dochodzi do incydentów przez DWA złączenia
(kocury, wrogowie_kocurow). Zapis funkcje LEFT JOIN kocury JOIN wrogowie_kocurow
gubi HONOROWA, bo zwykły JOIN po LEFT JOIN wycina wiersze z NULL. Dlatego
złączenia wewnętrzne są w podzapytaniu, a do funkcji dołączony jest tylko jego
wynik. Bez siatki lat nie trzeba CROSS JOIN. Sortowanie po aliasie z pivotu.
Razem to COUNT(i.stopien), a nie COUNT(*), bo inaczej HONOROWA ma 1.

Oczekiwany wynik:
funkcja  | niski_liczba | sredni_liczba | wysoki_liczba | razem | max_stopien | srednia
----------+--------------+---------------+---------------+-------+-------------+---------
MILUSIA  |            1 |             1 |             2 |     4 |          10 |    6.50
LAPACZ   |            1 |             0 |             2 |     3 |          10 |    7.33
LOWCZY   |            3 |             0 |             0 |     3 |           4 |    2.67
BANDZIOR |            1 |             1 |             0 |     2 |           7 |    4.00
DZIELCZY |            0 |             0 |             2 |     2 |          10 |   10.00
KOT      |            0 |             2 |             0 |     2 |           7 |    6.00
SZEFUNIO |            0 |             0 |             2 |     2 |          10 |   10.00
HONOROWA |            0 |             0 |             0 |     0 |           0 |       0
*/
SELECT f.funkcja,
       COUNT(CASE WHEN i.stopien BETWEEN 1 AND 4 THEN 1 END) AS niski_liczba,
       COUNT(CASE WHEN i.stopien BETWEEN 5 AND 8 THEN 1 END) AS sredni_liczba,
       COUNT(CASE WHEN i.stopien BETWEEN 9 AND 10 THEN 1 END) AS wysoki_liczba,
       COUNT(i.stopien) AS razem,
       NVL(MAX(i.stopien), 0) AS max_stopien,
       NVL(ROUND(AVG(i.stopien), 2), 0) AS srednia
FROM funkcje f
LEFT JOIN (SELECT k.funkcja, w.stopien_wrogosci AS stopien
           FROM kocury k
           JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
           JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga) i
       ON i.funkcja = f.funkcja
GROUP BY f.funkcja
ORDER BY razem DESC, f.funkcja;
