# Lista 5

Część 1 i 3 w PostgreSQL, część 2 w Oracle i PostgreSQL. Wyniki dla pseudonimu PLACEK i n = 6.

- **Zad. 2:** płeć jest filtrowana dopiero po rekurencji, bo kocur może podlegać kotce (ZOMBI → KURKA → ZERO). Filtr w CTE ucięłby gałąź i ZERO by zniknął.
- **Zad. 6:** remisy zajmują to samo miejsce, więc miejsce = liczba różnych większych spożyć + 1 (`DENSE_RANK`). Dla n = 6 wychodzi 7 kotów (RAFA i SZYBKA po 65). PostgreSQL nie ma `ROWNUM`, więc wariant b) używa `LIMIT`.
- **Zad. 8:** bez wartości `NULL` jest 14 wierszy, z nimi 40 (5 band × 8 funkcji). Pozostałe 26 wierszy to pary banda–funkcja bez żadnego kota, np. cały wiersz ROCKERSÓW i cała kolumna HONOROWA.
- **Zad. 9:** po `ROLLBACK` widok wraca do stanu wyjściowego (LOLA jest z powrotem, TYGRYS ma 103, FELUSA nie ma). Próba zmiany `nr_bandy` jest odrzucana przez `WITH CHECK OPTION`. W PostgreSQL błąd przerywa całą transakcję i kolejne polecenie dostaje „current transaction is aborted”, więc zostaje tylko `ROLLBACK`. W Oracle wycofywane jest samo błędne polecenie, a transakcja trwa dalej (wcześniejsza zmiana TYGRYSA na 120 jest nadal widoczna). `v_bandy_funkcje` nie da się modyfikować, bo przez `GROUP BY` i `SUM` wiersz widoku nie odpowiada jednemu wierszowi tabeli. `v_szefostwo` opiera się na jednej tabeli bez agregacji, więc każdy jej wiersz to dokładnie jeden kot.
- **Zad. 12:** `NTILE(4)` dzieli koty po liczbie wierszy (5, 5, 4, 4), a `PERCENT_RANK` po względnej pozycji w rankingu. Wyniki różnią się tylko RURĄ: w `NTILE` jest 10. wierszem, więc trafia do 2. kwartyla, a w `PERCENT_RANK` ma 9/17 ≈ 0,53 ≥ 0,5, więc trafia do 3. Przy `NTILE` koty z remisem mogą też trafić do różnych kwartyli, a przy `PERCENT_RANK` nie.
- **Zad. 14:** remisy na 2. miejscu są uwzględniane, więc w 2006 H2 i 2008 H2 są po 3 koty.
- **Zad. 15:** kwartał to kwartał konkretnego roku (np. 2006 Q3), więc suma narasta tylko tam, gdzie do bandy wstąpiło kilka kotów w tym samym kwartale (SZYBKA i LYSY w 2006 Q3).
