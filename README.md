# AI Agent for Wallet Web Development

An agentic platform powered by Claude Code that serves as an AI orchestrator for spec-driven development. This plugin serves dedicated Claude Skills that automates the complete JIRA-to-GitHub workflow with human-in-the-loop planning, architectural decision-making, and spec-to-code transformation capabilities, integrated with Atlassian JIRA, Confluence, and Figma.

## Overview

This AI orchestrator provides an agentic platform for spec-driven development with:
- Pull and Analyze JIRA issues
- Exploring external context (JIRA Attachments, Figma designs, Confluence specs)
- Gathering codebase patterns and human input
- Designing implementation plans with architectural choices
- Creating development branches with team naming conventions
- Implementing code changes following repo-specific patterns
- Writing comprehensive unit tests
- Running repo-specific validation commands
- Creating pull requests with repo-specific templates
- Addressing code review comments with automated fixes and responses

**Supported repositories:**
- `krogertechnology/esperanto`
- `krogertechnology/hosted-payment-page`
- `krogertechnology/a-team-gaia`

New repos can be added by creating a profile in `context/repos/`.

## Quick Start

### Prerequisites

1. **Claude Code CLI** installed and configured
2. **MCP Servers** configured in `.mcp.json`:
   - Atlassian (JIRA/Confluence access)
   - Figma (design file access)
   - GitHub (via gh CLI)
3. **Git repository** initialized with remote access
4. **Atlassian API Token** (optional but recommended for attachment downloads):
   - Generate token at: https://id.atlassian.com/manage-profile/security/api-tokens
   - Set environment variables:
     ```bash
     export ATLASSIAN_EMAIL="your-email@company.com"
     export ATLASSIAN_API_TOKEN="your-api-token-here"
     ```
   - Add to shell profile (`~/.zshrc` or `~/.bashrc`) to persist across sessions
   - Required for `/pull` skill to download JIRA attachments (screenshots, PDFs, documents)

### Installation

1. Clone this repository to your Claude Code plugins directory
2. Configure MCP servers in `.mcp.json`
3. Set up permissions in `.claude/settings.local.json`
4. Install the GitHub CLI (`gh`) for PR creation

### Basic Usage

Run the complete workflow:
```bash
/jira-to-github <JIRA-KEY>
```

Or run individual steps:
```bash
/pull DRT-17270            # Analyze JIRA issue
/explore                   # Gather context from all sources
/plan                      # Design implementation with architectural options
/review                    # Review and approve/revise plan
/branch                    # Create development branch
/code                      # Implement the changes
/test                      # Write unit tests
/validate                  # Run tests and validation
/push                      # Push code and create PR
# → Wait for code review feedback from reviewers
/resolve-review-comments   # Address review comments (when received)
```

## Workflow Diagram

The complete Spec-to-Code Agentic Development workflow is built with 9 stages and 5 human-in-the-loop decision points:

![JIRA-to-GitHub Workflow](./skills/jira-to-github/jira-to-github-workflow.svg)

The **Plan → Review → Code Loop** (Stages 3-4) allows unlimited iterations until the implementation plan is approved.

## Skills Reference

### 1. `/pull <JIRA-KEY>` - JIRA Issue Analysis

Detects the target repo, fetches JIRA issue details, and retrieves linked Confluence documentation.

**What it does:**
- Detects target repo via `git remote get-url origin` and matches against `context/repos/` profiles
- Writes `target-repo.md` with repo identity, path, and profile pointer
- Retrieves issue details using Atlassian MCP
- Extracts requirements, acceptance criteria, components, labels
- Fetches linked Confluence pages
- Downloads JIRA attachments (screenshots, PDFs, documents)
- Creates `current-issue.md` in workflow directory

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/target-repo.md`, `current-issue.md`

**Example:**
```bash
/pull DRT-17270
```

---

### 2. `/explore` - Context Exploration

Gathers comprehensive context from external sources, codebase, and human input.

**What it does:**
- Launches **3-4 parallel exploration agents**:
  1. **External Context Explorer**: Fetches Figma designs and Confluence docs
  2. **Codebase Pattern Explorer**: Loads repo CLAUDE.md and module context file, then finds reference implementations
  3. **Attachments Explorer** (conditional): Analyzes screenshots, PDFs, diagrams
- Asks clarification questions and requests additional context from user
- Consolidates findings into single source of truth
- Creates `exploration-summary.md`

**Prerequisites:** Must run `/pull` first

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/exploration-summary.md`

