import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import server


ROOT = Path(__file__).resolve().parents[1]


class CheckoutTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        compiler = shutil.which("cobc")
        if compiler is None:
            raise unittest.SkipTest("GnuCOBOL compiler is required for checkout tests.")

        cls.build_dir = tempfile.TemporaryDirectory()
        cls.executable = Path(cls.build_dir.name) / "petshop"
        subprocess.run(
            [
                compiler,
                "-x",
                "-free",
                "-o",
                str(cls.executable),
                str(ROOT / "backend" / "petshop.cob"),
            ],
            check=True,
            capture_output=True,
            text=True,
        )

    @classmethod
    def tearDownClass(cls):
        if hasattr(cls, "build_dir"):
            cls.build_dir.cleanup()

    def setUp(self):
        executable_patch = patch.object(server, "PETSHOP_EXECUTABLE", str(self.executable))
        executable_patch.start()
        self.addCleanup(executable_patch.stop)
        self.client = server.app.test_client()

    def test_checkout_returns_receipt_from_cobol(self):
        response = self.client.post(
            "/api/checkout",
            json={
                "cart": [{"id": 1, "qty": 2}, {"id": 5, "qty": 3}],
                "payment": 1700,
            },
        )

        self.assertEqual(response.status_code, 200)
        result = response.get_json()
        self.assertTrue(result["success"])
        self.assertEqual(
            [(item["name"], item["qty"], item["price"], item["subtotal"]) for item in result["items"]],
            [
                ("FULL PET GROOMING", 2, 600.0, 1200.0),
                ("PET CHEW TOY", 3, 150.0, 450.0),
            ],
        )
        self.assertEqual(
            result["summary"],
            {"grand_total": 1650.0, "payment": 1700.0, "change": 50.0},
        )

    def test_checkout_rejects_insufficient_payment(self):
        response = self.client.post(
            "/api/checkout",
            json={"cart": [{"id": 1, "qty": 1}], "payment": 500},
        )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()["error"], "Insufficient payment.")

    def test_checkout_rejects_invalid_product_id(self):
        response = self.client.post(
            "/api/checkout",
            json={"cart": [{"id": 99, "qty": 1}], "payment": 1000},
        )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()["error"], "Each item must have a valid product ID.")


if __name__ == "__main__":
    unittest.main()
