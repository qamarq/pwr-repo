/*
KARTKÓWKA 2, MOŻLIWE 6 – drugi wariant a3: LAG po incydentach, DENSE_RANK

Dla każdej bandy przygotuj chronologiczną listę incydentów jej kotów. Dla
każdego incydentu wyświetl: pseudonim kota, imię wroga, datę incydentu,
poprzedni incydent w tej samej bandzie w postaci "pseudo / imie_wroga" (dla
pierwszego: "Pierwszy incydent"), liczbę dni od poprzedniego incydentu bandy
oraz miejsce incydentu w bandzie wg stopnia wrogości (te same stopnie = to samo
miejsce, bez dziur w numeracji). Dla band bez incydentów wyświetl
"Brak incydentow".
Struktura wyniku: nazwa_bandy, pseudo, imie_wroga, data_incydentu,
poprzedni_incydent, dni_od_poprzedniego, miejsce_wg_wrogosci

Haczyk względem a3:
- LAG po incydentach, a nie po kotach, z wartością sklejoną przez ||;
- remis dat rozstrzygnięty drugim kluczem (pseudo) w ORDER BY okna;
- DENSE_RANK zamiast RANK ("bez dziur");
- koty bez incydentów nie mogą dać pustych wierszy: kocury i incydenty łączone
  zwykłym JOIN w podzapytaniu, dopiero ono jest dołączone LEFT JOIN do band
  (ROCKERSI dostają jeden wiersz "Brak incydentow").

Oczekiwany wynik:
  nazwa_bandy   |     pseudo      |   imie_wroga   | data_incydentu |   poprzedni_incydent   | dni_od_poprzedniego | miejsce_wg_wrogosci
-----------------+-----------------+----------------+----------------+------------------------+---------------------+---------------------
BIALI LOWCY     | ZOMBI           | SWAWOLNY DYZIO | 2005-03-07     | Pierwszy incydent      |                     |                   1
BIALI LOWCY     | PUSZYSTA        | SMUKLA         | 2010-11-19     | ZOMBI / SWAWOLNY DYZIO |                2083 |                   3
BIALI LOWCY     | KURKA           | BUREK          | 2010-12-14     | PUSZYSTA / SMUKLA      |                  25 |                   2
CZARNI RYCERZE  | SZYBKA          | GLUPIA ZOSKA   | 2006-09-12     | Pierwszy incydent      |                     |                   3
CZARNI RYCERZE  | LASKA           | DZIKI BILL     | 2008-12-12     | SZYBKA / GLUPIA ZOSKA  |                 822 |                   1
CZARNI RYCERZE  | LASKA           | KAZIO          | 2009-01-07     | LASKA / DZIKI BILL     |                  26 |                   1
CZARNI RYCERZE  | LYSY            | BETHOVEN       | 2009-05-11     | LASKA / KAZIO          |                 124 |                   3
CZARNI RYCERZE  | RURA            | DZIKI BILL     | 2009-09-03     | LYSY / BETHOVEN        |                 115 |                   1
CZARNI RYCERZE  | PLACEK          | BAZYLI         | 2010-07-12     | RURA / DZIKI BILL      |                 312 |                   2
LACIACI MYSLIWI | DAMA            | KAZIO          | 2009-02-07     | Pierwszy incydent      |                     |                   1
LACIACI MYSLIWI | MAN             | REKSIO         | 2009-04-14     | DAMA / KAZIO           |                  66 |                   4
LACIACI MYSLIWI | MALY            | CHYTRUSEK      | 2011-07-13     | MAN / REKSIO           |                 820 |                   3
LACIACI MYSLIWI | UCHO            | SWAWOLNY DYZIO | 2011-07-14     | MALY / CHYTRUSEK       |                   1 |                   2
ROCKERSI        | Brak incydentow |                |                |                        |                     |
SZEFOSTWO       | TYGRYS          | KAZIO          | 2004-10-13     | Pierwszy incydent      |                     |                   1
SZEFOSTWO       | BOLEK           | KAZIO          | 2005-03-29     | TYGRYS / KAZIO         |                 167 |                   1
SZEFOSTWO       | MALA            | CHYTRUSEK      | 2007-03-07     | BOLEK / KAZIO          |                 708 |                   2
SZEFOSTWO       | TYGRYS          | DZIKI BILL     | 2007-06-12     | MALA / CHYTRUSEK       |                  97 |                   1
SZEFOSTWO       | BOLEK           | DZIKI BILL     | 2007-11-10     | TYGRYS / DZIKI BILL    |                 151 |                   1
*/
SELECT b.nazwa AS nazwa_bandy,
       NVL(i.pseudo, 'Brak incydentow') AS pseudo,
       i.imie_wroga, i.data_incydentu,
       CASE WHEN i.pseudo IS NOT NULL
            THEN LAG(i.pseudo || ' / ' || i.imie_wroga, 1, 'Pierwszy incydent')
                     OVER (PARTITION BY b.nr_bandy ORDER BY i.data_incydentu, i.pseudo) END AS poprzedni_incydent,
       i.data_incydentu - LAG(i.data_incydentu)
           OVER (PARTITION BY b.nr_bandy ORDER BY i.data_incydentu, i.pseudo) AS dni_od_poprzedniego,
       CASE WHEN i.pseudo IS NOT NULL
            THEN DENSE_RANK() OVER (PARTITION BY b.nr_bandy ORDER BY i.stopien DESC) END AS miejsce_wg_wrogosci
FROM bandy b
LEFT JOIN (SELECT k.nr_bandy, wk.pseudo, wk.imie_wroga, wk.data_incydentu, w.stopien_wrogosci AS stopien
           FROM kocury k
           JOIN wrogowie_kocurow wk ON wk.pseudo = k.pseudo
           JOIN wrogowie w ON w.imie_wroga = wk.imie_wroga) i
       ON i.nr_bandy = b.nr_bandy
ORDER BY b.nazwa, i.data_incydentu, i.pseudo;