**Example:**
```bash
/explore
```

---

### 3. `/plan` - Implementation Planning

Designs implementation approach with architectural decision-making.

**What it does:**
- Loads repo CLAUDE.md and module context for architecture patterns
- Reads exploration context from `exploration-summary.md`
- Generates 2-3 architectural options with trade-offs
- Presents options to user via `AskUserQuestion`
- User selects preferred approach
- Generates detailed implementation plan with only chosen approach
- Creates `implementation-plan.md`

**Prerequisites:** Must run `/explore` first

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/implementation-plan.md`

**Example:**
```bash
/plan
```

**Architectural Options Example:**
- Option 1: Redux with Thunks (High complexity, team pattern)
- Option 2: Context API (Medium complexity, simple)
- Option 3: Zustand (Low complexity, modern)

---

### 4. `/review [feedback]` - Plan Review

Provides human-in-the-loop feedback mechanism for plan approval/revision.

**What it does:**
- Presents implementation plan for review
- Accepts review comments, questions, or approval
- Spawns planning agent to revise plan based on feedback
- Supports unlimited review iterations
- Creates audit trail in `review-log.md`

**Prerequisites:** Must run `/plan` first

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/review-log.md`

**Usage modes:**
```bash
/review                                    # Interactive mode
/review approved                           # Direct approval
/review Add retry logic for network calls  # Direct feedback
/review Why use Zustand instead of Redux?  # Ask questions
```

**Re-implementation support:** Can be run after `/code` to update plan and trigger re-implementation.

---

### 5. `/branch` - Create Development Branch

Creates a development branch with team naming convention.

**What it does:**
- Extracts JIRA number and generates short title
- Creates branch: `dcppay-<number>-<short-title>`
- Validates branch doesn't already exist
- Creates branch from main/master
- Saves branch details to `dev-branch.md`

**Prerequisites:** Must run `/plan` first (approved plan recommended)

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/dev-branch.md`

**Branch naming examples:**
- DRT-17270 → `dcppay-17270-eprotect-error-code`
- DRT-17345 → `dcppay-17345-fix-card-deletion`

**Example:**
```bash
/branch
```

---

### 6. `/code` - Code Implementation

Implements the approved plan following repo-specific patterns.

**What it does:**
- Loads repo CLAUDE.md and module context for coding patterns
- Reads `implementation-plan.md` and `current-issue.md`
- Creates new files and modifies existing files
- Follows repo-specific patterns and conventions
- Creates comprehensive implementation log
- Supports re-implementation after plan updates

**Prerequisites:** Must run `/branch` first

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/implementation-log.md`

**Re-implementation:** If run after plan updates, applies incremental changes and appends revision to log.

**Example:**
```bash
/code
```

---

### 7. `/test` - Write Unit Tests

Writes comprehensive unit tests for implemented code.

**What it does:**
- Loads repo CLAUDE.md and module context for testing patterns
- Reads implementation log to understand what was built
- Identifies test requirements from plan
- Creates test files following repo-specific test conventions
- Writes unit tests with proper coverage
- Creates test log documenting coverage

**Prerequisites:** Must run `/code` first

**Output:** `workflow/jira-to-github/<JIRA-NUMBER>/unit-tests.md`

**Example:**
```bash
/test
```

---

### 8. `/validate` - Run Tests & Validation

Runs repo-specific validation commands.

