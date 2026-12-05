#!/usr/bin/env fish
# Start_Netflix.fish - wersja fish dla Linuxa, odpowiednik Start_Netflix.bat.
# Odpowiedniki z .bat:
#   chcp 65001            -> PYTHONUTF8=1 (konsola Linux jest UTF-8)
#   cd /d "%~dp0"         -> cd do katalogu tego skryptu (Python/Scripts)
#   pythonw.exe           -> zwykly python uruchomiony w tle (nohup ... &)
#   start "" pythonw ...  -> nohup python netflix.py >>Netflix.log 2>&1 &
#
# Kolejnosc szukania Pythona (jak w .bat najpierw przenosny, potem z PATH):
#   1. Python/bin/python            (Linux Python 3.13 z install_python_3.13.fish)
#   2. Python/python/bin/python     (alternatywny uklad po rozpakowaniu)
#   3. Python-Portable/bin/python   (stary uklad z Dropboxa, gdyby zostal)
#   4. python3 / python z PATH      (jak "python" w .bat)

# Katalog tego skryptu (fish 4: current-filename, fish 3: filename).
set -l script_file (status current-filename 2>/dev/null)
if test (count $script_file) -eq 0
    set script_file (status filename)
end
set -l script_dir (path resolve (dirname $script_file))
cd $script_dir

set -l py_exe ""
set -l candidates \
    $script_dir/../bin/python \
    $script_dir/../bin/python3 \
    $script_dir/../python/bin/python \
    $script_dir/../../Python-Portable/bin/python \
    $script_dir/../Python-Portable/bin/python

for candidate in $candidates
    if test -x $candidate
        set py_exe $candidate
        break
    end
end

if test -z "$py_exe"
    if command -q python3
        set py_exe python3
    else if command -q python
        set py_exe python
    end
end

if test -z "$py_exe"
    echo "Nie znaleziono Pythona." >&2
    echo "Zainstaluj Pythona 3.13 dla Linuxa:" >&2
    echo "  fish Python/install_python_3.13.fish" >&2
    echo "  sh Python/install_python_3.13.sh" >&2
    exit 1
end

# Odpowiednik: chcp 65001 >nul
set -gx PYTHONUTF8 1

# Odpowiednik: "%PY_EXE%" -c "import selenium" ... if errorlevel 1 (pip install selenium)
if not $py_exe -c "import selenium" >/dev/null 2>&1
    echo "Instalowanie biblioteki selenium w lekkim Pythonie..."
    if not $py_exe -m pip --version >/dev/null 2>&1
        $py_exe -m ensurepip --upgrade >/dev/null 2>&1
        or true
    end
    if not $py_exe -m pip install selenium
        # Systemowy Python (PEP 668 "externally managed") wymaga tej flagi.
        $py_exe -m pip install --break-system-packages selenium
    end
end

# Odpowiednik: start "" "%PYW_EXE%" "%~dp0netflix.py"
# Na Linuxie stdout/stderr trafia do Netflix.log (pythonw w .bat chowal wszystko).
nohup $py_exe $script_dir/netflix.py $argv >>$script_dir/Netflix.log 2>&1 &
disown
echo "Netflix uruchomiony w tle (Python: $py_exe)"
echo "Log bledow: $script_dir/Netflix.log"
