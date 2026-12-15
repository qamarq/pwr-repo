# Kartkówka 2: pivot, okna, średnia krocząca

Zakres: lista 4 i to, co było na kartkówce 2 grupy z poniedziałku (`cwiczenia/zestaw2/a1–a3.sql`). Na kartkówce 1 nasza grupa dostała **te same trzy typy zadań co poniedziałek, tylko z innym haczykiem**, więc tutaj spodziewaj się trzech zadań w stylu `zestaw2/a1`, `a2` i `a3`.

ALTER SESSION SET current_schema = c##kotki;

## Co musisz umieć: lista kontrolna

Jeśli umiesz każdy punkt napisać z pamięci, jesteś gotowy.

**Zadanie 1: pivot (jak `zestaw2/a1`, `b1`, `b4`)**

- [ ] kolumna z kategorią: `COUNT(CASE WHEN warunek THEN 1 END)` i `AVG(CASE WHEN warunek THEN x END)` (w `AVG` bez `ELSE`)
- [ ] „zamiast braków 0”: `NVL` na `AVG`, `COUNT` daje 0 sam
- [ ] „wszystkie gatunki/bandy/funkcje”: `LEFT JOIN` od tabeli słownikowej
- [ ] „i wszystkie lata”: siatka `CROSS JOIN` z listą lat (Oracle: `SELECT 2009 FROM dual UNION ALL ...`)
- [ ] złączenia wewnętrzne (`kocury`, `wrogowie_kocurow`, `wrogowie`) **w podzapytaniu**, a do słownika tylko `LEFT JOIN` wyniku
- [ ] `COUNT(kolumna)` zamiast `COUNT(*)` po `LEFT JOIN`

**Zadanie 2: średnia krocząca i łańcuch CTE (jak `zestaw2/a2`, `b2`, `b5`)**

- [ ] `AVG(x) OVER (ORDER BY data, pseudo ROWS BETWEEN N PRECEDING AND 1 PRECEDING)`: N poprzednich, bez bieżącego
- [ ] warianty ramki: `... AND CURRENT ROW` (z bieżącym), `1 FOLLOWING AND N FOLLOWING` (następne)
- [ ] `PARTITION BY` w oknie, gdy średnia ma być „w obrębie bandy/funkcji/gatunku”
- [ ] flaga `CASE WHEN x > srednia THEN 1 ELSE 0 END` w CTE (NULL w pierwszym wierszu daje 0)
- [ ] bazowe: `GROUP BY` + `COUNT(*)` i `SUM(flaga)`
- [ ] rozszerzone: pivot `SUM(CASE WHEN banda = '...' THEN flaga ELSE 0 END)`
- [ ] finalne: procent `ROUND(100.0 * SUM(flaga) / COUNT(*), 2)`, grupowanie po `EXTRACT(YEAR/MONTH ...)`, półrocze `CASE WHEN EXTRACT(MONTH ...) <= 6`, kwartał `CEIL(EXTRACT(MONTH ...) / 3)`
- [ ] okna nie wolno użyć w `WHERE`: liczysz je w CTE, filtrujesz piętro wyżej

**Zadanie 3: LAG/LEAD i ranking (jak `zestaw2/a3`, `b3`, `b6`)**

- [ ] `LAG(imie, 1, 'Zalozyciel') OVER (PARTITION BY grupa ORDER BY data)`, `LEAD` analogicznie
- [ ] różnica dat: `data - LAG(data) OVER (...)` daje dni (w obu bazach)
- [ ] `ROW_NUMBER` / `RANK` / `DENSE_RANK`: 1,2,3,4 / 1,2,2,4 / 1,2,2,3; `RANK() - 1` = ilu ściśle lepszych
- [ ] pusta grupa: `bandy LEFT JOIN kocury`, `NVL(imie, 'Banda Pusta')`, a `LAG`/`RANK` w `CASE WHEN k.pseudo IS NOT NULL`
- [ ] jednoznaczne `ORDER BY` w oknie (data, potem pseudo)

## Plan nauki

1. Przeczytaj sekcję -1 (podstawy: kolejność wykonania, `GROUP BY`, `HAVING`, `ORDER BY`, złączenia), a potem sekcję 0, żeby zrozumieć, co robi pivot, okno i ramka.
2. Napisz **samodzielnie** `cwiczenia/zestaw2/a1–a3.sql` i porównaj z oczekiwanym wynikiem w pliku.
3. Potem `zestaw2/b1–b6.sql`: to te same zadania z innymi haczykami. Przed pisaniem przeczytaj treść i znajdź haczyk (opisane w `cwiczenia/zestaw2/omowienie.md`).
4. Na koniec przejrzyj sekcję 3 („Na co patrzeć przy czytaniu treści”).

Tematy z listy 5 (`RANGE` z interwałem, suma narastająca, `NTILE`) są niżej tylko dla pełności; na tę kartkówkę się ich nie spodziewamy.

## -1. Podstawy: jak działa SELECT

Przykłady są na danych z naszej bazy. Banda 3 (BIALI LOWCY) ma 4 koty:

```text
pseudo   | imie  | plec | funkcja  | nr_bandy | przydzial_myszy | myszy_extra
KURKA    | PUNIA | D    | LOWCZY   |        3 |              61 |
PUSZYSTA | SONIA | D    | MILUSIA  |        3 |              20 |          35
ZERO     | LUCEK | M    | KOT      |        3 |              43 |
ZOMBI    | KOREK | M    | BANDZIOR |        3 |              75 |          13
```

### Kolejność wykonywania

Zapytanie piszesz w jednej kolejności, a baza wykonuje je w innej. To tłumaczy prawie wszystkie błędy typu „kolumna nie istnieje” albo „tu nie wolno”:

| Kolejność wykonania | Klauzula        | Co robi                                |
| ------------------- | --------------- | -------------------------------------- |
| 1                   | `FROM` + `JOIN` | bierze tabele i łączy je w jedną dużą  |
| 2                   | `WHERE`         | wyrzuca **pojedyncze wiersze**         |
| 3                   | `GROUP BY`      | skleja wiersze w grupy                 |
| 4                   | `HAVING`        | wyrzuca **całe grupy**                 |
| 5                   | okna (`OVER`)   | liczą się na tym, co zostało           |
| 6                   | `SELECT`        | wylicza kolumny wyniku i nadaje aliasy |
| 7                   | `ORDER BY`      | sortuje gotowy wynik                   |

Wnioski:

- W `WHERE` nie ma jeszcze grup, więc nie da się tam użyć `COUNT`/`AVG`. Warunek na agregat idzie do `HAVING`.
- W `WHERE` nie ma jeszcze okien, więc warunek na okno wymaga CTE albo podzapytania.
- Aliasy z `SELECT` istnieją dopiero od kroku 6. Dlatego w `WHERE` i `GROUP BY` trzeba powtórzyć wyrażenie (np. `GROUP BY EXTRACT(YEAR FROM data)`), a w `ORDER BY` alias już działa.

