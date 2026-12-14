/*
KARTKÓWKA 1, NASZA GRUPA, ZADANIE 3 – podzapytanie skorelowane
(wariant a1: zamiast „ta sama płeć i funkcja” jest „ta sama funkcja, inna banda”)

Wypisać koty, które otrzymują więcej myszy (całkowicie) niż średnia kotów tej
samej funkcji, ale z innych band.
Struktura wyniku: pseudo, przydzial

Haczyki:
- „całkowicie” = przydzial_myszy + NVL(myszy_extra, 0), także w średniej;
- grupa porównawcza: k2.funkcja = k.funkcja AND k2.nr_bandy <> k.nr_bandy;
- gdy w innych bandach nie ma kota o tej funkcji, AVG daje NULL i kot odpada
  (porównanie z NULL nie jest prawdą).

Oczekiwany wynik:
pseudo | przydzial
-------+----------
LOLA   |        72
LYSY   |        93
MALA   |        64
PLACEK |        67
RAFA   |        65
RURA   |        56
SZYBKA |        65
ZERO   |        43
*/
SELECT k.pseudo, k.przydzial_myszy + NVL(k.myszy_extra, 0) AS przydzial
FROM kocury k
WHERE k.przydzial_myszy + NVL(k.myszy_extra, 0) >
      (SELECT AVG(k2.przydzial_myszy + NVL(k2.myszy_extra, 0))
       FROM kocury k2
       WHERE k2.funkcja = k.funkcja AND k2.nr_bandy <> k.nr_bandy)
ORDER BY k.pseudo;
