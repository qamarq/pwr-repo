# Kartkówka 2

Pliki: `a1–a3.sql` to zadania grupy z poniedziałku, `b1–b6.sql` to przewidywania na naszą kartkówkę (każde to wariant odpowiedniego `pon` z innym haczykiem: b1 i 4 ↔ a1, b2 i 5 ↔ a2, b3 i 6 ↔ a3). Teoria i ściąga: `../../okna-pivot.md`.

## a1–a3: kartkówka 2 z poniedziałku
- **a1 (pivot):** siatka gatunek × rok przez `CROSS JOIN` z listą lat, a incydenty dołączone `LEFT JOIN`. Warunki w `ON`, a nie w `WHERE`, bo inaczej puste kombinacje znikną. Kolumny to `COUNT(CASE …)` i `AVG(CASE …)`; `AVG` pustej kategorii daje NULL, stąd `NVL`.
- **a2 (średnia krocząca):** `AVG(...) OVER (ORDER BY data, pseudo ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING)`. `1 PRECEDING` wyklucza bieżący incydent. Flaga 0/1 powstaje w CTE, a potem już tylko `SUM(flaga)` i `GROUP BY`. Pierwszy incydent ma średnią NULL, więc porównanie daje 0.
- **a3 (LAG):** `LAG(imie, 1, 'Zalozyciel')`, ale opakowane w `CASE WHEN k.pseudo IS NOT NULL`. Inaczej pusta banda dostałaby „Założyciela”. Tak samo `RANK() - 1` dla liczby lepszych.

## b1–b3: przewidywania na naszą kartkówkę 2
Ta sama zasada co przy kartkówce 1: to samo zadanie, inny haczyk. Tylko materiał z listy 4 i z a1–a3 (bez listy 5).
- **b1:** pivot, ale w wierszach bandy zamiast gatunków, a w kolumnach gatunki (wartości tekstowe) zamiast przedziałów. Banda dochodzi do incydentu przez `kocury`. ROCKERSI i SZEFOSTWO mają same zera, czyli test `LEFT JOIN`.
- **b2:** ta sama średnia krocząca `ROWS … PRECEDING AND 1 PRECEDING` co w a2, ale z `PARTITION BY nr_bandy`, czyli średnia z 3 poprzednich incydentów **tej samej bandy**. Pivot po płci zamiast po bandach, procent na półrocze (`CASE WHEN EXTRACT(MONTH …) <= 6`) zamiast miesiąca.
- **b3:** `LEAD` zamiast `LAG` (ostatni dostaje „Ostatni”), partycja po funkcji, pusta grupa HONOROWA (`funkcje LEFT JOIN kocury`). Średnia krocząca `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` **wlicza** bieżącego kota (w a2 `1 PRECEDING` go wykluczało). Miejsce z `RANK()` jak w liście 4, opakowane w `CASE`, żeby HONOROWA nie dostała 1.
- **Inne możliwe haczyki:** inna liczba wierszy w ramce, `ROW_NUMBER` + `WHERE nr <= N` (top-N z listy 4), pivot w drugą stronę (gatunki w wierszach, bandy w kolumnach).

## b4–b6: drugi zestaw przewidywań
- **b4 (pivot):** funkcja dochodzi do incydentów przez dwa złączenia. `funkcje LEFT JOIN kocury JOIN wrogowie_kocurow` gubi HONOROWA (7 wierszy zamiast 8), bo zwykły `JOIN` po `LEFT JOIN` wycina wiersze z NULL. Złączenia wewnętrzne trzeba dać do podzapytania i dopiero je dołączyć przez `LEFT JOIN`. Kolumna razem to `COUNT(i.stopien)`, nie `COUNT(*)`.
- **b5 (ramka):** `ROWS BETWEEN 1 FOLLOWING AND 3 FOLLOWING`, czyli następne incydenty zamiast poprzednich. Porównanie w drugą stronę (łagodniejszy), kwartał przez `CEIL(EXTRACT(MONTH …) / 3)`, filtr grup w `HAVING`.
- **b6 (LAG):** `LAG` po incydentach w bandzie, a nie po kotach, z wartością sklejoną przez `||`. Remis dat rozstrzyga drugi klucz w `ORDER BY` okna. `DENSE_RANK` („bez dziur”) zamiast `RANK`. Koty bez incydentów nie mogą dać pustych wierszy, więc jest ten sam trik z podzapytaniem co w b4.

