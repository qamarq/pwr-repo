import pathlib

CSS = """
*{box-sizing:border-box;margin:0;padding:0}
body{font-family:Arial,Helvetica,sans-serif;font-size:13px;color:#333;background:#fff;width:1000px;padding:14px}
.frame{border:2px solid #555;border-radius:6px;overflow:hidden}
.bar{border-bottom:1px solid #777;padding:8px 12px;display:flex;gap:16px;background:#eee}
.bar .r{margin-left:auto}
.vid{font-weight:bold;border:1px solid #555;padding:0 6px;background:#fff}
.body{display:flex}
.menu{width:170px;border-right:1px solid #999;padding:10px}
.menu div{padding:5px 6px;margin-bottom:3px;border:1px dashed #bbb}
.menu .on{border:1px solid #555;background:#eee}
.main{flex:1;padding:12px 14px}
.t{font-weight:bold;margin-bottom:4px}
.s{color:#777;margin-bottom:10px}
.box{border:1px solid #888;padding:10px;margin-bottom:10px}
.row{display:flex;gap:10px}
.col{flex:1}
table{width:100%;border-collapse:collapse;margin:4px 0}
th,td{border:1px solid #aaa;padding:4px 6px;text-align:left;vertical-align:top}
th{background:#eee}
.r{text-align:right}
.btn{display:inline-block;border:1px solid #555;padding:3px 10px;margin:4px 6px 0 0;background:#fff}
.btn.p{border-width:2px;font-weight:bold}
.in{border:1px solid #888;padding:3px 6px;min-height:24px;background:#fff;margin-bottom:6px}
label{display:block;color:#666;margin-top:6px}
.note{border:1px dashed #555;padding:6px 8px;margin:6px 0;background:#f6f6f6}
.ph{color:#999}
.modal{border:2px solid #555;padding:12px;margin:10px auto;width:560px;background:#fff;box-shadow:4px 4px 0 #bbb}
.dim{color:#bbb}
.leg{color:#666;font-size:11.5px;margin-top:4px}
.sm{font-size:12px}
.f{display:inline-block;margin-right:10px}
.f .in{display:inline-block;margin:0 0 0 4px;white-space:nowrap;vertical-align:middle;overflow:hidden}
"""

MENU_ODP = ["Pulpit", "Stan powierzeń", "Plan powierzeń", "Propozycje przydziałów", "Uwagi do rozwiązania", "Import / eksport"]
MENU_DK = ["Pulpit", "Zatwierdzone powierzenia", "Zgłoszenia grup"]


def menu(items, on):
    return '<div class="menu">' + ''.join(f'<div class="{"on" if i == on else ""}">{i}</div>' for i in items) + '</div>'


def frame(vid, title, user, content, items=None, on=None):
    m = menu(items, on) if items else ''
    return (f'<div class="frame"><div class="bar"><span class="vid">{vid}</span><span>FLAME</span><span>{title}</span>'
            f'<span class="r">{user}</span></div><div class="body">{m}<div class="main">{content}</div></div></div>')


def page(name, html):
    pathlib.Path(f'{name}.html').write_text(f'<!doctype html><html lang="pl"><head><meta charset="utf-8"><style>{CSS}</style></head><body>{html}</body></html>', encoding='utf8')


def tbl(head, rows, right=()):
    h = ''.join(f'<th class="{"r" if i in right else ""}">{c}</th>' for i, c in enumerate(head))
    b = ''.join('<tr>' + ''.join(f'<td class="{"r" if i in right else ""}">{c}</td>' for i, c in enumerate(r)) + '</tr>' for r in rows)
    return f'<table><tr>{h}</tr>{b}</table>'


def btn(t, primary=False):
    return f'<span class="btn{" p" if primary else ""}">[ {t} ]</span>'


ODP = 'Osoba dokonująca powierzeń'
SEM = '2026/27-Z'


def sel(v, w=150):
    return f'<span class="in" style="width:{w}px">{v} ▾</span>'


