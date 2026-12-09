EPICS = [
    ("E1. Dane o programie studiów", [
        ("US01", "Jako osoba dokonująca powierzeń chcę zaimportować z arkusza XLSX kierunki i plany studiów wraz z etapami, kursami i formami zajęć, aby nie wprowadzać ich ręcznie.", "Must", "1.0", "UC01"),
        ("US02", "Jako osoba dokonująca powierzeń chcę dodawać, zmieniać i usuwać kierunki, plany studiów, etapy, kursy i formy zajęć, aby dane odpowiadały aktualnemu programowi studiów.", "Must", "1.0", "UC02"),
        ("US33", "Jako osoba dokonująca powierzeń chcę utworzyć instancję planu studiów (nabór) ze wskazaniem semestru rozpoczęcia, aby system założył dla niej plany powierzeń kolejnych semestrów.", "Must", "1.0", "UC22"),
        ("US03", "Jako osoba dokonująca powierzeń chcę dla instancji planu (naboru) i semestru wprowadzić liczbę studentów w każdej formie zajęć, aby system wyliczył liczbę grup i godzin do powierzenia.", "Must", "1.0", "UC03"),
    ]),
    ("E2. Prowadzący i pensum", [
        ("US04", "Jako osoba dokonująca powierzeń chcę zaimportować z arkusza XLSX prowadzących wraz ze stanowiskiem, grupą pracowniczą, wymiarem etatu i zniżkami pensum, aby szybko przenieść dane z obecnego arkusza.", "Should", "1.0", "UC01"),
        ("US05", "Jako osoba dokonująca powierzeń chcę dodawać i zmieniać dane nauczycieli akademickich i ekspertów zewnętrznych oraz zniżki pensum na dany rok akademicki, aby pensum było liczone poprawnie.", "Must", "1.0", "UC04"),
        ("US06", "Jako osoba dokonująca powierzeń chcę określić, które kursy może prowadzić dany prowadzący, aby przy obsadzie kursu widzieć tylko odpowiednie osoby.", "Could", "2.0", "UC04"),
        ("US07", "Jako prowadzący chcę zgłosić preferowane kursy, formy zajęć i dostępność na semestr, aby otrzymać zajęcia zgodne z moimi możliwościami.", "Should", "1.1", "UC05"),
    ]),
    ("E3. Przygotowanie powierzeń", [
        ("US08", "Jako osoba dokonująca powierzeń chcę powierzyć prowadzącemu określoną liczbę godzin wybranej formy zajęć kursu, aby ustalić obsadę zajęć.", "Must", "1.0", "UC06"),
        ("US09", "Jako osoba dokonująca powierzeń chcę podzielić godziny jednej formy zajęć między kilku prowadzących, także w części grupy, aby elastycznie rozłożyć obciążenie.", "Must", "1.0", "UC06"),
        ("US10", "Jako osoba dokonująca powierzeń chcę zmienić lub usunąć powierzenie, aby uwzględnić zmiany w obsadzie.", "Must", "1.0", "UC08"),
        ("US11", "Jako osoba dokonująca powierzeń chcę przy każdej zmianie powierzenia widzieć stan pensum prowadzącego i ostrzeżenia o przekroczeniu limitów godzin, aby nie naruszyć regulaminu pracy.", "Must", "1.0", "UC07"),
        ("US12", "Jako osoba dokonująca powierzeń chcę widzieć formy zajęć z nieobsadzonymi godzinami oraz nauczycieli bez pełnego pensum, aby uzupełnić obsadę przed wysłaniem propozycji.", "Must", "1.0", "UC09"),
        ("US13", "Jako osoba dokonująca powierzeń chcę skopiować powierzenia z analogicznego semestru poprzedniego roku, aby szybciej przygotować nowy plan.", "Should", "1.1", "UC10"),
        ("US14", "Jako osoba dokonująca powierzeń chcę widzieć preferencje prowadzących podczas przydzielania zajęć, aby lepiej dopasować zajęcia do prowadzących.", "Should", "1.1", "UC06"),
        ("US15", "Jako osoba dokonująca powierzeń chcę, aby system wygenerował wstępny przydział na podstawie pensum, kompetencji i preferencji, aby zacząć pracę od gotowej propozycji.", "Could", "2.0", "—"),
    ]),
    ("E4. Konsultowanie propozycji przydziałów", [
        ("US16", "Jako osoba dokonująca powierzeń chcę jednym działaniem wysłać prowadzącym e-maile z propozycjami przydziału i terminem odpowiedzi, aby nie przygotowywać wiadomości ręcznie.", "Must", "1.0", "UC11"),
        ("US17", "Jako prowadzący chcę zaakceptować propozycję albo zgłosić uwagi do jej pozycji przez odnośnik w wiadomości, aby szybko odpowiedzieć bez logowania się do systemu.", "Must", "1.0", "UC12"),
        ("US18", "Jako nauczyciel akademicki chcę wyrazić w odpowiedzi pisemną zgodę na obciążenie powyżej 125% lub 150% pensum, aby spełnić wymóg regulaminu pracy.", "Must", "1.0", "UC12"),
        ("US19", "Jako prowadzący chcę otrzymać przypomnienie przed upływem terminu odpowiedzi, aby nie przeoczyć propozycji.", "Must", "1.0", "UC13"),
        ("US20", "Jako osoba dokonująca powierzeń chcę, aby propozycje bez odpowiedzi w terminie były automatycznie uznawane za zaakceptowane milcząco, aby nie śledzić terminów ręcznie.", "Must", "1.0", "UC14"),
        ("US21", "Jako osoba dokonująca powierzeń chcę widzieć status propozycji każdego prowadzącego i listę uwag oczekujących na rozwiązanie, aby wiedzieć, co blokuje zatwierdzenie planu.", "Must", "1.0", "UC09, UC15"),
        ("US22", "Jako osoba dokonująca powierzeń chcę rozwiązać uwagę, zmieniając powierzenia albo odrzucając ją z uzasadnieniem, aby prowadzący otrzymał nową wersję propozycji.", "Must", "1.0", "UC15"),
        ("US23", "Jako osoba dokonująca powierzeń chcę, aby AI rozpoznała rodzaj odpowiedzi i powiązała zgłoszone zmiany z pozycjami propozycji, aby szybciej analizować odpowiedzi.", "Should", "1.1", "UC12, UC15"),
        ("US24", "Jako osoba dokonująca powierzeń chcę otrzymać od AI propozycję rozwiązania uwagi (np. alternatywnego prowadzącego), aby szybciej podjąć decyzję.", "Could", "2.0", "UC15"),
    ]),
    ("E5. Zatwierdzanie i przekazanie powierzeń", [
        ("US25", "Jako osoba dokonująca powierzeń chcę zatwierdzić plan powierzeń, gdy jest kompletny i wszystkie propozycje są zaakceptowane, aby przekazać go do działu kształcenia.", "Must", "1.0", "UC16"),
        ("US26", "Jako pracownik działu kształcenia chcę pobrać zatwierdzone powierzenia w formacie XLSX lub CSV, aby ułożyć na ich podstawie plan zajęć.", "Must", "1.0", "UC17"),
        ("US27", "Jako prowadzący chcę przeglądać swoje powierzenia i stan pensum, aby znać swoje obciążenie w roku akademickim.", "Should", "1.1", "UC20"),
    ]),
    ("E6. Dorabianie grup", [
        ("US28", "Jako pracownik działu kształcenia chcę zgłosić potrzebę dorobienia grupy, gdy zapisało się więcej studentów, aby wszyscy studenci mieli miejsce na zajęciach.", "Should", "1.0", "UC18"),
        ("US29", "Jako osoba dokonująca powierzeń chcę dodać grupę do formy zajęć i powierzyć jej godziny prowadzącemu z kontrolą pensum i limitów, także po zatwierdzeniu planu.", "Should", "1.0", "UC19"),
        ("US30", "Jako pracownik działu kształcenia chcę otrzymać powiadomienie o dorobionej grupie, aby uwzględnić ją w planie zajęć.", "Should", "1.0", "UC19"),
    ]),
    ("E7. Administracja", [
        ("US31", "Jako administrator chcę zakładać konta użytkowników i nadawać im role, aby każdy miał dostęp tylko do potrzebnych funkcji.", "Must", "1.0", "UC21"),
        ("US32", "Jako użytkownik chcę logować się kontem uczelnianym (SSO), aby nie pamiętać osobnego hasła.", "Should", "1.1", "UC21"),
    ]),
]

