---
name: secret-scan
description: Scan a diff or working tree for leaked credentials before commit or deploy. Use when asked to check for secrets, API keys, tokens, or before pushing. Read-only; reports findings, never echoes the secret value.
---

# Secret scan

Read-only safety check. Reports the location and type of a likely secret, but NEVER prints the
secret value itself.

## Procedure
1. Scan changed files / the diff for high-entropy strings and known patterns (AWS access keys,
   GCP service-account JSON, private keys, bearer tokens, `*_API_KEY=` assignments).
2. For each hit, report file + line + the *type* of secret (not the value) and a remediation
   (move to a secret manager, rotate, add to .gitignore / deny rules).
3. If a secret is already committed, recommend rotation FIRST, then history scrubbing.

## Output
Findings: file:line → secret type → risk → remediation. Never reproduce the secret. Cross-check that
`.env` and credential files are in `.gitignore` and in the settings.json deny list.
