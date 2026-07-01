# cloud-agent-starter

A starter repository that makes **Claude Code aware of your cloud environments** — AWS *and* GCP —
using the same repeatable pattern, so the agent can inspect, reason about, and (carefully) operate
on real infrastructure.

> **The one idea:** a repo becomes "cloud-aware" by giving the agent three things —
> **live access** (MCP servers), **procedural know-how** (skills), and **ground-truth reference**
> (docs it can grep). AWS and GCP are just two fills of the same template. Azure, or any future
> cloud, slots into the same three slots.

```
cloud-agent-starter/
├── .mcp.json                 # LIVE ACCESS — curated MCP servers for AWS + GCP (not "everything")
├── CLAUDE.md                 # how this repo works + the safety contract the agent must follow
├── .claude/
│   ├── settings.json         # permissions: read-only first, secrets denied
│   ├── agents/
│   │   └── cloud-auditor.md   # a read-only sub-agent with its own context window
│   └── skills/               # PROCEDURAL KNOW-HOW — invoked on demand
│       ├── aws-least-privilege/SKILL.md
│       ├── gcp-deploy-cloud-run/SKILL.md
│       └── cost-check/SKILL.md
├── docs/                     # GROUND-TRUTH REFERENCE — your team's conventions, grepped locally
│   ├── aws/conventions.md
│   └── gcp/conventions.md
└── scripts/
    └── verify-setup.sh       # sanity-check auth + tools before a live demo
```

---

## Why three slots (and not just "install all the MCP servers")

Tool overload is a real failure mode. Past roughly **50 visible tools**, the model starts picking the
wrong one, because every tool description sits in the context window. The full AWS MCP suite is 45+
servers; a single GCP MCP server can expose 60+ tools. So this repo **deliberately curates**:

- **Live access (MCP):** a small set of servers, read-heavy by default. Mutating power is gated.
- **Procedural know-how (skills):** how *we* do deploys, audits, and cost checks — loaded only when
  relevant, so they cost nothing until used.
- **Ground-truth reference (docs):** a tiny committed `docs/` folder the agent greps. No vector DB,
  no re-indexing, always current with the repo. (Agentic grep beats RAG for this.)

---

## Prerequisites

- **Claude Code** installed (`npm install -g @anthropic-ai/claude-code`) — this team runs it via
  **Vertex AI**, so set `CLAUDE_CODE_USE_VERTEX=1` and your GCP project/region (see below).
- **Node 18+** and **`uvx`** (from `uv`) for the AWS local MCP servers.
- **AWS CLI v2** configured (`aws configure` / SSO) — for AWS account access.
- **gcloud CLI** authenticated (`gcloud auth application-default login`) — for GCP access.

### Running Claude Code on Vertex AI (this team's setup)

```bash
export CLAUDE_CODE_USE_VERTEX=1
export CLOUD_ML_REGION=us-east5          # or your enabled region
export ANTHROPIC_VERTEX_PROJECT_ID=your-gcp-project-id
# auth comes from your existing gcloud login — no separate Anthropic key
gcloud auth application-default login
claude
```

> ⚠️ **Verify exact package/connector names before demoing.** Both clouds rev these fast. The
> `.mcp.json` here reflects mid-2026 names; run `scripts/verify-setup.sh` and confirm against the
> live docs (AWS: the Agent Toolkit / `awslabs/mcp`; GCP: the gcloud MCP server) the morning of.

---

## Two modes: looking vs. doing

The agent isn't globally "read-only" — that would stop it deploying. Instead it runs in one of two
modes, and switching is easy:

- **Check mode (read-only).** For audits, cost checks, and mapping the cloud. Point the agent at a
  **read-only** cloud login (e.g. `AWS_PROFILE=sandbox-readonly`, or a `roles/viewer` GCP service
  account). It can look at everything and change nothing. Safe to let it run freely.
- **Build mode.** For deploys and changes. Use a login that's allowed to make changes, and the
  agent will still **ask you before each change** (those commands are `ask`-gated in
  `.claude/settings.json`) so you stay in the loop.

How to switch:
- **On Claude's side:** permission posture flips with the `/permissions` command or `Shift+Tab` to
  cycle modes, or `--permission-mode` on launch. Start in the safer posture; allow changes when ready.
- **On the cloud side:** swap which login/profile the connection uses (read-only vs. change-capable).

Rule of thumb: **start in check mode; switch to build mode only when you actually want to change
something.**

## Demo safety contract (read before pointing this at a real account)

1. **Use a throwaway sandbox account**, never production, never anything with real data.
2. Set a **billing budget + alert** on day one. Tear the account down after the talk.
3. The default permission mode here is **read-only**. Mutations require explicit approval.
4. The AWS MCP Server supports **separating human vs. agent permissions** — give the agent a
   read-only role even if your human user can mutate. Do this for the demo.
5. CloudTrail (AWS) and Cloud Audit Logs (GCP) capture the agent's calls separately — leave them on
   so you can *show the audit trail* as part of the demo.

See `CLAUDE.md` for the rules the agent itself is told to follow.
