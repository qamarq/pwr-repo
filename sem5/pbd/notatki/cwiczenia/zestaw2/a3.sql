/*
KARTKÓWKA 2, PONIEDZIAŁEK, ZADANIE 3 – LAG, RANK w partycji, pusta banda

Dla każdej bandy przygotuj analizę przyjęć nowych członków (w_stadku_od).
Dla każdego kota wyświetl: datę jego wstąpienia, imię kota, który wstąpił do
tej samej bandy bezpośrednio przed nim (Poprzednik), oraz liczbę dni, jaka
upłynęła od przyjęcia poprzednika ("Dni spokoju"). Jeśli kot jest założycielem
(pierwszy w bandzie), w kolumnie Poprzednik wpisz "Założyciel". Dodatkowo
uwzględnij bandy, które nie mają żadnych kotów – dla nich wyświetl
"Banda Pusta". Dla każdego kota wyznacz liczbę kotów w jego bandzie, które mają
wyższy całkowity przydział myszy (wraz z extra).
Struktura wyniku: nazwa_bandy, imie_kota, w_stadku_od, poprzednik, dni_spokoju,
liczba_lepszych_kotow_w_bandzie

Oczekiwany wynik:
nazwa_bandy     |  imie_kota  | w_stadku_od | poprzednik | dni_spokoju | liczba_lepszych_kotow_w_bandzie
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
*/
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
