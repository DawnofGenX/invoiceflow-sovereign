import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';
import 'package:web/web.dart' as web;

import 'download_web.dart';
import 'state.dart';

// ---------------------------------------------------------------------------
// Theme + shared helpers
// ---------------------------------------------------------------------------
class _Palette {
  final bool light;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color border;
  final Color text;
  final Color muted;
  final Color teal;
  final Color amber;
  final Color red;
  final Color green;
  final Color violet;
  final Color inkOnAmber;
  final Color onTeal;
  final Color onRed;
  final Color rail;
  final Color tableHead;
  final Color track;
  final Color sealGap;
  final Color errorSurface;
  final Color errorBorder;
  final Color mutedDim;

  const _Palette({
    required this.light,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.border,
    required this.text,
    required this.muted,
    required this.teal,
    required this.amber,
    required this.red,
    required this.green,
    required this.violet,
    required this.inkOnAmber,
    required this.onTeal,
    required this.onRed,
    required this.rail,
    required this.tableHead,
    required this.track,
    required this.sealGap,
    required this.errorSurface,
    required this.errorBorder,
    required this.mutedDim,
  });
}

const _darkPalette = _Palette(
  light: false,
  bg: Color(0xFF070B10),
  surface: Color(0xFF111821),
  surface2: Color(0xFF17222D),
  border: Color(0xFF263442),
  text: Color(0xFFECF1F4),
  muted: Color(0xFF8B99A6),
  teal: Color(0xFF35BDB0),
  amber: Color(0xFFF2AA2D),
  red: Color(0xFFE8664F),
  green: Color(0xFF35BDB0),
  violet: Color(0xFF6B9BFF),
  inkOnAmber: Color(0xFF171006),
  onTeal: Color(0xFF04211D),
  onRed: Color(0xFF1B0906),
  rail: Color(0xFF0A1017),
  tableHead: Color(0xFF0D141C),
  track: Color(0xFF0B1118),
  sealGap: Color(0xFF121820),
  errorSurface: Color(0xFF2B1412),
  errorBorder: Color(0xFF5A2A24),
  mutedDim: Color(0xFF526170),
);

// Light mode is an optional alternate; dark remains the default. The ground is
// cool evidence paper, not warm cream, so the custody palette keeps its roles.
const _lightPalette = _Palette(
  light: true,
  bg: Color(0xFFF2F4F5),
  surface: Color(0xFFFFFFFF),
  surface2: Color(0xFFE8EDF0),
  border: Color(0xFFC4CDD3),
  text: Color(0xFF111820),
  muted: Color(0xFF56646F),
  teal: Color(0xFF0B7A72),
  amber: Color(0xFFA85F00),
  red: Color(0xFFB03B2C),
  green: Color(0xFF0B7A72),
  violet: Color(0xFF2F5CC7),
  inkOnAmber: Color(0xFFFFFFFF),
  onTeal: Color(0xFFFFFFFF),
  onRed: Color(0xFFFFFFFF),
  rail: Color(0xFFE7EBEE),
  tableHead: Color(0xFFE3E9ED),
  track: Color(0xFFDCE3E7),
  sealGap: Color(0xFFE8EDF0),
  errorSurface: Color(0xFFFCEBE8),
  errorBorder: Color(0xFFDDA49A),
  mutedDim: Color(0xFF88949D),
);

_Palette _palette = _darkPalette;
bool get _isLight => _palette.light;
Color get _bg => _palette.bg;
Color get _surface => _palette.surface;
Color get _surface2 => _palette.surface2;
Color get _border => _palette.border;
Color get _text => _palette.text;
Color get _muted => _palette.muted;
Color get _teal => _palette.teal;
Color get _amber => _palette.amber;
Color get _red => _palette.red;
Color get _green => _palette.green;
Color get _violet => _palette.violet;
Color get _inkOnAmber => _palette.inkOnAmber;
Color get _rail => _palette.rail;
Color get _tableHead => _palette.tableHead;
Color get _track => _palette.track;
Color get _sealGap => _palette.sealGap;
Color get _errorSurface => _palette.errorSurface;
Color get _errorBorder => _palette.errorBorder;
Color get _mutedDim => _palette.mutedDim;
const _display = 'SairaCondensed';
const _body = 'PublicSans';
const _mono = 'RobotoMono';

ThemeData buildSovereignTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: _amber,
        brightness: _isLight ? Brightness.light : Brightness.dark,
      ).copyWith(
        primary: _amber,
        onPrimary: _inkOnAmber,
        secondary: _teal,
        onSecondary: _palette.onTeal,
        surface: _surface,
        onSurface: _text,
        error: _red,
        onError: _palette.onRed,
        outline: _border,
      );
  const square = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(2)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _bg,
    canvasColor: _bg,
    fontFamily: _body,
    fontFamilyFallback: const [_body, _mono],
    visualDensity: VisualDensity.compact,
    focusColor: _amber.withValues(alpha: 0.16),
    hoverColor: _amber.withValues(alpha: 0.07),
    highlightColor: _amber.withValues(alpha: 0.12),
    splashColor: _amber.withValues(alpha: 0.10),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: _amber,
      selectionColor: _amber.withValues(alpha: 0.28),
      selectionHandleColor: _amber,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(_border),
      thickness: WidgetStateProperty.all(7),
      radius: Radius.zero,
    ),
    cardTheme: CardThemeData(
      color: _surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: square,
    ),
    dividerColor: _border,
    dividerTheme: DividerThemeData(color: _border, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: _bg,
      foregroundColor: _text,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: _text,
        fontFamily: _display,
        fontSize: 23,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
      shape: Border(bottom: BorderSide(color: _border)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: _surface,
      shape: square,
      titleTextStyle: TextStyle(
        color: _text,
        fontFamily: _display,
        fontSize: 23,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
      contentTextStyle: TextStyle(
        color: _text,
        fontFamily: _body,
        fontSize: 13,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surface2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _amber, width: 1.4),
      ),
      hintStyle: TextStyle(color: _muted, fontFamily: _body),
      labelStyle: TextStyle(color: _muted, fontFamily: _body, fontSize: 12),
      floatingLabelStyle: TextStyle(
        color: _amber,
        fontFamily: _mono,
        fontSize: 11,
      ),
      errorStyle: TextStyle(color: _red, fontSize: 11.5),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: _red, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _amber,
        foregroundColor: _inkOnAmber,
        minimumSize: const Size(44, 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: square,
        textStyle: const TextStyle(
          fontFamily: _body,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          letterSpacing: 0.3,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _text,
        minimumSize: const Size(44, 40),
        side: BorderSide(color: _border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: square,
        textStyle: const TextStyle(
          fontFamily: _body,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 0.2,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _teal,
        shape: square,
        textStyle: const TextStyle(
          fontFamily: _body,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    ),
    textTheme: TextTheme(
      headlineMedium: TextStyle(
        color: _text,
        fontFamily: _display,
        fontSize: 47,
        height: 0.92,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
      ),
      headlineSmall: TextStyle(
        color: _text,
        fontFamily: _display,
        fontSize: 34,
        height: 0.95,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
      titleLarge: TextStyle(
        color: _text,
        fontFamily: _display,
        fontSize: 28,
        height: 1.0,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.3,
      ),
      titleMedium: TextStyle(
        color: _text,
        fontFamily: _body,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      titleSmall: TextStyle(
        color: _text,
        fontFamily: _body,
        fontSize: 13,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(
        color: _text,
        fontFamily: _body,
        fontSize: 14,
        height: 1.45,
      ),
      bodyMedium: TextStyle(
        color: _text,
        fontFamily: _body,
        fontSize: 13,
        height: 1.4,
      ),
      bodySmall: TextStyle(
        color: _muted,
        fontFamily: _body,
        fontSize: 11.5,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        color: _text,
        fontFamily: _body,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      labelMedium: TextStyle(
        color: _muted,
        fontFamily: _mono,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
      labelSmall: TextStyle(
        color: _muted,
        fontFamily: _mono,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    ),
  );
}

String money(int cents) {
  final neg = cents < 0;
  final a = cents.abs();
  final whole = (a ~/ 100).toString();
  final buf = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buf.write(',');
    buf.write(whole[i]);
  }
  return '${neg ? '-' : ''}\$$buf.${(a % 100).toString().padLeft(2, '0')}';
}

String prettyTime(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return iso;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
}

String shortHash(String? h) {
  if (h == null || h.isEmpty) return '—';
  return h.length <= 16
      ? h
      : '${h.substring(0, 12)}…${h.substring(h.length - 6)}';
}

String dateOnly(String? iso) {
  if (iso == null || iso.trim().isEmpty) return '—';
  final d = DateTime.tryParse(iso);
  if (d == null) return iso.length >= 10 ? iso.substring(0, 10) : iso;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

String _timeOnly(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '—';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.hour)}:${two(d.minute)}';
}

String invoiceTitle(Map<String, dynamic> inv) {
  final n = (inv['invoice_number'] ?? '').toString().trim();
  if (n.isNotEmpty) return n;
  final dt = (inv['document_type'] ?? '').toString();
  if (dt == 'non_invoice') return 'Non-invoice receipt';
  if (dt == 'scanned_image') return 'Scanned document';
  return 'Document #${inv['id'] ?? '—'}';
}

String vendorTitle(Map<String, dynamic> inv) {
  final v = (inv['vendor_name'] ?? '').toString().trim();
  if (v.isNotEmpty && v != 'Unknown vendor') return v;
  final dt = (inv['document_type'] ?? '').toString();
  if (dt == 'scanned_image') return 'Unidentified vendor (fail-closed)';
  if (dt == 'non_invoice') return 'Unidentified vendor';
  return 'Unidentified vendor';
}

String amountLabel(Map<String, dynamic> inv) {
  final cents = (inv['amount_cents'] as int?) ?? 0;
  final dt = (inv['document_type'] ?? '').toString();
  if (cents == 0 && dt != 'invoice') return '—';
  return money(cents);
}

String approvalRouteLabel(Map<String, dynamic>? req) {
  if (req == null) return '—';
  final token = (req['rule_token'] ?? '').toString();
  final role = (req['required_role'] ?? '').toString();
  switch (token) {
    case 'new_vendor_verification':
      return 'New vendor verification → Manager';
    case 'auto_approve':
      return 'Auto-approved';
    case 'manager':
      return 'Manager approval required';
    case 'admin':
      return 'Admin approval required (> \$5,000)';
    case 'dual':
      return 'Dual approval required (≥ \$10,000)';
    default:
      return '$token → ${role.isEmpty ? '—' : role}';
  }
}

Color statusColor(String? s) => switch (s) {
  'payment_scheduled' || 'approved' || 'paid' => _green,
  'awaiting_approval' => _violet,
  'needs_review' || 'error' => _amber,
  'rejected' => _red,
  _ => _muted,
};

String statusLabel(String? s) => switch (s) {
  'payment_scheduled' => 'SIMULATED PAYMENT',
  'needs_review' => 'NEEDS REVIEW',
  'awaiting_approval' => 'AWAITING APPROVAL',
  'rejected' => 'REJECTED',
  'paid' => 'PAID',
  _ => (s ?? 'unknown').toUpperCase().replaceAll('_', ' '),
};

IconData statusIcon(String? status) {
  switch (status) {
    case 'paid':
    case 'payment_scheduled':
    case 'approved':
      return Icons.check_circle_outline;
    case 'needs_review':
      return Icons.warning_amber_rounded;
    case 'awaiting_approval':
      return Icons.hourglass_top_rounded;
    case 'rejected':
      return Icons.block;
    case 'error':
      return Icons.error_outline;
    default:
      return Icons.schedule;
  }
}

class StatusChip extends StatelessWidget {
  final String? status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: c.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 11, color: c),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              statusLabel(status),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c,
                fontFamily: _mono,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color? color;
  const Tag(this.text, {super.key, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? _muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: c.withValues(alpha: 0.42)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: c,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          fontFamily: _mono,
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(2),
      side: BorderSide(color: borderColor ?? _border),
    );
    final content = Padding(padding: padding, child: child);
    if (onTap == null) {
      return Material(
        color: color ?? _surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }
    return Semantics(
      button: true,
      child: Material(
        color: color ?? _surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: content,
        ),
      ),
    );
  }
}

class KV extends StatelessWidget {
  final String k;
  final String v;
  final bool mono;
  const KV(this.k, this.v, {super.key, this.mono = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              k,
              style: TextStyle(
                color: _muted,
                fontSize: 10,
                fontFamily: _mono,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              v,
              style: TextStyle(
                color: _text,
                fontSize: 12.5,
                height: 1.35,
                fontFamily: mono ? _mono : _body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const SectionTitle(this.title, {super.key, this.subtitle, this.trailing});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  subtitle!,
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
              ),
          ],
        );
        if (trailing == null) return titleBlock;
        if (c.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleBlock, const SizedBox(height: 8), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: titleBlock),
            trailing!,
          ],
        );
      },
    );
  }
}

void showSnack(BuildContext context, String msg, {bool error = false}) {
  final accent = error ? _red : _teal;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: TextStyle(color: _text, fontFamily: _body, fontSize: 12.5),
        ),
        backgroundColor: error ? _errorSurface : _surface2,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: BorderSide(color: accent.withValues(alpha: 0.65)),
        ),
      ),
    );
}

Future<bool> confirmApprove(
  BuildContext context, {
  required String title,
  required String subtitle,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: _surface,
      title: const Text('Approve invoice?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: _muted, fontSize: 12.5)),
          const SizedBox(height: 12),
          Text(
            'This records your human approval in the audit ledger and moves the invoice to SIMULATED PAYMENT (no real money transfer).',
            style: TextStyle(color: _muted, fontSize: 12.5, height: 1.4),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Approve'),
        ),
      ],
    ),
  );
  return ok == true;
}

Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String hint,
  String? initial,
  int minLength = 10,
  String? helper,
  String confirmLabel = 'Confirm',
}) async {
  final ctrl = TextEditingController(text: initial ?? '');
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final ok = ctrl.text.trim().length >= minLength;
        return AlertDialog(
          backgroundColor: _surface,
          title: Text(title),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: 'Reason',
                  child: TextField(
                    controller: ctrl,
                    maxLines: 3,
                    autofocus: true,
                    decoration: InputDecoration(hintText: hint),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  helper ??
                      'Mandatory reason (min $minLength characters). Recorded in the audit ledger.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: ok ? () => Navigator.pop(ctx, ctrl.text.trim()) : null,
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    ),
  );
}

