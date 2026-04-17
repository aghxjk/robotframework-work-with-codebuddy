import json
import os
import time

COOKIE_FILE = os.path.join(os.path.dirname(__file__), "..", "..", ".session_cookies.json")
COOKIE_TTL = 3600  # cookies valid for 1 hour


def save_cookies(cookies):
    data = {"saved_at": time.time(), "cookies": cookies}
    with open(COOKIE_FILE, "w") as f:
        json.dump(data, f)


def load_cookies():
    if not os.path.exists(COOKIE_FILE):
        return None
    with open(COOKIE_FILE) as f:
        data = json.load(f)
    if time.time() - data["saved_at"] > COOKIE_TTL:
        os.remove(COOKIE_FILE)
        return None
    return data["cookies"]


def cookies_exist():
    cookies = load_cookies()
    return cookies is not None and len(cookies) > 0
