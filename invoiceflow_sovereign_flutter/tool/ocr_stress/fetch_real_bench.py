#!/usr/bin/env python3
"""Fetch 20 real unseen public invoices + ground truth from Hugging Face Datasets Server."""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

import requests

HF_ROWS_URL = "https://datasets-server.huggingface.co/rows"
CANDIDATES = [
    ("mathieu1256/FATURA2-invoices", "default", "train"),
    ("tasiam/FATURA2-invoices", "default", "train"),
    ("darentang/sroie", "default", "train"),
    ("jsdnrs/ICDAR2019-SROIE", "default", "train"),
    ("katanaml-org/invoices-donut-data-v1", "default", "train"),
    ("naver-clova-ix/cord-v2", "default", "train"),
]


def parse_money_cents(val: object) -> int | None:
    if val is None:
        return None
    if isinstance(val, (int, float)):
        return int(round(float(val) * 100))
    s = str(val).strip()
    if not s:
        return None
    m = re.search(r"([0-9][0-9.,]*)", s)
    if not m:
        return None
    num = m.group(1)
    if "," in num and "." in num:
        if num.rfind(",") > num.rfind("."):
            num = num.replace(".", "").replace(",", ".")
        else:
            num = num.replace(",", "")
    elif "," in num:
        parts = num.split(",")
        if len(parts) == 2 and len(parts[1]) == 2:
            num = num.replace(",", ".")
        else:
            num = num.replace(",", "")
    try:
        return int(round(float(num) * 100))
    except ValueError:
        return None


def norm_date(val: object) -> str | None:
    if val is None:
        return None
    s = str(val).strip()
    if not s:
        return None
    return s


def first_non_empty(d: dict, keys: list[str]) -> str | None:
    lower_map = {str(k).lower(): v for k, v in d.items()}
    for k in keys:
        if k.lower() in lower_map and lower_map[k.lower()] not in (None, "", "null"):
            v = lower_map[k.lower()]
            if isinstance(v, dict):
                for sub in ("text", "value"):
                    if v.get(sub):
                        return str(v[sub]).strip()
            else:
                return str(v).strip()
    return None


def extract_gt_from_row(dataset: str, row: dict) -> tuple[dict | None, str | None, str]:
    """Return (groundTruthDict, imageUrl, layoutKey) or (None, None, '')."""
    # Locate image URL
    img_url = None
    for k in ("image", "img", "file"):
        v = row.get(k)
        if isinstance(v, dict) and v.get("src"):
            img_url = str(v["src"])
            break
    if not img_url:
        return None, None, ""

    gt_obj = None
    for k in ("ground_truth", "entities", "annotations", "json", "label", "labels"):
        if k in row and row[k] is not None:
            raw = row[k]
            if isinstance(raw, str):
                try:
                    raw = json.loads(raw)
                except Exception:
                    continue
            if isinstance(raw, dict):
                gt_obj = raw.get("gt_parse", raw)
                break

    if not isinstance(gt_obj, dict):
        return None, None, ""

    # Unwrap common Donut/FATURA shapes
    if "header" in gt_obj and isinstance(gt_obj["header"], dict):
        merged = dict(gt_obj["header"])
        if isinstance(gt_obj.get("summary"), dict):
            merged.update(gt_obj["summary"])
        gt_flat = merged
    else:
        gt_flat = gt_obj

    # Handle CORD-v2 shape
    if "total" in gt_flat and isinstance(gt_flat["total"], dict) and "total_price" in gt_flat["total"]:
        total_cents = parse_money_cents(gt_flat["total"].get("total_price"))
        return (
            {
                "invoiceNumber": None,
                "vendorName": None,
                "amountCents": total_cents,
                "invoiceDate": None,
                "poNumber": None,
                "taxAmountCents": parse_money_cents(gt_flat.get("sub_total", {}).get("tax_price"))
                if isinstance(gt_flat.get("sub_total"), dict)
                else None,
            },
            img_url,
            str(row.get("id", "")),
        )

    inv_no = first_non_empty(
        gt_flat,
        ["invoice_no", "invoice_number", "inv_no", "number", "NUMBER", "id", "invoice_id"],
    )
    vendor = first_non_empty(
        gt_flat,
        ["seller", "company", "vendor", "vendor_name", "supplier", "from", "SELLER_NAME"],
    )
    amount_raw = first_non_empty(
        gt_flat,
        [
            "total_gross_worth",
            "total_amount",
            "total",
            "grand_total",
            "amount_due",
            "balance_due",
            "TOTAL",
            "amount",
        ],
    )
    date_raw = first_non_empty(
        gt_flat,
        ["invoice_date", "date", "DATE", "issue_date"],
    )
    po_raw = first_non_empty(
        gt_flat,
        ["po_number", "po_no", "po", "purchase_order", "PO_NUMBER"],
    )
    tax_raw = first_non_empty(
        gt_flat,
        ["tax", "vat", "tax_amount", "total_vat", "TAX", "GST"],
    )
    # FATURA nested {"TOTAL": {"text": "Total 240.00 EUR", ...}} or summary.total_gross_worth
    if amount_raw is None and isinstance(gt_obj.get("summary"), dict):
        amount_raw = first_non_empty(gt_obj["summary"], ["total_gross_worth", "total", "total_net_worth"])

    layout_key = str(row.get("template") or row.get("layout") or gt_flat.get("template") or "")
    amount_cents = parse_money_cents(amount_raw)
    if amount_cents is None and inv_no is None and vendor is None:
        return None, None, ""
    return (
        {
            "invoiceNumber": inv_no,
            "vendorName": vendor,
            "amountCents": amount_cents,
            "invoiceDate": norm_date(date_raw),
            "poNumber": po_raw,
            "taxAmountCents": parse_money_cents(tax_raw),
        },
        img_url,
        layout_key,
    )


