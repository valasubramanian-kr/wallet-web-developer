---
name: update-jira
description: Add a JIRA comment with the PR link and manual testing instructions for QA after push
disable-model-invocation: false
---

# Update JIRA Skill

## Purpose

Post a comment on the JIRA issue with the GitHub PR link, implementation summary, and manual testing instructions for QA. This skill only creates a comment; it does not change the issue status.

## Usage

```bash
/update-jira
```

(Must be run after `/push`)

## What This Skill Does

1. **Load Context**: Reads `pr-details.md`, `current-issue.md`, and implementation files from the most recent workflow
2. **Generate Comment**: Builds a comment with PR link, implementation summary, test results, and manual testing instructions
3. **Post Comment**: Adds the comment to the JIRA issue

## Required Context Files

Before proceeding, you must read these files from the most recent workflow directory:

1. **PR Details**: `workflow/jira-to-github/<JIRA-NUMBER>/pr-details.md` - Contains PR number, URL, and metadata
2. **Current Issue**: `workflow/jira-to-github/<JIRA-NUMBER>/current-issue.md` - Contains JIRA issue details and acceptance criteria
3. **Implementation Log**: `workflow/jira-to-github/<JIRA-NUMBER>/implementation-log.md` - Contains the changes made (used for the summary and testing steps)
4. **Implementation Plan** (if present): `workflow/jira-to-github/<JIRA-NUMBER>/implementation-plan.md` - Contains the chosen approach and edge cases
5. **Exploration Summary** (if present): `workflow/jira-to-github/<JIRA-NUMBER>/exploration-summary.md` - Contains Figma/Confluence context useful for expected behavior

Use the Glob tool to find the most recent workflow directory:
```
workflow/jira-to-github/*/pr-details.md
```

Then use the Read tool to load the files before proceeding.

## Instructions

You are commenting on a JIRA issue after creating a GitHub pull request. Follow these steps:

### Step 1: Validate Prerequisites

Verify that:
1. PR details exist (`pr-details.md`)
2. JIRA issue was analyzed (`current-issue.md`)
3. PR was successfully created (has PR number and URL)

```bash
JIRA_DIR=$(ls -td workflow/jira-to-github/*/ 2>/dev/null | head -1)

if [ ! -f "$JIRA_DIR/pr-details.md" ]; then
  echo "❌ No PR details found"
  echo "Run /push first"
  exit 1
fi
```

### Step 2: Extract Information

From `pr-details.md`, extract:
- PR number
- PR title
- PR URL
- JIRA issue key
- Branch name
- Reviewers

From `current-issue.md`, extract:
- Issue summary
- Acceptance criteria

From `implementation-log.md` (and `implementation-plan.md` if present), extract:
- Implementation summary
- Test results (lint, type check, unit tests, coverage)
- User-facing behavior changes, entry points (screens, flows, feature flags), and edge cases

### Step 3: Derive Manual Testing Instructions

Write steps a QA engineer can follow to verify the feature without reading the code.

Rules:
- Base the steps on the acceptance criteria first, then on the changes in the implementation log
- Keep it short but complete: one numbered item per scenario, merge scenarios that share the same action, aim for 3-6 items
- Each item is a single line: bold scenario name, the action, and the observable expected result
- Cover the happy path, then key edge cases and error states from the plan
- Use only test data. Never include real card numbers, credentials, or PII
- If a change has no user-visible behavior (e.g., refactor), say so and list what to smoke test instead
- Do NOT add Prerequisites, Regression Checks, or Notes for QA sections

**JIRA formatting rules** (the comment body is posted as Markdown):
- Use a plain numbered list (`1.`, `2.`) for test steps
- NEVER start a line with `#` (renders as a large heading)
- NEVER use `**` for nesting or sub-bullets (renders as literal asterisks)
- Keep the action and expected result on the same line, separated by ` → `

### Step 4: Create JIRA Comment

Generate the comment for the JIRA issue:

**Comment Template**:

```markdown
🚀 *Pull Request Created*

A pull request has been created for this issue:

*PR*: [#{PR_NUMBER}: {PR_TITLE}]({PR_URL})
*Branch*: `{BRANCH_NAME}`
*Status*: Open ✓

---

*Implementation Summary*

{IMPLEMENTATION_SUMMARY}

*Test Results*
• ✓ Linting passed
• ✓ Type checking passed
• ✓ Unit tests: {TEST_COUNT} passed
• ✓ Coverage: {COVERAGE}%

*Review*
{REVIEWERS}

---

*Manual Testing Instructions*

*Test Steps*
1. *{SCENARIO}*: {ACTION} → {EXPECTED_RESULT}
2. *{SCENARIO}*: {ACTION} → {EXPECTED_RESULT}
3. *{SCENARIO}*: {ACTION} → {EXPECTED_RESULT}

*Edge Cases / Error States*
• {SCENARIO}: {EXPECTED_RESULT}

---

*Next Steps*
1. CI/CD checks will run automatically
2. Reviewers will be notified
3. QA can verify using the manual testing instructions above
4. Address any feedback from reviewers
5. Merge when approved

_Automated by Claude Code JIRA-to-GitHub workflow_
```

