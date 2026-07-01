# AWS conventions (team reference — the agent greps this)

These are *our* rules. The agent should treat them as ground truth and prefer them over guesses.
Keep this file short and high-value; it is read into context.

## Accounts & regions
- Default region: **eu-west-1** (Ireland). Confirm before acting in any other region.
- Sandbox/demo work happens in the **sandbox** account only. Never touch prod from this repo.

## Naming
- Resources: `msci-<team>-<service>-<env>` (e.g. `msci-data-feedback-sandbox`).
- IAM roles: `msci-<service>-<purpose>-role` (e.g. `msci-feedback-task-role`).

## Tagging (required on everything we create)
- `owner` = the person responsible.
- `env` = `sandbox` | `dev` | `prod`.
- `purpose` = short reason (e.g. `demo`).
- Untagged resources are treated as findings in audits.

## IAM rules
- No `AdministratorAccess` on workload roles. Ever.
- No `"Action": "*"` and no bare `"Resource": "*"` without a justifying comment.
- `iam:PassRole` must be constrained by a `Condition` naming the target role.
- Prefer roles over long-lived users; prefer SSO over access keys.
- The agent's own account access for demos must be a **read-only** profile.

## Approval rules
- Any IAM change, delete, or anything irreversible: **human types approval first**.
- Deploys to prod: out of scope for this repo.

## Cost guardrails
- Every sandbox account gets a Budgets alert on day one.
- Scale to zero where possible; no always-on instances in sandbox.