def txt(v, w=150):
    return f'<span class="in ph" style="width:{w}px">{v}</span>'


def filt(label, field):
    return f'<span class="f">{label}{field}</span>'


# UC06 V1 – plan powierzeń (widok startowy)
rows = [
    ["INZ003101", "Paradygmaty programowania", "W", "150", "1 [±]", "30", "30", "0", "obsadzone", btn("Zmień obsadę")],
    ["INZ003101", "Paradygmaty programowania", "L", "150", "12 [±]", "360", "300", "60", "<b>brak 60 h</b>", btn("Powierz") + btn("Zmień obsadę")],
    ["INZ003102", "Sieci komputerowe", "L", "150", "12 [±]", "360", "360", "0", "obsadzone", btn("Zmień obsadę")],
    ["INZ003103", "Programowanie systemów webowych", "W", "150", "1 [±]", "30", "0", "30", "<b>nieobsadzone</b>", btn("Powierz")],
    ["INZ003103", "Programowanie systemów webowych", "P", "150", "10 [±]", "300", "240", "60", "<b>brak 60 h</b>", btn("Powierz") + btn("Zmień obsadę")],
]
c = ('<div style="margin-bottom:6px">' + filt('Kierunek:', sel('Informatyka Stosowana', 170)) + filt('Plan:', sel(f'I st., stacj. – nabór 2025 · {SEM} (sem. 3)', 290)) + '</div>'
     f'<div class="s">Status: w przygotowaniu · obsadzono 1185 z 1335 h · termin przekazania 22.10.2026</div>'
     '<div>' + filt('Kurs:', txt('kod lub nazwa…', 150)) + filt('Forma:', sel('wszystkie', 105)) + filt('Stan:', sel('wszystkie', 110)) + btn("Wyślij propozycje") + btn("Zatwierdź plan") + '</div>'
     + '<div class="sm">' + tbl(["Kod ▲", "Kurs", "Forma", "Stud.", "Grupy", "Godz.", "Obsadz.", "Brak ▼", "Stan", "Akcje"], rows, right=(3, 4, 5, 6, 7)) + '</div>'
     '<div class="leg">[±] zmienia liczbę grup formy zajęć (UC19); „Zmień obsadę” otwiera powierzenia formy zajęć (UC08), także gdy jest obsadzona. Kliknięcie nagłówka sortuje tabelę.</div>')
page('uc06_v1', frame('V1', 'Plan powierzeń', ODP, c, MENU_ODP, 'Plan powierzeń'))

# UC06 V2 – formularz powierzenia
c = (f'<div class="t">Nowe powierzenie</div><div class="s">Informatyka Stosowana, I st., stacj. – nabór 2025 · {SEM} · Paradygmaty programowania – laboratorium (L), 30 h na grupę · nieobsadzone: 60 h</div>'
     '<div class="row"><div class="col"><div class="box"><label>Prowadzący *</label><div class="in">dr hab. inż. Piotr Nowak ▾</div>'
     + tbl(["Mogą prowadzić kurs", "Preferencja", "Pensum 2026/27 (powierz. / po zniżkach)"], [["dr inż. Anna Kowalska", "L", "210 / 240 h"], ["mgr inż. Tomasz Wiśniewski", "–", "195 / 240 h"], ["<b>dr hab. inż. Piotr Nowak</b>", "–", "285 / 240 h"]])
     + '<label>Liczba godzin * (1–60)</label><div class="in" style="width:120px">60</div></div></div>'
     '<div class="col"><div class="box"><div class="t">Podgląd pensum po zmianie</div>'
     + tbl(["", "Przed", "Po"], [["Godziny powierzone w roku 2026/27", "285 h", "345 h"], ["Pensum po zniżkach", "240 h", "240 h"], ["Realizacja", "119%", "144%"]])
     + '<div class="leg">Pensum po zniżkach = pensum bazowe z normy (adiunkt, grupa badawczo-dydaktyczna) × etat 1,0 − zniżki 0 h.</div>'
     '<div class="note">Ostrzeżenie (RB6): obciążenie przekroczy próg 125% pensum (300 h) – wymagana pisemna zgoda nauczyciela.</div>'
     '<div class="note">Ostrzeżenie (RB7): brakujące godziny mają: dr inż. Anna Kowalska (30 h), mgr inż. Tomasz Wiśniewski (45 h).</div>'
     '</div></div></div>' + btn("Zapisz powierzenie", True) + btn("Anuluj"))
