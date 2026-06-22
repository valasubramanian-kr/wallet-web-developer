#!/bin/bash
# Token Efficiency Evaluator for /pull skill
# Usage: ./evaluate-token-efficiency.sh [specific-issue-file]

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Target ranges
TARGET_MIN_KB=4.5
TARGET_MAX_KB=5.0

echo "=== Token Efficiency Report for /pull skill ==="
echo

if [ $# -eq 1 ]; then
  # Single file evaluation
  ISSUE_FILES=("$1")
else
  # Evaluate all current-issue.md files
  ISSUE_FILES=(workflow/jira-to-github/*/current-issue.md)
fi

total_files=0
optimal_count=0
under_count=0
over_count=0

for issue_file in "${ISSUE_FILES[@]}"; do
  if [ ! -f "$issue_file" ]; then
    echo "${YELLOW}⚠️  No files found. Run /pull first.${NC}"
    exit 0
  fi

  total_files=$((total_files + 1))
  jira_num=$(basename "$(dirname "$issue_file")")

  echo "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo "${BLUE}📋 JIRA: $jira_num${NC}"
  echo

  # Size analysis
  bytes=$(wc -c < "$issue_file")
  kb=$(echo "scale=2; $bytes/1024" | bc)

  if (( $(echo "$kb >= $TARGET_MIN_KB && $kb <= $TARGET_MAX_KB" | bc -l) )); then
    status="${GREEN}✅ OPTIMAL${NC}"
    optimal_count=$((optimal_count + 1))
  elif (( $(echo "$kb < $TARGET_MIN_KB" | bc -l) )); then
    status="${YELLOW}⚠️  UNDER (may lack detail)${NC}"
    under_count=$((under_count + 1))
  else
    status="${RED}❌ OVER (token bloat)${NC}"
    over_count=$((over_count + 1))
  fi

  echo -e "📏 Size: ${kb} KB / ${TARGET_MIN_KB}-${TARGET_MAX_KB} KB - $status"

  # Structure analysis
  tables=$(grep -c "^|" "$issue_file" 2>/dev/null || echo "0")
  bullets=$(grep -cE '^- ' "$issue_file" 2>/dev/null || echo "0")
  long_paragraphs=$(grep -E '^[^#|*-].{200,}' "$issue_file" 2>/dev/null | wc -l | tr -d ' ')

  echo "📊 Structure:"
  if [ "$tables" -ge 2 ]; then
    echo -e "  ${GREEN}✓${NC} Tables: $tables (expected: ≥2)"
  else
    echo -e "  ${RED}✗${NC} Tables: $tables (expected: ≥2)"
  fi

  if [ "$bullets" -gt 5 ]; then
    echo -e "  ${GREEN}✓${NC} Bullet points: $bullets"
  else
    echo -e "  ${YELLOW}⚠${NC} Bullet points: $bullets (consider more for Technical Context)"
  fi

  if [ "$long_paragraphs" -le 2 ]; then
    echo -e "  ${GREEN}✓${NC} Long paragraphs: $long_paragraphs (≤2 expected)"
  else
    echo -e "  ${RED}✗${NC} Long paragraphs: $long_paragraphs (should be ≤2)"
  fi

  # URL deduplication check
  total_urls=$(grep -oE 'https?://[^ )+]+' "$issue_file" 2>/dev/null | wc -l | tr -d ' ')
  unique_urls=$(grep -oE 'https?://[^ )+]+' "$issue_file" 2>/dev/null | sort -u | wc -l | tr -d ' ')

  if [ "$total_urls" -gt 0 ]; then
    if [ "$total_urls" -eq "$unique_urls" ]; then
      echo -e "  ${GREEN}✓${NC} URL deduplication: All $total_urls URLs unique"
    else
      dup_count=$((total_urls - unique_urls))
      echo -e "  ${YELLOW}⚠${NC} URL duplication: $dup_count duplicate(s) found"
    fi
  fi

  # Section presence check
  echo "📑 Required sections:"
  required_sections=(
    "## Issue Details"
    "## Description"
    "## Acceptance Criteria"
    "## Components"
    "## Labels"
    "## Comments"
    "## Confluence Documentation"
    "## Figma Links"
    "## Attachments"
    "## Technical Context"
  )

  missing_sections=0
  for section in "${required_sections[@]}"; do
    if grep -q "$section" "$issue_file"; then
      echo -e "  ${GREEN}✓${NC} $section"
    else
      echo -e "  ${RED}✗${NC} $section (missing)"
      missing_sections=$((missing_sections + 1))
    fi
  done

  # Check for anti-patterns
  echo "🔍 Anti-pattern detection:"

  # Check if Figma/Confluence links appear in Description section
  desc_section=$(sed -n '/^## Description$/,/^## /p' "$issue_file")
  if echo "$desc_section" | grep -qE 'https://(www\.)?figma\.com'; then
    echo -e "  ${RED}✗${NC} Figma links in Description section (should only be in ## Figma Links)"
  else
    echo -e "  ${GREEN}✓${NC} No Figma links in Description"
  fi

  if echo "$desc_section" | grep -qE 'https://.*\.atlassian\.net/wiki'; then
    echo -e "  ${RED}✗${NC} Confluence links in Description section (should only be in ## Confluence Documentation)"
  else
    echo -e "  ${GREEN}✓${NC} No Confluence links in Description"
  fi

  # Check for generic commentary
  if grep -qE '(This is important because|The purpose of this is|Note that|It should be noted)' "$issue_file"; then
    echo -e "  ${YELLOW}⚠${NC} Generic commentary detected (consider removing)"
  else
    echo -e "  ${GREEN}✓${NC} No generic commentary"
  fi

  echo
done

# Summary
echo "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo "${BLUE}📊 SUMMARY${NC}"
echo
echo "Total files evaluated: $total_files"
echo -e "${GREEN}✅ Optimal:${NC} $optimal_count"
echo -e "${YELLOW}⚠️  Under:${NC} $under_count"
echo -e "${RED}❌ Over:${NC} $over_count"
echo
echo "Target ranges by skill output:"
echo "  current-issue.md: ${TARGET_MIN_KB}-${TARGET_MAX_KB} KB"
echo "  exploration-summary.md: 10-15 KB"
echo "  implementation-plan.md: 15-20 KB"
echo "  review-log.md: 6.5-7 KB"
echo

# Exit code based on results
if [ $over_count -gt 0 ] || [ $missing_sections -gt 0 ]; then
  exit 1
else
  exit 0
fi
