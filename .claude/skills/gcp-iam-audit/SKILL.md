---
name: gcp-iam-audit
description: Audit a GCP service account or IAM policy binding for over-privilege and propose least-privilege roles. Use when asked to review, tighten, or right-size GCP permissions. Read-only analysis; never applies bindings.
---

# GCP least-privilege audit

Mirror of `aws-least-privilege` for GCP. Read-only: investigate and propose, never apply.

## Procedure
1. Confirm project + identity: `gcloud config list` (allow-listed).
2. Read the service account's role bindings (project + resource level) via the gcp MCP / gcloud.
3. Flag: `roles/owner` or `roles/editor` on a workload SA; primitive roles where predefined/custom
   would do; downloaded SA keys (a finding — prefer Workload Identity); bindings unused 90+ days.
4. Draft a tightened set of predefined/custom roles as a proposal (diff). Do NOT apply it.

## Output
Principal & project · findings table (binding → problem → risk) · proposed roles · apply plan for
the human to approve (which binding to remove/replace, rollback). Applying IAM is denied by design.

## Reference
Check `docs/gcp/conventions.md` first. Use context7 / live gcloud for current role names, not memory.