### Agregaty: COUNT, SUM, AVG, MIN, MAX

Agregat zamienia wiele wartości w jedną. **Pomija `NULL`** (poza `COUNT(*)`):

```sql
SELECT COUNT(*), COUNT(myszy_extra), SUM(przydzial_myszy), AVG(przydzial_myszy), MAX(przydzial_myszy)
FROM kocury WHERE nr_bandy = 3;
-- 4 | 2 | 199 | 49.75 | 75
```

- `COUNT(*)` liczy wiersze (4), a `COUNT(kolumna)` tylko wiersze, gdzie kolumna nie jest `NULL` (2, bo PUNIA i LUCEK nie mają extra).
- `przydzial_myszy + myszy_extra` daje `NULL`, gdy extra jest `NULL`. Dlatego zawsze `przydzial_myszy + NVL(myszy_extra, 0)`.
- `SUM`/`AVG` z samych `NULL` daje `NULL`, nie 0. Stąd `NVL(SUM(...), 0)`.
- Procent: `ROUND(100 * część / całość, 2)`.

### GROUP BY: kiedy i jak

**Kiedy:** treść mówi „dla każdej bandy / funkcji / roku” i chce **jednego wiersza na grupę** (liczba, suma, średnia).

**Jak:** w `GROUP BY` wpisujesz to, co ma zostać w wierszach. Wszystko inne w `SELECT` musi być w agregacie.

```sql
SELECT nr_bandy, COUNT(*) AS liczba, SUM(przydzial_myszy) AS suma
FROM kocury
GROUP BY nr_bandy;
-- 1 | 4 | 200
-- 2 | 5 | 284
-- 3 | 4 | 199
-- 4 | 5 | 247
```

- **Złota zasada:** każda kolumna w `SELECT` jest albo w `GROUP BY`, albo w agregacie. `SELECT nr_bandy, pseudo, COUNT(*) ... GROUP BY nr_bandy` to błąd (Oracle: `ORA-00979 not a GROUP BY expression`), bo w grupie są 4 różne pseudo i baza nie wie, które pokazać.
- **Kilka kolumn w `GROUP BY`** to grupa dla każdej kombinacji: `GROUP BY nr_bandy, plec` daje 8 wierszy (4 bandy × 2 płcie).
- **Grupowanie po wyrażeniu:** `GROUP BY EXTRACT(YEAR FROM data_incydentu)`, i to samo wyrażenie w `SELECT`.
- **Brak `GROUP BY` + agregat** = cała tabela to jedna grupa, wynik ma jeden wiersz.

### WHERE a HAVING

```sql
SELECT nr_bandy, COUNT(*)
FROM kocury
WHERE plec = 'D'            -- najpierw wyrzuć kocury (wiersze)
GROUP BY nr_bandy
HAVING COUNT(*) >= 2;       -- potem wyrzuć bandy z mniej niż 2 kotkami (grupy)
```

- `WHERE`: warunek na **wiersz** („kot jest kotką”, „incydent w 2009”).
- `HAVING`: warunek na **grupę**, czyli zwykle na agregat („banda ma co najmniej 2 koty”, „suma > 200”).
- Jeśli warunek da się dać do `WHERE`, daj go tam.

### ORDER BY: dwa różne miejsca

1. **Na końcu zapytania:** sortuje wynik. `ORDER BY 1, 2` sortuje po 1. i 2. kolumnie, `DESC` malejąco, a przy remisie decyduje kolejna kolumna. Bez `ORDER BY` kolejność wierszy jest przypadkowa, więc zawsze go dopisuj, gdy treść podaje sortowanie.
2. **W oknie `OVER (... ORDER BY ...)`:** nie sortuje wyniku, tylko mówi, w jakiej kolejności okno ma przechodzić po wierszach (co jest „poprzednie” dla `LAG`, kto jest pierwszy w `RANK`, które wiersze wchodzą do ramki). Każde okno może mieć inny `ORDER BY` i nie ma to związku z sortowaniem wyniku.

Przy `NULL` w sortowaniu: Oracle przy `DESC` daje `NULL` na początku. Zmienia to `NULLS LAST`.

### Złączenia: JOIN a LEFT JOIN

```sql
SELECT b.nazwa, COUNT(*) AS z_gwiazdka, COUNT(k.pseudo) AS z_kolumna
FROM bandy b
LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy
GROUP BY b.nazwa;
-- ROCKERSI | 1 | 0     (reszta band: tyle samo w obu kolumnach)
```

- **`JOIN`** (wewnętrzny) zostawia tylko pary, które pasują. ROCKERSI nie mają kotów, więc znikają.
- **`LEFT JOIN`** zostawia każdy wiersz z lewej tabeli. Jeśli nic nie pasuje, prawa strona to `NULL`. ROCKERSI zostają z jednym wierszem pełnym `NULL`.
- Dlatego po `LEFT JOIN` liczysz `COUNT(k.pseudo)` (0), a nie `COUNT(*)` (1, bo liczy ten pusty wiersz).
- **Warunek na prawą tabelę w `ON` czy w `WHERE`:**
  - `LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy AND k.plec = 'D'`: ROCKERSI zostają z 0 kotek (5 wierszy).
  - `LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy WHERE k.plec = 'D'`: `WHERE` wyrzuca pusty wiersz ROCKERSÓW, bo `NULL = 'D'` nie jest prawdą (4 wiersze). `LEFT JOIN` zamienia się w zwykły `JOIN`.
- **Łańcuch złączeń:** po `LEFT JOIN` kolejny zwykły `JOIN` też wycina wiersze z `NULL`. Zwykłe złączenia schowaj w podzapytaniu i dopiero je dołącz przez `LEFT JOIN`.
- **`CROSS JOIN`**: każdy z każdym, bez warunku. Służy do budowy siatki (5 gatunków × 3 lata = 15 wierszy).

### CASE, NVL i daty

```sql
CASE WHEN warunek1 THEN wynik1
     WHEN warunek2 THEN wynik2
     ELSE wynik_domyslny END          -- bez ELSE: NULL
NVL(x, 0)                             -- NULL zamień na 0
EXTRACT(YEAR FROM data)               -- też MONTH, DAY
data2 - data1                         -- liczba dni
```

- `CASE` sprawdza warunki po kolei i bierze pierwszy prawdziwy.
- Porównanie z `NULL` (`= NULL`, `> NULL`) nigdy nie jest prawdą. Sprawdza się `IS NULL` / `IS NOT NULL`.
- W Oracle tekst w `''`, nazwy z małymi literami lub spacjami w `""`.

#### Ściąga: daty

