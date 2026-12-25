import 'engine_types.dart';
import 'iban_utils.dart';
import 'spatial_layout.dart';

/// Deterministic parser for JSON fixture documents, structured plain text, and
/// multi-layout PDF/OCR invoice text (optionally guided by 2D [LayoutDocument]
/// word coordinates when present).
/// Scanned/image-only or unsupported inputs fail closed (no external call).
class InvoiceParser {
  static final _imageExt = RegExp(
    r'\.(png|jpe?g|gif|webp|bmp|tiff?|heic|heif)$',
  );
  static final _colSplit = RegExp(r'\t|\s{3,}');
  static final _kvRegex = RegExp(r'^([A-Za-z][A-Za-z #./_-]*?)\s*[:=]\s*(.+)$');
  static final _stopWordIds = {
    'DATE',
    'TOTAL',
    'AMOUNT',
    'PAGE',
    'DUE',
    'SUBTOTAL',
    'BALANCE',
    'TAX',
    'VAT',
    'GST',
    'USD',
    'EUR',
    'GBP',
    'INR',
    'ZAR',
    'NAD',
    'ZMW',
    'CAD',
    'AUD',
    'NUMBER',
    'INVOICE',
    'REFERENCE',
    'DESCRIPTION',
  };
  static final _buyerHeading = RegExp(
    r'^(?:bill[\s_-]*to|billed[\s_-]*to|ship[\s_-]*to|send[\s_-]*to|sold[\s_-]*to|customer|buyer|client|deliver[\s_-]*to|invoice[\s_-]*to)\b',
    caseSensitive: false,
  );
  static final _docTitleOnly = RegExp(
    r'^(?:commercial\s+invoice|sales\s+invoice|vat\s+invoice|gst\s+invoice|tax\s+invoice|simplified\s+tax\s+invoice|proforma\s+invoice|invoice|receipt|statement|credit\s+note|purchase\s+order|remittance\s+advice|bill|quotation|estimate|order\s+confirmation)$',
    caseSensitive: false,
  );
  static final _ibanRegex = RegExp(
    r'\b([A-Z]{2}\d{2}(?:[ ]?[A-Z0-9]){11,28})\b',
  );
  static final _labeledIbanRegex = RegExp(
    r'\bIBAN\s*[:#=-]?\s*([A-Z]{2}[0-9OILSBZ]{2}(?:[ ]?[A-Z0-9]){11,28})\b',
    caseSensitive: false,
  );
  static final _sellerLabelOnly = RegExp(
    r'^(?:seller|vendor|supplier|from|billed\s+by)\s*:?$',
    caseSensitive: false,
  );
  static final _creditNoteHeader = RegExp(
    r'^(?:tax\s+)?credit\s+(?:note|memo)\b',
    caseSensitive: false,
  );
  static final _statementHeader = RegExp(
    r'^(?:(?:account|bank|monthly|billing|customer)\s+statement|statement\s+of\s+account)\b',
    caseSensitive: false,
  );
  static final _moneyTokenRegex = RegExp(
    r'(?:US\$|N\$|USD|EUR|GBP|CAD|AUD|INR|ZAR|NAD|ZMW|CHF|NZD|SGD|MYR|RM|R(?=[\s\u00A0]*\d)|\$|€|£|₹|§)?[\s\u00A0]*-?(?:\d{1,3}(?:[\s\u00A0.,]\d{3})+[.,]\d{2}|\d+[.,]\d{2})(?:[\s\u00A0]*(?:USD|EUR|GBP|CAD|AUD|INR|ZAR|NAD|ZMW|CHF|NZD|SGD|MYR|RM|\$|€|£|₹|§))?',
    caseSensitive: false,
  );
  static final _businessMarker = RegExp(
    r'\b(?:LLC|Ltd|Limited|Inc|Corp|Corporation|Co|Company|Pty|CC|PLC|GmbH|Group|Sons|Partners|Holdings|Supply|Supplies|Services|Logistics|Hardware|Transport|Clearing|Engineering|Solutions|Industries|Systems|Technologies)\b|,\s+.+\band\b',
    caseSensitive: false,
  );
  static final _hyphenatedFirm = RegExp(r'^[A-Z][a-z]+-[A-Z][a-z]+$');
  static final _contactAnchor = RegExp(
    r'^(?:address\s*:|email\s*:|site\s*:|www\.|https?://|gstin\b|vat\b|tax\s+id\b|\d{2,5}\s+[A-Z])',
    caseSensitive: false,
  );
  static final _paymentSectionStart = RegExp(
    r'\b(?:remit[\s_-]*to|payment[\s_-]*details|wire[\s_-]*transfer|bank[\s_-]*details|bank[\s_-]*transfer|banking[\s_-]*details)\b',
    caseSensitive: false,
  );
  static final _dueLabelRe = RegExp(
    r'\b(?:due[\s_-]+date|date[\s_-]+due|payment[\s_-]+due)\b',
    caseSensitive: false,
  );
  static final _explicitInvDateLabelRe = RegExp(
    r'\b(?:invoice[\s_-]+date|date[\s_-]+of[\s_-]+issue|issue[\s_-]+date)\b',
    caseSensitive: false,
  );
  static final _bareInvDateLabelRe = RegExp(
    r'(?<!due[\s_-])(?<!payment[\s_-])\b(?:invoice[\s_-]+date|date[\s_-]+of[\s_-]+issue|issue[\s_-]+date|date)\b',
    caseSensitive: false,
  );

