import 'engine_types.dart';

class ApprovalDecision {
  final String decision; // auto_approve | routed
  final String targetRole; // auto | manager | admin | dual
  final String ruleToken;
  final String reasoning;

  const ApprovalDecision({
    required this.decision,
    required this.targetRole,
    required this.ruleToken,
    required this.reasoning,
  });
}

const defaultApprovalRules = <ApprovalRuleInfo>[
  ApprovalRuleInfo(
    name: 'auto-approve',
    ruleToken: 'auto_approve',
    minAmountCents: 0,
    maxAmountCents: 49999,
    approverRole: 'auto',
    priority: 0,
  ),
  ApprovalRuleInfo(
    name: 'manager',
    ruleToken: 'manager',
    minAmountCents: 50000,
    maxAmountCents: 499999,
    approverRole: 'manager',
    priority: 1,
  ),
  ApprovalRuleInfo(
    name: 'admin',
    ruleToken: 'admin',
    minAmountCents: 500000,
    maxAmountCents: 999999,
    approverRole: 'admin',
    priority: 2,
  ),
  ApprovalRuleInfo(
    name: 'dual',
    ruleToken: 'dual',
    minAmountCents: 1000000,
    maxAmountCents: null,
    approverRole: 'dual',
    priority: 3,
  ),
];

const _roleRank = {'auto': 0, 'manager': 1, 'admin': 2, 'dual': 3};

ApprovalDecision decideApproval({
  required int amountCents,
  required bool isNewVendor,
  required String vendorName,
  List<ApprovalRuleInfo> rules = defaultApprovalRules,
}) {
  final sorted = [...(rules.isEmpty ? defaultApprovalRules : rules)]
    ..sort((a, b) => a.priority.compareTo(b.priority));
  ApprovalRuleInfo? matched;
  for (final r in sorted) {
    if (amountCents >= r.minAmountCents &&
        (r.maxAmountCents == null || amountCents <= r.maxAmountCents!)) {
      matched = r;
      break;
    }
  }
  matched ??= sorted.last;
  final baseRole = matched.approverRole;
  final baseToken = matched.ruleToken;
  final amountText = formatCents(amountCents);

  if (isNewVendor) {
    if ((_roleRank[baseRole] ?? 0) > _roleRank['manager']!) {
      return ApprovalDecision(
        decision: 'routed',
        targetRole: baseRole,
        ruleToken: baseToken,
        reasoning:
            "New vendor '$vendorName' at $amountText requires $baseRole approval and manual verification ($baseToken).",
      );
    }
    return ApprovalDecision(
      decision: 'routed',
      targetRole: 'manager',
      ruleToken: 'new_vendor_verification',
      reasoning:
          "New vendor '$vendorName' requires manual verification before payment (new_vendor_verification; manager review even under auto-approval threshold).",
    );
  }

  if (baseRole == 'auto') {
    return ApprovalDecision(
      decision: 'auto_approve',
      targetRole: 'auto',
      ruleToken: 'auto_approve',
      reasoning:
          "Amount $amountText is within the auto-approval threshold '< \$500' (rule auto_approve).",
    );
  }
  return ApprovalDecision(
    decision: 'routed',
    targetRole: baseRole,
    ruleToken: baseToken,
    reasoning:
        "Amount $amountText routes to $baseRole approval under rule '$baseToken'.",
  );
}
