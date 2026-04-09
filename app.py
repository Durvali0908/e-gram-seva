from flask import Flask
from flask_cors import CORS
from database import create_tables
from user_routes import user_bp
from complaint_routes import complaint_bp
import os
import base64
from flask import send_from_directory

app = Flask(__name__)
CORS(app)

UPLOAD_FOLDER = "uploads"
os.makedirs(UPLOAD_FOLDER, exist_ok=True)
app.config["UPLOAD_FOLDER"] = UPLOAD_FOLDER
create_tables()


@app.route('/uploads/<filename>')
def uploaded_file(filename):
    return send_from_directory(app.config['UPLOAD_FOLDER'], filename)


# REGISTER ROUTES
app.register_blueprint(user_bp)
app.register_blueprint(complaint_bp)

@app.route('/')
def home():
    return "Server Running"

if __name__ == '__main__':
    app.run(host="0.0.0.0", port=5000, debug=True,use_reloader=False)