def try_fetch_dataset(dataset: str, config: str, split: str, out_dir: Path, target: int = 20) -> list[dict] | None:
    print(f"Trying {dataset} ({config}/{split})...")
    resp = requests.get(
        HF_ROWS_URL,
        params={"dataset": dataset, "config": config, "split": split, "offset": 0, "length": 60},
        timeout=30,
    )
    if resp.status_code != 200:
        print(f"  HTTP {resp.status_code}: {resp.text[:160]}")
        return None
    payload = resp.json()
    rows = payload.get("rows") or []
    if not rows:
        print("  0 rows returned")
        return None
    sample_row = rows[0].get("row", {})
    print(f"  Got {len(rows)} rows; keys={list(sample_row.keys())}")
    for k in list(sample_row.keys())[:6]:
        if k not in ("image", "img"):
            print(f"    sample[{k}] = {str(sample_row[k])[:180]}")

    # Prefer diverse layouts if layout key exists
    extracted = []
    for item in rows:
        row = item.get("row", {})
        gt, img_url, layout_key = extract_gt_from_row(dataset, row)
        if gt is None or img_url is None:
            continue
        # Require at least 2 populated fields so benchmark is meaningful
        populated = sum(1 for v in gt.values() if v is not None and v != "")
        if populated < 2:
            continue
        extracted.append((layout_key, gt, img_url, item.get("row_idx")))

    if len(extracted) < target:
        print(f"  Only {len(extracted)} usable rows (need {target})")
        return None

    # Pick diverse layouts first, then fill up to target
    chosen = []
    seen_layouts = set()
    for entry in extracted:
        lk = entry[0]
        if lk and lk not in seen_layouts:
            seen_layouts.add(lk)
            chosen.append(entry)
            if len(chosen) >= target:
                break
    for entry in extracted:
        if len(chosen) >= target:
            break
        if entry not in chosen:
            chosen.append(entry)

    records = []
    for idx, (lk, gt, img_url, row_idx) in enumerate(chosen, 1):
        img_resp = requests.get(img_url, timeout=30)
        if img_resp.status_code != 200:
            print(f"  Failed image download {idx}: HTTP {img_resp.status_code}")
            continue
        ct = img_resp.headers.get("Content-Type", "")
        ext = ".jpg" if "jpeg" in ct or ".jpg" in img_url.lower() else ".png"
        fname = f"{idx:02d}{ext}"
        (out_dir / fname).write_bytes(img_resp.content)
        records.append(
            {
                "file": fname,
                "dataset": dataset,
                "rowIdx": row_idx,
                "layout": lk or None,
                "bytes": len(img_resp.content),
                "groundTruth": gt,
            }
        )
    if len(records) < target:
        print(f"  Downloaded only {len(records)}/{target} images")
        return None
    return records


def main() -> None:
    out_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/real-invoice-bench")
    out_dir.mkdir(parents=True, exist_ok=True)
    for ds, cfg, split in CANDIDATES:
        try:
            records = try_fetch_dataset(ds, cfg, split, out_dir, target=20)
        except Exception as exc:
            print(f"  Error on {ds}: {exc}")
            records = None
        if records:
            gt_path = out_dir / "ground_truth.json"
            gt_path.write_text(json.dumps({"dataset": ds, "count": len(records), "records": records}, indent=2), encoding="utf-8")
            print(f"SUCCESS: Saved {len(records)} real invoices from {ds} to {out_dir}")
            return
    print("FATAL: No accessible Hugging Face invoice dataset returned 20 usable rows.", file=sys.stderr)
    sys.exit(1)


if __name__ == "__main__":
    main()