page('uc06_v2', frame('V2', 'Plan powierzeń › Nowe powierzenie', ODP, c, MENU_ODP, 'Plan powierzeń'))

# UC09 – stan powierzeń
def summ(active=None):
    tiles = [("3585 h", "do powierzenia"), ("3495 h", "obsadzone"), ("90 h", "nieobsadzone"), ("2", "bez pełnego pensum"), ("1", "powyżej progu zgody"), ("18 / 4 / 1", "propozycje: zaakc. / oczek. / uwagi")]
    return ('<div class="row">' + ''.join(
        f'<div class="col box" style="{"border:2px solid #555" if l == active else ""}"><b>{v}</b><br><span class="s">{l}</span></div>' for v, l in tiles) + '</div>')


def uc09_controls(on, problems=True):
    tabs = ''.join(f'<span class="btn p">[ {t} ]</span>' if t == on else btn(t) for t in ("Obsada", "Pensum", "Propozycje"))
    return ('<div>' + tabs + '</div><div style="margin:4px 0">'
            + filt('Instancja planu:', sel('wszystkie', 100)) + filt('Kurs:', txt('kod lub nazwa…', 130)) + filt('Nauczyciel:', txt('nazwisko…', 100))
            + ('☑' if problems else '☐') + ' tylko problemy</div>')


rows = [["dr hab. inż. Piotr Nowak", "adiunkt, bad.-dyd.", "345 h", "240 h", "144%", "wymaga zgody (&gt; 125%)", "wysłana v2"],
        ["dr inż. Adam Lewandowski", "adiunkt, dyd.", "230 h", "240 h", "96%", "brakuje 10 h", "zaakc. milcząco"],
        ["dr inż. Ewa Zając", "st. wykładowca, dyd.", "300 h", "360 h", "83%", "brakuje 60 h", "zaakceptowana"]]
c = ('<div class="t">Stan powierzeń</div><div style="margin-bottom:6px">Semestr: ' + sel(SEM, 110) + '</div>' + summ() + uc09_controls("Pensum")
     + '<div class="sm">' + tbl(["Nauczyciel akademicki ▲", "Stanowisko, grupa", "Godz. w roku", "Pensum po zniżkach", "% ▼", "Stan", "Propozycja"], rows, right=(2, 3, 4)) + '</div>'
     + '<div class="leg">Godz. w roku – suma powierzeń w obu semestrach 2026/27; pensum po zniżkach = pensum bazowe z normy pensum (stanowisko, grupa pracownicza) × etat − zniżki; % = godz. w roku / pensum po zniżkach. '
       'Stan: „brakuje X h”, gdy godziny &lt; pensum; „wymaga zgody”, gdy godziny przekraczają próg zgody grupy pracowniczej; w pozostałych przypadkach „pełne pensum”. '
       'Kliknięcie nagłówka sortuje, kliknięcie kafelka ustawia zakres i filtr, wybór wiersza otwiera szczegóły (V2).</div>')
page('uc09_v1', frame('V1', 'Stan powierzeń', ODP, c, MENU_ODP, 'Stan powierzeń'))

rows = [["IST I st. stacj. – nabór 2025", "INZ003101", "Paradygmaty programowania", "L", "360", "300", "60"],
        ["IST I st. stacj. – nabór 2025", "INZ003103", "Programowanie systemów webowych", "W", "30", "0", "30"],
        ["IST I st. stacj. – nabór 2025", "INZ003103", "Programowanie systemów webowych", "P", "300", "240", "60"]]
