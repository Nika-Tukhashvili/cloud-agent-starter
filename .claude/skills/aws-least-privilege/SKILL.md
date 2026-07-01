---
name: aws-least-privilege
description: Audit an AWS IAM role or user for over-permissioning and propose a least-privilege policy. Use when asked to review, tighten, or right-size AWS permissions, investigate a wildcard policy, or check what an identity can actually do. Read-only analysis; never applies changes.
---

# AWS least-privilege audit

Goal: take an IAM principal (role or user), find where it is broader than it needs to be, and
produce a tightened policy **as a proposal** for human approval. Never attach or detach policies.

## Procedure

1. **Identify the principal.** Confirm the exact role/user name and account. Run
   `aws sts get-caller-identity` to confirm which account you're in (this is allow-listed).
2. **Read attached + inline policies** via the AWS API MCP tools (read-only). List managed policies,
   inline policies, and any permission boundaries.
3. **Flag the usual suspects:**
   - `"Action": "*"` or service-level wildcards (`s3:*`, `iam:*`).
   - `"Resource": "*"` where a specific ARN would do.
   - `iam:PassRole` without a `Condition` constraining the target role.
   - Admin-equivalent managed policies (`AdministratorAccess`) on a workload role.
   - Missing `Condition` keys (no source-IP, no MFA, no `aws:RequestedRegion`).
4. **Cross-check against actual usage if available.** If IAM Access Analyzer or last-accessed data
   is reachable, note services the principal has *not* used in 90+ days — strong candidates to drop.
5. **Draft the tightened policy.** Produce a JSON policy scoped to the actions/resources actually
   needed, with conditions. Present it as a diff against the current policy.

## Output

- **Principal & account.**
- **Findings table:** statement → problem → risk (Low/Med/High).
- **Proposed least-privilege policy (JSON).**
- **Apply plan (for the human to approve):** which managed policy to detach, which inline policy to
  replace, in what order, and how to roll back. Do NOT execute it.

## Guardrails

- Read-only. The act of *applying* IAM changes is denied in this repo's settings by design.
- Recommend testing the tightened policy in a sandbox / with the IAM policy simulator before prod.
- Never widen a policy "to be safe." Least privilege means start narrow and add on evidence.

## Reference

See `docs/aws/conventions.md` for this team's tagging, naming, and approval rules. Prefer the
`aws-docs` MCP server for current IAM limits and condition-key names rather than recalling them.
