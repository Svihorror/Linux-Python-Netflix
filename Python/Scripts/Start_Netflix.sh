#!/bin/sh
# Start_Netflix.sh - odpowiednik Start_Netflix.bat (Windows) dla Linuxa.
# Odpowiedniki z .bat:
#   chcp 65001            -> PYTHONUTF8=1 (konsola Linux jest UTF-8)
#   cd /d "%~dp0"         -> cd do katalogu tego skryptu (Python/Scripts)
#   pythonw.exe           -> zwykly python uruchomiony w tle (nohup ... &)
#   start "" pythonw ...  -> nohup python netflix.py >>Netflix.log 2>&1 &
#
# Kolejnosc szukania Pythona (jak w .bat najpierw przenosny, potem z PATH):
#   1. Python/bin/python            (Linux Python 3.13 z install_python_3.13.sh)
#   2. Python/python/bin/python     (alternatywny uklad po rozpakowaniu)
#   3. Python-Portable/bin/python   (stary uklad z Dropboxa, gdyby zostal)
#   4. python3 / python z PATH      (jak "python" w .bat)

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$SCRIPT_DIR"

PY_EXE=""
for candidate in \
    "$SCRIPT_DIR/../bin/python" \
    "$SCRIPT_DIR/../bin/python3" \
    "$SCRIPT_DIR/../python/bin/python" \
    "$SCRIPT_DIR/../../Python-Portable/bin/python" \
    "$SCRIPT_DIR/../Python-Portable/bin/python"
do
    if [ -x "$candidate" ]; then
        PY_EXE="$candidate"
        break
    fi
done

if [ -z "$PY_EXE" ]; then
    if command -v python3 >/dev/null 2>&1; then
        PY_EXE="python3"
    elif command -v python >/dev/null 2>&1; then
        PY_EXE="python"
    fi
fi

if [ -z "$PY_EXE" ]; then
    echo "Nie znaleziono Pythona." >&2
    echo "Zainstaluj Pythona 3.13 dla Linuxa:" >&2
    echo "  sh Python/install_python_3.13.sh" >&2
    echo "  fish Python/install_python_3.13.fish" >&2
    exit 1
fi

# Odpowiednik: chcp 65001 >nul
PYTHONUTF8=1
export PYTHONUTF8

# Odpowiednik: "%PY_EXE%" -c "import selenium" ... if errorlevel 1 (pip install selenium)
if ! "$PY_EXE" -c "import selenium" >/dev/null 2>&1; then
    echo "Instalowanie biblioteki selenium w lekkim Pythonie..."
    if ! "$PY_EXE" -m pip --version >/dev/null 2>&1; then
        "$PY_EXE" -m ensurepip --upgrade >/dev/null 2>&1 || true
    fi
    if ! "$PY_EXE" -m pip install selenium; then
        # Systemowy Python (PEP 668 "externally managed") wymaga tej flagi.
        "$PY_EXE" -m pip install --break-system-packages selenium
    fi
fi

# Odpowiednik: start "" "%PYW_EXE%" "%~dp0netflix.py"
# Na Linuxie stdout/stderr trafia do Netflix.log (pythonw w .bat chowal wszystko).
LOG_FILE="$SCRIPT_DIR/Netflix.log"
nohup "$PY_EXE" "$SCRIPT_DIR/netflix.py" "$@" >>"$LOG_FILE" 2>&1 &
echo "Netflix uruchomiony w tle (Python: $PY_EXE)"
echo "Log bledow: $LOG_FILE"
