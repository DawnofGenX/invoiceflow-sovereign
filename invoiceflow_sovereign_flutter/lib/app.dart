import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:invoiceflow_sovereign_client/invoiceflow_sovereign_client.dart';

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
  final scheme = ColorScheme.fromSeed(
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
      borderRadius: BorderRadius.all(Radius.circular(2)));
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _bg,
    canvasColor: _bg,
    fontFamily: _body,
    visualDensity: VisualDensity.compact,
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
          letterSpacing: 0.3),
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
          letterSpacing: 0.2),
      contentTextStyle: TextStyle(color: _text, fontFamily: _body, fontSize: 13),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surface2,
      border: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: _border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: _border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: _amber, width: 1.4)),
      hintStyle: TextStyle(color: _muted, fontFamily: _body),
      labelStyle: TextStyle(color: _muted, fontFamily: _body, fontSize: 12),
      floatingLabelStyle: TextStyle(color: _amber, fontFamily: _mono, fontSize: 11),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _amber,
        foregroundColor: _inkOnAmber,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: square,
        textStyle: const TextStyle(
            fontFamily: _body, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.3),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _text,
        side: BorderSide(color: _border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: square,
        textStyle: const TextStyle(
            fontFamily: _body, fontWeight: FontWeight.w700, fontSize: 12, letterSpacing: 0.2),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _teal,
        shape: square,
        textStyle: const TextStyle(
            fontFamily: _body, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    ),
    textTheme: TextTheme(
      headlineMedium: TextStyle(
          color: _text,
          fontFamily: _display,
          fontSize: 47,
          height: 0.92,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5),
      headlineSmall: TextStyle(
          color: _text,
          fontFamily: _display,
          fontSize: 34,
          height: 0.95,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3),
      titleLarge: TextStyle(
          color: _text,
          fontFamily: _display,
          fontSize: 28,
          height: 1.0,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3),
      titleMedium: TextStyle(
          color: _text, fontFamily: _body, fontSize: 15, fontWeight: FontWeight.w700),
      titleSmall: TextStyle(
          color: _text, fontFamily: _body, fontSize: 13, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(color: _text, fontFamily: _body, fontSize: 14, height: 1.45),
      bodyMedium: TextStyle(color: _text, fontFamily: _body, fontSize: 13, height: 1.4),
      bodySmall: TextStyle(color: _muted, fontFamily: _body, fontSize: 11.5, height: 1.35),
      labelLarge: TextStyle(
          color: _text, fontFamily: _body, fontSize: 12, fontWeight: FontWeight.w700),
      labelMedium: TextStyle(
          color: _muted,
          fontFamily: _mono,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5),
      labelSmall: TextStyle(
          color: _muted,
          fontFamily: _mono,
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6),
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
  return h.length <= 16 ? h : '${h.substring(0, 12)}…${h.substring(h.length - 6)}';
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
  if (dt == 'non_invoice') return 'Non-invoice document';
  if (dt == 'scanned_image') return 'Scanned document (fail-closed)';
  return 'Unidentified document';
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
      'paid' => 'PAID (SEEDED HISTORY)',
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
                  letterSpacing: 0.25),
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
      child: Text(text,
          style: TextStyle(
              color: c,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              fontFamily: _mono)),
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
    final box = Container(
      decoration: BoxDecoration(
        color: color ?? _surface,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: borderColor ?? _border),
      ),
      padding: padding,
      child: child,
    );
    if (onTap == null) return box;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(2),
        onTap: onTap,
        child: box,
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
            child: Text(k,
                style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontFamily: _mono,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2)),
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
    return LayoutBuilder(builder: (context, c) {
      final titleBlock = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(subtitle!,
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4)),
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
    });
  }
}