**What it does:**
- Loads validation commands from repo CLAUDE.md and module context file
- Runs linting, type checking, unit tests using repo-specific commands
- Runs additional validation commands if specified (e.g., `yarn depcheck`, `yarn build`)
- Falls back to default commands (`yarn lint`, `yarn tsc --noEmit`, `yarn test`) if no repo context
- Reports test results and coverage

**Prerequisites:** Must run `/test` first

**Example:**
```bash
/validate
```

---

### 9. `/push` - Push & Create PR

Pushes code to GitHub and creates pull request using repo-specific PR template.

**What it does:**
- Stages and commits changes
- Pushes branch to remote
- Loads PR template from repo profile (`context/repos/<repo>.md`)
- Creates PR using gh CLI with repo-specific title format and body structure
- Falls back to default template if no profile found

**Prerequisites:** Must run `/code` (and ideally `/test` and `/validate`)

**Example:**
```bash
/push
```

---

### 10. `/resolve-review-comments [PR-NUMBER or PR-URL]` - Address Review Comments

Fetches, analyzes, and resolves code review comments from GitHub PRs. Implements fixes, responds to questions, and updates PR threads.

**What it does:**
- Auto-detects PR from workflow state (pr-details.md) or accepts PR number/URL
- Fetches review comments and threads via GitHub MCP
- Groups similar comments and removes duplicates
- Categorizes: Questions, Code Changes, Nitpicks, Blocking Issues
- Proposes answers to questions (user selects responses)
- Spawns sub-agent to implement code changes
- Optionally runs /validate after implementing changes
- Posts responses to GitHub PR comments
- Marks threads as resolved (with user confirmation)
- Commits and pushes changes (with user approval)
- Tracks resolution progress in workflow directory

**Prerequisites:** PR must exist (typically created by `/push`)

**Output:**
- `workflow/jira-to-github/<JIRA-NUMBER>/resolve-review-comments-summary.md`
- `workflow/jira-to-github/<JIRA-NUMBER>/resolve-review-comments-resolution.md`

**Usage modes:**
```bash
/resolve-review-comments                                      # Auto-detect PR from workflow
/resolve-review-comments 123                                  # Specify PR number
/resolve-review-comments https://github.com/org/repo/pull/456 # Specify PR URL
```

**Iterative review support:** Can be run multiple times to address subsequent rounds of review feedback.

**Example workflow:**
```bash
# After /push creates PR and reviewers leave comments
/resolve-review-comments
# → Fetches 8 comments from 3 reviewers
# → Groups similar comments
# → User selects responses to questions
# → Implements code changes
# → Posts responses to GitHub
# → Resolves threads
# → Pushes updated code
```

---

### 11. `/update-jira` - Update JIRA Status

Updates JIRA issue status and adds comments.

**Example:**
```bash
/update-jira
```

---

### 12. `/jira-to-github <JIRA-KEY>` - Full Orchestrated Workflow

Runs the complete workflow from JIRA analysis to PR creation with approval checkpoints.

**What it does:**
- Runs all skills in sequence
- Pauses for human approval at key decision points
- Handles errors gracefully
- Provides progress updates

**Example:**
```bash
/jira-to-github DRT-17270
```

## Architecture

### Layered Context Model

Skills load context from two layers to avoid duplication:

```
Layer 1 — Repo-owned (lives in target repo)
├── CLAUDE.md                              → coding patterns, validation commands, testing rules
└── modules/<module>/README.md or MODULE.md → module-specific structure, key files

Layer 2 — Workflow-owned (lives in this plugin at context/repos/)
├── <repo>.md                              → repo identity, context file pointers, PR template, branch naming
└── (no code patterns — those live in the repo)
```

Layer 2 profiles are thin routing files. They tell skills where to find Layer 1 context. The target repo is auto-detected via `git remote get-url origin` during `/pull`.

### Multi-Agent Coordinator Pattern

Each skill follows a coordinator-agent pattern:

