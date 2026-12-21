import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'engine_types.dart';

/// Bank fingerprint helpers. The canonical key is:
///   normalizeBankName(bankName) + '|' + normalizeBankAccount(bankAccount)
/// and the fingerprint is SHA-256 hex of UTF-8 bytes of that key.
String normalizeBankName(String? name) => normAlnum(name ?? '');

String normalizeBankAccount(String? account) =>
    (account ?? '').replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();

String? bankFingerprintKey(String? bankName, String? bankAccount) {
  final n = normalizeBankName(bankName);
  final a = normalizeBankAccount(bankAccount);
  if (a.isEmpty) return null;
  return '$n|$a';
}

String? computeBankFingerprint(String? bankName, String? bankAccount) {
  final key = bankFingerprintKey(bankName, bankAccount);
  if (key == null) return null;
  return sha256.convert(utf8.encode(key)).toString();
}

String bankAccountLast4(String? account) {
  final a = normalizeBankAccount(account);
  if (a.isEmpty) return '';
  return a.length <= 4 ? a : a.substring(a.length - 4);
}

class BankDriftResult {
  final String? ruleFired;
  final String? issueReason;
  final String reasoning;
  final double confidence;
  final String? fingerprintKey;
  final String? fingerprint;

  const BankDriftResult({
    this.ruleFired,
    this.issueReason,
    required this.reasoning,
    this.confidence = 1.0,
    this.fingerprintKey,
    this.fingerprint,
  });
}

/// Evaluate bank-detail drift / legacy baseline rules.
/// - Established vendor with no locked baseline -> one-time baseline verification required.
/// - Established locked vendor with different fingerprint -> bank_detail_drift hold.
/// - New/unestablished vendor -> nothing here (new_vendor_verification handles routing).
BankDriftResult evaluateBankDrift({
  required VendorContext? vendor,
  required String? bankName,
  required String? bankAccount,
}) {
  final key = bankFingerprintKey(bankName, bankAccount);
  final fp = computeBankFingerprint(bankName, bankAccount);
  if (vendor == null || !vendor.isEstablished) {
    return BankDriftResult(
      reasoning: 'No established vendor bank baseline applies (new vendor path).',
      fingerprintKey: key,
      fingerprint: fp,
    );
  }
  if (fp == null) {
    if (vendor.bankBaselineStatus == 'locked' &&
        (vendor.bankFingerprint?.isNotEmpty ?? false)) {
      return BankDriftResult(
        ruleFired: 'bank_details_missing',
        issueReason:
            "Established vendor '${vendor.name}' has a locked bank baseline but this invoice omits bank account details. "
            'A missing bank account cannot be verified against the baseline and must be held for review.',
        reasoning:
            'Locked baseline exists for ${vendor.name} but invoice has no bank account identifier; fail closed with bank_details_missing.',
        confidence: 1.0,
        fingerprintKey: key,
        fingerprint: fp,
      );
    }
    return BankDriftResult(
      reasoning:
          'No bank account identifiers on this invoice to compare against vendor baseline.',
      fingerprintKey: key,
      fingerprint: fp,
    );
  }
  final baseline = vendor.bankFingerprint;
  if (baseline == null ||
      baseline.isEmpty ||
      vendor.bankBaselineStatus != 'locked') {
    return BankDriftResult(
      ruleFired: 'bank_baseline_verification_required',
      issueReason:
          "Legacy vendor '${vendor.name}' has no verified bank-detail fingerprint. "
          'First observed bank details require one-time human verification before locking the baseline.',
      reasoning:
          'EC-02 legacy migration state: no locked fingerprint for ${vendor.name}; '
          'this invoice must be routed for one-time baseline verification.',
      confidence: 1.0,
      fingerprintKey: key,
      fingerprint: fp,
    );
  }
  if (fp != baseline) {
    return BankDriftResult(
      ruleFired: 'bank_detail_drift',
      issueReason:
          "Payment coordinates differ from the verified baseline for established vendor '${vendor.name}' "
          '(observed account ending ${bankAccountLast4(bankAccount)}). '
          'Mandatory hold overrides low-value auto-approval rules.',
      reasoning:
          'Computed bank fingerprint ${fp.substring(0, 16)}… differs from locked baseline '
          '${baseline.substring(0, 16)}… for established vendor ${vendor.name}. '
          'bank_detail_drift is high severity and overrides auto-approval.',
      confidence: 1.0,
      fingerprintKey: key,
      fingerprint: fp,
    );
  }
  return BankDriftResult(
    reasoning:
        'Bank fingerprint matches locked baseline for established vendor ${vendor.name}.',
    confidence: 1.0,
    fingerprintKey: key,
    fingerprint: fp,
  );
}
