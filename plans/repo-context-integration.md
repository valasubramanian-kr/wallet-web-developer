# Repo Context Integration Plan

**Date:** 2026-04-28
**Goal:** Wire repo-level context into the JIRA-to-GitHub workflow so skills automatically load the right patterns, validation commands, and PR templates for the target repo (esperanto, hosted-payment-page, a-team-gaia).

---

## Problem

Skills are repo-agnostic. The `context/repos/` profiles exist but no skill references them. Coding patterns, validation commands, and PR templates are either hardcoded or generic. When working across 3 repos, the agent has no way to know which repo it's operating in or what conventions to follow.

## Design Principles

1. **No duplication** — target repos own their own `CLAUDE.md` and module context files (`README.md` or `MODULE.md`). The plugin profile is a thin routing layer, not a copy.
2. **Auto-detect first** — use `git remote get-url origin` to identify the repo. Only ask if detection fails.
3. **Persist once, use everywhere** — repo selection is saved in the workflow directory so downstream skills pick it up without re-detection.

---

## Architecture

### Layered Context Model

```
Layer 1 — Repo-owned (lives in target repo, maintained by the team)
├── CLAUDE.md             → coding patterns, validation commands, testing rules, architecture
└── modules/<module>/README.md or MODULE.md → module-specific structure, key files, dependencies, testing/validation

Layer 2 — Workflow-owned (lives in this plugin at context/repos/, maintained by you)
├── <repo>.md             → repo identity, context file pointers, PR template, branch naming
└── (no code patterns, no validation commands — those live in the repo)
```

Skills load both layers. Layer 2 tells them where to find Layer 1.

### Context Loading Sequence

```
1. Read target-repo.md              → repo name, repo path, profile path
2. Read context/repos/<repo>.md     → PR template, branch naming, context file pointers
3. Read <repo-path>/CLAUDE.md       → coding patterns, validation commands, testing rules
4. Read <repo-path>/modules/<module>/README.md or MODULE.md → module-specific context
```

### Repo Detection Chain

```
1. Run: git remote get-url origin
2. Parse repo slug (e.g., krogertechnology/esperanto)
3. Match slug against Repo field in context/repos/*.md profiles
4. If match found → auto-select, write target-repo.md
5. If no match   → accept as optional argument, or fall back to AskUserQuestion
```

Slug normalization: strip `git@github.com:`, `https://github.com/`, and trailing `.git` to get `org/repo-name`.

---

## Changes Required

### 1. Slim Down `context/repos/` Profiles

Remove content that belongs in the target repo's own `CLAUDE.md`. Each profile becomes a thin routing + workflow metadata file.

**New profile structure:**

```markdown
# Repo Profile: <Name>

## Repo Identity
- **Repo**: krogertechnology/<repo-name>
- **Type**: Yarn 3 monorepo | micro repo
- **Export**: What the repo produces
- **Used By**: Consumers

## Context Files (load from repo at runtime)
- **Root**: CLAUDE.md
- **Primary Module**: modules/<module-name>/README.md (or MODULE.md — use actual filename)

## Branch Naming
dcppay-<JIRA-number>-<short-title>

## PR Template
### Title
[Payments] | <JIRA-NUMBER> | <JIRA-SHORT-TITLE>

### Labels
<repo-specific labels>

### Summary
- [Brief description]

### Changes
- [List changes]

### Testing
- [Repo-specific testing checklist]

### Integration Impact (if applicable)
- [Team impact notes]
```