```
Coordinator (Skill)
├── Validates prerequisites
├── Loads repo context (target-repo.md → profile → repo CLAUDE.md → module context)
├── Spawns sub-agents via Task tool
├── Consolidates results
└── Reports to user

Sub-Agents (Spawned workers)
├── general-purpose (analysis, implementation, testing)
├── Plan (architectural planning)
└── Explore (codebase exploration)
```

**Critical rule:** Coordinators never retry sub-agent work - they report failures to users.

### State Management

All workflow state is stored in:

```
workflow/jira-to-github/<JIRA-NUMBER>/
├── target-repo.md                        # Detected repo identity, path, and profile pointer
├── current-issue.md                      # JIRA analysis
├── exploration-summary.md                # Consolidated exploration context
├── implementation-plan.md                # Implementation plan
├── review-log.md                        # Plan review history
├── dev-branch.md                        # Branch information
├── implementation-log.md                # Code changes
├── unit-tests.md                        # Test coverage
├── validation-results.md                # Validation results
├── pr-details.md                        # PR information (created by /push)
├── resolve-review-comments-summary.md   # Review comments analysis (created by /resolve-review-comments)
├── resolve-review-comments-resolution.md # Resolution tracking (created by /resolve-review-comments)
└── errors.log                           # Error log
```

### Repo Context Loading

Skills load context in this sequence:

```
1. Read target-repo.md              → repo name, path, profile pointer
2. Read context/repos/<repo>.md     → PR template, branch naming, context file pointers
3. Read <repo-path>/CLAUDE.md       → coding patterns, validation commands, testing rules
4. Read <repo-path>/modules/*/...   → module-specific structure and patterns
```

Each skill loads only the layers it needs. All skills fall back gracefully if context files are missing.

### Token Optimization

This workflow is optimized for token efficiency:

**Principles:**
- Use tables instead of paragraphs
- File references (`path/file.ts:functionName()`) instead of code blocks
- Single source of truth (reference `exploration-summary.md` instead of re-searching)
- Diff format for changes
- Concise bullet points

**Target file sizes:**
- JIRA analysis: 4.5-5 KB
- Exploration summary: 10-15 KB
- Implementation plan: 15-20 KB
- Review log: 6.5-7 KB

### Parallel Exploration

The `/explore` skill launches 3-4 agents **in parallel** for maximum efficiency:
1. External Context Explorer (Figma/Confluence)
2. Codebase Pattern Explorer (loads repo CLAUDE.md + module context, then finds reference implementations)
3. Attachments Explorer (conditional - analyzes screenshots, PDFs, diagrams)
4. Human Context Gatherer (clarifications/additional context)

## Workflow Examples

### Example 1: Standard Feature Implementation

```bash
# Full automated workflow
/jira-to-github DRT-17270

# Or step-by-step
/pull DRT-17270
/explore
/plan
/review
/branch
/code
/test
/validate
/push
```

### Example 2: Plan Revision After Initial Implementation

```bash
# Initial implementation
/pull DRT-17270
/explore
/plan
/review approved
/branch
/code

# Realize plan needs changes
/review "Add exponential backoff retry logic for network calls"

# Re-implement with updated plan
/code  # Applies incremental changes based on updated plan
```

### Example 3: Interactive Review with Questions

```bash
/pull DRT-17270
/explore
/plan

# Ask questions about the plan
/review "Why use Zustand instead of Redux?"

# After answers, provide feedback
/review "Switch to Redux to match team patterns"

# Approve updated plan
/review approved

# Continue workflow
/branch
/code
```

### Example 4: Complete Workflow with Review Comments

```bash
# Initial development
/jira-to-github DRT-17270
# → Completes through PR creation (#123)

# Wait for code review feedback (happens on GitHub)
# Reviewers leave 8 comments on PR #123

# Address review comments
/resolve-review-comments
# → Auto-detects PR #123 from workflow
# → Fetches and groups 8 comments from 3 reviewers
# → Categorizes: 2 questions, 4 code changes, 2 nitpicks
# → User selects responses to questions
# → Implements code changes via sub-agent
# → Validates changes
# → Posts responses to GitHub
# → Resolves threads
# → Pushes updated code

# If reviewers leave more comments (Round 2)
/resolve-review-comments
# → Detects Round 2, appends to resolution log
# → Addresses new feedback
```