ACTORS = [
    ("Osoba dokonująca powierzeń", "Prodziekan ds. kształcenia przygotowujący powierzenia; główny użytkownik systemu."),
    ("Prowadzący", "Aktor abstrakcyjny – osoba, której powierza się zajęcia. Specjalizacje: Nauczyciel akademicki (ma pensum) i Ekspert zewnętrzny (umowa cywilnoprawna)."),
    ("Pracownik działu kształcenia", "Pobiera zatwierdzone powierzenia i zgłasza potrzebę dorobienia grup."),
    ("Administrator", "Pracownik Działu Informatyzacji zarządzający kontami i rolami."),
    ("Czas", "Aktor inicjujący przypadki wykonywane cyklicznie (przypomnienia, milcząca zgoda po upływie terminu)."),
    ("Serwer pocztowy", "Uczelniany serwer poczty – wysyła wiadomości systemu i przekazuje odpowiedzi prowadzących."),
    ("Usługa AI", "Model językowy analizujący treść odpowiedzi prowadzących i podpowiadający rozwiązania (od wydania 1.1)."),
]

ODP = "Osoba dokonująca powierzeń"
DK = "Pracownik działu kształcenia"
SP, AI = "Serwer pocztowy", "Usługa AI"

UC_SUMMARY = [
    ("UC01", "Importuj dane z arkusza XLSX", ODP, "Wczytanie kierunków, planów studiów z etapami, kursami i formami zajęć oraz prowadzących z arkusza XLSX, z raportem błędów importu."),
    ("UC02", "Zarządzaj programem studiów", ODP, "Dodawanie, zmiana i usuwanie kierunków, planów studiów, etapów, kursów i form zajęć."),
    ("UC03", "Określ zapotrzebowanie", ODP, "Wprowadzenie liczby studentów w formach zajęć planu powierzeń; system wylicza liczbę grup i godzin do powierzenia."),
    ("UC04", "Zarządzaj danymi prowadzących i pensum", ODP, "Ewidencja nauczycieli akademickich i ekspertów zewnętrznych, rocznych rozliczeń pensum, zniżek i kursów, które mogą prowadzić."),
    ("UC05", "Zgłoś preferencje", "Prowadzący", "Zgłoszenie preferowanych kursów, form zajęć i dostępności na semestr."),
    ("UC06", "Powierz zajęcia", ODP, "Powierzenie prowadzącemu godzin formy zajęć w planie powierzeń z kontrolą pensum i limitów."),
    ("UC07", "Sprawdź pensum i limity godzin", "— (włączany)", "Wyliczenie obciążenia prowadzącego po zmianie powierzeń i porównanie z pensum, progiem zgody i limitem maksymalnym."),
    ("UC08", "Zmień lub usuń powierzenie", ODP, "Zmiana liczby godzin, prowadzącego albo usunięcie powierzenia, także obsadzonej formy zajęć."),
    ("UC09", "Przeglądaj stan powierzeń", ODP, "Zestawienie obsady, realizacji pensum i statusów propozycji w semestrze z podsumowaniem, filtrami i szczegółami."),
    ("UC10", "Skopiuj powierzenia z poprzedniego roku", ODP, "Skopiowanie powierzeń analogicznego semestru poprzedniego roku do nowego planu powierzeń."),
    ("UC11", "Wyślij propozycje przydziałów", f"{ODP}; {SP}", "Wysłanie prowadzącym nowych wersji propozycji przydziału z terminem odpowiedzi."),
    ("UC12", "Odpowiedz na propozycję przydziału", f"Prowadzący; {AI}", "Akceptacja propozycji (ze zgodą na obciążenie, gdy jest wymagana) albo zgłoszenie uwag do jej pozycji."),
    ("UC13", "Wyślij przypomnienia", f"Czas; {SP}", "Przypomnienie prowadzącym bez odpowiedzi o zbliżającym się terminie."),
    ("UC14", "Uznaj propozycje za zaakceptowane milcząco", "Czas", "Ustawienie statusu „zaakceptowana milcząco” wersjom bez odpowiedzi po terminie."),
    ("UC15", "Rozwiąż uwagę prowadzącego", f"{ODP}; {SP}, {AI}", "Rozpatrzenie uwag przez zmianę powierzeń albo odrzucenie z uzasadnieniem i wysłanie nowej wersji propozycji."),
    ("UC16", "Zatwierdź plan powierzeń", f"{ODP}; {SP}", "Zatwierdzenie kompletnego planu powierzeń i powiadomienie działu kształcenia."),
    ("UC17", "Pobierz zatwierdzone powierzenia", DK, "Pobranie powierzeń zatwierdzonych planów semestru w pliku XLSX lub CSV."),
    ("UC18", "Zgłoś potrzebę dorobienia grupy", DK, "Zgłoszenie potrzeby dodatkowej grupy formy zajęć z uzasadnieniem."),
    ("UC19", "Dorób grupę", ODP, "Zmiana liczby grup formy zajęć i powierzenie godzin nowej grupy, także po zatwierdzeniu planu."),
    ("UC20", "Przeglądaj własne powierzenia", "Prowadzący", "Podgląd własnych powierzeń i stanu pensum w roku akademickim."),
    ("UC21", "Zarządzaj kontami użytkowników", "Administrator", "Zakładanie kont, nadawanie ról i przypisanie konta do wydziału."),
    ("UC22", "Utwórz instancję planu", ODP, "Utworzenie instancji planu studiów (naboru) z semestrem rozpoczęcia i planów powierzeń jej kolejnych semestrów."),
]

