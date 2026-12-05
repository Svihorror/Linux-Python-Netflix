#!/bin/sh
# Start_REPL.sh - odpowiednik Start_REPL.bat (Windows) dla Linuxa.
#   set PATH=%~dp0;%~dp0Scripts;%PATH%  -> PATH=$Python/bin:$Python/Scripts:$PATH
#   cd /d "%~dp0"                       -> cd do folderu Python/
#   "%~dp0python.exe"                   -> exec Python/bin/python (tryb interaktywny)
#   pause                               -> niepotrzebne (exec zastepuje proces)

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

if [ -z "$PY_EXE" ]; then
    echo "Nie znaleziono Pythona - zainstaluj: sh install_python_3.13.sh" >&2
    exit 1
fi

exec "$PY_EXE"
