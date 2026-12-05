#!/bin/sh
# Start_Python_Konsola.sh - odpowiednik Start_Python_Konsola.bat (Windows) dla Linuxa.
#   set PATH=%~dp0;%~dp0Scripts;%PATH%  -> PATH=$Python/bin:$Python/Scripts:$PATH
#   cd /d "%~dp0"                       -> cd do folderu Python/
#   cls                                 -> clear
#   cmd /k                              -> exec interaktywnej powloki ($SHELL)

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$SCRIPT_DIR"

PATH="$SCRIPT_DIR/bin:$SCRIPT_DIR/Scripts:$PATH"
export PATH

PY_EXE=""
for candidate in \
    "$SCRIPT_DIR/bin/python" \
    "$SCRIPT_DIR/bin/python3" \
    "$SCRIPT_DIR/python/bin/python"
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

clear 2>/dev/null || true
echo "========================================================"
echo "  LEKKI PYTHON 3.13 PORTABLE (gotowy do pracy!)"
echo "========================================================"
if [ -n "$PY_EXE" ]; then
    "$PY_EXE" --version
else
    echo "Nie znaleziono Pythona - zainstaluj: sh install_python_3.13.sh"
fi
echo
echo "  Wpisz:"
echo "    python przyklad.py   - aby uruchomic przykladowy skrypt"
echo "    python               - aby wejsc w tryb interaktywny"
echo "========================================================"
echo

exec "${SHELL:-/bin/sh}"
