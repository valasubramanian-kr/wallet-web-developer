---
disable-model-invocation: true
---

# Implementation Planning Skill

## Purpose

Design technical approach based on JIRA analysis with human-in-the-loop clarification to ensure alignment before coding.

## Usage

```bash
/plan
```

(Must be run after `/pull`)

## What This Skill Does

1. **Load Issue Context**: Reads `current-issue.md` from the most recent JIRA analysis
2. **Search Patterns**: Familiarize with code base to to find current best practices, project specific skills, standards, rules, existing implementations
3. **Fetch Figma Designs**: Retrieves design files if linked in JIRA
4. **Ask Clarification Questions**: Uses human-in-the-loop to clarify ambiguities
5. **Generate Implementation Plan**: Creates detailed technical plan with files, tests, risks
6. **Save Plan**: Outputs to `implementation-plan.md`

## Instructions

You are coordinating the creation of an implementation plan for a JIRA issue. This skill spawns a Plan agent to design the technical approach autonomously with human-in-the-loop clarifications.

**CRITICAL**: Your ONLY job is to:
1. Create an implementation plan for a JIRA issue
2. Spawn a 'Plan' sub-agent using the Task tool
3. Report the agent's results to the user

**DO NOT**:
- Fetch JIRA data yourself
- If the sub-agent fails, DO NOT retry the work yourself - report the failure to the user

### Step 1: Verify Prerequisites

Verify that the JIRA analysis exists:

```bash
JIRA_DIR=$(ls -td workflow/jira-to-github/*/ 2>/dev/null | head -1)
if [ ! -f "$JIRA_DIR/current-issue.md" ]; then
  echo "❌ No JIRA analysis found. Run /pull first."
  exit 1
fi
```

### Step 2: Spawn Planning Agent

Use the Task tool to spawn a `Plan` agent to create the implementation plan autonomously:

**Agent Prompt**:
```
Create a TOKEN-OPTIMIZED implementation plan for the JIRA issue.

OPTIMIZATION GOAL: Generate plan in 15-20 KB (250-350 lines) instead of 30+ KB (700+ lines)
- Use tables over paragraphs (60% more efficient)
- Reference files instead of code examples (saves 3-5 KB)
- Check CLAUDE.md first to skip redundant searches (saves 20-30k tokens)

CONTEXT FILES LOADED:
- Current issue analysis: workflow/jira-to-github/*/current-issue.md

Tasks:

1. Read and understand the issue context from current-issue.md:
   - Requirements and acceptance criteria
   - Technical context and dependencies
   - Figma and Confluence documentation

2. Search for patterns in the codebase (OPTIMIZED for token efficiency):

   CRITICAL - Check CLAUDE.md first:
   - Read CLAUDE.md if it exists (usually at project root)
   - If CLAUDE.md documents architecture, patterns, testing approach, error handling, analytics:
     → SKIP searching for these - reference CLAUDE.md instead
     → This saves 20-30k tokens on redundant exploration

   Targeted searches (only if NOT in CLAUDE.md):
   - Find specific files mentioned in current-issue.md
   - Search for 1-2 reference implementations (e.g., existing similar component)
   - Identify key patterns from reference files
   - Locate 1 test example file

   AVOID broad searches like:
   ❌ "card", "wallet", "paymentMethod" (returns too many results)
   ❌ "error", "validation", "exception" (generic patterns)
   ❌ "analytics", "tracking", "event" (if already in CLAUDE.md)

   DO targeted searches like:
   ✅ "AddCardForm.tsx" (specific component mentioned in issue)
   ✅ "isBankCard" (find exact pattern to follow)
   ✅ "CardList.test.tsx" (one test example)

3. Fetch Figma designs if applicable:
   - Use Figma MCP if Figma links found in current-issue.md
   - Extract component specifications and visual layouts
   - Identify design tokens (colors, spacing, typography)

4. CRITICAL - Human-in-the-loop clarifications:
   - Analyze the issue for ambiguities:
     - Unclear requirements or expected behavior
     - Multiple valid technical approaches
     - Integration points with existing systems
     - Edge cases and error scenarios
     - UI/UX decisions if designs are ambiguous

   - Use AskUserQuestion to clarify (2-4 most important questions):
     - Ask specific, focused questions
     - Provide context for why clarification is needed
     - Offer concrete options when applicable

   Example question format:
   {
     "question": "How should eProtect validation errors be displayed?",
     "header": "Error UI",
     "options": [
       {"label": "Inline messages", "description": "Show errors below form fields"},
       {"label": "Modal dialog", "description": "Display error details in a modal"},
       {"label": "Toast notification", "description": "Show toast at top of page"}
     ]
   }

5. Generate TOKEN-OPTIMIZED implementation plan with this structure:

TOKEN OPTIMIZATION RULES (CRITICAL):
✅ DO:
- Use tables for file changes (60% more efficient than paragraphs)
- Reference files: "See: path/file.ts:functionName()" instead of code blocks
- Use bullet points and brief descriptions
- Keep testing strategy brief (detailed tests go in /test skill)
- Single source of truth (no duplicate info across sections)

❌ DO NOT:
- Include full code examples (use file references instead)
- Write verbose paragraph explanations for each file
- Duplicate information across sections
- Add "Project-Specific Patterns" section (reference CLAUDE.md instead)
- Include generic team knowledge (architecture, testing approach)
- Append full revision histories (use brief changelog instead)

# Implementation Plan: <JIRA-KEY>

## Summary
<1-2 sentence summary of the implementation approach>

## Clarifications
<Brief list of questions asked and answers received - bullet points only>

## Technical Approach
<2-3 sentences describing implementation approach>
<Reference CLAUDE.md for patterns if applicable>

## Files to Change

### New Files
| File Path | Purpose |
|-----------|---------|
| path/to/new-file.ts | Brief purpose |
| path/to/test.spec.ts | Test coverage |

### Modified Files
| File | Changes | Key Details |
|------|---------|-------------|
| path/file.ts | Add enum value, new field | Follow pattern in: existing-file.ts:123 |
| path/component.tsx | Add cardType prop | See: AddCardForm.tsx for reference |

**Code Reference Format** (NO full code blocks):
- See: `src/utils/wallet.ts:isBankCard()` for pattern to follow
- Follow: `AddCardForm.tsx` prop pattern
- Reuse: existing `addCard()` method in walletService

## Implementation Steps
1. **Type definitions** → files: wallet.ts, types.ts
2. **UI components** → files: CardList.tsx, AddCardForm.tsx
3. **State management** → files: walletSlice.ts, useCardActions.ts
4. **Testing** → files: *.test.tsx (see /test skill for details)

## Key Decisions
- Pattern: <brief description or reference to CLAUDE.md>
- Architecture: <any significant changes>
- Dependencies: <list if adding new packages>

## Testing (Brief Overview)
- Unit tests: AddCardForm, wallet utils, CardList
- Integration: End-to-end card add flow
- Manual: Browser testing, checkout flow

**Detailed test specs will be in /test skill output**

## Risks & Mitigations
- **Risk 1**: <brief description> → Mitigation: <brief solution>
- **Security**: <PCI/eProtect considerations if applicable>

## Acceptance Criteria
| AC | Implementation | Verification |
|----|----------------|--------------|
| AC1: <criterion> | Files: x.ts, y.tsx | Test: test-name.spec.ts |

## Figma (if applicable)
- Components: <list>
- Design tokens: <reference to design file>
- Implementation: See files in "Modified Files" table above

## Revision History
*First revision - keep this section minimal*
*If revisions occur, use this format:*
- YYYY-MM-DD R1: <brief change description>
- YYYY-MM-DD R2: <brief change description>

**IMPORTANT**: When revising the plan:
- Update sections above with final version
- Add brief entry to "Revision History"
- DO NOT append full duplicate sections

---
*Plan generated: <timestamp>*

6. Save the implementation plan to: workflow/jira-to-github/<JIRA-NUMBER>/implementation-plan.md

   TARGET METRICS:
   - Target plan size: 15-20 KB (vs previous 30+ KB)
   - Target lines: 250-350 lines (vs previous 700+ lines)
   - Token reduction: 40-50% compared to verbose format

7. Display summary to user showing:
   - Plan file location
   - Plan file size (KB)
   - Count of files to modify
   - Count of new files to create
   - 1-sentence summary of technical approach
   - Next step: Run /review to ask user to review the implementation plan

ERROR HANDLING:
- If no JIRA analysis found: Exit with error message
- If Figma access denied: Continue without Figma, note in plan
- If user declines clarifications: Proceed with best-effort assumptions, document in plan
- Log all errors to: workflow/jira-to-github/<JIRA-NUMBER>/errors.log
```

### Step 3: Monitor Agent Progress

The Plan agent will run autonomously with human-in-the-loop clarifications. When complete, it will have:
- Analyzed the issue context
- Searched codebase for similar patterns
- Asked clarification questions via AskUserQuestion
- Fetched Figma designs if available
- Created comprehensive implementation plan in workflow/jira-to-github/<JIRA-NUMBER>/implementation-plan.md
- Displayed summary to user

## Error Handling

If errors occur:
1. Log error to `workflow/jira-to-github/<JIRA-NUMBER>/errors.log`
2. Display user-friendly message
3. Suggest recovery action

Common errors:
- **No JIRA analysis found**: Run `/pull` first
- **Figma access denied**: Verify Figma link is public or team-shared
- **User declined to clarify**: Proceed with best-effort assumptions (document in plan)

## Examples
