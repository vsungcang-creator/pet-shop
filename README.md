# pet-shop

This is my online pet shop web application for our INTE 201 (COBOL - Structured Programming) activity. It connects a simple web interface to a COBOL program for order calculations.

## What This Project Does
Customers can view pet products, choose how many items they want to buy, and see their total bill. The prices and total calculations are computed using COBOL.

## Main Parts of the System
1. **User Interface (`public/`)**
   - Made with HTML, CSS, and JavaScript.
   - Shows the list of pet products, prices, and stock, and lets the user input order quantities.
2. **API Bridge (`server.py`)**
   - A Python script that connects the web page to the COBOL program.
   - Sends the user's order from the browser to COBOL and returns the calculated total back to the screen.
3. **COBOL Backend (`backend/`)**
   - Contains the COBOL source code that computes the subtotals, checks conditions/validations, and calculates the final total amount.

## Files in This Repository
- `.devcontainer/` - Setup files for GitHub Codespaces
- `backend/` - COBOL source code and compiled program
- `public/` - Web page files (HTML, CSS, JS)
- `tests/` - Test files
- `server.py` - Python server connecting the frontend and backend
- `README.md` - Project information

## How to Run
1. Open this repository in GitHub Codespaces.
2. Compile the COBOL program inside the `backend` folder (if needed).
3. Run the Python server in the terminal:
   `python3 server.py`
4. Open the forwarded port link in the browser to view the shop.

## Student Information
- **Name:** Sungcang, Vanessa A.
- **Course & Section:** BSITOUMN 2-1 | INTE 201 (COBOL - Structured Programming)
