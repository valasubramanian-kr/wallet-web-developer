# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a **Claude Code Plugin/Skills repository** for the "Wallet Web Developer Agent" created by the Detective Panda team. It provides an automated JIRA-to-GitHub development workflow with human-in-the-loop planning, architectural decision-making, and comprehensive integration with Atlassian JIRA, Confluence, and Figma.

## Core Workflow

The standard development workflow follows these sequential steps:

```bash
/pull <JIRA-KEY>    # Fetch and analyze JIRA issue with Confluence docs
/explore            # Gather context from Figma, Confluence, codebase, and human
/plan               # Design implementation with architectural choices
/review             # Review and approve/revise the plan
/branch             # Create development branch (dcppay-<number>-<title>)
/code               # Implement the code changes
/test               # Write unit tests
/validate           # Run tests and validation
/push               # Push to GitHub and create PR
# → Wait for code review feedback from reviewers
/resolve-review-comments  # Address review comments (run when comments received)
/validate           # Re-validate after fixes
# → Push updated code (prompted by resolve-review-comments skill)
```

Full orchestrated workflow:
```bash
/jira-to-github <JIRA-KEY>  # Runs entire workflow with approval checkpoints (up to PR creation)
```

After PR creation and receiving review comments:
```bash
/resolve-review-comments    # Standalone skill to address reviewer feedback
```

## Architecture

### Multi-Agent Coordinator Pattern

Each skill follows a **coordinator-agent pattern**:

1. **Coordinator** (main skill execution):
   - Validates prerequisites
   - Spawns specialized sub-agents via `Task` tool
   - Consolidates results
   - Reports to user
   - **Note**: Coordinators are invokable by other skills to enable orchestration

2. **Sub-agents** (spawned workers):
   - `general-purpose`: Analysis, implementation, testing
   - `Plan`: Architectural planning and design
   - `Explore`: Codebase pattern exploration

3. **Error Handling**: Coordinators NEVER retry sub-agent work themselves - they report failures to users

**Important**: The coordinator pattern is defined by behavior (spawning sub-agents), not by configuration settings. All skills have `disable-model-invocation: false` to enable orchestration while still acting as coordinators.

### Layered Context Model

Skills load context from two layers:

```
Layer 1 — Repo-owned (lives in target repo, maintained by the team)
├── CLAUDE.md             → coding patterns, validation commands, testing rules, architecture
└── modules/<module>/README.md or MODULE.md → module-specific structure, key files, dependencies

Layer 2 — Workflow-owned (lives in this plugin at context/repos/, maintained by you)
├── <repo>.md             → repo identity, context file pointers, PR template, branch naming
└── (no code patterns, no validation commands — those live in the repo)
```

Layer 2 profiles are thin routing files. They tell skills where to find Layer 1 context. Repo detection happens automatically via `git remote get-url origin` during `/pull`.

### State Management

All workflow state is stored in:
```
workflow/jira-to-github/<JIRA-NUMBER>/
├── target-repo.md             # Detected repo identity, path, and profile pointer
├── current-issue.md           # JIRA analysis
├── exploration-summary.md     # Consolidated exploration context
├── implementation-plan.md     # Implementation plan with chosen architecture
├── review-log.md             # Plan review history
├── dev-branch.md             # Branch information
├── implementation-log.md     # Code changes made
├── unit-tests.md             # Test coverage
└── errors.log                # Error log
```

### Parallel Exploration Pattern

The `/explore` skill launches **3 concurrent agents** in parallel:

1. **External Context Explorer** (haiku): Fetches Figma designs and Confluence docs
2. **Codebase Pattern Explorer** (haiku): Finds reference implementations and utilities
3. **Human Context Gatherer** (sonnet): Asks clarification questions and requests additional context

Results are consolidated into `exploration-summary.md` as single source of truth.

### Token Optimization Strategy

**Critical principle**: Optimize for token efficiency throughout all skills:

1. **Use tables instead of paragraphs**:
   ```markdown
   | File | Changes | Status |
   |------|---------|--------|
   ```

2. **File references instead of code blocks**:
   ```markdown
   See: src/utils/wallet.ts:isBankCard()
   Follow: AddCardForm.tsx prop pattern
   ```

3. **Single source of truth**: Reference `exploration-summary.md` instead of re-searching

4. **Diff format for changes**:
   ```diff
   - old code
   + new code
   ```

5. **Concise bullet points** over verbose paragraphs

**Target sizes**:
- JIRA analysis: 4.5-5 KB
- Exploration summary: 10-15 KB
- Implementation plan: 15-20 KB
- Review log: 6.5-7 KB

## CodeGraph Integration

**Critical**: When working in target repositories indexed by CodeGraph (`.codegraph/` directory exists), use `codegraph_explore` MCP tool as the **PRIMARY** method for code understanding:

### When to Use CodeGraph

Use **BEFORE** Grep/Glob/Read when you need to:
- Understand how a feature works
- Find where functionality is implemented
- Trace call paths and dependencies
- Locate symbols, functions, or classes
- Understand component relationships

### Usage Pattern

```
codegraph_explore(
  query: "symbol names, file names, or natural language question",
  projectPath: "/absolute/path/to/target/repo"
)
```

**Returns**: Verbatim line-numbered source + call paths + dependency graph (one call vs. grep/read loop)

