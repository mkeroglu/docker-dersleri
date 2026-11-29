import os
from flask import Flask
app = Flask(__name__)

@app.route("/")
def surum():
    return f"Merhaba! Ben sürüm {os.environ.get('SURUM', '?')}\n"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
