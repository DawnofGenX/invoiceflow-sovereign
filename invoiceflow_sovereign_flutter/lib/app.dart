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
const _bg = Color(0xFF070D18);
const _surface = Color(0xFF0E1728);
const _surface2 = Color(0xFF14213A);
const _border = Color(0xFF213253);
const _text = Color(0xFFE6EDF7);
const _muted = Color(0xFF8EA0BF);
const _teal = Color(0xFF2DD4BF);
const _amber = Color(0xFFF59E0B);
const _red = Color(0xFFF87171);
const _green = Color(0xFF34D399);
const _violet = Color(0xFFA78BFA);

ThemeData buildSovereignTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _teal,
    brightness: Brightness.dark,
  ).copyWith(
    surface: _surface,
    primary: _teal,
    secondary: _violet,
    error: _red,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: _bg,
    fontFamily: 'Roboto',
    cardTheme: const CardThemeData(
      color: _surface,
      elevation: 0,
      margin: EdgeInsets.zero,
    ),
    dividerColor: _border,
    appBarTheme: const AppBarTheme(
      backgroundColor: _bg,
      foregroundColor: _text,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _teal, width: 1.4),
      ),
      hintStyle: const TextStyle(color: _muted),
      labelStyle: const TextStyle(color: _muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _teal,
        foregroundColor: const Color(0xFF04211D),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _text,
        side: const BorderSide(color: _border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: _teal),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
          color: _text, fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: TextStyle(
          color: _text, fontWeight: FontWeight.w800, letterSpacing: -0.3),
      titleLarge: TextStyle(color: _text, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(color: _text, fontWeight: FontWeight.w700),
      titleSmall: TextStyle(color: _text, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(color: _text, height: 1.4),
      bodyMedium: TextStyle(color: _text, height: 1.4),
      bodySmall: TextStyle(color: _muted, height: 1.35),
      labelLarge: TextStyle(color: _text, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(color: _muted),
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 13, color: c),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              statusLabel(status),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: c, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  const Tag(this.text, {super.key, this.color = _muted});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(text,
          style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFamily: 'monospace')),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final box = Container(
      decoration: BoxDecoration(
        color: color ?? _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      padding: padding,
      child: child,
    );
    if (onTap == null) return box;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(k,
                style: const TextStyle(color: _muted, fontSize: 12.5)),
          ),
          Expanded(
            child: SelectableText(
              v,
              style: TextStyle(
                color: _text,
                fontSize: 13,
                fontFamily: mono ? 'monospace' : null,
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
              padding: const EdgeInsets.only(top: 2),
              child: Text(subtitle!, style: const TextStyle(color: _muted)),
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
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Color(0xFFE6EDF7))),
      backgroundColor: error ? const Color(0xFF7F1D1D) : const Color(0xFF134E4A),
      behavior: SnackBarBehavior.floating,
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
          Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12.5)),
          const SizedBox(height: 12),
          const Text(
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
                  style: const TextStyle(color: _muted, fontSize: 12),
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user_outlined, color: _teal, size: 20),
              const SizedBox(width: 8),
              Text('Sovereignty attestation',
                  style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              const Tag('ZERO EXTERNAL AI EGRESS', color: _teal),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag('engine: ${a['engine_id'] ?? '—'}'),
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
          const SizedBox(height: 12),
          Text(
            a['honesty_note']?.toString() ??
                'Hosted demo is zero-external-AI-egress on Serverpod Cloud (Frankfurt, EU); it is not air-gapped. Transport TLS is platform-controlled.',
            style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.4),
          ),
          if (a['ledger'] != null) ...[
            const SizedBox(height: 8),
            KV('Ledger head',
                'seq ${a['ledger']['head_seq']} · ${shortHash(a['ledger']['head_entry_hash']?.toString())}',
                mono: true),
          ],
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
    return MaterialApp(
      title: 'InvoiceFlow Sovereign',
      debugShowCheckedModeBanner: false,
      theme: buildSovereignTheme(),
      home: AnimatedBuilder(
        animation: widget.state,
        builder: (context, _) {
          final s = widget.state;
          if (!s.loggedIn) return _LoginScreen(state: s);
          return _HomeShell(state: s);
        },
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
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth >= 860;
              final right = _rolePanel(context);
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: _brandPanel(context)),
                    const SizedBox(width: 24),
                    Expanded(flex: 10, child: right),
                  ],
                );
              }
              // On phones keep demo role buttons above the fold: compact brand
              // header, then Demo access, then the full hero/disclosure below.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _brandHeader(),
                  const SizedBox(height: 14),
                  right,
                  const SizedBox(height: 18),
                  _brandPanel(context, includeHeader: false),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _brandHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_teal, _violet]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.shield_outlined, color: _bg),
        ),
        const SizedBox(width: 12),
        const Text('InvoiceFlow',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: _text)),
        const SizedBox(width: 8),
        const Tag('SOVEREIGN', color: _teal),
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
          const SizedBox(height: 28),
        ],
        Text('Accounts payable triage\nwithout external AI egress.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontSize: narrow ? 26 : 40, height: 1.12)),
        const SizedBox(height: 16),
        const Text(
          'Deterministic controls decide every invoice. Exceptions are held with a plain-language remediation brief. Every decision is hash-chained and sealed with post-quantum signatures.',
          style: TextStyle(color: _muted, fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 22),
        Wrap(spacing: 8, runSpacing: 8, children: const [
          Tag('engine deterministic-rules-v1', color: _teal),
          Tag('ledger SHA-256 chain', color: _teal),
          Tag('signatures Ed25519 + ML-DSA-65', color: _violet),
          Tag('archive AES-256-GCM + X25519/ML-KEM-768', color: _violet),
          Tag('zero external AI calls', color: _green),
        ]),
        const SizedBox(height: 22),
        AppCard(
          color: _surface.withValues(alpha: 0.7),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: _amber, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Hosted demo runs on Serverpod Cloud (Frankfurt, EU). It is sovereign-by-design with zero external AI egress — not air-gapped. Transport TLS is platform-controlled; true air-gap uses the self-hosted on-prem profile.',
                  style: TextStyle(color: _muted, fontSize: 12.5, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rolePanel(BuildContext context) {
    Widget roleButton(String role, String title, String desc, IconData icon, Color color) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          button: true,
          excludeSemantics: true,
          label: 'Enter demo as $title ($desc)',
          child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: state.busy ? null : () => state.login(role),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(desc, style: const TextStyle(color: _muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward, color: _muted, size: 18),
              ],
            ),
          ),
        ),
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Demo access',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _text)),
          const SizedBox(height: 4),
          const Text('One click issues a real server-verified session with role-scoped RBAC.',
              style: TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 18),
          roleButton('operator', 'Operator', 'operator@demo.invoiceflow.local · ingest & triage',
              Icons.assignment_ind_outlined, _teal),
          roleButton('manager', 'Finance Manager', 'manager@demo.invoiceflow.local · approve, waive & lock baselines',
              Icons.fact_check_outlined, _amber),
          roleButton('auditor', 'Auditor', 'auditor@demo.invoiceflow.local · verify ledger & export bundles',
              Icons.verified_outlined, _violet),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _surface2,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: _border),
            ),
            child: const Text(
              'Judge path (60s): ① Finance Manager → open INV-4200 (\$420 bank swap) ② Auditor Console → Verify chain ③ Export invoice → Send to offline verifier → PASS → Tamper 1 char → FAIL',
              style: TextStyle(color: _muted, fontSize: 11, height: 1.4),
            ),
          ),
          if (state.error != null) ...[
            const SizedBox(height: 6),
            Text(state.error!, style: const TextStyle(color: _red, fontSize: 12.5)),
          ],
          const SizedBox(height: 8),
          const Divider(color: _border),
          const SizedBox(height: 8),
          const Text('Demo roles are seeded accounts. Sessions are opaque tokens verified server-side and expire in 7 days.',
              style: TextStyle(color: _muted, fontSize: 11.5)),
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
      _NavTab('Dashboard', Icons.space_dashboard_outlined),
      _NavTab('Ingest & Demo', Icons.upload_file_outlined),
      _NavTab('Approval Queue', Icons.fact_check_outlined),
      _NavTab('Auditor Console', Icons.verified_outlined),
    ];

    final body = !s.initialized
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (s.busy) ...[
                    const CircularProgressIndicator(color: _teal),
                    const SizedBox(height: 16),
                    const Text('Waking secure console…',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 6),
                    const Text(
                      'Loading demo state from Serverpod Cloud. The Starter plan may cold-start for 10–20s.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted, fontSize: 12.5),
                    ),
                  ] else ...[
                    const Icon(Icons.error_outline, color: _amber, size: 34),
                    const SizedBox(height: 10),
                    Text(s.error ?? 'Could not load demo state.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted)),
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
      final wide = c.maxWidth >= 940;
      final rail = Container(
        width: 230,
        color: _surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [_teal, _violet]),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.shield_outlined, color: _bg, size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('InvoiceFlow\nSovereign',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14, height: 1.15, color: _text)),
                  ),
                ],
              ),
            ),
            const Divider(color: _border, height: 1),
            const SizedBox(height: 8),
            for (var i = 0; i < tabs.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                child: Semantics(
                  button: true,
                  excludeSemantics: true,
                  selected: i == index,
                  label: tabs[i].label,
                  child: Material(
                  color: i == index ? _teal.withValues(alpha: 0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => index = i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      child: Row(
                        children: [
                          Icon(tabs[i].icon,
                              size: 19, color: i == index ? _teal : _muted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tabs[i].label,
                              style: TextStyle(
                                color: i == index ? _text : _muted,
                                fontWeight: i == index ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: AppCard(
                padding: const EdgeInsets.all(12),
                color: _surface2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 16, color: _muted),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            s.user?['display_name']?.toString() ?? 'Demo user',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text((s.role ?? '').toUpperCase(),
                        style: const TextStyle(
                            color: _teal, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => s.logout(),
                        icon: const Icon(Icons.logout, size: 15),
                        label: const Text('Switch role'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

      final topBar = Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: const BoxDecoration(
          color: _bg,
          border: Border(bottom: BorderSide(color: _border)),
        ),
        child: Row(
          children: [
            if (!wide)
              Builder(
                builder: (ctx) => IconButton(
                  icon: const Icon(Icons.menu, color: _text),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tabs[index].label,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(
                    'Ledger head seq ${s.metrics['ledger_entries'] ?? '—'} · deterministic-rules-v1 · zero external AI egress',
                    style: const TextStyle(color: _muted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            if (s.busy)
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _teal),
                ),
              ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: s.busy ? null : () => s.refreshAll(),
              icon: const Icon(Icons.refresh, color: _muted, size: 20),
            ),
          ],
        ),
      );

      return Scaffold(
        drawer: wide ? null : Drawer(child: SafeArea(child: rail)),
        body: Row(
          children: [
            if (wide) rail,
            Expanded(
              child: Column(
                children: [
                  topBar,
                  if (s.error != null)
                    Container(
                      width: double.infinity,
                      color: const Color(0xFF450A0A),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(s.error!,
                                style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12.5)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, size: 15, color: Color(0xFFFECACA)),
                            onPressed: s.clearError,
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(4),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: RefreshIndicator(
                      color: _teal,
                      backgroundColor: _surface,
                      onRefresh: () => s.refreshAll(),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                            horizontal: wide ? 26 : 14, vertical: 20),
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

  Future<void> _openInvoice(int id) async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => InvoiceDetailScreen(state: widget.state, invoiceId: id),
    ));
    if (mounted) await widget.state.refreshAll();
  }
}

class _NavTab {
  final String label;
  final IconData icon;
  const _NavTab(this.label, this.icon);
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
    final needs = state.invoices.where((i) => i['status'] == 'needs_review').toList();
    final awaiting = state.invoices.where((i) => i['status'] == 'awaiting_approval').toList();
    final recent = state.invoices.take(8).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          'Good day, ${state.user?['display_name'] ?? 'demo user'}',
          subtitle:
              '${(state.role ?? '').toUpperCase()} console · zero external AI egress · every check audited',
          trailing: Wrap(spacing: 8, children: [
            FilledButton.icon(
              onPressed: () => onOpenTab(1),
              icon: const Icon(Icons.bolt, size: 17),
              label: const Text('Try demo invoices'),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        AppCard(
          color: _surface2,
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(Icons.route_outlined, color: _teal, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Judge path: ① open the \$420 bank-swap attack (INV-4200) ② open hidden prompt-injection (INV-779) ③ Auditor Console → Verify chain → Export invoice → Send to offline verifier → PASS → Tamper 1 char → FAIL',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 1080 ? 5 : (c.maxWidth >= 640 ? 3 : 2);
          final cards = [
            _MetricCard('Total invoices', '${m['total_invoices'] ?? '—'}', Icons.receipt_long_outlined, _teal,
                'portfolio ${money((m['total_amount_cents'] ?? 0) as int)}'),
            _MetricCard('Auto-approved', '${m['auto_approved'] ?? '—'}', Icons.verified_outlined, _green,
                'simulated payout (no real transfer)'),
            _MetricCard('Needs review', '${m['needs_review'] ?? '—'}', Icons.report_gmailerrorred_outlined, _amber,
                'holds + exceptions'),
            _MetricCard('Awaiting approval', '${m['awaiting_approval'] ?? '—'}', Icons.fact_check_outlined, _violet,
                'human signature'),
            _MetricCard('Ledger entries', '${m['ledger_entries'] ?? '—'}', Icons.link_outlined, _text,
                'SHA-256 hash chain'),
          ];
          final w = (c.maxWidth - (cols - 1) * 12) / cols;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: cards.asMap().entries.map((en) {
              final fullWidth = cols == 2 && en.key == cards.length - 1;
              return SizedBox(width: fullWidth ? c.maxWidth : w, child: en.value);
            }).toList(),
          );
        }),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 900;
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
                    Row(
                      children: const [
                        Icon(Icons.timeline, color: _teal, size: 19),
                        SizedBox(width: 8),
                        Text('What is different here',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _bullet('No third-party AI processor ever sees invoice data — deterministic engine, zero external calls.'),
                    _bullet('Bank-account swap on an established vendor blocks even a \$420 invoice below the auto-approval threshold.'),
                    _bullet('Prompt-injection / hidden-text instructions are screened before reasoning and quarantine the invoice.'),
                    _bullet('Audit ledger is hash-chained; checkpoints and exports are signed with Ed25519 + ML-DSA-65 and verify offline.'),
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
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.all(0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: SectionTitle('Recent invoices', subtitle: 'Click any row to inspect rule trail, brief, and audit chain'),
              ),
              _InvoiceTable(invoices: recent, onOpenInvoice: onOpenInvoice),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: Icon(Icons.circle, size: 5, color: _teal),
            ),
            const SizedBox(width: 8),
            Expanded(
                child: Text(text,
                    style: const TextStyle(color: _muted, fontSize: 12.5, height: 1.45))),
          ],
        ),
      );
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String caption;
  const _MetricCard(this.label, this.value, this.icon, this.color, this.caption);
  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(label,
                    style: const TextStyle(color: _muted, fontSize: 11.5, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: _text)),
          const SizedBox(height: 2),
          Text(caption, style: const TextStyle(color: _muted, fontSize: 11)),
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
              Container(width: 3, height: 34, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(subtitle, style: const TextStyle(color: _muted, fontSize: 11.5)),
                  ],
                ),
              ),
              Tag('${items.length}', color: color),
            ],
          ),
          const SizedBox(height: 10),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Queue empty.', style: TextStyle(color: _muted, fontSize: 12.5)),
            )
          else
            for (final inv in items)
              InkWell(
                borderRadius: BorderRadius.circular(9),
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
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            Text(
                              _queueReason(inv),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: _muted, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(amountLabel(inv),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right, color: _muted, size: 18),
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

class _InvoiceTable extends StatelessWidget {
  final List<Map<String, dynamic>> invoices;
  final ValueChanged<int> onOpenInvoice;
  const _InvoiceTable({required this.invoices, required this.onOpenInvoice});
  @override
  Widget build(BuildContext context) {
    if (invoices.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(18),
        child: Text('No invoices yet.', style: TextStyle(color: _muted)),
      );
    }
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 620) {
        return Column(
          children: [
            for (final inv in invoices)
              InkWell(
                onTap: () => onOpenInvoice(inv['id'] as int),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: _border)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(invoiceTitle(inv),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700, fontSize: 13.5)),
                                ),
                                const SizedBox(width: 8),
                                Text(amountLabel(inv),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700, fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(vendorTitle(inv),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: _muted, fontSize: 12)),
                            const SizedBox(height: 8),
                            StatusChip(inv['status']?.toString()),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 6, top: 2),
                        child: Icon(Icons.chevron_right, color: _muted, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      }
      return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          color: _surface2,
          child: const Row(children: [
            Expanded(flex: 3, child: Text('INVOICE', style: TextStyle(color: _muted, fontSize: 10.5, fontWeight: FontWeight.w700))),
            Expanded(flex: 4, child: Text('VENDOR', style: TextStyle(color: _muted, fontSize: 10.5, fontWeight: FontWeight.w700))),
            Expanded(flex: 2, child: Text('AMOUNT', style: TextStyle(color: _muted, fontSize: 10.5, fontWeight: FontWeight.w700))),
            Expanded(flex: 4, child: Text('STATUS', style: TextStyle(color: _muted, fontSize: 10.5, fontWeight: FontWeight.w700))),
            SizedBox(width: 24),
          ]),
        ),
        for (final inv in invoices)
          InkWell(
            onTap: () => onOpenInvoice(inv['id'] as int),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(invoiceTitle(inv),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ),
                  Expanded(
                    flex: 4,
                    child: Text(vendorTitle(inv),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(amountLabel(inv),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                  ),
                  Expanded(
                    flex: 4,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: StatusChip(inv['status']?.toString()),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _muted, size: 18),
                ],
              ),
            ),
          ),
      ],
    );
    });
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
          'Ingest & demo fixtures',
          subtitle: 'Each button runs the deterministic engine live and appends to the hash-chained ledger. Demo fixtures are also pre-seeded at boot.',
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, c) {
          final wide = c.maxWidth >= 980;
          final demo = AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.science_outlined, color: _teal, size: 19),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Run a demo invoice',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  ),
                  if (_running)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: _teal),
                    ),
                ]),
                const SizedBox(height: 4),
                const Text(
                  'Attacks are clearly labelled. Re-running a fixture can legitimately trigger duplicate_detected.',
                  style: TextStyle(color: _muted, fontSize: 11.5),
                ),
                const SizedBox(height: 12),
                for (final f in widget.state.fixtures)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: f['id'].toString().contains('attack') || f['id'] == 'bank_swap_420'
                            ? _amber.withValues(alpha: 0.05)
                            : _surface2,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: f['label'].toString().startsWith('ATTACK')
                              ? _amber.withValues(alpha: 0.4)
                              : _border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(f['label'].toString(),
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                const SizedBox(height: 2),
                                Text(f['description'].toString(),
                                    style: const TextStyle(color: _muted, fontSize: 11.5, height: 1.35)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: _running ? null : () => _runDemo(f['id'] as String),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
                Row(children: const [
                  Icon(Icons.upload_file_outlined, color: _violet, size: 19),
                  SizedBox(width: 8),
                  Text('Paste an invoice document',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ]),
                const SizedBox(height: 6),
                const Text(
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
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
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
                      label: const Text('Run deterministic pipeline'),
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
              const Icon(Icons.lock_outline, color: _amber, size: 18),
              const SizedBox(width: 10),
              const Expanded(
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
          const AppCard(child: Text('No invoices awaiting approval.', style: TextStyle(color: _muted)))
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
                          foregroundColor: _red, side: const BorderSide(color: _red)),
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
          const AppCard(child: Text('No exception holds.', style: TextStyle(color: _muted)))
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
                            const Tag('ESTABLISHED', color: _teal),
                          ],
                        ]),
                        const SizedBox(height: 5),
                        Text(
                          'Bank: ${v['bank_name'] ?? '—'} · acct ••••${v['bank_account_last4'] ?? '—'} · fingerprint ${shortHash(v['bank_fingerprint']?.toString())}',
                          style: const TextStyle(color: _muted, fontSize: 12),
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
                        style: const TextStyle(color: _muted, fontSize: 12)),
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
            const Padding(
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
          ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(loadError!, style: const TextStyle(color: _red))))
          : d == null
              ? const Center(child: CircularProgressIndicator(color: _teal))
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
                              foregroundColor: _red, side: const BorderSide(color: _red)),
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
                                          'Min 10 chars. Writes a waiver + audit entries; prior evidence is preserved. Prompt-injection waivers log prompt_injection_waived.',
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
                      const Padding(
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
          Row(children: const [
            Icon(Icons.description_outlined, color: _teal, size: 18),
            SizedBox(width: 8),
            Text('Extracted fields', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          const Divider(color: _border, height: 22),
          KV('Vendor', inv['vendor_name']?.toString() ?? '—'),
          KV('Invoice number', inv['invoice_number']?.toString() ?? '—'),
          KV('Amount', '${money((inv['amount_cents'] ?? 0) as int)} ${inv['currency'] ?? ''}'),
          KV('Tax', inv['tax_amount_cents'] == null ? '—' : money(inv['tax_amount_cents'] as int)),
          KV('PO number', inv['po_number']?.toString() ?? '—'),
          KV('Invoice date', dateOnly(inv['invoice_date']?.toString())),
          KV('Bank', '${inv['bank_name'] ?? '—'} · acct ••••${inv['bank_account_last4'] ?? '—'}'),
          KV('Bank fingerprint', fp == null || fp.isEmpty ? '—' : shortHash(fp), mono: true),
          const SizedBox(height: 10),
          const Text('Line items', style: TextStyle(color: _muted, fontSize: 11.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          if (items.isEmpty)
            const Text('No line items extracted.', style: TextStyle(color: _muted, fontSize: 12.5))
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
                          style: const TextStyle(color: _muted, fontSize: 12.5)),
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
            color: color.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(10),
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
                  style: const TextStyle(
                      color: _muted, fontSize: 11, fontFamily: 'monospace')),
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
            final titleRow = Row(children: const [
              Icon(Icons.compare_arrows, color: _red, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text('Bank baseline diff — bank_detail_drift',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ]);
            const tag = Tag('OVERRIDES <\$500 AUTO-APPROVAL', color: _red);
            if (c.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [titleRow, const SizedBox(height: 8), tag],
              );
            }
            return Row(children: [
              const Icon(Icons.compare_arrows, color: _red, size: 18),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Bank baseline diff — bank_detail_drift',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
          const Text(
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
          Row(children: const [
            Icon(Icons.medical_information_outlined, color: _violet, size: 18),
            SizedBox(width: 8),
            Text('Remediation brief',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Spacer(),
            Tag('DETERMINISTIC TEMPLATE', color: _violet),
          ]),
          const SizedBox(height: 10),
          SelectableText(
            brief.isEmpty ? 'No remediation needed.' : brief,
            style: const TextStyle(fontSize: 13, height: 1.5, color: _text),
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
          Row(children: const [
            Icon(Icons.rule_outlined, color: _amber, size: 18),
            SizedBox(width: 8),
            Text('Issues & approval routing',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          const Divider(color: _border, height: 22),
          if (issues.isEmpty)
            const Text('All deterministic controls passed.', style: TextStyle(color: _green, fontSize: 13))
          else
            for (final i in issues)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (_severityColor(i['severity'] ?? '')).withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                        color: _severityColor(i['severity'] ?? '').withValues(alpha: 0.35)),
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
            const Icon(Icons.account_tree_outlined, color: _teal, size: 18),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Audit ledger timeline',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _green.withValues(alpha: 0.4)),
              ),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.circle, size: 6, color: _green),
                SizedBox(width: 5),
                Text('LIVE', style: TextStyle(color: _green, fontSize: 10, fontWeight: FontWeight.w800)),
              ]),
            ),
          ]),
          const SizedBox(height: 4),
          const Text('Every entry carries non-empty reasoning, confidence, rule_fired and hash-chain links.',
              style: TextStyle(color: _muted, fontSize: 11.5)),
          const SizedBox(height: 12),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: _surface2,
                  borderRadius: BorderRadius.circular(10),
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
                      style: const TextStyle(color: _muted, fontSize: 10.5, fontFamily: 'monospace'),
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
                const Icon(Icons.link_outlined, color: _teal, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Hash-chained audit ledger',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                ),
                Tag('SHA-256', color: _teal),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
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
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: _teal)),
            ]),
            if (_ledgerResult != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (_ledgerResult!['ok'] == true ? _green : _red).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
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
          Row(children: const [
            Icon(Icons.inventory_2_outlined, color: _violet, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text('Signed evidence bundles',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
            Tag('JSON · self-contained', color: _violet),
          ]),
          const SizedBox(height: 6),
          const Text(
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
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.check_circle_outline, color: _green, size: 17),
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
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.35)),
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
            Row(children: const [
              Icon(Icons.fact_check_outlined, color: _teal, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text('Offline bundle verifier',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              Tag('NO SERVER ACCESS NEEDED', color: _teal),
            ]),
            const SizedBox(height: 6),
            const Text(
              'Paste an exported bundle JSON (or load via "Send to offline verifier"). The same verification runs in the standalone Dart CLI:\n'
              'dart run tools/verify_bundle.dart <bundle.json>',
              style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _bundleCtrl,
              maxLines: 8,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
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
                    foregroundColor: _amber, side: const BorderSide(color: _amber)),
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
                  color: (_verifyResult!['valid'] == true ? _green : _red).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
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
                        Text('• $err', style: const TextStyle(color: _red, fontSize: 12)),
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
            icon: const Icon(Icons.copy, size: 16, color: _muted),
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
          Row(children: const [
            Icon(Icons.key_outlined, color: _amber, size: 18),
            SizedBox(width: 8),
            Text('Public verification keys', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          const Divider(color: _border, height: 22),
          if (k == null)
            const Text('Unavailable', style: TextStyle(color: _muted))
          else ...[
            keyRow('Signing', Map<String, dynamic>.from(k['signing'] as Map)),
            keyRow('KEM', Map<String, dynamic>.from(k['kem'] as Map)),
            const SizedBox(height: 6),
            const Text('Private keys are stored server-side only (never serialized to clients). KEM wrapping protects archived artifacts and export artifacts with X25519 + ML-KEM-768.',
                style: TextStyle(color: _muted, fontSize: 11.5, height: 1.4)),
          ],
        ],
      ),
    );
  }
}