UCS = [
 dict(id="UC06", name="Powierz zajęcia", actor=ODP, sec="—",
  desc="Przypadek umożliwia powierzenie prowadzącemu określonej liczby godzin formy zajęć kursu w wybranym planie powierzeń, z kontrolą pensum i limitów godzin.",
  trigger="Osoba dokonująca powierzeń chce obsadzić formę zajęć, która ma nieobsadzone godziny.",
  pre="Osoba dokonująca powierzeń jest zalogowana, a jej Konto użytkownika wskazuje Wydział, który ma co najmniej jeden niezatwierdzony Plan powierzeń.",
  post="Zapisano nowy obiekt klasy Powierzenie zajęć; zaktualizowano Zapotrzebowanie (/godzinyNieobsadzone) i Roczne rozliczenie pensum prowadzącego (/godzinyPowierzone).",
  rules=["R1: Do wyboru są niezatwierdzone Plany powierzeń kierunków wydziału osoby dokonującej powierzeń; rok akademicki rozliczeń pensum wynika z planu (Plan powierzeń → Semestr → Rok akademicki).",
         "R2: Prowadzący jest wybierany z listy prowadzących, którzy mogą prowadzić kurs; Powierzenie zajęć.liczbaGodzin jest liczbą całkowitą od 1 do Zapotrzebowanie./godzinyNieobsadzone. Liczby grup się nie wprowadza – powierzane są godziny.",
         "R3: Godziny powierzone po zmianie nie mogą przekroczyć limitu maksymalnego z Normy pensum prowadzącego (limitMaksymalny albo limitZeZgodaProrektora) – RB6; przekroczenie blokuje zapis.",
         "R4: Przekroczenie progu zgody pisemnej grupy pracowniczej (Grupa pracownicza.progZgodyPisemnej) oraz godziny ponadwymiarowe przy brakach u innych nauczycieli wydziału (RB6, RB7) nie blokują zapisu, ale wymagają ostrzeżenia."],
  msgs=["K1: „Wybierz prowadzącego z listy”",
        "K2: „Liczba godzin musi być liczbą całkowitą od 1 do {godziny nieobsadzone}”",
        "K3: „Powierzenie przekracza maksymalny limit godzin prowadzącego ({limit} h). Zmniejsz liczbę godzin lub wybierz innego prowadzącego”",
        "K4: „Obciążenie przekroczy {próg}% pensum ({godziny} h) – wymagana pisemna zgoda nauczyciela”",
        "K5: „Brakujące godziny mają nauczyciele: {lista}”",
        "K6: „Powierzenie zostało zapisane”"],
  comment="Zmienne przypadku: plan (wybrany przez aktora), zapotrzebowanie (forma zajęć) i powierzenie (prowadzący i liczba godzin). Wydział jest odczytywany z konta zalogowanej osoby, a rok akademicki rozliczeń – z planu (R1). Odczyt prowadzących z preferencjami i rozliczeń pensum przebiega równolegle; wszystkie te dane trafiają do widoku formularza. „Sprawdzenie poprawności danych powierzenia” zwraca listę błędów (reguła R2, komunikaty K1, K2), którą wyświetla „Poinformowanie o błędnych danych”; „Obliczenie pensum prowadzącego po zmianie” realizuje UC07 i regułę R3, a wartość limitu trafia do komunikatu K3. Po każdym z tych komunikatów aktor ponownie wprowadza dane (węzeł scalający przed akcją wprowadzenia). Ostrzeżenia K4, K5 są pokazywane przy zatwierdzaniu; wybór „korekta” wraca do formularza z zachowanymi danymi, a po rejestracji wyświetlany jest K6."),
 dict(id="UC09", name="Przeglądaj stan powierzeń", actor=ODP, sec="—",
  desc="Przypadek umożliwia przegląd stanu powierzeń w semestrze: obsady form zajęć, realizacji pensum nauczycieli i statusów propozycji przydziału, wraz z podsumowaniem semestru.",
  trigger="Osoba dokonująca powierzeń chce poznać stan przygotowania powierzeń w semestrze.",
  pre="Osoba dokonująca powierzeń jest zalogowana, a jej Konto użytkownika wskazuje Wydział.",
  post="Dane w systemie nie zmieniają się (przypadek służy tylko do odczytu).",
  rules=["R1: Zestawienie obejmuje plany powierzeń i nauczycieli wydziału osoby dokonującej powierzeń w wybranym semestrze; godziny nauczyciela sumują oba semestry roku akademickiego.",
         "R2: Stan pozycji wylicza warstwa logiki: Obsada – brak = Zapotrzebowanie./godzinyNieobsadzone (RB3); Pensum – pensum po zniżkach = Norma pensum.pensumBazowe × wymiarEtatu − suma Zniżek pensum (RB4, RB5), realizacja = /godzinyPowierzone / /pensumPoZnizkach, stan „brakuje X h” (/brakujaceGodziny > 0), „wymaga zgody” (godziny powyżej progu zgody pisemnej grupy pracowniczej – RB6) albo „pełne pensum”; Propozycje – status najnowszej Wersji propozycji (RB8).",
         "R3: Podsumowanie semestru (PodsumowanieSemestru) obejmuje sumę godzin do powierzenia, obsadzonych i nieobsadzonych, liczbę nauczycieli bez pełnego pensum i powyżej progu zgody oraz liczbę propozycji według statusu; nie zależy od kryteriów.",
         "R4: Kryteria (KryteriaZestawienia, wszystkie opcjonalne): zakres – obsada, pensum (domyślnie) albo propozycje; instancja planu; kurs – kod lub fragment nazwy (do 100 znaków); nauczyciel – fragment nazwiska (do 100 znaków); „tylko problemy” – formy z brakami, nauczyciele z brakami lub powyżej progu, propozycje bez odpowiedzi lub z uwagami. Zestawienie można sortować po każdej kolumnie."],
  msgs=["K1: „Brak pozycji spełniających kryteria. Wyczyść filtry”",
        "K2: „W semestrze {semestr} nie utworzono jeszcze planów powierzeń”"],
  comment="Zmienne przypadku: semestr («DataStore») i kryteria przekazywane bezpośrednio do zestawienia. Trzy równoległe gałęzie odczytują dane i od razu wyliczają stan (R2): zapotrzebowania z godzinami nieobsadzonymi, rozliczenia pensum z realizacją i stanem oraz najnowsze wersje propozycji ze statusem. Akcja „Zestawienie pozycji…” rozpoczyna się po otrzymaniu wszystkich trzech list (piny wejściowe), wybiera i sortuje pozycje według kryteriów (R4) i wylicza podsumowanie semestru (R3) – obliczenia należą do warstwy logiki, a warstwa prezentacji tylko je wyświetla. KryteriaZestawienia, PozycjaZestawienia i PodsumowanieSemestru są obiektami wyliczanymi, nieprzechowywanymi w modelu. Gdy brak pozycji, wyświetlany jest K1 (K2 – gdy w semestrze nie ma planów). Ze szczegółów nieobsadzonej formy zajęć aktor może przejść do UC06."),
 dict(id="UC12", name="Odpowiedz na propozycję przydziału", actor="Prowadzący", sec="Usługa AI (od wydania 1.1)",
  desc="Przypadek umożliwia prowadzącemu zaakceptowanie otrzymanej propozycji przydziału albo zgłoszenie uwag do jej pozycji.",
  trigger="Prowadzący chce odpowiedzieć na otrzymaną propozycję przydziału.",
  pre="Istnieje Wersja propozycji adresowana do prowadzącego o statusie „wysłana”.",
  post="Sukces: zapisano obiekt klasy Odpowiedź prowadzącego, a Wersja propozycji ma status „zaakceptowana” albo „zgłoszono uwagi”. Porażka (upłynął termin lub istnieje nowsza wersja): dane bez zmian.",
  rules=["R1: Odpowiedź jest możliwa tylko dla najnowszej Wersji propozycji prowadzącego w danym Semestrze i do jej terminOdpowiedzi (RB8, RB9).",
         "R2: Akceptacja wersji z /wymagaZgodyPisemnej = prawda (godziny w roku powyżej progu zgody pisemnej grupy pracowniczej – RB6) wymaga zgody na obciążenie (zgodaNaPrzekroczenie = prawda).",
         "R3: Odpowiedź z uwagami zawiera co najmniej jedną Uwagę do pozycji oraz treść o długości 10–2000 znaków.",
         "R4: Wynik Analizy AI jest sugestią; o sposobie rozwiązania uwagi decyduje osoba dokonująca powierzeń (UC15).",
         "R5: Stan pensum prezentowany prowadzącemu obejmuje cały rok akademicki Semestru wersji: godziny pozycji tej wersji, powierzenia drugiego semestru roku (bieżący stan planów powierzeń) i Roczne rozliczenie pensum (/godzinyPowierzone, /pensumPoZnizkach)."],
  msgs=["K1: „Termin odpowiedzi upłynął {data}. Propozycja została zaakceptowana milcząco” albo „Istnieje nowsza wersja propozycji”",
        "K2: „Aby zaakceptować propozycję, potwierdź zgodę na obciążenie powyżej {próg}% pensum”",
        "K3: „Wskaż co najmniej jedną pozycję, której dotyczą uwagi”",
        "K4: „Opisz uwagi (10–2000 znaków)”",
        "K5: „Odpowiedź została zapisana”"],
  comment="Zmienne przypadku: wersja (propozycja wskazana przez token) i odpowiedź (uwagi prowadzącego). Aktualność propozycji sprawdza reguła R1 (K1). Do podsumowania roku (R5) logika odczytuje oprócz pozycji wersji także roczne rozliczenie pensum i powierzenia drugiego semestru, więc prowadzący widzi pełne obciążenie w roku. Wymaganą zgodę sprawdza R2 (K2), poprawność uwag – R3 (K3, K4). Wynik analizy AI jest zapisywany jako sugestia (R4). Odpowiedź przesłana zwykłą wiadomością e-mail jest rejestrowana jak odpowiedź z uwagami."),
 dict(id="UC17", name="Pobierz zatwierdzone powierzenia", actor=DK, sec="—",
  desc="Przypadek umożliwia pracownikowi działu kształcenia otrzymanie zatwierdzonych powierzeń semestru w pliku XLSX lub CSV, na podstawie którego układa plan zajęć.",
  trigger="Pracownik działu kształcenia chce otrzymać zatwierdzone powierzenia semestru.",
  pre="Pracownik działu kształcenia jest zalogowany (Konto użytkownika z rolą pracownikDzialuKsztalcenia).",
  post="Sukces: pracownik otrzymał plik z powierzeniami wskazanych planów. Porażka: plik nie został wygenerowany. W obu przypadkach dane w systemie nie zmieniają się.",
  rules=["R1: Udostępniane są wyłącznie zatwierdzone Plany powierzeń (dataZatwierdzenia ustawiona) – RB10.",
         "R2: Należy wskazać co najmniej jeden Plan powierzeń.",
         "R3: Format pliku: XLSX albo CSV (UTF-8, separator średnik).",
         "R4: Zakres „zmiany od daty” obejmuje Powierzenia zajęć z dataModyfikacji późniejszą niż podana data; data nie może być późniejsza niż dzisiejsza, a zakres musi zawierać co najmniej jedno powierzenie.",
         "R5: Plik zawiera jeden wiersz na Powierzenie zajęć: kierunek, stopień i forma studiów, instancja planu (oznaczenie), semestr (numer etapu), kod i nazwa kursu, forma zajęć, liczba godzin, prowadzący (tytuł, imię, nazwisko, e-mail) i znacznik /poZatwierdzeniu.",
         "R6: /poZatwierdzeniu = prawda, gdy Powierzenie zajęć.dataModyfikacji jest późniejsza niż Plan powierzeń.dataZatwierdzenia; kolumna „Zmienione po zatw.” podaje liczbę takich powierzeń planu.",
         "R7: Semestr jest ustalany z daty systemowej: semestr z najbliższym nieminionym terminemPrzekazaniaPowierzen."],
  msgs=["K1: „Żaden plan powierzeń semestru {semestr} nie jest jeszcze zatwierdzony”",
        "K2: „Wskaż co najmniej jeden plan powierzeń”",
        "K3: „Brak zmian w powierzeniach od {data}” albo „Data nie może być późniejsza niż dzisiejsza”",
        "K4: „Nie udało się wygenerować pliku. Spróbuj ponownie”"],
  comment="Zmienne przypadku: listaPlanów (zatwierdzone plany semestru ustalonego regułą R7 – R1), wybranePlany (plany, format i zakres wskazane przez aktora) i listaPowierzeń. Błędny wybór to brak zaznaczonego planu (R2, K2), data „zmiany od” późniejsza niż dzisiejsza albo brak powierzeń w zakresie (R4, K3); „Sprawdzenie poprawności wyboru” przekazuje listę błędów do komunikatu, a aktor poprawia wybór. Zawartość pliku opisuje reguła R5, znacznik zmian po zatwierdzeniu – R6. Błąd generowania pliku kończy przypadek komunikatem K4."),
]