Zasada: **późniejsza data minus wcześniejsza = liczba dni**. Odwrotnie wychodzi liczba ujemna.

| Co potrzebujesz              | Oracle                                                   |
| ---------------------------- | -------------------------------------------------------- |
| dzisiaj                      | `TRUNC(SYSDATE)`                                         |
| konkretna data               | `DATE '2025-01-01'`                                      |
| staż w dniach (do dziś)      | `TRUNC(SYSDATE) - w_stadku_od`                           |
| staż w dniach na dany dzień  | `DATE '2025-01-01' - w_stadku_od`                        |
| staż w momencie incydentu    | `wk.data_incydentu - k.w_stadku_od`                      |
| dni od poprzedniego w grupie | `d - LAG(d) OVER (PARTITION BY ... ORDER BY d)`          |
| pełne lata stażu             | `TRUNC(MONTHS_BETWEEN(SYSDATE, w_stadku_od) / 12)`       |
| rok / miesiąc / dzień        | `EXTRACT(YEAR FROM d)` (też `MONTH`, `DAY`)              |
| kwartał                      | `CEIL(EXTRACT(MONTH FROM d) / 3)` albo `TO_CHAR(d, 'Q')` |
| półrocze                     | `CASE WHEN EXTRACT(MONTH FROM d) <= 6 THEN 1 ELSE 2 END` |
| filtr na rok                 | `WHERE EXTRACT(YEAR FROM d) = 2009`                      |

Przykład (ZERO, w stadzie od 2010-03-01): 6132 dni stażu i 16 pełnych lat (stan na dziś), 1. kwartał, 1. półrocze.

- **Oracle `SYSDATE` ma też godzinę**, więc `SYSDATE - w_stadku_od` daje ułamek (np. `9113.74`). Dlatego `TRUNC(SYSDATE)`.
- **Grupowanie po roku/miesiącu:** to samo wyrażenie w `SELECT` i w `GROUP BY` (alias w `GROUP BY` nie działa w Oracle).
- **Wyświetlanie dat w sqlplus:** `ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';`.

### Podzapytanie i CTE

Wynik zapytania to też tabela, więc można go użyć dalej:

```sql
WITH srednie AS (                                -- CTE: nazwane podzapytanie
    SELECT nr_bandy, AVG(przydzial_myszy) AS sr FROM kocury GROUP BY nr_bandy
)
SELECT k.pseudo, k.przydzial_myszy, s.sr
FROM kocury k JOIN srednie s ON s.nr_bandy = k.nr_bandy
WHERE k.przydzial_myszy > s.sr;
```

- **CTE (`WITH`)** to podzapytanie z nazwą, czytane z góry na dół. Kolejne CTE mogą korzystać z poprzednich (`WITH a AS (...), b AS (SELECT ... FROM a)`).
- **Podzapytanie skorelowane** w `WHERE` odwołuje się do wiersza z zewnątrz (`WHERE x > (SELECT AVG(...) FROM kocury k2 WHERE k2.nr_bandy = k.nr_bandy)`) i liczy się osobno dla każdego wiersza.
- Używasz ich, gdy coś trzeba policzyć **przed** kolejnym krokiem: okno przed filtrem, flagę przed `GROUP BY`, grupę przed porównaniem.

### Szablon do każdego zadania

1. Co ma być **jednym wierszem** wyniku? (kot, banda, banda+rok) → to idzie do `GROUP BY` albo jest to tabela, od której zaczynasz.
2. Czy mają być **wszystkie** bandy/funkcje/lata, także puste? → zaczynasz od słownika i `LEFT JOIN` (albo siatka `CROSS JOIN`).
3. Jakie **kolumny** mają wyjść i czy któreś to kategorie „w kolumnach”? → pivot przez `CASE`.
4. Czy coś zależy od **sąsiednich wierszy** albo pozycji w grupie? → okno (`LAG`, `RANK`, `AVG OVER`), w CTE, jeśli potem filtrujesz lub grupujesz.
5. Gdzie mogą wyjść **`NULL`**? → `NVL`, `COUNT(kolumna)`, `CASE WHEN ... IS NOT NULL`.
6. Na koniec **`ORDER BY`** zgodnie z treścią.

## 0. Co tu się w ogóle dzieje

Wszystkie przykłady są na prawdziwych danych z naszej bazy. Przy każdym jest kod i jego wynik, więc możesz go wkleić do bazy i porównać. Kod jest w Oracle.

### Pivot: „obróć tabelę”

**Krok 1, dane wąskie (bez pivotu).** Jeden wiersz to jeden incydent. Dla gatunku PIES w 2009 roku są trzy incydenty:

```sql
SELECT w.gatunek, EXTRACT(YEAR FROM wk.data_incydentu) AS rok, w.stopien_wrogosci AS agresja
FROM wrogowie_kocurow wk
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
WHERE w.gatunek = 'PIES' AND EXTRACT(YEAR FROM wk.data_incydentu) = 2009;
```

```text
gatunek | rok  | agresja
PIES    | 2009 |       2
PIES    | 2009 |       1
PIES    | 2009 |      10
```

**Krok 2, co robi `CASE`.** Ten sam `SELECT` z dwiema dodatkowymi kolumnami. Każda zostawia tylko „swoje” wartości, a resztę zamienia na `NULL` (puste pole):

```sql
SELECT w.gatunek, EXTRACT(YEAR FROM wk.data_incydentu) AS rok, w.stopien_wrogosci AS agresja,
       CASE WHEN w.stopien_wrogosci BETWEEN 1 AND 4  THEN w.stopien_wrogosci END AS niski,
       CASE WHEN w.stopien_wrogosci BETWEEN 9 AND 10 THEN w.stopien_wrogosci END AS wysoki
FROM wrogowie_kocurow wk
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
WHERE w.gatunek = 'PIES' AND EXTRACT(YEAR FROM wk.data_incydentu) = 2009;
```

```text
gatunek | rok  | agresja | niski | wysoki
PIES    | 2009 |       2 |     2 |
PIES    | 2009 |       1 |     1 |
PIES    | 2009 |      10 |       |     10
```

**Krok 3, pivot (dane szerokie).** Dokładamy `GROUP BY gatunek, rok`, który skleja trzy wiersze w jeden, a na kolumny z kroku 2 nakładamy agregaty. Agregaty pomijają `NULL`, więc każdy liczy tylko swoją kategorię:

