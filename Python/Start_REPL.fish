#!/usr/bin/env fish
# Start_REPL.fish - odpowiednik Start_REPL.bat (Windows) dla Linuxa.
#   set PATH=%~dp0;%~dp0Scripts;%PATH%  -> set -gx PATH $Python/bin $Python/Scripts $PATH
#   cd /d "%~dp0"                       -> cd do folderu Python/
#   "%~dp0python.exe"                   -> exec Python/bin/python (tryb interaktywny)
#   pause                               -> niepotrzebne (exec zastepuje proces)

# Katalog tego skryptu (fish 4: current-filename, fish 3: filename).
set -l script_file (status current-filename 2>/dev/null)
if test (count $script_file) -eq 0
    set script_file (status filename)
end
set -l script_dir (path resolve (dirname $script_file))
cd $script_dir

set -gx PATH $script_dir/bin $script_dir/Scripts $PATH

set -l py_exe ""
for candidate in $script_dir/bin/python $script_dir/bin/python3 $script_dir/python/bin/python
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
    echo "Nie znaleziono Pythona - zainstaluj: fish install_python_3.13.fish" >&2
    exit 1
end

exec $py_exe