void showSnack(BuildContext context, String msg, {bool error = false}) {
  final accent = error ? _red : _teal;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg,
          style: TextStyle(color: _text, fontFamily: _body, fontSize: 12.5)),
      backgroundColor: error ? _errorSurface : _surface2,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
        side: BorderSide(color: accent.withValues(alpha: 0.65)),
      ),
    ));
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
                TextField(
                  controller: ctrl,
                  maxLines: 3,
                  autofocus: true,
                  decoration: InputDecoration(hintText: hint),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Text(
                  helper ?? 'Mandatory reason (min $minLength characters). Recorded in the audit ledger.',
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
                      child: Text('Sovereignty attestation',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontSize: 22)),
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
                      Tag('local AI: ${lai['model_id']} · ${lai['runtime']}',
                          color: _teal),
                    if (lai != null)
                      Tag('${lai['parameters']} params · threshold ${lai['threshold']}',
                          color: _teal),
                    Tag('external_ai_calls: ${a['external_ai_calls'] ?? 0}'),
                    Tag('egress: ${a['egress_policy'] ?? '—'}'),
                    Tag('hosting: ${a['hosting'] ?? '—'}', color: _amber),
                    Tag('air_gapped_profile: ${a['air_gapped_profile'] ?? '—'}', color: _muted),
                    Tag('transport_tls: ${a['transport_tls'] ?? '—'}', color: _muted),
                    Tag('sig: ${a['pqc_signature'] ?? '—'}', color: _violet),
                    Tag('kem: ${a['pqc_kem'] ?? '—'}', color: _violet),
                    Tag('aead: ${a['aead'] ?? '—'}', color: _violet),
                    Tag('chain: ${a['hash_chain'] ?? '—'}'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  a['honesty_note']?.toString() ??
                      'Hosted demo is zero-external-AI-egress on Serverpod Cloud (Frankfurt, EU); it is not air-gapped. Transport TLS is platform-controlled.',
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.45),
                ),
                if (a['ledger'] != null) ...[
                  const SizedBox(height: 8),
                  KV('Ledger head',
                      'seq ${a['ledger']['head_seq']} · ${shortHash(a['ledger']['head_entry_hash']?.toString())}',
                      mono: true),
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
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = widget.state;
        _palette = s.lightMode ? _lightPalette : _darkPalette;
        return MaterialApp(
          title: 'InvoiceFlow Sovereign',
          debugShowCheckedModeBanner: false,
          theme: buildSovereignTheme(),
          home: !s.loggedIn ? _LoginScreen(state: s) : _HomeShell(state: s),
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
// Login
// ---------------------------------------------------------------------------
class _LoginScreen extends StatelessWidget {
  final AppState state;
  const _LoginScreen({required this.state});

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
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: LayoutBuilder(builder: (context, c) {
                    final wide = c.maxWidth >= 900;
                    final right = _rolePanel(context);
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 11, child: _brandPanel(context)),
                          const SizedBox(width: 32),
                          Expanded(flex: 9, child: right),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _brandHeader(),
                        const SizedBox(height: 16),
                        right,
                        const SizedBox(height: 22),
                        _brandPanel(context, includeHeader: false),
                      ],
                    );
                  }),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 8,
              child: _ThemeToggle(state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sealMark({double size = 42}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _amber, width: 2),
        ),
        alignment: Alignment.center,
        child: Text('IF',
            style: TextStyle(
                fontFamily: _display,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.32,
                letterSpacing: 1,
                color: _amber)),
      );

  Widget _brandHeader() {
    return Row(
      children: [
        _sealMark(),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('INVOICEFLOW',
                style: TextStyle(
                    fontFamily: _display,
                    fontSize: 22,
                    height: 0.95,
                    fontWeight: FontWeight.w800,
                    color: _text,
                    letterSpacing: 0.6)),
            const SizedBox(height: 4),
            Row(children: [
              Tag('SOVEREIGN', color: _amber),
              const SizedBox(width: 7),
              Text('EVIDENCE CUSTODY / UNIT 01',
                  style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: _muted.withValues(alpha: 0.9))),
            ]),
          ],
        ),
      ],
    );
  }

  Widget _brandPanel(BuildContext context, {bool includeHeader = true}) {
    final narrow = MediaQuery.of(context).size.width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (includeHeader) ...[
          _brandHeader(),
          const SizedBox(height: 38),
        ],
        Text('EVIDENCE INTAKE\nWITHOUT EXTERNAL\nAI EGRESS.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: narrow ? 34 : 58,
                height: 0.92,
                letterSpacing: 0.2,
                color: _text)),
        const SizedBox(height: 18),
        Text(
          'Every invoice enters as sealed evidence. Deterministic controls and a compact local distilled CPU model screen the record; every decision is hash-chained, signed for post-quantum verification, and locked to the audit trail.',
          style: TextStyle(color: _muted, fontSize: 14, height: 1.55),
        ),
        const SizedBox(height: 22),
        Wrap(spacing: 6, runSpacing: 6, children: [
          Tag('engine deterministic-rules-v1', color: _teal),
          Tag('local AI distilled semantic guard (CPU)', color: _teal),
          Tag('local AI: 262,242 params · threshold 0.70', color: _teal),
          Tag('ledger SHA-256 chain', color: _teal),
          Tag('signatures Ed25519 + ML-DSA-65', color: _violet),
          Tag('archive AES-256-GCM + X25519/ML-KEM-768', color: _violet),
          Tag('zero external AI calls', color: _green),
        ]),
        const SizedBox(height: 22),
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
                    'HOSTED DEMO · Serverpod Cloud (Frankfurt, EU) · not air-gapped · Transport TLS platform-controlled · true air-gap uses the self-hosted profile.',
                    style: TextStyle(
                        color: _muted,
                        fontFamily: _mono,
                        fontSize: 10.5,
                        height: 1.55),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _rolePanel(BuildContext context) {
    Widget roleButton(
        String role, String number, String title, String desc, IconData icon, Color color) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Semantics(
          button: true,
          excludeSemantics: true,
          label: 'Enter demo as $title ($desc)',
          child: InkWell(
            borderRadius: BorderRadius.circular(2),
            onTap: state.busy ? null : () => state.login(role),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
              decoration: BoxDecoration(
                color: _surface2,
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      border: Border.all(color: color.withValues(alpha: 0.5)),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(number,
                              style: TextStyle(
                                  color: color,
                                  fontFamily: _mono,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 7),
                          Text(title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 14)),
                        ]),
                        const SizedBox(height: 3),
                        Text(desc,
                            style: TextStyle(
                                color: _muted,
                                fontFamily: _mono,
                                fontSize: 9.5,
                                height: 1.35)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_forward, color: color.withValues(alpha: 0.8), size: 17),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      color: _surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: _border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Tag('DEMO ACCESS', color: _amber),
                  const Spacer(),
                  if (state.busy)
                    SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: _amber)),
                ]),
                const SizedBox(height: 10),
                Text('Enter the custody console',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontSize: 30)),
                const SizedBox(height: 5),
                Text(
                  'One click issues a real server-verified session with role-scoped RBAC. Seeded accounts · opaque tokens · 7 day expiry.',
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.45),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                roleButton('operator', '01', 'Operator',
                    'operator@demo.invoiceflow.local · ingest & triage',
                    Icons.assignment_ind_outlined, _teal),
                roleButton('manager', '02', 'Finance Manager',
                    'manager@demo.invoiceflow.local · approve, waive & lock baselines',
                    Icons.fact_check_outlined, _amber),
                roleButton('auditor', '03', 'Auditor',
                    'auditor@demo.invoiceflow.local · verify ledger & export bundles',
                    Icons.verified_outlined, _violet),
                const SizedBox(height: 2),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                  decoration: BoxDecoration(
                    color: _surface2,
                    borderRadius: BorderRadius.circular(2),
                    border: Border(left: BorderSide(color: _amber, width: 3)),
                  ),
                  child: Text(
                    'EVALUATOR ROUTE (60s): ① Finance Manager → open INV-4200 (\$420 bank swap) ② Auditor Console → Verify chain ③ Export invoice → Send to offline verifier → PASS → Tamper 1 char → FAIL',
                    style: TextStyle(
                        color: _muted, fontFamily: _mono, fontSize: 9.5, height: 1.55),
                  ),
                ),
                if (state.error != null) ...[
                  const SizedBox(height: 8),
                  Text(state.error!, style: TextStyle(color: _red, fontSize: 12)),
                ],
                const SizedBox(height: 10),
                Text(
                  'Seeded demo accounts. RBAC is enforced server-side on every endpoint.',
                  style: TextStyle(color: _muted, fontSize: 10.5),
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
// Shell
// ---------------------------------------------------------------------------
class _HomeShell extends StatefulWidget {
  final AppState state;
  const _HomeShell({required this.state});
  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final tabs = <_NavTab>[
      const _NavTab('01', 'Intake register'),
      const _NavTab('02', 'Ingest & demo'),
      const _NavTab('03', 'Approval queue'),
      const _NavTab('04', 'Auditor console'),
    ];

    final body = !s.initialized
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (s.busy) ...[
                    CircularProgressIndicator(color: _amber, strokeWidth: 2),
                    const SizedBox(height: 16),
                    const Text('Waking custody console…',
                        style: TextStyle(
                            fontFamily: _display,
                            fontWeight: FontWeight.w700,
                            fontSize: 22,
                            letterSpacing: 0.4)),
                    const SizedBox(height: 6),
                    Text(
                      'Loading sealed demo state from Serverpod Cloud. The Starter plan may cold-start for 10–20s.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                    ),
                  ] else ...[
                    Icon(Icons.error_outline, color: _amber, size: 34),
                    const SizedBox(height: 10),
                    Text(s.error ?? 'Could not load demo state.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _muted)),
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
        : switch (index) {
            0 => DashboardScreen(state: s, onOpenTab: (i) => setState(() => index = i), onOpenInvoice: _openInvoice),
            1 => IngestScreen(state: s, onOpenInvoice: _openInvoice),
            2 => QueueScreen(state: s, onOpenInvoice: _openInvoice),
            _ => AuditorScreen(state: s, onOpenInvoice: _openInvoice),
          };

    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 980;
      final rail = _buildRail(context, s, tabs);
      final topBar = _buildTopBar(context, s, tabs[index].label, wide);

      return Scaffold(
        drawer: wide
            ? null
            : Drawer(
                width: 292,
                backgroundColor: _bg,
                child: SafeArea(child: rail),
              ),
        body: Row(
          children: [
            if (wide) SizedBox(width: 226, child: rail),
            Expanded(
              child: Column(
                children: [
                  topBar,
                  if (s.error != null)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _errorSurface,
                        border: Border(
                          bottom: BorderSide(color: _errorBorder),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: _red, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(s.error!,
                                style: TextStyle(color: _text, fontSize: 12)),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, size: 15, color: _muted),
                            onPressed: s.clearError,
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                          ),
                        ],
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
                            horizontal: wide ? 26 : 14, vertical: wide ? 20 : 16),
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
    });
  }

  Widget _sealMark({double size = 34}) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _amber, width: 2),
        ),
        alignment: Alignment.center,
        child: Text('IF',
            style: TextStyle(
                fontFamily: _display,
                fontWeight: FontWeight.w800,
                fontSize: size * 0.32,
                letterSpacing: 0.8,
                color: _amber)),
      );

  Widget _buildRail(BuildContext context, AppState s, List<_NavTab> tabs) {
    int? countFor(int i) {
      if (i == 0) return s.invoices.length;
      if (i == 2) {
        return (s.metrics['needs_review'] as int? ?? 0) +
            (s.metrics['awaiting_approval'] as int? ?? 0);
      }
      if (i == 3 && s.metrics['ledger_entries'] is int) {
        return s.metrics['ledger_entries'] as int;
      }
      return null;
    }

    return Container(
      decoration: BoxDecoration(
        color: _rail,
        border: Border(right: BorderSide(color: _border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sealMark(),
                const SizedBox(height: 12),
                Text('INVOICEFLOW\nSOVEREIGN',
                    style: TextStyle(
                        fontFamily: _display,
                        fontWeight: FontWeight.w800,
                        fontSize: 23,
                        height: 0.92,
                        letterSpacing: 0.5,
                        color: _text)),
                const SizedBox(height: 7),
                Text('EVIDENCE CUSTODY / UNIT 01',
                    style: TextStyle(
                        fontFamily: _mono,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: _muted)),
              ],
            ),
          ),
          Divider(color: _border, height: 1),
          const SizedBox(height: 10),
          for (var i = 0; i < tabs.length; i++)
            Semantics(
              button: true,
              excludeSemantics: true,
              selected: i == index,
              label: '${tabs[i].number} ${tabs[i].label}',
              child: InkWell(
                onTap: () => setState(() => index = i),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        width: 4,
                        color: i == index ? _amber : Colors.transparent,
                      ),
                    ),
                    gradient: i == index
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
                      Text(tabs[i].number,
                          style: TextStyle(
                              fontFamily: _mono,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: i == index ? _amber : _mutedDim)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tabs[i].label,
                          style: TextStyle(
                            color: i == index ? _text : _muted,
                            fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (countFor(i) != null)
                        Text('${countFor(i)}',
                            style: TextStyle(
                                fontFamily: _mono,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: _muted)),
                    ],
                  ),
                ),
              ),
            ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: _border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.user?['display_name']?.toString() ?? 'Demo user',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                const SizedBox(height: 3),
                Text((s.role ?? '').toUpperCase(),
                    style: TextStyle(
                        fontFamily: _mono,
                        color: _amber,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8)),
                const SizedBox(height: 8),
                Text('Session sealed · 7 day expiry',
                    style: TextStyle(fontFamily: _mono, fontSize: 8.5, color: _muted)),
                const SizedBox(height: 2),
                Text('Hosted demo · not air-gapped',
                    style: TextStyle(fontFamily: _mono, fontSize: 8.5, color: _amber)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => s.logout(),
                    icon: const Icon(Icons.logout, size: 14),
                    label: const Text('Switch role'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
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

  Widget _buildTopBar(BuildContext context, AppState s, String pageLabel, bool wide) {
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
                    child: Text(pageLabel,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontFamily: _display,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3)),
                  ),
                  if (s.busy)
                    Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2, color: _amber)),
                    ),
                  _ThemeToggle(s),
                  IconButton(
                    tooltip: 'Refresh',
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
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                child: Row(
                  children: [
                    Text('MERIDIAN COMPONENTS · USD',
                        style: TextStyle(
                            fontFamily: _mono,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: _muted)),
                    const SizedBox(width: 12),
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
          Text('MERIDIAN COMPONENTS · USD',
              style: TextStyle(
                  fontFamily: _body,
                  fontWeight: FontWeight.w700,
                  fontSize: 10.5,
                  letterSpacing: 0.4,
                  color: _text)),
          const SizedBox(width: 14),
          Container(width: 1, height: 20, color: _border),
          const SizedBox(width: 14),
          Text('$pageLabel · evidence custody',
              style: TextStyle(fontFamily: _body, fontSize: 10.5, color: _muted)),
          const Spacer(),
          if (s.busy)
            Padding(
              padding: EdgeInsets.only(right: 8),
              child: SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _amber)),
            ),
          for (final p in pills) ...[
            p,
            const SizedBox(width: 8),
          ],
          _ThemeToggle(s),
          IconButton(
            tooltip: 'Refresh',
            onPressed: s.busy ? null : () => s.refreshAll(),
            icon: Icon(Icons.refresh, color: _muted, size: 19),
          ),
        ],
      ),
    );
  }

  Future<void> _openInvoice(int id) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => InvoiceDetailScreen(state: widget.state, invoiceId: id),
    ));
    if (mounted) await widget.state.refreshAll();
  }
}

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
      child: Text(label,
          style: TextStyle(
              fontFamily: _mono,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: color)),
    );
  }
}

