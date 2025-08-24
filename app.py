from flask import Flask
from flask_sqlalchemy import SQLAlchemy
from config.settings import DevelopmentConfig
from routes.routes import bp as routes_bp

app = Flask(__name__, template_folder="templates", static_folder="static")
app.config.from_object(DevelopmentConfig)

db = SQLAlchemy(app)

app.register_blueprint(routes_bp)

if __name__ == "__main__":
    app.run(debug=True)
