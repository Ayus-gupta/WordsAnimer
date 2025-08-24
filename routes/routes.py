from flask import Blueprint, render_template, request, flash
from image_gen import Animate  # import the function

bp = Blueprint('main', __name__)

@bp.route("/", methods=["POST", "GET"])
def home():
    if request.method == "POST":
        try:
            # Get form inputs
            word = request.form.get("Word")
            font = request.form.get("font")
            color = request.form.get("color")

            # Validate inputs
            if not word:
                flash("Word cannot be empty.", "error")
                return render_template("index.html")

            # Generate image
            image_path = Animate(word, color=color, font=font)

            # Pass to template
            return render_template("show.html", image_path=image_path)

        except FileNotFoundError as e:
            flash(f"Font file not found: {e}", "error")
            return render_template("index.html")
        except ValueError as e:
            flash(f"Invalid input: {e}", "error")
            return render_template("index.html")
        except Exception as e:
            # Catch all unexpected errors
            flash(f"An unexpected error occurred: {e}", "error")
            return render_template("index.html")

    return render_template("index.html")
