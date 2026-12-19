/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// Invoice lifecycle status.
enum InvoiceStatus implements _isc.SerializableModel {
  pending,
  extracting,
  validating,
  needs_review,
  awaiting_approval,
  approved,
  payment_scheduled,
  paid,
  rejected,
  error;

  static InvoiceStatus fromJson(String name) {
    switch (name) {
      case 'pending':
        return InvoiceStatus.pending;
      case 'extracting':
        return InvoiceStatus.extracting;
      case 'validating':
        return InvoiceStatus.validating;
      case 'needs_review':
        return InvoiceStatus.needs_review;
      case 'awaiting_approval':
        return InvoiceStatus.awaiting_approval;
      case 'approved':
        return InvoiceStatus.approved;
      case 'payment_scheduled':
        return InvoiceStatus.payment_scheduled;
      case 'paid':
        return InvoiceStatus.paid;
      case 'rejected':
        return InvoiceStatus.rejected;
      case 'error':
        return InvoiceStatus.error;
      default:
        return InvoiceStatus.pending;
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