// ---------------------------------------------------------------------------
// Dashboard
// ---------------------------------------------------------------------------
class DashboardScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final m = state.metrics;
    final invoices = state.invoices;
    final needs = invoices.where((i) => i['status'] == 'needs_review').toList();
    final awaiting = invoices.where((i) => i['status'] == 'awaiting_approval').toList();
    final recent = invoices.take(8).toList();
    final bankDrift = invoices.where((i) => _issueTokens(i).contains('bank_detail_drift')).length;
    final semantic = _semanticSignal(invoices);
    final total = m['total_invoices'] ?? invoices.length;
    final ledger = state.attestation?['ledger'];
    final ledgerHead = ledger is Map ? ledger['head_entry_hash']?.toString() : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(builder: (context, c) {
          final narrow = c.maxWidth < 680;
          final title = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Evidence intake',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: c.maxWidth < 560 ? 37 : 47)),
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
            children: [Expanded(child: title), const SizedBox(width: 16), action],
          );
        }),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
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
            children: [for (final card in cards) SizedBox(width: w, child: card)],
          );
        }),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 1000;
          final register = _evidenceRegister(context, recent, invoices.length, ledgerHead);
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
          return Column(children: [register, const SizedBox(height: 14), right]);
        }),
        const SizedBox(height: 22),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 920;
          final queues = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _QueueList(
                title: 'Needs review',
                subtitle: 'Deterministic holds — manager waiver, baseline verify, or reject',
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
                    Row(children: [
                      Icon(Icons.timeline, color: _teal, size: 18),
                      SizedBox(width: 8),
                      Text('What is different here',
                          style: TextStyle(
                              fontFamily: _display,
                              fontWeight: FontWeight.w700,
                              fontSize: 20)),
                    ]),
                    const SizedBox(height: 10),
                    _bullet('No third-party AI processor ever sees invoice data — deterministic rules plus a local distilled CPU screen; zero external AI calls.'),
                    _bullet('Bank-account swap on an established vendor blocks even a \$420 invoice below the auto-approval threshold.'),
                    _bullet('Deterministic patterns plus local semantic screening catch hidden and paraphrased instruction-override attempts.'),
                    _bullet('Audit ledger is hash-chained; checkpoints and exports are signed with Ed25519 + ML-DSA-65 and verify offline.'),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
                      decoration: BoxDecoration(
                        color: _surface2,
                        border: Border(left: BorderSide(color: _amber, width: 3)),
                      ),
                      child: Text(
                        'EVALUATOR ROUTE: ① Finance Manager → open INV-4200 (\$420 bank swap) ② Auditor console → verify chain ③ Export invoice → offline verifier → PASS → Tamper 1 char → FAIL',
                        style: TextStyle(
                            color: _muted, fontFamily: _mono, fontSize: 9.5, height: 1.55),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          return wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 11, child: queues),
                  const SizedBox(width: 16),
                  Expanded(flex: 10, child: side),
                ])
              : Column(children: [queues, const SizedBox(height: 14), side]);
        }),
      ],
    );
  }

  Widget _evidenceRegister(BuildContext context, List<Map<String, dynamic>> recent,
      int total, String? ledgerHead) {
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
                left: BorderSide(width: 4, color: active ? _amber : Colors.transparent),
                bottom: BorderSide(color: _border),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text('#${inv['id']} · ${inv['po_number'] ?? '—'}',
                      style: TextStyle(
                          fontFamily: _mono, fontSize: 9.5, color: _muted)),
                  const Spacer(),
                  Text(amount,
                      style: const TextStyle(
                          fontFamily: _mono, fontWeight: FontWeight.w700, fontSize: 12)),
                ]),
                const SizedBox(height: 4),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                        if (reason.isNotEmpty)
                          Text(reason,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: _muted, fontSize: 10)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(inv['status']?.toString()),
                ]),
                if (tokens.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Wrap(spacing: 5, runSpacing: 5, children: [
                    for (final t in tokens.take(2)) Tag(t, color: _ruleColor(t)),
                  ]),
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
              left: BorderSide(width: 4, color: active ? _amber : Colors.transparent),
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
                    Text('#${inv['id']}',
                        style: TextStyle(
                            fontFamily: _mono,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                            color: _text)),
                    const SizedBox(height: 2),
                    Text('${inv['po_number'] ?? '—'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontFamily: _mono, fontSize: 8.5, color: _muted)),
                  ],
                ),
              ),
              Expanded(
                flex: 27,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(invoiceTitle(inv),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11.5)),
                    Text(vendorTitle(inv),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 9.5, color: _muted)),
                  ],
                ),
              ),
              Expanded(
                flex: 30,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tokens.isEmpty)
                      Text('controls passed',
                          style: TextStyle(
                              fontFamily: _mono, fontSize: 9.5, color: _teal))
                    else
                      Wrap(spacing: 5, runSpacing: 4, children: [
                        for (final t in tokens.take(2)) Tag(t, color: _ruleColor(t)),
                      ]),
                    if (reason.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(reason,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontFamily: _mono, fontSize: 8.5, color: _muted)),
                    ],
                  ],
                ),
              ),
              Expanded(
                flex: 30,
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: StatusChip(inv['status']?.toString())),
              ),
              Expanded(
                flex: 15,
                child: Text(amount,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        fontFamily: _mono, fontWeight: FontWeight.w700, fontSize: 11.5)),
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
            child: Row(children: [
              Text('EVIDENCE REGISTER',
                  style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: _text)),
              const Spacer(),
              Text('newest custody first',
                  style: TextStyle(fontFamily: _mono, fontSize: 9, color: _muted)),
            ]),
          ),
          if (!isCompact)
            Container(
              color: _tableHead,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: const Row(children: [
                Expanded(flex: 18, child: _TableHead('CASE / PO')),
                Expanded(flex: 27, child: _TableHead('INVOICE / VENDOR')),
                Expanded(flex: 30, child: _TableHead('CONTROL FIRED')),
                Expanded(flex: 30, child: _TableHead('STATE')),
                Expanded(
                    flex: 15,
                    child: _TableHead('AMOUNT', align: TextAlign.right)),
              ]),
            ),
          if (recent.isEmpty)
            Padding(
              padding: EdgeInsets.all(18),
              child: Text('No invoices yet. Ingest a document or try a demo fixture.',
                  style: TextStyle(color: _muted, fontSize: 12)),
            )
          else
            for (var i = 0; i < recent.length; i++) row(recent[i], i),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: _border)),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 5,
              children: [
                Text('Showing ${recent.length} of $total · sealed rows keep their column position',
                    style: TextStyle(color: _muted, fontSize: 9.5)),
                Text('ledger_head ${shortHash(ledgerHead)}',
                    style: TextStyle(
                        fontFamily: _mono, fontSize: 9, color: _teal)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _semanticSealCard(BuildContext context, _SemanticSignal semantic, Map<String, dynamic>? attestation) {
    final localAi = attestation?['local_ai_model'];
    final lai = localAi is Map ? Map<String, dynamic>.from(localAi) : null;
    final threshold = lai?['threshold'] is num
        ? (lai!['threshold'] as num).toStringAsFixed(2)
        : '0.70';
    final modelId = lai?['model_id']?.toString() ?? 'SemanticGuard-Distil-v1';
    final params = lai?['parameters']?.toString() ?? '262,242';
    final probability = semantic.probability;
    final widthFactor = probability == null ? 0.02 : probability.clamp(0.02, 1.0);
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
                Row(children: [
                  Expanded(
                    child: Text('SEAL · LOCAL SEMANTIC SCREEN',
                        style: TextStyle(
                            fontFamily: _mono,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: _muted)),
                  ),
                  if (semantic.invoiceNumber != null)
                    Tag(semantic.invoiceNumber!, color: _amber),
                ]),
                const SizedBox(height: 8),
                Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(probability == null ? '—' : probability.toStringAsFixed(3),
                      style: TextStyle(
                          fontFamily: _display,
                          fontWeight: FontWeight.w800,
                          fontSize: 46,
                          height: 0.9,
                          color: _amber)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 3),
                      child: Text('attack probability · threshold from attestation',
                          style: TextStyle(
                              fontFamily: _mono, fontSize: 9.5, color: _muted)),
                    ),
                  ),
                ]),
                const SizedBox(height: 5),
                Text('threshold $threshold',
                    style: TextStyle(
                        fontFamily: _mono, fontSize: 9, color: _muted)),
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
                _MetaLine('signals', semantic.signals.isEmpty ? '—' : semantic.signals.join(' · ')),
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

  Widget _custodyEventsCard(BuildContext context, List<Map<String, dynamic>> entries, String? ledgerHead) {
    final sorted = List<Map<String, dynamic>>.from(entries)
      ..sort((a, b) => ((a['seq'] as num?) ?? 0).compareTo((b['seq'] as num?) ?? 0));
    final latest = sorted.reversed.take(3).toList();
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text('CHAIN OF CUSTODY',
                  style: TextStyle(
                      fontFamily: _mono,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: _muted)),
            ),
            Text('${entries.length} entries',
                style: TextStyle(fontFamily: _mono, fontSize: 8.5, color: _muted)),
          ]),
          const SizedBox(height: 9),
          if (latest.isEmpty)
            Text('No audit entries loaded.', style: TextStyle(color: _muted, fontSize: 11.5))
          else
            for (final e in latest) ...[
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: _border)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(
                    width: 64,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('#${e['seq']}',
                          style: TextStyle(
                              fontFamily: _mono,
                              fontWeight: FontWeight.w700,
                              fontSize: 9.5,
                              color: _text)),
                      Text(_timeOnly(e['created_at']?.toString()),
                          style: TextStyle(
                              fontFamily: _mono, fontSize: 8.5, color: _muted)),
                    ]),
                  ),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e['action']?.toString() ?? '—',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
                      const SizedBox(height: 2),
                      Text(e['reasoning']?.toString() ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _muted, fontSize: 9.5, height: 1.35)),
                      const SizedBox(height: 2),
                      Text('${e['actor'] ?? '—'} · conf ${(e['confidence'] is num) ? (e['confidence'] as num).toStringAsFixed(2) : e['confidence'] ?? '—'}',
                          style: TextStyle(
                              fontFamily: _mono, fontSize: 8, color: _muted)),
                    ]),
                  ),
                ]),
              ),
            ],
          const SizedBox(height: 9),
          Row(children: [
            Text('HEAD HASH',
                style: TextStyle(fontFamily: _mono, fontSize: 8.5, color: _muted)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(shortHash(ledgerHead),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: _mono, fontSize: 9, color: _teal)),
            ),
          ]),
        ],
      ),
    );
  }

  List<String> _issueTokens(Map<String, dynamic> inv) {
    final issues = inv['issues'] as List? ?? const [];
    return issues
        .map((e) {
          final m = e as Map;
          return (m['rule_fired'] ?? m['ruleFired'] ?? m['check'] ?? '').toString();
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
        final token = (issue['rule_fired'] ?? issue['ruleFired'] ?? '').toString();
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
              : sm.group(1)!.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }
      }
    }
    return _SemanticSignal(count: count, probability: probability, invoiceNumber: invoiceNumber, signals: signals);
  }

  Color _ruleColor(String token) {
    if (token == 'auto_approve' || token == 'po_match' || token == 'line_items_match') return _teal;
    if (token == 'new_vendor_verification' || token == 'new_vendor') return _violet;
    if (token == 'prompt_injection_check' || token == 'semantic_injection_check') return _red;
    if (token.contains('drift') || token.contains('injection') || token.contains('duplicate') || token.contains('mismatch')) return _red;
    if (token.contains('review') || token.contains('unavailable') || token.contains('verification')) return _amber;
    return _muted;
  }

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 6), color: _teal),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text,
                    style: TextStyle(color: _muted, fontSize: 11.5, height: 1.45))),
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
  Widget build(BuildContext context) => Text(text,
      textAlign: align,
      style: TextStyle(
          fontFamily: _mono,
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: _muted));
}

