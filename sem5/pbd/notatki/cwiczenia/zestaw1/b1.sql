/*
KARTKÓWKA 1, NASZA GRUPA, ZADANIE 1 – CTE, COUNT(DISTINCT), ROW_NUMBER, różnica dat
(wariant a3: zamiast „jedyny w bandzie” jest „co najmniej 2 gatunki” + pierwszy incydent)

Wypisać koty ścigane przez wrogów co najmniej dwóch różnych gatunków – dla
każdego takiego kota wyłącznie jego najstarszy incydent: pseudonim, funkcja,
imię wroga z pierwszego incydentu, stopień wrogości, data incydentu oraz liczbę
dni stażu kota w dniu incydentu (względem w_stadku_od). Sortowanie według
pseudonimu.
Struktura wyniku: pseudo, funkcja, imie_wroga, stopien_wrogosci, data_incydentu, dni_stazu

Haczyki:
- COUNT(DISTINCT gatunek), bo kot może mieć dwa incydenty z tym samym gatunkiem;
- warunek na agregat w HAVING;
- najpierw wybierz koty (CTE kandydaci), dopiero potem numeruj ich incydenty;
- okna nie wolno w WHERE, więc ROW_NUMBER w CTE, a nr = 1 piętro wyżej;
- wypisuj pseudo, nie imie (TYGRYS to MRUCZEK, BOLEK to CHYTRY, LASKA to BELA).

Oczekiwany wynik:
pseudo | funkcja  | imie_wroga | stopien_wrogosci | data_incydentu | dni_stazu
-------+----------+------------+------------------+----------------+-----------
BOLEK  | DZIELCZY | KAZIO      |               10 | 2005-03-29     |      1059
LASKA  | MILUSIA  | DZIKI BILL |               10 | 2008-12-12     |       315
TYGRYS | SZEFUNIO | KAZIO      |               10 | 2004-10-13     |      1016
*/
WITH kandydaci AS (
    SELECT wk.pseudo
    FROM wrogowie_kocurow wk
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    GROUP BY wk.pseudo
    HAVING COUNT(DISTINCT w.gatunek) >= 2
), incydenty AS (
    SELECT k.pseudo, k.funkcja, wk.imie_wroga, w.stopien_wrogosci, wk.data_incydentu,
           wk.data_incydentu - k.w_stadku_od AS dni_stazu,
           ROW_NUMBER() OVER (PARTITION BY k.pseudo ORDER BY wk.data_incydentu) AS nr
    FROM kocury k
    JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
    JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
    WHERE k.pseudo IN (SELECT pseudo FROM kandydaci)
)
SELECT pseudo, funkcja, imie_wroga, stopien_wrogosci, data_incydentu, dni_stazu
FROM incydenty
WHERE nr = 1
ORDER BY pseudo;

-- wersja bez okna
SELECT k.pseudo, k.funkcja, wk.imie_wroga, w.stopien_wrogosci, wk.data_incydentu,
       wk.data_incydentu - k.w_stadku_od AS dni_stazu
FROM kocury k
JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga
WHERE wk.data_incydentu = (SELECT MIN(wk2.data_incydentu)
                           FROM wrogowie_kocurow wk2
                           WHERE wk2.pseudo = k.pseudo)
  AND k.pseudo IN (SELECT wk3.pseudo
                   FROM wrogowie_kocurow wk3
                   JOIN wrogowie w3 ON w3.imie_wroga = wk3.imie_wroga
                   GROUP BY wk3.pseudo
                   HAVING COUNT(DISTINCT w3.gatunek) >= 2)
ORDER BY k.pseudo;