c = ('<div class="t">Stan powierzeń</div><div style="margin-bottom:6px">Semestr: ' + sel(SEM, 110) + '</div>' + summ("nieobsadzone") + uc09_controls("Obsada")
     + '<div class="sm">' + tbl(["Instancja planu", "Kod ▲", "Kurs", "Forma", "Godz.", "Obsadz.", "Brak ▼"], rows, right=(4, 5, 6)) + '</div>'
     + '<div class="leg">Widok po wybraniu kafelka „nieobsadzone”: zakres „Obsada” z filtrem „tylko problemy”. Brak = godziny zapotrzebowania − suma godzin powierzeń.</div>')
page('uc09_v1b', frame('V1', 'Stan powierzeń', ODP, c, MENU_ODP, 'Stan powierzeń'))

rows = [["dr hab. inż. Piotr Nowak", "2", "05.10.2026", "12.10.2026", "wysłana"],
        ["dr inż. Anna Kowalska", "1", "02.10.2026", "09.10.2026", "zgłoszono uwagi"],
        ["mgr inż. Tomasz Wiśniewski", "1", "02.10.2026", "09.10.2026", "wysłana"]]
c = ('<div class="t">Stan powierzeń</div><div style="margin-bottom:6px">Semestr: ' + sel(SEM, 110) + '</div>' + summ() + uc09_controls("Propozycje")
     + '<div class="sm">' + tbl(["Prowadzący ▲", "Wersja", "Wysłana", "Termin odpowiedzi ▲", "Status"], rows, right=(1,)) + '</div>'
     + '<div class="leg">Zakres „Propozycje” z filtrem „tylko problemy”: najnowsze wersje propozycji bez odpowiedzi lub z uwagami.</div>')
page('uc09_v1c', frame('V1', 'Stan powierzeń', ODP, c, MENU_ODP, 'Stan powierzeń'))

c = ('<div class="t">dr inż. Anna Kowalska – rok akademicki 2026/27</div><div class="s">adiunkt, grupa badawczo-dydaktyczna, etat 1,0 · pensum bazowe 240 h · zniżki 0 h · pensum po zniżkach 240 h · próg zgody 125% (300 h)</div>'
     '<div class="row"><div class="col box"><div class="t">Powierzenia – 2026/27-Z (120 h)</div>'
     + tbl(["Kurs", "Forma", "Godz."], [["Bazy danych", "W", "30"], ["Programowanie systemów webowych", "P", "60"], ["Paradygmaty programowania", "L", "30"]], right=(2,))
     + '</div><div class="col box"><div class="t">Powierzenia – 2026/27-L (120 h)</div>'
     + tbl(["Kurs", "Forma", "Godz."], [["Inżynieria oprogramowania", "W", "30"], ["Inżynieria oprogramowania", "P", "90"]], right=(2,))
     + '</div></div><div class="box"><b>Razem 240 h / 240 h – pełne pensum</b> · propozycja 2026/27-Z: wersja 1, zgłoszono uwagi 05.10.2026</div>'
     + btn("Wróć do zestawienia"))
page('uc09_v2', frame('V2', 'Stan powierzeń › Szczegóły nauczyciela', ODP, c, MENU_ODP, 'Stan powierzeń'))

# UC12 – widoki prowadzącego
PR = 'dr inż. Anna Kowalska (prowadzący)'
poz = [["INZ003201", "Bazy danych", "W", "30"], ["INZ003103", "Programowanie systemów webowych", "P", "60"], ["INZ003101", "Paradygmaty programowania", "L", "30"]]
H = ["Kod", "Kurs", "Forma", "Godz."]
head = f'<div class="t">Propozycja przydziału – {SEM}, wersja 1</div><div class="s">wysłana 02.10.2026 · termin odpowiedzi 09.10.2026</div>'
c = (head + '<div class="row"><div class="col">' + tbl(H, poz, right=(3,))
     + '</div><div class="col box" style="max-width:330px">Pensum 2026/27: 240 / 240 h (100%)<br>2026/27-Z (ta propozycja): 120 h<br>2026/27-L (bieżące powierzenia): 120 h<br>Zgoda pisemna: niewymagana (próg 125% = 300 h)</div></div>'
     + '<div class="note">Brak odpowiedzi do 09.10.2026 oznacza akceptację propozycji.</div>' + btn("Akceptuję", True) + btn("Zgłaszam uwagi"))
