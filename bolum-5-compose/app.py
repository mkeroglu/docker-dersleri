import os
from flask import Flask
import redis

app = Flask(__name__)
r = redis.Redis(host=os.environ.get("REDIS_HOST", "localhost"), port=6379)

@app.route("/")
def sayac():
    n = r.incr("ziyaret")
    return f"Bu sayfa {n}. kez ziyaret edildi\n"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
