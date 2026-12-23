"""Estimate base token charges without sending a prompt or an API key. Python 3.9+."""
import argparse
import json
from decimal import Decimal
from pathlib import Path
from urllib.request import Request, urlopen

CATALOG = "https://tools.wishtoapp.com/data/estimate.json"


def rates(rows, model, count, tokens_in, tokens_out, days):
    for name, slug, groups in rows:
        if name.lower() != model.lower():
            continue
        for label, i, o in groups:
            i, o = Decimal(str(i)), Decimal(str(o))
            if not (i.is_finite() and o.is_finite() and i >= 0 and o >= 0):
                raise ValueError("Invalid catalogue price")
            per_million = Decimal(count * days) / 1_000_000
            amount = (i * tokens_in + o * tokens_out) * per_million
            yield {
                "model": name, "tier": label, "cny_per_m_in": str(i),
                "cny_per_m_out": str(o), "base_cny": format(amount, ".6f"),
            }


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("model", help="Exact model ID")
    ap.add_argument("--calls", default=500, type=int, help="Calls per day")
    ap.add_argument("--input", default=2000, type=int, help="Mean input tokens per call")
    ap.add_argument("--output", default=500, type=int, help="Mean output tokens per call")
    ap.add_argument("--days", default=30, type=int)
    ap.add_argument("--catalog", type=Path, help="Read a previously downloaded estimate.json offline")
    args = ap.parse_args()
    if not (1 <= args.days <= 31 and 0 < args.calls <= 100000000
            and 0 <= args.input <= 100000000 and 0 <= args.output <= 100000000):
        ap.error("Use positive calls, 1–31 days and non-negative token counts.")
    if args.catalog:
        raw = args.catalog.read_bytes()
    else:
        req = Request(CATALOG, headers={"User-Agent": "WishToApp-StarterKit/1.0"})
        with urlopen(req, timeout=15) as r:
            raw = r.read(2_000_000)
    data = json.loads(raw)
    result = list(rates(data["rows"], args.model, args.calls, args.input, args.output, args.days))
    if not result:
        ap.error("No exact token-priced model found. Check the current model list.")
    print(json.dumps({
        "snapshot_cst": data["date"],
        "monthly_calls": args.days * args.calls,
        "note": "Choose the applicable context tier. Excludes cache, tools, media and custom rates.",
        "estimates": result,
    }, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