class _MetaLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _MetaLine(this.label, this.value, {this.valueColor});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 104,
            child: Text(label.toUpperCase(),
                style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: _muted)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontFamily: _mono,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? _text)),
          ),
        ]),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: _muted,
                        fontFamily: _mono,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9)),
                const SizedBox(height: 5),
                Text(value,
                    style: TextStyle(
                        fontFamily: _display,
                        fontSize: 31,
                        height: 0.9,
                        fontWeight: FontWeight.w800,
                        color: _text)),
                const SizedBox(height: 3),
                Text(caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _muted, fontSize: 9.5, height: 1.35)),
              ],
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
                    Text(title,
                        style: const TextStyle(
                            fontFamily: _display,
                            fontWeight: FontWeight.w700,
                            fontSize: 21,
                            height: 1.0)),
                    Text(subtitle, style: TextStyle(color: _muted, fontSize: 10.5)),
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
              child: Text('Queue empty.', style: TextStyle(color: _muted, fontSize: 12.5)),
            )
          else
            for (final inv in items)
              InkWell(
                borderRadius: BorderRadius.circular(2),
                onTap: () => onOpenInvoice(inv['id'] as int),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                            Text(
                              _queueReason(inv),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: _muted, fontFamily: _mono, fontSize: 9.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(amountLabel(inv),
                          style: const TextStyle(
                              fontFamily: _mono,
                              fontWeight: FontWeight.w700,
                              fontSize: 11)),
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
    final tokens = issues.map((e) {
      final m = e as Map;
      return (m['rule_fired'] ?? m['ruleFired'] ?? m['check'] ?? '').toString();
    }).where((e) => e.isNotEmpty).toList();
    if (tokens.isNotEmpty) return tokens.join(' · ');
    final req = inv['approval_request'];
    if (req is Map) return approvalRouteLabel(Map<String, dynamic>.from(req));
    return inv['status'].toString();
  }
}