```sql
SELECT w.gatunek, EXTRACT(YEAR FROM wk.data_incydentu) AS rok,
       COUNT(CASE WHEN w.stopien_wrogosci BETWEEN 1 AND 4  THEN 1 END) AS niski_liczba,
       COUNT(CASE WHEN w.stopien_wrogosci BETWEEN 9 AND 10 THEN 1 END) AS wysoki_liczba,
       ROUND(AVG(CASE WHEN w.stopien_wrogosci BETWEEN 1 AND 4  THEN w.stopien_wrogosci END), 2) AS niski_srednia,
       ROUND(AVG(CASE WHEN w.stopien_wrogosci BETWEEN 9 AND 10 THEN w.stopien_wrogosci END), 2) AS wysoki_srednia
FROM wrogowie_kocurow wk
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
WHERE w.gatunek = 'PIES' AND EXTRACT(YEAR FROM wk.data_incydentu) = 2009
GROUP BY w.gatunek, EXTRACT(YEAR FROM wk.data_incydentu);
```

```text
gatunek | rok  | niski_liczba | wysoki_liczba | niski_srednia | wysoki_srednia
PIES    | 2009 |            2 |             1 |          1.50 |          10.00
```

- `niski_liczba` = 2, bo w kolumnie `niski` z kroku 2 są dwie wartości (2 i 1).
- `niski_srednia` = (2 + 1) / 2 = 1.50; `NULL` z trzeciego wiersza nie wchodzi do średniej.
- `wysoki_liczba` = 1 i `wysoki_srednia` = 10.

Tyle wynosi cały „pivot”: **`GROUP BY` po tym, co ma zostać w wierszach, i agregat z `CASE` na każdą kolumnę**. Na kartkówce usuwasz `WHERE` i dostajesz wszystkie gatunki i lata naraz. Oracle `PIVOT` robi to samo krótszym zapisem.

### Okno: agregat, który nie zwija wierszy

**`GROUP BY`** zamienia grupę w jeden wiersz:

```sql
SELECT nr_bandy, ROUND(AVG(przydzial_myszy + NVL(myszy_extra, 0)), 2) AS srednia
FROM kocury
WHERE nr_bandy = 3
GROUP BY nr_bandy;
```

```text
nr_bandy | srednia
       3 |   61.75
```

**Okno (`OVER`)** liczy to samo, ale **dokleja wynik do każdego wiersza**. Koty nie znikają:

```sql
SELECT pseudo, przydzial_myszy + NVL(myszy_extra, 0) AS zjada,
       ROUND(AVG(przydzial_myszy + NVL(myszy_extra, 0)) OVER (PARTITION BY nr_bandy), 2) AS srednia_bandy
FROM kocury
WHERE nr_bandy = 3
ORDER BY zjada DESC;
```

```text
pseudo   | zjada | srednia_bandy
ZOMBI    |    88 |         61.75
KURKA    |    61 |         61.75
PUSZYSTA |    55 |         61.75
ZERO     |    43 |         61.75
```

Dzięki temu w jednym wierszu masz naraz wartość kota i wartość jego grupy, np. „czy kot je więcej niż średnia bandy”. `PARTITION BY nr_bandy` liczy osobno dla każdej bandy. Dla band 3 i 4 (`WHERE nr_bandy IN (3, 4)`) średnia jest inna w każdej bandzie:

```text
pseudo   | nr_bandy | zjada | srednia_bandy
ZOMBI    |        3 |    88 |         61.75
...
RAFA     |        4 |    65 |         49.40
MAN      |        4 |    51 |         49.40
...
```

Trzy części `OVER (...)`:

- **`PARTITION BY`**: w jakich grupach liczyć (osobno każda banda). Bez tego cała tabela jest jedną grupą.
- **`ORDER BY`**: w jakiej kolejności ułożyć wiersze w grupie. Potrzebne, kiedy liczy się coś „po kolei”: poprzedni wiersz, numer, sumę do tej pory.
- **Ramka (`ROWS`)**: które wiersze, licząc od bieżącego, wchodzą do obliczenia.

### Ramka: które wiersze bierzemy

Pierwsze sześć incydentów, ułożonych po dacie, i trzy ramki naraz:

```sql
SELECT wk.data_incydentu AS data, w.stopien_wrogosci AS agresja,
       SUM(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                     ROWS UNBOUNDED PRECEDING) AS narastajaco,
       ROUND(AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS srednia_3_ostatnie,
       ROUND(AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                           ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING), 2) AS srednia_poprzednich
FROM wrogowie_kocurow wk
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
ORDER BY wk.data_incydentu, wk.pseudo
FETCH FIRST 6 ROWS ONLY;
```

```text
data       | agresja | narastajaco | srednia_3_ostatnie | srednia_poprzednich
2004-10-13 |      10 |          10 |              10.00 |
2005-03-07 |       7 |          17 |               8.50 |               10.00
2005-03-29 |      10 |          27 |               9.00 |                8.50
2006-09-12 |       1 |          28 |               6.00 |                9.00
2007-03-07 |       5 |          33 |               5.33 |                7.00
2007-06-12 |      10 |          43 |               5.33 |                6.60
```

- **`narastajaco`** (`ROWS UNBOUNDED PRECEDING`): od pierwszego wiersza do bieżącego. W 4. wierszu: 10 + 7 + 10 + 1 = 28.
- **`srednia_3_ostatnie`** (`2 PRECEDING AND CURRENT ROW`): dwa wiersze wcześniej plus bieżący. W 4. wierszu: (7 + 10 + 1) / 3 = 6. Na początku okno jest krótsze, więc w 1. wierszu średnia to po prostu 10.
- **`srednia_poprzednich`** (`10 PRECEDING AND 1 PRECEDING`): do 10 wierszy wcześniej, **bez bieżącego**. W 4. wierszu: (10 + 7 + 10) / 3 = 9. W 1. wierszu nie ma nic przed nim, więc pole jest puste (`NULL`). Tego właśnie chciało Question 2.

`FETCH FIRST 6 ROWS ONLY` tylko ucina wynik do 6 wierszy na potrzeby przykładu . Okna liczą się przed ucięciem.

### LAG: „poprzedni wiersz”

```sql
SELECT b.nazwa AS banda, k.imie, k.w_stadku_od,
       LAG(k.imie) OVER (PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od) AS poprzednik,
       k.w_stadku_od - LAG(k.w_stadku_od) OVER (PARTITION BY k.nr_bandy ORDER BY k.w_stadku_od) AS dni
FROM kocury k
JOIN bandy b ON b.nr_bandy = k.nr_bandy
WHERE k.nr_bandy = 3
ORDER BY k.w_stadku_od;
```

```text
banda       | imie  | w_stadku_od | poprzednik | dni
BIALI LOWCY | KOREK | 2004-03-16  |            |
BIALI LOWCY | PUNIA | 2008-01-01  | KOREK      | 1386
BIALI LOWCY | LUCEK | 2010-03-01  | PUNIA      |  790
BIALI LOWCY | SONIA | 2010-11-18  | LUCEK      |  262
```

