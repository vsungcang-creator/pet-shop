import subprocess
from flask import Flask, request, jsonify, send_from_directory

app = Flask(__name__, static_folder="public", static_url_path="")

@app.route("/")
def index():
    return send_from_directory("public", "index.html")

@app.route("/api/checkout", methods=["POST"])
def checkout():
    data = request.get_json()
    cart = data.get("cart", [])
    payment = float(data.get("payment", 0))

    # Build stdin payload for COBOL:
    # Line 1: number of items
    # Next lines: item_id and quantity pairs
    # Last line: payment amount
    lines = [f"{len(cart):02d}"]
    for item in cart:
        lines.append(f"{int(item['id']):02d}")
        lines.append(f"{int(item['qty']):02d}")
    lines.append(f"{payment:010.2f}")

    cobol_input = "\n".join(lines) + "\n"

    try:
        process = subprocess.run(
            ["./backend/petshop"],
            input=cobol_input,
            text=True,
            capture_output=True,
            check=True
        )
    except subprocess.CalledProcessError as e:
        return jsonify({"success": False, "error": f"COBOL execution failed: {e.stderr}"}), 500

    items_receipt = []
    summary = {}

    for line in process.stdout.strip().splitlines():
        parts = line.split("|")
        if parts[0] == "ERROR":
            return jsonify({"success": False, "error": parts[1]}), 400
        elif parts[0] == "ITEM":
            items_receipt.append({
                "name": parts[1],
                "qty": int(parts[2]),
                "price": float(parts[3]),
                "subtotal": float(parts[4])
            })
        elif parts[0] == "SUMMARY":
            summary = {
                "grand_total": float(parts[1]),
                "payment": float(parts[2]),
                "change": float(parts[3])
            }

    return jsonify({
        "success": True,
        "items": items_receipt,
        "summary": summary
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)