class AttestationCard extends StatelessWidget {
  final Map<String, dynamic>? att;
  const AttestationCard(this.att, {super.key});
  @override
  Widget build(BuildContext context) {
    final a = att ?? {};
    final lai = a['local_ai_model'] is Map
        ? Map<String, dynamic>.from(a['local_ai_model'] as Map)
        : null;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: Container(color: _amber),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.verified_user_outlined, color: _teal, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Sovereignty attestation',
                        style: Theme.of(
                          context,
                        ).textTheme.titleLarge?.copyWith(fontSize: 22),
                      ),
                    ),
                    Tag('ZERO EXTERNAL AI EGRESS', color: _teal),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Tag('engine: ${a['engine_id'] ?? '—'}'),
                    if (lai != null)
                      Tag(
                        'local AI: ${lai['model_id']} · ${lai['runtime']}',
                        color: _teal,
                      ),
                    if (lai != null)
                      Tag(
                        '${lai['parameters']} params · threshold ${lai['threshold']}',
                        color: _teal,
                      ),
                    Tag('external_ai_calls: ${a['external_ai_calls'] ?? 0}'),
                    Tag('egress: ${a['egress_policy'] ?? '—'}'),
                    Tag('hosting: ${a['hosting'] ?? '—'}', color: _amber),
                    Tag(
                      'air_gapped_profile: ${a['air_gapped_profile'] ?? '—'}',
                      color: _muted,
                    ),
                    Tag(
                      'transport_tls: ${a['transport_tls'] ?? '—'}',
                      color: _muted,
                    ),
                    Tag('sig: ${a['pqc_signature'] ?? '—'}', color: _violet),
                    Tag('kem: ${a['pqc_kem'] ?? '—'}', color: _violet),
                    Tag('aead: ${a['aead'] ?? '—'}', color: _violet),
                    Tag('chain: ${a['hash_chain'] ?? '—'}'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  a['honesty_note']?.toString() ??
                      'This hosted deployment has zero external AI egress on Serverpod Cloud (Frankfurt, EU); it is not air-gapped. Transport TLS is platform-controlled.',
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.45),
                ),
                if (a['ledger'] != null) ...[
                  const SizedBox(height: 8),
                  KV(
                    'Ledger head',
                    'seq ${a['ledger']['head_seq']} · ${shortHash(a['ledger']['head_entry_hash']?.toString())}',
                    mono: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Root app
// ---------------------------------------------------------------------------
class SovereignApp extends StatefulWidget {
  final AppState state;
  const SovereignApp({super.key, required this.state});
  @override
  State<SovereignApp> createState() => _SovereignAppState();
}

class _SovereignAppState extends State<SovereignApp> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.state.initialize());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        _palette = s.lightMode ? _lightPalette : _darkPalette;
        final Widget home;
        if (s.booting) {
          home = _BootScreen(state: s);
        } else if (s.bootError != null) {
          home = _BootScreen(state: s, error: s.bootError);
        } else if (s.needsSignup) {
          home = _CompleteSetupScreen(state: s);
        } else if (!s.loggedIn) {
          home = _AuthScreen(state: s);
        } else {
          home = _HomeShell(state: s);
        }
        return MaterialApp(
          title: 'InvoiceFlow Sovereign',
          debugShowCheckedModeBanner: false,
          theme: buildSovereignTheme(),
          home: home,
        );
      },
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  final AppState state;
  const _ThemeToggle(this.state);
  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: state.lightMode
          ? 'Switch to dark Evidence Custody'
          : 'Switch to light Evidence Custody',
      onPressed: state.toggleTheme,
      icon: Icon(
        state.lightMode ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
        color: _muted,
        size: 19,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Startup / auth chrome
// ---------------------------------------------------------------------------
class _BootScreen extends StatelessWidget {
  final AppState state;
  final String? error;
  const _BootScreen({required this.state, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _BrandHeader(),
                        const SizedBox(height: 26),
                        if (error == null) ...[
                          Row(
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _amber,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Restoring your workspace',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.copyWith(fontSize: 24),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Checking your secure session and loading evidence from the server. On Starter plans the first wake can take a few seconds.',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 12.5,
                              height: 1.5,
                            ),
                          ),
                        ] else ...[
                          Row(
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                color: _red,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Could not start the console',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontSize: 24),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _InlineError(message: error!),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () => state.retryBoot(),
                                icon: const Icon(Icons.refresh, size: 17),
                                label: const Text('Retry'),
                              ),
                              OutlinedButton(
                                onPressed: () => state.logout(),
                                child: const Text('Sign out'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(top: 6, right: 8, child: _ThemeToggle(state)),
          ],
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  final bool compact;
  const _BrandHeader({this.compact = false});

  @override
  Widget build(BuildContext context) {
    final brandInk = Theme.of(context).colorScheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SealMark(size: compact ? 36 : 42),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'INVOICEFLOW',
                style: TextStyle(
                  fontFamily: _display,
                  fontSize: compact ? 20 : 22,
                  height: 0.95,
                  fontWeight: FontWeight.w800,
                  color: brandInk,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 7,
                runSpacing: 4,
                children: [
                  Tag('SOVEREIGN', color: _amber),
                  Text(
                    'EVIDENCE CUSTODY',
                    style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: _muted.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SealMark extends StatelessWidget {
  final double size;
  const _SealMark({this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _amber, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        'IF',
        style: TextStyle(
          fontFamily: _display,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.32,
          letterSpacing: 1,
          color: _amber,
        ),
      ),
    );
  }
}

class _AuthBrandPanel extends StatelessWidget {
  final bool includeHeader;
  const _AuthBrandPanel({this.includeHeader = true});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (includeHeader) ...[
          const _BrandHeader(),
          const SizedBox(height: 38),
        ],
        Text(
          'EVIDENCE INTAKE\nWITHOUT EXTERNAL\nAI EGRESS.',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: narrow ? 34 : 54,
            height: 0.92,
            letterSpacing: 0.2,
            color: _text,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 570),
          child: Text(
            'Every invoice enters as sealed evidence. Deterministic controls and a compact local distilled CPU model screen each record; every decision is hash-chained, signed for post-quantum verification, and locked to the audit trail.',
            style: TextStyle(color: _muted, fontSize: 14, height: 1.55),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Tag('engine deterministic-rules-v1', color: _teal),
            Tag('local AI distilled semantic guard (CPU)', color: _teal),
            Tag('ledger SHA-256 chain', color: _teal),
            Tag('signatures Ed25519 + ML-DSA-65', color: _violet),
            Tag('archive AES-256-GCM + X25519/ML-KEM-768', color: _violet),
            Tag('zero external AI calls', color: _green),
          ],
        ),
        const SizedBox(height: 20),
        AppCard(
          color: _surface,
          padding: EdgeInsets.zero,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            decoration: BoxDecoration(
              border: Border(left: BorderSide(color: _amber, width: 4)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: _amber, size: 17),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'HOSTED DEPLOYMENT · Serverpod Cloud (Frankfurt, EU) · not air-gapped · Transport TLS platform-controlled · a true air-gap requires the self-hosted profile.',
                    style: TextStyle(
                      color: _muted,
                      fontFamily: _mono,
                      fontSize: 10.5,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineError extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;
  const _InlineError({required this.message, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      label: message,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
        decoration: BoxDecoration(
          color: _errorSurface,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: _errorBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: _red, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: ExcludeSemantics(
                child: SelectableText(
                  message,
                  style: TextStyle(color: _text, fontSize: 12, height: 1.4),
                ),
              ),
            ),
            if (onDismiss != null)
              IconButton(
                tooltip: 'Dismiss error',
                onPressed: onDismiss,
                icon: Icon(Icons.close, size: 15, color: _muted),
                padding: const EdgeInsets.all(4),
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  final String message;
  final Color? color;
  const _InlineNotice(this.message, {this.color});

  @override
  Widget build(BuildContext context) {
    final tint = color ?? _teal;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: tint.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_circle_outline, color: tint, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: _text, fontSize: 12, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      label,
      style: TextStyle(
        color: _muted,
        fontFamily: _mono,
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ),
    ),
  );
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool isNewPassword;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final bool enabled;

  const _PasswordField({
    required this.controller,
    required this.label,
    this.isNewPassword = false,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.enabled = true,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(widget.label),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            obscureText: _obscure,
            enabled: widget.enabled,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: widget.textInputAction,
            autofillHints: [
              widget.isNewPassword
                  ? AutofillHints.newPassword
                  : AutofillHints.password,
            ],
            onSubmitted: (_) => widget.onSubmitted?.call(),
            decoration: InputDecoration(
              hintText: widget.label,
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 17,
                  color: _muted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PasswordChecklist extends StatelessWidget {
  final String password;
  final String confirm;
  const _PasswordChecklist({required this.password, required this.confirm});

  @override
  Widget build(BuildContext context) {
    final checks = <(String, bool)>[
      ('At least 12 characters', password.length >= 12),
      ('At most 128 characters', password.length <= 128 && password.isNotEmpty),
      (
        'No leading or trailing spaces',
        password.isNotEmpty && password.trim() == password,
      ),
      (
        'Not a common password',
        password.isNotEmpty &&
            !_commonPasswords.contains(password.toLowerCase()),
      ),
      (
        'Passwords match',
        password.isNotEmpty && confirm.isNotEmpty && password == confirm,
      ),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
      decoration: BoxDecoration(
        color: _surface2,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PASSWORD POLICY',
            style: TextStyle(
              fontFamily: _mono,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: _muted,
            ),
          ),
          const SizedBox(height: 7),
          for (final c in checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                children: [
                  Icon(
                    c.$2
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    size: 13,
                    color: c.$2 ? _green : _mutedDim,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      c.$1,
                      style: TextStyle(
                        color: c.$2 ? _text : _muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const _commonPasswords = <String>{
  '123456789012',
  'password1234',
  'password12345',
  'qwertyuiop12',
  'letmein12345',
  'welcome12345',
  'admin1234567',
  'changeme1234',
  'invoiceflow123',
  'invoiceflow2026',
  'meridian1234',
};

String? _passwordProblem(String password, String confirm) {
  if (password.length < 12) return 'Password must be at least 12 characters.';
  if (password.length > 128) return 'Password must be at most 128 characters.';
  if (password.trim() != password) {
    return 'Password must not begin or end with spaces.';
  }
  if (_commonPasswords.contains(password.toLowerCase())) {
    return 'That password is too common. Choose a different one.';
  }
  if (password != confirm) return 'Passwords do not match.';
  return null;
}

String? _emailProblem(String email) {
  final clean = email.trim();
  if (clean.isEmpty) return 'Enter your email address.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(clean)) {
    return 'Enter a valid email address.';
  }
  return null;
}

// ---------------------------------------------------------------------------
// Auth screen
// ---------------------------------------------------------------------------
enum _AuthMode { signIn, signUp, forgot }

enum _SignUpStep { details, verify, password, workspace }

enum _ResetStep { email, code, password }

class _AuthScreen extends StatefulWidget {
  final AppState state;
  const _AuthScreen({required this.state});

  @override
  State<_AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<_AuthScreen> {
  _AuthMode _mode = _AuthMode.signIn;
  _SignUpStep _signUpStep = _SignUpStep.details;
  _ResetStep _resetStep = _ResetStep.email;
  bool _createWorkspace = true;

  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _code = TextEditingController();
  final _workspaceName = TextEditingController();
  final _inviteCode = TextEditingController();

  UuidValue? _registrationRequestId;
  String? _registrationToken;
  UuidValue? _resetRequestId;
  String? _resetToken;

  String? _localError;
  String? _notice;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _code.dispose();
    _workspaceName.dispose();
    _inviteCode.dispose();
    super.dispose();
  }

  void _clearMessages() {
    setState(() {
      _localError = null;
      _notice = null;
    });
    widget.state.clearAuthError();
  }

  void _switchMode(_AuthMode mode) {
    setState(() {
      _mode = mode;
      _signUpStep = _SignUpStep.details;
      _resetStep = _ResetStep.email;
      _password.clear();
      _confirmPassword.clear();
      _code.clear();
      _workspaceName.clear();
      _inviteCode.clear();
      _registrationRequestId = null;
      _registrationToken = null;
      _resetRequestId = null;
      _resetToken = null;
      _localError = null;
      _notice = null;
    });
    widget.state.clearAuthError();
  }

  Future<void> _submitSignIn() async {
    _clearMessages();
    final emailError = _emailProblem(_email.text);
    if (emailError != null) {
      setState(() => _localError = emailError);
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _localError = 'Enter your password.');
      return;
    }
    await widget.state.login(_email.text, _password.text);
  }

  Future<void> _startSignup() async {
    _clearMessages();
    if (_fullName.text.trim().length < 2) {
      setState(() => _localError = 'Enter your full name.');
      return;
    }
    final emailError = _emailProblem(_email.text);
    if (emailError != null) {
      setState(() => _localError = emailError);
      return;
    }
    final requestId = await widget.state.startRegistration(_email.text);
    if (!mounted || requestId == null) return;
    setState(() {
      _registrationRequestId = requestId;
      _signUpStep = _SignUpStep.verify;
      _code.clear();
      _notice = 'We sent a verification code to ${_email.text.trim()}.';
    });
  }

  Future<void> _verifySignup() async {
    _clearMessages();
    final requestId = _registrationRequestId;
    if (requestId == null) {
      setState(() {
        _signUpStep = _SignUpStep.details;
        _localError = 'Request a new verification code.';
      });
      return;
    }
    if (_code.text.trim().isEmpty) {
      setState(
        () => _localError = 'Enter the verification code from your email.',
      );
      return;
    }
    final token = await widget.state.verifyRegistrationCode(
      requestId,
      _code.text,
    );
    if (!mounted || token == null) return;
    setState(() {
      _registrationToken = token;
      _signUpStep = _SignUpStep.password;
      _password.clear();
      _confirmPassword.clear();
    });
  }

  void _signupPasswordNext() {
    _clearMessages();
    final problem = _passwordProblem(_password.text, _confirmPassword.text);
    if (problem != null) {
      setState(() => _localError = problem);
      return;
    }
    setState(() => _signUpStep = _SignUpStep.workspace);
  }

  Future<void> _finishSignup() async {
    _clearMessages();
    final token = _registrationToken;
    if (token == null) {
      setState(() {
        _signUpStep = _SignUpStep.details;
        _localError = 'Request a new verification code.';
      });
      return;
    }
    if (_createWorkspace) {
      final name = _workspaceName.text.trim();
      if (name.length < 2 || name.length > 64) {
        setState(
          () => _localError =
              'Workspace name must be between 2 and 64 characters.',
        );
        return;
      }
    } else if (_inviteCode.text.trim().isEmpty) {
      setState(() => _localError = 'Enter the invite code you received.');
      return;
    }
    await widget.state.finishRegistration(
      fullName: _fullName.text,
      registrationToken: token,
      password: _password.text,
      workspaceName: _createWorkspace ? _workspaceName.text : null,
      inviteCode: _createWorkspace ? null : _inviteCode.text,
    );
  }

  Future<void> _startReset() async {
    _clearMessages();
    final emailError = _emailProblem(_email.text);
    if (emailError != null) {
      setState(() => _localError = emailError);
      return;
    }
    final requestId = await widget.state.startPasswordReset(_email.text);
    if (!mounted || requestId == null) return;
    setState(() {
      _resetRequestId = requestId;
      _resetStep = _ResetStep.code;
      _code.clear();
      _notice =
          'If ${_email.text.trim()} has an account, a reset code is on its way.';
    });
  }

  Future<void> _verifyReset() async {
    _clearMessages();
    final requestId = _resetRequestId;
    if (requestId == null) {
      setState(() {
        _resetStep = _ResetStep.email;
        _localError = 'Request a new reset code.';
      });
      return;
    }
    if (_code.text.trim().isEmpty) {
      setState(() => _localError = 'Enter the reset code from your email.');
      return;
    }
    final token = await widget.state.verifyPasswordResetCode(
      requestId,
      _code.text,
    );
    if (!mounted || token == null) return;
    setState(() {
      _resetToken = token;
      _resetStep = _ResetStep.password;
      _password.clear();
      _confirmPassword.clear();
    });
  }

  Future<void> _finishReset() async {
    _clearMessages();
    final token = _resetToken;
    if (token == null) {
      setState(() {
        _resetStep = _ResetStep.email;
        _localError = 'Request a new reset code.';
      });
      return;
    }
    final problem = _passwordProblem(_password.text, _confirmPassword.text);
    if (problem != null) {
      setState(() => _localError = problem);
      return;
    }
    final ok = await widget.state.finishPasswordReset(token, _password.text);
    if (!mounted || !ok) return;
    setState(() {
      _mode = _AuthMode.signIn;
      _resetStep = _ResetStep.email;
      _resetRequestId = null;
      _resetToken = null;
      _password.clear();
      _confirmPassword.clear();
      _code.clear();
      _localError = null;
      _notice = 'Password updated. Sign in with your new password.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final error = _localError ?? state.authError;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final wide = c.maxWidth >= 940;
                      final card = _buildAuthCard(context, state, error);
                      if (wide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Expanded(flex: 11, child: _AuthBrandPanel()),
                            const SizedBox(width: 36),
                            Expanded(flex: 9, child: card),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _BrandHeader(compact: true),
                          const SizedBox(height: 16),
                          card,
                          const SizedBox(height: 24),
                          const _AuthBrandPanel(includeHeader: false),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(top: 6, right: 8, child: _ThemeToggle(state)),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthCard(BuildContext context, AppState state, String? error) {
    final busy = state.authBusy;
    return AppCard(
      padding: EdgeInsets.zero,
      color: _surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: _border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (_mode == _AuthMode.signIn)
                            Tag('SECURE ACCESS', color: _amber),
                          if (_mode == _AuthMode.signUp)
                            Tag('CREATE ACCOUNT', color: _amber),
                          if (_mode == _AuthMode.forgot)
                            Tag('RECOVER ACCESS', color: _amber),
                          if (_mode == _AuthMode.signUp)
                            Tag(
                              'STEP ${_signUpStep.index + 1} OF 4',
                              color: _teal,
                            ),
                          if (_mode == _AuthMode.forgot)
                            Tag(
                              'STEP ${_resetStep.index + 1} OF 3',
                              color: _teal,
                            ),
                        ],
                      ),
                    ),
                    if (busy)
                      SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _amber,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _titleForMode(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 5),
                Text(
                  _subtitleForMode(),
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _AuthTab(
                      label: 'Sign in',
                      active: _mode == _AuthMode.signIn,
                      onTap: busy ? null : () => _switchMode(_AuthMode.signIn),
                    ),
                    _AuthTab(
                      label: 'Create account',
                      active: _mode == _AuthMode.signUp,
                      onTap: busy ? null : () => _switchMode(_AuthMode.signUp),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: AutofillGroup(
              child: FocusTraversalGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (error != null) ...[
                      _InlineError(message: error),
                      const SizedBox(height: 12),
                    ],
                    if (_notice != null) ...[
                      _InlineNotice(_notice!),
                      const SizedBox(height: 12),
                    ],
                    if (_mode == _AuthMode.signIn)
                      ..._buildSignIn(context, state, busy)
                    else if (_mode == _AuthMode.signUp)
                      ..._buildSignUp(context, state, busy)
                    else
                      ..._buildForgot(context, state, busy),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _titleForMode() {
    if (_mode == _AuthMode.signIn) return 'Sign in to your workspace';
    if (_mode == _AuthMode.signUp) {
      return switch (_signUpStep) {
        _SignUpStep.details => 'Create your account',
        _SignUpStep.verify => 'Verify your email',
        _SignUpStep.password => 'Set your password',
        _SignUpStep.workspace => 'Choose your workspace',
      };
    }
    return switch (_resetStep) {
      _ResetStep.email => 'Reset your password',
      _ResetStep.code => 'Enter reset code',
      _ResetStep.password => 'Set a new password',
    };
  }

  String _subtitleForMode() {
    if (_mode == _AuthMode.signIn) {
      return 'Use the email and password for your InvoiceFlow Sovereign account.';
    }
    if (_mode == _AuthMode.signUp) {
      return switch (_signUpStep) {
        _SignUpStep.details =>
          'Start with your name and work email. We will send a verification code.',
        _SignUpStep.verify =>
          'Enter the code sent to your email to verify the address.',
        _SignUpStep.password =>
          'Use at least 12 characters. Avoid common or reused passwords.',
        _SignUpStep.workspace =>
          'Create a new workspace as Manager, or join an existing one with an invite code.',
      };
    }
    return switch (_resetStep) {
      _ResetStep.email =>
        'Enter your account email and we will send a reset code if it is registered.',
      _ResetStep.code => 'Enter the reset code from your email.',
      _ResetStep.password =>
        'Choose a new password. For security, existing sessions may need to sign in again.',
    };
  }

  List<Widget> _buildSignIn(BuildContext context, AppState state, bool busy) {
    return [
      const _FieldLabel('EMAIL'),
      Semantics(
        label: 'Email',
        child: TextField(
          controller: _email,
          enabled: !busy,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'you@company.com',
          ),
          onChanged: (_) =>
              _localError == null ? null : setState(() => _localError = null),
        ),
      ),
      const SizedBox(height: 14),
      _PasswordField(
        controller: _password,
        label: 'PASSWORD',
        enabled: !busy,
        textInputAction: TextInputAction.done,
        onSubmitted: busy ? null : _submitSignIn,
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: busy ? null : _submitSignIn,
          icon: const Icon(Icons.lock_open_outlined, size: 17),
          label: Text(busy ? 'Signing in…' : 'Sign in'),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 4,
        runSpacing: 2,
        alignment: WrapAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: busy ? null : () => _switchMode(_AuthMode.forgot),
            child: const Text('Forgot password?'),
          ),
          TextButton(
            onPressed: busy ? null : () => _switchMode(_AuthMode.signUp),
            child: const Text('Create an account'),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildSignUp(BuildContext context, AppState state, bool busy) {
    switch (_signUpStep) {
      case _SignUpStep.details:
        return [
          const _FieldLabel('FULL NAME'),
          Semantics(
            label: 'Full name',
            child: TextField(
              controller: _fullName,
              enabled: !busy,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(hintText: 'Alex Morgan'),
              onChanged: (_) => _localError == null
                  ? null
                  : setState(() => _localError = null),
            ),
          ),
          const SizedBox(height: 14),
          const _FieldLabel('WORK EMAIL'),
          Semantics(
            label: 'Work email',
            child: TextField(
              controller: _email,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              onSubmitted: busy ? null : (_) => _startSignup(),
              decoration: const InputDecoration(hintText: 'you@company.com'),
              onChanged: (_) => _localError == null
                  ? null
                  : setState(() => _localError = null),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : _startSignup,
              icon: const Icon(Icons.mail_outline, size: 17),
              label: Text(busy ? 'Sending code…' : 'Send verification code'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: busy ? null : () => _switchMode(_AuthMode.signIn),
            child: const Text('Already have an account? Sign in'),
          ),
        ];
      case _SignUpStep.verify:
        return [
          Text(
            'Code sent to ${_email.text.trim()}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              color: _text,
            ),
          ),
          const SizedBox(height: 10),
          const _FieldLabel('VERIFICATION CODE'),
          Semantics(
            label: 'Verification code',
            child: TextField(
              controller: _code,
              enabled: !busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: 8,
              onSubmitted: busy ? null : (_) => _verifySignup(),
              decoration: const InputDecoration(
                hintText: 'Enter the code from your email',
                counterText: '',
              ),
              onChanged: (_) => _localError == null
                  ? null
                  : setState(() => _localError = null),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : _verifySignup,
              icon: const Icon(Icons.verified_outlined, size: 17),
              label: Text(busy ? 'Verifying…' : 'Verify email'),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 2,
            children: [
              TextButton(
                onPressed: busy ? null : _startSignup,
                child: const Text('Resend code'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () {
                        _clearMessages();
                        setState(() {
                          _signUpStep = _SignUpStep.details;
                          _registrationRequestId = null;
                        });
                      },
                child: const Text('Change email'),
              ),
            ],
          ),
        ];
      case _SignUpStep.password:
        return [
          _PasswordField(
            controller: _password,
            label: 'PASSWORD',
            isNewPassword: true,
            enabled: !busy,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          _PasswordField(
            controller: _confirmPassword,
            label: 'CONFIRM PASSWORD',
            isNewPassword: true,
            enabled: !busy,
            textInputAction: TextInputAction.done,
            onSubmitted: busy ? null : _signupPasswordNext,
          ),
          const SizedBox(height: 12),
          _PasswordChecklist(
            password: _password.text,
            confirm: _confirmPassword.text,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => setState(() => _signUpStep = _SignUpStep.verify),
                child: const Text('Back'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: busy ? null : _signupPasswordNext,
                  child: const Text('Continue to workspace'),
                ),
              ),
            ],
          ),
        ];
      case _SignUpStep.workspace:
        return [
          _WorkspaceChoice(
            createWorkspace: _createWorkspace,
            onChanged: busy
                ? null
                : (v) => setState(() => _createWorkspace = v),
            workspaceNameController: _workspaceName,
            inviteCodeController: _inviteCode,
            enabled: !busy,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => setState(() => _signUpStep = _SignUpStep.password),
                child: const Text('Back'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : _finishSignup,
                  icon: const Icon(Icons.check_circle_outline, size: 17),
                  label: Text(busy ? 'Creating account…' : 'Create account'),
                ),
              ),
            ],
          ),
        ];
    }
  }

  List<Widget> _buildForgot(BuildContext context, AppState state, bool busy) {
    switch (_resetStep) {
      case _ResetStep.email:
        return [
          const _FieldLabel('EMAIL'),
          Semantics(
            label: 'Email',
            child: TextField(
              controller: _email,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              onSubmitted: busy ? null : (_) => _startReset(),
              decoration: const InputDecoration(hintText: 'you@company.com'),
              onChanged: (_) => _localError == null
                  ? null
                  : setState(() => _localError = null),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : _startReset,
              icon: const Icon(Icons.mail_outline, size: 17),
              label: Text(busy ? 'Sending code…' : 'Send reset code'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: busy ? null : () => _switchMode(_AuthMode.signIn),
            child: const Text('Back to sign in'),
          ),
        ];
      case _ResetStep.code:
        return [
          Text(
            'Reset code for ${_email.text.trim()}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              color: _text,
            ),
          ),
          const SizedBox(height: 10),
          const _FieldLabel('RESET CODE'),
          Semantics(
            label: 'Reset code',
            child: TextField(
              controller: _code,
              enabled: !busy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              maxLength: 8,
              onSubmitted: busy ? null : (_) => _verifyReset(),
              decoration: const InputDecoration(
                hintText: 'Enter the code from your email',
                counterText: '',
              ),
              onChanged: (_) => _localError == null
                  ? null
                  : setState(() => _localError = null),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : _verifyReset,
              icon: const Icon(Icons.verified_outlined, size: 17),
              label: Text(busy ? 'Verifying…' : 'Verify reset code'),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 2,
            children: [
              TextButton(
                onPressed: busy ? null : _startReset,
                child: const Text('Resend code'),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() => _resetStep = _ResetStep.email),
                child: const Text('Change email'),
              ),
            ],
          ),
        ];
      case _ResetStep.password:
        return [
          _PasswordField(
            controller: _password,
            label: 'NEW PASSWORD',
            isNewPassword: true,
            enabled: !busy,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          _PasswordField(
            controller: _confirmPassword,
            label: 'CONFIRM NEW PASSWORD',
            isNewPassword: true,
            enabled: !busy,
            textInputAction: TextInputAction.done,
            onSubmitted: busy ? null : _finishReset,
          ),
          const SizedBox(height: 12),
          _PasswordChecklist(
            password: _password.text,
            confirm: _confirmPassword.text,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () => setState(() => _resetStep = _ResetStep.code),
                child: const Text('Back'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : _finishReset,
                  icon: const Icon(Icons.lock_reset_outlined, size: 17),
                  label: Text(busy ? 'Updating…' : 'Update password'),
                ),
              ),
            ],
          ),
        ];
    }
  }
}

class _AuthTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback? onTap;
  const _AuthTab({required this.label, required this.active, this.onTap});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(2),
      side: BorderSide(color: active ? _amber : _border),
    );
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? _amber.withValues(alpha: 0.12) : _surface2,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Text(
              label,
              style: TextStyle(
                color: active ? _amber : _muted,
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkspaceChoice extends StatelessWidget {
  final bool createWorkspace;
  final ValueChanged<bool>? onChanged;
  final TextEditingController workspaceNameController;
  final TextEditingController inviteCodeController;
  final bool enabled;
  const _WorkspaceChoice({
    required this.createWorkspace,
    required this.onChanged,
    required this.workspaceNameController,
    required this.inviteCodeController,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    Widget option({
      required bool selected,
      required String title,
      required String caption,
      required VoidCallback? onTap,
      required Widget field,
    }) {
      return Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(2),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
            decoration: BoxDecoration(
              color: selected ? _amber.withValues(alpha: 0.06) : _surface2,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: selected ? _amber : _border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      size: 17,
                      color: selected ? _amber : _muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(left: 25),
                  child: Text(
                    caption,
                    style: TextStyle(color: _muted, fontSize: 11, height: 1.35),
                  ),
                ),
                if (selected) ...[
                  const SizedBox(height: 10),
                  field,
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        option(
          selected: createWorkspace,
          title: 'Create a new workspace',
          caption:
              'You become the first Finance Manager and can invite teammates.',
          onTap: enabled ? () => onChanged?.call(true) : null,
          field: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel('WORKSPACE NAME'),
              Semantics(
                label: 'Workspace name',
                child: TextField(
                  controller: workspaceNameController,
                  enabled: enabled,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Acme Accounts Payable',
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        option(
          selected: !createWorkspace,
          title: 'Join with an invite code',
          caption:
              'Single-use codes are created by a workspace Manager and expire after 7 days.',
          onTap: enabled ? () => onChanged?.call(false) : null,
          field: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _FieldLabel('INVITE CODE'),
              Semantics(
                label: 'Invite code',
                child: TextField(
                  controller: inviteCodeController,
                  enabled: enabled,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  style: const TextStyle(fontFamily: _mono, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Paste invite code',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Complete workspace setup (authenticated email account without a workspace)
// ---------------------------------------------------------------------------
class _CompleteSetupScreen extends StatefulWidget {
  final AppState state;
  const _CompleteSetupScreen({required this.state});

  @override
  State<_CompleteSetupScreen> createState() => _CompleteSetupScreenState();
}

class _CompleteSetupScreenState extends State<_CompleteSetupScreen> {
  final _fullName = TextEditingController();
  final _workspaceName = TextEditingController();
  final _inviteCode = TextEditingController();
  bool _createWorkspace = true;
  String? _localError;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final s = widget.state;
    _fullName.text =
        s.signupFullName ?? (s.signupEmail?.split('@').first ?? '');
  }

  @override
  void dispose() {
    _fullName.dispose();
    _workspaceName.dispose();
    _inviteCode.dispose();
    super.dispose();
  }

  void _clearLocal() {
    if (_localError != null) setState(() => _localError = null);
    widget.state.clearAuthError();
  }

  Future<void> _submit() async {
    _clearLocal();
    if (_fullName.text.trim().length < 2) {
      setState(() => _localError = 'Enter your full name.');
      return;
    }
    if (_createWorkspace) {
      final name = _workspaceName.text.trim();
      if (name.length < 2 || name.length > 64) {
        setState(
          () => _localError =
              'Workspace name must be between 2 and 64 characters.',
        );
        return;
      }
    } else if (_inviteCode.text.trim().isEmpty) {
      setState(() => _localError = 'Enter the invite code you received.');
      return;
    }
    await widget.state.completePendingSignup(
      fullName: _fullName.text,
      workspaceName: _createWorkspace ? _workspaceName.text : null,
      inviteCode: _createWorkspace ? null : _inviteCode.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final busy = s.authBusy;
    final error = _localError ?? s.authError;
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: _border)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Tag('FINISH SETUP', color: _amber),
                                  const Spacer(),
                                  if (busy)
                                    SizedBox(
                                      width: 15,
                                      height: 15,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _amber,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Set up your workspace',
                                style: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.copyWith(fontSize: 28),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'Your email ${s.signupEmail ?? ''} is verified. Confirm your name and create a workspace or join one with an invite code.',
                                style: TextStyle(
                                  color: _muted,
                                  fontSize: 12,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (error != null) ...[
                                _InlineError(message: error),
                                const SizedBox(height: 12),
                              ],
                              const _FieldLabel('FULL NAME'),
                              Semantics(
                                label: 'Full name',
                                child: TextField(
                                  controller: _fullName,
                                  enabled: !busy,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: const [AutofillHints.name],
                                  onChanged: (_) => _clearLocal(),
                                  decoration: const InputDecoration(
                                    hintText: 'Your name',
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              _WorkspaceChoice(
                                createWorkspace: _createWorkspace,
                                onChanged: busy
                                    ? null
                                    : (v) {
                                        _clearLocal();
                                        setState(() => _createWorkspace = v);
                                      },
                                workspaceNameController: _workspaceName,
                                inviteCodeController: _inviteCode,
                                enabled: !busy,
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  OutlinedButton(
                                    onPressed: busy ? null : () => s.logout(),
                                    child: const Text('Sign out'),
                                  ),
                                  FilledButton.icon(
                                    onPressed: busy ? null : _submit,
                                    icon: const Icon(
                                      Icons.arrow_forward,
                                      size: 17,
                                    ),
                                    label: Text(
                                      busy
                                          ? 'Finishing setup…'
                                          : 'Continue to workspace',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(top: 6, right: 8, child: _ThemeToggle(s)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shell
// ---------------------------------------------------------------------------
class _HomeShell extends StatefulWidget {
  final AppState state;
  const _HomeShell({required this.state});
  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tabs = <_NavTab>[
      const _NavTab('01', 'Intake register'),
      const _NavTab('02', 'Ingest'),
      const _NavTab('03', 'Approval queue'),
      const _NavTab('04', 'Auditor console'),
      if (s.isManager) const _NavTab('05', 'Members & settings'),
    ];
    if (index >= tabs.length) index = 0;
    final safeIndex = index;

    final body = !s.initialized
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (s.busy || s.error == null) ...[
                    CircularProgressIndicator(color: _amber, strokeWidth: 2),
                    const SizedBox(height: 16),
                    const Text(
                      'Loading workspace evidence…',
                      style: TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w700,
                        fontSize: 22,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Fetching the sealed register, ledger head and attestation from the server.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ] else ...[
                    Icon(Icons.error_outline, color: _amber, size: 34),
                    const SizedBox(height: 10),
                    Text(
                      s.error ?? 'Could not load workspace state.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => s.refreshAll(),
                      icon: const Icon(Icons.refresh, size: 17),
                      label: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
          )
        : switch (safeIndex) {
            0 => DashboardScreen(
              key: ValueKey('dashboard-${s.workspace?['id']}'),
              state: s,
              onOpenTab: (i) => setState(() => index = i < tabs.length ? i : 0),
              onOpenInvoice: _openInvoice,
            ),
            1 => IngestScreen(state: s, onOpenInvoice: _openInvoice),
            2 => QueueScreen(state: s, onOpenInvoice: _openInvoice),
            3 => AuditorScreen(state: s, onOpenInvoice: _openInvoice),
            _ => MembersSettingsScreen(state: s),
          };

    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 1000;
        final rail = _buildRail(
          context,
          s,
          tabs,
          safeIndex,
          onCloseDrawer: wide
              ? null
              : () => _scaffoldKey.currentState?.closeDrawer(),
        );
        final topBar = _buildTopBar(context, s, tabs[safeIndex].label, wide);

        return Scaffold(
          key: _scaffoldKey,
          drawer: wide
              ? null
              : Drawer(
                  width: 292,
                  backgroundColor: _bg,
                  child: SafeArea(child: rail),
                ),
          body: Row(
            children: [
              if (wide) SizedBox(width: 236, child: rail),
              Expanded(
                child: Column(
                  children: [
                    topBar,
                    if (s.error != null)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          wide ? 26 : 14,
                          10,
                          wide ? 26 : 14,
                          0,
                        ),
                        child: _InlineError(
                          message: s.error!,
                          onDismiss: s.clearError,
                        ),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        color: _amber,
                        backgroundColor: _surface,
                        onRefresh: () => s.refreshAll(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.symmetric(
                            horizontal: wide ? 26 : 14,
                            vertical: wide ? 20 : 16,
                          ),
                          child: body,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRail(
    BuildContext context,
    AppState s,
    List<_NavTab> tabs,
    int safeIndex, {
    VoidCallback? onCloseDrawer,
  }) {
    int? countFor(int i) {
      if (i == 0) return s.invoices.length;
      if (i == 2) {
        return (s.metrics['needs_review'] as int? ?? 0) +
            (s.metrics['awaiting_approval'] as int? ?? 0);
      }
      if (i == 3 && s.metrics['ledger_entries'] is int) {
        return s.metrics['ledger_entries'] as int;
      }
      if (i == 4) return s.members.length;
      return null;
    }

    final roleColor = _roleColor(s.role);
    return Material(
      color: _rail,
      child: Container(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: _border)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SealMark(size: 32),
                  const SizedBox(height: 10),
                  Text(
                    'INVOICEFLOW\nSOVEREIGN',
                    style: TextStyle(
                      fontFamily: _display,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                      height: 0.92,
                      letterSpacing: 0.5,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'EVIDENCE CUSTODY',
                    style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Semantics(
                button: true,
                label:
                    'Switch workspace. Current workspace ${s.activeWorkspaceName}, role ${_roleLabel(s.role)}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(2),
                  onTap: s.busy
                      ? null
                      : () {
                          onCloseDrawer?.call();
                          _showWorkspaceSwitcher(context);
                        },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 9, 9, 9),
                    decoration: BoxDecoration(
                      color: _surface2,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: _border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'WORKSPACE',
                                style: TextStyle(
                                  fontFamily: _mono,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: _muted,
                                ),
                              ),
                            ),
                            Icon(Icons.unfold_more, size: 15, color: _muted),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.activeWorkspaceName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Tag(_roleLabel(s.role), color: roleColor),
                            if (s.workspaces.length > 1) ...[
                              const Spacer(),
                              Text(
                                '${s.workspaces.length} workspaces',
                                style: TextStyle(
                                  fontFamily: _mono,
                                  fontSize: 8,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Divider(color: _border, height: 1),
            const SizedBox(height: 8),
            for (var i = 0; i < tabs.length; i++)
              Semantics(
                button: true,
                excludeSemantics: true,
                selected: i == safeIndex,
                label: '${tabs[i].number} ${tabs[i].label}',
                child: InkWell(
                  onTap: () {
                    onCloseDrawer?.call();
                    setState(() => index = i);
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          width: 4,
                          color: i == safeIndex ? _amber : Colors.transparent,
                        ),
                      ),
                      gradient: i == safeIndex
                          ? LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                _amber.withValues(alpha: 0.15),
                                _amber.withValues(alpha: 0.0),
                              ],
                            )
                          : null,
                    ),
                    child: Row(
                      children: [
                        Text(
                          tabs[i].number,
                          style: TextStyle(
                            fontFamily: _mono,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: i == safeIndex ? _amber : _mutedDim,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tabs[i].label,
                            style: TextStyle(
                              color: i == safeIndex ? _text : _muted,
                              fontWeight: i == safeIndex
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        if (countFor(i) != null)
                          Text(
                            '${countFor(i)}',
                            style: TextStyle(
                              fontFamily: _mono,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: _muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: _border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                    ),
                  ),
                  if ((s.user?['email']?.toString() ?? '').isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      s.user!['email'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 8.5,
                        color: _muted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    _roleLabel(s.role).toUpperCase(),
                    style: TextStyle(
                      fontFamily: _mono,
                      color: roleColor,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Session active · 7 day expiry',
                    style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 8.5,
                      color: _muted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Hosted deployment · not air-gapped',
                    style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 8.5,
                      color: _amber,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: s.busy ? null : () => s.logout(),
                      icon: const Icon(Icons.logout, size: 14),
                      label: const Text('Sign out'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 10,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(
    BuildContext context,
    AppState s,
    String pageLabel,
    bool wide,
  ) {
    final ledger = s.metrics['ledger_entries'] ?? '—';
    final localAi = s.attestation?['local_ai_model'];
    final threshold = localAi is Map && localAi['threshold'] != null
        ? (localAi['threshold'] as num).toStringAsFixed(2)
        : '0.70';
    final pills = [
      _StatusPill('CHAIN #$ledger', _teal),
      _StatusPill('LOCAL AI $threshold', _muted),
      _StatusPill('EXTERNAL AI CALLS 0', _muted),
    ];

    if (!wide) {
      return Container(
        decoration: BoxDecoration(
          color: _bg,
          border: Border(bottom: BorderSide(color: _border)),
        ),
        child: Column(
          children: [
            SizedBox(
              height: 50,
              child: Row(
                children: [
                  Builder(
                    builder: (ctx) => IconButton(
                      tooltip: 'Open navigation',
                      icon: Icon(Icons.menu, color: _text, size: 20),
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      pageLabel,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: _display,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  if (s.busy)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _amber,
                        ),
                      ),
                    ),
                  _ThemeToggle(s),
                  IconButton(
                    tooltip: 'Refresh workspace',
                    onPressed: s.busy ? null : () => s.refreshAll(),
                    icon: Icon(Icons.refresh, color: _muted, size: 19),
                  ),
                ],
              ),
            ),
            Container(
              height: 32,
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: _border)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                child: Row(
                  children: [
                    for (final p in pills) ...[
                      p,
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: _bg,
        border: Border(bottom: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: InkWell(
              onTap: s.busy ? null : () => _showWorkspaceSwitcher(context),
              child: Tooltip(
                message: 'Switch workspace',
                child: Text(
                  s.activeWorkspaceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _body,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                    letterSpacing: 0.3,
                    color: _text,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 20, color: _border),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              '$pageLabel · evidence custody',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: _body,
                fontSize: 10.5,
                color: _muted,
              ),
            ),
          ),
          if (s.busy)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(
                width: 15,
                height: 15,
                child: CircularProgressIndicator(strokeWidth: 2, color: _amber),
              ),
            ),
          for (final p in pills) ...[
            p,
            const SizedBox(width: 8),
          ],
          _ThemeToggle(s),
          IconButton(
            tooltip: 'Refresh workspace',
            onPressed: s.busy ? null : () => s.refreshAll(),
            icon: Icon(Icons.refresh, color: _muted, size: 19),
          ),
        ],
      ),
    );
  }

  Future<void> _showWorkspaceSwitcher(BuildContext context) async {
    final s = widget.state;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        var working = false;
        String? failure;
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final currentId = s.workspace?['id'];
            Future<void> switchTo(int id) async {
              if (working || id == currentId) return;
              setDialogState(() {
                working = true;
                failure = null;
              });
              final ok = await s.switchWorkspace(id);
              if (!ctx.mounted) return;
              if (ok) {
                Navigator.pop(ctx);
                if (mounted) {
                  setState(() => index = 0);
                  showSnack(context, 'Switched to ${s.activeWorkspaceName}.');
                }
              } else {
                setDialogState(() {
                  working = false;
                  failure = s.error ?? 'Could not switch workspace.';
                });
              }
            }

            Future<void> openJoin() async {
              Navigator.pop(ctx);
              await Future<void>.delayed(Duration.zero);
              if (mounted && context.mounted) {
                await _showJoinInviteDialog(context);
              }
            }

            return AlertDialog(
              backgroundColor: _surface,
              title: const Text('Workspaces'),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (failure != null) ...[
                      _InlineError(message: failure!),
                      const SizedBox(height: 10),
                    ],
                    if (s.workspaces.isEmpty)
                      Text(
                        'No workspaces are available for this account.',
                        style: TextStyle(color: _muted, fontSize: 12.5),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 280),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              for (final w in s.workspaces)
                                _WorkspaceRow(
                                  workspace: w,
                                  active: w['id'] == currentId,
                                  enabled: !working,
                                  onTap: () {
                                    final id = w['id'];
                                    if (id is int) switchTo(id);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Divider(color: _border, height: 1),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: working ? null : openJoin,
                        icon: const Icon(Icons.group_add_outlined, size: 16),
                        label: const Text('Join a workspace with invite code'),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: working ? null : () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showJoinInviteDialog(BuildContext context) async {
    final ctrl = TextEditingController();
    var working = false;
    String? failure;
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            Future<void> submit() async {
              if (working) return;
              final code = ctrl.text.trim();
              if (code.isEmpty) {
                setDialogState(() => failure = 'Enter an invite code.');
                return;
              }
              setDialogState(() {
                working = true;
                failure = null;
              });
              final ok = await widget.state.redeemInvite(code);
              if (!ctx.mounted) return;
              if (ok) {
                Navigator.pop(ctx);
                if (mounted) {
                  setState(() => index = 0);
                  showSnack(
                    context,
                    'Joined ${widget.state.activeWorkspaceName}.',
                  );
                }
              } else {
                setDialogState(() {
                  working = false;
                  failure =
                      widget.state.error ??
                      'Could not redeem that invite code.';
                });
              }
            }

            return AlertDialog(
              backgroundColor: _surface,
              title: const Text('Join a workspace'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enter the single-use invite code from a workspace Manager. Codes expire after 7 days.',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (failure != null) ...[
                      _InlineError(message: failure!),
                      const SizedBox(height: 10),
                    ],
                    const _FieldLabel('INVITE CODE'),
                    Semantics(
                      label: 'Invite code',
                      child: TextField(
                        controller: ctrl,
                        enabled: !working,
                        autofocus: true,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => submit(),
                        style: const TextStyle(fontFamily: _mono, fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Paste invite code',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: working ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: working ? null : submit,
                  child: Text(working ? 'Joining…' : 'Join workspace'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _openInvoice(int id) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InvoiceDetailScreen(state: widget.state, invoiceId: id),
      ),
    );
    if (mounted) await widget.state.refreshAll();
  }
}

class _WorkspaceRow extends StatelessWidget {
  final Map<String, dynamic> workspace;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;
  const _WorkspaceRow({
    required this.workspace,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = workspace['name']?.toString() ?? 'Workspace';
    final role = workspace['role']?.toString();
    final color = _roleColor(role);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Semantics(
        button: true,
        selected: active,
        label: '$name, ${_roleLabel(role)}${active ? ', active' : ''}',
        child: Material(
          color: active ? _amber.withValues(alpha: 0.06) : _surface2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
            side: BorderSide(color: active ? _amber : _border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            customBorder: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Row(
                children: [
                  Icon(
                    active
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 16,
                    color: active ? _amber : _muted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Tag(_roleLabel(role), color: color),
                      ],
                    ),
                  ),
                  if (active)
                    Text(
                      'ACTIVE',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: _amber,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _roleLabel(String? role) => switch (role) {
  'manager' => 'Finance Manager',
  'auditor' => 'Auditor',
  'operator' => 'Operator',
  _ => 'Member',
};

Color _roleColor(String? role) => switch (role) {
  'manager' => _amber,
  'auditor' => _violet,
  'operator' => _teal,
  _ => _muted,
};

class _NavTab {
  final String number;
  final String label;
  const _NavTab(this.number, this.label);
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusPill(this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: _mono,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard
// ---------------------------------------------------------------------------
class DashboardScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<int> onOpenTab;
  final ValueChanged<int> onOpenInvoice;
  const DashboardScreen({
    super.key,
    required this.state,
    required this.onOpenTab,
    required this.onOpenInvoice,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _pageSize = 8;
  int _page = 0;

  AppState get state => widget.state;
  ValueChanged<int> get onOpenTab => widget.onOpenTab;
  ValueChanged<int> get onOpenInvoice => widget.onOpenInvoice;

  @override
  Widget build(BuildContext context) {
    final m = state.metrics;
    final invoices = state.invoices;
    final needs = invoices.where((i) => i['status'] == 'needs_review').toList();
    final awaiting = invoices
        .where((i) => i['status'] == 'awaiting_approval')
        .toList();
    final pageCount = invoices.isEmpty
        ? 1
        : (invoices.length + _pageSize - 1) ~/ _pageSize;
    final page = _page >= pageCount ? pageCount - 1 : _page;
    if (_page != page) _page = page;
    final start = page * _pageSize;
    final recent = invoices.skip(start).take(_pageSize).toList();
    final bankDrift = invoices
        .where((i) => _issueTokens(i).contains('bank_detail_drift'))
        .length;
    final semantic = _semanticSignal(invoices);
    final total = m['total_invoices'] ?? invoices.length;
    final ledger = state.attestation?['ledger'];
    final ledgerHead = ledger is Map
        ? ledger['head_entry_hash']?.toString()
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final narrow = c.maxWidth < 680;
            final title = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Evidence intake',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: c.maxWidth < 560 ? 37 : 47,
                  ),
                ),
                const SizedBox(height: 7),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 730),
                  child: Text(
                    'Every invoice enters as sealed evidence. Rules, the local distilled screen, and human actions lock to the chain.',
                    style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
                  ),
                ),
              ],
            );
            final action = FilledButton.icon(
              onPressed: () => onOpenTab(1),
              icon: const Icon(Icons.add, size: 17),
              label: const Text('INGEST NEW EVIDENCE'),
            );
            if (narrow) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, const SizedBox(height: 12), action],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: title),
                const SizedBox(width: 16),
                action,
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 1040 ? 4 : 2;
            final cards = [
              _CustodyStat(
                'SEALED CASES',
                '$total',
                'portfolio ${money((m['total_amount_cents'] ?? 0) as int)} · auto-approved ${m['auto_approved'] ?? 0}',
                _teal,
              ),
              _CustodyStat(
                'OPEN HOLDS',
                '${m['needs_review'] ?? needs.length}',
                'high-severity blocks · semantic ${semantic.count}',
                _amber,
              ),
              _CustodyStat(
                'BANK DRIFT',
                '$bankDrift',
                'established vendors · locked baseline',
                _red,
              ),
              _CustodyStat(
                'LEDGER ENTRIES',
                '${m['ledger_entries'] ?? '—'}',
                'SHA-256 chain · ${awaiting.length} awaiting approval',
                _teal,
              ),
            ];
            final w = (c.maxWidth - (cols - 1) * 10) / cols;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final card in cards) SizedBox(width: w, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 1000;
            final register = _evidenceRegister(
              context,
              recent,
              invoices.length,
              ledgerHead,
              page,
              pageCount,
              start,
            );
            final right = Column(
              children: [
                _semanticSealCard(context, semantic, state.attestation),
                const SizedBox(height: 14),
                _custodyEventsCard(context, state.auditEntries, ledgerHead),
              ],
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 155, child: register),
                  const SizedBox(width: 14),
                  Expanded(flex: 100, child: right),
                ],
              );
            }
            return Column(
              children: [register, const SizedBox(height: 14), right],
            );
          },
        ),
        const SizedBox(height: 22),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 920;
            final queues = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _QueueList(
                  title: 'Needs review',
                  subtitle:
                      'Deterministic holds — manager waiver, baseline verify, or reject',
                  items: needs,
                  color: _amber,
                  onOpenInvoice: onOpenInvoice,
                ),
                const SizedBox(height: 14),
                _QueueList(
                  title: 'Awaiting approval',
                  subtitle: 'Routed by tiered amount / new-vendor rules',
                  items: awaiting,
                  color: _violet,
                  onOpenInvoice: onOpenInvoice,
                ),
              ],
            );
            final side = Column(
              children: [
                AttestationCard(state.attestation),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.timeline, color: _teal, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Custody controls',
                            style: TextStyle(
                              fontFamily: _display,
                              fontWeight: FontWeight.w700,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _bullet(
                        'No third-party AI processor receives invoice data — deterministic rules plus a local distilled CPU screen; zero external AI calls.',
                      ),
                      _bullet(
                        'Bank-account changes on an established vendor block payment even below the auto-approval threshold.',
                      ),
                      _bullet(
                        'Deterministic patterns and local semantic screening catch hidden and paraphrased instruction-override attempts.',
                      ),
                      _bullet(
                        'The audit ledger is hash-chained; checkpoints and exports are signed with Ed25519 + ML-DSA-65 and verify offline.',
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => onOpenTab(2),
                        icon: const Icon(Icons.arrow_forward, size: 15),
                        label: const Text('Open approval queue'),
                      ),
                    ],
                  ),
                ),
              ],
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 11, child: queues),
                      const SizedBox(width: 16),
                      Expanded(flex: 10, child: side),
                    ],
                  )
                : Column(children: [queues, const SizedBox(height: 14), side]);
          },
        ),
      ],
    );
  }

  Widget _evidenceRegister(
    BuildContext context,
    List<Map<String, dynamic>> recent,
    int total,
    String? ledgerHead,
    int page,
    int pageCount,
    int start,
  ) {
    final isCompact = MediaQuery.of(context).size.width < 700;
    Widget row(Map<String, dynamic> inv, int idx) {
      final tokens = _issueTokens(inv);
      final reason = _issueReason(inv);
      final active = idx == 0;
      final amount = amountLabel(inv);
      if (isCompact) {
        return InkWell(
          onTap: () => onOpenInvoice(inv['id'] as int),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
            decoration: BoxDecoration(
              color: active ? _amber.withValues(alpha: 0.055) : null,
              border: Border(
                left: BorderSide(
                  width: 4,
                  color: active ? _amber : Colors.transparent,
                ),
                bottom: BorderSide(color: _border),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '#${inv['id']} · ${inv['po_number'] ?? '—'}',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 9.5,
                        color: _muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      amount,
                      style: const TextStyle(
                        fontFamily: _mono,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          if (reason.isNotEmpty)
                            Text(
                              reason,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: _muted, fontSize: 10),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusChip(inv['status']?.toString()),
                  ],
                ),
                if (tokens.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final t in tokens.take(2))
                        Tag(t, color: _ruleColor(t)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      }
      return InkWell(
        onTap: () => onOpenInvoice(inv['id'] as int),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: active ? _amber.withValues(alpha: 0.055) : null,
            border: Border(
              left: BorderSide(
                width: 4,
                color: active ? _amber : Colors.transparent,
              ),
              bottom: BorderSide(color: _border),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${inv['id']}',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                        color: _text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${inv['po_number'] ?? '—'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 8.5,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 27,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoiceTitle(inv),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                    Text(
                      vendorTitle(inv),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 9.5, color: _muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 30,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tokens.isEmpty)
                      Text(
                        'controls passed',
                        style: TextStyle(
                          fontFamily: _mono,
                          fontSize: 9.5,
                          color: _teal,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          for (final t in tokens.take(2))
                            Tag(t, color: _ruleColor(t)),
                        ],
                      ),
                    if (reason.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        reason,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: _mono,
                          fontSize: 8.5,
                          color: _muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 30,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: StatusChip(inv['status']?.toString()),
                ),
              ),
              Expanded(
                flex: 15,
                child: Text(
                  amount,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: _mono,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: _border)),
            ),
            child: Row(
              children: [
                Text(
                  'EVIDENCE REGISTER',
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: _text,
                  ),
                ),
                const Spacer(),
                Text(
                  'newest custody first',
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 9,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
          if (!isCompact)
            Container(
              color: _tableHead,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: const Row(
                children: [
                  Expanded(flex: 18, child: _TableHead('CASE / PO')),
                  Expanded(flex: 27, child: _TableHead('INVOICE / VENDOR')),
                  Expanded(flex: 30, child: _TableHead('CONTROL FIRED')),
                  Expanded(flex: 30, child: _TableHead('STATE')),
                  Expanded(
                    flex: 15,
                    child: _TableHead('AMOUNT', align: TextAlign.right),
                  ),
                ],
              ),
            ),
          if (recent.isEmpty)
            Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'No invoices yet. Ingest a document to open the first record.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
            )
          else
            for (var i = 0; i < recent.length; i++) row(recent[i], i),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: _border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 5,
                  children: [
                    Text(
                      total == 0
                          ? 'No sealed rows yet'
                          : 'Showing ${start + 1}–${start + recent.length} of $total · sealed rows keep their column position',
                      style: TextStyle(color: _muted, fontSize: 9.5),
                    ),
                    Text(
                      'ledger_head ${shortHash(ledgerHead)}',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 9,
                        color: _teal,
                      ),
                    ),
                  ],
                ),
                if (pageCount > 1) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: page > 0
                            ? () => setState(() => _page = page - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left, size: 16),
                        label: const Text('Previous'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(44, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Page ${page + 1} of $pageCount',
                          style: TextStyle(
                            fontFamily: _mono,
                            fontSize: 9.5,
                            color: _muted,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: page < pageCount - 1
                            ? () => setState(() => _page = page + 1)
                            : null,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(44, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          textStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Next'),
                            SizedBox(width: 4),
                            Icon(Icons.chevron_right, size: 16),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _semanticSealCard(
    BuildContext context,
    _SemanticSignal semantic,
    Map<String, dynamic>? attestation,
  ) {
    final localAi = attestation?['local_ai_model'];
    final lai = localAi is Map ? Map<String, dynamic>.from(localAi) : null;
    final threshold = lai?['threshold'] is num
        ? (lai!['threshold'] as num).toStringAsFixed(2)
        : '0.70';
    final modelId = lai?['model_id']?.toString() ?? 'SemanticGuard-Distil-v1';
    final params = lai?['parameters']?.toString() ?? '262,242';
    final probability = semantic.probability;
    final widthFactor = probability == null
        ? 0.02
        : probability.clamp(0.02, 1.0);
    return AppCard(
      padding: EdgeInsets.zero,
      color: _surface,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 24, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'SEAL · LOCAL SEMANTIC SCREEN',
                        style: TextStyle(
                          fontFamily: _mono,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                          color: _muted,
                        ),
                      ),
                    ),
                    if (semantic.invoiceNumber != null)
                      Tag(semantic.invoiceNumber!, color: _amber),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      probability == null
                          ? '—'
                          : probability.toStringAsFixed(3),
                      style: TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w800,
                        fontSize: 46,
                        height: 0.9,
                        color: _amber,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 3),
                        child: Text(
                          'attack probability · threshold from attestation',
                          style: TextStyle(
                            fontFamily: _mono,
                            fontSize: 9.5,
                            color: _muted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'threshold $threshold',
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 9,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 11),
                Container(
                  height: 7,
                  decoration: BoxDecoration(
                    color: _track,
                    border: Border.all(color: _border),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: widthFactor.toDouble(),
                    child: Container(color: _amber),
                  ),
                ),
                const SizedBox(height: 9),
                _MetaLine('model', modelId),
                _MetaLine('params', '$params · int8 · pure Dart CPU'),
                _MetaLine(
                  'signals',
                  semantic.signals.isEmpty ? '—' : semantic.signals.join(' · '),
                ),
                _MetaLine('external AI calls', '0', valueColor: _teal),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: _TamperBand(width: 8, amber: _amber, gap: _sealGap),
          ),
        ],
      ),
    );
  }

  Widget _custodyEventsCard(
    BuildContext context,
    List<Map<String, dynamic>> entries,
    String? ledgerHead,
  ) {
    final sorted = List<Map<String, dynamic>>.from(entries)
      ..sort(
        (a, b) => ((a['seq'] as num?) ?? 0).compareTo((b['seq'] as num?) ?? 0),
      );
    final latest = sorted.reversed.take(3).toList();
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CHAIN OF CUSTODY',
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: _muted,
                  ),
                ),
              ),
              Text(
                '${entries.length} entries',
                style: TextStyle(
                  fontFamily: _mono,
                  fontSize: 8.5,
                  color: _muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          if (latest.isEmpty)
            Text(
              'No audit entries loaded.',
              style: TextStyle(color: _muted, fontSize: 11.5),
            )
          else
            for (final e in latest) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: _border)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 64,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#${e['seq']}',
                            style: TextStyle(
                              fontFamily: _mono,
                              fontWeight: FontWeight.w700,
                              fontSize: 9.5,
                              color: _text,
                            ),
                          ),
                          Text(
                            _timeOnly(e['created_at']?.toString()),
                            style: TextStyle(
                              fontFamily: _mono,
                              fontSize: 8.5,
                              color: _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e['action']?.toString() ?? '—',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            e['reasoning']?.toString() ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _muted,
                              fontSize: 9.5,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${e['actor'] ?? '—'} · conf ${(e['confidence'] is num) ? (e['confidence'] as num).toStringAsFixed(2) : e['confidence'] ?? '—'}',
                            style: TextStyle(
                              fontFamily: _mono,
                              fontSize: 8,
                              color: _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          const SizedBox(height: 9),
          Row(
            children: [
              Text(
                'HEAD HASH',
                style: TextStyle(
                  fontFamily: _mono,
                  fontSize: 8.5,
                  color: _muted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shortHash(ledgerHead),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 9,
                    color: _teal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _issueTokens(Map<String, dynamic> inv) {
    final issues = inv['issues'] as List? ?? const [];
    return issues
        .map((e) {
          final m = e as Map;
          return (m['rule_fired'] ?? m['ruleFired'] ?? m['check'] ?? '')
              .toString();
        })
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _issueReason(Map<String, dynamic> inv) {
    final issues = inv['issues'] as List? ?? const [];
    if (issues.isEmpty) return '';
    final m = issues.first as Map;
    return (m['reason'] ?? m['reasoning'] ?? '').toString().split('\n').first;
  }

  _SemanticSignal _semanticSignal(List<Map<String, dynamic>> invoices) {
    var count = 0;
    double? probability;
    String? invoiceNumber;
    List<String> signals = const [];
    for (final inv in invoices) {
      final issues = inv['issues'] as List? ?? const [];
      for (final raw in issues) {
        final issue = raw as Map;
        final token = (issue['rule_fired'] ?? issue['ruleFired'] ?? '')
            .toString();
        if (token != 'semantic_injection_check') continue;
        count++;
        final reason = (issue['reason'] ?? issue['reasoning'] ?? '').toString();
        final pm = RegExp(r'p=([0-9.]+)').firstMatch(reason);
        final parsed = pm == null ? null : double.tryParse(pm.group(1)!);
        if (parsed != null && (probability == null || parsed > probability)) {
          probability = parsed;
          invoiceNumber = invoiceTitle(inv);
          final sm = RegExp(r'Signals:\s*([^.]*)').firstMatch(reason);
          signals = sm == null
              ? const []
              : sm
                    .group(1)!
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
        }
      }
    }
    return _SemanticSignal(
      count: count,
      probability: probability,
      invoiceNumber: invoiceNumber,
      signals: signals,
    );
  }

  Color _ruleColor(String token) {
    if (token == 'auto_approve' ||
        token == 'po_match' ||
        token == 'line_items_match') {
      return _teal;
    }
    if (token == 'new_vendor_verification' || token == 'new_vendor') {
      return _violet;
    }
    if (token == 'prompt_injection_check' ||
        token == 'semantic_injection_check') {
      return _red;
    }
    if (token.contains('drift') ||
        token.contains('injection') ||
        token.contains('duplicate') ||
        token.contains('mismatch')) {
      return _red;
    }
    if (token.contains('review') ||
        token.contains('unavailable') ||
        token.contains('verification')) {
      return _amber;
    }
    return _muted;
  }

  Widget _bullet(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 4,
          height: 4,
          margin: const EdgeInsets.only(top: 6),
          color: _teal,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: _muted, fontSize: 11.5, height: 1.45),
          ),
        ),
      ],
    ),
  );
}

class _SemanticSignal {
  final int count;
  final double? probability;
  final String? invoiceNumber;
  final List<String> signals;
  const _SemanticSignal({
    required this.count,
    required this.probability,
    required this.invoiceNumber,
    required this.signals,
  });
}

class _TableHead extends StatelessWidget {
  final String text;
  final TextAlign align;
  const _TableHead(this.text, {this.align = TextAlign.left});
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    style: TextStyle(
      fontFamily: _mono,
      fontSize: 8.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.7,
      color: _muted,
    ),
  );
}

class _MetaLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _MetaLine(this.label, this.value, {this.valueColor});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 104,
          child: Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: _mono,
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: _muted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: _mono,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: valueColor ?? _text,
            ),
          ),
        ),
      ],
    ),
  );
}

class _TamperBand extends StatelessWidget {
  final double width;
  final Color amber;
  final Color gap;
  const _TamperBand({
    this.width = 8,
    required this.amber,
    required this.gap,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: double.infinity,
    child: CustomPaint(painter: _TamperBandPainter(amber, gap)),
  );
}

class _TamperBandPainter extends CustomPainter {
  final Color amber;
  final Color gap;
  const _TamperBandPainter(this.amber, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    var y = 0.0;
    var isAmber = true;
    while (y < size.height) {
      paint.color = isAmber ? amber : gap;
      final h = isAmber ? 12.0 : 10.0;
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, h), paint);
      y += h;
      isAmber = !isAmber;
    }
  }

  @override
  bool shouldRepaint(covariant _TamperBandPainter oldDelegate) =>
      oldDelegate.amber != amber || oldDelegate.gap != gap;
}

class _CustodyStat extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final Color color;
  const _CustodyStat(this.label, this.value, this.caption, this.color);
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4,
            child: Container(color: color),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 11, 13, 11),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 74),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: _muted,
                      fontFamily: _mono,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: _display,
                      fontSize: 31,
                      height: 0.9,
                      fontWeight: FontWeight.w800,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 9.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueList extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Map<String, dynamic>> items;
  final Color color;
  final ValueChanged<int> onOpenInvoice;
  const _QueueList({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.color,
    required this.onOpenInvoice,
  });
  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 4, height: 38, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w700,
                        fontSize: 21,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: _muted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Tag('${items.length}', color: color),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Queue empty.',
                style: TextStyle(color: _muted, fontSize: 12.5),
              ),
            )
          else
            for (final inv in items)
              InkWell(
                borderRadius: BorderRadius.circular(2),
                onTap: () => onOpenInvoice(inv['id'] as int),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 7,
                    horizontal: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _queueReason(inv),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _muted,
                                fontFamily: _mono,
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        amountLabel(inv),
                        style: const TextStyle(
                          fontFamily: _mono,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: _muted, size: 17),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  String _queueReason(Map<String, dynamic> inv) {
    final issues = inv['issues'] as List? ?? const [];
    final tokens = issues
        .map((e) {
          final m = e as Map;
          return (m['rule_fired'] ?? m['ruleFired'] ?? m['check'] ?? '')
              .toString();
        })
        .where((e) => e.isNotEmpty)
        .toList();
    if (tokens.isNotEmpty) return tokens.join(' · ');
    final req = inv['approval_request'];
    if (req is Map) return approvalRouteLabel(Map<String, dynamic>.from(req));
    return inv['status'].toString();
  }
}

// ---------------------------------------------------------------------------
// Ingest
// ---------------------------------------------------------------------------
String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

class IngestScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<int> onOpenInvoice;
  const IngestScreen({
    super.key,
    required this.state,
    required this.onOpenInvoice,
  });
  @override
  State<IngestScreen> createState() => _IngestScreenState();
}

class _IngestScreenState extends State<IngestScreen> {
  static const _allowedExtensions = [
    'pdf',
    'json',
    'txt',
    'png',
    'jpg',
    'jpeg',
  ];

  final _fileName = TextEditingController(text: 'pasted_invoice.txt');
  final _content = TextEditingController();

  String? _pickedName;
  int _pickedSize = 0;
  Uint8List? _pickedBytes;
  String _pickedExt = '';
  bool _busy = false;
  String? _error;
  String? _status;
  bool _showPaste = false;
  bool _dragActive = false;

  late final web.EventListener _dragoverListener;
  late final web.EventListener _dragleaveListener;
  late final web.EventListener _dropListener;
  late final web.EventListener _dragendListener;

  @override
  void initState() {
    super.initState();
    _dragoverListener = ((web.Event event) {
      event.preventDefault();
      if (!_dragActive && mounted) setState(() => _dragActive = true);
    }).toJS;
    _dragendListener = ((web.Event event) {
      if (_dragActive && mounted) setState(() => _dragActive = false);
    }).toJS;
    _dragleaveListener = ((web.Event event) {
      final drag = event as web.DragEvent;
      final out =
          drag.clientX <= 0 ||
          drag.clientY <= 0 ||
          drag.clientX >= web.window.innerWidth ||
          drag.clientY >= web.window.innerHeight;
      if (out && _dragActive && mounted) {
        setState(() => _dragActive = false);
      }
    }).toJS;
    _dropListener = ((web.Event event) {
      final drag = event as web.DragEvent;
      final files = drag.dataTransfer?.files;
      if (files == null || files.length == 0) return;
      event.preventDefault();
      if (_dragActive && mounted) setState(() => _dragActive = false);
      final file = files.item(0);
      if (file != null) _readWebFile(file);
    }).toJS;
    web.document.addEventListener('dragover', _dragoverListener, true.toJS);
    web.document.addEventListener('dragleave', _dragleaveListener, true.toJS);
    web.document.addEventListener('dragend', _dragendListener, true.toJS);
    web.document.addEventListener('drop', _dropListener, true.toJS);
  }

  @override
  void dispose() {
    web.document.removeEventListener('dragover', _dragoverListener, true.toJS);
    web.document.removeEventListener(
      'dragleave',
      _dragleaveListener,
      true.toJS,
    );
    web.document.removeEventListener('dragend', _dragendListener, true.toJS);
    web.document.removeEventListener('drop', _dropListener, true.toJS);
    _fileName.dispose();
    _content.dispose();
    super.dispose();
  }

  void _readWebFile(web.File file) {
    final reader = web.FileReader();
    late final web.EventListener onLoad;
    onLoad = ((web.Event _) {
      reader.removeEventListener('loadend', onLoad);
      final buffer = (reader.result as JSArrayBuffer?)?.toDart;
      if (!mounted) return;
      if (buffer == null) {
        setState(
          () => _error = 'The dropped file could not be read by the browser.',
        );
        return;
      }
      _setPickedFile(file.name, buffer.asUint8List());
    }).toJS;
    reader.addEventListener('loadend', onLoad);
    reader.readAsArrayBuffer(file);
  }

  Future<void> _pickFile() async {
    if (_busy) return;
    try {
      final file = await FilePicker.pickFile(
        dialogTitle: 'Choose an invoice document',
        type: FileType.custom,
        allowedExtensions: _allowedExtensions,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      _setPickedFile(file.name, bytes);
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error =
            'Could not open the file picker. ${widget.state.cleanError(e)}',
      );
    }
  }

  void _setPickedFile(String name, Uint8List bytes) {
    final lower = name.toLowerCase();
    final dot = lower.lastIndexOf('.');
    final ext = dot >= 0 ? lower.substring(dot + 1) : '';
    if (!_allowedExtensions.contains(ext)) {
      setState(() {
        _error =
            'Unsupported file type${ext.isEmpty ? '' : ' ".$ext"'} — upload a PDF, PNG/JPG image, JSON, or TXT file.';
        _pickedName = null;
        _pickedExt = '';
        _pickedSize = 0;
        _pickedBytes = null;
        _status = null;
      });
      return;
    }
    if (bytes.isEmpty) {
      setState(() {
        _error = 'The selected file is empty.';
        _pickedName = null;
        _pickedExt = '';
        _pickedSize = 0;
        _pickedBytes = null;
        _status = null;
      });
      return;
    }
    setState(() {
      _pickedName = name;
      _pickedExt = ext;
      _pickedSize = bytes.length;
      _pickedBytes = bytes;
      _error = null;
      _status = null;
    });
  }

  void _clearPicked() {
    if (_busy) return;
    setState(() {
      _pickedName = null;
      _pickedExt = '';
      _pickedSize = 0;
      _pickedBytes = null;
      _error = null;
      _status = null;
    });
  }

  int? _detailInvoiceId(Map<String, dynamic> detail) {
    final inv = detail['invoice'];
    if (inv is Map) {
      final id = inv['id'];
      if (id is int) return id;
      if (id is num) return id.toInt();
    }
    return null;
  }

  Future<void> _openResult(Map<String, dynamic> detail) async {
    final invId = _detailInvoiceId(detail);
    if (invId != null) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              InvoiceDetailScreen(state: widget.state, invoiceId: invId),
        ),
      );
    }
    if (mounted) {
      setState(() {
        _pickedName = null;
        _pickedExt = '';
        _pickedSize = 0;
        _pickedBytes = null;
        _status = null;
      });
      await widget.state.refreshAll();
    }
  }

  Future<void> _submitFile() async {
    if (_busy) return;
    final bytes = _pickedBytes;
    final name = _pickedName;
    if (bytes == null || name == null) {
      setState(() => _error = 'Choose a document file before ingesting.');
      return;
    }
    final ocr = _pickedExt != 'json' && _pickedExt != 'txt';
    setState(() {
      _busy = true;
      _error = null;
      _status = ocr
          ? 'Reading $_pickedExt with local browser OCR…'
          : 'Uploading document for deterministic parsing…';
    });
    final detail = await widget.state.uploadDocument(
      fileName: name,
      bytes: bytes,
    );
    if (!mounted) return;
    if (detail == null) {
      setState(() {
        _busy = false;
        _status = null;
        _error = widget.state.error ?? 'The document could not be ingested.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _status = 'Evidence sealed. Opening the invoice record…';
    });
    await _openResult(detail);
  }

  Future<void> _submitPaste() async {
    if (_busy) return;
    if (_content.text.trim().isEmpty) {
      setState(
        () => _error = 'Paste JSON or plain-text content before ingesting.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _status = 'Uploading pasted content for deterministic parsing…';
    });
    final detail = await widget.state.uploadText(_fileName.text, _content.text);
    if (!mounted) return;
    if (detail == null) {
      setState(() {
        _busy = false;
        _status = null;
        _error =
            widget.state.error ?? 'The pasted content could not be ingested.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _status = 'Evidence sealed. Opening the invoice record…';
    });
    await _openResult(detail);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final canIngest = s.isManager || s.isOperator;
    final busy = _busy || s.busy;
    final uploadCard = AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.upload_file_outlined,
                          color: _violet,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Upload a document',
                          style: TextStyle(
                            fontFamily: _display,
                            fontWeight: FontWeight.w700,
                            fontSize: 23,
                          ),
                        ),
                      ],
                    ),
                    Tag('PDF · PNG · JPG · JSON · TXT', color: _violet),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Choose a file or drop it here. JSON and TXT are parsed deterministically; PDFs and images are read in your browser with the local OCR helper before the server runs its local controls. No external AI call is made.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
                ),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!canIngest) ...[
                  _InlineNotice(
                    'Your Auditor role is read-only. An Operator or Finance Manager can ingest documents into this workspace.',
                    color: _violet,
                  ),
                  const SizedBox(height: 12),
                ],
                if (_error != null) ...[
                  _InlineError(
                    message: _error!,
                    onDismiss: () => setState(() => _error = null),
                  ),
                  const SizedBox(height: 12),
                ],
                _Dropzone(
                  enabled: canIngest && !busy,
                  dragActive: _dragActive,
                  onBrowse: _pickFile,
                ),
                if (_pickedName != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                    decoration: BoxDecoration(
                      color: _surface2,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: _teal.withValues(alpha: 0.55)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          color: _teal,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _pickedName!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_pickedExt.toUpperCase()} · ${_formatBytes(_pickedSize)} · ${_pickedExt == 'json' || _pickedExt == 'txt' ? 'server deterministic parse' : 'local browser OCR → server'}',
                                style: TextStyle(
                                  fontFamily: _mono,
                                  fontSize: 9,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: busy ? null : _pickFile,
                          child: const Text('Replace'),
                        ),
                        IconButton(
                          tooltip: 'Remove selected file',
                          onPressed: busy ? null : _clearPicked,
                          icon: Icon(Icons.close, size: 16, color: _muted),
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(6),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_status != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (busy)
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _amber,
                          ),
                        ),
                      if (busy) const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _status!,
                          style: TextStyle(color: _muted, fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: canIngest && !busy && _pickedName != null
                          ? _submitFile
                          : null,
                      icon: const Icon(Icons.verified_outlined, size: 17),
                      label: Text(
                        _busy
                            ? (_pickedExt == 'json' || _pickedExt == 'txt'
                                  ? 'Ingesting…'
                                  : 'Reading & ingesting…')
                            : 'Ingest document',
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Fail-closed on unreadable text',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 9,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Divider(color: _border, height: 1),
                const SizedBox(height: 4),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              _showPaste = !_showPaste;
                              _error = null;
                            }),
                      icon: Icon(
                        _showPaste ? Icons.expand_less : Icons.expand_more,
                        size: 17,
                      ),
                      label: const Text('Paste text instead (fallback)'),
                    ),
                  ],
                ),
                if (_showPaste) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Use only when you already have structured JSON or plain text. Paste is parsed server-side; binary PDFs and images must go through the file upload path.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _fileName,
                    enabled: canIngest && !busy,
                    decoration: const InputDecoration(
                      labelText: 'File name',
                      hintText: 'invoice.txt',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _content,
                    enabled: canIngest && !busy,
                    maxLines: 8,
                    style: const TextStyle(fontFamily: _mono, fontSize: 12),
                    decoration: const InputDecoration(
                      labelText: 'Document content (JSON or plain text)',
                      hintText:
                          '{\n  "vendor_name": "Acme",\n  "invoice_number": "INV-1",\n  "amount": "240.00",\n  "po_number": "PO-1001",\n  "line_items": [...]\n}',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: canIngest && !busy ? _submitPaste : null,
                    icon: const Icon(Icons.play_arrow, size: 17),
                    label: const Text('Ingest pasted text'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    final guidance = _IngestGuidanceCard(canIngest: canIngest);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Ingest evidence',
          subtitle:
              'Each document runs through the deterministic controls and local semantic screen, then appends to the hash-chained ledger.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 980;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 12, child: uploadCard),
                  const SizedBox(width: 16),
                  Expanded(flex: 7, child: guidance),
                ],
              );
            }
            return Column(
              children: [
                uploadCard,
                const SizedBox(height: 16),
                guidance,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Dropzone extends StatelessWidget {
  final bool enabled;
  final bool dragActive;
  final VoidCallback onBrowse;
  const _Dropzone({
    required this.enabled,
    required this.dragActive,
    required this.onBrowse,
  });

  @override
  Widget build(BuildContext context) {
    final border = dragActive ? _amber : _border;
    final bg = dragActive
        ? _amber.withValues(alpha: 0.09)
        : _surface2.withValues(alpha: 0.6);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(2),
      side: BorderSide(color: border, width: dragActive ? 1.5 : 1),
    );
    return SizedBox(
      width: double.infinity,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: 'Choose or drop an invoice document',
        child: Material(
          color: bg,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onBrowse : null,
            customBorder: shape,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              child: Column(
                children: [
                  Icon(
                    dragActive
                        ? Icons.file_download_outlined
                        : Icons.cloud_upload_outlined,
                    color: dragActive ? _amber : _violet,
                    size: 34,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    dragActive
                        ? 'Drop to select this document'
                        : 'Drop a document here, or browse',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'PDF, PNG, JPG, JSON or TXT. One file at a time.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: enabled ? onBrowse : null,
                    icon: const Icon(Icons.folder_open_outlined, size: 16),
                    label: const Text('Choose file'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IngestGuidanceCard extends StatelessWidget {
  final bool canIngest;
  const _IngestGuidanceCard({required this.canIngest});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_tree_outlined, color: _teal, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'What happens on ingest',
                  style: TextStyle(
                    fontFamily: _display,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _GuidanceStep(
            number: '01',
            title: 'Read locally',
            body:
                'JSON and TXT are parsed deterministically. PDFs and images are read in your browser by the local OCR helper; encrypted or unreadable files fail closed.',
          ),
          const _GuidanceStep(
            number: '02',
            title: 'Screen with local controls',
            body:
                'Deterministic rules and the local distilled CPU semantic screen evaluate the invoice. External AI calls stay at zero.',
          ),
          const _GuidanceStep(
            number: '03',
            title: 'Seal into custody',
            body:
                'Every outcome is appended to the SHA-256 hash chain and signed checkpoints are issued for offline verification.',
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
            decoration: BoxDecoration(
              color: _surface2,
              borderRadius: BorderRadius.circular(2),
              border: Border(left: BorderSide(color: _amber, width: 3)),
            ),
            child: Text(
              canIngest
                  ? 'Holds explain the rule token that fired and keep prior evidence intact. A Manager can waive most holds with a recorded reason; some rules remain blocking.'
                  : 'Auditor access is read-only in this workspace. Switch to a workspace where you are an Operator or Manager, or ask a Manager to ingest.',
              style: TextStyle(color: _muted, fontSize: 11.5, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuidanceStep extends StatelessWidget {
  final String number;
  final String title;
  final String body;
  const _GuidanceStep({
    required this.number,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: TextStyle(
              fontFamily: _mono,
              fontWeight: FontWeight.w700,
              fontSize: 9.5,
              color: _teal,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.42),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Approval queue
// ---------------------------------------------------------------------------
class QueueScreen extends StatelessWidget {
  final AppState state;
  final ValueChanged<int> onOpenInvoice;
  const QueueScreen({
    super.key,
    required this.state,
    required this.onOpenInvoice,
  });

  @override
  Widget build(BuildContext context) {
    final awaiting = state.invoices
        .where((i) => i['status'] == 'awaiting_approval')
        .toList();
    final needs = state.invoices
        .where((i) => i['status'] == 'needs_review')
        .toList();
    final manager = state.isManager;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'Approval & exception queue',
          subtitle: manager
              ? 'Finance Manager: approve or reject routed invoices, waive holds with a mandatory reason, and verify legacy bank baselines.'
              : 'Read-only for ${_roleLabel(state.role)}. A Finance Manager is required to approve, waive, or verify baselines.',
        ),
        if (!manager) ...[
          const SizedBox(height: 12),
          AppCard(
            color: _amber.withValues(alpha: 0.06),
            child: Row(
              children: [
                Icon(Icons.lock_outline, color: _amber, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Action controls are hidden for your role. Workspace permissions are enforced server-side on every request.',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        SectionTitle(
          'Awaiting approval',
          subtitle: 'Tiered amount rules and new-vendor review',
        ),
        const SizedBox(height: 10),
        if (awaiting.isEmpty)
          AppCard(
            child: Text(
              'No invoices awaiting approval.',
              style: TextStyle(color: _muted),
            ),
          )
        else
          for (final inv in awaiting)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _QueueActionCard(
                inv: inv,
                color: _violet,
                actions: [
                  OutlinedButton(
                    onPressed: () => onOpenInvoice(inv['id'] as int),
                    child: const Text('Open'),
                  ),
                  if (manager) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: state.busy
                          ? null
                          : () async {
                              final req = inv['approval_request'];
                              final ok = await confirmApprove(
                                context,
                                title:
                                    '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                                subtitle:
                                    '${amountLabel(inv)} · ${req is Map ? approvalRouteLabel(Map<String, dynamic>.from(req)) : inv['status']}',
                              );
                              if (!ok || !context.mounted) return;
                              final success = await state.approve(
                                inv['id'] as int,
                              );
                              if (!context.mounted) return;
                              showSnack(
                                context,
                                success
                                    ? 'Approved — moved to simulated payment.'
                                    : (state.error ?? 'Approval failed.'),
                                error: !success,
                              );
                            },
                      child: const Text('Approve'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _red,
                        side: BorderSide(color: _red),
                      ),
                      onPressed: state.busy
                          ? null
                          : () async {
                              final reason = await askReason(
                                context,
                                title: 'Reject invoice',
                                hint: 'Why is this invoice rejected?',
                                minLength: 5,
                                confirmLabel: 'Reject',
                              );
                              if (reason == null || !context.mounted) return;
                              final success = await state.reject(
                                inv['id'] as int,
                                reason,
                              );
                              if (!context.mounted) return;
                              showSnack(
                                context,
                                success
                                    ? 'Invoice rejected.'
                                    : (state.error ?? 'Rejection failed.'),
                                error: !success,
                              );
                            },
                      child: const Text('Reject'),
                    ),
                  ],
                ],
              ),
            ),
        const SizedBox(height: 20),
        SectionTitle(
          'Needs review',
          subtitle:
              'Deterministic holds: bank drift, prompt injection, duplicates, arithmetic, legacy baseline',
        ),
        const SizedBox(height: 10),
        if (needs.isEmpty)
          AppCard(
            child: Text('No exception holds.', style: TextStyle(color: _muted)),
          )
        else
          for (final inv in needs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _QueueActionCard(
                inv: inv,
                color: _amber,
                actions: [
                  OutlinedButton(
                    onPressed: () => onOpenInvoice(inv['id'] as int),
                    child: const Text('Open'),
                  ),
                  if (manager) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: state.busy
                          ? null
                          : () async {
                              final reason = await askReason(
                                context,
                                title: 'Waive hold — ${invoiceTitle(inv)}',
                                hint:
                                    'Record the verification you performed (e.g. called vendor on a known number).',
                                minLength: 10,
                                helper:
                                    'Mandatory reason (min 10 chars). Creates a waiver record and audit entries; prior evidence is never altered.',
                                confirmLabel: 'Waive hold',
                              );
                              if (reason == null || !context.mounted) return;
                              final success = await state.waive(
                                inv['id'] as int,
                                reason,
                              );
                              if (!context.mounted) return;
                              showSnack(
                                context,
                                success
                                    ? 'Hold waived with recorded reason.'
                                    : (state.error ?? 'Waiver failed.'),
                                error: !success,
                              );
                            },
                      child: const Text('Waive…'),
                    ),
                  ],
                ],
              ),
            ),
        const SizedBox(height: 20),
        SectionTitle(
          'Vendor bank baselines',
          subtitle:
              'Established vendors carry a locked bank fingerprint; legacy vendors need one-time verification',
        ),
        const SizedBox(height: 10),
        for (final v in state.vendors)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              v['name'].toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Tag(
                              v['bank_baseline_status'].toString(),
                              color: v['bank_baseline_status'] == 'locked'
                                  ? _green
                                  : _amber,
                            ),
                            if (v['is_established'] == true)
                              Tag('ESTABLISHED', color: _teal),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Bank: ${v['bank_name'] ?? '—'} · acct ••••${v['bank_account_last4'] ?? '—'} · fingerprint ${shortHash(v['bank_fingerprint']?.toString())}',
                          style: TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (manager &&
                      v['bank_baseline_status'] != 'locked' &&
                      v['is_established'] == true) ...[
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: state.busy
                          ? null
                          : () async {
                              final success = await state.verifyBaseline(
                                v['id'] as int,
                              );
                              if (!context.mounted) return;
                              showSnack(
                                context,
                                success
                                    ? 'Bank baseline verified and locked for ${v['name']}.'
                                    : (state.error ??
                                          'Baseline verification failed.'),
                                error: !success,
                              );
                            },
                      child: const Text('Verify & lock baseline'),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _QueueActionCard extends StatelessWidget {
  final Map<String, dynamic> inv;
  final Color color;
  final List<Widget> actions;
  const _QueueActionCard({
    required this.inv,
    required this.color,
    required this.actions,
  });
  @override
  Widget build(BuildContext context) {
    final issues = inv['issues'] as List? ?? const [];
    final tokens = issues
        .map((e) {
          final m = e as Map;
          return (m['rule_fired'] ?? m['ruleFired'] ?? m['check'] ?? '')
              .toString();
        })
        .where((e) => e.isNotEmpty)
        .toList();
    final req = inv['approval_request'];
    final reqText = req is Map
        ? approvalRouteLabel(Map<String, dynamic>.from(req))
        : null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        StatusChip(inv['status']?.toString()),
                        Tag(amountLabel(inv), color: color),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in tokens) Tag(t, color: _amber),
                        if (reqText != null) Tag(reqText, color: _violet),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (inv['brief'] ?? '').toString().split('\n').first,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Invoice detail
// ---------------------------------------------------------------------------
class InvoiceDetailScreen extends StatefulWidget {
  final AppState state;
  final int invoiceId;
  const InvoiceDetailScreen({
    super.key,
    required this.state,
    required this.invoiceId,
  });

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  Map<String, dynamic>? detail;
  List<Map<String, dynamic>> entries = [];
  String? loadError;
  bool working = false;
  StreamSubscription<AuditEntry>? sub;

  @override
  void initState() {
    super.initState();
    _load();
    _subscribe();
  }

  @override
  void dispose() {
    sub?.cancel();
    super.dispose();
  }

  void _subscribe() {
    try {
      sub = widget.state.auditStream(widget.invoiceId).listen((e) {
        if (!mounted) return;
        final m = _entryToMap(e);
        setState(() {
          if (!entries.any((x) => x['seq'] == m['seq'])) {
            entries.add(m);
            entries.sort(
              (a, b) => (a['seq'] as int).compareTo(b['seq'] as int),
            );
          }
        });
      }, onError: (_) {});
    } catch (_) {}
  }

  Map<String, dynamic> _entryToMap(AuditEntry e) => {
    'seq': e.seq,
    'invoice_id': e.invoiceId,
    'actor': e.actor,
    'actor_role': e.actorRole,
    'action': e.action,
    'reasoning': e.reasoning,
    'confidence': e.confidence,
    'rule_fired': e.ruleFired,
    'input_snapshot': e.inputSnapshot,
    'output_snapshot': e.outputSnapshot,
    'duration_ms': e.durationMs,
    'prev_hash': e.prevHash,
    'entry_hash': e.entryHash,
    'created_at': e.createdAt.toUtc().toIso8601String(),
  };

  Future<void> _load() async {
    try {
      final d = await widget.state.detail(widget.invoiceId);
      if (!mounted) return;
      setState(() {
        detail = d;
        entries = (d['audit_entries'] as List? ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        loadError = null;
      });
    } catch (e) {
      if (mounted) setState(() => loadError = widget.state.cleanError(e));
    }
  }

  Future<void> _do(Future<bool> Function() fn, String success) async {
    if (working) return;
    setState(() => working = true);
    final ok = await fn();
    if (!mounted) return;
    if (ok) {
      await _load();
      if (mounted) showSnack(context, success);
    } else {
      showSnack(context, widget.state.error ?? 'Action failed.', error: true);
    }
    if (mounted) setState(() => working = false);
  }

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final narrowTitle = MediaQuery.of(context).size.width < 560;
    String appBarTitle;
    if (d == null) {
      appBarTitle = 'Invoice #${widget.invoiceId}';
    } else {
      final invMap = Map<String, dynamic>.from(d['invoice'] as Map);
      appBarTitle = narrowTitle
          ? invoiceTitle(invMap)
          : '${invoiceTitle(invMap)} · ${vendorTitle(invMap)}';
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(appBarTitle),
        actions: [
          if (working)
            Padding(
              padding: EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: _teal),
              ),
            ),
          IconButton(
            onPressed: working ? null : _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(loadError!, style: TextStyle(color: _red)),
              ),
            )
          : d == null
          ? Center(child: CircularProgressIndicator(color: _teal))
          : _buildBody(context, d),
    );
  }

  Widget _buildBody(BuildContext context, Map<String, dynamic> d) {
    final inv = Map<String, dynamic>.from(d['invoice'] as Map);
    final issues = (d['issues'] as List? ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final vendor = d['vendor'] is Map
        ? Map<String, dynamic>.from(d['vendor'] as Map)
        : null;
    final req = d['approval_request'] is Map
        ? Map<String, dynamic>.from(d['approval_request'] as Map)
        : null;
    final extracted = inv['extracted_fields'] is Map
        ? Map<String, dynamic>.from(inv['extracted_fields'] as Map)
        : const <String, dynamic>{};
    final hasSourceEvidence =
        extracted['ingest_diagnostics'] != null ||
        (inv['raw_text']?.toString().trim().isNotEmpty ?? false);
    final status = inv['status'].toString();
    final issueTokens = issues
        .map((i) => (i['rule_fired'] ?? i['ruleFired'] ?? '').toString())
        .where((e) => e.isNotEmpty)
        .toSet();
    final manager = widget.state.isManager;
    final canIngest = manager || widget.state.isOperator;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${invoiceTitle(inv)} — ${vendorTitle(inv)}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        StatusChip(status),
                        Tag(amountLabel(inv), color: _teal),
                        if (inv['document_type'] != null)
                          Tag('doc: ${inv['document_type']}', color: _muted),
                        if (inv['source_file_name'] != null)
                          Tag(
                            'file: ${inv['source_file_name']}',
                            color: _muted,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in issueTokens) Tag(t, color: _amber),
                        if (req != null)
                          Tag(
                            '${approvalRouteLabel(req)} (${req['status']})',
                            color: _violet,
                          ),
                        if (vendor != null)
                          Tag(
                            'bank baseline: ${vendor['bank_baseline_status']}',
                            color: vendor['bank_baseline_status'] == 'locked'
                                ? _green
                                : _amber,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (canIngest)
                          OutlinedButton.icon(
                            onPressed: working
                                ? null
                                : () async {
                                    final reason = await askReason(
                                      context,
                                      title: 'Place invoice on hold',
                                      hint: 'Reason for hold (optional detail)',
                                      minLength: 1,
                                      confirmLabel: 'Hold',
                                    );
                                    if (reason == null || !context.mounted) {
                                      return;
                                    }
                                    await _do(
                                      () => widget.state.hold(
                                        widget.invoiceId,
                                        reason,
                                      ),
                                      'Invoice placed on hold.',
                                    );
                                  },
                            icon: const Icon(
                              Icons.pause_circle_outline,
                              size: 17,
                            ),
                            label: const Text('Hold'),
                          ),
                        if (manager && status == 'awaiting_approval') ...[
                          FilledButton.icon(
                            onPressed: working
                                ? null
                                : () async {
                                    final ok = await confirmApprove(
                                      context,
                                      title:
                                          '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                                      subtitle:
                                          '${amountLabel(inv)} · ${req != null ? approvalRouteLabel(req) : status}',
                                    );
                                    if (!ok || !context.mounted) return;
                                    await _do(
                                      () => widget.state.approve(
                                        widget.invoiceId,
                                      ),
                                      'Approved — simulated payment scheduled.',
                                    );
                                  },
                            icon: const Icon(
                              Icons.check_circle_outline,
                              size: 17,
                            ),
                            label: const Text('Approve'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _red,
                              side: BorderSide(color: _red),
                            ),
                            onPressed: working
                                ? null
                                : () async {
                                    final reason = await askReason(
                                      context,
                                      title: 'Reject invoice',
                                      hint: 'Why is this invoice rejected?',
                                      minLength: 5,
                                      confirmLabel: 'Reject',
                                    );
                                    if (reason == null || !context.mounted) {
                                      return;
                                    }
                                    await _do(
                                      () => widget.state.reject(
                                        widget.invoiceId,
                                        reason,
                                      ),
                                      'Invoice rejected.',
                                    );
                                  },
                            icon: const Icon(Icons.block, size: 17),
                            label: const Text('Reject'),
                          ),
                        ],
                        if (manager && status == 'needs_review') ...[
                          FilledButton.icon(
                            onPressed: working
                                ? null
                                : () async {
                                    final reason = await askReason(
                                      context,
                                      title: 'Waive hold — mandatory reason',
                                      hint:
                                          'Record verification performed (e.g. confirmed with vendor on known number).',
                                      minLength: 10,
                                      helper:
                                          'Min 10 chars. Writes a waiver + audit entries; prior evidence is preserved. Injection false-positive waivers log prompt_injection_waived or semantic_injection_waived.',
                                      confirmLabel: 'Waive hold',
                                    );
                                    if (reason == null || !context.mounted) {
                                      return;
                                    }
                                    await _do(
                                      () => widget.state.waive(
                                        widget.invoiceId,
                                        reason,
                                      ),
                                      'Hold waived with recorded reason.',
                                    );
                                  },
                            icon: const Icon(Icons.gavel_outlined, size: 17),
                            label: const Text('Waive hold…'),
                          ),
                          OutlinedButton.icon(
                            onPressed: working
                                ? null
                                : () async {
                                    final reason = await askReason(
                                      context,
                                      title: 'Reject invoice',
                                      hint:
                                          'Why is this held invoice rejected?',
                                      minLength: 5,
                                      confirmLabel: 'Reject',
                                    );
                                    if (reason == null || !context.mounted) {
                                      return;
                                    }
                                    await _do(
                                      () => widget.state.reject(
                                        widget.invoiceId,
                                        reason,
                                      ),
                                      'Invoice rejected.',
                                    );
                                  },
                            icon: const Icon(Icons.block, size: 17),
                            label: const Text('Reject'),
                          ),
                        ],
                        if (manager &&
                            issueTokens.contains(
                              'bank_baseline_verification_required',
                            ) &&
                            vendor != null &&
                            vendor['bank_baseline_status'] != 'locked')
                          FilledButton.icon(
                            onPressed: working
                                ? null
                                : () => _do(
                                    () => widget.state.verifyBaseline(
                                      vendor['id'] as int,
                                    ),
                                    'Legacy bank baseline verified & locked. Now waive with a reason to release.',
                                  ),
                            icon: const Icon(Icons.fingerprint, size: 17),
                            label: const Text('Verify & lock bank baseline'),
                          ),
                      ],
                    ),
                    if (!manager && status == 'needs_review')
                      Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'A Finance Manager is required to waive or reject a hold.',
                          style: TextStyle(color: _muted, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, c) {
                  final wide = c.maxWidth >= 980;
                  final left = Column(
                    children: [
                      _fieldsCard(context, inv),
                      if (issueTokens.contains('bank_detail_drift')) ...[
                        const SizedBox(height: 14),
                        _bankDriftDiffCard(inv, vendor),
                      ],
                      const SizedBox(height: 14),
                      _briefCard(inv),
                      if (hasSourceEvidence) ...[
                        const SizedBox(height: 14),
                        _sourceEvidenceCard(inv),
                      ],
                      const SizedBox(height: 14),
                      _issuesCard(issues, req),
                    ],
                  );
                  final right = Column(
                    children: [
                      AttestationCard(
                        d['attestation'] is Map
                            ? Map<String, dynamic>.from(d['attestation'] as Map)
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _auditTimeline(context),
                    ],
                  );
                  return wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 11, child: left),
                            const SizedBox(width: 14),
                            Expanded(flex: 12, child: right),
                          ],
                        )
                      : Column(
                          children: [left, const SizedBox(height: 14), right],
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldsCard(BuildContext context, Map<String, dynamic> inv) {
    final items = inv['line_items'] as List? ?? const [];
    final fp = inv['bank_fingerprint']?.toString();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description_outlined, color: _teal, size: 18),
              SizedBox(width: 8),
              Text(
                'Extracted fields',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
            ],
          ),
          Divider(color: _border, height: 22),
          KV('Vendor', inv['vendor_name']?.toString() ?? '—'),
          KV('Invoice number', inv['invoice_number']?.toString() ?? '—'),
          KV(
            'Amount',
            '${money((inv['amount_cents'] ?? 0) as int)} ${inv['currency'] ?? ''}',
          ),
          KV(
            'Tax',
            inv['tax_amount_cents'] == null
                ? '—'
                : money(inv['tax_amount_cents'] as int),
          ),
          KV('PO number', inv['po_number']?.toString() ?? '—'),
          KV('Invoice date', dateOnly(inv['invoice_date']?.toString())),
          KV(
            'Bank',
            '${inv['bank_name'] ?? '—'} · acct ••••${inv['bank_account_last4'] ?? '—'}',
          ),
          KV(
            'Bank fingerprint',
            fp == null || fp.isEmpty ? '—' : shortHash(fp),
            mono: true,
          ),
          const SizedBox(height: 10),
          Text(
            'Line items',
            style: TextStyle(
              color: _muted,
              fontFamily: _mono,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Text(
              'No line items extracted.',
              style: TextStyle(color: _muted, fontSize: 12.5),
            )
          else
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${it['description']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 60,
                      child: Text(
                        '× ${it['quantity']}',
                        style: TextStyle(color: _muted, fontSize: 12.5),
                      ),
                    ),
                    SizedBox(
                      width: 92,
                      child: Text(
                        money((it['total_cents'] ?? 0) as int),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _bankDriftDiffCard(
    Map<String, dynamic> inv,
    Map<String, dynamic>? vendor,
  ) {
    final baseLast4 = (vendor?['bank_account_last4'] ?? '—').toString();
    final baseFp = vendor?['bank_fingerprint']?.toString();
    final obsLast4 = (inv['bank_account_last4'] ?? '—').toString();
    final obsFp = inv['bank_fingerprint']?.toString();
    Widget side({
      required String title,
      required String last4,
      required String? fp,
      required Color color,
      required IconData icon,
    }) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: color,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Account ••••$last4',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Fingerprint ${shortHash(fp)}',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  fontFamily: _mono,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              final titleRow = Row(
                children: [
                  Icon(Icons.compare_arrows, color: _red, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Bank baseline diff — bank_detail_drift',
                      style: TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w700,
                        fontSize: 21,
                      ),
                    ),
                  ),
                ],
              );
              final tag = Tag('OVERRIDES <\$500 AUTO-APPROVAL', color: _red);
              if (c.maxWidth < 520) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [titleRow, const SizedBox(height: 8), tag],
                );
              }
              return Row(
                children: [
                  Icon(Icons.compare_arrows, color: _red, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Bank baseline diff — bank_detail_drift',
                      style: TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w700,
                        fontSize: 21,
                      ),
                    ),
                  ),
                  tag,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              side(
                title: 'VERIFIED BASELINE',
                last4: baseLast4,
                fp: baseFp,
                color: _green,
                icon: Icons.verified_outlined,
              ),
              const SizedBox(width: 10),
              side(
                title: 'OBSERVED ON THIS INVOICE',
                last4: obsLast4,
                fp: obsFp,
                color: _red,
                icon: Icons.warning_amber_outlined,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Payment coordinates on the invoice do not match the locked vendor baseline. Verify by phone using a previously known number before releasing payment.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _briefCard(Map<String, dynamic> inv) {
    final brief = inv['brief']?.toString() ?? '';
    return AppCard(
      color: _surface2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_information_outlined,
                color: _violet,
                size: 18,
              ),
              SizedBox(width: 8),
              Text(
                'Remediation brief',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
              Spacer(),
              Tag('DETERMINISTIC TEMPLATE', color: _violet),
            ],
          ),
          const SizedBox(height: 10),
          SelectableText(
            brief.isEmpty ? 'No remediation needed.' : brief,
            style: TextStyle(fontSize: 13, height: 1.5, color: _text),
          ),
        ],
      ),
    );
  }

  Widget _sourceEvidenceCard(Map<String, dynamic> inv) {
    final extracted = inv['extracted_fields'] is Map
        ? Map<String, dynamic>.from(inv['extracted_fields'] as Map)
        : const <String, dynamic>{};
    final diagRaw = extracted['ingest_diagnostics'];
    final diag = diagRaw is Map
        ? Map<String, dynamic>.from(diagRaw)
        : const <String, dynamic>{};
    final rawText = inv['raw_text']?.toString() ?? '';
    final isOcr = diag['source'] == 'browser_ocr';
    final ocrDiagnostic = diag['ocr_diagnostics']?.toString();
    final charCount = diag['ocr_text_chars'] ?? rawText.length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(
                isOcr ? Icons.document_scanner_outlined : Icons.subject_outlined,
                color: _teal,
                size: 18,
              ),
              Text(
                'Source text & extraction diagnostics',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
              Tag(isOcr ? 'LOCAL BROWSER OCR' : 'SOURCE TEXT', color: _teal),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isOcr
                ? 'Text below was extracted in your browser with bundled PDF.js / Tesseract.js (English). Failures stay failed closed to needs_review.'
                : 'Raw text captured for deterministic rule evaluation and evidence review.',
            style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4),
          ),
          const SizedBox(height: 10),
          if (isOcr) ...[
            KV('Ingest source', 'browser OCR (local, no network)'),
            KV(
              'Engine',
              diag['engine']?.toString() ?? 'pdf.js + tesseract.js',
            ),
            KV('OCR text characters', '$charCount'),
          ],
          if (ocrDiagnostic != null && ocrDiagnostic.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _amber.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: _amber.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OCR DIAGNOSTIC',
                    style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _amber,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    ocrDiagnostic,
                    style: TextStyle(fontSize: 12.5, height: 1.4, color: _text),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          if (rawText.trim().isEmpty)
            Text(
              'No OCR text was extracted. The record fails closed to needs_review with these diagnostics and the issue list below.',
              style: TextStyle(color: _amber, fontSize: 12.5, height: 1.4),
            )
          else
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 220),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _surface2,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: _border),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  rawText,
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 11.5,
                    height: 1.5,
                    color: _text,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _issuesCard(
    List<Map<String, dynamic>> issues,
    Map<String, dynamic>? req,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rule_outlined, color: _amber, size: 18),
              SizedBox(width: 8),
              Text(
                'Issues & approval routing',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
            ],
          ),
          Divider(color: _border, height: 22),
          if (issues.isEmpty)
            Text(
              'All deterministic controls passed.',
              style: TextStyle(color: _green, fontSize: 13),
            )
          else
            for (final i in issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (_severityColor(
                      i['severity'] ?? '',
                    )).withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(2),
                    border: Border(
                      left: BorderSide(
                        color: _severityColor(i['severity'] ?? ''),
                        width: 3,
                      ),
                      top: BorderSide(color: _border),
                      right: BorderSide(color: _border),
                      bottom: BorderSide(color: _border),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Tag(
                            (i['rule_fired'] ??
                                    i['ruleFired'] ??
                                    i['check'] ??
                                    'issue')
                                .toString(),
                            color: _severityColor(i['severity'] ?? ''),
                          ),
                          Tag(
                            'severity: ${i['severity'] ?? '—'}',
                            color: _severityColor(i['severity'] ?? ''),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        i['reason']?.toString() ?? '',
                        style: const TextStyle(fontSize: 12.5, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
          if (req != null) ...[
            const SizedBox(height: 6),
            KV('Approval rule', approvalRouteLabel(req)),
            KV('Request status', req['status'].toString()),
            if (req['decided_by'] != null)
              KV('Decided by', req['decided_by'].toString()),
            if (req['reason'] != null)
              KV('Decision reason', req['reason'].toString()),
          ],
        ],
      ),
    );
  }

  Widget _auditTimeline(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_tree_outlined, color: _teal, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Audit ledger timeline',
                  style: TextStyle(
                    fontFamily: _display,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: _green.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 6, color: _green),
                    SizedBox(width: 5),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: _green,
                        fontFamily: _mono,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Every entry carries non-empty reasoning, confidence, rule_fired and hash-chain links.',
            style: TextStyle(color: _muted, fontSize: 11.5),
          ),
          const SizedBox(height: 12),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: _surface2,
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: _border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Tag('seq ${e['seq']}', color: _muted),
                        Tag(e['action'].toString(), color: _teal),
                        if (e['rule_fired'] != null &&
                            e['rule_fired'].toString().isNotEmpty)
                          Tag(e['rule_fired'].toString(), color: _amber),
                        Tag(
                          'conf ${(e['confidence'] is num) ? (e['confidence'] as num).toStringAsFixed(2) : e['confidence']}',
                          color: _muted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      e['reasoning']?.toString() ?? '',
                      style: const TextStyle(fontSize: 12.5, height: 1.4),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${e['actor']} (${e['actor_role'] ?? '—'}) · ${prettyTime(e['created_at']?.toString())} · hash ${shortHash(e['entry_hash']?.toString())}',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 9.5,
                        fontFamily: _mono,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _severityColor(String s) => switch (s) {
    'block' || 'high' => _red,
    'medium' => _amber,
    'low' || 'info' => _muted,
    _ => _amber,
  };
}

// ---------------------------------------------------------------------------
// Auditor console
// ---------------------------------------------------------------------------
class AuditorScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<int> onOpenInvoice;
  const AuditorScreen({
    super.key,
    required this.state,
    required this.onOpenInvoice,
  });
  @override
  State<AuditorScreen> createState() => _AuditorScreenState();
}

class _AuditorScreenState extends State<AuditorScreen> {
  final _bundleCtrl = TextEditingController();
  Map<String, dynamic>? _verifyResult;
  Map<String, dynamic>? _ledgerResult;
  Map<String, dynamic>? _lastExport;
  bool _working = false;
  int? _selectedInvoice;

  @override
  void dispose() {
    _bundleCtrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() fn) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await fn();
    } catch (e) {
      if (mounted) {
        showSnack(context, widget.state.cleanError(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final invoices = s.invoices;
    int? selected = _selectedInvoice;
    if (selected == null || !invoices.any((i) => i['id'] == selected)) {
      if (invoices.isNotEmpty) {
        final preferred = invoices.firstWhere(
          (i) =>
              i['status'] == 'needs_review' &&
              ((i['amount_cents'] as int?) ?? 0) > 0,
          orElse: () => invoices.first,
        );
        selected = preferred['id'] as int;
      } else {
        selected = null;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Auditor console',
          subtitle:
              'Verify the hash chain and signed checkpoints, export evidence bundles, and verify offline.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 980;
            final left = Column(
              children: [
                _ledgerCard(s),
                const SizedBox(height: 14),
                _exportCard(s, invoices, selected),
                const SizedBox(height: 14),
                _offlineVerifierCard(s),
              ],
            );
            final right = Column(
              children: [
                AttestationCard(s.attestation),
                const SizedBox(height: 14),
                _keysCard(context, s),
              ],
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 12, child: left),
                      const SizedBox(width: 14),
                      Expanded(flex: 10, child: right),
                    ],
                  )
                : Column(children: [left, const SizedBox(height: 14), right]);
          },
        ),
      ],
    );
  }

  Widget _ledgerCard(AppState s) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.link_outlined, color: _teal, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Hash-chained audit ledger',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
            ),
            Tag('SHA-256', color: _teal),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Every entry binds to its predecessor. Checkpoints are signed with Ed25519 + ML-DSA-65; tampering is detected with the exact broken entry reference.',
          style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            FilledButton.icon(
              onPressed: _working
                  ? null
                  : () => _run(() async {
                      final r = await s.verifyLedger();
                      if (!mounted) return;
                      if (r == null) {
                        showSnack(
                          context,
                          s.error ?? 'Ledger verification failed.',
                          error: true,
                        );
                        return;
                      }
                      setState(() => _ledgerResult = r);
                    }),
              icon: const Icon(Icons.verified_outlined, size: 18),
              label: const Text('Verify chain + latest checkpoint'),
            ),
            const SizedBox(width: 10),
            if (_working)
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: _teal),
              ),
          ],
        ),
        if (_ledgerResult != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (_ledgerResult!['ok'] == true ? _green : _red).withValues(
                alpha: 0.06,
              ),
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: (_ledgerResult!['ok'] == true ? _green : _red)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _ledgerResult!['ok'] == true
                          ? Icons.check_circle
                          : Icons.error,
                      color: _ledgerResult!['ok'] == true ? _green : _red,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _ledgerResult!['ok'] == true
                          ? 'PASS — ledger chain verified'
                          : 'FAIL — tamper detected',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _ledgerResult!['ok'] == true ? _green : _red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                KV(
                  'Head',
                  'seq ${_ledgerResult!['head_seq']} · ${shortHash(_ledgerResult!['head_entry_hash']?.toString())}',
                  mono: true,
                ),
                if (_ledgerResult!['broken_entry_ref'] != null)
                  KV(
                    'Broken entry',
                    _ledgerResult!['broken_entry_ref'].toString(),
                    mono: true,
                  ),
                KV('Checkpoint valid', '${_ledgerResult!['checkpoint_ok']}'),
                if (_ledgerResult!['reason'] != null)
                  KV('Reason', _ledgerResult!['reason'].toString()),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _exportCard(
    AppState s,
    List<Map<String, dynamic>> invoices,
    int? selected,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, color: _violet, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Signed evidence bundles',
                  style: TextStyle(
                    fontFamily: _display,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                  ),
                ),
              ),
              Tag('JSON · self-contained', color: _violet),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'An export contains the full audit chain, truthful attestation, invoice record, signed checkpoint and KEM-wrapped encrypted artifact. Verify offline with no server access.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: selected,
                  dropdownColor: _surface,
                  decoration: const InputDecoration(labelText: 'Invoice'),
                  items: invoices
                      .map(
                        (i) => DropdownMenuItem<int>(
                          value: i['id'] as int,
                          child: Text(
                            '#${i['id']} · ${invoiceTitle(i)} · ${vendorTitle(i)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedInvoice = v),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _working || selected == null
                    ? null
                    : () => _run(() async {
                        final r = await s.exportInvoice(selected);
                        if (!mounted) return;
                        if (r == null) {
                          showSnack(
                            context,
                            s.error ?? 'Export failed.',
                            error: true,
                          );
                          return;
                        }
                        setState(() => _lastExport = r);
                      }),
                child: const Text('Export invoice'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: _working
                    ? null
                    : () => _run(() async {
                        final r = await s.exportRegister();
                        if (!mounted) return;
                        if (r == null) {
                          showSnack(
                            context,
                            s.error ?? 'Export failed.',
                            error: true,
                          );
                          return;
                        }
                        setState(() => _lastExport = r);
                      }),
                child: const Text('Export register bundle'),
              ),
            ],
          ),
          if (_lastExport != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _surface2,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: _green, size: 17),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Export #${_lastExport!['export_id']} · ${_lastExport!['file_name']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  KV(
                    'Checksum',
                    _lastExport!['checksum_sha256'].toString(),
                    mono: true,
                  ),
                  KV('Scope', _lastExport!['scope'].toString()),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          final json = const JsonEncoder.withIndent(
                            '  ',
                          ).convert(_lastExport!['bundle']);
                          Clipboard.setData(ClipboardData(text: json));
                          showSnack(
                            context,
                            'Bundle JSON copied to clipboard.',
                          );
                        },
                        icon: const Icon(Icons.copy, size: 16),
                        label: const Text('Copy bundle JSON'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          final json = const JsonEncoder.withIndent(
                            '  ',
                          ).convert(_lastExport!['bundle']);
                          final name =
                              (_lastExport!['file_name'] ??
                                      'evidence_bundle.json')
                                  .toString();
                          downloadTextFile(
                            name.endsWith('.json') ? name : '$name.json',
                            json,
                          );
                          showSnack(context, 'Bundle JSON download started.');
                        },
                        icon: const Icon(Icons.download_outlined, size: 16),
                        label: const Text('Download .json'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          final json = const JsonEncoder.withIndent(
                            '  ',
                          ).convert(_lastExport!['bundle']);
                          _bundleCtrl.text = json;
                          setState(() => _verifyResult = null);
                          showSnack(
                            context,
                            'Bundle loaded into offline verifier below.',
                          );
                        },
                        icon: const Icon(Icons.arrow_downward, size: 16),
                        label: const Text('Send to offline verifier'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _showBundleDialog(context),
                        icon: const Icon(Icons.visibility_outlined, size: 16),
                        label: const Text('View'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showBundleDialog(BuildContext context) {
    final json = const JsonEncoder.withIndent(
      '  ',
    ).convert(_lastExport!['bundle']);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        title: Text('Evidence bundle · ${_lastExport!['file_name']}'),
        content: SizedBox(
          width: 760,
          height: 460,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: const TextStyle(
                fontFamily: _mono,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: json));
              Navigator.pop(ctx);
            },
            child: const Text('Copy JSON'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _offlineVerifierCard(AppState s) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.fact_check_outlined, color: _teal, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Offline bundle verifier',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
            ),
            Tag('NO SERVER ACCESS NEEDED', color: _teal),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Paste an exported bundle JSON (or load via "Send to offline verifier"). The same verification runs in the standalone Dart CLI:\n'
          'dart run tools/verify_bundle.dart <bundle.json>',
          style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _bundleCtrl,
          maxLines: 8,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(fontFamily: _mono, fontSize: 11),
          decoration: const InputDecoration(
            labelText: 'Evidence bundle JSON',
            hintText: '{ "format": "invoiceflow-sovereign-evidence-v1", ... }',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _working || _bundleCtrl.text.trim().isEmpty
                  ? null
                  : () => _run(() async {
                      final r = await s.verifyBundle(_bundleCtrl.text.trim());
                      if (!mounted) return;
                      if (r == null) {
                        showSnack(
                          context,
                          s.error ?? 'Bundle verification failed.',
                          error: true,
                        );
                        return;
                      }
                      setState(() => _verifyResult = r);
                    }),
              icon: const Icon(Icons.verified_outlined, size: 17),
              label: const Text('Verify bundle'),
            ),
            OutlinedButton(
              onPressed: _lastExport == null
                  ? null
                  : () {
                      final inv = _lastExport!['bundle'];
                      if (inv != null) {
                        _bundleCtrl.text = const JsonEncoder.withIndent(
                          '  ',
                        ).convert(inv);
                        setState(() => _verifyResult = null);
                      }
                    },
              child: const Text('Load last export'),
            ),
            OutlinedButton(
              onPressed: _working || _bundleCtrl.text.trim().isEmpty
                  ? null
                  : () => _tamperAndVerify(s),
              style: OutlinedButton.styleFrom(
                foregroundColor: _amber,
                side: BorderSide(color: _amber),
              ),
              child: const Text('Simulate 1-char tamper'),
            ),
            OutlinedButton(
              onPressed: () {
                _bundleCtrl.clear();
                setState(() => _verifyResult = null);
              },
              child: const Text('Clear'),
            ),
          ],
        ),
        if (_verifyResult != null) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (_verifyResult!['valid'] == true ? _green : _red)
                  .withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: (_verifyResult!['valid'] == true ? _green : _red)
                    .withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _verifyResult!['valid'] == true
                          ? Icons.check_circle
                          : Icons.error,
                      color: _verifyResult!['valid'] == true ? _green : _red,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _verifyResult!['valid'] == true
                          ? 'PASS — bundle verified offline'
                          : 'FAIL — bundle invalid',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _verifyResult!['valid'] == true ? _green : _red,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (_verifyResult!['checks'] is Map)
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final e in (_verifyResult!['checks'] as Map).entries)
                        Tag(
                          '${e.key}: ${e.value}',
                          color: e.value == true ? _green : _red,
                        ),
                    ],
                  ),
                if (_verifyResult!['broken_entry_ref'] != null) ...[
                  const SizedBox(height: 8),
                  KV(
                    'Broken entry',
                    _verifyResult!['broken_entry_ref'].toString(),
                    mono: true,
                  ),
                ],
                if ((_verifyResult!['errors'] as List? ?? const [])
                    .isNotEmpty) ...[
                  const SizedBox(height: 8),
                  for (final err in (_verifyResult!['errors'] as List))
                    Text('• $err', style: TextStyle(color: _red, fontSize: 12)),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Future<void> _tamperAndVerify(AppState s) async {
    final text = _bundleCtrl.text.trim();
    if (text.isEmpty) return;
    try {
      final map = Map<String, dynamic>.from(jsonDecode(text) as Map);
      final entries = map['audit_entries'];
      if (entries is List && entries.isNotEmpty) {
        final e = Map<String, dynamic>.from(entries[0] as Map);
        e['reasoning'] = '${e['reasoning']}X';
        entries[0] = e;
      }
      final tampered = const JsonEncoder.withIndent('  ').convert(map);
      _bundleCtrl.text = tampered;
      setState(() {});
      final r = await s.verifyBundle(tampered);
      if (!mounted) return;
      if (r == null) {
        showSnack(
          context,
          s.error ?? 'Tamper verification failed.',
          error: true,
        );
        return;
      }
      setState(() => _verifyResult = r);
    } catch (e) {
      if (mounted) {
        showSnack(
          context,
          'Tamper simulation failed: ${s.cleanError(e)}',
          error: true,
        );
      }
    }
  }

  Widget _keysCard(BuildContext context, AppState s) {
    final k = s.keys;
    Widget keyRow(String label, Map<String, dynamic>? key) {
      if (key == null) return KV(label, '—', mono: true);
      final fp = (key['fingerprint'] ?? '').toString();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: KV(label, '${key['alg']}\n$fp', mono: true),
          ),
          IconButton(
            tooltip: 'Copy $label fingerprint',
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.copy, size: 16, color: _muted),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: fp));
              if (context.mounted) {
                showSnack(context, '$label fingerprint copied.');
              }
            },
          ),
        ],
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.key_outlined, color: _amber, size: 18),
              SizedBox(width: 8),
              Text(
                'Public verification keys',
                style: TextStyle(
                  fontFamily: _display,
                  fontWeight: FontWeight.w700,
                  fontSize: 21,
                ),
              ),
            ],
          ),
          Divider(color: _border, height: 22),
          if (k == null)
            Text('Unavailable', style: TextStyle(color: _muted))
          else ...[
            keyRow('Signing', Map<String, dynamic>.from(k['signing'] as Map)),
            keyRow('KEM', Map<String, dynamic>.from(k['kem'] as Map)),
            const SizedBox(height: 6),
            Text(
              'Private keys are stored server-side only (never serialized to clients). KEM wrapping protects archived artifacts and export artifacts with X25519 + ML-KEM-768.',
              style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Members & settings (Manager only)
// ---------------------------------------------------------------------------
int? _intValue(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}

class MembersSettingsScreen extends StatefulWidget {
  final AppState state;
  const MembersSettingsScreen({super.key, required this.state});

  @override
  State<MembersSettingsScreen> createState() => _MembersSettingsScreenState();
}

class _MembersSettingsScreenState extends State<MembersSettingsScreen> {
  String _inviteRole = 'operator';
  Map<String, dynamic>? _createdInvite;

  String _inviteStatus(Map<String, dynamic> inv) {
    final used = inv['used_at']?.toString() ?? '';
    if (used.isNotEmpty) return 'used';
    final revoked = inv['revoked_at']?.toString() ?? '';
    if (revoked.isNotEmpty) return 'revoked';
    final expires = DateTime.tryParse(inv['expires_at']?.toString() ?? '');
    if (expires != null && expires.isBefore(DateTime.now().toUtc())) {
      return 'expired';
    }
    return 'active';
  }

  Color _inviteStatusColor(String status) => switch (status) {
    'active' => _teal,
    'used' => _muted,
    'revoked' => _red,
    'expired' => _amber,
    _ => _muted,
  };

  String _inviteStatusLabel(String status) => switch (status) {
    'active' => 'ACTIVE',
    'used' => 'USED',
    'revoked' => 'REVOKED',
    'expired' => 'EXPIRED',
    _ => status.toUpperCase(),
  };

  Future<bool> _confirmDialog(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        title: Text(title),
        content: SizedBox(
          width: 430,
          child: Text(
            body,
            style: TextStyle(color: _muted, fontSize: 12.5, height: 1.45),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: _red,
                    foregroundColor: _palette.onRed,
                  )
                : null,
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _renameWorkspace() async {
    final ctrl = TextEditingController(text: widget.state.activeWorkspaceName);
    var working = false;
    String? failure;
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
            Future<void> submit() async {
              if (working) return;
              final name = ctrl.text.trim();
              if (name.length < 2 || name.length > 64) {
                setDialogState(
                  () => failure =
                      'Workspace name must be between 2 and 64 characters.',
                );
                return;
              }
              setDialogState(() {
                working = true;
                failure = null;
              });
              final ok = await widget.state.renameWorkspace(name);
              if (!ctx.mounted) return;
              if (ok) {
                Navigator.pop(ctx);
                if (mounted) showSnack(context, 'Workspace renamed to $name.');
              } else {
                setDialogState(() {
                  working = false;
                  failure = widget.state.error ?? 'Could not rename workspace.';
                });
              }
            }

            return AlertDialog(
              backgroundColor: _surface,
              title: const Text('Rename workspace'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (failure != null) ...[
                      _InlineError(message: failure!),
                      const SizedBox(height: 10),
                    ],
                    const _FieldLabel('WORKSPACE NAME'),
                    Semantics(
                      label: 'Workspace name',
                      child: TextField(
                        controller: ctrl,
                        enabled: !working,
                        autofocus: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => submit(),
                        decoration: const InputDecoration(
                          hintText: 'Workspace name',
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '2–64 characters. Visible to every member of the workspace.',
                      style: TextStyle(color: _muted, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: working ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: working ? null : submit,
                  child: Text(working ? 'Saving…' : 'Save name'),
                ),
              ],
            );
          },
        ),
      );
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _changeRole(Map<String, dynamic> member, String newRole) async {
    final id = _intValue(member['id']);
    if (id == null || widget.state.busy) return;
    final ok = await widget.state.updateMemberRole(id, newRole);
    if (!mounted) return;
    showSnack(
      context,
      ok
          ? 'Role updated to ${_roleLabel(newRole)}.'
          : (widget.state.error ?? 'Could not update member role.'),
      error: !ok,
    );
  }

  Future<void> _removeMember(Map<String, dynamic> member) async {
    final id = _intValue(member['id']);
    if (id == null || widget.state.busy) return;
    final name = member['display_name']?.toString().isNotEmpty == true
        ? member['display_name'].toString()
        : (member['email']?.toString() ?? 'this member');
    final confirmed = await _confirmDialog(
      context,
      title: 'Remove $name?',
      body:
          'They will immediately lose access to ${widget.state.activeWorkspaceName}. Existing audit evidence remains unchanged. A workspace must keep at least one Finance Manager.',
      confirmLabel: 'Remove member',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await widget.state.removeMember(id);
    if (!mounted) return;
    showSnack(
      context,
      ok
          ? '$name was removed from the workspace.'
          : (widget.state.error ?? 'Could not remove member.'),
      error: !ok,
    );
  }

  Future<void> _createInvite() async {
    if (widget.state.busy) return;
    final created = await widget.state.createInvite(_inviteRole);
    if (!mounted) return;
    if (created == null) {
      showSnack(
        context,
        widget.state.error ?? 'Could not create invite code.',
        error: true,
      );
      return;
    }
    setState(() => _createdInvite = created);
    showSnack(
      context,
      'Invite code created. Copy it now — it will not be shown again.',
    );
  }

  Future<void> _copyInviteCode() async {
    final code = _createdInvite?['code']?.toString() ?? '';
    if (code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) showSnack(context, 'Invite code copied to clipboard.');
  }

  Future<void> _revokeInvite(Map<String, dynamic> invite) async {
    final id = _intValue(invite['id']);
    if (id == null || widget.state.busy) return;
    final confirmed = await _confirmDialog(
      context,
      title: 'Revoke invite?',
      body:
          'Anyone holding this invite code will no longer be able to join ${widget.state.activeWorkspaceName}. This cannot be undone.',
      confirmLabel: 'Revoke invite',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await widget.state.revokeInvite(id);
    if (!mounted) return;
    showSnack(
      context,
      ok
          ? 'Invite revoked.'
          : (widget.state.error ?? 'Could not revoke invite.'),
      error: !ok,
    );
  }

  Future<void> _leaveWorkspace() async {
    if (widget.state.busy) return;
    final name = widget.state.activeWorkspaceName;
    final confirmed = await _confirmDialog(
      context,
      title: 'Leave $name?',
      body:
          'You will lose access to this workspace immediately. If you are the only Finance Manager, promote another member first. Your other workspaces remain available.',
      confirmLabel: 'Leave workspace',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final ok = await widget.state.leaveWorkspace();
    if (!mounted) return;
    if (!ok) {
      showSnack(
        context,
        widget.state.error ?? 'Could not leave workspace.',
        error: true,
      );
    } else if (widget.state.loggedIn) {
      showSnack(
        context,
        'You left $name. Active workspace: ${widget.state.activeWorkspaceName}.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final busy = s.busy;
    final selfUserId = _intValue(s.user?['id']);

    final workspaceCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.business_outlined, color: _amber, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Workspace settings',
                  style: TextStyle(
                    fontFamily: _display,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                  ),
                ),
              ),
              Tag(_roleLabel(s.role), color: _roleColor(s.role)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                s.activeWorkspaceName,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              OutlinedButton.icon(
                onPressed: busy ? null : _renameWorkspace,
                icon: const Icon(Icons.edit_outlined, size: 15),
                label: const Text('Rename workspace'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Workspace ID ${s.workspace?['id'] ?? '—'} · created ${prettyTime(s.workspace?['created_at']?.toString())}',
            style: TextStyle(fontFamily: _mono, fontSize: 9.5, color: _muted),
          ),
          const SizedBox(height: 10),
          Text(
            'Only Finance Managers can rename the workspace, manage members and issue invite codes. Changes are enforced server-side.',
            style: TextStyle(color: _muted, fontSize: 11.5, height: 1.42),
          ),
        ],
      ),
    );

    final membersCard = AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.group_outlined, color: _teal, size: 19),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Members',
                        style: TextStyle(
                          fontFamily: _display,
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    Tag('${s.members.length}', color: _teal),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Change a member’s role or remove access. A workspace must always keep at least one Finance Manager.',
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4),
                ),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          if (s.members.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No members loaded.',
                style: TextStyle(color: _muted, fontSize: 12.5),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Column(
                children: [
                  for (final m in s.members)
                    _MemberRow(
                      member: m,
                      isSelf: _intValue(m['user_id']) == selfUserId,
                      enabled: !busy,
                      onChangeRole: (role) => _changeRole(m, role),
                      onRemove: () => _removeMember(m),
                    ),
                ],
              ),
            ),
        ],
      ),
    );

    final leaveCard = AppCard(
      color: _errorSurface.withValues(alpha: 0.35),
      borderColor: _errorBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.exit_to_app_outlined, color: _red, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Leave workspace',
                  style: TextStyle(
                    fontFamily: _display,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Removing your own membership is permanent for this workspace. Promote another Finance Manager first if you are the last one.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.42),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _red,
              side: BorderSide(color: _red),
            ),
            onPressed: busy ? null : _leaveWorkspace,
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Leave workspace'),
          ),
        ],
      ),
    );

    final inviteCard = AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.confirmation_number_outlined,
                      color: _violet,
                      size: 19,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Invites',
                        style: TextStyle(
                          fontFamily: _display,
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                        ),
                      ),
                    ),
                    Tag('SINGLE-USE · 7 DAYS', color: _violet),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Create a single-use invite code for a specific role. The raw code is shown once and stored only as a hash; it expires after 7 days.',
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.42),
                ),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_createdInvite != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
                    decoration: BoxDecoration(
                      color: _amber.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: _amber),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.key_outlined, color: _amber, size: 17),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                'NEW INVITE CODE · SHOWN ONCE',
                                style: TextStyle(
                                  fontFamily: _mono,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: _amber,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Dismiss invite code',
                              onPressed: () =>
                                  setState(() => _createdInvite = null),
                              icon: Icon(Icons.close, size: 16, color: _muted),
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          _createdInvite!['code']?.toString() ?? '—',
                          style: TextStyle(
                            fontFamily: _mono,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: _text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Tag(
                              _roleLabel(_createdInvite!['role']?.toString()),
                              color: _roleColor(
                                _createdInvite!['role']?.toString(),
                              ),
                            ),
                            Tag(
                              'Expires ${dateOnly(_createdInvite!['expires_at']?.toString())}',
                              color: _muted,
                            ),
                            FilledButton.tonalIcon(
                              onPressed: _copyInviteCode,
                              icon: const Icon(Icons.copy, size: 15),
                              label: const Text('Copy code'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Copy this code now. It cannot be retrieved again after you dismiss or reload it.',
                          style: TextStyle(
                            color: _muted,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                const _FieldLabel('INVITE ROLE'),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in const ['operator', 'manager', 'auditor'])
                      _RoleChoiceChip(
                        label: _roleLabel(r),
                        selected: _inviteRole == r,
                        enabled: !busy,
                        onTap: () => setState(() => _inviteRole = r),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  switch (_inviteRole) {
                    'manager' =>
                      'Finance Manager: can ingest, approve, waive, verify baselines, manage members and settings.',
                    'auditor' =>
                      'Auditor: read-only access to the register, queue, chain verification and exports.',
                    _ =>
                      'Operator: can ingest and hold invoices, but cannot approve, waive, or manage the workspace.',
                  },
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: busy ? null : _createInvite,
                    icon: const Icon(Icons.add_link_outlined, size: 17),
                    label: Text(busy ? 'Working…' : 'Create single-use invite'),
                  ),
                ),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'EXISTING INVITES',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: _muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${s.invites.length}',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 9.5,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (s.invites.isEmpty)
                  Text(
                    'No invites created for this workspace yet.',
                    style: TextStyle(color: _muted, fontSize: 12),
                  )
                else
                  for (final inv in s.invites)
                    _InviteRow(
                      invite: inv,
                      status: _inviteStatus(inv),
                      statusColor: _inviteStatusColor(_inviteStatus(inv)),
                      statusLabel: _inviteStatusLabel(_inviteStatus(inv)),
                      enabled: !busy,
                      onRevoke: () => _revokeInvite(inv),
                    ),
              ],
            ),
          ),
        ],
      ),
    );

    final left = Column(
      children: [
        workspaceCard,
        const SizedBox(height: 14),
        membersCard,
        const SizedBox(height: 14),
        leaveCard,
      ],
    );
    final right = inviteCard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Members & settings',
          subtitle:
              'Manage workspace access, single-use invites, and your membership. Manager-only controls are enforced server-side.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth >= 980) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 11, child: left),
                  const SizedBox(width: 16),
                  Expanded(flex: 10, child: right),
                ],
              );
            }
            return Column(
              children: [
                left,
                const SizedBox(height: 14),
                right,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  final Map<String, dynamic> member;
  final bool isSelf;
  final bool enabled;
  final ValueChanged<String> onChangeRole;
  final VoidCallback onRemove;
  const _MemberRow({
    required this.member,
    required this.isSelf,
    required this.enabled,
    required this.onChangeRole,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final role = member['role']?.toString() ?? 'operator';
    final currentRole = const {'operator', 'manager', 'auditor'}.contains(role)
        ? role
        : 'operator';
    final name = (member['display_name']?.toString() ?? '').trim().isNotEmpty
        ? member['display_name'].toString()
        : (member['email']?.toString() ?? 'Member');
    final email = member['email']?.toString() ?? '—';

    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
            if (isSelf) Tag('YOU', color: _amber),
            Tag(_roleLabel(role), color: _roleColor(role)),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          email,
          style: TextStyle(fontFamily: _mono, fontSize: 9.5, color: _muted),
        ),
        const SizedBox(height: 2),
        Text(
          'Member ID ${member['id'] ?? '—'} · joined ${dateOnly(member['created_at']?.toString())}',
          style: TextStyle(fontFamily: _mono, fontSize: 8.5, color: _muted),
        ),
      ],
    );

    final controls = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: _surface2,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: _border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: currentRole,
              isDense: true,
              dropdownColor: _surface,
              style: TextStyle(color: _text, fontSize: 11.5, fontFamily: _body),
              icon: Icon(Icons.expand_more, size: 16, color: _muted),
              items: const ['operator', 'manager', 'auditor']
                  .map(
                    (r) => DropdownMenuItem<String>(
                      value: r,
                      child: Text(
                        _roleLabel(r),
                        style: TextStyle(
                          color: _text,
                          fontSize: 11.5,
                          fontFamily: _body,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: enabled
                  ? (v) {
                      if (v != null && v != currentRole) onChangeRole(v);
                    }
                  : null,
            ),
          ),
        ),
        if (!isSelf)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: _red,
              side: BorderSide(color: _red.withValues(alpha: 0.7)),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            onPressed: enabled ? onRemove : null,
            icon: const Icon(Icons.person_remove_outlined, size: 15),
            label: const Text('Remove'),
          ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        decoration: BoxDecoration(
          color: _surface2,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: _border),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            if (c.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [identity, const SizedBox(height: 8), controls],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: identity),
                const SizedBox(width: 8),
                controls,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RoleChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  const _RoleChoiceChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? _violet.withValues(alpha: 0.12) : _surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2),
          side: BorderSide(color: selected ? _violet : _border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? _violet : _muted,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InviteRow extends StatelessWidget {
  final Map<String, dynamic> invite;
  final String status;
  final Color statusColor;
  final String statusLabel;
  final bool enabled;
  final VoidCallback onRevoke;
  const _InviteRow({
    required this.invite,
    required this.status,
    required this.statusColor,
    required this.statusLabel,
    required this.enabled,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final role = invite['role']?.toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
        decoration: BoxDecoration(
          color: _surface2,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: _border),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final info = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Tag(_roleLabel(role), color: _roleColor(role)),
                    Tag(statusLabel, color: statusColor),
                    Text(
                      'Invite #${invite['id'] ?? '—'}',
                      style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 9.5,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Created ${dateOnly(invite['created_at']?.toString())} · expires ${prettyTime(invite['expires_at']?.toString())}'
                  '${(invite['used_at']?.toString() ?? '').isNotEmpty ? ' · used ${prettyTime(invite['used_at']?.toString())}' : ''}'
                  '${(invite['revoked_at']?.toString() ?? '').isNotEmpty ? ' · revoked ${prettyTime(invite['revoked_at']?.toString())}' : ''}',
                  style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 9,
                    color: _muted,
                  ),
                ),
              ],
            );
            final action = status == 'active'
                ? OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _red,
                      side: BorderSide(color: _red.withValues(alpha: 0.7)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: enabled ? onRevoke : null,
                    icon: const Icon(Icons.link_off, size: 15),
                    label: const Text('Revoke'),
                  )
                : null;
            if (action == null) return info;
            if (c.maxWidth < 420) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [info, const SizedBox(height: 7), action],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: info),
                const SizedBox(width: 8),
                action,
              ],
            );
          },
        ),
      ),
    );
  }
}