`LAG(imie)` bierze imię z poprzedniego wiersza w bandzie (w kolejności `w_stadku_od`). Pierwszy w bandzie nie ma poprzednika, więc dostaje `NULL`. `LAG(imie, 1, 'Zalozyciel')` podmienia ten `NULL` na tekst. `dni` to data kota minus data poprzednika. `LEAD` działa tak samo, tylko patrzy na następny wiersz.

### Ranking: które miejsce

Trzy funkcje na tych samych danych. Banda 4 ma dwa remisy (51 i 40):

```sql
SELECT pseudo, przydzial_myszy + NVL(myszy_extra, 0) AS zjada,
       ROW_NUMBER() OVER (ORDER BY przydzial_myszy + NVL(myszy_extra, 0) DESC, pseudo) AS row_number,
       RANK()       OVER (ORDER BY przydzial_myszy + NVL(myszy_extra, 0) DESC) AS rank,
       DENSE_RANK() OVER (ORDER BY przydzial_myszy + NVL(myszy_extra, 0) DESC) AS dense_rank
FROM kocury
WHERE nr_bandy = 4
ORDER BY zjada DESC, pseudo;
```

```text
pseudo | zjada | row_number | rank | dense_rank
RAFA   |    65 |          1 |    1 |          1
DAMA   |    51 |          2 |    2 |          2
MAN    |    51 |          3 |    2 |          2
MALY   |    40 |          4 |    4 |          3
UCHO   |    40 |          5 |    4 |          3
```

- **`ROW_NUMBER`**: zawsze różne numery; remis rozstrzyga drugi klucz (tu `pseudo`).
- **`RANK`**: remis = to samo miejsce, a potem dziura (po dwóch drugich miejscach jest 4).
- **`DENSE_RANK`**: remis = to samo miejsce, bez dziury (po dwóch drugich jest 3).
- **`RANK() - 1`** = ilu kotów je ściśle więcej: MALY ma `RANK` 4, więc przed nim są 3 koty (RAFA, DAMA, MAN).

Z `PARTITION BY nr_bandy` numeracja zaczyna się od 1 w każdej bandzie osobno.

### Dlaczego CTE

Okna liczą się prawie na samym końcu zapytania, po `WHERE` i `GROUP BY`. Dlatego tak się nie da:

```sql
SELECT pseudo, ROW_NUMBER() OVER (PARTITION BY nr_bandy ORDER BY przydzial_myszy DESC) AS nr
FROM kocury
WHERE ROW_NUMBER() OVER (PARTITION BY nr_bandy ORDER BY przydzial_myszy DESC) = 1;
-- ERROR: window functions are not allowed in WHERE
```

Rozwiązanie: policzyć okno w `WITH ... AS (...)` (CTE), a potem traktować wynik jak zwykłą tabelę:

```sql
WITH numerowane AS (
    SELECT nr_bandy, pseudo, przydzial_myszy,
           ROW_NUMBER() OVER (PARTITION BY nr_bandy ORDER BY przydzial_myszy DESC) AS nr
    FROM kocury
)
SELECT nr_bandy, pseudo, przydzial_myszy
FROM numerowane
WHERE nr = 1
ORDER BY nr_bandy;
```

```text
nr_bandy | pseudo | przydzial_myszy
       1 | TYGRYS |             103
       2 | LYSY   |              72
       3 | ZOMBI  |              75
       4 | RAFA   |              65
```

Question 2 to dokładnie taki łańcuch: CTE z oknem → CTE z flagą 0/1 → zwykły `GROUP BY`.

## 1. Ściąga

### Pivot (wiersze → kolumny)

Każda kolumna wynikowa to agregat z `CASE` w środku. Działa wszędzie i to jest wersja „na pewno”.

```sql
COUNT(CASE WHEN x BETWEEN 1 AND 4 THEN 1 END)            -- liczba, brak = 0 samo z siebie
AVG(CASE WHEN x BETWEEN 1 AND 4 THEN x END)              -- średnia, brak = NULL
NVL(AVG(CASE ... END), 0)                                -- „zamiast brakujących wartości 0”
SUM(CASE WHEN banda = 'X' THEN wartosc ELSE 0 END)       -- ELSE 0 → 0 zamiast NULL
```

- **`COUNT` a `SUM` przy liczeniu:** `COUNT(CASE ... THEN 1 END)` daje 0 dla pustej komórki, a `SUM(CASE ... THEN 1 END)` daje `NULL`.
- **`AVG` z `ELSE 0` jest błędem**, bo zera wchodzą do średniej. W `CASE` dla `AVG` nie może być `ELSE`.
- **Oracle `PIVOT`:**
  ```sql
  SELECT * FROM (SELECT rok, nazwa, wartosc FROM ...)
  PIVOT (SUM(wartosc) FOR nazwa IN ('CZARNI RYCERZE' AS cr, 'BIALI LOWCY' AS bl))
  ```
  Grupuje po wszystkich kolumnach źródła poza agregowaną i tą z `FOR`, więc w źródle mają być tylko potrzebne kolumny. Brak danych daje `NULL`, stąd `NVL(cr, 0)` w zewnętrznym `SELECT`.
- **`PIVOT` czy `CASE`:** na kartkówce szybciej i bezpieczniej `CASE`, bo od razu widać, co liczy każda kolumna.
- **„Wszystkie gatunki / lata / bandy”:** najpierw siatka wszystkich kombinacji (`CROSS JOIN` gatunków z latami), potem `LEFT JOIN` do danych. Sam `LEFT JOIN` nie stworzy wiersza dla roku, w którym nic się nie stało.

### Unpivot (kolumny → wiersze)

- **Oracle:** `UNPIVOT (wartosc FOR kolumna IN (a AS 'A', b AS 'B'))`. Domyślnie pomija `NULL`, a `UNPIVOT INCLUDE NULLS` je zostawia.

### Okno: `funkcja() OVER (PARTITION BY ... ORDER BY ... ramka)`

- **`PARTITION BY`:** dzieli na grupy, ale **nie zwija wierszy** jak `GROUP BY`.
- **`ORDER BY` w oknie:** kolejność w partycji, potrzebna dla `LAG`, rankingów i sum narastających.
- **Okna nie wolno używać w `WHERE`** (błąd: `window functions are not allowed in WHERE`). Okno liczy się w CTE albo podzapytaniu, a filtruje piętro wyżej (sekcja 19.5).
- **Okno na agregacie:** `SUM(COUNT(*)) OVER ()` to suma wszystkich grup, więc udział procentowy to `100.0 * COUNT(*) / SUM(COUNT(*)) OVER ()`.

### Ramki

