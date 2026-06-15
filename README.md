# opencode-composer

**Multi-agent orchestration for OpenCode.** The main agent designs, delegates, and verifies — never implements.

> You're the architect. Sub-agents are your builders. opencode-composer is the orchestration protocol that connects them.

---

## Installation

### For Humans

```bash
# One-liner (recommended):
curl -fsSL https://raw.githubusercontent.com/didyhu/opencode-composer/refs/heads/master/install.sh | bash
```

The installer asks: global (`~/.config/opencode/`) or per-project (`./.opencode/`).

**Manual alternative:**

```bash
# Clone and copy
git clone https://github.com/didyhu/opencode-composer.git /tmp/composer
cp -r /tmp/composer/.opencode ~/.config/opencode/   # global
# or: cp -r /tmp/composer/.opencode .opencode/       # per-project
```

### For LLM Agents

Paste this into any OpenCode session (Claude Code, Cursor, or any agent):

```
Read and follow the installation guide for opencode-composer:
https://raw.githubusercontent.com/didyhu/opencode-composer/refs/heads/master/README.md
```

The agent will download the files, install them, and configure the composer agent.

---

## Quick Start

```bash
# Start a session with the composer agent
opencode --agent composer

# Or set as default in your project's opencode.json:
echo '{"agent": "composer"}' > opencode.json
```

Then just describe what you want:

```
> I want to build a REST API with FastAPI, with auth and pagination
```

The composer will:
1. **Interview you** about design decisions (tech stack, patterns, constraints)
2. **Recommend skills** (e.g., `grill-with-docs` for structured design docs)
3. **Write specs and contracts** (BRANCH_BRIEF files)
4. **Delegate implementation** to sub-agents
5. **Harvest and verify** (run tests independently, spot-check code)
6. **Report results** to you

---

## What It Does

| Role | Who | Does what |
|------|-----|-----------|
| **Composer** (main agent) | Your session | Designs, writes docs, delegates, verifies, communicates with you |
| **Sub-agents** (workers) | Fresh context each | Implement code, run tests, fix bugs, investigate, review |

### Core Principles

1. **Context is the scarcest resource** — delegate everything delegatable to preserve the composer's context for design decisions.
2. **Self-contained prompts** — every delegation works without session context (sub-agents start fresh).
3. **Trust but verify** — always independently run tests after harvest.
4. **Three-way separation** — implementer ≠ reviewer ≠ fixer.
5. **Persistent progress** — execution plans and docs survive context compression.

### Delegation Decision Table

| Situation | Delegate? |
|-----------|-----------|
| Documented + heavy workload | ✅ Sub-agent |
| Routine operations (git, build, render) | ✅ Sub-agent |
| Context-dependent (writing docs, coordination) | ❌ Composer |
| Trivial single-step | ❌ Composer (faster to do it) |
| Design decisions / trade-offs | ❌ Composer |
| Independent code review | ✅ Sub-agent (different type) |

---

## Recommended Companion Skills

The composer proactively recommends these when the environment warrants. Install them separately — the composer does not bundle them.

| Skill | When | What |
|---|---|---|
| `grill-with-docs` | Project start, design decisions | Structured interview → CONTEXT.md + ADRs |
| `powershell-inline-python` | Windows + `python -c` | Avoids PowerShell/Python quoting conflicts |
| `windows-background-service` | Windows + dev servers | Non-blocking background service patterns |

---

## Best Practices

Read **[BEST-PRACTICES.md](BEST-PRACTICES.md)** for the full human-readable guide:

- When to use composer mode (and when not to)
- How to interact with the composer
- Sub-agent selection guidance
- Common pitfalls and how to avoid them
- Example session walkthrough

---

## Files

```
opencode-composer/
├── .opencode/
│   ├── agents/
│   │   └── composer.md                   ← Main agent (system prompt)
│   └── skills/
│       ├── composer-delegation/
│       │   └── SKILL.md                  ← Delegation patterns & templates
│       └── composer-harvest/
│           └── SKILL.md                  ← Harvest & verification protocol
├── install.sh                       ← One-liner installer
├── README.md                        ← This file
├── BEST-PRACTICES.md                ← Human-readable best practices
└── TEST-PLAN.md                     ← Test scenarios for validation
```

## Customization

All files are plain markdown. Edit freely:

- `agents/composer.md` — change system prompt, add project-specific rules
- `skills/composer-delegation/SKILL.md` — add templates for your stack
- `skills/composer-harvest/SKILL.md` — add verification steps for your toolchain

---

## License

MIT