page('uc12_v1', frame('V1', 'Propozycja przydziału', PR, c))

c = ('<div class="dim">' + head + tbl(H, poz) + '</div>'
     f'<div class="modal"><div class="t">Potwierdzenie akceptacji</div><p>Akceptujesz propozycję: 3 pozycje, 120 h w semestrze {SEM}.</p>'
     '<p style="margin-top:6px">☐ Wyrażam zgodę na obciążenie powyżej 125% pensum <span class="s">(pole widoczne tylko, gdy wymagana jest zgoda pisemna)</span></p>'
     + btn("Potwierdź", True) + btn("Anuluj") + '</div>')
page('uc12_v2', frame('V2', 'Propozycja przydziału', PR, c))

c = (head + tbl(H + ["Uwaga do pozycji"],
                 [p_ + [f'<span class="in" style="display:inline-block;width:150px">{u} ▾</span>'] for p_, u in zip(poz, ["bez zmian", "rezygnuję", "bez zmian"])], right=(3,))
     + '<label>Treść uwag * (10–2000 znaków)</label><div class="in" style="height:60px">Nie mogę prowadzić projektu z PSW – w tym semestrze mam urlop naukowy w czwartki. Chętnie przejmę w zamian dodatkową grupę laboratorium z Paradygmatów programowania.</div>'
     + btn("Wyślij uwagi", True) + btn("Wróć"))
page('uc12_v3', frame('V3', 'Propozycja przydziału › Zgłoszenie uwag', PR, c))

c = (f'<div class="t">Odpowiedź została zapisana</div><div class="box">Propozycja: {SEM}, wersja 1<br>Odpowiedź: zgłoszono uwagi (05.10.2026 14:12)<br>'
     'Osoba dokonująca powierzeń otrzymała powiadomienie. Potwierdzenie wysłano na adres e-mail.</div>' + btn("Zamknij"))
page('uc12_v4', frame('V4', 'Propozycja przydziału', PR, c))

# UC17 – dział kształcenia
DK = 'mgr Joanna Krawczyk (dział kształcenia)'
rows = [["☑", "Informatyka Stosowana", "I, stacj.", "nabór 2025", "3", "20.10.2026", "64", "1365", "1"],
        ["☑", "Informatyka Stosowana", "I, stacj.", "nabór 2024", "5", "19.10.2026", "58", "1230", "0"],
        ["☑", "Inżynieria Systemów", "I, stacj.", "nabór 2026", "1", "21.10.2026", "41", "990", "0"],
        ["–", "Informatyka Stosowana", "II, stacj.", "nabór 2026", "1", "w przygotowaniu", "–", "–", "–"]]
v1 = (f'<div class="t">Zatwierdzone powierzenia – semestr {SEM}</div><div class="s">semestr z najbliższym terminem przekazania (22.10.2026) · 3 z 4 planów zatwierdzone</div>'
      + '<div class="sm">' + tbl(["", "Kierunek", "Stopień, forma", "Instancja planu", "Sem.", "Zatwierdzony", "Powierzenia", "Godziny", "Zmienione po zatw."], rows, right=(4, 6, 7, 8)) + '</div>'
      '<div class="leg">Instancja planu – Instancja planu.oznaczenie; Sem. – numer etapu. Zmienione po zatw. – liczba powierzeń z datą modyfikacji późniejszą niż data zatwierdzenia planu (/poZatwierdzeniu), np. dorobione grupy.</div>'
      '<div class="row"><div class="col box"><b>Format pliku *</b><br>◉ XLSX &nbsp; ○ CSV (UTF-8, średnik)</div>'
      '<div class="col box"><b>Zakres</b><br>◉ wszystkie powierzenia<br>○ tylko zmiany od: <span class="in ph" style="display:inline-block;width:110px">dd.mm.rrrr</span></div></div>'
      + btn("Pokaż podgląd", True))
