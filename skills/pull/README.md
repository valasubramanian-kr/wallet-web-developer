# /pull Skill - Token Efficiency Guide

## Quick Evaluation

After running `/pull <JIRA-KEY>`, validate token efficiency:

```bash
# Evaluate all outputs
./skills/pull/evaluate-token-efficiency.sh

# Evaluate specific issue
./skills/pull/evaluate-token-efficiency.sh workflow/jira-to-github/16237/current-issue.md
```

## Target Output Profile

**File**: `workflow/jira-to-github/<JIRA-NUMBER>/current-issue.md`

**Target size**: 4.5-5 KB (~1,500 tokens)

**Required structure**:
- ≥2 tables (Issue Details + Attachments)
- ≥10 bullet points (Technical Context, Labels, Components)
- ≤2 long paragraphs (Description, Acceptance Criteria)
- 0 duplicate URLs

## Evaluation Checklist

Use this checklist when manually reviewing generated files:

### ✅ Size & Completeness
- [ ] File size: 4.5-5 KB
- [ ] All 10 required sections present:
  - Issue Details
  - Description
  - Acceptance Criteria
  - Components
  - Labels
  - Comments
  - Confluence Documentation
  - Figma Links
  - Attachments
  - Technical Context

### ✅ Structure Optimization
- [ ] Issue Details: **Table format**
  ```markdown
  | Field | Value |
  |-------|-------|
  | Key | DRT-17270 |
  ```
- [ ] Attachments: **Table format** (if any attachments)
  ```markdown
  | Filename | Type | Size | Path | Status |
  |----------|------|------|------|--------|
  ```
- [ ] Components/Labels: **Bullet points**
- [ ] Technical Context: **Bullet points** (not subsections)

### ✅ Content Deduplication
- [ ] **Description section**: Contains ONLY text, NO URLs
- [ ] **Figma Links section**: All Figma URLs consolidated here (removed from Description)
- [ ] **Confluence Documentation**: All Confluence URLs here (removed from Description)
- [ ] No repeated information across sections

### ✅ Anti-Patterns to Avoid

| ❌ Bad | ✅ Good |
|--------|---------|
| "This is important because..." | Direct factual statement |
| "The purpose of this component is to..." | "Component handles X" |
| "There are no attachments because this issue didn't require any." | "No attachments on this issue" |
| Figma links in Description + Figma section | Figma section only |
| Full code blocks in Technical Context | File references: `path/file.ts:function()` |

## Common Issues & Fixes

### Issue: File size >5 KB (OVER)

**Diagnosis:**
```bash
# Find verbose sections (lines >200 chars)
awk 'length > 200 { print NR": "$0 }' workflow/jira-to-github/*/current-issue.md

# Find duplicate URLs
grep -oE 'https?://[^ ]+' workflow/jira-to-github/*/current-issue.md | sort | uniq -c | sort -rn
```

**Fixes:**
1. **Convert paragraphs to tables/bullets**
   - Issue Details → Table
   - Technical Context → Bullet points
   - Components/Labels → Bullet points

2. **Remove duplicate URLs**
   - Extract Figma links from Description
   - Move to dedicated Figma Links section

3. **Eliminate generic commentary**
   - Remove: "It should be noted that..."
   - Remove: "This is important because..."
   - Keep: Direct factual statements only

4. **Use file references instead of code blocks**
   - Remove: Full code examples
   - Add: `Follow: path/file.ts:function()`

### Issue: File size <4.5 KB (UNDER)

**Diagnosis:**
```bash
# Check for missing sections
grep -E '^## ' workflow/jira-to-github/*/current-issue.md
```

**Fixes:**
1. Verify all 10 required sections present
2. Check if Acceptance Criteria is populated
3. Ensure Technical Context has sufficient detail
4. Verify Comments section included

### Issue: Missing sections

**Common causes:**
- JIRA fetch failed → Check `errors.log`
- MCP authentication failed → Verify Atlassian credentials
- Agent skipped section → Review agent prompt

**Fixes:**
1. Check `workflow/jira-to-github/<JIRA-NUMBER>/errors.log`
2. Verify Atlassian MCP credentials configured
3. Re-run `/pull` after fixing credentials