### Token Efficiency Benefits

- **One call replaces**: Multiple Grep → Glob → Read cycles
- **Automatic context**: Call paths and relationships included
- **Precise results**: Follows dynamic dispatch that grep misses
- **30+ languages supported**: Works across the entire codebase

### Conditional Logic

```bash
# Check if CodeGraph is available in target repo
if [ -d "/path/to/target-repo/.codegraph" ]; then
  # Use codegraph_explore MCP tool
else
  # Fall back to Grep/Glob/Read
fi
```

### Skills That Should Use CodeGraph

Priority skills for CodeGraph integration:
1. `/explore` - Codebase Pattern Explorer sub-agent
2. `/code` - Implementation analysis sub-agent
3. `/test` - Test pattern discovery sub-agent
4. `/resolve-review-comments` - Code understanding for fixes

**Note**: Sub-agents spawned by these skills should receive explicit CodeGraph instructions in their prompts.

## MCP Server Configuration

Required MCP servers (configured in `.mcp.json`):

- **Atlassian**: JIRA issue fetching, Confluence docs
- **Figma**: Design file analysis
- **GitHub**: PR creation, issue management (via gh CLI)

Permissions configured in `.claude/settings.local.json`.

## Branch Naming Convention

Development branches follow the pattern:
```
dcppay-<JIRA-number>-<short-title>
```

Examples:
- `dcppay-17270-eprotect-error-code`
- `dcppay-17345-fix-card-deletion`

Where:
- `dcppay`: Team prefix (Detective Panda)
- `<JIRA-number>`: Numeric part of JIRA key (DRT-17270 → 17270)
- `<short-title>`: 2-3 words, lowercase, hyphenated, max 20 chars

## Architectural Decision Making

The `/plan` skill presents **2-3 architectural options** with trade-offs:

1. User selects preferred approach via `AskUserQuestion`
2. Plan is generated with ONLY the chosen approach
3. Review cycle allows iteration until approval
4. Re-running `/code` after plan updates applies incremental changes

Example architectural choices:
- State management: Redux vs Context vs Zustand
- Component patterns: Monolithic vs Composition
- Error handling: Local try-catch vs Boundaries vs Global handler

## Skill Frontmatter

Each `SKILL.md` file uses YAML frontmatter:

```yaml
---
disable-model-invocation: false   # Allow skill invocation and orchestration
argument-hint: <JIRA-KEY>        # CLI hint for skill arguments
---
```

**Note**: Skills act as coordinators by spawning sub-agents via the `Task` tool for actual implementation work. The `disable-model-invocation: false` setting allows skills to be invoked by other skills (e.g., `/jira-to-github` orchestrator) while still maintaining the coordinator-agent pattern.

## Re-implementation Support

The workflow supports **iterative refinement**:

1. Run initial workflow through `/code`
2. Use `/review` to provide feedback and update plan
3. Re-run `/code` - it detects previous implementation and applies incremental changes
4. Implementation log shows revision history in changelog format

## Common Patterns

### Validating Prerequisites

```bash
JIRA_DIR=$(ls -td workflow/jira-to-github/*/ 2>/dev/null | head -1)
if [ ! -f "$JIRA_DIR/current-issue.md" ]; then
  echo "❌ No JIRA analysis found. Run /pull first."
  exit 1
fi
```

### Spawning Sub-Agents

```
Use the Task tool with:
- subagent_type: "general-purpose" | "Plan" | "Explore"
- description: "3-5 word task description"
- model: "sonnet" (complex) | "haiku" (simple/fast)
- prompt: Detailed instructions with context files
```

### Human-in-the-Loop Decisions

Use `AskUserQuestion` for:
- Architectural approach selection
- Plan approval/revision
- Clarification of ambiguous requirements
- Additional context gathering (screenshots, docs, examples)

## Security Considerations

**Never commit**:
- API keys or secrets
- PII (Personally Identifiable Information)
- Full credit card numbers
- Passwords or tokens

**eProtect specific** (if applicable):
- Never log card data
- Use tokenization for storage
- Validate CVV without storing
- Follow PCI DSS guidelines

## Error Logging

All errors are logged to:
```
workflow/jira-to-github/<JIRA-NUMBER>/errors.log
```

Common error scenarios:
- Missing prerequisites → Point to correct skill to run
- MCP authentication failures → Check credentials
- Sub-agent failures → Report to user, don't retry
- Network errors → Suggest retry

## Critical Implementation Rules

1. **Coordinator skills** spawn agents and report results - they don't do the work themselves
2. **Token optimization** is critical - use tables, references, and single source of truth
3. **Parallel execution** when possible (all 3 exploration agents launch simultaneously)
4. **Human input is mandatory** in exploration phase - always ask for clarifications and additional context
5. **Architectural options** must be presented to user - never assume one approach
6. **Re-implementation support** - code and test skills detect previous runs and apply incremental changes

## File References Format

When documenting code patterns, use:
- `path/file.ts:functionName()` - Reference to specific function
- `path/file.ts:123` - Reference to specific line
- `Follow: ComponentName.tsx` - Pattern to follow
- `Reuse: existingUtility()` - Existing code to leverage
- `Apply: design-token-name` - Design system reference

This format avoids including full code blocks, dramatically reducing token usage.
