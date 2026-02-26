#!/bin/bash
# Fully Integrated DailyDigest Runner
# Searches both Gmail accounts simultaneously via dual MCP servers

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
OUTPUT_FILE="digests/digest_${TODAY}.md"
MIN_DIGEST_SIZE=500  # bytes — below this means digest failed

mkdir -p digests

echo "DailyDigest - Fully Automated"
echo "================================="
echo "Date: $TODAY"
echo ""
echo "Gmail accounts:"
echo "  - Work (epark@hiya.com) via gmail-work MCP"
echo "  - Personal (ethan.ys.park@gmail.com) via gmail-personal MCP"
echo ""

# Step 1: Launch Claude Code with dual-account prompt
echo "Step 1/2: Collecting emails from both accounts..."

CLAUDE_PROMPT=$(cat << 'EOF'
Search BOTH my Gmail accounts for design-related emails from the last 24 hours and create a comprehensive digest.

## Gmail Accounts:
- **Work** (epark@hiya.com): use `mcp__gmail_work__search_emails` and `mcp__gmail_work__read_email`
- **Personal** (ethan.ys.park@gmail.com): use `mcp__gmail_personal__search_emails` and `mcp__gmail_personal__read_email`

## Search for:
- From: info@baymard.com, noreply@medium.com, inspirex@maily.so, lenny+how-i-ai@substack.com
- Keywords: inspireX, medium, daily digest, UX, UI, prototype, AI, sketch

## Step-by-step instructions:

### Step A: Search & read emails
1. Search both accounts in parallel
2. Read the full content of each matched email

### Step B: Summarize from email body first
- 이메일 본문을 먼저 읽고 그 내용으로 기본 요약을 작성한다
- Medium Daily Digest는 이메일 본문에 이미 아티클 제목, 저자, 요약이 포함되어 있으므로 본문만으로 충분히 요약 가능

### Step C: 선별적 링크 방문 (WebFetch만 사용)
- 이메일당 가장 중요한 링크 2-3개만 WebFetch로 방문하여 요약을 보강한다
- Medium 아티클 중 가장 흥미로운 1-2개만 Freedium 프록시(https://freedium.cfd/ + 원본URL)로 WebFetch 방문
- Playwright(browser_navigate, browser_snapshot 등)는 절대 사용하지 않는다
- WebFetch가 실패하면 이메일 본문 기반 요약으로 충분하다 — 실패해도 넘어간다

### Step D: 결과 출력
아래 포맷 그대로 출력한다. 한국어로 요약을 작성한다.

## Output format (이 포맷을 정확히 따를 것):

# Design Digest - [date]

---

## 🏢 [Work] [Sender] - [Subject]   (Work 계정이면 🏢, Personal 계정이면 🏠 아이콘 사용)

**Received:** [Time]
**Source:** [sender] → [recipient]

**Summary:**
[300-500자 한국어 요약. 이메일 본문 + 방문한 링크 내용을 종합]

**Links:**
- [Title](URL): [Brief description]

---

## 🏠 [Personal] Medium Daily Digest - [Subject/Theme]

**Received:** [Time]
**Source:** noreply@medium.com → [recipient]

### Highlight 1: "[Article Title]"
**Author:** [Author] | [read time] | [claps]
**Link:** [Article Title](https://medium.com/actual-article-url)
[한국어 요약 paragraphs]

### Highlight 2: "[Article Title]"
**Author:** [Author] | [read time] | [claps]
**Link:** [Article Title](https://medium.com/actual-article-url)
[한국어 요약 paragraphs]

### 기타 주목할 아티클:
- [Article Title](URL) (Author, Publication) — [한줄 요약]

---

## Key Takeaways

1. [핵심 인사이트 1]
2. [핵심 인사이트 2]
3. [핵심 인사이트 3]

IMPORTANT: Playwright는 절대 사용하지 말 것. WebFetch만 사용.
IMPORTANT: 모든 아티클에 클릭 가능한 원본 URL을 반드시 포함할 것.
IMPORTANT: 이메일이 없으면 "오늘은 새로운 디자인 관련 이메일이 없습니다."라고만 출력할 것.

CRITICAL OUTPUT RULE:
- 너의 최종 응답의 첫 번째 글자는 반드시 "#"이어야 한다. 즉 "# Design Digest - ..."로 시작해야 한다.
- "No luck", "Here's the", "검색 완료", "I have enough" 같은 도입부/설명/코멘트를 절대 포함하지 마라.
- 최종 응답 = 마크다운 다이제스트 본문 전체. 그 외 아무것도 출력하지 마라.
EOF
)

echo "Launching Claude Code (10min timeout)..."
echo ""

# Run claude with 10-minute timeout to prevent infinite hangs
# macOS doesn't have GNU timeout — use a watchdog subprocess
set +e
# Start a watchdog that kills the parent script's claude process after 600s
( sleep 600; echo "ERROR: Claude timed out after 10 minutes"; kill $$ 2>/dev/null ) &
WATCHDOG_PID=$!

claude -p "$CLAUDE_PROMPT" --dangerously-skip-permissions > "$OUTPUT_FILE" 2>/dev/null
CLAUDE_EXIT=$?

# Kill the watchdog since claude finished in time
kill "$WATCHDOG_PID" 2>/dev/null
wait "$WATCHDOG_PID" 2>/dev/null
set -e

if [ $CLAUDE_EXIT -ne 0 ]; then
    echo "ERROR: Claude exited with code $CLAUDE_EXIT"
    exit 1
fi

# Strip any preamble before the actual markdown digest
# Claude sometimes prepends conversational text before "# Design Digest"
if grep -qn '^# Design Digest' "$OUTPUT_FILE"; then
    START_LINE=$(grep -n '^# Design Digest' "$OUTPUT_FILE" | head -1 | cut -d: -f1)
    if [ "$START_LINE" -gt 1 ]; then
        tail -n +"$START_LINE" "$OUTPUT_FILE" > "${OUTPUT_FILE}.tmp"
        mv "${OUTPUT_FILE}.tmp" "$OUTPUT_FILE"
        echo "(Stripped $((START_LINE - 1)) preamble lines)"
    fi
fi

# Validate digest file size — must be at least MIN_DIGEST_SIZE bytes
if [ ! -f "$OUTPUT_FILE" ]; then
    echo "ERROR: Digest file was not created: $OUTPUT_FILE"
    exit 1
fi

FILE_SIZE=$(wc -c < "$OUTPUT_FILE" | tr -d ' ')
if [ "$FILE_SIZE" -lt "$MIN_DIGEST_SIZE" ]; then
    echo "ERROR: Digest file is too small (${FILE_SIZE} bytes < ${MIN_DIGEST_SIZE} bytes minimum)"
    echo "Content:"
    head -20 "$OUTPUT_FILE"
    echo ""
    echo "Skipping Notion upload to avoid pushing empty/broken content."
    exit 1
fi

echo ""
echo "Digest saved to: $OUTPUT_FILE (${FILE_SIZE} bytes)"

# Step 2: Save to Notion
echo ""
echo "Step 2/2: Saving to Notion..."

./save_to_notion.sh "$OUTPUT_FILE"

echo ""
echo "DailyDigest Complete!"
echo "========================"
echo ""
echo "Digest saved to:"
echo "  - File: $OUTPUT_FILE"
echo "  - Notion → Daily Digest → ${TODAY}"
echo ""