**Example Comment**:

```markdown
🚀 *Pull Request Created*

A pull request has been created for this issue:

*PR*: [#123: [DRT-17270] Add eProtect error code handling](https://github.com/org/repo/pull/123)
*Branch*: `dcppay-17270-eprotect-error-code`
*Status*: Open ✓

---

*Implementation Summary*

- Implemented error code mapping for eProtect responses
- Added user-friendly error messages for common error codes
- Updated analytics events to track eProtect errors
- Modified Zustand store to handle error states
- Added unit tests with 95% coverage

*Test Results*
• ✓ Linting passed
• ✓ Type checking passed
• ✓ Unit tests: 45 passed
• ✓ Coverage: 95%

*Review*
@frontend-lead, @security-reviewer

---

*Manual Testing Instructions*

*Test Steps*
1. *Invalid card number*: Go to Wallet > Add Card, submit a sandbox card that triggers an eProtect error → inline user-friendly error is shown and the card is not saved
2. *Retry after error*: Correct the card number and resubmit → error clears and the card is saved
3. *Analytics*: Repeat the failing submission with the analytics inspector open → eProtect error event fires with the error code

*Edge Cases / Error States*
• eProtect timeout: generic error message is shown and the form stays editable
• Unmapped error code: fallback error message is shown

---

*Next Steps*
1. CI/CD checks will run automatically
2. Reviewers will be notified
3. QA can verify using the manual testing instructions above
4. Address any feedback from reviewers
5. Merge when approved

_Automated by Claude Code JIRA-to-GitHub workflow_
```

### Step 5: Post Comment to JIRA

Use Atlassian MCP to add the comment:

**Using mcp__atlassian__addComment**:
```
{
  "issueKey": "<JIRA-KEY>",
  "body": "<comment-markdown>"
}
```

Do NOT transition, edit, or otherwise modify the issue's status or fields.

### Step 6: Verify and Display Summary

Confirm the comment was posted, then display a concise summary:

```
✓ JIRA Comment Posted

Issue: <JIRA-KEY>
Comment: Posted ✓
  - PR link and implementation summary
  - Manual testing instructions for QA

JIRA URL: <JIRA-URL>
PR URL: <PR-URL>

Next steps:
1. Monitor PR for review feedback
2. Hand off to QA with the manual testing instructions
3. Merge when approved
```

## Error Handling

If errors occur:
1. Log error to `workflow/jira-to-github/<JIRA-NUMBER>/errors.log`
2. Display user-friendly message
3. Suggest recovery action

Common errors:

### Comment Post Error

```
❌ Comment Post Failed

Error: <error-message>

Recommendation:
- Verify Atlassian credentials in MCP configuration
- Check JIRA permissions for adding comments
- Manually post comment to JIRA

Comment text saved to:
workflow/jira-to-github/<JIRA-NUMBER>/jira-comment.txt
```

### Authentication Error

```
❌ JIRA Authentication Failed

Error: Invalid credentials or token expired

Fix:
1. Check Atlassian credentials in .mcp.json
2. Verify API token is valid
3. Ensure JIRA permissions are correct

Try again after fixing authentication.
```

### Network Error

```
❌ Network Error

Error: Could not connect to JIRA

Recommendation:
- Check internet connectivity
- Verify JIRA URL is correct
- Try again in a few moments
```

## Fallback: Manual Update

If automated posting fails, provide manual instructions:

```
ℹ️  Manual Update Instructions

Since automated posting failed, please manually add this comment in JIRA:

1. Go to: <JIRA-URL>

2. Add this comment:

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
<generated-comment-text>
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

## Examples

Example 1: Successful comment
```bash
/update-jira

# → Comment posted with PR link and manual testing instructions
# ✓ Complete
```

Example 2: Authentication error
```bash
/update-jira

# → ❌ Authentication failed
# → Check credentials in .mcp.json
# → Manual instructions provided
```

## Integration with GitHub

If GitHub-JIRA integration is configured, JIRA status changes on PR events (e.g., merge) are handled by GitHub automation, not by this skill.