**What gets removed from profiles (moves to repo's own CLAUDE.md):**
- Code Patterns section
- Testing Patterns section
- Validation Commands section
- Dependency Management section
- Common Change Patterns section
- Key Files section
- Integration Points section

**What stays in profiles (workflow-specific, doesn't belong in repo):**
- Repo Identity (for slug matching)
- Context file pointers (which CLAUDE.md / MODULE.md to load)
- PR Template (workflow output format)
- Branch Naming (workflow convention)

### 2. Add `target-repo.md` to Workflow State

New file written during `/pull` (Step 1 of the workflow):

```
workflow/jira-to-github/<JIRA-NUMBER>/target-repo.md
```

**Contents:**

```markdown
# Target Repo

- **repo-name**: esperanto
- **repo-slug**: krogertechnology/esperanto
- **repo-path**: /Users/thw6774/Documents/repos/esperanto
- **profile**: context/repos/esperanto.md
- **detected-via**: git-remote | argument | user-prompt
```

`repo-path` is captured from CWD at runtime — never hardcoded in the profile.

### 3. Update `/pull` Skill

Add repo detection as Step 1 (before JIRA fetch):

**New Step 1: Detect Target Repo**

```markdown
### Step 1: Detect Target Repo

Identify which repo the user is working in:

1. Run `git remote get-url origin` to get the remote URL
2. Parse the repo slug:
   - Strip `git@github.com:` or `https://github.com/` prefix
   - Strip `.git` suffix
   - Result: `org/repo-name` (e.g., `krogertechnology/esperanto`)
3. Search `context/repos/*.md` files for a matching `**Repo**:` field
4. If match found:
   - Auto-select the repo
   - Display: "Detected repo: <repo-name>"
5. If no match found:
   - Use AskUserQuestion:
     - Question: "Which repo are you working in?"
     - Options: esperanto, hosted-payment-page, a-team-gaia
6. Record CWD as repo-path
7. Write `target-repo.md` to workflow directory
```

Renumber existing steps (current Step 1 → Step 2, etc.).

### 4. Update `/jira-to-github` Orchestrator

Add repo detection to Stage 1 display summary:

```
Stage 1/9: Analyze JIRA Issue

Issue: DRT-17270 - eProtect error code handling
Type: Story
Priority: 3-Medium
Target Repo: esperanto (auto-detected)
...
```

No other changes needed — downstream skills read `target-repo.md` themselves.

### 5. Update `/explore` Skill — Agent 2 (Codebase Pattern Explorer)

Change the agent prompt to load repo context files instead of generic searching:

**Current:**
```
1. Read CLAUDE.md first (if exists at project root)
```

**New:**
```
1. Read target-repo.md to find repo path and profile
2. Read the repo's own CLAUDE.md at <repo-path>/CLAUDE.md
3. Read the module context file specified in the profile (README.md or MODULE.md at <repo-path>/modules/<module>/)
4. Use these as primary context — skip searching for patterns already documented
```

### 6. Update `/plan` Skill

Add to the agent prompt's context files section:

```
CONTEXT FILES:
- Target repo: workflow/jira-to-github/*/target-repo.md
- Repo profile: context/repos/<repo>.md (from target-repo.md)
- Repo CLAUDE.md: <repo-path>/CLAUDE.md (coding patterns, architecture)
- Module context: <repo-path>/modules/<module>/README.md or MODULE.md (as specified in profile)
- JIRA analysis: workflow/jira-to-github/*/current-issue.md
- Exploration summary: workflow/jira-to-github/*/exploration-summary.md
```

### 7. Update `/code` Skill

Add repo context loading to the agent prompt:

```
CONTEXT FILES:
- Target repo: workflow/jira-to-github/*/target-repo.md
- Repo CLAUDE.md: <repo-path>/CLAUDE.md (coding patterns, testing rules)
- Module context: <repo-path>/modules/<module>/README.md or MODULE.md (key files, structure)
- Implementation plan: workflow/jira-to-github/*/implementation-plan.md
```

The agent uses the repo's own CLAUDE.md for coding conventions instead of hardcoded rules.

### 8. Update `/validate` Skill

Replace hardcoded validation commands with repo-sourced commands:

**Current:** Hardcoded `yarn lint`, `yarn tsc --noEmit`, `yarn test`

**New:**
```
1. Read target-repo.md → get repo path and profile
2. Read <repo-path>/CLAUDE.md → find Validation Commands section
3. If CLAUDE.md lacks validation commands or has only repo-wide commands:
   → Read module context file (README.md or MODULE.md as specified in profile)
   → Look for module-specific validation/testing commands there
4. Merge: use module-specific commands where available, fall back to repo-wide commands
5. Run the commands in order
```

This means validation commands can live at either level:
- **Repo CLAUDE.md**: repo-wide commands (`yarn types`, `yarn build`)
- **Module context file**: module-scoped commands (`yarn test:buy`, `yarn lint:js ./@kroger/buy/...`)

The agent checks both and uses the most specific commands available.

### 9. Update `/push` Skill

Replace hardcoded PR template with repo-sourced template:

**Current:** Hardcoded `[Payments] | <JIRA-KEY> | <Issue summary>` format

**New:**
```
1. Read target-repo.md → get profile path
2. Read context/repos/<repo>.md → find PR Template section
3. Use that template for the PR title and body
```

### 10. Update `/test` Skill

Add repo context for testing conventions:

```
1. Read target-repo.md → get repo path and profile
2. Read <repo-path>/CLAUDE.md → find Testing Patterns section
3. If CLAUDE.md lacks testing patterns or has only repo-wide patterns:
   → Read module context file (README.md or MODULE.md as specified in profile)
   → Look for module-specific testing conventions, commands, and patterns
4. Follow the most specific test conventions available (file naming, mock patterns, test commands, etc.)
```

---

## Skill × Context Matrix

Which skills load which context layers:

| Skill | target-repo.md | Plugin Profile | Repo CLAUDE.md | Module Context |
|-------|:-:|:-:|:-:|:-:|
| `/pull` | writes it | reads (for detection) | — | — |
| `/explore` | reads | reads | reads | reads |
| `/plan` | reads | reads | reads | reads |
| `/code` | reads | — | reads | reads |
| `/test` | reads | — | reads | reads (fallback) |
| `/validate` | reads | — | reads | reads (fallback) |
| `/push` | reads | reads (PR template) | — | — |
| `/branch` | reads | reads (branch naming) | — | — |
| `/review` | — | — | — | — |

**Module Context column**: "reads" = always loaded. "reads (fallback)" = loaded when repo CLAUDE.md lacks testing/validation details for the target module.

---

## Module Selection Strategy

How the workflow determines which module context file to load:

The plugin profile's `Primary Module` field specifies both the module path and the context filename (e.g., `modules/kroger-hosted-payment-page/README.md` or `modules/kroger-hosted-payment-page/MODULE.md`). Skills read whatever file the profile points to.

**Default:** Use the `Primary Module` field in the plugin profile. Works when each repo has one primary module you work in (e.g., `kroger-hosted-payment-page` in esperanto).

**Override:** If a JIRA ticket targets a different module, the user can specify it during the `/explore` phase when the Human Context Gatherer asks clarification questions.

For now, hardcoding the primary module per repo is sufficient for 3 repos with clear primary modules.

---

## Prerequisites in Target Repos

Each target repo needs these sections in its own `CLAUDE.md`:

```markdown
## Validation Commands
<list of commands to run for full validation>

## Code Patterns
<language rules, import style, naming conventions>

## Testing Patterns
<framework, conventions, critical rules, commands>

## Architecture
<state management, component patterns, error handling>
```

And if the repo is a monorepo, a module context file (`README.md` or `MODULE.md` in the module directory) with:

```markdown
## Key Files
<table of important files and their purposes>

## Dependencies
<internal and external dependencies>

## Integration Points
<teams/modules that consume or are consumed by this module>

## Validation Commands (module-specific, if different from repo root)
<module-scoped lint, test, and build commands>

## Testing Patterns (module-specific, if different from repo root)
<module-specific test conventions, mock patterns, test commands>
```

**Current status of target repos:**
- **esperanto**: Likely needs its CLAUDE.md created/updated with validation commands and patterns (currently in the plugin profile — needs to be migrated)
- **a-team-gaia**: Needs CLAUDE.md with validation commands, code patterns
- **hosted-payment-page**: Needs CLAUDE.md with validation commands, code patterns

---

## Implementation Order

1. **Create/update CLAUDE.md in each target repo** — migrate code patterns, validation commands, testing rules from `context/repos/` profiles to the repos themselves
2. **Slim down `context/repos/` profiles** — keep only routing + workflow metadata
3. **Update `/pull` skill** — add repo detection step, write `target-repo.md`
4. **Update `/explore` skill** — load repo CLAUDE.md and MODULE.md via pointers
5. **Update `/validate` skill** — read validation commands from repo CLAUDE.md
6. **Update `/push` skill** — read PR template from plugin profile
7. **Update `/code` and `/test` skills** — load repo coding/testing patterns
8. **Update `/plan` skill** — include repo context in agent prompts
9. **Update `/jira-to-github` orchestrator** — display detected repo in Stage 1 summary

---

## Workflow State After Integration

```
workflow/jira-to-github/<JIRA-NUMBER>/
├── target-repo.md              ← NEW: repo identity + paths
├── current-issue.md
├── exploration-summary.md
├── implementation-plan.md
├── review-log.md
├── dev-branch.md
├── implementation-log.md
├── unit-tests.md
├── validation-results.md
├── pr-details.md
├── attachments/
└── errors.log
```
