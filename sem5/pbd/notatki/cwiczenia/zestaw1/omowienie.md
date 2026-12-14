# Kartkówka 1

Pliki: `a1–a3.sql` to zadania grupy z poniedziałku, `b1–b3.sql` to nasze zadania z poprawnymi rozwiązaniami (Oracle, oczekiwany wynik w nagłówku).

## Nasza kartkówka a poniedziałek
Te same trzy „sloty” tematyczne i ten sam poziom trudności. W każdym zadaniu zmieniono warunek albo to, co ma wyjść:

| Slot | Poniedziałek | Nasza kartkówka |
|---|---|---|
| porównanie z grupą (a1 ↔ b3) | średnia tej samej płci i funkcji, potem `GROUP BY`/`HAVING` | średnia tej samej funkcji, ale **z innych band** |
| hierarchia (a2 ↔ b2) | poddrzewa i sumy (`CONNECT_BY_ROOT`) | pary (przełożony, podwładny) z **odległością**, z różnych band |
| incydenty × gatunki (a3 ↔ b1) | jedyny w bandzie z danym gatunkiem (`NOT EXISTS`) | ≥ 2 różne gatunki (`COUNT(DISTINCT)`) + **pierwszy** incydent (`ROW_NUMBER`) |

Wniosek: kartkówka 2 w naszej grupie najpewniej powtórzy sloty z poniedziałku (`zestaw2/a1–a3`) z podobnymi przeróbkami. Stąd przewidywania w `zestaw2/b1–b6`.

## a1: porównanie z grupą, a potem liczenie
- **Krok 1:** podzapytanie skorelowane liczy średnią dla tej samej płci i funkcji:
  `x > (SELECT AVG(...) FROM kocury k2 WHERE k2.plec = k.plec AND k2.funkcja = k.funkcja)`
- **Krok 2:** `GROUP BY` banda i `HAVING COUNT(*) >= 2`.
- **Czytaj treść dokładnie:**
  - „średnia kotów o tej samej funkcji” wlicza samego kota;
  - „średnia **innych** kotów” wymaga dodania `AND k2.pseudo <> k.pseudo`;
  - „całkowity przydział” oznacza przydział + extra z `NVL`.
- **Alternatywa:** `AVG(...) OVER (PARTITION BY plec, funkcja)` w podzapytaniu w `FROM`, a filtr piętro wyżej. Funkcji okna nie wolno użyć w `WHERE` tego samego zapytania.

## a2: poddrzewa i agregacja
- **Bez `START WITH`:** każdy kot jest korzeniem swojego poddrzewa. `CONNECT_BY_ROOT pseudo` mówi, do którego poddrzewa należy wiersz.
- **Agregacja:** w podzapytaniu powstają pary (korzeń, kot z jego poddrzewa). Na zewnątrz jest `GROUP BY korzen HAVING COUNT(*) >= 2 AND SUM(...) > 200`.
- **Sam korzeń** też jest w swoim poddrzewie (`LEVEL = 1`). Żeby liczyć tylko podwładnych, dodaj `WHERE LEVEL > 1`.

## a3: „jedyny w grupie”, czyli NOT EXISTS
Ten sam schemat co lista, zad 6 (opisany w `../omowienie.md`): `NOT EXISTS` z warunkiem `K2.pseudo <> K.pseudo` i porównaniem gatunku, nie konkretnego wroga.

## b1–b3
Haczyki każdego zadania są opisane w nagłówku pliku. Najważniejsze:
- **b1:** `HAVING COUNT(DISTINCT gatunek) >= 2` w CTE, dopiero potem `ROW_NUMBER` po dacie i `nr = 1`; wypisujesz `pseudo`, nie `imie`.
- **b2:** Oracle `CONNECT_BY_ROOT` + `LEVEL - 1` + `WHERE LEVEL > 1`.
- **b3:** podzapytanie skorelowane z `k2.funkcja = k.funkcja AND k2.nr_bandy <> k.nr_bandy`.
