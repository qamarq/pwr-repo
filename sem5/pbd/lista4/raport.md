# Lista 4

- **Zad. 1–2:** warunek na bandę jest w `ON` złączenia `LEFT JOIN`, a nie w `WHERE`, więc zostają funkcje kotów z innych band (np. DZIELCZY) z pustymi komórkami, jak w przykładzie.
- **Zad. 3a:** bez zabezpieczeń HONOROWA ma `KOTY = 1`, bo `COUNT(*)` liczy pusty wiersz dodany przez `LEFT JOIN`, oraz `RAZEM = NULL`, bo `SUM` z samych `NULL` daje `NULL`. Poprawnie: `COUNT(k.pseudo)` i `NVL/COALESCE` na sumie.
- **Zad. 5:** DAMA i MAN remisują o 2. miejsce (po 51). `ROW_NUMBER()` z dodatkowym sortowaniem po pseudonimie wybiera DAMĘ, więc w każdej bandzie są najwyżej 2 koty.
- **Zad. 9:** porównywany jest sam `przydzial_myszy`, bo z całkowitym przydziałem weszłyby też MALA i PUSZYSTA, których nie ma w przykładzie.
- **Zad. 12b:** PostgreSQL nie ma `PIVOT`, więc użyłem `crosstab` z rozszerzenia `tablefunc`.

## Podsumowanie

Lista ćwiczy tabele przestawne, funkcje okienkowe i różne zapisy tego samego zapytania. Główną pułapką jest `NULL` przy `LEFT JOIN`: `COUNT(*)` i `SUM` bez `NVL` dają błędne wartości dla grup bez kotów.
