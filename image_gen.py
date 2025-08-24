import os
import matplotlib.pyplot as plt
import re

def rgba_to_tuple(rgba_str):
    """
    Convert 'rgba(r, g, b, a)' string to Matplotlib-compatible tuple (r/255, g/255, b/255, a).
    Returns original string if format doesn't match.
    """
    match = re.match(r'rgba\((\d+),\s*(\d+),\s*(\d+),\s*(\d*\.?\d+)\)', rgba_str)
    if match:
        r, g, b, a = match.groups()
        return (int(r)/255, int(g)/255, int(b)/255, float(a))
    return rgba_str  # fallback for named colors or hex codes

def Animate(word, color="blue", font="Arial", output_folder="static/img"):
    """
    Generate an image of a word/letter with a given color and font.
    Returns the relative path for Flask template.
    """

    # Validate input
    if not word or not word.strip():
        raise ValueError("Word cannot be empty")
    
    # Ensure output folder exists
    os.makedirs(output_folder, exist_ok=True)

    # Safe filename
    safe_word = "".join(c for c in word if c.isalnum() or c in ("_", "-"))
    filename = f"letter_{safe_word}.png"
    file_path = os.path.join(output_folder, filename)

    # Convert CSS rgba() to tuple if necessary
    color_tuple = rgba_to_tuple(color)

    # Create matplotlib figure
    plt.figure(figsize=(4, 4))
    try:
        plt.text(
            0.5, 0.5, word,
            fontsize=150,
            ha='center', va='center',
            fontweight='bold',
            color=color_tuple,
            fontname=font
        )
    except ValueError as e:
        print(f"[Warning] Invalid color or font: {color}, {font}. Using default color 'black' and font 'Arial'.")
        plt.text(
            0.5, 0.5, word,
            fontsize=150,
            ha='center', va='center',
            fontweight='bold',
            color='black',
            fontname='Arial'
        )

    plt.axis("off")  # hide axes

    # Save and close
    plt.savefig(file_path, bbox_inches="tight", transparent=True)
    plt.close()

    # Return relative path for template
    return f"img/{filename}"
