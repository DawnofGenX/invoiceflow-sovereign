#!/usr/bin/env python3
"""Download open-license B2B invoice benchmark corpora into an ephemeral local cache.

Corpora fetched (never committed to git):
  1. DrewKraken/invoice-extraction-benchmark (CC BY 4.0, ~0.7 MB)
  2. Zenodo FATURA2.zip (DOI 10.5281/zenodo.10371464, CC BY 4.0, ~690.7 MB)
  3. katanaml-org/invoices-donut-data-v1 test split (MIT, 26 images)
"""

from __future__ import annotations

import json
import shutil
import sys
import zipfile
from pathlib import Path

import requests

DREW_ZIP_URL = "https://github.com/DrewKraken/invoice-extraction-benchmark/archive/refs/heads/main.zip"
FATURA2_URL = "https://zenodo.org/records/10371464/files/FATURA2.zip?download=1"
KATANAML_TEST_URL = "https://datasets-server.huggingface.co/rows"


def stream_download(url: str, dest: Path, label: str) -> None:
    tmp = dest.with_suffix(dest.suffix + ".part")
    print(f"[fetch] Downloading {label} -> {dest}")
    with requests.get(url, stream=True, timeout=(30, 300)) as r:
        r.raise_for_status()
        total = int(r.headers.get("Content-Length") or 0)
        done = 0
        last_pct = -1
        with tmp.open("wb") as f:
            for chunk in r.iter_content(chunk_size=1024 * 1024):
                if not chunk:
                    continue
                f.write(chunk)
                done += len(chunk)
                if total > 0:
                    pct = int(done * 100 / total)
                    if pct >= last_pct + 10:
                        last_pct = pct
                        print(f"  {label}: {pct}% ({done / (1024*1024):.1f} / {total / (1024*1024):.1f} MiB)", flush=True)
    tmp.replace(dest)
    print(f"  {label}: DONE ({dest.stat().st_size / (1024*1024):.2f} MiB)")


def fetch_drew(cache_dir: Path) -> None:
    drew_dir = cache_dir / "drew_ipp"
    if (drew_dir / "manifest.json").exists():
        print("[fetch] drew_ipp already present; skipping")
        return
    zip_path = cache_dir / "drew_ipp.zip"
    if not zip_path.exists():
        stream_download(DREW_ZIP_URL, zip_path, "drew_ipp")
    with zipfile.ZipFile(zip_path) as zf:
        prefix = "invoice-extraction-benchmark-main/corpus/v1/"
        drew_dir.mkdir(parents=True, exist_ok=True)
        for member in zf.infolist():
            if not member.filename.startswith(prefix) or member.is_dir():
                continue
            rel = member.filename[len(prefix):]
            target = drew_dir / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            with zf.open(member) as src, target.open("wb") as dst:
                shutil.copyfileobj(src, dst)
    print(f"[fetch] unpacked drew_ipp into {drew_dir}")


def fetch_fatura2(cache_dir: Path) -> None:
    zip_path = cache_dir / "FATURA2.zip"
    if zip_path.exists():
        try:
            with zipfile.ZipFile(zip_path) as zf:
                names = zf.namelist()
            print(f"[fetch] FATURA2.zip already valid ({len(names)} entries); skipping")
            return
        except zipfile.BadZipFile:
            print("[fetch] Existing FATURA2.zip corrupt; re-downloading")
            zip_path.unlink()
    stream_download(FATURA2_URL, zip_path, "FATURA2.zip")
    with zipfile.ZipFile(zip_path) as zf:
        names = zf.namelist()
    print(f"[fetch] FATURA2.zip verified ({len(names)} entries)")
    print("  Sample entries:", names[:15])


def fetch_katanaml_test(cache_dir: Path) -> None:
    k_dir = cache_dir / "katanaml_test"
    meta_path = k_dir / "metadata.json"
    if meta_path.exists():
        print("[fetch] katanaml_test already present; skipping")
        return
    k_dir.mkdir(parents=True, exist_ok=True)
    resp = requests.get(
        KATANAML_TEST_URL,
        params={
            "dataset": "katanaml-org/invoices-donut-data-v1",
            "config": "default",
            "split": "test",
            "offset": 0,
            "length": 40,
        },
        timeout=30,
    )
    resp.raise_for_status()
    rows = resp.json().get("rows") or []
    records = []
    for item in rows:
        idx = item.get("row_idx", len(records))
        row = item.get("row", {})
        img_info = row.get("image") or {}
        src = img_info.get("src")
        if not src:
            continue
        ir = requests.get(src, timeout=30)
        ir.raise_for_status()
        ct = ir.headers.get("Content-Type", "")
        ext = ".jpg" if "jpeg" in ct or ".jpg" in src.lower() else ".png"
        fname = f"katanaml_test_{idx:03d}{ext}"
        (k_dir / fname).write_bytes(ir.content)
        records.append({
            "file": fname,
            "row_idx": idx,
            "bytes": len(ir.content),
            "ground_truth": row.get("ground_truth"),
        })
    meta_path.write_text(json.dumps({"count": len(records), "records": records}, indent=2), encoding="utf-8")
    print(f"[fetch] katanaml_test saved {len(records)} images into {k_dir}")


def main() -> None:
    cache_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/b2b-bench")
    cache_dir.mkdir(parents=True, exist_ok=True)
    fetch_drew(cache_dir)
    fetch_katanaml_test(cache_dir)
    fetch_fatura2(cache_dir)
    print("[fetch] ALL CORPORA READY.")


if __name__ == "__main__":
    main()
