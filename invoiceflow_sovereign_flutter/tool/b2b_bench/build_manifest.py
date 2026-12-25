#!/usr/bin/env python3
"""Build the frozen template-disjoint B2B benchmark manifest and extract ONLY
the dev/val baseline evaluation slice into /tmp/b2b-bench/eval_slice/.

STRICT HOLDOUT INVARIANT:
- For the 10 frozen Track B holdout templates (from FATURA2 Strat2_Split.txt
  `test_inds`), NEVER read annotation JSONs, NEVER print contents, and NEVER
  extract image files to disk. Compute SHA-256 directly from the zip stream in
  memory and record metadata only.
"""

from __future__ import annotations

import ast
import collections
import hashlib
import json
import re
import shutil
import sys
import zipfile
from pathlib import Path
from typing import Any

NON_EN_DREW_PDFS = {
    "clean-de-grid-eu-decimals",
    "clean-fr-right-header",
    "clean-nl-two-column",
    "multipage-5p-de-6",
}

EXPECTED_HOLD_TPL = [50, 7, 32, 39, 2, 12, 4, 49, 10, 25]

RE_INST = re.compile(r"Template(\d+)_Instance(\d+)\.jpg$")
RE_ORIG_JSON = re.compile(r"Original_Format/Template(\d+)_Instance(\d+)\.json$")
RE_INV_PREFIX = re.compile(
    r"^(?:tax\s+)?invoice\s*(?:#|no\.?|number|id)?\s*[:#\-]?\s*", re.IGNORECASE
)
RE_DATE_PREFIX = re.compile(r"^(?:invoice\s+)?date\s*:?\s*", re.IGNORECASE)
RE_PO_PREFIX = re.compile(r"^p\.?o\.?\s*(?:number|no\.?|#)?\s*:?\s*", re.IGNORECASE)
RE_MONEY = re.compile(r"(\d{1,3}(?:,\d{3})*\.\d{2}|\d+\.\d{2})")
RE_BANK_ACCT = re.compile(
    r"bank\s+account\s+(?:number|no\.?)\s*:?\s*([A-Z0-9\-]+)", re.IGNORECASE
)
RE_IBAN = re.compile(r"\b([A-Z]{2}\d{2}[A-Z0-9 ]{10,30})\b")


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def field_text(obj: Any) -> str | None:
    if isinstance(obj, dict):
        t = obj.get("text")
        if isinstance(t, str) and t.strip():
            return t.strip()
    elif isinstance(obj, str) and obj.strip():
        return obj.strip()
    return None


def parse_fatura_gt(d: dict[str, Any]) -> tuple[dict[str, Any], list[str]]:
    warnings: list[str] = []

    raw_num = field_text(d.get("NUMBER"))
    inv_num = None
    if raw_num:
        cleaned = RE_INV_PREFIX.sub("", raw_num.splitlines()[0]).strip()
        # Handle trailing extra label/date if present
        cleaned = cleaned.split()[0] if cleaned else ""
        inv_num = cleaned or None
        if not inv_num:
            warnings.append(f"empty_inv_num from {raw_num!r}")

    raw_seller = field_text(d.get("SELLER_NAME"))
    vendor_name = raw_seller.splitlines()[0].strip() if raw_seller else None

    raw_date = field_text(d.get("DATE"))
    inv_date = None
    if raw_date:
        inv_date = RE_DATE_PREFIX.sub("", raw_date.splitlines()[0]).strip() or None

    raw_total = field_text(d.get("TOTAL")) or field_text(d.get("AMOUNT_DUE"))
    amount_cents = None
    currency = None
    if raw_total:
        matches = RE_MONEY.findall(raw_total)
        if matches:
            amount_cents = round(float(matches[-1].replace(",", "")) * 100)
        else:
            warnings.append(f"unparsed_total from {raw_total!r}")
        for tok in ("USD", "EUR", "GBP", "INR", "CAD", "AUD", "$", "€", "£"):
            if tok in raw_total:
                currency = {"$": "USD", "€": "EUR", "£": "GBP"}.get(tok, tok)
                break

    raw_po = field_text(d.get("PO_NUMBER"))
    po_num = None
    if raw_po:
        cleaned_po = RE_PO_PREFIX.sub("", raw_po.splitlines()[0]).strip()
        po_num = cleaned_po.split()[0] if cleaned_po else None

    raw_pay = field_text(d.get("PAYMENT_DETAILS"))
    bank_acct = None
    if raw_pay:
        m = RE_BANK_ACCT.search(raw_pay)
        if m:
            bank_acct = m.group(1).strip()
        else:
            mi = RE_IBAN.search(raw_pay.upper())
            if mi:
                bank_acct = re.sub(r"\s+", "", mi.group(1))

    gt = {
        "invoiceNumber": inv_num,
        "vendorName": vendor_name,
        "amountCents": amount_cents,
        "invoiceDate": inv_date,
        "currency": currency,
        "poNumber": po_num,
        "bankAccount": bank_acct,
    }
    return gt, warnings


