import 'engine_types.dart';

/// Deterministic parser for JSON fixture documents and structured plain text.
/// Scanned/image-only or unsupported inputs fail closed (no external call).
class InvoiceParser {
  static ParsedInvoice parse(EngineInput input) {
    final ext = input.fileName.toLowerCase();
    final imageExt = RegExp(r'\.(png|jpe?g|gif|webp|bmp|tiff?|heic|heif)$');
    final raw = input.rawText ?? '';
    final s = input.structured;

    if (s != null) {
      final docType = (s['document_type'] ?? s['documentType'] ?? 'invoice')
          .toString()
          .toLowerCase();
      final sourceFormat =
          (s['source_format'] ?? s['sourceFormat'] ?? '').toString().toLowerCase();
      final scannedFlag = s['scanned'] == true ||
          s['image_only'] == true ||
          sourceFormat == 'scanned' ||
          sourceFormat == 'scanned_image' ||
          docType == 'scanned_image' ||
          docType == 'scanned' ||
          imageExt.hasMatch(ext);

      if (docType == 'non_invoice' || docType == 'not_invoice') {
        return ParsedInvoice(
          documentType: 'non_invoice',
          rawText: raw,
          extractionReasoning:
              'Deterministic classifier: document_type=non_invoice',
        );
      }
      if (scannedFlag) {
        return ParsedInvoice(
          documentType: 'scanned_image',
          scannedOrUnsupported: true,
          unsupportedReason:
              'Image-only/scanned document requires a local visual engine; '
              'deterministic-rules-v1 cannot extract it and will not call an external AI service.',
          rawText: raw,
        );
      }

      final items = _parseItems(s['line_items'] ?? s['lineItems']);
      return ParsedInvoice(
        documentType: 'invoice',
        invoiceNumber: _str(s['invoice_number'] ?? s['invoiceNumber']),
        vendorName: _str(s['vendor_name'] ?? s['vendorName']),
        vendorEmail: _str(s['vendor_email'] ?? s['vendorEmail']),
        amountCents: _amount(s),
        currency: ((s['currency'] ?? 'USD').toString()).toUpperCase(),
        taxAmountCents: _tax(s),
        invoiceDate: _date(s['invoice_date'] ?? s['invoiceDate']),
        dueDate: _date(s['due_date'] ?? s['dueDate']),
        poNumber: _str(s['po_number'] ?? s['poNumber']),
        bankName: _str(s['bank_name'] ?? s['bankName']),
        bankAccount: _str(s['bank_account'] ?? s['bankAccount']),
        lineItems: items,
        rawText: raw.isNotEmpty
            ? raw
            : (s['raw_text'] ?? s['rawText'] ?? '').toString(),
        extractionReasoning:
            'Deterministic JSON parser extracted structured invoice fields.',
      );
    }

    if (raw.trim().isEmpty) {
      return ParsedInvoice(
        documentType: 'invoice',
        scannedOrUnsupported: true,
        unsupportedReason:
            'No extractable text available in deterministic mode; fail closed.',
        rawText: '',
      );
    }

    final fields = <String, String>{};
    final items = <LineItem>[];
    for (final line in raw.split(RegExp(r'\r?\n'))) {
      final t = line.trim();
      if (t.isEmpty) continue;
      final li = _parseTextLineItem(t);
      if (li != null) {
        items.add(li);
        continue;
      }
      final kv = RegExp(r'^([A-Za-z][A-Za-z #./_-]*?)\s*[:=]\s*(.+)$')
          .firstMatch(t);
      if (kv != null) {
        final k = kv
            .group(1)!
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
            .trim();
        fields[k] = kv.group(2)!.trim();
      }
    }

    String? get(List<String> keys) {
      for (final k in keys) {
        if (fields.containsKey(k) && fields[k]!.isNotEmpty) return fields[k];
      }
      return null;
    }

    final docTypeRaw = (get(['document type', 'document_type', 'type']) ?? 'invoice')
        .toLowerCase();
    if (docTypeRaw.contains('non') || docTypeRaw.contains('not an invoice')) {
      return ParsedInvoice(
        documentType: 'non_invoice',
        rawText: raw,
        extractionReasoning: 'Deterministic text classifier: $docTypeRaw',
      );
    }
    if (docTypeRaw.contains('scanned') || imageExt.hasMatch(ext)) {
      return ParsedInvoice(
        documentType: 'scanned_image',
        scannedOrUnsupported: true,
        unsupportedReason:
            'Scanned/image-only document requires a local visual engine; deterministic-rules-v1 fails closed.',
        rawText: raw,
      );
    }

    final amount = parseMoneyToCents(get(['amount', 'total', 'amount due', 'invoice total']));
    return ParsedInvoice(
      documentType: 'invoice',
      invoiceNumber: get(['invoice number', 'invoice #', 'invoice no', 'invoice']),
      vendorName: get(['vendor name', 'vendor', 'supplier']),
      vendorEmail: get(['vendor email', 'email']),
      amountCents: amount ?? 0,
      currency: (get(['currency']) ?? 'USD').toUpperCase(),
      taxAmountCents: parseMoneyToCents(get(['tax amount', 'tax', 'gst', 'vat'])),
      invoiceDate: _date(get(['invoice date', 'date'])),
      dueDate: _date(get(['due date'])),
      poNumber: get(['po number', 'po #', 'po', 'purchase order']),
      bankName: get(['bank name', 'bank']),
      bankAccount: get(['bank account', 'account number', 'account']),
      lineItems: items,
      rawText: raw,
      extractionReasoning: 'Deterministic key-value text parser extracted ${fields.length} fields.',
    );
  }

