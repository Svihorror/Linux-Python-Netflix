# Linux-Python-Netflix

Linuxowa wersja paczki **Python 3.13 Lekki Portable** (oryginalnie na Windows,
z Dropboxa: `Python-3.13-Lekki-Portable-Win64`). Skrypty `.bat` zostały
przepisane na `sh` i na **fish**, a `netflix.py` najpierw skopiowano bajt
w bajt, a potem minimalnie poprawiono pod Linuxa (patrz sekcja na dole).

## Struktura

```
Python/
├── install_python_3.13.sh      # instalator Pythona 3.13.x dla Linuxa (sh)
├── install_python_3.13.fish    # instalator Pythona 3.13.x dla Linuxa (fish)
├── Start_Python_Konsola.sh     # odpowiednik Start_Python_Konsola.bat
├── Start_Python_Konsola.fish
├── Start_REPL.sh               # odpowiednik Start_REPL.bat
├── Start_REPL.fish
└── Scripts/
    ├── netflix.py              # oryginał z Dropboxa + minimalna poprawka Linux
    ├── Start_Netflix.sh        # odpowiednik Start_Netflix.bat
    └── Start_Netflix.fish
```

Zainstalowany interpreter trafia do `Python/bin/python` (obok `lib/`, `include/`)
i jest w `.gitignore` — binarek Pythona nie trzymamy w Git, instalator odtwarza
je lokalnie.

## Instalacja Pythona 3.13 (Linux)

Ta sama wersja co Windows Portable (3.13.x), pobierana jako przenośny
CPython z `astral-sh/python-build-standalone` (GitHub Releases):

```sh
fish Python/install_python_3.13.fish
# albo:
sh Python/install_python_3.13.sh
```

Wymaga: `curl` i `tar`. Ponowna instalacja: `FORCE=1 fish Python/install_python_3.13.fish`.

## Uruchomienie Netflixa

```sh
fish Python/Scripts/Start_Netflix.fish
# albo:
sh Python/Scripts/Start_Netflix.sh
```

Jak `.bat`, launcher:

1. szuka Pythona: najpierw `Python/bin/python` (przenośny 3.13), potem
   `python3`/`python` z PATH,
2. sprawdza `import selenium` i w razie potrzeby instaluje selenium przez pip
   (odpowiednik fragmentu `.bat` z `errorlevel`),
3. uruchamia `netflix.py` w tle (odpowiednik `start "" pythonw ...`),
   zapisując jego wyjście do `Python/Scripts/Netflix.log`.

Pozostałe odpowiedniki `.bat`:

```sh
fish Python/Start_Python_Konsola.fish   # konsola z PATH na Python/bin i Python/Scripts
fish Python/Start_REPL.fish             # sam REPL Pythona
# odpowiedniki sh: Start_Python_Konsola.sh / Start_REPL.sh
```

## Uwaga: netflix.py na Linuxie

Pierwotny `netflix.py` używał `ctypes.windll.user32` (`GetSystemMetrics`,
`MessageBoxW`) — API tylko Windows, przez co na Linuxie padał od razu
(`AttributeError: module 'ctypes' has no attribute 'windll'`). Plik został
więc minimalnie poprawiony (na wyraźną prośbę właściciela repo):

- rozmiar ekranu: `get_screen_size()` — WinAPI na Windows (bez zmian),
  Tk (X11/Wayland) na Linuxie, awaryjnie 1920×1080,
- błąd uruchomienia: `MessageBoxW` tylko na Windows; na Linuxie komunikat
  trafia na stderr, czyli do konsoli / pliku `Netflix.log`,
- baner „Chrome do testowania…”: flaga `--disable-infobars` go ukrywa,
  a na Linuxie kod dodatkowo preferuje zwykły Chrome/Chromium z systemu
  (`google-chrome`/`chromium` z PATH) zamiast Chrome for Testing pobieranego
  przez Selenium Managera. Flaga `--test-type=gpu` celowo nie jest używana,
  bo otwiera zwykłe okno z paskiem kart/zakładek zamiast okna aplikacji
  (`--app` bez górnego paska); pasek zakładek (bookmarks bar) jest też
  wyłączony w preferencjach profilu.

Reszta pliku (opcje Chrome, ukrywanie scrollbarów, profil w katalogu `Data`)
jest bez zmian, a wersja Windows zachowuje się tak jak oryginał.