def parse_strat2_split(raw: str) -> tuple[list[int], list[int], list[int]]:
    ns: dict[str, Any] = {}
    for line in raw.splitlines():
        line = line.strip()
        if line.startswith(("train_inds", "dev_inds", "test_inds")):
            k, v = line.split("=", 1)
            k = k.strip()
            v = v.strip()
            if v in ns:
                ns[k] = list(ns[v])
            else:
                ns[k] = ast.literal_eval(v)
    train_inds = [int(x) for x in ns["train_inds"]]
    test_inds = [int(x) for x in ns["test_inds"]]
    if len(train_inds) != 40 or len(test_inds) != 10:
        raise ValueError(
            f"Unexpected Strat2 lengths: train={len(train_inds)}, test={len(test_inds)}"
        )
    if test_inds != EXPECTED_HOLD_TPL:
        raise ValueError(f"Unexpected holdout template list: {test_inds}")
    dev_tpls = train_inds[:30]
    val_tpls = train_inds[30:]
    return dev_tpls, val_tpls, test_inds


def drew_template_group(doc_id: str) -> str:
    return re.sub(r"-\d+$", "", doc_id)


def parse_money_any(raw: Any) -> int | None:
    if raw is None:
        return None
    if isinstance(raw, (int, float)):
        return round(float(raw) * 100)
    s = str(raw).strip()
    if not s:
        return None
    # Handle EU "1.234,56" vs US "1,234.56"
    m_eu = re.search(r"(\d{1,3}(?:\.\d{3})*,\d{2}|\d+,\d{2})\b", s)
    m_us = re.search(r"(\d{1,3}(?:,\d{3})*\.\d{2}|\d+\.\d{2})\b", s)
    if m_us:
        return round(float(m_us.group(1).replace(",", "")) * 100)
    if m_eu:
        return round(float(m_eu.group(1).replace(".", "").replace(",", ".")) * 100)
    return None