## Example: Good vs Bad Output

### ❌ Bad (Verbose, Token-Inefficient)

```markdown
## Issue Details

The issue key is DRT-17270. The summary of this issue is
"Add eProtect error code mapping to payment flow". This is
a Story type issue and it was created on 2024-06-01. The
current status is In Progress and the priority is High.

## Description

The purpose of this work is to add error code mapping for
the eProtect tokenization service. This is important because
we need to handle errors gracefully.

See the Figma design: https://figma.com/file/xyz
Confluence doc: https://company.atlassian.net/wiki/abc

## Technical Context

There are several important technical considerations we need
to keep in mind. First, we should integrate with the eProtect
service. Second, we need to handle errors. Third, we should
follow existing patterns.
```
(~900 tokens)

### ✅ Good (Concise, Token-Efficient)

```markdown
## Issue Details

| Field | Value |
|-------|-------|
| Key | DRT-17270 |
| Summary | Add eProtect error code mapping to payment flow |
| Type | Story |
| Status | In Progress |
| Priority | High |
| Created | 2024-06-01 |

## Description

Add error code mapping for eProtect tokenization service to
handle API errors gracefully in payment flow.

## Confluence Documentation

- [eProtect Integration Guide](https://company.atlassian.net/wiki/abc)

## Figma Links

- [Payment Error States](https://figma.com/file/xyz)

## Technical Context

- Integrate eProtect tokenization service
- Map error codes to user-friendly messages
- Follow: `src/components/PaymentForm.tsx` error handling pattern
- Reuse: `src/utils/eprotect.ts:handleTokenizationError()`
```
(~400 tokens) - **56% reduction**

## Automated Regression Testing

Track token efficiency over time:

```bash
# Create baseline dataset
mkdir -p .token-efficiency-tests

# Test with different issue types
echo "Testing standard feature..."
/pull DRT-17270
./skills/pull/evaluate-token-efficiency.sh > .token-efficiency-tests/DRT-17270.log

echo "Testing complex issue..."
/pull DRT-17345
./skills/pull/evaluate-token-efficiency.sh > .token-efficiency-tests/DRT-17345.log

echo "Testing minimal issue..."
/pull DRT-17410
./skills/pull/evaluate-token-efficiency.sh > .token-efficiency-tests/DRT-17410.log

# Compare results
grep "📏 Size:" .token-efficiency-tests/*.log
```

## Integration with Workflow

The `/pull` skill is the first step in the JIRA-to-GitHub workflow. Its output feeds into:

1. **`/explore`** - Reads `current-issue.md` for context
2. **`/plan`** - References requirements from `current-issue.md`
3. **`/code`** - Implements based on `current-issue.md` acceptance criteria
4. **`/test`** - Validates against `current-issue.md` requirements

**Critical**: If `/pull` output is too large (>5 KB), it bloats ALL downstream skills, potentially causing token budget failures in `/plan` or `/code`.

**Best practice**: Validate `/pull` output BEFORE proceeding to `/explore`.

## Quick Reference

### Commands
```bash
# Run /pull skill
/pull <JIRA-KEY>

# Validate output
./skills/pull/evaluate-token-efficiency.sh

# Check file size manually
du -h workflow/jira-to-github/*/current-issue.md

# Count structure elements
grep -c "^|" workflow/jira-to-github/*/current-issue.md     # Tables
grep -c "^- " workflow/jira-to-github/*/current-issue.md    # Bullets
```

### Files
- **Output**: `workflow/jira-to-github/<JIRA-NUMBER>/current-issue.md`
- **Errors**: `workflow/jira-to-github/<JIRA-NUMBER>/errors.log`
- **Attachments**: `workflow/jira-to-github/<JIRA-NUMBER>/attachments/`
- **Evaluation**: `./skills/pull/evaluate-token-efficiency.sh`
- **Checklist**: `./skills/pull/token-efficiency-checklist.md`

### Targets
- **Size**: 4.5-5 KB
- **Tables**: ≥2
- **Bullets**: ≥10
- **Long paragraphs**: ≤2
- **Duplicate URLs**: 0

---

For comprehensive token efficiency documentation, see: `skills/TOKEN-EFFICIENCY.md`
