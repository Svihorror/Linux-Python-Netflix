#!/bin/sh
# install_python_3.13.sh - instaluje TEJ SAMEJ wersji Pythona co Windows
# Portable (3.13.x), tylko ze wersje LINUX, do folderu Python/ obok skryptu.
#
# Zrodlo: astral-sh/python-build-standalone (GitHub Releases) - przenosny,
# relokowalny CPython 3.13.x na Linux x86_64 / aarch64 (install_only).
# Po instalacji interpreter jest w:  Python/bin/python3.13  (Python/bin/python)
#
# Uzycie:
#   sh install_python_3.13.sh
#   FORCE=1 sh install_python_3.13.sh   # zainstaluj od nowa mimo istniejacego Pythona
#   PYTHON_MINOR=3.13 sh install_python_3.13.sh

set -eu

PYTHON_MINOR=${PYTHON_MINOR:-3.13}
FORCE=${FORCE:-0}

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$SCRIPT_DIR"

PY_BIN="$SCRIPT_DIR/bin/python"

if [ -x "$PY_BIN" ]; then
    INSTALLED_VERSION=$("$PY_BIN" --version 2>&1 || true)
    case "$INSTALLED_VERSION" in
        "Python $PYTHON_MINOR."*)
            if [ "$FORCE" != "1" ]; then
                echo "Python $PYTHON_MINOR jest juz zainstalowany: $PY_BIN ($INSTALLED_VERSION)"
                echo "Aby zainstalowac od nowa: FORCE=1 sh install_python_3.13.sh"
                exit 0
            fi
            ;;
    esac
fi

case "$(uname -s)" in
    Linux) ;;
    *) echo "Ten instalator jest tylko dla Linuxa (uname: $(uname -s))." >&2; exit 1 ;;
esac

case "$(uname -m)" in
    x86_64|amd64) TRIPLE="x86_64-unknown-linux-gnu" ;;
    aarch64|arm64) TRIPLE="aarch64-unknown-linux-gnu" ;;
    *) echo "Nieobslugiwana architektura: $(uname -m)" >&2; exit 1 ;;
esac

command -v curl >/dev/null 2>&1 || { echo "Brak curl - zainstaluj curl." >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "Brak tar - zainstaluj tar." >&2; exit 1; }

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

API_URL="https://api.github.com/repos/astral-sh/python-build-standalone/releases/latest"
echo "Sprawdzanie najnowszego wydania CPython $PYTHON_MINOR (python-build-standalone)..."
curl -fsSL "$API_URL" -o "$TMP_DIR/release.json"

TAG=$(grep -oE '"tag_name": *"[^"]+"' "$TMP_DIR/release.json" | head -n 1 | sed -E 's/.*: *"([^"]+)"/\1/')
ASSET=$(grep -oE "cpython-${PYTHON_MINOR}\.[0-9]+\+${TAG}-${TRIPLE}-install_only\.tar\.gz" "$TMP_DIR/release.json" | head -n 1)

if [ -z "$TAG" ] || [ -z "$ASSET" ]; then
    echo "Nie znaleziono pakietu CPython $PYTHON_MINOR dla $TRIPLE w najnowszym wydaniu ($TAG)." >&2
    echo "Zainstaluj Pythona 3.13 recznie (np. apt/dnf/pacman) albo uzyj uv: uv python install $PYTHON_MINOR" >&2
    exit 1
fi

DOWNLOAD_URL="https://github.com/astral-sh/python-build-standalone/releases/download/$TAG/$ASSET"
echo "Pobieranie: $ASSET"
curl -fL -o "$TMP_DIR/python.tar.gz" "$DOWNLOAD_URL"

echo "Rozpakowywanie do: $SCRIPT_DIR"
mkdir -p "$TMP_DIR/extract"
tar -xzf "$TMP_DIR/python.tar.gz" -C "$TMP_DIR/extract"

# Archiwum zawiera katalog python/ (bin/, lib/, include/, share/) - kopiujemy
# jego zawartosc wprost do Python/, zeby Python/bin/python byl interpreterem.
cp -a "$TMP_DIR/extract/python/." "$SCRIPT_DIR/"

"$PY_BIN" --version

# pip: bootstrap przez ensurepip, jesli jeszcze go nie ma (jak w .bat przy selenium).
if ! "$PY_BIN" -m pip --version >/dev/null 2>&1; then
    "$PY_BIN" -m ensurepip --upgrade >/dev/null 2>&1 || \
        echo "Uwaga: nie udalo sie zainstalowac pip (python -m ensurepip)." >&2
fi
"$PY_BIN" -m pip --version || true

echo ""
echo "Gotowe: Python $PYTHON_MINOR (Linux) w $SCRIPT_DIR/bin/python"
echo "Uruchom Netflixa:  fish Python/Scripts/Start_Netflix.fish"
echo "                   sh   Python/Scripts/Start_Netflix.sh"