## MCP Server Configuration

Required MCP servers in `.mcp.json`:

```json
{
  "mcpServers": {
    "atlassian": {
      "type": "sse",
      "url": "https://mcp.atlassian.com/v1/sse"
    },
    "figma": {
      "type": "http",
      "url": "https://mcp.figma.com/mcp"
    },
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp",
      "headers": {
        "Authorization": "Bearer ${GITHUB_PAT}"
      }
    }
  }
}
```

## CodeGraph Integration

This plugin integrates with [CodeGraph](https://github.com/colbymchenry/codegraph) - a pre-indexed code knowledge graph that dramatically reduces token usage and improves code understanding. CodeGraph provides 100% local code analysis with auto-sync on changes.

### Installation and Setup

**One-time installation** (for this plugin):

1. **Install CodeGraph CLI globally**:
   ```bash
   npm install -g codegraph
   ```

2. **Verify MCP Server Configuration** (already in `.mcp.json`):
   ```json
   {
     "mcpServers": {
       "codegraph": {
         "type": "stdio",
         "command": "codegraph",
         "args": ["serve", "--mcp"]
       }
     }
   }
   ```

**Per-repository initialization** (required for each target repo):

Each target repository needs a one-time CodeGraph index initialization:

```bash
# Navigate to your target repository (e.g., esperanto, wallet-web)
cd /path/to/esperanto

# Initialize CodeGraph index (creates .codegraph/ directory)
codegraph init

# The index auto-updates on file changes - no manual re-indexing needed
```

**Verification**:
```bash
# Check if repo is indexed
ls -la .codegraph/

# If .codegraph/ exists → Skills will use CodeGraph
# If not → Skills fall back to Grep/Glob/Read
```

### How Skills Use CodeGraph

When a target repo has `.codegraph/` directory, the following skills automatically use `codegraph_explore` MCP tool:

1. **`/explore`** - Codebase Pattern Explorer finds reference implementations in one call
2. **`/code`** - Implementation agent understands existing code before modifications
3. **`/test`** - Test writing agent finds test patterns and understands code structure
4. **`/resolve-review-comments`** - Review fixes agent traces dependencies for impact analysis

**Benefits**:
- **Massive token savings**: One `codegraph_explore` call replaces 5-10 Grep/Read cycles
- **Better context**: Returns verbatim line-numbered source + call paths + dependency graphs
- **Follows dynamic dispatch**: Traces relationships that grep can't find
- **30+ languages supported**: Works across TypeScript, JavaScript, Python, Go, Rust, and more
- **Graceful fallback**: Skills automatically use Grep/Glob/Read if CodeGraph unavailable

### Important Notes

- Each target repo (esperanto, hosted-payment-page, etc.) needs its own `codegraph init`
- The index syncs automatically on code changes
- Optional: Add `.codegraph/` to `.gitignore` (no need to commit index)
- Skills automatically detect and use CodeGraph when available

## Permissions Configuration

The plugin ships with a pre-configured `.claude/settings.local.json` that defines all permissions required by the workflow skills. Permissions are organized into groups:

| Group | Type | Examples |
|-------|------|---------|
| Shell basics | `allow` | `ls`, `cat`, `grep`, `find`, `mkdir`, `curl` |
| Yarn / NPM / NPX | `allow` | `yarn lint`, `yarn test`, `npm run`, `npx tsc` |
| Git (read + write) | `allow` | `git status`, `git diff`, `git commit`, `git push` |
| GitHub CLI (safe) | `allow` | `gh pr view`, `gh pr create`, `gh pr list` |
| GitHub CLI (destructive) | `ask` | `gh pr edit`, `gh pr review`, `gh pr comment` |
| MCP Atlassian | `allow` | JIRA fetch, Confluence pages, search, update |
| MCP Figma | `allow` | Design context, screenshots |
| MCP GitHub | `allow` | PR read, PR create |
| File modifications | `ask` | `perl -0777 -i -pe` (in-place regex rewrites) |

### Cross-repo portability

When this plugin is installed in other repositories, the MCP servers defined in `.mcp.json` are loaded with the plugin's name as the prefix (e.g., `mcp__plugin_wallet-web-developer_atlassian__*`). This prefix is derived from the **plugin source**, not the consuming repo. As a result, the entire `settings.local.json` file is portable across all repos that use this plugin -- no permission entries need to be changed.

To reuse in another repo, copy `.claude/settings.local.json` into the target repo's `.claude/` directory and ensure `enableAllProjectMcpServers` is set to `true`.

## Repo Profiles

Repo-specific workflow metadata is stored in `context/repos/`:

```
context/repos/
├── esperanto.md
├── hosted-payment-page.md
└── a-team-gaia.md
```

Each profile contains:
- **Repo Identity** — GitHub slug for auto-detection matching
- **Context Files** — pointers to the repo's own CLAUDE.md and module context file
- **Branch Naming** — branch format convention
- **PR Template** — title format, body structure, testing checklist

Profiles are thin routing files. Code patterns, validation commands, and testing rules live in the target repo's own `CLAUDE.md` and module context files (README.md or MODULE.md).

### Adding a New Repo

1. Create `context/repos/<repo-name>.md` with the standard profile structure
2. Set the `**Repo**:` field to match the GitHub slug (e.g., `krogertechnology/new-repo`)
3. Fill in Context Files pointers, Branch Naming, and PR Template
4. Ensure the target repo has a `CLAUDE.md` with Validation Commands, Code Patterns, and Testing Patterns sections
5. No skill changes needed — auto-detection will match the new profile

## Branch Naming Convention

Development branches follow the pattern:
```
dcppay-<JIRA-number>-<short-title>
```

**Components:**
- `dcppay`: Team prefix (Detective Panda)
- `<JIRA-number>`: Numeric part of JIRA key (DRT-17270 → 17270)
- `<short-title>`: 2-3 words, lowercase, hyphenated, max 20 chars

**Examples:**
- `dcppay-17270-eprotect-error-code`
- `dcppay-17345-fix-card-deletion`
- `dcppay-17410-analytics-checkout-tracking`

## Security Guidelines

**Never commit:**
- API keys or secrets
- PII (Personally Identifiable Information)
- Full credit card numbers
- Passwords or tokens

**eProtect specific:**
- Never log card data
- Use tokenization for storage
- Validate CVV without storing
- Follow PCI DSS guidelines

## Error Handling

All errors are logged to:
```
workflow/jira-to-github/<JIRA-NUMBER>/errors.log
```

Common errors:
- **Missing prerequisites** → Points to correct skill to run
- **MCP authentication failures** → Check credentials
- **Sub-agent failures** → Reported to user (not retried)
- **Network errors** → Suggest retry

## Development

### Adding New Skills

1. Create `skills/<skill-name>/SKILL.md`
2. Add YAML frontmatter:
   ```yaml
   ---
   disable-model-invocation: true
   argument-hint: <hint>
   ---
   ```
3. Follow coordinator-agent pattern
4. Document in CLAUDE.md

### Testing Skills

Run individual skills to test:
```bash
/pull DRT-XXXXX
/explore
# etc.
```

## Contributing

This plugin is maintained by the Detective Panda team for wallet development workflows.

## Support

For issues or questions:
- Check workflow state in `workflow/jira-to-github/<JIRA-NUMBER>/`
- Review error logs in `errors.log`
- Consult CLAUDE.md for architecture details

## License

Internal use - Detective Panda team

---

**Author:** Valasubramanian S
**Version:** 1.0.0
**Team:** Detective Panda
