# Linux-Python-Netflix

[English](#english) | [Polski](#polski)

---

## English

Linux version of the **Python 3.13 Light Portable** package (Polish:
*Lekki* — "light"; originally for Windows, from the Dropbox folder
`Python-3.13-Lekki-Portable-Win64`). The `.bat` scripts
were rewritten to `sh` and to **fish**, and `netflix.py` was first copied
byte for byte, then minimally patched for Linux (see the note at the bottom).

### Structure

```
Python/
├── install_python_3.13.sh      # Python 3.13.x installer for Linux (sh)
├── install_python_3.13.fish    # Python 3.13.x installer for Linux (fish)
├── Start_Python_Konsola.sh     # equivalent of Start_Python_Konsola.bat
├── Start_Python_Konsola.fish
├── Start_REPL.sh               # equivalent of Start_REPL.bat
├── Start_REPL.fish
└── Scripts/
    ├── netflix.py              # original from Dropbox + minimal Linux fix
    ├── Start_Netflix.sh        # equivalent of Start_Netflix.bat
    └── Start_Netflix.fish
```

The installed interpreter goes to `Python/bin/python` (next to `lib/`,
`include/`) and is in `.gitignore` — Python binaries are not kept in Git;
the installer recreates them locally.

### Installing Python 3.13 (Linux)

The same version as the Windows Portable (3.13.x), downloaded as a portable
CPython from `astral-sh/python-build-standalone` (GitHub Releases):

```sh
fish Python/install_python_3.13.fish
# or:
sh Python/install_python_3.13.sh
```

Requires: `curl` and `tar`. Reinstall: `FORCE=1 fish Python/install_python_3.13.fish`.

### Running Netflix

```sh
fish Python/Scripts/Start_Netflix.fish
# or:
sh Python/Scripts/Start_Netflix.sh
```

Like the `.bat`, the launcher:

1. looks for Python: first `Python/bin/python` (portable 3.13), then
   `python3`/`python` from PATH,
2. checks `import selenium` and installs selenium via pip if needed
   (equivalent of the `.bat` fragment with `errorlevel`),
3. launches `netflix.py` in the background (equivalent of
   `start "" pythonw ...`), saving its output to `Python/Scripts/Netflix.log`.

Other `.bat` equivalents:

```sh
fish Python/Start_Python_Konsola.fish   # console with PATH set to Python/bin and Python/Scripts
fish Python/Start_REPL.fish             # Python REPL only
# sh equivalents: Start_Python_Konsola.sh / Start_REPL.sh
```

### Note: netflix.py on Linux

The original `netflix.py` used `ctypes.windll.user32` (`GetSystemMetrics`,
`MessageBoxW`) — Windows-only API, so on Linux it crashed immediately
(`AttributeError: module 'ctypes' has no attribute 'windll'`). The file was
therefore minimally patched (at the repo owner's explicit request):

- screen size: `get_screen_size()` — WinAPI on Windows (unchanged),
  Tk (X11/Wayland) on Linux, 1920×1080 as a fallback,
- startup error: `MessageBoxW` only on Windows; on Linux the message goes
  to stderr, i.e. the console / `Netflix.log` file,
- "Chrome for Testing..." banner: the `--disable-infobars` flag hides it,
  and on Linux the code additionally prefers a regular system
  Chrome/Chromium (`google-chrome`/`chromium` from PATH) instead of
  Chrome for Testing downloaded by Selenium Manager. The `--test-type=gpu`
  flag is intentionally not used, because it opens a regular window with
  a tab bar instead of an app window (`--app` without a top bar); the
  bookmarks bar is also disabled in the profile preferences.

The rest of the file (Chrome options, scrollbar hiding, profile in the
`Data` directory) is unchanged, and the Windows version behaves exactly
like the original.

---

## Polski

Linuxowa wersja paczki **Python 3.13 Lekki Portable** (*Lekki* to po angielsku
*Light*, czyli lekka wersja; oryginalnie na Windows, z folderu Dropbox
`Python-3.13-Lekki-Portable-Win64`). Skrypty `.bat` zostały
przepisane na `sh` i na **fish**, a `netflix.py` najpierw skopiowano bajt
w bajt, a potem minimalnie poprawiono pod Linuxa (patrz sekcja na dole).

### Struktura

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

### Instalacja Pythona 3.13 (Linux)

Ta sama wersja co Windows Portable (3.13.x), pobierana jako przenośny
CPython z `astral-sh/python-build-standalone` (GitHub Releases):

```sh
fish Python/install_python_3.13.fish
# albo:
sh Python/install_python_3.13.sh
```

Wymaga: `curl` i `tar`. Ponowna instalacja: `FORCE=1 fish Python/install_python_3.13.fish`.

### Uruchomienie Netflixa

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

### Uwaga: netflix.py na Linuxie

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
