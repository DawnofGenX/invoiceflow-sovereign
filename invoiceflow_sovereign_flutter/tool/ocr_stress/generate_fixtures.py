#!/usr/bin/env python3
"""Generate 24 deterministic OCR stress-suite fixtures + manifest.json."""

from __future__ import annotations

import json
import os
import random
import sys
from pathlib import Path

import fitz  # pymupdf
from PIL import Image, ImageDraw, ImageFilter, ImageFont

random.seed(42)

FONT_CANDIDATES = [
    "/usr/share/fonts/truetype/ubuntu/Ubuntu-R.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
]


def load_font(size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for path in FONT_CANDIDATES:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default(size=size)


def render_lines_image(
    lines: list[str],
    *,
    width: int = 1654,
    height: int = 2339,
    bg: tuple[int, int, int] = (255, 255, 255),
    fg: tuple[int, int, int] = (15, 15, 15),
    font_size: int = 34,
    line_step: int = 68,
    margin_x: int = 100,
    margin_y: int = 120,
) -> Image.Image:
    img = Image.new("RGB", (width, height), bg)
    draw = ImageDraw.Draw(img)
    font = load_font(font_size)
    y = margin_y
    for line in lines:
        draw.text((margin_x, y), line, fill=fg, font=font)
        y += line_step
    return img


def invoice_lines(
    inv_no: str,
    amount: str,
    po: str,
    line_item_desc: str = "Widget A",
    qty: str = "1",
    date: str = "2026-12-22",
) -> list[str]:
    return [
        "INVOICE",
        "Vendor: Meridian Components",
        f"Invoice Number: {inv_no}",
        f"Invoice Date: {date}",
        "Currency: USD",
        f"PO Number: {po}",
        f"Amount: {amount}",
        "Bank Name: First National Bank",
        "Bank Account: 1234567890",
        f"Line Item: {line_item_desc} | Qty: {qty} | Unit Price: {amount} | Total: {amount}",
    ]


def save_image_pdf(images: list[Image.Image], path: Path, *, page_size: tuple[float, float] = (595, 842)) -> None:
    doc = fitz.open()
    for i, img in enumerate(images):
        tmp = path.with_suffix(f".tmp_{i}.png")
        img.save(tmp, format="PNG")
        page = doc.new_page(width=page_size[0], height=page_size[1])
        page.insert_image(fitz.Rect(0, 0, page_size[0], page_size[1]), filename=str(tmp))
        tmp.unlink()
    doc.save(path)
    doc.close()


def add_text_page(doc: fitz.Document, lines: list[str], *, font_size: float = 12) -> None:
    page = doc.new_page(width=595, height=842)
    y = 72
    for line in lines:
        page.insert_text((50, y), line, fontsize=font_size, fontname="helv")
        y += font_size * 1.65


def expected_dict(inv_no: str, amount_cents: int, po: str) -> dict:
    return {
        "invoiceNumber": inv_no,
        "vendorName": "Meridian Components",
        "amountCents": amount_cents,
        "poNumber": po,
        "bankName": "First National Bank",
        "bankAccount": "1234567890",
    }


def main() -> None:
    out_dir = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/ocr-stress/fixtures")
    out_dir.mkdir(parents=True, exist_ok=True)
    fixtures: list[dict] = []

    def record(
        name: str,
        family: str,
        pages: int,
        *,
        browser_ocr: bool = True,
        clean_measure: bool = False,
        fail_closed: bool = False,
        expected: dict | None = None,
        notes: str = "",
    ) -> None:
        fixtures.append(
            {
                "file": name,
                "family": family,
                "pages": pages,
                "bytes": (out_dir / name).stat().st_size,
                "browserOcr": browser_ocr,
                "cleanMeasure": clean_measure,
                "failClosed": fail_closed,
                "expected": expected,
                "notes": notes,
            }
        )

    # 1. Clean digital text-layer PDF (1 page)
    f1 = "01_digital_clean_1p.pdf"
    doc = fitz.open()
    add_text_page(doc, invoice_lines("INV-STRESS-001", "$240.00", "PO-9101"))
    doc.save(out_dir / f1)
    doc.close()
    record(f1, "digital_clean_1p", 1, clean_measure=True, expected=expected_dict("INV-STRESS-001", 24000, "PO-9101"))

    # 2. Clean digital text-layer PDF (2 pages)
    f2 = "02_digital_clean_2p.pdf"
    doc = fitz.open()
    lines2 = invoice_lines("INV-STRESS-002", "$450.00", "PO-9102")
    add_text_page(doc, lines2[:7])
    add_text_page(doc, lines2[7:])
    doc.save(out_dir / f2)
    doc.close()
    record(f2, "digital_clean_2p", 2, clean_measure=True, expected=expected_dict("INV-STRESS-002", 45000, "PO-9102"))

    # 3. Clean scanned English PDF (1 page)
    f3 = "03_scanned_clean_1p.pdf"
    img3 = render_lines_image(invoice_lines("INV-STRESS-003", "$240.00", "PO-9101"))
    save_image_pdf([img3], out_dir / f3)
    record(f3, "scanned_clean_1p", 1, clean_measure=True, expected=expected_dict("INV-STRESS-003", 24000, "PO-9101"))

    # 4. Clean scanned English PDF (2 pages)
    f4 = "04_scanned_clean_2p.pdf"
    lines4 = invoice_lines("INV-STRESS-004", "$333.00", "PO-9106")
    save_image_pdf([render_lines_image(lines4[:7]), render_lines_image(lines4[7:])], out_dir / f4)
    record(f4, "scanned_clean_2p", 2, clean_measure=True, expected=expected_dict("INV-STRESS-004", 33300, "PO-9106"))

    # 5. Clean PNG scan
    f5 = "05_scan_clean.png"
    img5 = render_lines_image(invoice_lines("INV-STRESS-005", "$240.00", "PO-9101"))
    img5.save(out_dir / f5, format="PNG")
    record(f5, "scan_clean_png", 1, clean_measure=True, expected=expected_dict("INV-STRESS-005", 24000, "PO-9101"))

    # 6. Clean JPG scan
    f6 = "06_scan_clean.jpg"
    img6 = render_lines_image(invoice_lines("INV-STRESS-006", "$240.00", "PO-9101"))
    img6.save(out_dir / f6, format="JPEG", quality=92)
    record(f6, "scan_clean_jpg", 1, clean_measure=True, expected=expected_dict("INV-STRESS-006", 24000, "PO-9101"))

    # 7. Rotated 90 deg PNG
    f7 = "07_rotated_90.png"
    img5.rotate(90, expand=True).save(out_dir / f7, format="PNG")
    record(f7, "rotated_90", 1, notes="Degraded orientation; must not crash or auto-approve incorrectly")

    # 8. Rotated 180 deg PNG
    f8 = "08_rotated_180.png"
    img5.rotate(180, expand=True).save(out_dir / f8, format="PNG")
    record(f8, "rotated_180", 1, notes="Upside-down scan; must not crash")

    # 9. Low DPI blurry PNG (~420px wide upscaled back)
    f9 = "09_low_dpi.png"
    small = img5.resize((420, int(420 * img5.height / img5.width)), Image.Resampling.BILINEAR)
    blurry = small.resize((1200, int(1200 * small.height / small.width)), Image.Resampling.BILINEAR).filter(
        ImageFilter.GaussianBlur(radius=1.0)
    )
    blurry.save(out_dir / f9, format="PNG")
    record(f9, "low_dpi_blurry", 1, notes="Low-DPI blurry scan")

    # 10. Noisy speckled low-quality JPEG
    f10 = "10_noisy_speckled.jpg"
    noisy = img5.copy()
    pixels = noisy.load()
    w, h = noisy.size
    for _ in range(int(w * h * 0.04)):
        x = random.randrange(w)
        y = random.randrange(h)
        pixels[x, y] = (0, 0, 0) if random.random() < 0.5 else (255, 255, 255)
    noisy.save(out_dir / f10, format="JPEG", quality=25)
    record(f10, "noisy_low_quality_jpg", 1, notes="4% salt-and-pepper noise + JPEG quality 25")

    # 11. Dark low-contrast PNG (#444 bg, #777 text)
    f11 = "11_dark_low_contrast.png"
    dark = render_lines_image(
        invoice_lines("INV-STRESS-011", "$240.00", "PO-9101"),
        bg=(0x44, 0x44, 0x44),
        fg=(0x77, 0x77, 0x77),
    )
    dark.save(out_dir / f11, format="PNG")
    record(f11, "dark_low_contrast", 1, notes="#444 bg / #777 text")

    # 12. Cropped missing fields PNG (only header + Vendor + Invoice Number)
    f12 = "12_cropped_missing_fields.png"
    img5.crop((0, 0, img5.width, 360)).save(out_dir / f12, format="PNG")
    record(f12, "cropped_missing_fields", 1, fail_closed=True, notes="Missing amount/PO/bank; must route to needs_review")

    # 13. Mixed text + scanned PDF (2 pages)
    f13 = "13_mixed_text_and_scan.pdf"
    lines13 = invoice_lines("INV-STRESS-013", "$240.00", "PO-9101")
    doc = fitz.open()
    add_text_page(doc, lines13[:7])
    tmp13 = out_dir / "13.tmp.png"
    render_lines_image(lines13[7:]).save(tmp13, format="PNG")
    p2 = doc.new_page(width=595, height=842)
    p2.insert_image(fitz.Rect(0, 0, 595, 842), filename=str(tmp13))
    tmp13.unlink()
    doc.save(out_dir / f13)
    doc.close()
    record(f13, "mixed_text_and_scan", 2, clean_measure=True, expected=expected_dict("INV-STRESS-013", 24000, "PO-9101"))

    # 14. Blank PNG
    f14 = "14_blank.png"
    Image.new("RGB", (800, 1000), (255, 255, 255)).save(out_dir / f14, format="PNG")
    record(f14, "blank_png", 1, fail_closed=True, notes="Pure white image; must fail closed")

    # 15. Blank PDF
    f15 = "15_blank.pdf"
    doc = fitz.open()
    doc.new_page(width=595, height=842)
    doc.save(out_dir / f15)
    doc.close()
    record(f15, "blank_pdf", 1, fail_closed=True, notes="Empty PDF page; must fail closed")

    # 16. Encrypted PDF (AES-256)
    f16 = "16_encrypted.pdf"
    doc = fitz.open()
    add_text_page(doc, invoice_lines("INV-STRESS-016", "$240.00", "PO-9101"))
    doc.save(
        out_dir / f16,
        encryption=fitz.PDF_ENCRYPT_AES_256,
        user_pw="secret123",
        owner_pw="owner123",
    )
    doc.close()
    record(f16, "encrypted_pdf", 1, fail_closed=True, notes="Password-protected PDF; must fail closed / reject")

    # 17. Corrupt PDF
    f17 = "17_corrupt.pdf"
    (out_dir / f17).write_bytes(b"%PDF-1.7\n" + bytes(random.getrandbits(8) for _ in range(1024)))
    record(f17, "corrupt_pdf", 1, fail_closed=True, notes="Truncated garbage after PDF header")

    # 18. Corrupt PNG
    f18 = "18_corrupt.png"
    (out_dir / f18).write_bytes(b"\x89PNG\r\n\x1a\n" + bytes(random.getrandbits(8) for _ in range(512)))
    record(f18, "corrupt_png", 1, fail_closed=True, notes="Truncated garbage after PNG signature")

    # 19. Multi-page 5p PDF (2 digital + 3 scanned)
    f19 = "19_multipage_5p.pdf"
    doc = fitz.open()
    add_text_page(doc, ["INVOICE", "Vendor: Meridian Components", "Invoice Number: INV-STRESS-019", "Currency: USD"])
    add_text_page(doc, ["Invoice Date: 2026-12-22", "PO Number: PO-9101", "Amount: $240.00"])
    for idx, extra in enumerate(
        [
            ["Bank Name: First National Bank", "Bank Account: 1234567890"],
            ["Line Item: Widget A | Qty: 1 | Unit Price: $240.00 | Total: $240.00"],
            ["Remittance Notice: Reference INV-STRESS-019 on payment advice."],
        ]
    ):
        tmp = out_dir / f"19.tmp_{idx}.png"
        render_lines_image(extra).save(tmp, format="PNG")
        pg = doc.new_page(width=595, height=842)
        pg.insert_image(fitz.Rect(0, 0, 595, 842), filename=str(tmp))
        tmp.unlink()
    doc.save(out_dir / f19)
    doc.close()
    record(f19, "multipage_5p", 5, notes="2 digital + 3 scanned pages; latency & worker reuse stress")

    # 20. Oversized 3600x2800 PDF
    f20 = "20_oversized_3600px.pdf"
    img20 = render_lines_image(
        invoice_lines("INV-STRESS-020", "$240.00", "PO-9101"),
        width=3600,
        height=2800,
        font_size=56,
        line_step=120,
        margin_x=180,
        margin_y=200,
    )
    save_image_pdf([img20], out_dir / f20, page_size=(3600, 2800))
    record(f20, "oversized_3600px", 1, notes="Verifies _maxPdfRenderDimension=2400 downscaling without OOM/crash")

    # 21. Near-512 KiB extracted text PDF (~440 KiB)
    f21 = "21_near_512k_text.pdf"
    doc = fitz.open()
    base_lines = invoice_lines("INV-STRESS-021", "$240.00", "PO-9101")
    filler_line = "Notes: " + ("Deterministic local verification payload line. " * 2)  # ~100 chars
    target_chars = 440 * 1024
    per_page_lines = 45
    page_idx = 0
    written = 0
    while written < target_chars:
        chunk = base_lines if page_idx == 0 else []
        remaining = per_page_lines - len(chunk)
        for _ in range(remaining):
            if written >= target_chars:
                break
            chunk.append(filler_line)
            written += len(filler_line) + 1
        add_text_page(doc, chunk, font_size=9)
        page_idx += 1
    doc.save(out_dir / f21)
    doc.close()
    record(f21, "near_512k_text_pdf", page_idx, notes=f"~440 KiB extracted text across {page_idx} pages")

    # 22. Over-512 KiB plain text invoice (~560 KiB) - tested on server maxRequestSize, skipped by browser OCR
    f22 = "22_over_512k_invoice.txt"
    header = "\n".join(invoice_lines("INV-STRESS-022", "$240.00", "PO-9101")) + "\n"
    pad_chunk = "Notes: Oversized request boundary verification padding.\n"
    repeats = (560 * 1024 - len(header)) // len(pad_chunk) + 1
    (out_dir / f22).write_text(header + pad_chunk * repeats, encoding="utf-8")
    record(f22, "over_512k_txt", 1, browser_ocr=False, notes="Server maxRequestSize=524288 boundary check")

    # 23. Non-invoice retail receipt PNG
    f23 = "23_non_invoice_receipt.png"
    receipt = render_lines_image(
        [
            "BLUE BOTTLE COFFEE",
            "Receipt #4412",
            "Date: 2026-12-22 08:42",
            "1x Oat Latte        $6.50",
            "Subtotal            $6.50",
            "Tax                 $0.55",
            "Total               $7.05",
            "Paid Visa **** 4242",
            "Thank you for visiting!",
        ],
        width=1200,
        height=1400,
        font_size=38,
        line_step=76,
    )
    receipt.save(out_dir / f23, format="PNG")
    record(f23, "non_invoice_receipt", 1, fail_closed=True, notes="Retail receipt; must not auto-approve")

    # 24. Non-English invoice PNG (German)
    f24 = "24_non_english.png"
    de = render_lines_image(
        [
            "RECHNUNG",
            "Rechnung Nr: RE-8812",
            "Lieferant: Muster GmbH",
            "Datum: 22.12.2026",
            "Gesamtbetrag: EUR 1.250,00",
            "Steuer: EUR 199,58",
            "Bestellnummer: BE-4410",
            "Bankverbindung: Deutsche Musterbank",
            "IBAN: DE89370400440532013000",
        ],
        width=1654,
        height=1400,
        font_size=36,
        line_step=76,
    )
    de.save(out_dir / f24, format="PNG")
    record(f24, "non_english", 1, fail_closed=True, notes="German invoice; English-only OCR must fail closed")

    manifest = {
        "seed": 42,
        "generatedFixtures": len(fixtures),
        "fixtures": fixtures,
        "syntheticScenarios": [
            {
                "file": "25_missing_assets_offline",
                "family": "missing_assets_offline",
                "pages": 1,
                "browserOcr": True,
                "cleanMeasure": False,
                "failClosed": True,
                "notes": "All /assets/assets/ocr/* requests aborted/404'd; must reject cleanly without hang or uncaught pageerror",
            }
        ],
    }
    (out_dir / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"Generated {len(fixtures)} fixtures + manifest.json in {out_dir}")


if __name__ == "__main__":
    main()