ACT = {"UC06": "act/a06.png", "UC09": "act/a09.png", "UC12": "act/a12.png", "UC17": "act/a17.png"}

SPEC_INTRO = ("Specyfikacje przypadków użycia przedstawiono graficznie – diagramem aktywności UML z partycjami: aktor, warstwa prezentacji i warstwa logiki "
              "(w UC12 także Usługa AI). Akcje warstwy prezentacji odpowiadają widokom prototypu, a akcje warstwy logiki – operacjom na danych i obliczeniom. "
              "Przepływ danych pokazano pinami wejściowymi i wyjściowymi opisanymi nazwą i typem (klasa modelu informacyjnego lub typ prosty); "
              "zmienne przypadku są węzłami «DataStore». Decyzje są sterowane pinem typu Boolean («decisionInputFlow», strażniki [true]/[else]), "
              "a komunikaty o błędach otrzymują listę błędów z akcji sprawdzającej. Niezależne odczyty danych pokazano rozwidleniem, a źródło danych kontekstowych opisano notatką. "
              "Diagram uzupełnia komentarz: identyfikator, aktorzy, krótki opis, wyzwalacz, warunki wstępne i końcowe, reguły (R) i komunikaty (K). "
              "Wyspecyfikowano cztery przypadki użycia (po dwa na członka zespołu); numery reguł biznesowych (RB) odnoszą się do etapu I.")

