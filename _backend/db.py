import os
import pytds
from pytds.login import SspiAuth
from dotenv import load_dotenv

load_dotenv()

def get_connection():
    settings = {
        "server": os.getenv("DB_SERVER", "127.0.0.1"),
        "port": int(os.getenv("DB_PORT", "1433")),
        "database": os.getenv("DB_NAME", "BoredGames"),
        "timeout": 5
    }

    if os.getenv("DB_AUTH", "windows").lower() == "windows":
        settings["auth"] = SspiAuth()
    else:
        settings["user"] = os.getenv("DB_USER")
        settings["password"] = os.getenv("DB_PASSWORD")

    return pytds.connect(**settings)