---
name: composer-delegation
description: >
  Detailed delegation patterns and templates for the composer agent.
  Load this skill when preparing to delegate a task to a sub-agent,
  writing a BRANCH_BRIEF, or structuring a delegation prompt.
  Covers: brief structure, prompt templates, dependency analysis,
  and wave planning.
---

# Composer Delegation Guide

Detailed patterns for **how to delegate effectively**. The composer agent's
core skill is writing self-contained delegation prompts — this guide provides
templates and checklists.

## Brief Structure (BRANCH_BRIEF.md)

Write this file in the target package/module directory before delegating.
A sub-agent should be able to read ONLY this file + the referenced files and
execute the task completely.

### Template

```markdown
# <task-name> · 分支代理说明

> 本文件是实现 <task> 的分支代理的上手手册。看完再动手。

## 必须先读

1. `<path/to/spec.md>` — 权威规约
2. `<path/to/contracts>` — 接口定义
3. `<path/to/reference-impl>` — 参考实现(如有)
4. `AGENTS.md` — 项目约定(如有)

## 定位

<1-2 sentences: what this task is, why it exists>

## 依赖(已就位 / 待就位)

| 依赖 | 状态 | 说明 |
|---|---|---|
| <package> | ✅/⏳ | <what it provides> |

## 改动范围

**仅改 `<directory>`**。不改 <list of things not to touch>。

## 改动内容

### <component 1>

<detailed description with pseudo-code if needed>

### <component 2>

<detailed description>

## 测试

- `<test command>` — all tests must pass
- Specific test cases to add: <list>

## 约束

- 只写 `<directory>`(隔离原则)
- 不 git add/commit
- <language version>, <package manager>
- 有疑问回主会话征询

## 开始

<recommended order of implementation steps>
```

## Delegation Prompt (task tool)

The prompt passed to the `task` tool should be **shorter** than the brief
(because the brief has the details), but **self-contained enough** that the
agent knows where to start:

```
Implement <task> in working dir <path>.
Authoritative spec: <brief file path> (read it carefully).
Write ONLY under <directory>.
Use <package manager>. No git.

<1-2 sentence summary of what to do>

Key points:
- <point 1>
- <point 2>

Verification: <test command>
Report: <what to report back — file tree, test count, metrics>
```

## Dependency Analysis

Before launching parallel tasks, analyze dependencies:

1. **List all tasks** with their inputs and outputs
2. **Draw dependency graph**: Task B depends on Task A if B needs A's output
3. **Group into waves**: Tasks with no unmet dependencies = same wave
4. **Launch wave by wave**: all tasks in a wave run in parallel; wait for
   the entire wave to complete before starting the next

### Example

```
Wave 0: Write all briefs (composer, no delegation)
Wave 1 (parallel):
  A: Fix package-X (no deps)
  B: Extend package-Y (no deps)
Wave 2 (after A+B):
  C: Build package-Z (depends on A's fix + B's extension)
Wave 3 (after C):
  D: Integration test (depends on C)
```

## Agent Type Matching

When multiple agent types are available, match capability to task:

| Task complexity | Agent type | Rationale |
|-----------------|------------|-----------|
| Design-heavy (algorithm, architecture, kernel) | Most capable available | Needs reasoning |
| Code drafting from clear spec | Fast/lightweight | Spec is clear, just execute |
| Mechanical fix (rename, delete dead code) | Fast/lightweight | Low complexity |
| Independent code review | Different type from implementer | Fresh perspective |
| Investigation / profiling | Any (read-only) | Search + analysis |
| Simple file operations (copy, render) | Lightweight or vision-capable | Routine |

**Rule of thumb**: If the task requires the agent to make design decisions,
use the most capable agent. If the task is "follow these exact instructions",
use the fastest agent.

## Common Mistakes to Avoid

1. **Under-specified prompt**: "Fix the performance" with no metrics, no
   profiler, no target. → Always specify what "fixed" means.
2. **Over-specified prompt**: 500-line prompt that could have been a 50-line
   brief file. → Write a brief, then reference it in a short prompt.
3. **Trusting the report**: Sub-agent says "all tests pass" but you didn't
   verify. → Always run tests yourself during harvest.
4. **Forgetting to update progress**: After harvest, the execution plan is
   stale. → Update it immediately before moving on.
5. **Delegating context-dependent work**: "Write the integration guide based
   on what we discussed" — the sub-agent doesn't have that context. →
   Write context-dependent docs yourself; delegate only self-contained work.
