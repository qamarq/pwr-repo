/*
KARTKÓWKA 1, NASZA GRUPA, ZADANIE 2 – hierarchia, pary z odległością
(wariant a2: zamiast sum poddrzew są pary przełożony–podwładny)

Wypisać wszystkie pary (przełożony, podwładny), gdzie przełożony jest
bezpośrednim lub pośrednim przełożonym podwładnego, a obaj należą do różnych
band. Sortowanie malejąco wg odległości, potem wg podwładnego.
Struktura wyniku: przelozony, podwladny, odleglosc, banda_przelozonego, banda_podwladnego

Haczyki:
- bez START WITH każdy kot jest korzeniem; CONNECT_BY_ROOT to przełożony;
- odległość = LEVEL - 1, a WHERE LEVEL > 1 wyrzuca parę (kot, ten sam kot);
- banda przełożonego przez CONNECT_BY_ROOT nr_bandy.

Oczekiwany wynik:
przelozony | podwladny | odleglosc | banda_przelozonego | banda_podwladnego
-----------+-----------+-----------+--------------------+-------------------
TYGRYS     | ZERO      |         3 | SZEFOSTWO          | BIALI LOWCY
TYGRYS     | DAMA      |         2 | SZEFOSTWO          | LACIACI MYSLIWI
TYGRYS     | KURKA     |         2 | SZEFOSTWO          | BIALI LOWCY
TYGRYS     | LASKA     |         2 | SZEFOSTWO          | CZARNI RYCERZE
TYGRYS     | MALY      |         2 | SZEFOSTWO          | LACIACI MYSLIWI
TYGRYS     | MAN       |         2 | SZEFOSTWO          | LACIACI MYSLIWI
TYGRYS     | PLACEK    |         2 | SZEFOSTWO          | CZARNI RYCERZE
TYGRYS     | PUSZYSTA  |         2 | SZEFOSTWO          | BIALI LOWCY
TYGRYS     | RURA      |         2 | SZEFOSTWO          | CZARNI RYCERZE
TYGRYS     | SZYBKA    |         2 | SZEFOSTWO          | CZARNI RYCERZE
TYGRYS     | UCHO      |         2 | SZEFOSTWO          | LACIACI MYSLIWI
TYGRYS     | LYSY      |         1 | SZEFOSTWO          | CZARNI RYCERZE
TYGRYS     | RAFA      |         1 | SZEFOSTWO          | LACIACI MYSLIWI
TYGRYS     | ZOMBI     |         1 | SZEFOSTWO          | BIALI LOWCY
*/
SELECT p.przelozony, p.podwladny, p.odleglosc, bs.nazwa AS banda_przelozonego, bp.nazwa AS banda_podwladnego
FROM (SELECT CONNECT_BY_ROOT pseudo AS przelozony, pseudo AS podwladny, LEVEL - 1 AS odleglosc,
             CONNECT_BY_ROOT nr_bandy AS nr_bandy_przel, nr_bandy AS nr_bandy_podw
      FROM kocury
      WHERE LEVEL > 1
      CONNECT BY PRIOR pseudo = szef) p
JOIN bandy bs ON bs.nr_bandy = p.nr_bandy_przel
JOIN bandy bp ON bp.nr_bandy = p.nr_bandy_podw
WHERE p.nr_bandy_przel <> p.nr_bandy_podw
ORDER BY p.odleglosc DESC, p.podwladny;
