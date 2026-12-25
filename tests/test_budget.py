"""Reproduce the offline walkthrough without a key or a network request."""
import io
import json
from contextlib import redirect_stdout
from pathlib import Path
import unittest
from unittest.mock import patch
from xml.etree import ElementTree as ET

from scripts import api_budget

ROOT = Path(__file__).resolve().parents[1]


class OfflineBudget(unittest.TestCase):
    def test_demo_and_readme_output(self):
        output = io.StringIO()
        argv = ["api_budget.py", "demo-model", "--catalog", str(ROOT / "examples/demo.json")]
        with patch.object(api_budget, "urlopen") as fetch, patch("sys.argv", argv), redirect_stdout(output):
            api_budget.main()
        fetch.assert_not_called()
        data = json.loads(output.getvalue())
        self.assertEqual(data["monthly_calls"], 15000)
        self.assertEqual(data["estimates"][0]["base_cny"], "52.500000")
        figure = ET.parse(ROOT / "docs/budget-example.svg")
        rows = [elem.text for elem in figure.findall(".//{*}text")][2:]
        self.assertEqual(rows, output.getvalue().splitlines())