STYLE_RULES = [
    "Przewodnik stylu określa zasady wspólne dla wszystkich widoków systemu, tak aby interfejs był spójny i zrozumiały, dawał użytkownikowi kontrolę nad akcjami i wybaczał błędy. "
    "Prototypy są makietami szkieletowymi: pokazują układ, dane i akcje, a kolorystyka i typografia zostaną ustalone na etapie projektowania.",
]
STYLE_LIST = [
    "**Układ ekranu.** U góry nazwa systemu, ścieżka widoku (np. „Plan powierzeń › Nowe powierzenie”) i zalogowany użytkownik z rolą; po lewej menu główne z wyróżnioną bieżącą pozycją. Widoki prowadzącego otwierane z odnośnika w wiadomości nie mają menu.",
    "**Przyciski.** W widoku jest jedna akcja główna – wyróżniona ramką i umieszczona jako pierwsza w dolnym rzędzie po lewej, obok „Anuluj” lub „Wróć”. Etykiety są czasownikami opisującymi skutek („Zapisz powierzenie”, „Zatwierdź plan”), nie „OK”. Akcje dotyczące jednego wiersza są w tym wierszu (kolumna „Akcje”), a akcje całego widoku – nad tabelą.",
    "**Formularze.** Etykieta nad polem; pole obowiązkowe oznacza „*”, a dopuszczalny zakres podaje etykieta (np. „Liczba godzin * (1–60)”). Listy wyboru mają znak ▾, puste pola – szarą podpowiedź. Wartości wyliczane przez system (pensum, realizacja) są tylko do odczytu, a pod nimi podano regułę wyliczenia.",
    "**Tabele i filtry.** Filtry są nad tabelą w kolejności od najogólniejszego (kierunek, plan, semestr) do najbardziej szczegółowego (kurs, nazwisko); zmiana filtra od razu odświeża tabelę. Kliknięcie nagłówka sortuje tabelę (▲/▼ wskazuje kolumnę i kierunek), a kliknięcie wiersza otwiera szczegóły. Liczby są wyrównane do prawej, tekst do lewej.",
    "**Formaty danych.** Daty dd.mm.rrrr; godziny z jednostką („30 h”); procent pensum bez miejsc po przecinku; semestr jako rok akademicki i rodzaj („2026/27-Z”, „2026/27-L”); prowadzący z tytułem przed imieniem i nazwiskiem.",
    "**Stany i ostrzeżenia.** Stan pozycji jest opisany słowami z wartością („brakuje 60 h”, „wymaga zgody (> 125%)”), a nie samym kolorem. Ostrzeżenie ma ramkę przerywaną, odwołuje się do reguły biznesowej (np. „Ostrzeżenie (RB6)”) i nie blokuje akcji.",
    "**Komunikaty o błędach.** Treść mówi, co jest źle i jak to poprawić („Liczba godzin musi być liczbą całkowitą od 1 do 60”). Błędy kilku pól pokazuje okno komunikatu z listą; po błędzie formularz zachowuje poprawne dane, a zamknięcie komunikatu wraca do formularza.",
    "**Potwierdzenia.** Akcje nieodwracalne lub wysyłające wiadomości (akceptacja propozycji, wysyłka propozycji, zatwierdzenie planu) wymagają potwierdzenia w oknie wyskakującym, które podsumowuje skutek akcji; udany zapis potwierdza krótki komunikat.",
    "**Identyfikacja widoków.** Każdy widok ma identyfikator (V1, V2, …; K – okno komunikatu) używany na mapie nawigacyjnej przypadku użycia – diagramie klas z profilem UML («server page», «message», «navigates», «navigates back», «show popup», «hide popup»). Prototyp zaczyna się od widoku, na którym przypadek startuje (V1), a dane widoków odpowiadają atrybutom stron na mapie i pinom diagramów aktywności.",
]