| Zapis                                                          | Znaczenie                                                                  |
| -------------------------------------------------------------- | -------------------------------------------------------------------------- |
| brak ramki, jest `ORDER BY`                                    | `RANGE UNBOUNDED PRECEDING`: od początku do bieżącego **razem z remisami** |
| `ROWS UNBOUNDED PRECEDING`                                     | suma narastająca wiersz po wierszu                                         |
| `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW`                     | średnia z 3 ostatnich wierszy (z bieżącym)                                 |
| `ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING`                    | 10 **poprzednich** wierszy, **bez** bieżącego                              |
| `RANGE BETWEEN 365 PRECEDING AND CURRENT ROW` (kolumna `DATE`) | wszystko z ostatnich 365 dni (liczba przy dacie to dni)                    |
| `GROUPS BETWEEN 1 PRECEDING AND CURRENT ROW`                   | bieżąca grupa równych wartości i poprzednia                                |

- **`ROWS`** liczy fizyczne wiersze, a **`RANGE`** wartości kolumny z `ORDER BY`. Średnia z „3 dni” i z „3 ostatnich wpisów” to różne rzeczy.
- **Pułapka domyślnej ramki:** przy dwóch wierszach z tą samą datą suma narastająca od razu wlicza oba. Żeby iść wiersz po wierszu: `ROWS UNBOUNDED PRECEDING` i jednoznaczne `ORDER BY` (np. data i pseudo).
- **Ramka bez bieżącego wiersza** (`... AND 1 PRECEDING`) daje `NULL` w pierwszym wierszu, bo okno jest puste.

### Funkcje pozycyjne i rankingowe

```sql
LAG(kolumna, 1, domyslna) OVER (PARTITION BY ... ORDER BY ...)   -- poprzedni wiersz, domyslna gdy go nie ma
LEAD(kolumna) OVER (...)                                          -- następny wiersz
data - LAG(data) OVER (...)                                       -- liczba dni między wierszami
ROW_NUMBER()  -- 1,2,3,4  zawsze różne
RANK()        -- 1,2,2,4  remis zajmuje miejsce, potem dziura
DENSE_RANK()  -- 1,2,2,3  bez dziur
RANK() - 1    -- ile wierszy w partycji ma ŚCIŚLE większą wartość
```

`LAG` z wartością domyślną musi mieć zgodny typ: `LAG(imie, 1, 'Zalozyciel')` działa, ale `LAG(data, 1, 'brak')` już nie.

### Wzorce z sekcji 19 wykładu

1. **Top-N w grupie:** `ROW_NUMBER() OVER (PARTITION BY grupa ORDER BY wartosc DESC)` w CTE, potem `WHERE rn <= N`. Z remisami zamiast tego `RANK()`.
2. **Suma narastająca:** `SUM(x) OVER (PARTITION BY grupa ORDER BY data ROWS UNBOUNDED PRECEDING)`.
3. **Średnia krocząca:** `AVG(x) OVER (ORDER BY data RANGE BETWEEN n PRECEDING AND CURRENT ROW)`.
4. **Rok do roku:** `LAG(suma) OVER (ORDER BY rok)` na rocznych sumach z CTE, zmiana w % = `100 * (suma - LAG) / LAG`.
5. **Filtr po oknie:** okno w CTE, `WHERE` w zapytaniu zewnętrznym.
6. **Pivot z udziałem i rankingiem:** `COUNT(CASE …)` na kolumny, `SUM(COUNT(*)) OVER ()` na udział, `DENSE_RANK() OVER (ORDER BY COUNT(*) DESC)` na pozycję.

## 2. Zadania z kartkówki innej grupy

„Poziom wrogości” i „poziom agresji” to `wrogowie.stopien_wrogosci`. Tabeli `Historia_incydentow` w naszej bazie nie ma, a zadania i tak zabraniają jej używać. Wszystko sprawdzone w Oracle.

### Question 1: incydenty wg gatunku i lat, kategorie w kolumnach

Krok po kroku:

1. `(SELECT DISTINCT gatunek FROM wrogowie)` daje listę wszystkich 5 gatunków.
2. `CROSS JOIN` z latami 2009–2011 daje siatkę 5 × 3 = 15 wierszy. Każda kombinacja istnieje, nawet jeśli nic się w niej nie stało.
3. Podzapytanie `i` to incydenty z gatunkiem wroga, jego agresją i rokiem.
4. `LEFT JOIN` dokleja incydenty do pasującego wiersza siatki. Kombinacja bez incydentów zostaje z jednym wierszem pełnym `NULL`.
5. `GROUP BY gatunek, rok` skleja wszystko z powrotem w 15 wierszy, a `COUNT/AVG(CASE ...)` rozkłada incydenty na kolumny kategorii, jak w sekcji 0.
6. `COUNT` z samych `NULL` daje 0, ale `AVG` daje `NULL`, więc średnie dostają `NVL(..., 0)`.

Pułapki: „wszystkie gatunki” to siatka gatunki × lata (`CROSS JOIN`), a nie sam `LEFT JOIN`. Incydenty trzeba złączyć z wrogami w podzapytaniu, zanim trafią do `LEFT JOIN`. Średnie dostają `NVL(..., 0)`, a liczniki `COUNT(CASE)` dają 0 same.

```sql
SELECT g.gatunek, r.rok,
       COUNT(CASE WHEN i.agresja BETWEEN 1 AND 4 THEN 1 END)  AS niski_liczba,
       COUNT(CASE WHEN i.agresja BETWEEN 5 AND 8 THEN 1 END)  AS sredni_liczba,
       COUNT(CASE WHEN i.agresja BETWEEN 9 AND 10 THEN 1 END) AS wysoki_liczba,
       NVL(ROUND(AVG(CASE WHEN i.agresja BETWEEN 1 AND 4 THEN i.agresja END), 2), 0)  AS niski_srednia,
       NVL(ROUND(AVG(CASE WHEN i.agresja BETWEEN 5 AND 8 THEN i.agresja END), 2), 0)  AS sredni_srednia,
       NVL(ROUND(AVG(CASE WHEN i.agresja BETWEEN 9 AND 10 THEN i.agresja END), 2), 0) AS wysoki_srednia
FROM (SELECT DISTINCT gatunek FROM wrogowie) g
CROSS JOIN (SELECT 2009 AS rok FROM dual UNION ALL SELECT 2010 FROM dual UNION ALL SELECT 2011 FROM dual) r
LEFT JOIN (SELECT w.gatunek, w.stopien_wrogosci AS agresja, EXTRACT(YEAR FROM wk.data_incydentu) AS rok
           FROM wrogowie_kocurow wk
           JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga) i
       ON i.gatunek = g.gatunek AND i.rok = r.rok
GROUP BY g.gatunek, r.rok
ORDER BY g.gatunek, r.rok;
```