  static const _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  static ParsedInvoice parse(EngineInput input) {
    final ext = input.fileName.toLowerCase();
    final raw = input.rawText ?? '';
    final s = input.structured;

    if (s != null) {
      final docType = (s['document_type'] ?? s['documentType'] ?? 'invoice')
          .toString()
          .toLowerCase();
      final sourceFormat = (s['source_format'] ?? s['sourceFormat'] ?? '')
          .toString()
          .toLowerCase();
      final scannedFlag =
          s['scanned'] == true ||
          s['image_only'] == true ||
          sourceFormat == 'scanned' ||
          sourceFormat == 'scanned_image' ||
          docType == 'scanned_image' ||
          docType == 'scanned' ||
          _imageExt.hasMatch(ext);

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
        invoiceDate: _parseFlexibleDate(s['invoice_date'] ?? s['invoiceDate']),
        dueDate: _parseFlexibleDate(s['due_date'] ?? s['dueDate']),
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

    final spatial = input.layout != null && input.layout!.pages.isNotEmpty
        ? SpatialLayout.fromDocument(input.layout!)
        : null;
    final lines =
        (spatial != null && spatial.reconstructedLines.isNotEmpty)
        ? spatial.reconstructedLines
        : raw.split(RegExp(r'\r?\n'));
    final fullText = lines.join('\n');
    final fields = <String, String>{};
    final items = <LineItem>[];
    var inBuyerBlock = false;
    var kvCount = 0;

    for (final line in lines) {
      final t = line.trim();
      if (t.isEmpty) continue;
      final li = _parseTextLineItem(t);
      if (li != null) {
        items.add(li);
        continue;
      }

      // Split side-by-side multi-column cells (3+ spaces or tab).
      final cells = t
          .split(_colSplit)
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList();
      var cellMatchedKv = false;
      if (cells.length > 1) {
        for (final cell in cells) {
          final kv = _kvRegex.firstMatch(cell);
          if (kv != null) {
            final k = _normKey(kv.group(1)!);
            final v = kv.group(2)!.trim();
            if (k.isNotEmpty && v.isNotEmpty && !_isHeaderLabelValue(v)) {
              if (!_isBuyerScopedOverride(k, inBuyerBlock, fields)) {
                fields.putIfAbsent(k, () => v);
                kvCount++;
              }
              cellMatchedKv = true;
            }
          }
        }
      }
      if (!cellMatchedKv) {
        final kv = _kvRegex.firstMatch(t);
        if (kv != null) {
          final k = _normKey(kv.group(1)!);
          final v = kv.group(2)!.trim();
          if (k.isNotEmpty && v.isNotEmpty && !_isHeaderLabelValue(v)) {
            if (!_isBuyerScopedOverride(k, inBuyerBlock, fields)) {
              fields.putIfAbsent(k, () => v);
              kvCount++;
            }
          }
        }
      }

      if (_buyerHeading.hasMatch(t)) {
        inBuyerBlock = true;
      } else if (RegExp(
        r'^(?:remit\s*to|payment\s*details|bank\s*details|description\b|item\b|qty\b)',
        caseSensitive: false,
      ).hasMatch(t)) {
        inBuyerBlock = false;
      }
    }

    String? get(List<String> keys) {
      for (final k in keys) {
        final val = fields[k];
        if (val != null && val.trim().isNotEmpty) return val.trim();
      }
      return null;
    }

    final docTypeRaw =
        (get(['document type', 'document_type', 'type']) ?? 'invoice')
            .toLowerCase();
    if (docTypeRaw.contains('non') || docTypeRaw.contains('not an invoice')) {
      return ParsedInvoice(
        documentType: 'non_invoice',
        rawText: raw,
        extractionReasoning: 'Deterministic text classifier: $docTypeRaw',
      );
    }
    if (docTypeRaw.contains('scanned')) {
      return ParsedInvoice(
        documentType: 'scanned_image',
        scannedOrUnsupported: true,
        unsupportedReason:
            'Document declares itself scanned/image-only; deterministic-rules-v1 fails closed.',
        rawText: raw,
      );
    }

    // Non-payable document heading guards (credit notes & statements).
    final topNonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(12)
        .toList();
    final headerCells = <String>[
      for (final ln in topNonEmpty)
        ...ln.split(_colSplit).map((c) => c.trim()).where((c) => c.isNotEmpty),
    ];
    final isCreditNote =
        headerCells.any(_creditNoteHeader.hasMatch) ||
        RegExp(
          r'\b(?:credit\s+note\s+(?:no\.?|number|#)|total\s+credit)\b',
          caseSensitive: false,
        ).hasMatch(fullText);
    if (isCreditNote) {
      return ParsedInvoice(
        documentType: 'credit_note',
        rawText: raw,
        extractionReasoning:
            'Deterministic classifier: credit note header detected (non-payable).',
      );
    }
    final isStatement =
        headerCells.any(_statementHeader.hasMatch) &&
        !RegExp(
          r'\b(?:tax\s+invoice|invoice\s+(?:no\.?|number|#|id))\b',
          caseSensitive: false,
        ).hasMatch(fullText);
    if (isStatement) {
      return ParsedInvoice(
        documentType: 'statement',
        rawText: raw,
        extractionReasoning:
            'Deterministic classifier: account/bank statement header detected (non-payable).',
      );
    }

    // Track whether heuristic fallbacks filled any missing field.
    final heuristicFields = <String>[];

    // Strict Key: Value lookups first.
    var invoiceNumber = get([
      'invoice number',
      'invoice no',
      'invoice #',
      'invoice id',
      'inv #',
      'inv no',
      'inv',
      'bill no',
      'tax invoice #',
      'tax invoice no',
      'document no',
      'number',
      'invoice',
    ]);
    // Strip trailing annotations like "INV-100 Date: 2026-12-22" if glued.
    if (invoiceNumber != null) {
      invoiceNumber = _cleanIdToken(invoiceNumber);
    }

    var vendorName = get([
      'vendor name',
      'vendor',
      'supplier',
      'from',
      'seller',
      'billed by',
      'company',
      'merchant',
    ]);
    final vendorEmail = get(['vendor email', 'email']);

    var poNumber = get([
      'po number',
      'po #',
      'po no',
      'p o',
      'p o number',
      'p o no',
      'purchase order',
      'purchase order #',
      'purchase order no',
      'order number',
      'order no',
      'buyer ref',
    ]);
    if (poNumber != null) {
      poNumber = _cleanIdToken(poNumber);
    }

    var rawAmount = get([
      'total invoice amount payable',
      'total amount payable',
      'amount payable',
      'net payable',
      'total payable',
      'total due',
      'amount due',
      'due amount',
      'balance due',
      'grand total',
      'invoice total',
      'total amount due',
      'total amount',
      'total',
      'amount',
    ]);
    var amountCents = _parseFlexibleMoneyToCents(rawAmount);

    var rawTax = get([
      'sales tax',
      'tax amount',
      'vat',
      'gst',
      'hst',
      'tax',
      'total vat',
    ]);
    var taxCents = _parseTaxCents(rawTax);

    final rawInvoiceDate = get([
      'invoice date',
      'issue date',
      'date of issue',
      'date',
    ]);
    final rawDueDate = get(['due date', 'date due', 'payment due']);

    var explicitCurrency = get(['currency']);
    final preferDmy = _inferPreferDmy(
      fullText,
      explicitCurrency ?? _detectCurrency(rawAmount ?? fullText),
      rawInvoiceDate: rawInvoiceDate,
      rawDueDate: rawDueDate,
    );

    var invoiceDate = _parseFlexibleDate(rawInvoiceDate, preferDmy: preferDmy);
    var dueDate = _parseFlexibleDate(rawDueDate, preferDmy: preferDmy);

    var bankName = get([
      'bank name',
      'bank',
      'beneficiary bank',
      'remit to bank',
      'financial institution',
    ]);
    var bankAccount = get([
      'bank account',
      'bank account number',
      'account number',
      'account no',
      'account #',
      'acct',
      'acct #',
      'acct no',
      'a c',
      'iban',
    ]);
    if (bankAccount != null &&
        (_ibanRegex.hasMatch(bankAccount.toUpperCase()) ||
            RegExp(
              r'^[A-Z]{2}[0-9OILSBZ]{2}[A-Z0-9 ]{11,28}$',
              caseSensitive: false,
            ).hasMatch(bankAccount.trim()))) {
      bankAccount = normalizeAndRepairIbanOcr(bankAccount);
    }

    // ---- Multi-layout heuristic fallbacks (when Key: Value missed fields) --
    final isRetailReceipt = _looksLikeRetailReceipt(lines);
    final provenance = <String, List<int>>{};

    if (invoiceNumber == null || invoiceNumber.isEmpty) {
      final h = _extractInvoiceNumberHeuristic(
        lines,
        allowGenericNo: !isRetailReceipt,
      );
      if (h != null) {
        invoiceNumber = h;
        heuristicFields.add('invoiceNumber');
      }
    }

    if (poNumber == null || poNumber.isEmpty) {
      final h = _extractPoNumberHeuristic(lines);
      if (h != null) {
        poNumber = h;
        heuristicFields.add('poNumber');
      }
    }

    if (vendorName == null || vendorName.isEmpty) {
      if (spatial != null) {
        final vCell = _extractVendorSpatial(spatial);
        if (vCell != null) {
          vendorName = _stripTrailingDocTitle(vCell.text);
          provenance['vendorName'] = vCell.toProvenance();
          heuristicFields.add('vendorName(spatial)');
        }
      }
      if (vendorName == null || vendorName.isEmpty) {
        final h = _extractVendorLetterhead(lines);
        if (h != null) {
          vendorName = _stripTrailingDocTitle(h);
          heuristicFields.add('vendorName');
        }
      }
    }

    // Prefer high-priority bottom-up payable/total lines over ambiguous KV
    // (e.g., dual-currency "TOTAL USD" when "TOTAL INVOICE AMOUNT PAYABLE ZAR" follows).
    final payableOverride = _extractTotalAmountHeuristic(
      lines,
      tier1Only: amountCents != null && amountCents > 0,
    );
    if (payableOverride != null &&
        (amountCents == null ||
            amountCents <= 0 ||
            !fields.containsKey('total invoice amount payable') &&
                !fields.containsKey('total amount payable') &&
                !fields.containsKey('amount payable') &&
                !fields.containsKey('amount due') &&
                !fields.containsKey('due amount') &&
                !fields.containsKey('balance due') &&
                !fields.containsKey('total due'))) {
      amountCents = payableOverride.$1;
      explicitCurrency = payableOverride.$2 ?? explicitCurrency;
      heuristicFields.add('amountCents');
    }

    if (taxCents == null) {
      final h = _extractTaxHeuristic(lines);
      if (h != null) {
        taxCents = h;
        heuristicFields.add('taxAmountCents');
      }
    }

    if (invoiceDate == null) {
      final h =
          _extractDateHeuristic(
            lines,
            _explicitInvDateLabelRe,
            preferDmy: preferDmy,
            excludeDueLabels: true,
          ) ??
          _extractDateHeuristic(
            lines,
            _bareInvDateLabelRe,
            preferDmy: preferDmy,
            excludeDueLabels: true,
          );
      if (h != null) {
        invoiceDate = h;
        heuristicFields.add('invoiceDate');
      }
    }

    if (dueDate == null) {
      final h = _extractDateHeuristic(
        lines,
        _dueLabelRe,
        preferDmy: preferDmy,
      );
      if (h != null) {
        dueDate = h;
        heuristicFields.add('dueDate');
      }
    }

    if (bankAccount == null || bankAccount.isEmpty) {
      final h = _extractBankAccountHeuristic(lines);
      if (h != null) {
        bankAccount = h;
        heuristicFields.add('bankAccount');
      }
    }

    if (bankName == null || bankName.isEmpty) {
      final h = _extractBankNameHeuristic(lines);
      if (h != null) {
        bankName = h;
        heuristicFields.add('bankName');
      }
    }

    if (items.isEmpty) {
      final tableItems = _extractTabularLineItems(lines);
      if (tableItems.isNotEmpty) {
        items.addAll(tableItems);
        heuristicFields.add('lineItems(${tableItems.length})');
      }
    }

    final detectedCurrency =
        explicitCurrency?.toUpperCase() ??
        _detectCurrency(rawAmount ?? fullText) ??
        'USD';

    if (spatial != null) {
      void attach(String key, String? val, {bool Function(SpatialCell)? prefer}) {
        if (provenance.containsKey(key) || val == null || val.trim().isEmpty) {
          return;
        }
        final cell = spatial.findProvenanceCell(val, prefer: prefer);
        if (cell != null) provenance[key] = cell.toProvenance();
      }

      attach('invoiceNumber', invoiceNumber);
      attach('vendorName', vendorName, prefer: (c) => !spatial.isInBuyerRegion(c));
      if (amountCents != null && amountCents > 0) {
        final dec = (amountCents / 100.0).toStringAsFixed(2);
        attach('amountCents', dec, prefer: (c) => c.y >= 400);
      }
      if (invoiceDate != null) {
        final yStr = invoiceDate.year.toString();
        attach('invoiceDate', yStr, prefer: (c) => !_dueLabelRe.hasMatch(c.text));
      }
      attach('poNumber', poNumber);
      attach('bankAccount', bankAccount);
    }

    final reasoning = heuristicFields.isEmpty
        ? 'Deterministic key-value text parser extracted $kvCount fields.'
        : 'Deterministic key-value parser extracted $kvCount fields; '
              'multi-layout heuristics filled ${heuristicFields.join(', ')}.';

    return ParsedInvoice(
      documentType: 'invoice',
      invoiceNumber: invoiceNumber,
      vendorName: vendorName,
      vendorEmail: vendorEmail,
      amountCents: amountCents ?? 0,
      currency: detectedCurrency,
      taxAmountCents: taxCents,
      invoiceDate: invoiceDate,
      dueDate: dueDate,
      poNumber: poNumber,
      bankName: bankName,
      bankAccount: bankAccount,
      lineItems: items,
      rawText: raw,
      extractionReasoning: reasoning,
      fieldProvenance: provenance,
    );
  }

  static bool _isBuyerScopedOverride(
    String key,
    bool inBuyerBlock,
    Map<String, String> fields,
  ) {
    if (!inBuyerBlock) return false;
    return key == 'name' || key == 'company' || key == 'vendor';
  }

  static String _normKey(String rawKey) => rawKey
      .toLowerCase()
      .replaceAll('_', ' ')
      .replaceAll(RegExp(r'[^a-z0-9#]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool _isHeaderLabelValue(String v) {
    final t = v.trim();
    if (t.isEmpty) return true;
    if (t.endsWith(':')) return true;
    if (_buyerHeading.hasMatch(t) ||
        _sellerLabelOnly.hasMatch(t) ||
        _isDocTitle(t)) {
      return true;
    }
    return false;
  }

  static bool _isDocTitle(String s) {
    final cleaned = s
        .replaceAll(RegExp(r'^[\s|©®™:•\-_=]+|[\s|©®™:•\-_=]+$'), '')
        .trim();
    return cleaned.isEmpty || _docTitleOnly.hasMatch(cleaned);
  }

  static String _stripTrailingDocTitle(String s) => s
      .replaceFirst(
        RegExp(
          r'\s+(?:commercial\s+invoice|sales\s+invoice|vat\s+invoice|gst\s+invoice|tax\s+invoice|simplified\s+tax\s+invoice|proforma\s+invoice|invoice)$',
          caseSensitive: false,
        ),
        '',
      )
      .trim();

  static bool _isCleanVendorCandidate(String raw) {
    final s = raw.trim();
    if (s.length < 3 || s.length > 80) return false;
    if (_isDocTitle(s) || _buyerHeading.hasMatch(s)) return false;
    if (RegExp(
      r'^(?:rechnung|facture|factura|thank\s+you|total\s+in\s+words|bank\s+name|swift|iban|account|branch\s+name|description|items|quantity|qty|unit\s+price|amount|sub[\s_-]*total|balance[\s_-]*due|total\b|tax\b|vat\b|gst\b|discount|note\b|terms\b|page\s+\d|exchange\s+rate|banking\s+details|due\s+on\s+receipt|net\s+\d+|payment\s+terms|cash\s+on\s+delivery|remit\s+to)',
      caseSensitive: false,
    ).hasMatch(s)) {
      return false;
    }
    if (RegExp(
      r'@|https?://|www\.|\b(?:tel|fax|phone|gst\s*id|gstin|vat\s*(?:id|no|reg)|tax\s*id|ein|co\.?\s*reg|address\s*:|site\s*:|email\s*:|date\s*:|due\s+date|page\s+\d)\b|\binvoice\s*(?:#|no\b|number\b|id\b)|\bpo\s*(?:#|no\b|number\b)',
      caseSensitive: false,
    ).hasMatch(s)) {
      return false;
    }
    if (RegExp(r'^[\d|—–\-_=*"“”()\[\]{}:;,./\\]').hasMatch(s)) return false;
    if (RegExp(r'[:=]').hasMatch(s)) return false;
    if (RegExp(r'[A-Za-z]').allMatches(s).length < 3) return false;
    // Reject short monogram logos (e.g. "VC", "KC", "HT", "NN").
    if (RegExp(r'^[A-Z]{2,3}$').hasMatch(s)) return false;
    // Reject footer/header prose notices ("Contact us for queries...", "This order is shipped through...").
    if (RegExp(
      r'\b(?:contact\s+us|queries|quotations?|shipped\s+through|courier|please\s+(?:pay|note|remit|contact)|terms\s+and\s+conditions|all\s+rights\s+reserved|generated\s+invoice|computer\s+generated)\b',
      caseSensitive: false,
    ).hasMatch(s)) {
      return false;
    }
    if (s.split(RegExp(r'\s+')).length >= 6 && s.endsWith('.')) {
      return false;
    }
    // Reject pure street-like address lines ("679 Hage Geingob Street" or "Cape Town, 8001").
    if (RegExp(r'\b(?:street|st\.?|road|rd\.?|avenue|ave\.?|parkway|suite|apt\.?|floor|meadow|mission|island|circles|forest|plains|haven|orchard|view|gardens|walk|box)\b', caseSensitive: false).hasMatch(s) &&
        RegExp(r'\d').hasMatch(s)) {
      return false;
    }
    if (RegExp(r',\s*[A-Z]{2}\s+\d{4,6}\b').hasMatch(s)) return false;
    if (_parseFlexibleDate(s) != null) return false;
    return true;
  }

  static SpatialCell? _extractVendorSpatial(SpatialLayout spatial) {
    final page1Cells = spatial.allCells.where((c) => c.page == 1).toList();
    if (page1Cells.isEmpty) return null;

    var tableStartY = 1000;
    var footerStartY = 1000;
    for (final row in spatial.pages[1] ?? const <SpatialRow>[]) {
      final jt = row.joinedText.toLowerCase();
      if (tableStartY == 1000 &&
          RegExp(r'\b(?:description|items)\b').hasMatch(jt) &&
          RegExp(r'\b(?:qty|quantity|price|rate|amount|total)\b').hasMatch(jt)) {
        tableStartY = row.y;
      }
      if (tableStartY < 1000 &&
          footerStartY == 1000 &&
          RegExp(r'\b(?:thank\s+you|total\s+in\s+words)\b').hasMatch(jt)) {
        footerStartY = row.y;
      }
    }

    var paymentStartY = 1000;
    var paymentEndY = 1000;
    for (final cell in page1Cells) {
      if (_paymentSectionStart.hasMatch(cell.text)) {
        paymentStartY = cell.y;
        paymentEndY = cell.y + 120;
        break;
      }
    }

    final heights = page1Cells.map((c) => c.h).toList()..sort();
    final medianH = heights[heights.length ~/ 2];
    final sellerLabels = page1Cells
        .where((c) => _sellerLabelOnly.hasMatch(c.text.trim()))
        .toList();

    SpatialCell? best;
    var bestScore = 0;

    for (final cell in page1Cells) {
      if (spatial.isInBuyerRegion(cell)) continue;
      if (_sellerLabelOnly.hasMatch(cell.text.trim())) continue;
      if (!_isCleanVendorCandidate(cell.text)) continue;

      final inTableOrTotals =
          cell.y >= tableStartY &&
          cell.y < footerStartY &&
          tableStartY < 1000;
      if (inTableOrTotals) continue;
      if (cell.y >= paymentStartY && cell.y <= paymentEndY) continue;

      var score = 0;
      if (cell.y < 320) score += 40;
      if (cell.y < 180) score += 10;
      if (cell.h >= medianH * 1.35 && cell.y < 320) score += 25;
      if (cell.conf >= 90) score += 10;
      if (cell.conf < 70) score -= 30;
      if (_businessMarker.hasMatch(cell.text) ||
          _hyphenatedFirm.hasMatch(cell.text)) {
        score += 20;
      }

      // Strong bonus when directly below a bare "Seller:"/"Vendor:"/"From:" label.
      final belowSellerLabel = sellerLabels.any((lbl) {
        final dx = (cell.x - lbl.x).abs();
        final dy = cell.y - lbl.bottom;
        return dx <= 60 && dy >= -2 && dy <= 35;
      });
      if (belowSellerLabel) score += 50;

      // Bonus if horizontally aligned/overlapping and directly adjacent
      // (above or below) to a non-buyer contact cell (left, centered, or right).
      final hasContactNeighbor = page1Cells.any((other) {
        if (identical(other, cell)) return false;
        if (spatial.isInBuyerRegion(other)) return false;
        if (!_contactAnchor.hasMatch(other.text)) return false;
        final horizOverlap =
            other.right >= cell.x - 20 && other.x <= cell.right + 20;
        final dyBelow = other.y - cell.bottom;
        final dyAbove = cell.y - other.bottom;
        final closeVert =
            (dyBelow >= -8 && dyBelow <= 75) || (dyAbove >= -8 && dyAbove <= 75);
        return horizOverlap && closeVert;
      });
      if (hasContactNeighbor) score += 45;

      // Penalize bare city/region lines (single word or "City, 8001") below a street address.
      final looksLikeCityLine =
          RegExp(r'^[A-Za-z][A-Za-z\s.-]+,\s*\d{4,6}$').hasMatch(cell.text) ||
          (cell.y > 55 &&
              !_businessMarker.hasMatch(cell.text) &&
              !cell.text.contains(' ') &&
              !_hyphenatedFirm.hasMatch(cell.text));
      if (looksLikeCityLine) score -= 25;

      // Penalize weird OCR noise glyphs inside candidate text.
      if (RegExp(r'[|\\~§^`]').hasMatch(cell.text)) score -= 30;

      if (score > bestScore) {
        bestScore = score;
        best = cell;
      }
    }

    return bestScore >= 30 ? best : null;
  }

  static bool _looksLikeRetailReceipt(List<String> lines) {
    final joined = lines.join('\n');
    return RegExp(
          r'\breceipt\s*#?\s*\d+',
          caseSensitive: false,
        ).hasMatch(joined) &&
        !RegExp(
          r'\b(?:tax\s+invoice|invoice\s+(?:no|number|#)|bill\s+to|purchase\s+order|po\s*(?:no|number|#))\b',
          caseSensitive: false,
        ).hasMatch(joined);
  }

  static String? _cleanIdToken(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    // Cut trailing inline field labels (e.g. "INV-100 Date 2026-12-22").
    final parts = trimmed.split(RegExp(r'\s{2,}|\t'));
    final candidate = parts.first.trim();
    final firstWord = candidate.split(RegExp(r'\s+')).first;
    if (candidate.contains(' ') &&
        RegExp(r'[A-Za-z0-9/_-]{3,}').hasMatch(firstWord)) {
      if (RegExp(r'\d').hasMatch(firstWord)) return firstWord;
    }
    return candidate.isEmpty ? null : candidate;
  }

  static bool _isValidIdToken(String candidate) {
    final t = candidate.trim().replaceAll(RegExp(r'^[:#\s]+|[,.;:]+$'), '');
    if (t.length < 2 || t.length > 32) return false;
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9/_-]*$').hasMatch(t)) return false;
    if (!RegExp(r'\d').hasMatch(t)) return false;
    if (_stopWordIds.contains(t.toUpperCase())) return false;
    // Reject bare dates (e.g. 2026-12-22 or 12/22/2026).
    if (RegExp(r'^\d{4}[-/]\d{2}[-/]\d{2}$').hasMatch(t)) return false;
    if (RegExp(r'^\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}$').hasMatch(t)) return false;
    return true;
  }

  static String? _extractInvoiceNumberHeuristic(
    List<String> lines, {
    required bool allowGenericNo,
  }) {
    final inlinePatterns = <RegExp>[
      RegExp(
        r'\b(?:tax\s+invoice|invoice|inv)\s*(?:number|no\.?|#|id)\s*[:#=-]?\s*([A-Za-z0-9][A-Za-z0-9/_-]{1,30})',
        caseSensitive: false,
      ),
      // Tolerates OCR border noise cutting into "I"/"IN" of boxed "INVOICE ID/NO/#" headers.
      RegExp(
        r"(?:[|\\\/'‘’]{1,4}|1)n?voice\s*(?:number|no\.?|#|id)\s*[:#=-]?\s*([A-Za-z0-9][A-Za-z0-9/_-]{1,30})",
        caseSensitive: false,
      ),
      if (allowGenericNo)
        RegExp(
          r'\b(?:bill|doc(?:ument)?)\s*(?:number|no\.?|#)\s*[:#=-]?\s*([A-Za-z0-9][A-Za-z0-9/_-]{1,30})',
          caseSensitive: false,
        ),
    ];
    for (final line in lines) {
      for (final re in inlinePatterns) {
        final m = re.firstMatch(line);
        if (m != null) {
          final tok = m.group(1)!.trim();
          if (_isValidIdToken(tok)) return tok;
        }
      }
    }
    // Next-line label-above-value pairing.
    final labelOnly = RegExp(
      r'^(?:tax\s+invoice|invoice|inv)\s*(?:number|no\.?|#|id)\s*[:#]?$',
      caseSensitive: false,
    );
    final nonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    for (var i = 0; i < nonEmpty.length; i++) {
      final cells = nonEmpty[i].split(_colSplit).map((c) => c.trim()).toList();
      for (var col = 0; col < cells.length; col++) {
        if (labelOnly.hasMatch(cells[col])) {
          if (i + 1 < nonEmpty.length) {
            final nextCells = nonEmpty[i + 1]
                .split(_colSplit)
                .map((c) => c.trim())
                .toList();
            final candidate = col < nextCells.length
                ? nextCells[col]
                : nextCells.first;
            final tok = candidate.split(RegExp(r'\s+')).first;
            if (_isValidIdToken(tok)) return tok;
          }
        }
      }
    }
    return null;
  }

  static String? _extractPoNumberHeuristic(List<String> lines) {
    final inline = RegExp(
      r'(?:\b(?:purchase\s+order|p\.?\s*o\.?|order\s+(?:number|no\.?|#)|buyer\s+ref(?:erence)?)\s*(?:number|no\.?|#)?\s*[:#=-]?\s*|(?:^|[\s|])[A-Z]p\.?\s*o\.?\s*(?:number|no\.?|#)\s*[:#=-]\s*)([A-Za-z0-9][A-Za-z0-9/_-]{1,30})',
      caseSensitive: false,
    );
    for (final line in lines) {
      final m = inline.firstMatch(line);
      if (m != null) {
        final tok = m.group(1)!.trim();
        if (_isValidIdToken(tok)) return tok;
      }
    }
    final labelOnly = RegExp(
      r'^(?:purchase\s+order|p\.?\s*o\.?|order\s+(?:number|no\.?|#)|buyer\s+ref(?:erence)?)\s*(?:number|no\.?|#)?\s*[:#]?$',
      caseSensitive: false,
    );
    final nonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    for (var i = 0; i + 1 < nonEmpty.length; i++) {
      final cells = nonEmpty[i].split(_colSplit).map((c) => c.trim()).toList();
      for (var col = 0; col < cells.length; col++) {
        if (labelOnly.hasMatch(cells[col])) {
          final nextCells = nonEmpty[i + 1]
              .split(_colSplit)
              .map((c) => c.trim())
              .toList();
          final candidate = col < nextCells.length
              ? nextCells[col]
              : nextCells.first;
          final tok = candidate.split(RegExp(r'\s+')).first;
          if (_isValidIdToken(tok)) return tok;
        }
      }
    }
    return null;
  }

  static String? _extractVendorLetterhead(List<String> lines) {
    final nonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    final limit = nonEmpty.length < 10 ? nonEmpty.length : 10;
    for (var i = 0; i < limit; i++) {
      final line = nonEmpty[i];
      if (_buyerHeading.hasMatch(line)) break;
      final cells = line
          .split(_colSplit)
          .map((c) => c.trim())
          .where((c) => c.isNotEmpty)
          .toList();
      for (final cell in cells) {
        if (_sellerLabelOnly.hasMatch(cell)) continue;
        if (_isCleanVendorCandidate(cell)) return cell;
      }
    }
    return null;
  }

  static (int, String?)? _extractTotalAmountHeuristic(
    List<String> lines, {
    bool tier1Only = false,
  }) {
    final tierPatterns = <RegExp>[
      RegExp(
        r'\b(?:total\s+invoice\s+amount\s+payable|total\s+amount\s+payable|amount\s+payable|net\s+payable|total\s+payable|total[\s_-]*due|amount[\s_-]*due|due[\s_-]*amount|balance[\s_-]*due|grand\s+total|invoice\s+total|total\s+amount\s+due|total\s+amount)\b',
        caseSensitive: false,
      ),
      if (!tier1Only)
        RegExp(
          r'\btotal\s+sales\b',
          caseSensitive: false,
        ),
      if (!tier1Only)
        RegExp(
          r'(?<!sub[\s_-])\btotal\b(?!\s+(?:qty|quantity|items|units|exclusive|vat|tax))',
          caseSensitive: false,
        ),
    ];

    final nonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    for (final labelRe in tierPatterns) {
      // Scan bottom-to-top so summary totals beat table headers.
      for (var i = nonEmpty.length - 1; i >= 0; i--) {
        final line = nonEmpty[i];
        final lower = line.toLowerCase();
        if (lower.contains('subtotal') ||
            lower.contains('sub-total') ||
            lower.contains('sub total') ||
            lower.contains('sub_total') ||
            lower.contains('line total') ||
            lower.contains('total exclusive') ||
            lower.contains('total vat') ||
            lower.contains('total tax') ||
            lower.contains('included in total') ||
            lower.contains('in words') ||
            lower.contains('description') && lower.contains('qty')) {
          continue;
        }
        if (!labelRe.hasMatch(line)) continue;
        // Take the rightmost monetary token on the line.
        final matches = _moneyTokenRegex.allMatches(line).toList();
        if (matches.isNotEmpty) {
          final tok = matches.last.group(0)!;
          final cents = _parseFlexibleMoneyToCents(tok);
          if (cents != null && cents > 0) {
            return (cents, _detectCurrency(line));
          }
        }
        // Fallback: next non-empty line if current line is label-only.
        if (i + 1 < nonEmpty.length && !RegExp(r'\d').hasMatch(line)) {
          final next = nonEmpty[i + 1];
          final nextMatches = _moneyTokenRegex.allMatches(next).toList();
          if (nextMatches.isNotEmpty) {
            final tok = nextMatches.last.group(0)!;
            final cents = _parseFlexibleMoneyToCents(tok);
            if (cents != null && cents > 0) {
              return (cents, _detectCurrency(line) ?? _detectCurrency(next));
            }
          }
        }
      }
    }
    return null;
  }

  static int? _extractTaxHeuristic(List<String> lines) {
    final re = RegExp(
      r'\b(?:sales\s+tax|tax\s+amount|total\s+vat|vat|gst|hst|tax)\b',
      caseSensitive: false,
    );
    for (var i = lines.length - 1; i >= 0; i--) {
      final line = lines[i].trim();
      final lower = line.toLowerCase();
      if (!re.hasMatch(line)) continue;
      if (lower.contains('tax invoice') ||
          lower.contains('tax id') ||
          lower.contains('gst id') ||
          lower.contains('vat id') ||
          lower.contains('exclusive') ||
          lower.contains('inclusive') ||
          lower.contains('summary')) {
        continue;
      }
      final cents = _parseTaxCents(line);
      if (cents != null) return cents;
    }
    return null;
  }

  static DateTime? _extractDateHeuristic(
    List<String> lines,
    RegExp labelRe, {
    bool preferDmy = false,
    bool excludeDueLabels = false,
  }) {
    final dateCandidates = <RegExp>[
      RegExp(r'\b(\d{4}[-/]\d{2}[-/]\d{2})\b'),
      RegExp(r'\b(\d{1,2}\s+[A-Za-z]{3,9},?\s+\d{4})\b'),
      RegExp(r'\b([A-Za-z]{3,9}\s+\d{1,2},?\s+\d{4})\b'),
      RegExp(r'\b(\d{1,2}-[A-Za-z]{3,9}-\d{4})\b'),
      RegExp(r'\b(\d{1,2}[./-]\d{1,2}[./-]\d{2,4})\b'),
    ];
    final nonEmpty = lines
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    for (var i = 0; i < nonEmpty.length; i++) {
      final line = nonEmpty[i];
      final cells = line.split(_colSplit).map((c) => c.trim()).toList();
      for (var col = 0; col < cells.length; col++) {
        final cell = cells[col];
        if (excludeDueLabels && _dueLabelRe.hasMatch(cell)) continue;
        if (!labelRe.hasMatch(cell)) continue;
        final afterLabel = cell.replaceFirst(labelRe, '');
        for (final re in dateCandidates) {
          final m = re.firstMatch(afterLabel);
          if (m != null) {
            final dt = _parseFlexibleDate(m.group(1), preferDmy: preferDmy);
            if (dt != null) return dt;
          }
        }
        // Adjacent cell on same line (PDF.js "Date:   8 August 2025").
        if (col + 1 < cells.length) {
          final nextCell = cells[col + 1];
          if (!(excludeDueLabels && _dueLabelRe.hasMatch(nextCell))) {
            for (final re in dateCandidates) {
              final m = re.firstMatch(nextCell);
              if (m != null) {
                final dt = _parseFlexibleDate(m.group(1), preferDmy: preferDmy);
                if (dt != null) return dt;
              }
            }
          }
        }
        // Next line pairing when label is standalone.
        if (i + 1 < nonEmpty.length) {
          final nextCells = nonEmpty[i + 1]
              .split(_colSplit)
              .map((c) => c.trim())
              .toList();
          final cand = col < nextCells.length ? nextCells[col] : nonEmpty[i + 1];
          for (final re in dateCandidates) {
            final m = re.firstMatch(cand);
            if (m != null) {
              final dt = _parseFlexibleDate(m.group(1), preferDmy: preferDmy);
              if (dt != null) return dt;
            }
          }
        }
      }
    }
    return null;
  }

  static bool _inferPreferDmy(
    String fullText,
    String? currency, {
    String? rawInvoiceDate,
    String? rawDueDate,
  }) {
    final slashDate = RegExp(r'\b(\d{1,2})/(\d{1,2})/(\d{2,4})\b');
    for (final m in slashDate.allMatches(fullText)) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (a > 12 && b <= 12) return true;
      if (b > 12 && a <= 12) return false;
    }

    if (rawInvoiceDate != null && rawDueDate != null) {
      final invDmy = _parseFlexibleDate(rawInvoiceDate, preferDmy: true);
      final dueDmy = _parseFlexibleDate(rawDueDate, preferDmy: true);
      final invMdy = _parseFlexibleDate(rawInvoiceDate, preferDmy: false);
      final dueMdy = _parseFlexibleDate(rawDueDate, preferDmy: false);
      final dmyOk =
          invDmy != null &&
          dueDmy != null &&
          dueDmy.difference(invDmy).inDays >= 0 &&
          dueDmy.difference(invDmy).inDays <= 90;
      final mdyOk =
          invMdy != null &&
          dueMdy != null &&
          dueMdy.difference(invMdy).inDays >= 0 &&
          dueMdy.difference(invMdy).inDays <= 90;
      if (dmyOk != mdyOk) return dmyOk;
    }

    final curr = (currency ?? '').toUpperCase();
    final hasUsStateZip = RegExp(
      r'\b(?:AL|AK|AZ|AR|CA|CO|CT|DE|DC|FL|GA|HI|ID|IL|IN|IA|KS|KY|LA|ME|MD|MA|MI|MN|MS|MO|MT|NE|NV|NH|NJ|NM|NY|NC|ND|OH|OK|OR|PA|RI|SC|SD|TN|TX|UT|VT|VA|WA|WV|WI|WY)\s+\d{5}\b',
    ).hasMatch(fullText);
    final hasNonUsCurrency =
        const {
          'GBP',
          'ZAR',
          'NAD',
          'ZMW',
          'EUR',
          'AUD',
          'NZD',
          'INR',
        }.contains(curr) ||
        RegExp(
          r'\b(?:GBP|ZAR|NAD|ZMW|EUR|AUD|NZD|INR)\b',
          caseSensitive: false,
        ).hasMatch(fullText);
    if (hasUsStateZip ||
        RegExp(r'\b(?:EIN|Sales\s+Tax)\b', caseSensitive: false)
            .hasMatch(fullText) ||
        (curr == 'USD' && !hasNonUsCurrency)) {
      return false;
    }
    if (hasNonUsCurrency) {
      return true;
    }
    if (RegExp(
      r'\(Pty\)\s*Ltd|\bLtd\b|\bCC\b|\+(?:44|27|264|260|61|64)\b|\bVAT\s+(?:Reg|No|Number|ID)\b',
      caseSensitive: false,
    ).hasMatch(fullText)) {
      return true;
    }
    return false;
  }

