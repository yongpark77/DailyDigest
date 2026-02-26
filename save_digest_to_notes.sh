#!/bin/bash
# 반자동화: Safari에서 복사 자동화 + Notes 붙여넣기 안내
# 사용법: ./save_digest_to_notes.sh [digest_file.md]

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

TODAY=$(date +"%Y-%m-%d")
FOLDER_NAME="Design reading"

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

NOTE_TITLE="${TODAY}"
HTML_FILE="${DIGEST_FILE%.md}.html"

echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    DailyDigest → Apple Notes           ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
echo ""

# Step 1: HTML 생성
echo -e "${YELLOW}[1/3] HTML 생성 중...${NC}"

python3 - "$DIGEST_FILE" "$HTML_FILE" <<'PYTHON'
import sys
import re

markdown_file = sys.argv[1]
html_file = sys.argv[2]

with open(markdown_file, 'r', encoding='utf-8') as f:
    content = f.read()

html = '''<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
</head>
<body style="font-family: -apple-system; font-size: 14px; line-height: 1.8; padding: 20px;">
'''

lines = content.split('\n')

for line in lines:
    line = line.strip()

    if not line:
        html += '<br>\n'
        continue

    if line.startswith('# '):
        title = line[2:].strip()
        html += f'<p style="font-size: 24px; font-weight: bold; margin: 10px 0;">{title}</p>\n'

    elif line.startswith('## '):
        section = line[3:].strip()
        if '개요' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">📊 개요</p>\n'
        elif 'Work' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">💼 Work 계정 업데이트</p>\n'
        elif 'Personal' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">👤 Personal 계정 업데이트</p>\n'
        elif '주요 링크' in section:
            html += '<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">🔗 주요 링크 모음</p>\n'
        else:
            html += f'<p style="font-size: 16px; font-weight: bold; margin: 15px 0 5px 0;">{section}</p>\n'

    elif line.startswith('### '):
        title_line = line[4:].strip()
        if ' - from ' in title_line:
            title, email = title_line.split(' - from ', 1)
            html += f'<p style="font-weight: bold; margin: 10px 0 3px 0;">{title} - from <a href="mailto:{email}" style="color: #FF8000; text-decoration: none;">{email}</a></p>\n'
        else:
            html += f'<p style="font-weight: bold; margin: 10px 0 3px 0;">{title_line}</p>\n'

    elif line.startswith('**시간:**') or line.startswith('**Time:**'):
        time_text = line.split(':', 1)[1].strip().replace('**', '')
        html += f'<p style="margin: 2px 0;">🕐 시간: {time_text}</p>\n'

    elif line.startswith('**요약:**') or line.startswith('**Summary:**'):
        summary = line.split(':', 1)[1].strip().replace('**', '')
        html += f'<p style="margin: 2px 0;">📝 요약: {summary}</p>\n'

    elif line.startswith('**링크:**') or line.startswith('**Links:**'):
        html += '<p style="margin: 5px 0 2px 0;">🔗 관련 링크:</p>\n'

    elif line.startswith('- ['):
        match = re.match(r'- \[(.*?)\]\((.*?)\)(?::\s*(.*))?', line)
        if match:
            link_text, url, description = match.groups()
            html += f'<p style="margin: 2px 0 2px 20px;">• {link_text} <a href="{url}" style="color: #0000FF; text-decoration: none;">{url}</a>'
            if description:
                html += f' → {description.strip()}'
            html += '</p>\n'

    elif line.startswith('---'):
        pass

    elif line.startswith('> '):
        content_text = line[2:].strip()
        html += f'<p style="color: #666; font-style: italic; margin: 10px 0;">{content_text}</p>\n'

    elif line.startswith('*생성') or line.startswith('*Generated'):
        html += f'<p style="margin-top: 20px; font-size: 12px; color: #999; font-style: italic;">{line}</p>\n'

    else:
        html += f'<p style="margin: 2px 0;">{line}</p>\n'

html += '''
</body>
</html>
'''

with open(html_file, 'w', encoding='utf-8') as f:
    f.write(html)
PYTHON

# Step 2: Safari에서 HTML 열고 자동 복사
echo -e "${YELLOW}[2/3] Safari에서 HTML 열기 및 복사...${NC}"

# 절대 경로로 변환
HTML_FULL_PATH="$(cd "$(dirname "$HTML_FILE")" && pwd)/$(basename "$HTML_FILE")"

open -a Safari "$HTML_FULL_PATH"
sleep 3

# Safari에서 자동 복사 시도 (더 긴 대기 시간)
osascript <<'APPLESCRIPT'
tell application "Safari"
    activate
end tell

delay 2

tell application "System Events"
    tell process "Safari"
        keystroke "a" using command down
        delay 0.5
        keystroke "c" using command down
    end tell
end tell

delay 1
APPLESCRIPT

if [ $? -ne 0 ]; then
    echo ""
    echo -e "${RED}⚠️  자동 복사 실패 - 수동으로 복사해주세요${NC}"
    echo ""
    echo "Safari 창에서:"
    echo "  1. Cmd + A (전체 선택)"
    echo "  2. Cmd + C (복사)"
    echo ""
    read -p "복사하셨으면 Enter를 눌러주세요..."
fi

sleep 1

# Step 3: Notes 앱 열고 안내
echo -e "${YELLOW}[3/3] Apple Notes 열기...${NC}"
open -a Notes
sleep 1

echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║       📋 거의 다 되었습니다!           ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}✅ Safari에서 내용이 복사되었습니다!${NC}"
echo ""
echo "이제 Apple Notes에서:"
echo ""
echo "  1. 왼쪽에서 '${FOLDER_NAME}' 폴더 클릭"
echo "     (폴더가 없으면 자동으로 생성됩니다)"
echo "  2. 새 노트 만들기 (Cmd + N)"
echo "  3. 제목: ${NOTE_TITLE}"
echo "  4. 붙여넣기 (Cmd + V)"
echo ""
echo -e "${YELLOW}💡 Cmd+V로 붙여넣으면 모든 포맷팅이 유지됩니다!${NC}"
echo -e "${RED}   (붙여넣고 스타일 일치는 사용하지 마세요)${NC}"
echo ""

read -p "완료하셨나요? (y/n): " confirm

if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    echo ""
    echo -e "${GREEN}✅ 완료!${NC}"
    echo -e "📂 위치: $FOLDER_NAME → $NOTE_TITLE"
    echo ""
    echo "✓ 줄바꿈 및 여백"
    echo "✓ 텍스트 크기 및 굵기"
    echo "✓ 클릭 가능한 하이퍼링크"
    echo ""
fi