```text
 gatunek  | rok  | niski_liczba | sredni_liczba | wysoki_liczba | niski_srednia | sredni_srednia | wysoki_srednia
----------+------+--------------+---------------+---------------+---------------+----------------+----------------
 CZLOWIEK | 2009 |            0 |             0 |             2 |             0 |              0 |          10.00
 CZLOWIEK | 2010 |            0 |             0 |             0 |             0 |              0 |              0
 CZLOWIEK | 2011 |            0 |             1 |             0 |             0 |           7.00 |              0
 KOGUT    | 2009 |            0 |             0 |             0 |             0 |              0 |              0
 KOGUT    | 2010 |            1 |             0 |             0 |          3.00 |              0 |              0
 KOGUT    | 2011 |            0 |             0 |             0 |             0 |              0 |              0
 LIS      | 2009 |            0 |             0 |             0 |             0 |              0 |              0
 LIS      | 2010 |            0 |             0 |             0 |             0 |              0 |              0
 LIS      | 2011 |            0 |             1 |             0 |             0 |           5.00 |              0
 PIES     | 2009 |            2 |             0 |             1 |          1.50 |              0 |          10.00
 PIES     | 2010 |            1 |             0 |             0 |          4.00 |              0 |              0
 PIES     | 2011 |            0 |             0 |             0 |             0 |              0 |              0
 SOSNA    | 2009 |            0 |             0 |             0 |             0 |              0 |              0
 SOSNA    | 2010 |            1 |             0 |             0 |          1.00 |              0 |              0
 SOSNA    | 2011 |            0 |             0 |             0 |             0 |              0 |              0
```

### Question 2: incydent a średnia z 10 poprzednich

Krok po kroku:

1. **CTE `incydenty`:** każdy incydent dostaje agresję (z `wrogowie`) i bandę (z `kocury`). Okno `AVG(...) OVER (ORDER BY data ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING)` dopisuje do każdego incydentu średnią agresję 10 incydentów, które były przed nim (tabela ramek w sekcji 0, kolumna `srednia_poprzednich`).
2. **CTE `oznaczone`:** `CASE` zamienia porównanie na flagę: 1, gdy incydent był ostrzejszy niż ta średnia, i 0 w przeciwnym razie. Dokleja też nazwę bandy.
3. **Bazowe:** zwykły `GROUP BY banda, rok`. `COUNT(*)` to wszystkie incydenty, a `COUNT(CASE ...)` tylko te spełniające warunek.
4. **Rozszerzone:** ten sam `GROUP BY`, ale tylko po roku, a bandy idą do kolumn przez pivot `SUM(CASE ...)`. Suma flag 0/1 to liczba incydentów z flagą 1.
5. **Finalne:** `GROUP BY` banda, rok, miesiąc. Średnia z flag 0/1 to ułamek trafień, więc `100.0 * SUM(wyzszy) / COUNT(*)` to procent.

Średnia musi być liczona **przed** filtrowaniem i grupowaniem, na wszystkich incydentach naraz. Dlatego okno siedzi w pierwszym CTE, a grupowanie dopiero na końcu.

Klucz to ramka `ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING`, czyli 10 poprzednich incydentów **bez** bieżącego. Kolejność musi być jednoznaczna (data, potem pseudo). Pierwszy incydent nie ma poprzedników, więc średnia to `NULL`, porównanie z `NULL` nie jest prawdą i `CASE` daje 0.

Treść jest niespójna: w CTE bazowym „szukane” to incydenty, przy których **średnia > agresja** (incydent łagodniejszy od średniej), a w rozszerzonym i finalnym liczą się incydenty o **agresji > średnia** (flaga 1). Zrobiłem dosłownie według treści. Jeśli na kartkówce trafi się to samo, warto dopisać założenie w komentarzu.

CTE wspólne dla wszystkich trzech części:

```sql
WITH incydenty AS (
    SELECT wk.data_incydentu, k.nr_bandy, w.stopien_wrogosci AS agresja,
           AVG(w.stopien_wrogosci) OVER (ORDER BY wk.data_incydentu, wk.pseudo
                                         ROWS BETWEEN 10 PRECEDING AND 1 PRECEDING) AS srednia_10
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    JOIN kocury k ON k.pseudo = wk.pseudo
), oznaczone AS (
    SELECT i.*, b.nazwa,
           CASE WHEN i.agresja > i.srednia_10 THEN 1 ELSE 0 END AS wyzszy
    FROM incydenty i
    JOIN bandy b ON b.nr_bandy = i.nr_bandy
)
```

**Bazowe** (rok dodany, bo „roczna liczba” bez roku nie ma sensu):

```sql
SELECT nazwa AS nazwa_bandy, EXTRACT(YEAR FROM data_incydentu) AS rok,
       COUNT(*) AS roczna_liczba_incydentow,
       COUNT(CASE WHEN srednia_10 > agresja THEN 1 END) AS liczba_szukanych_incydentow
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1, 2;
```

```text
   nazwa_bandy   | rok  | roczna_liczba_incydentow | liczba_szukanych_incydentow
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
```

**Rozszerzone** (pivot band na kolumny):

```sql
SELECT EXTRACT(YEAR FROM data_incydentu) AS rok,
       SUM(CASE WHEN nazwa = 'CZARNI RYCERZE'  THEN wyzszy ELSE 0 END) AS liczba_czarni_rycerze,
       SUM(CASE WHEN nazwa = 'BIALI LOWCY'     THEN wyzszy ELSE 0 END) AS liczba_biali_lowcy,
       SUM(CASE WHEN nazwa = 'LACIACI MYSLIWI' THEN wyzszy ELSE 0 END) AS liczba_laciaci_mysliwi
FROM oznaczone
GROUP BY EXTRACT(YEAR FROM data_incydentu)
ORDER BY 1;
```

W Oracle można też natywnym `PIVOT`:

```sql
SELECT rok, NVL(cr, 0) liczba_czarni_rycerze, NVL(bl, 0) liczba_biali_lowcy, NVL(lm, 0) liczba_laciaci_mysliwi
FROM (SELECT EXTRACT(YEAR FROM data_incydentu) rok, nazwa, wyzszy FROM oznaczone)
PIVOT (SUM(wyzszy) FOR nazwa IN ('CZARNI RYCERZE' cr, 'BIALI LOWCY' bl, 'LACIACI MYSLIWI' lm))
ORDER BY rok;
```

```text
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
```

**Finalne** (procent na bandę i miesiąc): flaga 0/1 sprawia, że `SUM(wyzszy)` to liczba trafień, więc procent to `100.0 * SUM / COUNT`.

```sql
SELECT nazwa AS nazwa_bandy,
       EXTRACT(YEAR FROM data_incydentu) AS rok,
       EXTRACT(MONTH FROM data_incydentu) AS miesiac,
       ROUND(100.0 * SUM(wyzszy) / COUNT(*), 2) AS procent_wyzszych
FROM oznaczone
GROUP BY nazwa, EXTRACT(YEAR FROM data_incydentu), EXTRACT(MONTH FROM data_incydentu)
ORDER BY 1, 2, 3;
```

