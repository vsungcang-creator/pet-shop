import math
import subprocess
from flask import Flask, request, jsonify, send_from_directory

app = Flask(__name__, static_folder="public", static_url_path="")
PETSHOP_EXECUTABLE = "./backend/petshop"
MAX_CART_ITEMS = 20

@app.route("/")
def index():
    return send_from_directory("public", "index.html")

@app.route("/api/checkout", methods=["POST"])
def checkout():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({"success": False, "error": "A JSON request body is required."}), 400

    cart = data.get("cart")
    if not isinstance(cart, list) or not cart:
        return jsonify({"success": False, "error": "The cart must contain at least one item."}), 400
    if len(cart) > MAX_CART_ITEMS:
        return jsonify({"success": False, "error": "The cart cannot contain more than 20 items."}), 400

    payment = data.get("payment")
    if (
        isinstance(payment, bool)
        or not isinstance(payment, (int, float))
        or payment < 0
        or payment > 9999999.99
        or not math.isfinite(payment)
    ):
        return jsonify({"success": False, "error": "Payment must be between 0 and 9999999.99."}), 400

    validated_cart = []
    for item in cart:
        if not isinstance(item, dict):
            return jsonify({"success": False, "error": "Each cart item must be an object."}), 400

        item_id = item.get("id")
        quantity = item.get("qty")
        if (
            isinstance(item_id, bool)
            or not isinstance(item_id, int)
            or item_id < 1
            or item_id > 11
        ):
            return jsonify({"success": False, "error": "Each item must have a valid product ID."}), 400
        if (
            isinstance(quantity, bool)
            or not isinstance(quantity, int)
            or quantity < 1
            or quantity > 99
        ):
            return jsonify({"success": False, "error": "Each item quantity must be between 1 and 99."}), 400
        validated_cart.append((item_id, quantity))

    lines = [f"{len(cart):02d}"]
    for item_id, quantity in validated_cart:
        lines.append(f"{item_id:02d}")
        lines.append(f"{quantity:02d}")
    lines.append(f"{payment:010.2f}")

    cobol_input = "\n".join(lines) + "\n"

    try:
        process = subprocess.run(
            [PETSHOP_EXECUTABLE, "--api"],
            input=cobol_input,
            text=True,
            capture_output=True,
            check=True
        )
    except FileNotFoundError:
        return jsonify({"success": False, "error": "The COBOL checkout executable was not found."}), 500
    except subprocess.CalledProcessError as e:
        detail = e.stderr.strip() or e.stdout.strip() or f"exit status {e.returncode}"
        return jsonify({"success": False, "error": f"COBOL execution failed: {detail}"}), 500

    items_receipt = []
    summary = None

    for line in process.stdout.strip().splitlines():
        parts = line.split("|")
        if parts[0] == "ERROR":
            error = "|".join(parts[1:]).strip() or "Checkout was rejected."
            return jsonify({"success": False, "error": error}), 400
        elif parts[0] == "ITEM":
            if len(parts) != 5:
                return jsonify({"success": False, "error": "Invalid item data returned by COBOL."}), 500
            try:
                items_receipt.append({
                    "name": parts[1].strip(),
                    "qty": int(parts[2]),
                    "price": float(parts[3]),
                    "subtotal": float(parts[4])
                })
            except ValueError:
                return jsonify({"success": False, "error": "Invalid item data returned by COBOL."}), 500
        elif parts[0] == "SUMMARY":
            if len(parts) != 4:
                return jsonify({"success": False, "error": "Invalid summary returned by COBOL."}), 500
            try:
                summary = {
                    "grand_total": float(parts[1]),
                    "payment": float(parts[2]),
                    "change": float(parts[3])
                }
            except ValueError:
                return jsonify({"success": False, "error": "Invalid summary returned by COBOL."}), 500

    if not items_receipt or summary is None:
        return jsonify({"success": False, "error": "COBOL returned an incomplete checkout receipt."}), 500

    return jsonify({
        "success": True,
        "items": items_receipt,
        "summary": summary
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)