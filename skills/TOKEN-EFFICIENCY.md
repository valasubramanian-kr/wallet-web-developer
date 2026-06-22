# Token Efficiency Evaluation Framework

## Overview

This framework ensures skills operate within Claude Code's token budget (200K tokens) and avoid context window rot during execution.

## Why Token Efficiency Matters

**Problem**: Skills spawn sub-agents that:
- Read large context files (JIRA issues, Confluence pages, codebases)
- Generate output files (analysis, plans, implementations)
- Chain multiple operations in sequence

**Risk**: Without optimization, a single workflow can consume 150K+ tokens, causing:
- Context window overflow
- Budget exhaustion mid-execution
- Incomplete or truncated outputs
- Workflow failures

**Solution**: Enforce strict token budgets at each skill output stage.

## Target Token Budgets by Skill

| Skill | Primary Output File | Target Size | Token Equivalent* |
|-------|---------------------|-------------|-------------------|
| `/pull` | `current-issue.md` | 4.5-5 KB | ~1,500 tokens |
| `/explore` | `exploration-summary.md` | 10-15 KB | ~3,500 tokens |
| `/plan` | `implementation-plan.md` | 15-20 KB | ~5,500 tokens |
| `/review` | `review-log.md` | 6.5-7 KB | ~2,200 tokens |
| `/code` | `implementation-log.md` | 20-25 KB | ~7,000 tokens |
| `/test` | `unit-tests.md` | 15-20 KB | ~5,500 tokens |

*Approximate: 1 KB ≈ 300-350 tokens for structured markdown

## Evaluation Strategy

### 1. Automated Validation

**Run evaluation script:**
```bash
# Evaluate all /pull outputs
./skills/pull/evaluate-token-efficiency.sh

# Evaluate specific file
./skills/pull/evaluate-token-efficiency.sh workflow/jira-to-github/16237/current-issue.md
```

**Expected output:**
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 JIRA: 16237

📏 Size: 4.83 KB / 4.5-5.0 KB - ✅ OPTIMAL
📊 Structure:
  ✓ Tables: 2 (expected: ≥2)
  ✓ Bullet points: 21
  ✓ Long paragraphs: 0 (≤2 expected)
  ✓ URL deduplication: All 8 URLs unique
📑 Required sections:
  ✓ ## Issue Details
  ✓ ## Description
  ...
🔍 Anti-pattern detection:
  ✓ No Figma links in Description
  ✓ No Confluence links in Description
  ✓ No generic commentary
```

### 2. Manual Spot Checks

**Checklist for generated files:**

#### ✅ Size Compliance
- [ ] File size within target range
- [ ] No truncated sections
- [ ] All required sections present

#### ✅ Structure Optimization
- [ ] **Tables used for structured data** (not paragraphs)
  - Example: Issue Details, Attachments, File Changes
- [ ] **Bullet points for lists** (not numbered lists or paragraphs)
  - Example: Technical Context, Labels, Components
- [ ] **No verbose commentary**
  - Avoid: "This is important because..."
  - Prefer: Direct statements of fact

#### ✅ Content Deduplication
- [ ] **Single source of truth for URLs**
  - Figma links ONLY in `## Figma Links`
  - Confluence links ONLY in `## Confluence Documentation`
  - Code references ONLY in Technical Context
- [ ] **No repeated information**
  - Don't summarize Description in Technical Context
  - Don't repeat issue metadata in Comments section

#### ✅ Code Reference Efficiency
- [ ] **File references instead of code blocks**
  ```markdown
  ❌ BAD:
  ```typescript
  export function validateCard(card: Card) {
    // 50 lines of code...
  }
  ```

  ✅ GOOD:
  Follow: `src/utils/validation.ts:validateCard()`
  ```
- [ ] **Path references with line numbers/functions**
  - `path/file.ts:functionName()` - Function reference
  - `path/file.ts:123` - Line reference
  - `Follow: ComponentName.tsx` - Pattern to follow
  - `Reuse: existingUtility()` - Existing code to leverage

### 3. Anti-Pattern Detection

**Common bloat patterns to avoid:**

| Anti-Pattern | Example | Fix | Token Savings |
|--------------|---------|-----|---------------|
| **Verbose explanations** | "The purpose of this component is to provide functionality for..." | "Component handles X" | ~50-100 tokens |
| **Code blocks in context** | Full 50-line function in Technical Context | File reference: `path:function()` | ~200-500 tokens |
| **Duplicate URLs** | Figma links in Description + Figma section | Single source: Figma section only | ~20-50 tokens |
| **Generic commentary** | "It should be noted that...", "This is important because..." | Direct factual statements | ~30-70 tokens |
| **Paragraphs for lists** | "The components include X, Y, and Z. The labels are A, B, and C." | Bullet points | ~20-40 tokens |
| **Explaining "None"** | "There are no attachments because this issue didn't require any." | "None" | ~40-80 tokens |