PROTOS = [
    dict(id="UC06", nav="nav/n06.png", views=[
        ("wf/uc06_v1.png", "V1 – Plan powierzeń (widok startowy)"),
        ("wf/uc06_v2.png", "V2 – Nowe powierzenie"),
    ], notes=[
        "V1 realizuje akcje „Umożliwienie wyboru planu powierzeń” (kierunek i plan – instancja planu i semestr) oraz „Umożliwienie wyboru formy zajęć do obsadzenia” – widok startowy. Formy zajęć można filtrować po kursie, formie i stanie oraz sortować. „Powierz” jest dostępne przy formach z brakami, a „Zmień obsadę” (UC08) – także przy formach obsadzonych; [±] przy liczbie grup przechodzi do zmiany liczby grup (UC19).",
        "V2 realizuje akcje „Umożliwienie wprowadzenia danych powierzenia” (prowadzący z preferencjami i pensum, liczba godzin) i „Umożliwienie zatwierdzenia powierzenia” (podgląd pensum z regułą wyliczenia oraz ostrzeżenia K4, K5). Akcje „Poinformowanie o…” wyświetlają «message» Komunikat z listą błędów albo wartością limitu. Liczby grup się nie wprowadza.",
    ]),
    dict(id="UC09", nav="nav/n09.png", views=[
        ("wf/uc09_v1.png", "V1 – Stan powierzeń (widok startowy, zakres „Pensum”)"),
        ("wf/uc09_v1b.png", "V1 – zakres „Obsada” po wybraniu kafelka „nieobsadzone”"),
        ("wf/uc09_v1c.png", "V1 – zakres „Propozycje”"),
        ("wf/uc09_v2.png", "V2 – Szczegóły pozycji (nauczyciel)"),
    ], notes=[
        "V1 realizuje akcje „Umożliwienie wprowadzenia semestru i kryteriów” oraz „Wyświetlenie zestawienia ze stanem pozycji” – widok startowy. Podsumowanie i stan pozycji wylicza warstwa logiki (R2, R3); legenda pod tabelą podaje sposób wyliczenia.",
        "Kolejne rysunki pokazują widok V1 dla pozostałych zakresów i filtrów: „Obsada” z filtrem „tylko problemy” (po kliknięciu kafelka) i „Propozycje”. Zmiana zakresu, filtra lub sortowania odświeża V1.",
        "V2 realizuje akcję „Wyświetlenie szczegółów pozycji”: rozliczenie pensum z normą i progiem zgody oraz powierzenia w obu semestrach roku; z nieobsadzonej formy zajęć prowadzi do V2 przypadku UC06.",
    ]),
    dict(id="UC12", nav="nav/n12.png", views=[
        ("wf/uc12_v1.png", "V1 – Propozycja przydziału (widok startowy)"),
        ("wf/uc12_v2.png", "V2 – Potwierdzenie akceptacji"),
        ("wf/uc12_v3.png", "V3 – Zgłoszenie uwag"),
        ("wf/uc12_v4.png", "V4 – Odpowiedź zapisana"),
    ], notes=[
        "V1 realizuje akcję „Umożliwienie akceptacji lub zgłoszenia uwag” – widok startowy otwierany z odnośnika w wiadomości. Pokazuje pozycje wersji (kod, kurs, forma, godziny) i pensum w całym roku akademickim: godziny tej propozycji, bieżące powierzenia drugiego semestru i roczne rozliczenie (R5) oraz informację o wymaganej zgodzie (R2).",
        "V2 to wyskakujące potwierdzenie akceptacji ze zgodą na obciążenie, gdy jest wymagana; „Poinformowanie o braku wymaganej zgody” wyświetla komunikat.",
        "V3 realizuje akcję „Umożliwienie wprowadzenia uwag do pozycji” (rodzaj uwagi przy każdej pozycji i treść uwag); V4 realizuje akcję „Poinformowanie o zapisaniu odpowiedzi”.",
    ]),
    dict(id="UC17", nav="nav/n17.png", views=[
        ("wf/uc17_v1.png", "V1 – Zatwierdzone powierzenia (widok startowy)"),
        ("wf/uc17_v2.png", "V2 – Podgląd pliku"),
        ("wf/uc17_v3.png", "Komunikat – błędy wyboru (K2, K3)"),
        ("wf/uc17_v4.png", "Komunikat – brak zatwierdzonych planów (K1)"),
    ], notes=[
        "V1 realizuje akcję „Umożliwienie wyboru planów, formatu i zakresu” – widok startowy dla semestru ustalonego regułą R7; plan w przygotowaniu nie może zostać wskazany (R1). Kolumny odpowiadają atrybutom Kierunku, Planu studiów, Instancji planu (oznaczenie) i Etapu; „Zmienione po zatw.” wylicza reguła R6.",
        "V2 realizuje akcje „Wyświetlenie podglądu pliku” (kolumny zgodne z regułą R5) i „Przekazanie pliku użytkownikowi”.",
        "Okna komunikatów (K) realizują akcje „Poinformowanie o błędach wyboru” (lista błędów z akcji sprawdzającej) i „Poinformowanie o braku zatwierdzonych planów” (lista planów w przygotowaniu z terminem przekazania).",
    ]),
]

