# docs/ — the hybrid model (read this)

This folder is **deliberately small**. It holds *our conventions* — the ground truth the agent must
always honor. It is **not** a copy of AWS/GCP documentation, and it should never become one.

There are two kinds of "documentation" an agent needs, and they belong in different places:

## 1. How WE work  →  lives here, in `docs/` (local, grepped)
Naming, tagging, default regions, IAM rules, approval gates, branching model. Small, stable, and
specific to us. The agent greps it every session. No index, no network, always current with the repo.
Keep each file short — every line is loaded into context.

- `docs/aws/conventions.md`
- `docs/gcp/conventions.md`

## 2. How the CLOUD works  →  fetched on demand via doc MCP servers (indexed, live)
AWS/GCP service docs and library/SDK/Terraform references are huge and change constantly. Do **not**
copy or index them into this repo. Instead, let purpose-built doc servers maintain the index and
query them just-in-time:

- **aws-docs** (`awslabs.aws-documentation-mcp-server`) — current AWS service docs, on demand.
- **context7** (`@upstash/context7-mcp`) — indexed, version-specific docs for libraries, SDKs, and
  IaC tools (Terraform, boto3, etc.). Resolves a library → fetches the relevant section → injects it.
  Free tier works without a key.
- For a doc site that publishes an **`llms.txt`** index, the agent can discover and fetch pages
  directly; you can also just paste a doc URL and the agent will fetch it.

Both are already wired in `.mcp.json`.

## Why hybrid (and not "index everything locally")
- **Index lag & maintenance:** a local vector index of cloud docs goes stale and has to be rebuilt.
  The doc MCPs keep their indexes fresh for you.
- **Size & cost:** cloud docs are enormous; you don't want them in your repo or your context window.
- **Security:** no embedded duplicate of proprietary or sensitive material.

So: **local for "how we work" (always-on, grepped); indexed-via-MCP for "how the cloud works"
(on demand).** That's the whole rule.

> Tip: add a line to `CLAUDE.md` like "Use context7 for any library/SDK/Terraform API question
> instead of recalling from memory" so the agent reaches for fresh docs automatically.
