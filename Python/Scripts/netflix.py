import os
import ctypes
import subprocess
from selenium import webdriver
from selenium.webdriver.chrome.service import Service

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE_DIR, "Data")
os.makedirs(DATA_DIR, exist_ok=True)

# Wymiary okna z projektu w Figmie ("Chrome • bez górnego paska": 1120 x 740)
WIDTH, HEIGHT = 1120, 740
screen_w = ctypes.windll.user32.GetSystemMetrics(0)
screen_h = ctypes.windll.user32.GetSystemMetrics(1)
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

# Ukrycie komunikatu o automatyzacji
options.add_experimental_option("excludeSwitches", ["enable-automation"])
options.add_experimental_option("useAutomationExtension", False)
options.add_experimental_option("detach", True)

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
    ctypes.windll.user32.MessageBoxW(
        0,
        f"Nie udało się uruchomić okna aplikacji Netflix.\n"
        f"Upewnij się, że poprzednie okno aplikacji jest zamknięte.\n\nSzczegóły: {e}",
        "Netflix App — Błąd uruchomienia",
        0x10,
    )