  /// Parses a deterministic text/PDF line item in the documented form:
  /// `Line Item: Widget A | Qty: 1 | Unit Price: $420.00 | Total: $420.00`
  static LineItem? _parseTextLineItem(String line) {
    final m = RegExp(r'^(?:line\s*item|item)\s*[:=]\s*(.+)$',
            caseSensitive: false)
        .firstMatch(line);
    if (m == null) return null;
    final body = m.group(1)!.trim();
    if (body.isEmpty) return null;
    String? find(String pattern) =>
        RegExp(pattern, caseSensitive: false).firstMatch(body)?.group(1);
    final qtyStr = find(r'(?:qty|quantity)\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)');
    final unitStr = find(r'(?:unit\s*price|unit)\s*[:=]?\s*\$?([0-9,]+(?:\.[0-9]+)?)');
    final totalStr = find(r'(?:total|amount)\s*[:=]?\s*\$?([0-9,]+(?:\.[0-9]+)?)');
    if (qtyStr == null && unitStr == null && totalStr == null) return null;
    var desc = body;
    final sep = body.indexOf(RegExp(r'\||;'));
    if (sep >= 0) desc = body.substring(0, sep);
    desc = desc.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (desc.isEmpty) desc = 'Item';
    final qty = double.tryParse(qtyStr ?? '1') ?? 1.0;
    final unit = parseMoneyToCents(unitStr) ?? 0;
    final total = parseMoneyToCents(totalStr) ?? (qty * unit).round();
    return LineItem(
      description: desc,
      quantity: qty,
      unitPriceCents: unit,
      totalCents: total,
    );
  }

  static String? _str(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  static int _amount(Map<String, dynamic> s) {
    if (s.containsKey('amount_cents')) {
      return parseCents(s['amount_cents']) ?? 0;
    }
    return parseMoneyToCents(s['amount'] ?? s['total']) ?? 0;
  }

  static int? _tax(Map<String, dynamic> s) {
    if (s.containsKey('tax_amount_cents')) {
      return parseCents(s['tax_amount_cents']);
    }
    return parseMoneyToCents(s['tax_amount'] ?? s['taxAmount']);
  }

  static DateTime? _date(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  static List<LineItem> _parseItems(dynamic raw) {
    final out = <LineItem>[];
    if (raw is! List) return out;
    for (final it in raw) {
      if (it is! Map) continue;
      // Fixtures may provide line_items as {description, quantity, unit_price, total}.
      final desc = (it['description'] ?? it['desc'] ?? '').toString();
      final qty = it['quantity'] is num
          ? (it['quantity'] as num).toDouble()
          : double.tryParse(it['quantity']?.toString() ?? '') ?? 0.0;
      final unit = it.containsKey('unit_price_cents')
          ? (parseCents(it['unit_price_cents']) ?? 0)
          : (parseMoneyToCents(it['unit_price'] ?? it['unitPrice']) ?? 0);
      final total = it.containsKey('total_cents')
          ? (parseCents(it['total_cents']) ?? 0)
          : (parseMoneyToCents(it['total']) ?? 0);
      out.add(LineItem(
        description: desc,
        quantity: qty,
        unitPriceCents: unit,
        totalCents: total,
      ));
    }
    return out;
  }
}
