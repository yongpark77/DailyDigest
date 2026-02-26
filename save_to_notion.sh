#!/bin/bash
# DailyDigest → Notion 완전 자동화
# 사용법: ./save_to_notion.sh [digest_file.md]

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Load credentials
source .notion_credentials

TODAY=$(date +"%Y-%m-%d")

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# 파일 지정
if [ $# -eq 1 ]; then
    DIGEST_FILE="$1"
else
    DIGEST_FILE="digests/digest_${TODAY}.md"
fi

if [ ! -f "$DIGEST_FILE" ]; then
    echo -e "${RED}❌ 파일을 찾을 수 없습니다: $DIGEST_FILE${NC}"
    exit 1
fi

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    DailyDigest → Notion (자동)         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

echo -e "${YELLOW}[1/2] Markdown을 Notion 블록으로 변환 중...${NC}"

# Python script to convert markdown and send to Notion
python3 - "$DIGEST_FILE" "$NOTION_API_KEY" "$NOTION_PAGE_ID" "$TODAY" <<'PYTHON'
import sys
import json
import re
import urllib.request
import urllib.error

markdown_file = sys.argv[1]
api_key = sys.argv[2]
parent_page_id = sys.argv[3]
today = sys.argv[4]

with open(markdown_file, 'r', encoding='utf-8') as f:
    content = f.read()

HEADERS = {
    "Authorization": f"Bearer {api_key}",
    "Content-Type": "application/json",
    "Notion-Version": "2022-06-28"
}


def parse_inline(text):
    """Parse inline markdown (bold, links, mixed) into Notion rich_text array."""
    rich_text = []
    # Pattern matches: **bold**, [text](url), **[text](url)**, or plain text
    pattern = r'(\*\*\[([^\]]+)\]\(([^)]+)\)\*\*|\*\*(.*?)\*\*|\[([^\]]+)\]\(([^)]+)\)|[^*\[]+|\*(?!\*)|\[)'
    pos = 0
    s = text

    while pos < len(s):
        # Try bold+link: **[text](url)**
        m = re.match(r'\*\*\[([^\]]+)\]\(([^)]+)\)\*\*', s[pos:])
        if m:
            rich_text.append({
                "type": "text",
                "text": {"content": m.group(1), "link": {"url": m.group(2)}},
                "annotations": {"bold": True}
            })
            pos += m.end()
            continue

        # Try bold: **text**
        m = re.match(r'\*\*(.*?)\*\*', s[pos:])
        if m:
            rich_text.append({
                "type": "text",
                "text": {"content": m.group(1)},
                "annotations": {"bold": True}
            })
            pos += m.end()
            continue

        # Try link: [text](url)
        m = re.match(r'\[([^\]]+)\]\(([^)]+)\)', s[pos:])
        if m:
            rich_text.append({
                "type": "text",
                "text": {"content": m.group(1), "link": {"url": m.group(2)}}
            })
            pos += m.end()
            continue

        # Plain text: consume until next special character
        m = re.match(r'[^*\[]+', s[pos:])
        if m:
            rich_text.append({
                "type": "text",
                "text": {"content": m.group(0)}
            })
            pos += m.end()
            continue

        # Fallback: consume one character
        rich_text.append({
            "type": "text",
            "text": {"content": s[pos]}
        })
        pos += 1

    return rich_text if rich_text else [{"type": "text", "text": {"content": text}}]


def make_block(block_type, rich_text):
    """Create a Notion block of the given type with rich_text content."""
    return {
        "object": "block",
        "type": block_type,
        block_type: {"rich_text": rich_text}
    }


# Convert markdown to Notion blocks
blocks = []
lines = content.split('\n')
page_title = f"Design Digest - {today}"  # default

i = 0
in_key_takeaways = False

while i < len(lines):
    line = lines[i]
    stripped = line.strip()

    if not stripped:
        i += 1
        continue

    # H1: Page title (extract, don't create block)
    if stripped.startswith('# '):
        page_title = stripped[2:].strip()
        i += 1
        continue

    # Horizontal rule
    if stripped == '---' or stripped == '***' or stripped == '___':
        in_key_takeaways = False
        blocks.append({
            "object": "block",
            "type": "divider",
            "divider": {}
        })
        i += 1
        continue

    # H2: Section headers — check if Key Takeaways
    if stripped.startswith('## '):
        section = stripped[3:].strip()
        if 'key takeaway' in section.lower() or 'takeaway' in section.lower():
            in_key_takeaways = True
            # Key Takeaways header as heading_2
            blocks.append(make_block("heading_2", parse_inline(section)))
        else:
            in_key_takeaways = False
            blocks.append(make_block("heading_2", parse_inline(section)))
        i += 1
        continue

    # H3: Sub-section headers
    if stripped.startswith('### '):
        title = stripped[4:].strip()
        blocks.append(make_block("heading_3", parse_inline(title)))
        i += 1
        continue

    # Key Takeaways items as callout blocks
    if in_key_takeaways and re.match(r'^\d+\.', stripped):
        text = re.sub(r'^\d+\.\s*', '', stripped)
        blocks.append({
            "object": "block",
            "type": "callout",
            "callout": {
                "rich_text": parse_inline(text),
                "icon": {"type": "emoji", "emoji": "💡"}
            }
        })
        i += 1
        continue

    # Numbered list: 1. text
    if re.match(r'^\d+\.\s', stripped):
        text = re.sub(r'^\d+\.\s*', '', stripped)
        blocks.append(make_block("numbered_list_item", parse_inline(text)))
        i += 1
        continue

    # Bullet list: - text
    if stripped.startswith('- '):
        text = stripped[2:]
        blocks.append(make_block("bulleted_list_item", parse_inline(text)))
        i += 1
        continue

    # Blockquote: > text
    if stripped.startswith('> '):
        quote_text = stripped[2:].strip()
        blocks.append(make_block("quote", parse_inline(quote_text)))
        i += 1
        continue

    # Bold label: **Label:** value
    m = re.match(r'^\*\*(.*?):\*\*\s*(.*)', stripped)
    if m:
        label, value = m.groups()
        rt = [{"type": "text", "text": {"content": f"{label}: "}, "annotations": {"bold": True}}]
        if value:
            rt.extend(parse_inline(value))
        blocks.append(make_block("paragraph", rt))
        i += 1
        continue

    # Generated timestamp (*생성... or *Generated...)
    if stripped.startswith('*생성') or stripped.startswith('*Generated'):
        blocks.append({
            "object": "block",
            "type": "paragraph",
            "paragraph": {
                "rich_text": [{"type": "text", "text": {"content": stripped.strip('*')}, "annotations": {"italic": True, "color": "gray"}}]
            }
        })
        i += 1
        continue

    # Regular paragraph with inline formatting
    if stripped:
        blocks.append(make_block("paragraph", parse_inline(stripped)))

    i += 1


# --- Send to Notion API ---

# Create page with first 100 blocks
page_data = {
    "parent": {"page_id": parent_page_id},
    "icon": {"type": "emoji", "emoji": "📧"},
    "properties": {
        "title": {
            "title": [{"type": "text", "text": {"content": page_title}}]
        }
    },
    "children": blocks[:100]
}

data = json.dumps(page_data).encode('utf-8')
req = urllib.request.Request("https://api.notion.com/v1/pages", data=data, headers=HEADERS, method='POST')

try:
    with urllib.request.urlopen(req) as response:
        result = json.loads(response.read().decode('utf-8'))
        page_id = result.get('id', '')
        page_url = result.get('url', '')
        print(f"PAGE_CREATED:{page_url}")
except urllib.error.HTTPError as e:
    error_body = e.read().decode('utf-8')
    print(f"ERROR:{e.code}:{error_body}", file=sys.stderr)
    sys.exit(1)

# Append remaining blocks in batches of 100
remaining = blocks[100:]
batch_num = 1
while remaining:
    batch = remaining[:100]
    remaining = remaining[100:]

    append_data = {"children": batch}
    data = json.dumps(append_data).encode('utf-8')
    url = f"https://api.notion.com/v1/blocks/{page_id}/children"
    req = urllib.request.Request(url, data=data, headers=HEADERS, method='PATCH')

    try:
        with urllib.request.urlopen(req) as response:
            response.read()
            print(f"BATCH_{batch_num}:appended {len(batch)} blocks")
            batch_num += 1
    except urllib.error.HTTPError as e:
        error_body = e.read().decode('utf-8')
        print(f"ERROR:batch_{batch_num}:{e.code}:{error_body}", file=sys.stderr)
        sys.exit(1)

total = len(blocks)
print(f"TOTAL_BLOCKS:{total}")
PYTHON

RESULT=$?

if [ $RESULT -eq 0 ]; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              ✅ 완료!                  ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "📂 위치: Notion → Daily Digest → $TODAY"
    echo ""
    echo "✅ 모든 작업이 자동으로 완료되었습니다!"
    echo ""
    echo "✓ 클릭 가능한 하이퍼링크"
    echo "✓ 텍스트 포맷팅 (굵기, 제목)"
    echo "✓ 불릿/번호 리스트"
    echo "✓ 섹션 구분 (구분선)"
    echo "✓ Key Takeaways 콜아웃"
    echo "✓ 페이지 이모지 아이콘 (📧)"
    echo ""
else
    echo -e "${RED}❌ Notion 저장 실패${NC}"
    echo ""
    echo "확인 사항:"
    echo "1. Notion Integration이 페이지에 연결되어 있는지 확인"
    echo "2. API 키가 올바른지 확인"
    echo "3. 페이지 ID가 올바른지 확인"
fi
