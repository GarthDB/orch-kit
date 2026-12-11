#!/bin/sh
# pre-review.sh <pr>: run before asking for review. Complements tools/pr-gate/pr-gate.sh (run that first).
# Catches the repeat CHANGES causes in lessons.md: L-17 (ids in public text), L-14 (stale body claims), mutation-check rule.
# Exit 1 on any FAIL; WARN lines are advice. Needs gh + jq.
R=adobe/spectrum-design-data
pr=${1:?usage: pre-review.sh <pr>}
fail=0
f() { echo "FAIL: $*"; fail=1; }
w() { echo "WARN: $*"; }
json=$(gh pr view "$pr" -R $R --json body,headRefOid,files) || exit 2
body=$(printf "%s" "$json" | jq -r .body)
head=$(printf "%s" "$json" | jq -r .headRefOid | cut -c1-9)
files=$(printf "%s" "$json" | jq -r '.files[].path')
# added lines of changeset files + PR body = public text
cs=$(gh api "repos/$R/pulls/$pr/files" --paginate --jq '.[] | select(.filename|startswith(".changeset/")) | .patch' | grep '^+' )
text=$(printf '%s\n%s\n' "$body" "$cs")

ids=$(printf '%s' "$text" | grep -o -E '\bA[0-9]{2,4}\b|spectrum-design-data-[a-z0-9.]+|\b(hd0g|5m92|qkj5|p6ga|ohs0|94pk|h890|hzje|xd4v|zl96|k3s3|hck9|8pir|v3ar)(\.[0-9]+)*\b' | sort -u | tr '\n' ' ')
[ -n "$ids" ] && f "internal ids in public text (L-17): $ids"

printf '%s' "$body" | grep -q "$head" || f "PR body never mentions head $head: pr-gate table is stale (L-14); re-run pr-gate after the last commit/merge and paste it"
printf '%s' "$body" | grep -E '^\|.*\|.*FAIL' | grep -v -i 'advisory\|render compare' >/dev/null && f "PR body pasted a pr-gate row with FAIL: fix it or explain, then re-run (L-14)"
printf '%s' "$body" | grep -q 'pr-gate' || w "no pr-gate table in the PR body"

if printf '%s\n' "$files" | grep -q -E '^(sdk/|packages/design-data-spec/behaviors/|tools/)'; then
  printf '%s' "$body" | grep -q -i 'mutat' || w "touches code but body has no mutation-check evidence (rule since #2205): drop each new guard/branch and show a test fails"
fi
printf '%s' "$text" | grep -v '^|' | grep -n -i -E 'unchanged|no new |no change in|still (passes|green)' | head -5 | sed 's/^/WARN: claim to re-verify on this head (L-14): /'
[ $fail = 0 ] && echo "pre-review: no FAIL (head $head)"
exit $fail
