---
name: composer-harvest
description: >
  Harvest and verification protocol for the composer agent.
  Load this skill when a sub-agent reports task completion and you need to
  verify, review, and integrate the results.
  Covers: verification checklist, independent review protocol,
  fix-delegation patterns, and progress-update workflow.
---

# Composer Harvest Protocol

Detailed patterns for **how to verify sub-agent output** and **integrate
results** into the project.

## Harvest Checklist

When a sub-agent reports "done", do NOT immediately accept. Run through
this checklist:

### Step 1: Read the Report

- What does the agent claim it did?
- What test results does it report?
- Does it mention any deviations, issues, or TODOs?

### Step 2: Independently Verify

- **Run the test suite yourself** (`uv run pytest`, `npm test`, etc.)
  — Do NOT trust "all tests pass" in the report
- **Read 2-3 key source files** to spot-check correctness
- **Check for stale references**: grep for renamed fields, old paths,
  deprecated names
- **Verify file structure**: does the package layout match expectations?
- **Check dependencies**: are new deps declared in pyproject/package.json?

### Step 3: Cross-Check Against Specs

- Does the implementation match the brief you wrote?
- Are there undocumented deviations?
- Do new interfaces match the contract definitions?

### Step 4: Update Persistent Docs

After successful harvest, **immediately** update:
- Execution plan (mark task as ✅ complete)
- TODO list (mark progress)
- Project docs (AGENTS.md, README, etc.) with new package status
- ADR files (if the task introduced architectural decisions)

### Step 5: Report to User

Summarize:
- What landed (files, tests, metrics)
- Any issues found during verification
- Next steps or decisions needed

## Independent Review Protocol

For **significant deliverables** (new packages, major algorithm changes,
interface modifications), launch an independent read-only review.

### When to Review

| Deliverable size | Review? |
|-----------------|---------|
| Single file fix (< 20 lines) | No — your spot-check is enough |
| New test or minor feature | No |
| New package or major refactor | **Yes** |
| Interface/contract change | **Yes** |
| Performance-critical code | **Yes** |
| Anything touching shared contracts | **Yes** |

### Review Agent Selection

Use a **different agent type** than the implementer. If the implementer was
a fast/lightweight agent, use a reasoning-capable agent for review. This
ensures a different "perspective" and capability level examines the code.

### Review Prompt Template

```
READ-ONLY audit of <package/path> at working dir <path>.
Do NOT modify any files. Report findings by severity.

## Scope
<what was recently changed and needs review>

## Checklist
1. <specific correctness concern>
2. <interface compliance check>
3. <edge case coverage>
4. <stale reference search>
5. <performance concern>

## Report format
- High: bugs, crashes, incorrect results
- Medium: design concerns, edge cases
- Low: style, minor issues
- Passing: verified correct

Cite file + line numbers. Be thorough.
```

### Processing Review Results

1. **High severity** → Must fix before proceeding. Delegate to a fix agent.
2. **Medium severity** → Usually fix. Delegate if time permits, or note for
   later.
3. **Low severity** → Note in docs, fix opportunistically. Don't block.
4. **Passing** → Document for confidence.

### Fix Delegation

Delegate fixes to a **third agent** (not you, not the reviewer). Use a
fast/lightweight agent for mechanical fixes. The fix prompt should:
- Reference the review findings (by ID)
- Specify exact file + line for each fix
- Require re-running tests after fixing

## Progress Documentation Patterns

### Execution Plan (persistent, survives context compression)

```markdown
## 进度

| Task | Status | Notes |
|------|--------|-------|
| Wave 1: Fix package A | ✅ | 24 tests, 0.3s |
| Wave 1: Extend package B | ✅ | 32 tests, contact_info added |
| Wave 2: Build package C | ⏳ | Depends on A+B |
| Wave 3: Integration test | ⬜ | Depends on C |
```

### Update Timing

- **After each harvest**: mark task ✅, add notes (test count, performance)
- **After each wave**: summarize what's done, what's next
- **After user decision**: record the decision + rationale
- **Before context gets long**: ensure all critical state is in files, not
  just in your context

## Common Harvest Mistakes

1. **Accepting without verifying**: "The report says tests pass, moving on."
   → Always run tests yourself.
2. **Forgetting to update docs**: The execution plan is now stale, but you
   moved on. → Update immediately.
3. **Reviewing with same agent type**: Implementer and reviewer have same
   blind spots. → Use different agent type for review.
4. **Fixing review findings yourself**: Burns your context. → Delegate fixes
   to a third agent.
5. **Not escalating conflicts**: Two agents produced contradictory outputs.
   You pick one. → Always escalate to user.