```text
   nazwa_bandy   | rok  | miesiac | procent_wyzszych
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
```

### Question 3: poprzednik w bandzie i liczba lepszych kotów

Krok po kroku:

1. `bandy LEFT JOIN kocury` daje jeden wiersz na kota i jeden pusty wiersz dla ROCKERSÓW.
2. Wszystkie okna mają `PARTITION BY nr_bandy`, więc każda banda jest liczona osobno.
3. `LAG(imie) OVER (... ORDER BY w_stadku_od)` bierze imię z poprzedniego wiersza w bandzie, czyli kota przyjętego tuż wcześniej (sekcja 0, „LAG”).
4. `w_stadku_od - LAG(w_stadku_od)` to ta sama sztuczka na datach. Różnica dat daje liczbę dni.
5. `RANK() OVER (... ORDER BY całkowity DESC) - 1` to liczba kotów w bandzie o większym przydziale (sekcja 0, „Ranking”). To okno ma inny `ORDER BY` niż `LAG` i to jest w porządku: każde okno układa wiersze po swojemu.
6. Nie ma `GROUP BY`, bo okna nie zwijają wierszy i każdy kot zostaje osobnym wierszem.

Pułapki:

- **Pusta banda:** `bandy LEFT JOIN kocury`, a `NVL(k.imie, 'Banda Pusta')`.
- **`LAG` dla pustej bandy:** wartość domyślna daje „Założyciel” także dla pustej bandy, dlatego `LAG` siedzi w `CASE WHEN k.pseudo IS NOT NULL`. To samo dotyczy liczby lepszych kotów.
- **Dni spokoju:** różnica dwóch dat daje od razu liczbę dni. Dla założyciela wychodzi `NULL`.
- **Liczba lepszych:** `RANK() - 1` to liczba kotów w bandzie o ściśle większym przydziale (remisy się nie liczą). Alternatywa to podzapytanie skorelowane `(SELECT COUNT(*) FROM kocury k2 WHERE k2.nr_bandy = k.nr_bandy AND całkowity_k2 > całkowity_k)`.

```sql
SELECT b.nazwa AS nazwa_bandy,
       NVL(k.imie, 'Banda Pusta') AS imie_kota,
       k.w_stadku_od,
       CASE WHEN k.pseudo IS NOT NULL
            THEN LAG(k.imie, 1, 'Zalozyciel') OVER (PARTITION BY b.nr_bandy ORDER BY k.w_stadku_od) END AS poprzednik,
       k.w_stadku_od - LAG(k.w_stadku_od) OVER (PARTITION BY b.nr_bandy ORDER BY k.w_stadku_od) AS dni_spokoju,
       CASE WHEN k.pseudo IS NOT NULL
            THEN RANK() OVER (PARTITION BY b.nr_bandy
                              ORDER BY k.przydzial_myszy + NVL(k.myszy_extra, 0) DESC) - 1 END
           AS liczba_lepszych_kotow_w_bandzie
FROM bandy b
LEFT JOIN kocury k ON k.nr_bandy = b.nr_bandy
ORDER BY b.nazwa, k.w_stadku_od;
```

```text
   nazwa_bandy   |  imie_kota  | w_stadku_od | poprzednik | dni_spokoju | liczba_lepszych_kotow_w_bandzie
-----------------+-------------+-------------+------------+-------------+---------------------------------
 BIALI LOWCY     | KOREK       | 2004-03-16  | Zalozyciel |             |                               0
 BIALI LOWCY     | PUNIA       | 2008-01-01  | KOREK      |        1386 |                               1
 BIALI LOWCY     | LUCEK       | 2010-03-01  | PUNIA      |         790 |                               3
 BIALI LOWCY     | SONIA       | 2010-11-18  | LUCEK      |         262 |                               2
 CZARNI RYCERZE  | ZUZIA       | 2006-07-21  | Zalozyciel |             |                               2
 CZARNI RYCERZE  | BOLEK       | 2006-08-15  | ZUZIA      |          25 |                               0
 CZARNI RYCERZE  | BELA        | 2008-02-01  | BOLEK      |         535 |                               4
 CZARNI RYCERZE  | JACEK       | 2008-12-01  | BELA       |         304 |                               1
 CZARNI RYCERZE  | BARI        | 2009-09-01  | JACEK      |         274 |                               3
 LACIACI MYSLIWI | PUCEK       | 2006-10-15  | Zalozyciel |             |                               0
 LACIACI MYSLIWI | KSAWERY     | 2008-07-12  | PUCEK      |         636 |                               1
 LACIACI MYSLIWI | MELA        | 2008-11-01  | KSAWERY    |         112 |                               1
 LACIACI MYSLIWI | LATKA       | 2011-01-01  | MELA       |         791 |                               3
 LACIACI MYSLIWI | DUDEK       | 2011-05-15  | LATKA      |         134 |                               3
 ROCKERSI        | Banda Pusta |             |            |             |
 SZEFOSTWO       | MRUCZEK     | 2002-01-01  | Zalozyciel |             |                               0
 SZEFOSTWO       | CHYTRY      | 2002-05-05  | MRUCZEK    |         124 |                               3
 SZEFOSTWO       | RUDA        | 2006-09-17  | CHYTRY     |        1596 |                               2
 SZEFOSTWO       | MICKA       | 2009-10-14  | RUDA       |        1123 |                               1
```

## 3. Na co patrzeć przy czytaniu treści

- **„Wszystkie X” / „także puste”** → siatka (`CROSS JOIN`) albo `LEFT JOIN` od strony słownika (`bandy`, `funkcje`, `wrogowie`).
- **„Zamiast brakujących wartości 0”** → `NVL` na średnich, `ELSE 0` lub `COUNT(CASE)` na licznikach.
- **„N ostatnich / poprzednich”** → `ROWS`, z bieżącym albo bez (`... AND 1 PRECEDING`).
- **„Z okresu N dni”** → `RANGE` z interwałem (w Oracle liczba dni). Lista 5, raczej nie na tę kartkówkę.
- **„Narastająco / od początku roku”** → `ROWS UNBOUNDED PRECEDING` z `PARTITION BY` rok. Lista 5, raczej nie na tę kartkówkę.
- **„Bezpośrednio przed / po”** → `LAG` / `LEAD` z `PARTITION BY` grupa.
- **„Wartości w kolumnach”** → pivot przez `CASE`.
- **„Procent”** → `100.0 * część / całość`, przy oknach `SUM(...) OVER (PARTITION BY ...)` jako całość.
- **Kolejność w oknie** zawsze jednoznaczna (dopisać pseudo albo id), inaczej `LAG` i `ROW_NUMBER` przy tych samych datach dają losowe wyniki.
