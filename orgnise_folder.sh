#!/bin/bash
# Setup script for Flask + Celery project structure

echo "📁 Setting up project structure..."

# Config folder
mkdir -p config
cat > config/settings.py << 'EOF'
import os

basedir = os.path.abspath(os.path.dirname(__file__))

class Config:
    SECRET_KEY = os.getenv("SECRET_KEY", "default-secret")
    DEBUG = False
    WTF_CSRF_ENABLED = True
    SQLALCHEMY_TRACK_MODIFICATIONS = False

class DevelopmentConfig(Config):
    DEBUG = True
    SQLITE_DB_DIR = os.path.join(basedir, "../data/database")
    SQLALCHEMY_DATABASE_URI = "sqlite:///" + os.path.join(SQLITE_DB_DIR, "dev.db")
    CELERY_BROKER_URL = "redis://localhost:6379/1"
    CELERY_RESULT_BACKEND = "redis://localhost:6379/2"

class ProductionConfig(Config):
    DEBUG = False
    SQLITE_DB_DIR = os.path.join(basedir, "../data/database")
    SQLALCHEMY_DATABASE_URI = "sqlite:///" + os.path.join(SQLITE_DB_DIR, "prod.db")
    CELERY_BROKER_URL = os.getenv("CELERY_BROKER_URL", "redis://localhost:6379/1")
    CELERY_RESULT_BACKEND = os.getenv("CELERY_RESULT_BACKEND", "redis://localhost:6379/2")
EOF

# Data models & database
mkdir -p data/models data/database
touch data/models/__init__.py
cat > data/models/user.py << 'EOF'
from app import db

class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(50), unique=True, nullable=False)
    email = db.Column(db.String(100), unique=True, nullable=False)
EOF

# Routes
mkdir -p routes
cat > routes/routes.py << 'EOF'
from flask import Blueprint, render_template

bp = Blueprint("main", __name__)

@bp.route("/")
def home():
    return render_template("index.html")

@bp.route("/about")
def about():
    return render_template("about.html")
EOF

# Celery setup
mkdir -p celery
cat > celery/worker.py << 'EOF'
from celery import Celery
from config.settings import DevelopmentConfig

celery_app = Celery("my_app")
celery_app.config_from_object({
    "broker_url": DevelopmentConfig.CELERY_BROKER_URL,
    "result_backend": DevelopmentConfig.CELERY_RESULT_BACKEND,
})
EOF

cat > celery/tasks.py << 'EOF'
from .worker import celery_app

@celery_app.task
def add(x, y):
    return x + y
EOF

# Templates & Static
mkdir -p templates static/css static/js static/img
cat > templates/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Home</title>
</head>
<body>
    <h1>Welcome to My Project</h1>
</body>
</html>
EOF

# Main Flask app
cat > app.py << 'EOF'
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
EOF

# Requirements file
cat > requirements.txt << 'EOF'
flask
flask_sqlalchemy
celery
redis
EOF

echo "✅ Project setup complete!"