def main() -> None:
    bench_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/b2b-bench")
    manifest_out = Path(
        sys.argv[2]
        if len(sys.argv) > 2
        else "/home/pi/codestorm/invoiceflow_sovereign/.scratch/accuracy-95/benchmark_manifest.json"
    )
    eval_dir = bench_dir / "eval_slice"
    if eval_dir.exists():
        shutil.rmtree(eval_dir)
    (eval_dir / "track_a_dev").mkdir(parents=True, exist_ok=True)
    (eval_dir / "track_b_val").mkdir(parents=True, exist_ok=True)

    # =========================================================================
    # 1. Track A (DrewKraken EN digital PDFs), B2 scans, D adversarial PDFs/imgs
    # =========================================================================
    drew_root = bench_dir / "drew_ipp"
    drew_manifest = json.loads((drew_root / "manifest.json").read_text())

    en_pdf_docs = []
    drew_scans = []
    drew_adversarial = []
    for item in drew_manifest["documents"]:
        doc_id = item["doc_id"]
        ans_path = drew_root / "answers" / f"{doc_id}.json"
        ans = json.loads(ans_path.read_text())
        file_path = drew_root / ans["file"]
        digest = sha256_file(file_path)
        size = file_path.stat().st_size
        exp = ans.get("expected") or {}
        kind = ans.get("kind")
        render = ans.get("render")
        cat = ans.get("category")

        gt = {
            "invoiceNumber": exp.get("invoice_number"),
            "vendorName": exp.get("vendor_name"),
            "amountCents": round(float(exp["total"]) * 100)
            if exp.get("total") is not None
            else None,
            "invoiceDate": exp.get("invoice_date"),
            "currency": exp.get("currency"),
            "shouldFlag": bool(exp.get("should_flag")),
            "poNumber": None,
            "bankAccount": None,
        }

        if kind == "invoice" and render == "pdf":
            if doc_id in NON_EN_DREW_PDFS:
                continue
            en_pdf_docs.append(
                {
                    "id": doc_id,
                    "source": "drew_ipp",
                    "file": ans["file"],
                    "category": cat,
                    "templateGroup": drew_template_group(doc_id),
                    "pages": ans.get("pages", 1),
                    "bytes": size,
                    "sha256": digest,
                    "groundTruth": gt,
                }
            )
        elif cat == "scan" and kind == "invoice":
            drew_scans.append(
                {
                    "id": doc_id,
                    "source": "drew_ipp",
                    "file": ans["file"],
                    "category": cat,
                    "bytes": size,
                    "sha256": digest,
                    "groundTruth": gt,
                }
            )
        elif kind in {"credit_note", "statement", "multi_invoice"} or cat == "handwritten":
            drew_adversarial.append(
                {
                    "id": doc_id,
                    "source": "drew_ipp",
                    "file": ans["file"],
                    "category": cat,
                    "kind": kind,
                    "render": render,
                    "shouldFlag": bool(exp.get("should_flag", True)),
                    "bytes": size,
                    "sha256": digest,
                }
            )

    # Stratified template-group split (~50/50) by category
    groups_by_cat: dict[str, set[str]] = collections.defaultdict(set)
    for d in en_pdf_docs:
        groups_by_cat[d["category"]].add(d["templateGroup"])

    dev_groups: set[str] = set()
    hold_groups: set[str] = set()
    for cat in sorted(groups_by_cat):
        for idx, grp in enumerate(sorted(groups_by_cat[cat])):
            if idx % 2 == 0:
                dev_groups.add(grp)
            else:
                hold_groups.add(grp)
    assert dev_groups.isdisjoint(hold_groups), "Track A group overlap!"

    track_a_dev = []
    track_a_holdout = []
    slice_track_a_dev = []
    for d in sorted(en_pdf_docs, key=lambda x: x["id"]):
        if d["templateGroup"] in dev_groups:
            track_a_dev.append(d)
            dst = eval_dir / "track_a_dev" / f"{d['id']}.pdf"
            shutil.copy2(drew_root / d["file"], dst)
            slice_track_a_dev.append(
                {
                    "id": d["id"],
                    "sliceFile": f"track_a_dev/{d['id']}.pdf",
                    "templateGroup": d["templateGroup"],
                    "groundTruth": d["groundTruth"],
                }
            )
        else:
            track_a_holdout.append(d)

    # =========================================================================
    # 2. Track B (FATURA2.zip Strategy-2 30/10/10 unseen templates)
    # =========================================================================
    fatura_zip = bench_dir / "FATURA2.zip"
    track_b_holdout_entries = []
    track_b_val_entries = []
    slice_track_b_val = []
    val_gt_warnings: list[str] = []
    val_missing_core = collections.Counter()

    key_counts = collections.Counter()
    tpl_key_presence: dict[str, set[int]] = collections.defaultdict(set)
    po_parsed_count = 0
    po_parsed_tpls: set[int] = set()
    bank_parsed_count = 0
    bank_parsed_tpls: set[int] = set()
    coverage_sampled = 0

    with zipfile.ZipFile(fatura_zip, "r") as zf:
        strat_raw = zf.read("invoices_dataset_final/Strat2_Split.txt").decode("utf-8")
        dev_tpls, val_tpls, hold_tpls = parse_strat2_split(strat_raw)
        dev_set, val_set, hold_set = set(dev_tpls), set(val_tpls), set(hold_tpls)
        assert dev_set.isdisjoint(val_set)
        assert dev_set.isdisjoint(hold_set)
        assert val_set.isdisjoint(hold_set)

        white_by_tpl: dict[int, list[tuple[int, str]]] = collections.defaultdict(list)
        color_by_tpl: dict[int, list[tuple[int, str]]] = collections.defaultdict(list)
        orig_json_by_tpl: dict[int, list[tuple[int, str]]] = collections.defaultdict(list)

        for name in zf.namelist():
            if name.startswith("invoices_dataset_final/images/"):
                m = RE_INST.search(name)
                if m:
                    white_by_tpl[int(m.group(1))].append((int(m.group(2)), name))
            elif name.startswith("invoices_dataset_final/colored_images/"):
                m = RE_INST.search(name)
                if m:
                    color_by_tpl[int(m.group(1))].append((int(m.group(2)), name))
            elif name.startswith("invoices_dataset_final/Annotations/Original_Format/"):
                m = RE_ORIG_JSON.search(name)
                if m:
                    tpl = int(m.group(1))
                    # STRICT INVARIANT: never index or touch holdout annotations
                    if tpl in hold_set:
                        continue
                    orig_json_by_tpl[tpl].append((int(m.group(2)), name))

        for dmap in (white_by_tpl, color_by_tpl, orig_json_by_tpl):
            for tpl in dmap:
                dmap[tpl].sort(key=lambda x: x[0])

        # Frozen holdout: 20 white + 10 colored distinct instances per template
        for tpl in hold_tpls:
            w_list = white_by_tpl[tpl]
            c_map = {inst: nm for inst, nm in color_by_tpl[tpl]}
            chosen_w = w_list[:20]
            chosen_c_insts = [inst for inst, _ in w_list[20:] if inst in c_map][:10]
            if len(chosen_w) != 20 or len(chosen_c_insts) != 10:
                raise RuntimeError(
                    f"Holdout tpl {tpl}: insufficient instances w={len(chosen_w)}, c={len(chosen_c_insts)}"
                )
            for inst, entry in chosen_w:
                raw_bytes = zf.read(entry)
                track_b_holdout_entries.append(
                    {
                        "id": f"fatura2_T{tpl}_I{inst}_white",
                        "templateId": tpl,
                        "instanceId": inst,
                        "bgVariant": "white",
                        "zipEntry": entry,
                        "bytes": len(raw_bytes),
                        "sha256": sha256_bytes(raw_bytes),
                    }
                )
            for inst in chosen_c_insts:
                entry = c_map[inst]
                raw_bytes = zf.read(entry)
                track_b_holdout_entries.append(
                    {
                        "id": f"fatura2_T{tpl}_I{inst}_color",
                        "templateId": tpl,
                        "instanceId": inst,
                        "bgVariant": "color",
                        "zipEntry": entry,
                        "bytes": len(raw_bytes),
                        "sha256": sha256_bytes(raw_bytes),
                    }
                )

        # Track B val baseline slice: 3 white + 2 colored distinct instances per template (50 scans)
        for tpl in val_tpls:
            w_list = white_by_tpl[tpl]
            c_map = {inst: nm for inst, nm in color_by_tpl[tpl]}
            j_map = {inst: nm for inst, nm in orig_json_by_tpl[tpl]}
            chosen_w = [(inst, nm) for inst, nm in w_list if inst in j_map][:3]
            used = {inst for inst, _ in chosen_w}
            chosen_c = [
                (inst, c_map[inst])
                for inst, _ in w_list
                if inst not in used and inst in c_map and inst in j_map
            ][:2]
            for bg, pairs in (("white", chosen_w), ("color", chosen_c)):
                for inst, entry in pairs:
                    raw_bytes = zf.read(entry)
                    ann_raw = json.loads(zf.read(j_map[inst]).decode("utf-8"))
                    gt, warns = parse_fatura_gt(ann_raw)
                    for w in warns:
                        val_gt_warnings.append(f"T{tpl}_I{inst}: {w}")
                    for f in ("invoiceNumber", "vendorName", "amountCents", "invoiceDate"):
                        if gt[f] is None:
                            val_missing_core[f] += 1
                    fname = f"Template{tpl}_Instance{inst}_{bg}.jpg"
                    (eval_dir / "track_b_val" / fname).write_bytes(raw_bytes)
                    rec_id = f"fatura2_T{tpl}_I{inst}_{bg}"
                    track_b_val_entries.append(
                        {
                            "id": rec_id,
                            "templateId": tpl,
                            "templateGroup": f"Template{tpl}",
                            "instanceId": inst,
                            "bgVariant": bg,
                            "zipEntry": entry,
                            "bytes": len(raw_bytes),
                            "sha256": sha256_bytes(raw_bytes),
                            "groundTruth": gt,
                        }
                    )
                    slice_track_b_val.append(
                        {
                            "id": rec_id,
                            "sliceFile": f"track_b_val/{fname}",
                            "templateGroup": f"Template{tpl}",
                            "groundTruth": gt,
                        }
                    )

        # Field coverage across ALL 40 dev+val templates (10 instances each = 400 docs, zero holdout)
        for tpl in dev_tpls + val_tpls:
            for inst, j_entry in orig_json_by_tpl[tpl][:10]:
                coverage_sampled += 1
                ann_raw = json.loads(zf.read(j_entry).decode("utf-8"))
                for k, v in ann_raw.items():
                    has_val = (isinstance(v, dict) and bool(str(v.get("text", "")).strip())) or (
                        isinstance(v, list) and len(v) > 0
                    )
                    if has_val:
                        key_counts[k] += 1
                        tpl_key_presence[k].add(tpl)
                gt, _ = parse_fatura_gt(ann_raw)
                if gt["poNumber"]:
                    po_parsed_count += 1
                    po_parsed_tpls.add(tpl)
                if gt["bankAccount"]:
                    bank_parsed_count += 1
                    bank_parsed_tpls.add(tpl)

    # =========================================================================
    # 3. Track B2 (OOD sanity: drew_ipp scans + katanaml_test)
    # =========================================================================
    kt_root = bench_dir / "katanaml_test"
    kt_meta = json.loads((kt_root / "metadata.json").read_text())
    katanaml_entries = []
    kt_iban_count = 0
    for rec in kt_meta["records"]:
        img_path = kt_root / rec["file"]
        gt_obj = json.loads(rec["ground_truth"]).get("gt_parse", {})
        hdr = gt_obj.get("header") or {}
        summ = gt_obj.get("summary") or {}
        iban = hdr.get("iban")
        if iban and str(iban).strip():
            kt_iban_count += 1
        katanaml_entries.append(
            {
                "id": Path(rec["file"]).stem,
                "source": "katanaml_test",
                "file": rec["file"],
                "bytes": img_path.stat().st_size,
                "sha256": sha256_file(img_path),
                "groundTruth": {
                    "invoiceNumber": hdr.get("invoice_no"),
                    "vendorName": hdr.get("seller"),
                    "amountCents": parse_money_any(summ.get("total_gross_worth")),
                    "invoiceDate": hdr.get("invoice_date"),
                    "bankAccount": iban,
                },
            }
        )

    # =========================================================================
    # 4. Track D stress fixture inventory
    # =========================================================================
    stress_results_path = Path(
        "/home/pi/codestorm/invoiceflow_sovereign/docs/proof/ocr_stress_results.json"
    )
    stress_fixture_names: list[str] = []
    if stress_results_path.exists():
        sr = json.loads(stress_results_path.read_text())
        stress_fixture_names = [
            r.get("fileName") or r.get("file") or r.get("id")
            for r in sr.get("results", [])
        ]

    # =========================================================================
    # 5. Track C inventory
    # =========================================================================
    po_val_tpls = sorted(t for t in val_tpls if t in po_parsed_tpls)
    po_dev_tpls = sorted(t for t in dev_tpls if t in po_parsed_tpls)
    bank_val_tpls = sorted(t for t in val_tpls if t in bank_parsed_tpls)
    bank_dev_tpls = sorted(t for t in dev_tpls if t in bank_parsed_tpls)

    fatura_coverage = {
        "sampledDocs": coverage_sampled,
        "sampledTemplates": 40,
        "holdoutIncluded": False,
        "keys": {
            k: {
                "docs": c,
                "docRate": round(c / coverage_sampled, 4),
                "templates": len(tpl_key_presence[k]),
                "templateRate": round(len(tpl_key_presence[k]) / 40.0, 4),
            }
            for k, c in key_counts.most_common()
        },
        "parsedPoNumber": {
            "docs": po_parsed_count,
            "templates": len(po_parsed_tpls),
            "devTemplates": po_dev_tpls,
            "valTemplates": po_val_tpls,
        },
        "parsedBankAccount": {
            "docs": bank_parsed_count,
            "templates": len(bank_parsed_tpls),
            "devTemplates": bank_dev_tpls,
            "valTemplates": bank_val_tpls,
        },
    }

    manifest = {
        "version": 1,
        "generatedFrom": {
            "drew_ipp": {
                "license": "CC BY 4.0",
                "seed": drew_manifest.get("seed"),
                "count": drew_manifest.get("count"),
            },
            "fatura2": {
                "source": "Zenodo 10.5281/zenodo.10371464",
                "license": "CC BY 4.0",
                "zipBytes": fatura_zip.stat().st_size,
                "splitFile": "invoices_dataset_final/Strat2_Split.txt",
            },
            "katanaml_test": {
                "source": "katanaml-org/invoices-donut-data-v1 (test)",
                "license": "MIT",
                "count": len(katanaml_entries),
            },
        },
        "invariants": {
            "trackATemplateGroupsDisjoint": True,
            "trackBTemplatesDisjoint": True,
            "trackBHoldoutNeverInspected": True,
            "rawArchivesCommitted": False,
        },
        "summary": {
            "track_a_dev_count": len(track_a_dev),
            "track_a_holdout_count": len(track_a_holdout),
            "track_a_dev_groups": len(dev_groups),
            "track_a_holdout_groups": len(hold_groups),
            "track_b_dev_templates": len(dev_tpls),
            "track_b_val_templates": len(val_tpls),
            "track_b_holdout_templates": len(hold_tpls),
            "track_b_val_baseline_slice": len(track_b_val_entries),
            "track_b_holdout_scans": len(track_b_holdout_entries),
            "track_b2_count": len(drew_scans) + len(katanaml_entries),
            "track_d_drew_adversarial": len(drew_adversarial),
            "track_d_ocr_stress_fixtures": len(stress_fixture_names),
        },
        "track_a": {
            "excludedNonEnglish": sorted(NON_EN_DREW_PDFS),
            "dev": track_a_dev,
            "holdout": track_a_holdout,
        },
        "track_b": {
            "devTemplates": dev_tpls,
            "valTemplates": val_tpls,
            "holdoutTemplates": hold_tpls,
            "valBaselineSlice": track_b_val_entries,
            "valGroundTruthWarnings": val_gt_warnings,
            "valMissingCoreCounts": dict(val_missing_core),
            "holdoutScans": track_b_holdout_entries,
        },
        "track_b2": {
            "drew_scans": drew_scans,
            "katanaml_test": katanaml_entries,
        },
        "track_c_inventory": {
            "fatura2_dev_val_po_templates": len(po_parsed_tpls),
            "fatura2_val_po_templates": po_val_tpls,
            "fatura2_dev_val_bank_templates": len(bank_parsed_tpls),
            "fatura2_val_bank_templates": bank_val_tpls,
            "katanaml_iban_present": kt_iban_count,
            "syntheticBackfillRequired": {
                "poNumber": True,
                "bankAccount": True,
                "reason": (
                    f"FATURA2 dev+val has {len(po_parsed_tpls)}/40 PO templates "
                    f"({len(po_val_tpls)} in val) and {len(bank_parsed_tpls)}/40 bank "
                    f"account templates ({len(bank_val_tpls)} in val); katanaml_test "
                    f"has {kt_iban_count}/26 IBANs (OOD only). Tagged internal-synthetic "
                    "unseen-template pool (>=50 present + >=50 absent per field) needed "
                    "for a robust Track C acceptance gate."
                ),
            },
        },
        "track_d": {
            "drew_adversarial": drew_adversarial,
            "ocr_stress_results_ref": "docs/proof/ocr_stress_results.json",
            "ocr_stress_fixtures": stress_fixture_names,
        },
        "fatura2_field_coverage": fatura_coverage,
    }

    manifest_out.parent.mkdir(parents=True, exist_ok=True)
    manifest_out.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")

    slice_index = {
        "track_a_dev": slice_track_a_dev,
        "track_b_val": slice_track_b_val,
    }
    (eval_dir / "slice_index.json").write_text(
        json.dumps(slice_index, indent=2) + "\n", encoding="utf-8"
    )

    print("=== MANIFEST WRITTEN ===")
    print(json.dumps(manifest["summary"], indent=2))
    print("Track B val GT warnings:", len(val_gt_warnings), val_gt_warnings[:10])
    print("Track B val missing core:", dict(val_missing_core))
    print(
        f"FATURA2 coverage (40 dev+val tpl, {coverage_sampled} docs): "
        f"PO={po_parsed_count} ({len(po_parsed_tpls)} tpl, val={po_val_tpls}), "
        f"BANK={bank_parsed_count} ({len(bank_parsed_tpls)} tpl, val={bank_val_tpls})"
    )
    print(f"Wrote {manifest_out}")
    print(f"Wrote {eval_dir / 'slice_index.json'}")


if __name__ == "__main__":
    main()