  static String? _extractBankAccountHeuristic(List<String> lines) {
    // Check explicit labeled IBAN (tolerating OCR check-digit confusions like GBO8).
    for (final line in lines) {
      final labeled = _labeledIbanRegex.firstMatch(line);
      if (labeled != null) {
        return normalizeAndRepairIbanOcr(labeled.group(1)!);
      }
    }
    // Check bare IBAN anywhere next.
    for (final line in lines) {
      final iban = _ibanRegex.firstMatch(line.toUpperCase());
      if (iban != null) {
        return normalizeAndRepairIbanOcr(iban.group(1)!);
      }
    }
    final acctRe = RegExp(
      r'\b(?:account\s*(?:number|no\.?|#)?|acct\.?\s*(?:number|no\.?|#)?|a/c\s*(?:no\.?)?)\s*[:#=-]?\s*([0-9][0-9 -]{4,22}[0-9])',
      caseSensitive: false,
    );
    for (final line in lines) {
      final m = acctRe.firstMatch(line);
      if (m != null) {
        final digits = m.group(1)!.replaceAll(RegExp(r'[\s-]'), '');
        if (digits.length >= 6 && digits.length <= 20) return digits;
      }
    }
    return null;
  }

  static String? _extractBankNameHeuristic(List<String> lines) {
    var inPayment = false;
    final payStart = RegExp(
      r'\b(?:remit\s*to|payment\s*details|wire\s*transfer|bank\s*details|bank\s*transfer)\b',
      caseSensitive: false,
    );
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      if (payStart.hasMatch(line)) {
        inPayment = true;
        final inline = RegExp(
          r'bank\s*[:=-]\s*([A-Za-z][A-Za-z0-9 &.,-]{2,60})',
          caseSensitive: false,
        ).firstMatch(line);
        if (inline != null) return inline.group(1)!.trim();
        continue;
      }
      if (inPayment &&
          RegExp(r'\bbank\b', caseSensitive: false).hasMatch(line) &&
          !RegExp(
            r'\b(?:account|routing|swift|iban|transfer|details)\s*[:=]',
            caseSensitive: false,
          ).hasMatch(line)) {
        final cleaned = line
            .replaceFirst(
              RegExp(
                r'^(?:beneficiary\s+)?bank\s*(?:name)?\s*[:=-]?\s*',
                caseSensitive: false,
              ),
              '',
            )
            .trim();
        if (cleaned.length >= 3 && cleaned.length <= 60) return cleaned;
      }
    }
    return null;
  }

  static List<LineItem> _extractTabularLineItems(List<String> lines) {
    final headerRe = RegExp(
      r'\b(?:description|item|product|service)\b',
      caseSensitive: false,
    );
    final headerMetricRe = RegExp(
      r'\b(?:qty|quantity|hrs|hours|price|rate|amount|total)\b',
      caseSensitive: false,
    );
    final stopRe = RegExp(
      r'^(?:subtotal|sub-total|sub\s+total|tax|sales\s+tax|vat|gst|hst|total|grand\s+total|balance|amount\s+due|notes?|payment|remit|thank\s+you|terms)\b',
      caseSensitive: false,
    );
    final rowWithCols = RegExp(
      r'^(.+?)(?:\s{2,}|\t)(\d+(?:\.\d+)?)(?:\s{2,}|\t)([^\s]+(?:\s+[A-Z]{3})?)(?:\s{2,}|\t)([^\s]+(?:\s+[A-Z]{3})?)$',
    );
    final rowSingleSpace = RegExp(
      r'^(.+?)\s+(\d+(?:\.\d+)?)\s+((?:USD|EUR|GBP|CAD|AUD|INR|\$|€|£|₹)?\s*\d[\d.,]*)\s+((?:USD|EUR|GBP|CAD|AUD|INR|\$|€|£|₹)?\s*\d[\d.,]*)$',
      caseSensitive: false,
    );
    final qtyFirstRow = RegExp(
      r'^(\d+(?:\.\d+)?)(?:\s{2,}|\t)(.+?)(?:\s{2,}|\t)([^\s]+)(?:\s{2,}|\t)([^\s]+)$',
    );

    final out = <LineItem>[];
    var inTable = false;
    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      if (!inTable) {
        if (headerRe.hasMatch(line) && headerMetricRe.hasMatch(line)) {
          inTable = true;
        }
        continue;
      }
      if (stopRe.hasMatch(line)) break;

      final mCols = rowWithCols.firstMatch(line);
      if (mCols != null) {
        final qty = double.tryParse(mCols.group(2)!);
        final unit = _parseFlexibleMoneyToCents(mCols.group(3));
        final total = _parseFlexibleMoneyToCents(mCols.group(4));
        if (qty != null && unit != null && total != null && qty > 0) {
          out.add(
            LineItem(
              description: mCols.group(1)!.trim(),
              quantity: qty,
              unitPriceCents: unit,
              totalCents: total,
            ),
          );
          continue;
        }
      }
      final mQtyFirst = qtyFirstRow.firstMatch(line);
      if (mQtyFirst != null) {
        final qty = double.tryParse(mQtyFirst.group(1)!);
        final unit = _parseFlexibleMoneyToCents(mQtyFirst.group(3));
        final total = _parseFlexibleMoneyToCents(mQtyFirst.group(4));
        if (qty != null && unit != null && total != null && qty > 0) {
          out.add(
            LineItem(
              description: mQtyFirst.group(2)!.trim(),
              quantity: qty,
              unitPriceCents: unit,
              totalCents: total,
            ),
          );
          continue;
        }
      }
      final mSpace = rowSingleSpace.firstMatch(line);
      if (mSpace != null) {
        final qty = double.tryParse(mSpace.group(2)!);
        final unit = _parseFlexibleMoneyToCents(mSpace.group(3));
        final total = _parseFlexibleMoneyToCents(mSpace.group(4));
        if (qty != null && unit != null && total != null && qty > 0) {
          out.add(
            LineItem(
              description: mSpace.group(1)!.trim(),
              quantity: qty,
              unitPriceCents: unit,
              totalCents: total,
            ),
          );
        }
      }
    }
    return out;
  }

  /// Parses a deterministic text/PDF line item in the documented form:
  /// `Line Item: Widget A | Qty: 1 | Unit Price: $420.00 | Total: $420.00`
  static LineItem? _parseTextLineItem(String line) {
    final m = RegExp(
      r'^(?:line\s*item|item)\s*[:=]\s*(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (m == null) return null;
    final body = m.group(1)!.trim();
    if (body.isEmpty) return null;
    String? find(String pattern) =>
        RegExp(pattern, caseSensitive: false).firstMatch(body)?.group(1);
    final qtyStr = find(r'(?:qty|quantity)\s*[:=]?\s*([0-9]+(?:\.[0-9]+)?)');
    final unitStr = find(
      r'(?:unit\s*price|unit)\s*[:=]?\s*(?:\$|€|£|₹)?\s*([0-9,]+(?:\.[0-9]+)?)',
    );
    final totalStr = find(
      r'(?:total|amount)\s*[:=]?\s*(?:\$|€|£|₹)?\s*([0-9,]+(?:\.[0-9]+)?)',
    );
    if (qtyStr == null && unitStr == null && totalStr == null) return null;
    var desc = body;
    final sep = body.indexOf(RegExp(r'\||;'));
    if (sep >= 0) desc = body.substring(0, sep);
    desc = desc.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (desc.isEmpty) desc = 'Item';
    final qty = double.tryParse(qtyStr ?? '1') ?? 1.0;
    final unit = _parseFlexibleMoneyToCents(unitStr) ?? 0;
    final total = _parseFlexibleMoneyToCents(totalStr) ?? (qty * unit).round();
    return LineItem(
      description: desc,
      quantity: qty,
      unitPriceCents: unit,
      totalCents: total,
    );
  }

  static int? _parseTaxCents(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    // Strip standalone percentages like "(20%)" or "10%" before parsing money.
    final withoutPct = raw.replaceAll(RegExp(r'\(?\d+(?:\.\d+)?%\)?'), ' ');
    final matches = _moneyTokenRegex.allMatches(withoutPct).toList();
    if (matches.isNotEmpty) {
      return _parseFlexibleMoneyToCents(matches.last.group(0));
    }
    return _parseFlexibleMoneyToCents(withoutPct);
  }

  static String? _detectCurrency(String text) {
    if (text.contains('N\$') ||
        RegExp(r'\bNAD\b', caseSensitive: false).hasMatch(text)) {
      return 'NAD';
    }
    if (RegExp(r'\bZAR\b', caseSensitive: false).hasMatch(text) ||
        RegExp(r'\bR[\s\u00A0]*\d').hasMatch(text)) {
      return 'ZAR';
    }
    if (RegExp(r'\bZMW\b', caseSensitive: false).hasMatch(text)) return 'ZMW';
    if (text.contains('€') ||
        RegExp(r'\bEUR\b', caseSensitive: false).hasMatch(text)) {
      return 'EUR';
    }
    if (text.contains('£') ||
        RegExp(r'\bGBP\b', caseSensitive: false).hasMatch(text)) {
      return 'GBP';
    }
    if (text.contains('₹') ||
        RegExp(r'\bINR\b', caseSensitive: false).hasMatch(text)) {
      return 'INR';
    }
    if (RegExp(r'\bCHF\b', caseSensitive: false).hasMatch(text)) return 'CHF';
    if (RegExp(r'\bNZD\b', caseSensitive: false).hasMatch(text)) return 'NZD';
    if (RegExp(r'\bSGD\b', caseSensitive: false).hasMatch(text)) return 'SGD';
    if (RegExp(r'\bCAD\b', caseSensitive: false).hasMatch(text)) return 'CAD';
    if (RegExp(r'\bAUD\b', caseSensitive: false).hasMatch(text)) return 'AUD';
    if (RegExp(r'\b(?:MYR|RM)\b', caseSensitive: false).hasMatch(text)) {
      return 'MYR';
    }
    if (text.contains('US\$') ||
        text.contains('\$') ||
        RegExp(r'\bUSD\b', caseSensitive: false).hasMatch(text)) {
      return 'USD';
    }
    return null;
  }

  static int? _parseFlexibleMoneyToCents(dynamic value) {
    if (value == null) return null;
    if (value is num) return parseMoneyToCents(value);
    var s = value.toString().trim();
    if (s.isEmpty) return null;

    // Strip currency symbols / ISO prefixes/suffixes BEFORE normalization.
    // Never delegate raw comma-decimal strings straight to `parseMoneyToCents`
    // (which blindly strips commas as thousands separators).
    s = s
        .replaceAll(
          RegExp(
            r'\b(?:USD|EUR|GBP|CAD|AUD|INR|ZAR|NAD|ZMW|CHF|NZD|SGD|MYR|RM)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'US\$|N\$|[\$€£₹§]'), '')
        .replaceFirst(RegExp(r'^\s*R(?=[\s\u00A0]*-?\d)', caseSensitive: false), '')
        .replaceAll(RegExp(r'[\s\u00A0]+'), '')
        .trim();
    if (s.isEmpty) return null;

    // Match European or US formatted number.
    final numMatch = RegExp(
      r'^(-?\d{1,3}(?:[.,]\d{3})*(?:[.,]\d{1,2})?|-?\d+(?:[.,]\d{1,2})?)$',
    ).firstMatch(s);
    if (numMatch == null) return null;
    var numStr = numMatch.group(1)!;
    if (numStr.contains(',') && numStr.contains('.')) {
      if (numStr.lastIndexOf(',') > numStr.lastIndexOf('.')) {
        // European: 1.250,00
        numStr = numStr.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // US: 1,250.00
        numStr = numStr.replaceAll(',', '');
      }
    } else if (numStr.contains(',')) {
      final parts = numStr.split(',');
      if (parts.length == 2 && parts[1].length == 2) {
        // Decimal comma: 3314,20 -> 3314.20
        numStr = '${parts[0]}.${parts[1]}';
      } else {
        numStr = numStr.replaceAll(',', '');
      }
    }
    return parseMoneyToCents(numStr);
  }

  static DateTime? _parseFlexibleDate(dynamic v, {bool preferDmy = false}) {
    if (v == null) return null;
    final s = v.toString().trim();
    if (s.isEmpty) return null;
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;

    // DD Month YYYY or DD-Mon-YYYY
    final dmyWord = RegExp(
      r'^(\d{1,2})[\s-]+([A-Za-z]{3,9}),?[\s-]+(\d{4})$',
    ).firstMatch(s);
    if (dmyWord != null) {
      final mon = _months[dmyWord.group(2)!.substring(0, 3).toLowerCase()];
      final day = int.tryParse(dmyWord.group(1)!);
      final year = int.tryParse(dmyWord.group(3)!);
      if (mon != null && day != null && year != null && day >= 1 && day <= 31) {
        return DateTime.utc(year, mon, day);
      }
    }

    // Month DD, YYYY
    final mdyWord = RegExp(
      r'^([A-Za-z]{3,9})\s+(\d{1,2}),?\s+(\d{4})$',
    ).firstMatch(s);
    if (mdyWord != null) {
      final mon = _months[mdyWord.group(1)!.substring(0, 3).toLowerCase()];
      final day = int.tryParse(mdyWord.group(2)!);
      final year = int.tryParse(mdyWord.group(3)!);
      if (mon != null && day != null && year != null && day >= 1 && day <= 31) {
        return DateTime.utc(year, mon, day);
      }
    }

    // Numeric YYYY/MM/DD
    final ymd = RegExp(r'^(\d{4})[/.](\d{1,2})[/.](\d{1,2})$').firstMatch(s);
    if (ymd != null) {
      final y = int.parse(ymd.group(1)!);
      final m = int.parse(ymd.group(2)!);
      final d = int.parse(ymd.group(3)!);
      if (m >= 1 && m <= 12 && d >= 1 && d <= 31) return DateTime.utc(y, m, d);
    }

    // Numeric DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY, DD-MM-YY
    final numDate = RegExp(
      r'^(\d{1,2})([./-])(\d{1,2})\2(\d{2,4})$',
    ).firstMatch(s);
    if (numDate != null) {
      final a = int.parse(numDate.group(1)!);
      final sep = numDate.group(2)!;
      final b = int.parse(numDate.group(3)!);
      var y = int.parse(numDate.group(4)!);
      if (y < 100) y += 2000;
      int month;
      int day;
      if (a > 12 && b <= 12) {
        day = a;
        month = b;
      } else if (b > 12 && a <= 12) {
        month = a;
        day = b;
      } else if (sep == '.' || sep == '-' || preferDmy) {
        day = a;
        month = b;
      } else {
        month = a;
        day = b;
      }
      if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
        return DateTime.utc(y, month, day);
      }
    }
    return null;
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
    return _parseFlexibleMoneyToCents(s['amount'] ?? s['total']) ?? 0;
  }

  static int? _tax(Map<String, dynamic> s) {
    if (s.containsKey('tax_amount_cents')) {
      return parseCents(s['tax_amount_cents']);
    }
    return _parseFlexibleMoneyToCents(s['tax_amount'] ?? s['taxAmount']);
  }

  static List<LineItem> _parseItems(dynamic raw) {
    final out = <LineItem>[];
    if (raw is! List) return out;
    for (final it in raw) {
      if (it is! Map) continue;
      final desc = (it['description'] ?? it['desc'] ?? '').toString();
      final qty = it['quantity'] is num
          ? (it['quantity'] as num).toDouble()
          : double.tryParse(it['quantity']?.toString() ?? '') ?? 0.0;
      final unit = it.containsKey('unit_price_cents')
          ? (parseCents(it['unit_price_cents']) ?? 0)
          : (_parseFlexibleMoneyToCents(it['unit_price'] ?? it['unitPrice']) ??
                0);
      final total = it.containsKey('total_cents')
          ? (parseCents(it['total_cents']) ?? 0)
          : (_parseFlexibleMoneyToCents(it['total']) ?? 0);
      out.add(
        LineItem(
          description: desc,
          quantity: qty,
          unitPriceCents: unit,
          totalCents: total,
        ),
      );
    }
    return out;
  }
}
