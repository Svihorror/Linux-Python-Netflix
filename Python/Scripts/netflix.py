import os
import sys
import shutil
import ctypes
import subprocess
from selenium import webdriver
from selenium.webdriver.chrome.service import Service

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "Data")
os.makedirs(DATA_DIR, exist_ok=True)

# Wymiary okna z projektu w Figmie ("Chrome • bez górnego paska": 1120 x 740)
WIDTH, HEIGHT = 1120, 740


def get_screen_size():
    """Rozmiar ekranu: WinAPI na Windows, Tk na Linuxie, awaryjnie 1920x1080."""
    if os.name == "nt":
        return (
            ctypes.windll.user32.GetSystemMetrics(0),
            ctypes.windll.user32.GetSystemMetrics(1),
        )
    try:
        import tkinter

        root = tkinter.Tk()
        size = (root.winfo_screenwidth(), root.winfo_screenheight())
        root.destroy()
        return size
    except Exception:
        return (1920, 1080)


screen_w, screen_h = get_screen_size()
pos_x = max(0, (screen_w - WIDTH) // 2)
pos_y = max(0, (screen_h - HEIGHT) // 2)

options = webdriver.ChromeOptions()
options.add_argument(f"--user-data-dir={DATA_DIR}")
options.add_argument("--app=https://www.netflix.com/pl/")
options.add_argument(f"--window-size={WIDTH},{HEIGHT}")
options.add_argument(f"--window-position={pos_x},{pos_y}")
options.add_argument("--hide-scrollbars")
options.add_argument("--no-first-run")
options.add_argument("--no-default-browser-check")
# Ukrycie banera "Chrome do testowania..." (Chrome for Testing z Selenium Managera):
# --disable-infobars chowa infobary nieinteraktywne. --test-type=gpu celowo tu
# nie ma: jako tryb testowy GPU otwiera zwykłe okno z paskiem kart/zakładek
# zamiast okna aplikacji (--app bez górnego paska).
options.add_argument("--disable-infobars")

if os.name != "nt":
    # Zwykly Chrome/Chromium z systemu jest lepszy od Chrome for Testing
    # pobieranego przez Selenium Managera (m.in. bez banera "do testowania"
    # i z automatycznymi aktualizacjami), wiec preferujemy go, jesli istnieje.
    for browser in ("google-chrome", "google-chrome-stable", "chromium", "chromium-browser"):
        binary = shutil.which(browser)
        if binary:
            options.binary_location = binary
            break

# Ukrycie komunikatu o automatyzacji
options.add_experimental_option("excludeSwitches", ["enable-automation"])
options.add_experimental_option("useAutomationExtension", False)
options.add_experimental_option("detach", True)
# Pasek zakladek (bookmarks bar) zawsze ukryty - okno aplikacji ma nie miec gornego paska.
options.add_experimental_option("prefs", {"bookmark_bar.show_on_all_tabs": False})

service = Service()
if os.name == "nt":
    service.creation_flags = subprocess.CREATE_NO_WINDOW

HIDE_SCROLLBAR_JS = """
(() => {
  const s = document.createElement('style');
  s.textContent = '* { scrollbar-width: none !important; } ::-webkit-scrollbar { display: none !important; width: 0 !important; height: 0 !important; }';
  (document.head || document.documentElement).appendChild(s);
})();
"""

try:
    driver = webdriver.Chrome(service=service, options=options)
    driver.set_window_rect(x=pos_x, y=pos_y, width=WIDTH, height=HEIGHT)
    driver.execute_cdp_cmd("Page.addScriptToEvaluateOnNewDocument", {"source": HIDE_SCROLLBAR_JS})
    driver.execute_script(HIDE_SCROLLBAR_JS)
except Exception as e:
    message = (
        "Nie udało się uruchomić okna aplikacji Netflix.\n"
        "Upewnij się, że poprzednie okno aplikacji jest zamknięte.\n\n"
        f"Szczegóły: {e}"
    )
    if os.name == "nt":
        ctypes.windll.user32.MessageBoxW(
            0,
            message,
            "Netflix App — Błąd uruchomienia",
            0x10,
        )
    else:
        # Linux: brak MessageBoxW - blad trafia na stderr (konsola / Netflix.log
        # z launchera Start_Netflix.sh / Start_Netflix.fish).
        print(message, file=sys.stderr)
