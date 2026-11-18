import pytds
from pytds.login import SspiAuth

def get_connection():
    connection = pytds.connect(
        server="127.0.0.1",
        port=1433,
        database="BoredGames",
        auth=SspiAuth(),
        timeout=5
    )
    return connection