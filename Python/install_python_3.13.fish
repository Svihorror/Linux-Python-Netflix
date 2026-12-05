#!/usr/bin/env fish
# install_python_3.13.fish - instaluje TEJ SAMEJ wersji Pythona co Windows
# Portable (3.13.x), tylko ze wersje LINUX, do folderu Python/ obok skryptu.
#
# Zrodlo: astral-sh/python-build-standalone (GitHub Releases) - przenosny,
# relokowalny CPython 3.13.x na Linux x86_64 / aarch64 (install_only).
# Po instalacji interpreter jest w:  Python/bin/python3.13  (Python/bin/python)
#
# Uzycie:
#   fish install_python_3.13.fish
#   FORCE=1 fish install_python_3.13.fish   # zainstaluj od nowa mimo istniejacego Pythona
#   set -gx PYTHON_MINOR 3.13; fish install_python_3.13.fish

set -l python_minor 3.13
if set -q PYTHON_MINOR
    set python_minor $PYTHON_MINOR
end

# Katalog tego skryptu (fish 4: current-filename, fish 3: filename).
set -l script_file (status current-filename 2>/dev/null)
if test (count $script_file) -eq 0
    set script_file (status filename)
end
set -l script_dir (path resolve (dirname $script_file))
cd $script_dir

set -l py_bin $script_dir/bin/python

if test -x $py_bin
    set -l installed_version ($py_bin --version 2>&1)
    if string match -q "Python $python_minor.*" $installed_version
        if not set -q FORCE
            echo "Python $python_minor jest juz zainstalowany: $py_bin ($installed_version)"
            echo "Aby zainstalowac od nowa: FORCE=1 fish install_python_3.13.fish"
            exit 0
        end
    end
end

if test (uname -s) != Linux
    echo "Ten instalator jest tylko dla Linuxa." >&2
    echo "uname: "(uname -s) >&2
    exit 1
end

switch (uname -m)
    case x86_64 amd64
        set -l triple x86_64-unknown-linux-gnu
    case aarch64 arm64
        set -l triple aarch64-unknown-linux-gnu
    case '*'
        echo "Nieobslugiwana architektura: "(uname -m) >&2
        exit 1
end

if not command -q curl
    echo "Brak curl - zainstaluj curl." >&2
    exit 1
end
if not command -q tar
    echo "Brak tar - zainstaluj tar." >&2
    exit 1
end

set -l tmp_dir (mktemp -d)

set -l api_url https://api.github.com/repos/astral-sh/python-build-standalone/releases/latest
echo "Sprawdzanie najnowszego wydania CPython $python_minor (python-build-standalone)..."
if not curl -fsSL $api_url -o $tmp_dir/release.json
    echo "Nie udalo sie pobrac informacji o wydaniu z GitHuba." >&2
    rm -rf $tmp_dir
    exit 1
end

set -l tag (grep -oE '"tag_name": *"[^"]+"' $tmp_dir/release.json | head -n 1 | sed -E 's/.*: *"([^"]+)"/\1/')
set -l asset (grep -oE "cpython-$python_minor\\.[0-9]+\\+$tag-$triple-install_only\\.tar\\.gz" $tmp_dir/release.json | head -n 1)

if test -z "$tag" -o -z "$asset"
    echo "Nie znaleziono pakietu CPython $python_minor dla $triple w najnowszym wydaniu ($tag)." >&2
    echo "Zainstaluj Pythona 3.13 recznie (np. apt/dnf/pacman) albo uzyj uv: uv python install $python_minor" >&2
    rm -rf $tmp_dir
    exit 1
end

set -l download_url https://github.com/astral-sh/python-build-standalone/releases/download/$tag/$asset
echo "Pobieranie: $asset"
if not curl -fL -o $tmp_dir/python.tar.gz $download_url
    echo "Pobieranie pakietu nie powiodlo sie." >&2
    rm -rf $tmp_dir
    exit 1
end

echo "Rozpakowywanie do: $script_dir"
mkdir -p $tmp_dir/extract
if not tar -xzf $tmp_dir/python.tar.gz -C $tmp_dir/extract
    echo "Rozpakowywanie archiwum nie powiodlo sie." >&2
    rm -rf $tmp_dir
    exit 1
end

# Archiwum zawiera katalog python/ (bin/, lib/, include/, share/) - kopiujemy
# jego zawartosc wprost do Python/, zeby Python/bin/python byl interpreterem.
cp -a $tmp_dir/extract/python/. $script_dir/

rm -rf $tmp_dir

$py_bin --version

# pip: bootstrap przez ensurepip, jesli jeszcze go nie ma (jak w .bat przy selenium).
if not $py_bin -m pip --version >/dev/null 2>&1
    $py_bin -m ensurepip --upgrade >/dev/null 2>&1
    or echo "Uwaga: nie udalo sie zainstalowac pip (python -m ensurepip)." >&2
end
$py_bin -m pip --version
or true

echo ""
echo "Gotowe: Python $python_minor (Linux) w $script_dir/bin/python"
echo "Uruchom Netflixa:  fish Python/Scripts/Start_Netflix.fish"
echo "                   sh   Python/Scripts/Start_Netflix.sh"
