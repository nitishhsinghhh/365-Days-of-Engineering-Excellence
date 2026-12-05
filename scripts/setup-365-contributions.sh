
#!/usr/bin/env bash
set -Eeuo pipefail

# ============================================================
# 365 Days - 365 Technical Contributions
# Start: 2026-12-05
# End:   2027-12-04
# ============================================================

ROOT="${1:-365-days-365-contributions}"
START_DATE="2026-12-05"
TOTAL_DAYS=365

# ------------------------------------------------------------
# Validate destination
# ------------------------------------------------------------

if [[ -e "$ROOT" ]] && [[ -n "$(find "$ROOT" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]]; then
    echo "Error: '$ROOT' already exists and is not empty."
    echo "Choose another directory or use an empty directory."
    exit 1
fi

mkdir -p "$ROOT"/{days,templates,evidence}

# ------------------------------------------------------------
# Portable date helper: macOS and Linux
# ------------------------------------------------------------

add_days() {
    local offset="$1"

    python3 -c '
from datetime import date, timedelta
import sys
start = date.fromisoformat(sys.argv[1])
print((start + timedelta(days=int(sys.argv[2]))).isoformat())
' "$START_DATE" "$offset"
}

# ------------------------------------------------------------
# Daily template
# ------------------------------------------------------------

cat > "$ROOT/templates/daily-contribution-template.md" <<'EOF'
# Day NNN — Contribution title

**Date:** YYYY-MM-DD
**Status:** Planned
**Repository / Project:**
**Issue / PR:**
**Commit:**

## Goal

What meaningful engineering outcome will this contribution achieve?

## Problem

Describe the problem or opportunity.

## Investigation

- What did you inspect?
- How did you reproduce the issue?
- What evidence supports your diagnosis?

## Implementation

Describe the technical changes and affected files.

## Validation

- [ ] Unit tests
- [ ] Integration tests
- [ ] Build / lint / static analysis
- [ ] Manual verification
- [ ] Regression testing

**Observed result:**

## Review and delivery

- Reviewers:
- CI status:
- Feedback:
- Merge date and commit:

## Engineering concepts

-

## Reflection

What did you learn? What would you improve?

## References

- Issue:
- Pull request:
- Documentation:
EOF

# ------------------------------------------------------------
# README
# ------------------------------------------------------------

cat > "$ROOT/README.md" <<'EOF'
# 365 Days · 365 Technical Contributions

A year-long engineering challenge to make, validate, and document
one meaningful technical contribution every day.

## Challenge

- Start: 5 December 2026
- Finish: 4 December 2027
- Target: 365 contributions
- Organization: Year → Month → Day

## Repository structure

- `days/` — One Markdown record per challenge day.
- `CONTRIBUTIONS.md` — Master contribution index.
- `MONTHLY-CALENDAR.md` — Month-wise day allocation.
- `templates/` — Reusable daily contribution template.
- `evidence/` — Optional screenshots and test logs.

## Daily workflow

1. Open the Markdown file for the current challenge day.
2. Document the problem and investigation.
3. Record implementation and actual test results.
4. Add relevant issue, PR, and commit links.
5. Update the contribution index.
6. Commit the record.

## Status values

- Planned
- Investigating
- In Progress
- Validated
- Submitted
- Changes Requested
- Merged
- Completed

Do not mark a PR as merged until the hosting platform confirms it.
EOF

# ------------------------------------------------------------
# Contribution index
# ------------------------------------------------------------

cat > "$ROOT/CONTRIBUTIONS.md" <<'EOF'
# Contribution Index

| Day | Date | Contribution | Repository | PR / Issue | Status |
|---:|---|---|---|---|---|
EOF

# ------------------------------------------------------------
# Monthly calendar
# ------------------------------------------------------------

cat > "$ROOT/MONTHLY-CALENDAR.md" <<'EOF'
# Monthly Calendar

| Month | Date range | Challenge days |
|---|---|---:|
EOF

# ------------------------------------------------------------
# Generate 365 daily records
# ------------------------------------------------------------

MONTH_NAMES=(
    january february march april may june
    july august september october november december
)

for ((i=1; i<=TOTAL_DAYS; i++)); do

    DAY_NUMBER=$(printf "%03d" "$i")
    CURRENT_DATE=$(add_days "$((i-1))")

    YEAR="${CURRENT_DATE:0:4}"
    MONTH_NUMBER="${CURRENT_DATE:5:2}"
    DAY="${CURRENT_DATE:8:2}"

    if [[ ! "$MONTH_NUMBER" =~ ^[0-9]{2}$ ]]; then
        echo "ERROR: Invalid month '$MONTH_NUMBER' extracted from '$CURRENT_DATE'"
        exit 1
    fi

    MONTH_NUMBER=$((10#$MONTH_NUMBER))
    MONTH_NAME="${MONTH_NAMES[$((MONTH_NUMBER - 1))]}"
    MONTH=$(printf "%02d-%s" "$MONTH_NUMBER" "$MONTH_NAME")

    DAY_DIR="$ROOT/days/$YEAR/$MONTH"
    EVIDENCE_DIR="$ROOT/evidence/$YEAR/$MONTH/day-$DAY_NUMBER"

    mkdir -p "$DAY_DIR" "$EVIDENCE_DIR"

    FILE="$DAY_DIR/day-$DAY_NUMBER-$CURRENT_DATE.md"

    if [[ "$i" -eq 1 ]]; then

        cat > "$FILE" <<'EOF'
# Day 001 — Go 1.27 default for API-host gateway test runner

**Date:** 2026-12-05
**Status:** Submitted — awaiting review
**Repository:** [cli/cli](https://github.com/cli/cli)
**Pull request:** [#15251](https://github.com/cli/cli/pull/15251)
**Commit:** `170ccbfe762dc9398f59211bdf427e0b9dab7518`

## Problem

The API-host gateway test runner used golang:1.26 by default,
while the repository requires Go 1.27 or newer.

## Implementation

Updated the default image while retaining the environment override:

```bash
IMAGE=${GH_APIHOST_IMAGE:-golang:1.27}
```

## Validation

- Reproduced the failure using Go 1.26.11.
- Tested using golang:1.27.
- Verified CLI and gateway builds.
- Verified assertions in Phases 1, 2, and 3.
- Tested the updated default with a dirty working tree.

## Review status

Submitted and awaiting review when this record was created.
Keep the status as Submitted until GitHub confirms the merge.

## Engineering concepts

- Go toolchain compatibility
- Containerized integration testing
- Environment-variable configuration
- Black-box testing
- Regression validation

## Reflection

A small change can have meaningful engineering impact when it
resolves a reproducible compatibility problem and is validated
against the relevant integration tests.
EOF

        STATUS="Submitted"
        TITLE="Go 1.27 default for API-host gateway runner"
        REPOSITORY="cli/cli"
        PR="[PR #15251](https://github.com/cli/cli/pull/15251)"

    else

        sed \
            -e "s/Day NNN/Day $DAY_NUMBER/" \
            -e "s/YYYY-MM-DD/$CURRENT_DATE/" \
            "$ROOT/templates/daily-contribution-template.md" > "$FILE"

        STATUS="Planned"
        TITLE="Add daily contribution"
        REPOSITORY="—"
        PR="—"

    fi

    printf '| %s | %s | [%s](%s) | %s | %s | %s |\n' \
        "$DAY_NUMBER" \
        "$CURRENT_DATE" \
        "$TITLE" \
        "${FILE#"$ROOT"/}" \
        "$REPOSITORY" \
        "$PR" \
        "$STATUS" \
        >> "$ROOT/CONTRIBUTIONS.md"

    cat > "$EVIDENCE_DIR/README.md" <<EOF
# Evidence — Day $DAY_NUMBER ($CURRENT_DATE)

Store optional supporting material here:

- Screenshots
- Test output
- Build logs
- Technical diagrams

Never store credentials, access tokens, or private customer data.
EOF

done

# ------------------------------------------------------------
# Generate monthly summary
# ------------------------------------------------------------

for ((i=1; i<=TOTAL_DAYS; i++)); do

    CURRENT_DATE=$(add_days "$((i-1))")
    YEAR="${CURRENT_DATE:0:4}"
    MONTH_NUMBER="${CURRENT_DATE:5:2}"
    MONTH_NUMBER=$((10#$MONTH_NUMBER))
    MONTH_NAME="${MONTH_NAMES[$((MONTH_NUMBER - 1))]}"

    if [[ "$i" -eq 1 ]] || [[ "${PREVIOUS_MONTH:-}" != "$YEAR-$MONTH_NUMBER" ]]; then
        MONTH_START_DAY=$(printf "%03d" "$i")
        MONTH_START_DATE="$CURRENT_DATE"
    fi

    NEXT_DATE=""
    if [[ "$i" -lt "$TOTAL_DAYS" ]]; then
        NEXT_DATE=$(add_days "$i")
    fi

    NEXT_MONTH="${NEXT_DATE:0:7}"

    if [[ "$i" -eq "$TOTAL_DAYS" ]] || [[ "$NEXT_MONTH" != "$YEAR-$MONTH_NUMBER" ]]; then

        printf '| %s %s | %s – %s | %s–%s |\n' \
            "$MONTH_NAME" "$YEAR" \
            "$MONTH_START_DATE" "$CURRENT_DATE" \
            "$MONTH_START_DAY" "$(printf "%03d" "$i")" \
            >> "$ROOT/MONTHLY-CALENDAR.md"
    fi

    PREVIOUS_MONTH="$YEAR-$MONTH_NUMBER"

done

# ------------------------------------------------------------
# Completion report
# ------------------------------------------------------------

echo
echo "=============================================="
echo "  365-day contribution repository created"
echo "=============================================="
echo "Location: $ROOT"
echo "Daily records: $TOTAL_DAYS"
echo "Start: $START_DATE"
echo "Finish: 2027-12-04"
echo
echo "Next steps:"
echo "  cd \"$ROOT\""
echo "  git init"
echo "  git add ."
echo "  git commit -m 'docs: initialize 365-day contribution journal'"
echo
    