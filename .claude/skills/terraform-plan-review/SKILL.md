---
name: terraform-plan-review
description: Review a `terraform plan` output and flag risky or destructive changes before apply. Use when asked to review infrastructure changes, check a plan, or before running terraform apply. Read-only; never runs apply.
---

# Terraform plan review

Read-only. Read a plan, surface risk, recommend - never `apply`.

## Procedure
1. Obtain the plan: prefer `terraform plan -no-color` (allow-listed) or a saved plan file. Do NOT apply.
2. Classify each change: create / update-in-place / replace (destroy+create) / destroy.
3. Flag the dangerous ones:
   - `destroy` or `replace` of stateful resources (databases, disks, buckets) - data-loss risk.
   - IAM/role/policy changes - privilege risk (cross-check `docs/<cloud>/conventions.md`).
   - Public exposure (open security groups, `0.0.0.0/0`, public buckets).
   - Missing required tags/labels (`owner`, `env`, `purpose`).
4. Summarise: counts by change type, the high-risk items with resource addresses, and a
   recommended go / no-go - flagged as requiring human approval.

## Output
Change summary (create/update/replace/destroy counts) - high-risk table (address - change - risk) -
recommendation. Never apply; applying is gated/denied by design.