// ---------------------------------------------------------------------------
// Ingest & Demo
// ---------------------------------------------------------------------------
class IngestScreen extends StatefulWidget {
  final AppState state;
  final ValueChanged<int> onOpenInvoice;
  const IngestScreen({super.key, required this.state, required this.onOpenInvoice});
  @override
  State<IngestScreen> createState() => _IngestScreenState();
}

class _IngestScreenState extends State<IngestScreen> {
  final _fileName = TextEditingController(text: 'uploaded_invoice.json');
  final _content = TextEditingController();
  bool _running = false;

  @override
  void dispose() {
    _fileName.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _runDemo(String id) async {
    if (_running) return;
    setState(() => _running = true);
    try {
      final d = await widget.state.ingestDemo(id);
      final invId = (d['invoice'] as Map)['id'] as int;
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => InvoiceDetailScreen(state: widget.state, invoiceId: invId),
      ));
      if (mounted) await widget.state.refreshAll();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _upload() async {
    if (_running) return;
    if (_content.text.trim().isEmpty) {
      showSnack(context, 'Paste invoice JSON or text content first.', error: true);
      return;
    }
    setState(() => _running = true);
    try {
      final d = await widget.state.uploadText(_fileName.text.trim(), _content.text);
      final invId = (d['invoice'] as Map)['id'] as int;
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => InvoiceDetailScreen(state: widget.state, invoiceId: invId),
      ));
      if (mounted) await widget.state.refreshAll();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Ingest evidence & demo fixtures',
          subtitle: 'Each action runs the rules pipeline and local semantic screen live, then appends to the hash-chained ledger.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 980;
          final demo = AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.science_outlined, color: _teal, size: 19),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Run a demo invoice',
                        style: TextStyle(
                            fontFamily: _display,
                            fontWeight: FontWeight.w700,
                            fontSize: 23)),
                  ),
                  if (_running)
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: _teal),
                    ),
                ]),
                const SizedBox(height: 4),
                Text(
                  'Attacks are clearly labelled. Re-running a fixture can legitimately trigger duplicate_detected.',
                  style: TextStyle(color: _muted, fontSize: 11.5),
                ),
                const SizedBox(height: 12),
                for (final f in widget.state.fixtures)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 10, 10, 10),
                      decoration: BoxDecoration(
                        color: f['id'].toString().contains('attack') || f['id'] == 'bank_swap_420'
                            ? _amber.withValues(alpha: 0.045)
                            : _surface2,
                        borderRadius: BorderRadius.circular(2),
                        border: Border(
                          left: BorderSide(
                              color: f['label'].toString().startsWith('ATTACK') ? _amber : _border,
                              width: 3),
                          top: BorderSide(color: _border),
                          right: BorderSide(color: _border),
                          bottom: BorderSide(color: _border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f['label'].toString(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700, fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(f['description'].toString(),
                                    style: TextStyle(
                                        color: _muted, fontSize: 10.5, height: 1.38)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: _running ? null : () => _runDemo(f['id'] as String),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                              textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                            child: const Text('Run'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );

          final upload = AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.upload_file_outlined, color: _violet, size: 18),
                  SizedBox(width: 8),
                  Text('Paste an invoice document',
                      style: TextStyle(
                          fontFamily: _display,
                          fontWeight: FontWeight.w700,
                          fontSize: 23)),
                ]),
                const SizedBox(height: 6),
                Text(
                  'JSON fixtures and structured plain text are parsed deterministically. Binary PDFs and image scans fail closed with local_engine_unavailable — no external AI call is ever made.',
                  style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _fileName,
                  decoration: const InputDecoration(labelText: 'File name', hintText: 'invoice.json'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _content,
                  maxLines: 12,
                  style: const TextStyle(fontFamily: _mono, fontSize: 12),
                  decoration: const InputDecoration(
                    labelText: 'Document content (JSON or plain text)',
                    hintText: '{\n  "vendor_name": "Acme",\n  "invoice_number": "INV-1",\n  "amount": "240.00",\n  "po_number": "PO-1001",\n  "line_items": [...]\n}',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    FilledButton.icon(
                      onPressed: _running ? null : _upload,
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: const Text('Run evidence pipeline'),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        _fileName.text = 'custom_clean.json';
                        _content.text = const JsonEncoder.withIndent('  ').convert({
                          'vendor_name': 'Meridian Components',
                          'invoice_number': 'INV-8801',
                          'invoice_date': '2026-12-18',
                          'currency': 'USD',
                          'amount': '260.00',
                          'po_number': 'PO-9101',
                          'bank_name': 'First National Bank',
                          'bank_account': '1234567890',
                          'line_items': [
                            {
                              'description': 'Widget A',
                              'quantity': 1,
                              'unit_price': '260.00',
                              'total': '260.00'
                            }
                          ]
                        });
                      },
                      child: const Text('Insert sample JSON'),
                    ),
                  ],
                ),
              ],
            ),
          );

          return wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 11, child: demo),
                  const SizedBox(width: 16),
                  Expanded(flex: 10, child: upload),
                ])
              : Column(children: [demo, const SizedBox(height: 16), upload]);
        }),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Approval queue
// ---------------------------------------------------------------------------
class QueueScreen extends StatelessWidget {
  final AppState state;
  final ValueChanged<int> onOpenInvoice;
  const QueueScreen({super.key, required this.state, required this.onOpenInvoice});