### 4. Regression Testing

**Create baseline dataset:**

```bash
# Test /pull with various issue types
/pull DRT-17270  # Standard feature (baseline)
/pull DRT-17345  # Complex with many attachments
/pull DRT-17410  # Minimal (no Confluence, no attachments)
```

**Track results over time:**

```csv
jira_key,date,size_kb,status,tables,bullets,long_paragraphs
DRT-17270,2026-06-19,4.8,OPTIMAL,2,21,0
DRT-17345,2026-06-19,5.2,OVER,3,18,2
DRT-17410,2026-06-19,4.3,UNDER,1,15,0
```

**Identify patterns:**
- Issues with many Confluence docs → Tend to bloat (summarize more aggressively)
- Issues with many comments → Use table format for comment summary
- Issues with long descriptions → Extract to Technical Context

## Monitoring Token Budget During Execution

### Agent-Level Monitoring

**Add to sub-agent prompts:**

```markdown
## Token Budget Reporting

After completing your task, include:

📊 Token Efficiency:
- Output size: X.X KB / Y.Y KB target
- Status: OPTIMAL | UNDER | OVER
- Optimization notes: [if over/under]
```

**Example agent output:**
```markdown
📊 Token Efficiency:
- Output size: 4.7 KB / 4.5-5.0 KB target
- Status: OPTIMAL
- Tables used: 2 (Issue Details, Attachments)
- No duplicate URLs detected
```

### Workflow-Level Monitoring

**Track cumulative token usage across skill chain:**

| Skill | Output File | Size | Est. Tokens | Cumulative |
|-------|-------------|------|-------------|------------|
| `/pull` | current-issue.md | 4.8 KB | 1,500 | 1,500 |
| `/explore` | exploration-summary.md | 12.3 KB | 3,800 | 5,300 |
| `/plan` | implementation-plan.md | 18.7 KB | 5,900 | 11,200 |
| `/review` | review-log.md | 6.9 KB | 2,200 | 13,400 |
| `/code` | implementation-log.md | 23.1 KB | 7,300 | 20,700 |
| `/test` | unit-tests.md | 17.5 KB | 5,500 | 26,200 |

**Safe threshold**: Total workflow output < 30 KB (~10K tokens)

### Red Flags to Monitor

| Symptom | Likely Cause | Diagnostic Command | Fix |
|---------|--------------|-------------------|-----|
| **File >1.5x target** | Verbose descriptions or duplicate content | Run evaluation script | Apply optimization checklist |
| **Missing sections** | Incomplete JIRA fetch or parsing error | Check errors.log | Verify MCP credentials |
| **Agent timeout** | Reading unnecessary files or excessive API calls | Check agent constraints | Add "DO NOT read code files" instruction |
| **Token budget exceeded** | Sub-agent reading large codebases | Check Task prompt | Constrain to specific files only |

## Integration with Skills

### Per-Skill Evaluation Scripts

Each skill should have its own evaluator. Template:

```bash
# skills/<skill-name>/evaluate-token-efficiency.sh

#!/bin/bash
OUTPUT_FILE="workflow/jira-to-github/*/<output-file>.md"
TARGET_MIN_KB=X.X
TARGET_MAX_KB=Y.Y

# ... evaluation logic ...
```

**Existing evaluators:**
- ✅ `skills/pull/evaluate-token-efficiency.sh`
- ⏳ `skills/explore/evaluate-token-efficiency.sh` (TODO)
- ⏳ `skills/plan/evaluate-token-efficiency.sh` (TODO)

### CI/CD Integration

**Add to `.github/workflows/validate-skills.yml`:**

```yaml
name: Validate Token Efficiency

on:
  pull_request:
    paths:
      - 'skills/**'
      - 'workflow/**'

jobs:
  token-efficiency:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Validate /pull outputs
        run: |
          if ls workflow/jira-to-github/*/current-issue.md 1> /dev/null 2>&1; then
            ./skills/pull/evaluate-token-efficiency.sh || exit 1
          fi

      - name: Validate /explore outputs
        run: |
          if ls workflow/jira-to-github/*/exploration-summary.md 1> /dev/null 2>&1; then
            ./skills/explore/evaluate-token-efficiency.sh || exit 1
          fi

      - name: Report token budget summary
        run: |
          echo "## Token Budget Summary" >> $GITHUB_STEP_SUMMARY
          for dir in workflow/jira-to-github/*/; do
            total_size=$(du -sk "$dir" | cut -f1)
            echo "- JIRA $(basename $dir): ${total_size} KB" >> $GITHUB_STEP_SUMMARY
          done
```

## Optimization Techniques by Output Type

### Structured Data (Tables)

**Before (verbose):**
```markdown
The issue has the following details. The key is DRT-17270.
The summary is "Add eProtect error code mapping". The type
is Story and it was created on 2026-06-01.
```
(~250 tokens)