MODEL_INTRO = "Model informacyjny rozwija model domenowy z etapu I do poziomu danych przechowywanych w systemie: wszystkie asocjacje mają nazwy i krotności, atrybuty mają typy, a dziedziny wartości opisują typy wyliczeniowe. Model podzielono na trzy diagramy; klasy pochodzące z innej części pokazano bez atrybutów („...”)."
MODEL_CHANGES = [
    "Usunięto klasy reprezentujące role (Osoba dokonująca powierzeń, Dział kształcenia). Uprawnienia użytkowników opisuje atrybut rola klasy Konto użytkownika.",
    "Dodano klasę Wydział: prowadzi kierunki i zatrudnia prowadzących, a Konto użytkownika osoby dokonującej powierzeń wskazuje wydział, który obsługuje. Wyznacza to zakres danych w UC06 i UC09 oraz nauczycieli porównywanych w RB7.",
    "Dodano klasę Kierunek; Plan studiów należy do kierunku. Instancja planu jest połączona z kursami przez Plan powierzeń i Zapotrzebowanie (Zapotrzebowanie → Forma zajęć → Kurs → Etap), co daje ścieżkę nawigacji od formy zajęć do etapu wymaganą przez RB2.",
    "Normy pensum są danymi, a nie stałymi w kodzie: Grupa pracownicza (z progiem zgody pisemnej) określa Normy pensum dla stanowisk (pensum bazowe, limit maksymalny i limit ze zgodą prorektora), a Roczne rozliczenie pensum jest liczone według normy. Klasa zastąpiła typ wyliczeniowy GrupaPracownicza.",
    "Powierzane są godziny, nie grupy: Powierzenie zajęć i Pozycja propozycji nie mają liczby grup, dzięki czemu nie trzeba wprowadzać ułamkowych grup. Liczba grup jest atrybutem Zapotrzebowania.",
    "Wersja propozycji jest powiązana bezpośrednio z Prowadzącym (adresat) i Semestrem, którego dotyczy – nie trzeba go wyznaczać z daty wysłania. terminOdpowiedzi ustala każda wysyłka, a każda Odpowiedź dotyczy jednej wersji.",
    "Model obejmuje wiele lat akademickich. Roczne rozliczenie pensum jest powiązane z Rokiem akademickim (co najwyżej jedno na nauczyciela w danym roku).",
    "Uproszczono model względem poprzedniej wersji: usunięto klasę Propozycja przydziału, atrybuty liczbaGrup Powierzenia zajęć i Pozycji propozycji oraz /przewidywanaLiczbaGrup Zapotrzebowania; poZatwierdzeniu i wymagaZgodyPisemnej stały się atrybutami pochodnymi.",
    "Dodano klasy i atrybuty wymagane przez przypadki użycia: Zgłoszenie dorobienia grupy (UC18, UC19), Uwaga do pozycji i Analiza AI (UC12), Rozwiązanie uwagi (UC15), atrybut przyczynaOpoznienia Planu powierzeń (UC16) oraz dataModyfikacji Powierzenia zajęć, potrzebny do pobierania samych zmian (UC17).",
]
MODEL_DERIVED = [
    "Zapotrzebowanie: /liczbaGrup = rzeczywistaLiczbaGrup, a gdy jej brak – liczba grup wyliczona z liczbaStudentow wg RB3; /liczbaGodzin = /liczbaGrup × Forma zajęć.liczbaGodzin; /godzinyNieobsadzone = /liczbaGodzin − suma liczbaGodzin jego Powierzeń zajęć.",
    "Roczne rozliczenie pensum: /pensumBazowe = Norma pensum.pensumBazowe × wymiarEtatu; /pensumPoZnizkach = /pensumBazowe − suma liczbaGodzin Zniżek pensum (z ograniczeniem RB5); /godzinyPowierzone = suma liczbaGodzin Powierzeń zajęć nauczyciela w Planach powierzeń obu Semestrów roku; /brakujaceGodziny = max(0, /pensumPoZnizkach − /godzinyPowierzone); /godzinyPonadwymiarowe = max(0, /godzinyPowierzone − /pensumPoZnizkach).",
    "Semestr: /oznaczenie = Rok akademicki.oznaczenie + „-Z” albo „-L”, np. 2026/27-Z.",
    "Plan powierzeń: /status = zatwierdzony, gdy dataZatwierdzenia jest ustawiona, w przeciwnym razie wPrzygotowaniu.",
    "Powierzenie zajęć: /poZatwierdzeniu = prawda, gdy dataModyfikacji jest późniejsza niż dataZatwierdzenia Planu powierzeń (dla planu niezatwierdzonego – fałsz).",
    "Wersja propozycji: /wymagaZgodyPisemnej = prawda, gdy adresat jest nauczycielem akademickim, a /godzinyPowierzone jego Rocznego rozliczenia pensum w roku Semestru wersji przekraczają Grupa pracownicza.progZgodyPisemnej (w %) /pensumBazowe – RB6.",
]
MODEL_CONSTRAINTS = [
    "Plan powierzeń jest unikalny dla pary (Instancja planu, Semestr) – RB1; Zapotrzebowanie – dla pary (Plan powierzeń, Forma zajęć).",
    "Wersja propozycji.numer jest kolejny i unikalny dla pary (Prowadzący, Semestr); najnowsza wersja ma największy numer. Roczne rozliczenie pensum jest unikalne dla pary (Nauczyciel akademicki, Rok akademicki).",
    "Norma pensum jest unikalna dla pary (Grupa pracownicza, stanowisko); limitZeZgodaProrektora, jeśli jest podany, jest większy niż limitMaksymalny.",
    "Osoba dokonująca powierzeń widzi i zmienia wyłącznie plany powierzeń kierunków wydziału wskazanego przez jej Konto użytkownika.",
    "Konto użytkownika nie musi być powiązane z Prowadzącym (np. pracownik działu kształcenia, administrator); prowadzący bez konta odpowiada przez odnośnik z jednorazowym tokenem.",
]
