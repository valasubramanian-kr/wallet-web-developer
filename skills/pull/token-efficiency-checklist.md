# Token Efficiency Checklist for /pull Skill

## Output Quality Checks

Run this checklist against generated `current-issue.md` files:

### ✅ Structure Optimization

- [ ] **Tables used for structured data** (Issue Details, Attachments)
- [ ] **Bullet points** for Technical Context (not paragraphs/subsections)
- [ ] **No duplicate links** (Figma/Confluence appear ONLY in dedicated sections)
- [ ] **Concise descriptions** (factual, no verbose commentary)
- [ ] **"None" instead of explanations** for missing data

### ✅ Content Deduplication

- [ ] **Description section**: Contains ONLY text, no URLs
- [ ] **Figma Links section**: All Figma URLs consolidated here
- [ ] **Confluence Documentation**: All Confluence URLs here
- [ ] **No repeated information** across sections

### ✅ Size Compliance

| Output File | Target Size | Actual Size | Status |
|-------------|-------------|-------------|--------|
| current-issue.md | 4.5-5 KB | ___ KB | ✅/⚠️/❌ |

### ✅ Pattern Violations

Common bloat patterns to avoid:

1. **Verbose paragraph explanations** → Use bullet points
2. **Code blocks in context sections** → Use file references (`path/file.ts:function()`)
3. **Duplicate URLs across sections** → Single source of truth per URL type
4. **Generic commentary** → Remove phrases like "This is important because..." or "The purpose of this is..."
5. **Explanations for obvious items** → If a field is "None", just state "None"

## Evaluation Commands

### Check output size:
```bash
wc -c workflow/jira-to-github/*/current-issue.md | awk '{
  kb = $1/1024;
  status = (kb >= 4.5 && kb <= 5.0) ? "✅" : (kb < 4.5 ? "⚠️" : "❌");
  print $2 ": " kb " KB " status
}'
```

### Count tables vs paragraphs:
```bash
# Tables (should be ≥2 for Issue Details + Attachments)
grep -c "^|" workflow/jira-to-github/*/current-issue.md

# Long paragraphs (should be minimal)
grep -E "^[^#|-].{200,}" workflow/jira-to-github/*/current-issue.md | wc -l
```

### Detect duplicate URLs:
```bash
# Find URLs appearing in multiple sections
grep -oE 'https?://[^ ]+' workflow/jira-to-github/*/current-issue.md | sort | uniq -c | sort -rn
```

### Measure Technical Context verbosity:
```bash
# Should be bullet points, not paragraphs
sed -n '/## Technical Context/,/^---/p' workflow/jira-to-github/*/current-issue.md | \
  grep -cE '^- '  # Count bullet points (should be high)
```

## Automated Evaluation Script

```bash
#!/bin/bash
# Run full token efficiency analysis

ISSUE_FILE="$1"

if [ ! -f "$ISSUE_FILE" ]; then
  echo "Usage: ./evaluate.sh workflow/jira-to-github/<NUM>/current-issue.md"
  exit 1
fi

echo "=== Token Efficiency Analysis ==="
echo "File: $ISSUE_FILE"
echo

# Size check
BYTES=$(wc -c < "$ISSUE_FILE")
KB=$(echo "scale=2; $BYTES/1024" | bc)
echo "📏 Size: ${KB} KB (target: 4.5-5 KB)"

# Structure checks
TABLES=$(grep -c "^|" "$ISSUE_FILE" || echo "0")
BULLETS=$(grep -cE '^- ' "$ISSUE_FILE" || echo "0")
PARAGRAPHS=$(grep -cE '^[^#|-].{200,}' "$ISSUE_FILE" || echo "0")

echo "📊 Structure:"
echo "  - Tables: $TABLES (expected: ≥2)"
echo "  - Bullets: $BULLETS (expected: high)"
echo "  - Long paragraphs: $PARAGRAPHS (expected: ≤2)"

# Deduplication check
TOTAL_URLS=$(grep -oE 'https?://[^ ]+' "$ISSUE_FILE" | wc -l)
UNIQUE_URLS=$(grep -oE 'https?://[^ ]+' "$ISSUE_FILE" | sort -u | wc -l)

if [ "$TOTAL_URLS" -gt "$UNIQUE_URLS" ]; then
  echo "⚠️  URL Duplication: $TOTAL_URLS total, $UNIQUE_URLS unique"
else
  echo "✅ URL Deduplication: All URLs unique"
fi

# Final assessment
if (( $(echo "$KB >= 4.5 && $KB <= 5.0 && $TABLES >= 2 && $PARAGRAPHS <= 2" | bc -l) )); then
  echo
  echo "✅ PASS: Token-efficient output"
else
  echo
  echo "❌ FAIL: Review optimization guidelines"
fi
```

## Regression Testing

### Baseline Dataset

Create a test suite with known JIRA issues:

```bash
# Test cases with varying complexity
/pull DRT-17270  # Standard feature (baseline)
/pull DRT-XXXXX  # Complex issue with many attachments
/pull DRT-YYYYY  # Minimal issue (no Confluence, no attachments)
```

Track output sizes over time:

```csv
jira_key,date,size_kb,status
DRT-17270,2026-06-19,4.8,OPTIMAL
DRT-17345,2026-06-19,5.2,OVER
DRT-17410,2026-06-19,4.3,UNDER
```

### Red Flags

| Symptom | Diagnosis | Fix |
|---------|-----------|-----|
| File size >5 KB | Verbose descriptions or duplicate content | Apply checklist above |
| File size <4 KB | Missing sections or insufficient detail | Verify all JIRA fields extracted |
| Token budget exceeded | Agent reading unnecessary files | Verify sub-agent constraints (no code reads) |
| Slow execution | Too many MCP calls or file operations | Check for redundant API calls |

## Integration with CI/CD

Add to `.github/workflows/validate-skills.yml`:

```yaml
- name: Validate Token Efficiency
  run: |
    for md in workflow/jira-to-github/*/current-issue.md; do
      ./skills/pull/evaluate.sh "$md"
    done
```