page('uc17_v1', frame('V1', 'Zatwierdzone powierzenia', DK, v1, MENU_DK, 'Zatwierdzone powierzenia'))

rows = [["IST", "I", "stacj.", "nabór 2025", "3", "INZ003101", "Paradygmaty programowania", "W", "30", "dr hab. inż. Piotr Nowak", "piotr.nowak@pwr.edu.pl", "nie"],
        ["IST", "I", "stacj.", "nabór 2025", "3", "INZ003101", "Paradygmaty programowania", "L", "60", "dr hab. inż. Piotr Nowak", "piotr.nowak@pwr.edu.pl", "nie"],
        ["IST", "I", "stacj.", "nabór 2025", "3", "INZ003102", "Sieci komputerowe", "L", "30", "dr inż. Anna Kowalska", "anna.kowalska@pwr.edu.pl", "tak"],
        ["…", "", "", "", "", "", "", "", "", "", "", ""]]
c = ('<div class="t">Podgląd pliku</div><div class="s">powierzenia_2026Z_2026-10-22.xlsx · 163 powierzenia · 3585 h · 3 plany</div>'
     + '<div style="font-size:11px">' + tbl(["Kier.", "Stopień", "Forma st.", "Instancja", "Sem.", "Kod", "Kurs", "Forma", "Godz.", "Prowadzący", "E-mail", "Po zatw."], rows, right=(4, 8)) + '</div>'
     '<div class="leg">Po zatw. – „tak”, gdy powierzenie zmieniono lub dodano po zatwierdzeniu planu (/poZatwierdzeniu).</div>'
     + btn("Pobierz XLSX", True) + btn("Wróć"))
page('uc17_v2', frame('V2', 'Zatwierdzone powierzenia › Podgląd', DK, c, MENU_DK, 'Zatwierdzone powierzenia'))

c = ('<div class="dim">' + f'<div class="t">Zatwierdzone powierzenia – semestr {SEM}</div>' + tbl(["", "Instancja planu", "Zatwierdzony"], [["☐", "…", "…"]]) + '</div>'
     '<div class="modal"><div class="t">Nie można przygotować pliku</div><ul style="margin-left:18px">'
     '<li>Wskaż co najmniej jeden plan powierzeń (K2).</li><li>Brak zmian w powierzeniach od 25.10.2026 (K3).</li></ul>'
     '<div class="leg">Błędny wybór: nie zaznaczono planu, data „zmiany od” jest późniejsza niż dzisiejsza lub w wybranym zakresie nie ma powierzeń.</div>' + btn("Zamknij", True) + '</div>')
page('uc17_v3', frame('K', 'Komunikat – błędy wyboru', DK, c, MENU_DK, 'Zatwierdzone powierzenia'))

c = ('<div class="dim">' + f'<div class="t">Zatwierdzone powierzenia – semestr {SEM}</div>' + '</div>'
     f'<div class="modal"><div class="t">Brak zatwierdzonych planów</div><p>Żaden plan powierzeń semestru {SEM} nie jest jeszcze zatwierdzony (K1).</p>'
     + tbl(["Plan w przygotowaniu", "Termin przekazania"], [["IST, I st., stacj. – nabór 2025 (sem. 3)", "22.10.2026"], ["IST, II st., stacj. – nabór 2026 (sem. 1)", "22.10.2026"]])
     + btn("Zamknij", True) + '</div>')
page('uc17_v4', frame('K', 'Komunikat – brak zatwierdzonych planów', DK, c, MENU_DK, 'Zatwierdzone powierzenia'))