**After (table):**
```markdown
| Field | Value |
|-------|-------|
| Key | DRT-17270 |
| Summary | Add eProtect error code mapping |
| Type | Story |
| Created | 2026-06-01 |
```
(~80 tokens) - **68% reduction**

### Lists (Bullet Points)

**Before (paragraph):**
```markdown
The technical context includes several important considerations.
First, we need to integrate with the eProtect tokenization service.
Second, we must handle error codes gracefully. Third, the component
should follow the existing form validation pattern.
```
(~200 tokens)

**After (bullets):**
```markdown
- Integrate eProtect tokenization service
- Handle error codes gracefully
- Follow existing form validation pattern
```
(~60 tokens) - **70% reduction**

### Code References (File Paths)

**Before (code block):**
```markdown
Here's the validation function we should follow:

\`\`\`typescript
export function validateCard(card: Card): ValidationResult {
  if (!card.number) {
    return { valid: false, error: 'Card number required' };
  }
  if (card.number.length < 13 || card.number.length > 19) {
    return { valid: false, error: 'Invalid card number length' };
  }
  // ... 20 more lines ...
}
\`\`\`
```
(~500 tokens)

**After (reference):**
```markdown
Follow: `src/utils/validation.ts:validateCard()`
Reuse: `card.number` validation logic
```
(~40 tokens) - **92% reduction**

## Measuring Success

### Key Metrics

1. **Output Size Compliance Rate**
   - Target: 90%+ of outputs within target range
   - Measure: `evaluate-token-efficiency.sh` optimal count

2. **Workflow Completion Rate**
   - Target: 95%+ workflows complete without token budget errors
   - Measure: Track `/jira-to-github` success rate

3. **Average Token Efficiency**
   - Target: Total workflow output < 30 KB
   - Measure: Sum of all output file sizes per JIRA issue

4. **Context Window Utilization**
   - Target: <75% of 200K token budget used
   - Measure: Monitor agent execution logs

### Dashboard Template

```markdown
## Token Efficiency Dashboard (Weekly)

### /pull Skill
- Issues analyzed: 15
- Optimal outputs: 13 (87%)
- Average size: 4.6 KB
- Status: ✅ PASS

### /explore Skill
- Explorations run: 12
- Optimal outputs: 10 (83%)
- Average size: 13.2 KB
- Status: ✅ PASS

### /plan Skill
- Plans generated: 10
- Optimal outputs: 7 (70%)
- Average size: 21.3 KB
- Status: ⚠️  NEEDS IMPROVEMENT

### Overall Workflow
- Complete workflows: 8
- Token budget failures: 0
- Average total output: 28.7 KB
- Status: ✅ HEALTHY
```

## Quick Start

1. **Run evaluation after each skill execution:**
   ```bash
   /pull DRT-17270
   ./skills/pull/evaluate-token-efficiency.sh
   ```

2. **Review output files manually:**
   ```bash
   # Check file size
   du -h workflow/jira-to-github/*/current-issue.md

   # Count tables
   grep -c "^|" workflow/jira-to-github/*/current-issue.md

   # Find long paragraphs
   grep -E '^[^#|*-].{200,}' workflow/jira-to-github/*/current-issue.md
   ```

3. **Track results over time:**
   ```bash
   # Create baseline
   echo "date,jira_key,size_kb,status" > token-efficiency-log.csv

   # Log each run
   ./skills/pull/evaluate-token-efficiency.sh >> token-efficiency-log.csv
   ```

4. **Optimize when needed:**
   - Use checklist in `skills/pull/token-efficiency-checklist.md`
   - Apply optimization patterns from this guide
   - Re-run evaluation to verify improvements

## Troubleshooting

### "File size OVER target"

**Diagnosis:**
```bash
# Find verbose sections
awk 'length > 200' workflow/jira-to-github/*/current-issue.md

# Find duplicate URLs
grep -oE 'https?://[^ ]+' workflow/jira-to-github/*/current-issue.md | sort | uniq -c | sort -rn
```

**Fixes:**
1. Convert paragraphs to bullet points
2. Replace code blocks with file references
3. Remove duplicate URLs
4. Eliminate generic commentary

### "Token budget exceeded during execution"

**Diagnosis:**
- Check agent prompt for unnecessary file reads
- Verify agent constraints (e.g., "DO NOT read code files")
- Look for excessive MCP API calls

**Fixes:**
1. Add stricter constraints to sub-agent prompts
2. Use haiku model for simple tasks
3. Reduce context file reads
4. Optimize exploration scope

### "Missing required sections"

**Diagnosis:**
- Check errors.log for JIRA fetch failures
- Verify MCP credentials configured
- Look for parsing errors

**Fixes:**
1. Verify Atlassian MCP configuration
2. Check JIRA issue exists and is accessible
3. Review agent prompt instructions for section generation

---

*Last updated: 2026-06-19*