  @override
  Widget build(BuildContext context) {
    final awaiting = state.invoices.where((i) => i['status'] == 'awaiting_approval').toList();
    final needs = state.invoices.where((i) => i['status'] == 'needs_review').toList();
    final manager = state.isManager;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'Approval & exception queue',
          subtitle: manager
              ? 'Finance Manager: approve/reject routed invoices, waive holds with mandatory reason, verify legacy bank baseline.'
              : 'Read-only for ${state.role}. Switch to Finance Manager to approve, waive, or verify baselines.',
        ),
        if (!manager) ...[
          const SizedBox(height: 12),
          AppCard(
            color: _amber.withValues(alpha: 0.06),
            child: Row(children: [
              Icon(Icons.lock_outline, color: _amber, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Action buttons are disabled for your role. RBAC is enforced server-side as well.',
                    style: TextStyle(color: _muted, fontSize: 12.5)),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 16),
        SectionTitle('Awaiting approval', subtitle: 'Tiered amount rules and new-vendor review'),
        const SizedBox(height: 10),
        if (awaiting.isEmpty)
          AppCard(child: Text('No invoices awaiting approval.', style: TextStyle(color: _muted)))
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
                      onPressed: () async {
                        final req = inv['approval_request'];
                        final ok = await confirmApprove(
                          context,
                          title: '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                          subtitle:
                              '${amountLabel(inv)} · ${req is Map ? approvalRouteLabel(Map<String, dynamic>.from(req)) : inv['status']}',
                        );
                        if (!ok || !context.mounted) return;
                        try {
                          await state.approve(inv['id'] as int);
                          if (context.mounted) showSnack(context, 'Approved — moved to simulated payment.');
                        } catch (e) {
                          if (context.mounted) showSnack(context, e.toString(), error: true);
                        }
                      },
                      child: const Text('Approve'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          foregroundColor: _red, side: BorderSide(color: _red)),
                      onPressed: () async {
                        final reason = await askReason(
                          context,
                          title: 'Reject invoice',
                          hint: 'Why is this invoice rejected?',
                          minLength: 5,
                          confirmLabel: 'Reject',
                        );
                        if (reason == null || !context.mounted) return;
                        try {
                          await state.reject(inv['id'] as int, reason);
                          if (context.mounted) showSnack(context, 'Invoice rejected.');
                        } catch (e) {
                          if (context.mounted) showSnack(context, e.toString(), error: true);
                        }
                      },
                      child: const Text('Reject'),
                    ),
                  ],
                ],
              ),
            ),
        const SizedBox(height: 20),
        SectionTitle('Needs review', subtitle: 'Deterministic holds: bank drift, prompt injection, duplicates, arithmetic, legacy baseline'),
        const SizedBox(height: 10),
        if (needs.isEmpty)
          AppCard(child: Text('No exception holds.', style: TextStyle(color: _muted)))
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
                      onPressed: () async {
                        final reason = await askReason(
                          context,
                          title: 'Waive hold — ${inv['invoice_number']}',
                          hint: 'Record the verification you performed (e.g. called vendor on known number).',
                          minLength: 10,
                          helper:
                              'Mandatory reason (min 10 chars). Creates a waiver record and audit entries; prior evidence is never altered.',
                          confirmLabel: 'Waive hold',
                        );
                        if (reason == null || !context.mounted) return;
                        try {
                          await state.waive(inv['id'] as int, reason);
                          if (context.mounted) showSnack(context, 'Hold waived with recorded reason.');
                        } catch (e) {
                          if (context.mounted) showSnack(context, e.toString(), error: true);
                        }
                      },
                      child: const Text('Waive…'),
                    ),
                  ],
                ],
              ),
            ),
        const SizedBox(height: 20),
        SectionTitle('Vendor bank baselines', subtitle: 'Established vendors carry a locked bank fingerprint; legacy vendors need one-time verification'),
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
                        Row(children: [
                          Text(v['name'].toString(),
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(width: 8),
                          Tag(v['bank_baseline_status'].toString(),
                              color: v['bank_baseline_status'] == 'locked' ? _green : _amber),
                          if (v['is_established'] == true) ...[
                            const SizedBox(width: 6),
                            Tag('ESTABLISHED', color: _teal),
                          ],
                        ]),
                        const SizedBox(height: 5),
                        Text(
                          'Bank: ${v['bank_name'] ?? '—'} · acct ••••${v['bank_account_last4'] ?? '—'} · fingerprint ${shortHash(v['bank_fingerprint']?.toString())}',
                          style: TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (manager && v['bank_baseline_status'] != 'locked' && v['is_established'] == true) ...[
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: () async {
                        try {
                          await state.verifyBaseline(v['id'] as int);
                          if (context.mounted) showSnack(context, 'Bank baseline verified and locked for ${v['name']}.');
                        } catch (e) {
                          if (context.mounted) showSnack(context, e.toString(), error: true);
                        }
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
  const _QueueActionCard({required this.inv, required this.color, required this.actions});
  @override
  Widget build(BuildContext context) {
    final issues = inv['issues'] as List? ?? const [];
    final tokens = issues.map((e) {
      final m = e as Map;
      return (m['rule_fired'] ?? m['ruleFired'] ?? m['check'] ?? '').toString();
    }).where((e) => e.isNotEmpty).toList();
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
                    Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text('${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      StatusChip(inv['status']?.toString()),
                      Tag(amountLabel(inv), color: color),
                    ]),
                    const SizedBox(height: 6),
                    Wrap(spacing: 6, runSpacing: 6, children: [
                      for (final t in tokens) Tag(t, color: _amber),
                      if (reqText != null) Tag(reqText, color: _violet),
                    ]),
                    const SizedBox(height: 4),
                    Text((inv['brief'] ?? '').toString().split('\n').first,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _muted, fontSize: 12)),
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
  const InvoiceDetailScreen({super.key, required this.state, required this.invoiceId});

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
            entries.sort((a, b) => (a['seq'] as int).compareTo(b['seq'] as int));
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
      if (mounted) setState(() => loadError = e.toString());
    }
  }

  Future<void> _do(Future<void> Function() fn, String success) async {
    if (working) return;
    setState(() => working = true);
    try {
      await fn();
      await _load();
      if (mounted) showSnack(context, success);
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => working = false);
    }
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
          IconButton(onPressed: working ? null : _load, icon: const Icon(Icons.refresh), tooltip: 'Refresh'),
        ],
      ),
      body: loadError != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(loadError!, style: TextStyle(color: _red))))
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
    final vendor = d['vendor'] is Map ? Map<String, dynamic>.from(d['vendor'] as Map) : null;
    final req = d['approval_request'] is Map
        ? Map<String, dynamic>.from(d['approval_request'] as Map)
        : null;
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
                        Text('${invoiceTitle(inv)} — ${vendorTitle(inv)}',
                            style: Theme.of(context).textTheme.headlineSmall),
                        StatusChip(status),
                        Tag(amountLabel(inv), color: _teal),
                        if (inv['document_type'] != null)
                          Tag('doc: ${inv['document_type']}', color: _muted),
                        if (inv['source_file_name'] != null)
                          Tag('file: ${inv['source_file_name']}', color: _muted),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final t in issueTokens) Tag(t, color: _amber),
                      if (req != null)
                        Tag('${approvalRouteLabel(req)} (${req['status']})', color: _violet),
                      if (vendor != null)
                        Tag('bank baseline: ${vendor['bank_baseline_status']}',
                            color: vendor['bank_baseline_status'] == 'locked' ? _green : _amber),
                    ]),
                    const SizedBox(height: 14),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      if (canIngest)
                        OutlinedButton.icon(
                          onPressed: working
                              ? null
                              : () async {
                                  final reason = await askReason(context,
                                      title: 'Place invoice on hold',
                                      hint: 'Reason for hold (optional detail)',
                                      minLength: 1,
                                      confirmLabel: 'Hold');
                                  if (reason == null || !context.mounted) return;
                                  await _do(() => widget.state.hold(widget.invoiceId, reason), 'Invoice placed on hold.');
                                },
                          icon: const Icon(Icons.pause_circle_outline, size: 17),
                          label: const Text('Hold'),
                        ),
                      if (manager && status == 'awaiting_approval') ...[
                        FilledButton.icon(
                          onPressed: working
                              ? null
                              : () async {
                                  final ok = await confirmApprove(
                                    context,
                                    title: '${invoiceTitle(inv)} · ${vendorTitle(inv)}',
                                    subtitle:
                                        '${amountLabel(inv)} · ${req != null ? approvalRouteLabel(req) : status}',
                                  );
                                  if (!ok || !context.mounted) return;
                                  await _do(
                                      () => widget.state.approve(widget.invoiceId),
                                      'Approved — simulated payment scheduled.');
                                },
                          icon: const Icon(Icons.check_circle_outline, size: 17),
                          label: const Text('Approve'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                              foregroundColor: _red, side: BorderSide(color: _red)),
                          onPressed: working
                              ? null
                              : () async {
                                  final reason = await askReason(context,
                                      title: 'Reject invoice',
                                      hint: 'Why is this invoice rejected?',
                                      minLength: 5,
                                      confirmLabel: 'Reject');
                                  if (reason == null || !context.mounted) return;
                                  await _do(() => widget.state.reject(widget.invoiceId, reason),
                                      'Invoice rejected.');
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
                                  final reason = await askReason(context,
                                      title: 'Waive hold — mandatory reason',
                                      hint:
                                          'Record verification performed (e.g. confirmed with vendor on known number).',
                                      minLength: 10,
                                      helper:
                                          'Min 10 chars. Writes a waiver + audit entries; prior evidence is preserved. Injection false-positive waivers log prompt_injection_waived or semantic_injection_waived.',
                                      confirmLabel: 'Waive hold');
                                  if (reason == null || !context.mounted) return;
                                  await _do(() => widget.state.waive(widget.invoiceId, reason),
                                      'Hold waived with recorded reason.');
                                },
                          icon: const Icon(Icons.gavel_outlined, size: 17),
                          label: const Text('Waive hold…'),
                        ),
                        OutlinedButton.icon(
                          onPressed: working
                              ? null
                              : () async {
                                  final reason = await askReason(context,
                                      title: 'Reject invoice',
                                      hint: 'Why is this held invoice rejected?',
                                      minLength: 5,
                                      confirmLabel: 'Reject');
                                  if (reason == null || !context.mounted) return;
                                  await _do(() => widget.state.reject(widget.invoiceId, reason),
                                      'Invoice rejected.');
                                },
                          icon: const Icon(Icons.block, size: 17),
                          label: const Text('Reject'),
                        ),
                      ],
                      if (manager &&
                          issueTokens.contains('bank_baseline_verification_required') &&
                          vendor != null &&
                          vendor['bank_baseline_status'] != 'locked')
                        FilledButton.icon(
                          onPressed: working
                              ? null
                              : () => _do(
                                    () async => widget.state.verifyBaseline(vendor['id'] as int),
                                    'Legacy bank baseline verified & locked. Now waive with a reason to release.',
                                  ),
                          icon: const Icon(Icons.fingerprint, size: 17),
                          label: const Text('Verify & lock bank baseline'),
                        ),
                    ]),
                    if (!manager && status == 'needs_review')
                      Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text('Manager role required to waive or reject a hold.',
                            style: TextStyle(color: _muted, fontSize: 12)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              LayoutBuilder(builder: (context, c) {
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
                    const SizedBox(height: 14),
                    _issuesCard(issues, req),
                  ],
                );
                final right = Column(
                  children: [
                    AttestationCard(d['attestation'] is Map
                        ? Map<String, dynamic>.from(d['attestation'] as Map)
                        : null),
                    const SizedBox(height: 14),
                    _auditTimeline(context),
                  ],
                );
                return wide
                    ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(flex: 11, child: left),
                        const SizedBox(width: 14),
                        Expanded(flex: 12, child: right),
                      ])
                    : Column(children: [left, const SizedBox(height: 14), right]);
              }),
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
          Row(children: [
            Icon(Icons.description_outlined, color: _teal, size: 18),
            SizedBox(width: 8),
            Text('Extracted fields',
                style: TextStyle(
                    fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
          ]),
          Divider(color: _border, height: 22),
          KV('Vendor', inv['vendor_name']?.toString() ?? '—'),
          KV('Invoice number', inv['invoice_number']?.toString() ?? '—'),
          KV('Amount', '${money((inv['amount_cents'] ?? 0) as int)} ${inv['currency'] ?? ''}'),
          KV('Tax', inv['tax_amount_cents'] == null ? '—' : money(inv['tax_amount_cents'] as int)),
          KV('PO number', inv['po_number']?.toString() ?? '—'),
          KV('Invoice date', dateOnly(inv['invoice_date']?.toString())),
          KV('Bank', '${inv['bank_name'] ?? '—'} · acct ••••${inv['bank_account_last4'] ?? '—'}'),
          KV('Bank fingerprint', fp == null || fp.isEmpty ? '—' : shortHash(fp), mono: true),
          const SizedBox(height: 10),
          Text('Line items',
              style: TextStyle(
                  color: _muted,
                  fontFamily: _mono,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5)),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Text('No line items extracted.', style: TextStyle(color: _muted, fontSize: 12.5))
          else
            for (final it in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${it['description']}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                    SizedBox(
                      width: 60,
                      child: Text('× ${it['quantity']}',
                          style: TextStyle(color: _muted, fontSize: 12.5)),
                    ),
                    SizedBox(
                      width: 92,
                      child: Text(money((it['total_cents'] ?? 0) as int),
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _bankDriftDiffCard(
      Map<String, dynamic> inv, Map<String, dynamic>? vendor) {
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
              Row(children: [
                Icon(icon, color: color, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          color: color,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800)),
                ),
              ]),
              const SizedBox(height: 8),
              Text('Account ••••$last4',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 4),
              Text('Fingerprint ${shortHash(fp)}',
                  style: TextStyle(
                      color: _muted, fontSize: 10, fontFamily: _mono)),
            ],
          ),
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, c) {
            final titleRow = Row(children: [
              Icon(Icons.compare_arrows, color: _red, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text('Bank baseline diff — bank_detail_drift',
                    style: TextStyle(
                        fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
              ),
            ]);
            final tag = Tag('OVERRIDES <\$500 AUTO-APPROVAL', color: _red);
            if (c.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [titleRow, const SizedBox(height: 8), tag],
              );
            }
            return Row(children: [
              Icon(Icons.compare_arrows, color: _red, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Bank baseline diff — bank_detail_drift',
                    style: TextStyle(
                        fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
              ),
              tag,
            ]);
          }),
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
          Row(children: [
            Icon(Icons.medical_information_outlined, color: _violet, size: 18),
            SizedBox(width: 8),
            Text('Remediation brief',
                style: TextStyle(
                    fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
            Spacer(),
            Tag('DETERMINISTIC TEMPLATE', color: _violet),
          ]),
          const SizedBox(height: 10),
          SelectableText(
            brief.isEmpty ? 'No remediation needed.' : brief,
            style: TextStyle(fontSize: 13, height: 1.5, color: _text),
          ),
        ],
      ),
    );
  }

  Widget _issuesCard(List<Map<String, dynamic>> issues, Map<String, dynamic>? req) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.rule_outlined, color: _amber, size: 18),
            SizedBox(width: 8),
            Text('Issues & approval routing',
                style: TextStyle(
                    fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
          ]),
          Divider(color: _border, height: 22),
          if (issues.isEmpty)
            Text('All deterministic controls passed.', style: TextStyle(color: _green, fontSize: 13))
          else
            for (final i in issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (_severityColor(i['severity'] ?? '')).withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(2),
                    border: Border(
                      left: BorderSide(
                          color: _severityColor(i['severity'] ?? ''), width: 3),
                      top: BorderSide(color: _border),
                      right: BorderSide(color: _border),
                      bottom: BorderSide(color: _border),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        Tag((i['rule_fired'] ?? i['ruleFired'] ?? i['check'] ?? 'issue').toString(),
                            color: _severityColor(i['severity'] ?? '')),
                        Tag('severity: ${i['severity'] ?? '—'}', color: _severityColor(i['severity'] ?? '')),
                      ]),
                      const SizedBox(height: 5),
                      Text(i['reason']?.toString() ?? '',
                          style: const TextStyle(fontSize: 12.5, height: 1.4)),
                    ],
                  ),
                ),
              ),
          if (req != null) ...[
            const SizedBox(height: 6),
            KV('Approval rule', approvalRouteLabel(req)),
            KV('Request status', req['status'].toString()),
            if (req['decided_by'] != null) KV('Decided by', req['decided_by'].toString()),
            if (req['reason'] != null) KV('Decision reason', req['reason'].toString()),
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
          Row(children: [
            Icon(Icons.account_tree_outlined, color: _teal, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Audit ledger timeline',
                  style: TextStyle(
                      fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: _green.withValues(alpha: 0.4)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.circle, size: 6, color: _green),
                SizedBox(width: 5),
                Text('LIVE',
                    style: TextStyle(
                        color: _green,
                        fontFamily: _mono,
                        fontSize: 9,
                        fontWeight: FontWeight.w700)),
              ]),
            ),
          ]),
          const SizedBox(height: 4),
          Text('Every entry carries non-empty reasoning, confidence, rule_fired and hash-chain links.',
              style: TextStyle(color: _muted, fontSize: 11.5)),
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
                    Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Tag('seq ${e['seq']}', color: _muted),
                      Tag(e['action'].toString(), color: _teal),
                      if (e['rule_fired'] != null && e['rule_fired'].toString().isNotEmpty)
                        Tag(e['rule_fired'].toString(), color: _amber),
                      Tag('conf ${(e['confidence'] is num) ? (e['confidence'] as num).toStringAsFixed(2) : e['confidence']}',
                          color: _muted),
                    ]),
                    const SizedBox(height: 6),
                    Text(e['reasoning']?.toString() ?? '',
                        style: const TextStyle(fontSize: 12.5, height: 1.4)),
                    const SizedBox(height: 5),
                    Text(
                      '${e['actor']} (${e['actor_role'] ?? '—'}) · ${prettyTime(e['created_at']?.toString())} · hash ${shortHash(e['entry_hash']?.toString())}',
                      style: TextStyle(color: _muted, fontSize: 9.5, fontFamily: _mono),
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
  const AuditorScreen({super.key, required this.state, required this.onOpenInvoice});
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
    setState(() => _working = true);
    try {
      await fn();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final invoices = s.invoices;
    int? selected = _selectedInvoice;
    if (selected == null && invoices.isNotEmpty) {
      final preferred = invoices.firstWhere(
        (i) => i['invoice_number'] == 'INV-4200',
        orElse: () => invoices.firstWhere(
          (i) => i['status'] == 'needs_review' && ((i['amount_cents'] as int?) ?? 0) > 0,
          orElse: () => invoices.first,
        ),
      );
      selected = preferred['id'] as int;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          'Auditor console',
          subtitle: 'Verify the hash chain and signed checkpoints, export evidence bundles, and verify offline.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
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
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 12, child: left),
                  const SizedBox(width: 14),
                  Expanded(flex: 10, child: right),
                ])
              : Column(children: [left, const SizedBox(height: 14), right]);
        }),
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
                  child: Text('Hash-chained audit ledger',
                      style: TextStyle(
                          fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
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
            Row(children: [
              FilledButton.icon(
                onPressed: _working
                    ? null
                    : () => _run(() async {
                          final r = await s.verifyLedger();
                          setState(() => _ledgerResult = r);
                        }),
                icon: const Icon(Icons.verified_outlined, size: 18),
                label: const Text('Verify chain + latest checkpoint'),
              ),
              const SizedBox(width: 10),
              if (_working)
                SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _teal)),
            ]),
            if (_ledgerResult != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_ledgerResult!['ok'] == true ? _green : _red).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(
                      color: (_ledgerResult!['ok'] == true ? _green : _red).withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(_ledgerResult!['ok'] == true ? Icons.check_circle : Icons.error,
                          color: _ledgerResult!['ok'] == true ? _green : _red, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _ledgerResult!['ok'] == true ? 'PASS — ledger chain verified' : 'FAIL — tamper detected',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: _ledgerResult!['ok'] == true ? _green : _red),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    KV('Head', 'seq ${_ledgerResult!['head_seq']} · ${shortHash(_ledgerResult!['head_entry_hash']?.toString())}', mono: true),
                    if (_ledgerResult!['broken_entry_ref'] != null)
                      KV('Broken entry', _ledgerResult!['broken_entry_ref'].toString(), mono: true),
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

  Widget _exportCard(AppState s, List<Map<String, dynamic>> invoices, int? selected) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.inventory_2_outlined, color: _violet, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text('Signed evidence bundles',
                  style: TextStyle(
                      fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
            ),
            Tag('JSON · self-contained', color: _violet),
          ]),
          const SizedBox(height: 6),
          Text(
            'An export contains the full audit chain, truthful attestation, invoice record, signed checkpoint and KEM-wrapped encrypted artifact. Verify offline with no server access.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: selected,
                dropdownColor: _surface,
                decoration: const InputDecoration(labelText: 'Invoice'),
                items: invoices
                    .map((i) => DropdownMenuItem<int>(
                          value: i['id'] as int,
                          child: Text(
                            '#${i['id']} · ${invoiceTitle(i)} · ${vendorTitle(i)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ))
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
                        setState(() => _lastExport = r);
                      }),
              child: const Text('Export invoice'),
            ),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton(
              onPressed: _working
                  ? null
                  : () => _run(() async {
                        final r = await s.exportRegister();
                        setState(() => _lastExport = r);
                      }),
              child: const Text('Export register bundle'),
            ),
          ]),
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
                  Row(children: [
                    Icon(Icons.check_circle_outline, color: _green, size: 17),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Export #${_lastExport!['export_id']} · ${_lastExport!['file_name']}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  KV('Checksum', _lastExport!['checksum_sha256'].toString(), mono: true),
                  KV('Scope', _lastExport!['scope'].toString()),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    FilledButton.tonalIcon(
                      onPressed: () {
                        final json = const JsonEncoder.withIndent('  ')
                            .convert(_lastExport!['bundle']);
                        Clipboard.setData(ClipboardData(text: json));
                        showSnack(context, 'Bundle JSON copied to clipboard.');
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy bundle JSON'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final json = const JsonEncoder.withIndent('  ')
                            .convert(_lastExport!['bundle']);
                        final name =
                            (_lastExport!['file_name'] ?? 'evidence_bundle.json')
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
                        final json = const JsonEncoder.withIndent('  ')
                            .convert(_lastExport!['bundle']);
                        _bundleCtrl.text = json;
                        setState(() => _verifyResult = null);
                        showSnack(context, 'Bundle loaded into offline verifier below.');
                      },
                      icon: const Icon(Icons.arrow_downward, size: 16),
                      label: const Text('Send to offline verifier'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _showBundleDialog(context),
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('View'),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showBundleDialog(BuildContext context) {
    final json = const JsonEncoder.withIndent('  ').convert(_lastExport!['bundle']);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surface,
        title: Text('Evidence bundle · ${_lastExport!['file_name']}'),
        content: SizedBox(
          width: 760,
          height: 460,
          child: SingleChildScrollView(
            child: SelectableText(json,
                style: const TextStyle(fontFamily: _mono, fontSize: 11, height: 1.35)),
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
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _offlineVerifierCard(AppState s) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.fact_check_outlined, color: _teal, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text('Offline bundle verifier',
                    style: TextStyle(
                        fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
              ),
              Tag('NO SERVER ACCESS NEEDED', color: _teal),
            ]),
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
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.icon(
                onPressed: _working || _bundleCtrl.text.trim().isEmpty
                    ? null
                    : () => _run(() async {
                          final r = await s.verifyBundle(_bundleCtrl.text.trim());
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
                          _bundleCtrl.text =
                              const JsonEncoder.withIndent('  ').convert(inv);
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
                    foregroundColor: _amber, side: BorderSide(color: _amber)),
                child: const Text('Tamper 1 char (demo)'),
              ),
              OutlinedButton(
                onPressed: () {
                  _bundleCtrl.clear();
                  setState(() => _verifyResult = null);
                },
                child: const Text('Clear'),
              ),
            ]),
            if (_verifyResult != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_verifyResult!['valid'] == true ? _green : _red).withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(
                      color: (_verifyResult!['valid'] == true ? _green : _red).withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(_verifyResult!['valid'] == true ? Icons.check_circle : Icons.error,
                          color: _verifyResult!['valid'] == true ? _green : _red, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _verifyResult!['valid'] == true ? 'PASS — bundle verified offline' : 'FAIL — bundle invalid',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: _verifyResult!['valid'] == true ? _green : _red),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    if (_verifyResult!['checks'] is Map)
                      Wrap(spacing: 6, runSpacing: 6, children: [
                        for (final e in (_verifyResult!['checks'] as Map).entries)
                          Tag('${e.key}: ${e.value}', color: e.value == true ? _green : _red),
                      ]),
                    if (_verifyResult!['broken_entry_ref'] != null) ...[
                      const SizedBox(height: 8),
                      KV('Broken entry', _verifyResult!['broken_entry_ref'].toString(), mono: true),
                    ],
                    if ((_verifyResult!['errors'] as List? ?? const []).isNotEmpty) ...[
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
      setState(() => _verifyResult = r);
    } catch (e) {
      if (mounted) showSnack(context, 'Tamper demo failed: $e', error: true);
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
          Row(children: [
            Icon(Icons.key_outlined, color: _amber, size: 18),
            SizedBox(width: 8),
            Text('Public verification keys',
                style: TextStyle(
                    fontFamily: _display, fontWeight: FontWeight.w700, fontSize: 21)),
          ]),
          Divider(color: _border, height: 22),
          if (k == null)
            Text('Unavailable', style: TextStyle(color: _muted))
          else ...[
            keyRow('Signing', Map<String, dynamic>.from(k['signing'] as Map)),
            keyRow('KEM', Map<String, dynamic>.from(k['kem'] as Map)),
            const SizedBox(height: 6),
            Text('Private keys are stored server-side only (never serialized to clients). KEM wrapping protects archived artifacts and export artifacts with X25519 + ML-KEM-768.',
                style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4)),
          ],
        ],
      ),
    );
  }
}
